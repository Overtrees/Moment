//! Mynote 存储层：SQLite 本地库 + 备份 ZIP 导入/导出。
//!
//! 设计要点（阶段 1）：
//! - 每条备忘以完整 JSON 原样入库（memo_json），另抽索引列
//!   （标题/置顶/时间/纯文本）供列表与检索——导出保真由原样
//!   JSON 保证，查询性能由索引列保证，两者不互相妥协。
//! - 备份导入沿用原版语义：先完整解析校验，再单事务全量替换。
//! - 检索判定单源在 core::search（双形态 haystack：
//!   spaced 字段空格拼接 ∪ plain 正文无分隔拼接，
//!   fix_search_dual_unify 统一 D1–D3 分叉）；本层只
//!   把双形态落索引做候选生成——≥3 字符 FTS5
//!   trigram 短语、短查询 LIKE 双列扫描，候选再经
//!   core 判定对原文复验，SQL 不自持命中口径。

use std::collections::BTreeMap;
use std::io::Write as _;
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicU64, Ordering};

use moment_core::{BackupFile, Memo, Timestamp};
use rusqlite::{params, Connection, OptionalExtension as _};

/// 附件入店结局（store_attachment）：新存 /
/// 去重复用既有 fid / 存储不足（介质满，库
/// 零改动——无单文件门，约束只来自存储）。
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum StoreAttachmentOutcome {
    New(String),
    Reused(String),
    StorageFull,
}

pub struct Store {
    conn: Connection,
    /// 只读句柄标记（open_readonly 专用）：读路径中
    /// 的附带写（逐篇隔离落盘）在此模式下跳过——只
    /// 读连接写必失败，而隔离原文就在库行里、源库零
    /// 改动即已保全，跳过不丢数据。可写句柄恒 false。
    read_only: bool,
    /// 合并导入的待决计划（merge.rs）：preview 落
    /// 暂存后挂此，apply 消费、cancel/替换导入清除；
    /// None = 无待决合并。暂存区随本字段同生共死
    /// （Drop 整目录删除）。
    pending_merge: Option<merge::PendingMerge>,
}

mod merge;

pub use merge::MergeStats;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct ImportStats {
    pub memos: usize,
    pub attachments: usize,
    /// 包内条目总数（core 解析计账，只记不拦）。
    pub entries: usize,
    /// 全部条目解压字节总量（core 解析计账，只记不拦）。
    pub expanded_bytes: u64,
}

/// 暂存附件句柄：导入解析期落盘的单个附件（路径 + 字
/// 节数）。附件字节不经内存集合——解析边解边落暂存文
/// 件、入库时从暂存文件流式写 blob。
#[derive(Debug)]
pub struct StagedAttachment {
    path: PathBuf,
    len: u64,
}

impl StagedAttachment {
    /// 暂存文件路径（同机消费方/测试对账用）。
    pub fn path(&self) -> &Path {
        &self.path
    }
    /// 附件解压字节数。
    pub fn len(&self) -> u64 {
        self.len
    }
    /// 是否为空附件。
    pub fn is_empty(&self) -> bool {
        self.len == 0
    }
}

/// 暂存区：导入解析期附件的落盘处，Drop 时整目录删
/// 除——校验失败/中途中断只弃暂存，活库零触碰
/// （validate-then-swap 的文件面前半）。
struct StagingArea {
    dir: PathBuf,
}

impl StagingArea {
    /// 在源 zip 旁建（与源同盘）。原生导入的 zip 恒在应
    /// 用自有目录（暂存导入路径/快照目录），同盘可写。
    fn beside(source: &Path) -> Result<Self> {
        let base = source.parent().unwrap_or_else(|| Path::new("."));
        Self::create_in(base)
    }

    /// 字节导入用：系统临时目录内建。
    fn in_temp() -> Result<Self> {
        Self::create_in(&std::env::temp_dir())
    }

    fn create_in(base: &Path) -> Result<Self> {
        static COUNTER: AtomicU64 = AtomicU64::new(0);
        let n = COUNTER.fetch_add(1, Ordering::Relaxed);
        let dir = base.join(format!(
            ".moment-import-staging-{}-{n}",
            std::process::id()
        ));
        std::fs::create_dir_all(&dir)?;
        Ok(Self { dir })
    }
}

impl Drop for StagingArea {
    fn drop(&mut self) {
        let _ = std::fs::remove_dir_all(&self.dir);
    }
}

/// 暂存 sink：附件边解边以有界缓冲（64KiB）落暂存文
/// 件。文件名走序号——包内条目 id 不进文件系统路径，
/// 防条目名穿越。
struct StagingSink<'a> {
    area: &'a StagingArea,
    counter: usize,
}

impl moment_core::AttachmentSink for StagingSink<'_> {
    type Output = StagedAttachment;
    fn store(
        &mut self,
        _id: &str,
        reader: &mut dyn std::io::Read,
    ) -> std::result::Result<StagedAttachment, moment_core::BackupZipError> {
        let path = self.area.dir.join(format!("att-{:06}", self.counter));
        self.counter += 1;
        let mut file = std::fs::File::create(&path)?;
        let mut buf = vec![0u8; 64 * 1024];
        let mut len = 0u64;
        loop {
            let n = reader.read(&mut buf)?;
            if n == 0 {
                break;
            }
            file.write_all(&buf[..n])?;
            len += n as u64;
        }
        Ok(StagedAttachment { path, len })
    }
}

/// 写侧附件来源（与 StagingSink 对偶）：ids 先行全取
/// （仅 id 文本，量级可忽略），字节经 blob_open 增量读
/// 流出、写方逐块拉取——导出峰值内存与附件总量、最大
/// 单附件均解耦（impl_backup_streaming_write）。
struct SqliteAttachmentSource<'a> {
    conn: &'a Connection,
    ids: Vec<String>,
}

impl<'a> SqliteAttachmentSource<'a> {
    fn load(conn: &'a Connection) -> Result<Self> {
        let mut stmt = conn.prepare("SELECT id FROM attachments ORDER BY id")?;
        let rows = stmt.query_map([], |r| r.get::<_, String>(0))?;
        let mut ids = Vec::new();
        for row in rows {
            ids.push(row?);
        }
        Ok(Self { conn, ids })
    }
}

impl moment_core::AttachmentSource for SqliteAttachmentSource<'_> {
    fn ids(&self) -> Vec<String> {
        self.ids.clone()
    }

    fn open(
        &mut self,
        id: &str,
    ) -> std::result::Result<
        Box<dyn std::io::Read + '_>,
        moment_core::BackupZipError,
    > {
        let to_io = |e: rusqlite::Error| {
            moment_core::BackupZipError::Io(std::io::Error::other(e))
        };
        let rowid: i64 = self
            .conn
            .query_row(
                "SELECT rowid FROM attachments WHERE id = ?1",
                params![id],
                |r| r.get(0),
            )
            .map_err(to_io)?;
        let blob = self
            .conn
            .blob_open("main", "attachments", "data", rowid, true)
            .map_err(to_io)?;
        Ok(Box::new(blob))
    }
}

/// 测试便利层：收集 sink 解析（附件在 sink 侧集成内存
/// 字节，便于逐值对账）。
#[cfg(test)]
fn parse_migrated_collect(
    bytes: &[u8],
) -> (moment_core::BackupPackage<Vec<u8>>, moment_core::MigrationStats) {
    let mut sink = moment_core::CollectingSink;
    moment_core::read_backup_zip_migrated_from(std::io::Cursor::new(bytes), &mut sink)
        .unwrap()
}

#[derive(Debug)]
pub enum StoreError {
    Sqlite(rusqlite::Error),
    Json(serde_json::Error),
    Backup(moment_core::BackupZipError),
    Io(std::io::Error),
    /// 全量收敛的收缩安全闸拒绝（B-7 根治）：提交快照
    /// 相对库内现存篇数异常收缩（空快照或差集删除过半
    /// 且绝对量超下限），整笔拒绝、库零改动——差集删除
    /// 自此只在「提交方即全库真值持有者」的全量路径可
    /// 达，且有下限保护，客户端快照异常收缩不再能把
    /// 删除提交进库再被单向对账放大。
    SyncShrinkRefused {
        existing: usize,
        submitted: usize,
        would_delete: usize,
    },
}

impl std::fmt::Display for StoreError {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            StoreError::Sqlite(e) => write!(f, "sqlite: {e}"),
            StoreError::Json(e) => write!(f, "json: {e}"),
            StoreError::Backup(e) => write!(f, "backup: {e}"),
            StoreError::Io(e) => write!(f, "io: {e}"),
            StoreError::SyncShrinkRefused {
                existing,
                submitted,
                would_delete,
            } => write!(
                f,
                "sync shrink refused: existing={existing} submitted={submitted} would_delete={would_delete}"
            ),
        }
    }
}
impl std::error::Error for StoreError {}
impl From<rusqlite::Error> for StoreError {
    fn from(e: rusqlite::Error) -> Self {
        StoreError::Sqlite(e)
    }
}
impl From<serde_json::Error> for StoreError {
    fn from(e: serde_json::Error) -> Self {
        StoreError::Json(e)
    }
}
impl From<moment_core::BackupZipError> for StoreError {
    fn from(e: moment_core::BackupZipError) -> Self {
        StoreError::Backup(e)
    }
}
impl From<std::io::Error> for StoreError {
    fn from(e: std::io::Error) -> Self {
        StoreError::Io(e)
    }
}

pub type Result<T> = std::result::Result<T, StoreError>;

/// 写路径归一的版本戳（SQLite 接入方案 (b)：归一只在写入
/// 路径——导入/迁移/保存——发生，库内以 meta
/// `normalize_version` 记录已归一到的版本；开库时戳低于
/// 本值即先整库归一再用）。归一规则（core::migrate）发生
/// 不兼容变更时递增此值，旧库在下次开库时自动整库重归一。
pub const NORMALIZE_VERSION: u32 = 1;

/// 种子生命周期标记的库内 meta 键（fix_demo_backfill_
/// after_import）：种子播种/补入/指南刷新的收口状态
/// 与库同生共死、只存本表，取代旧设备级标记（Web
/// localStorage / 原生 UserDefaults 同名键——标记与
/// 库分家时，导入换库后旧标记与新库语义错位：未落
/// 标记的设备在导入库上误判未补、冷启回填演示篇）。
/// 键名与旧设备键同名（同一状态的沿革，收编路径据
/// 此对名）。值恒 "1"（在位即收口/欠账，语义见键名）。
pub const SEED_DEMO_BACKFILL_KEY: &str = "moment_seed_demo_backfill_v1";
/// 首灌未竟欠账旗（库内形）：在位 = 本库首装播种
/// 有败落待全量修复支补齐。
pub const SEED_INCOMPLETE_KEY: &str = "moment_seed_incomplete_v1";
/// 指南文案一次性刷新收口标记（库内形）。
pub const GUIDE_REFRESH_KEY: &str = "moment_guide_refresh_v1";

/// 对账哈希（fnv1a_64 / library_hash）真源在
/// moment_core::hash（补丁债 B-9 收口），此处保名再
/// 出口——ffi / storage-worker / 本 crate 测试的
/// moment_storage:: 路径与签名不变。
pub use moment_core::{fnv1a_64, library_hash};

/// sync_library 的差量统计（阶段二保存路径：全量快照入、
/// 单行差量落库）。
#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub struct SyncStats {
    pub upserted: usize,
    pub deleted: usize,
    pub unchanged: usize,
}

/// renormalize_library 的结果账：changes 为归一变更
/// 总数（含隔离数，与 MigrationStats::total_changes
/// 同口径，另加 JSON 文本不可解析行的收敛数）；
/// quarantined 为本次隔离保全的坏篇数（原文已落
/// meta `quarantine_json`）。
#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub struct RenormalizeOutcome {
    pub changes: usize,
    pub quarantined: usize,
}

/// 开库归一报告（C3-4）：renormalize_on_open 的降级
/// 结果账——error 在位表示本轮归一失败、启动照常、
/// 戳未升下个冷启重试（与 Worker cmd_init 的 B-4 降
/// 级口径同源，现收口 storage 单点供双端开库共用：
/// Web Worker 与原生 ffi open。此前 ffi open 不做
/// renormalize，原生开库戳过期无整库重归一入口）。
#[derive(Debug, Clone, PartialEq, Eq, Default)]
pub struct RenormalizeReport {
    pub outcome: RenormalizeOutcome,
    pub error: Option<String>,
}

impl RenormalizeReport {
    /// 单行账（Diag/meta 共用形）：changes/quarantined
    /// 恒在，error 仅失败时尾随。
    pub fn to_line(&self) -> String {
        match &self.error {
            Some(e) => format!(
                "changes={} quarantined={} error={e}",
                self.outcome.changes, self.outcome.quarantined
            ),
            None => format!(
                "changes={} quarantined={}",
                self.outcome.changes, self.outcome.quarantined
            ),
        }
    }
}

/// 定删回收统计（fix_orphan_attachment_gc）：
/// remove_memo 在删除同一事务内回收的孤儿附件账。
/// ids 为回收的附件 id（已排序）——含 attachments
/// 字节行与 manifest 清单条目两面（同一 id 两面同
/// 摘）；bytes 只计字节行实有长度（清单孤儿条目无
/// 字节、计 0）。skipped=true 表示引用扫描未成
/// （存量坏行 JSON 不可解析 / 清单不可宽容解析）：
/// 本次零回收、删除本身照常落定，孤儿留待下次定
/// 删再扫——宁可不回收，不许在判据不全时误删，
/// 更不许字节与名册只改一面。
/// avatars/avatars_skipped（feat_orphan_
/// reclamation 扩）：同一回收子程顺带摘除的死篇
/// 头像条目数与其实值字节数（avatars_json 以备
/// 忘 id 为键，持引篇行已不存在即死条目——定删
/// 篇的头像旧形态永久滞留 meta，data URL 单条
/// 可达数百 KB，同属垃圾堆）。avatars_json 存
/// 量不可解析为对象时头像面单独跳过
/// （avatars_skipped=true、条目原样保留），附件
/// 面不受影响——头像判据不全只冻结头像面，不
/// 连坐已双读确证的附件面。
#[derive(Debug, Clone, PartialEq, Eq, Default)]
pub struct ReclaimStats {
    pub ids: Vec<String>,
    pub bytes: u64,
    pub skipped: bool,
    pub avatars: usize,
    pub avatar_bytes: u64,
    pub avatars_skipped: bool,
}

/// 搜索索引形态版本（meta `search_index_version`）：
/// 1 = 双形态 haystack 索引（memos.search_text =
/// spaced 小写形、memos.plain_text = plain 小写形、
/// memos_fts 双列 spaced/plain）。无戳/旧戳 = 旧形
/// 态（plain_text 原样大小写、FTS title/content 两
/// 列），开库迁移重建（ensure_search_index）；只读
/// 句柄不迁移，search 回退全扫 core 判定保正确。
const SEARCH_INDEX_VERSION: u32 = 1;

const SCHEMA: &str = "
CREATE TABLE IF NOT EXISTS memos (
    id_json    TEXT PRIMARY KEY,
    id_text    TEXT NOT NULL,
    title      TEXT,
    pinned     INTEGER NOT NULL DEFAULT 0,
    created_ms INTEGER,
    updated_ms INTEGER,
    plain_text TEXT NOT NULL,
    search_text TEXT NOT NULL DEFAULT '',
    memo_json  TEXT NOT NULL
);
CREATE TABLE IF NOT EXISTS attachments (
    id   TEXT PRIMARY KEY,
    data BLOB NOT NULL
);
CREATE TABLE IF NOT EXISTS meta (
    key   TEXT PRIMARY KEY,
    value TEXT NOT NULL
);
CREATE VIRTUAL TABLE IF NOT EXISTS memos_fts USING fts5(
    id UNINDEXED, spaced, plain, tokenize='trigram'
);
";

impl Store {
    pub fn open(path: &Path) -> Result<Self> {
        let conn = Connection::open(path)?;
        Self::init(conn)
    }

    /// 显式 VFS 打开（存储 Worker 探池专用）：默认 VFS 归
    /// 最终选定的池，探池阶段逐个候选池以其 VFS 名打开读
    /// 元信息（has_library/篇数），不触碰默认 VFS 归属。
    pub fn open_with_vfs(path: &Path, vfs: &str) -> Result<Self> {
        let conn = Connection::open_with_flags_and_vfs(
            path,
            rusqlite::OpenFlags::SQLITE_OPEN_READ_WRITE | rusqlite::OpenFlags::SQLITE_OPEN_CREATE,
            vfs,
        )?;
        Self::init(conn)
    }

    pub fn open_in_memory() -> Result<Self> {
        let conn = Connection::open_in_memory()?;
        Self::init(conn)
    }

    fn init(mut conn: Connection) -> Result<Self> {
        conn.execute_batch(SCHEMA)?;
        // 搜索索引迁移（派生面，memo_json 为真值）：
        // 失败不阻断开库（与 renormalize_on_open 同
        // 纪律）——戳未升时 search 自动回退全扫 core
        // 判定、结果仍正确，下次开库重试迁移；写路
        // 径若因列缺失失败则如实上抛、不静默丢写。
        let _ = Self::ensure_search_index(&mut conn);
        Ok(Store {
            conn,
            read_only: false,
            pending_merge: None,
        })
    }

    /// 索引落盘形态：haystack 小写形再把 NUL 换
    /// U+FFFD——SQLite 文本函数（FTS/LIKE）遇 NUL
    /// 截断，其后文本永不入候选（实测）；替换后候
    /// 选超集恢复，含 NUL 的查询本身走 search 全
    /// 扫回退，替换引入的假候选由 core 复验剔除。
    fn index_form(text: &str) -> String {
        if text.contains('\0') {
            text.replace('\0', "\u{fffd}")
        } else {
            text.to_string()
        }
    }

    fn table_columns(
        conn: &Connection,
        table: &str,
    ) -> Result<Vec<String>> {
        let mut stmt =
            conn.prepare(&format!("PRAGMA table_info({table})"))?;
        let rows =
            stmt.query_map([], |r| r.get::<_, String>(1))?;
        Ok(rows.collect::<std::result::Result<_, _>>()?)
    }

    /// 搜索索引就绪判定：版本戳为现行才走 SQL 候
    /// 选路；无戳/旧戳/读戳失败（只读旧库、迁移失
    /// 败）一律回退全扫，不猜索引形态。
    fn search_index_current(&self) -> bool {
        matches!(
            self.meta("search_index_version"),
            Ok(Some(v)) if v == SEARCH_INDEX_VERSION.to_string()
        )
    }

    /// 旧库搜索索引迁移：补 search_text 列、FTS 换
    /// 双形态列、全行按 memo_json 重建双形态并升
    /// 戳，单事务。坏行（memo_json 解析不过）以旧
    /// title/plain_text 小写形占位——search 复验恒
    /// 排除坏行，占位形态不影响命中真值，原文行不
    /// 动。已是现行形态（戳 + 列形双确证）零写。
    fn ensure_search_index(conn: &mut Connection) -> Result<()> {
        let stamp: Option<String> = conn
            .query_row(
                "SELECT value FROM meta \
                 WHERE key = 'search_index_version'",
                [],
                |r| r.get(0),
            )
            .optional()?;
        let memo_cols = Self::table_columns(conn, "memos")?;
        let fts_cols = Self::table_columns(conn, "memos_fts")?;
        let has_search_text =
            memo_cols.iter().any(|c| c == "search_text");
        let fts_current = fts_cols
            == ["id".to_string(), "spaced".to_string(), "plain".to_string()];
        if stamp.as_deref()
            == Some(&SEARCH_INDEX_VERSION.to_string())
            && has_search_text
            && fts_current
        {
            return Ok(());
        }
        let tx = conn.transaction()?;
        if !has_search_text {
            tx.execute_batch(
                "ALTER TABLE memos ADD COLUMN \
                 search_text TEXT NOT NULL DEFAULT ''",
            )?;
        }
        if fts_current {
            tx.execute_batch("DELETE FROM memos_fts")?;
        } else {
            tx.execute_batch(
                "DROP TABLE IF EXISTS memos_fts; \
                 CREATE VIRTUAL TABLE memos_fts USING fts5(\
                 id UNINDEXED, spaced, plain, \
                 tokenize='trigram')",
            )?;
        }
        let rows: Vec<(String, Option<String>, String, String)> = {
            let mut stmt = tx.prepare(
                "SELECT id_text, title, plain_text, memo_json \
                 FROM memos",
            )?;
            let mapped = stmt.query_map([], |r| {
                Ok((
                    r.get::<_, String>(0)?,
                    r.get::<_, Option<String>>(1)?,
                    r.get::<_, String>(2)?,
                    r.get::<_, String>(3)?,
                ))
            })?;
            mapped.collect::<std::result::Result<_, _>>()?
        };
        for (id_text, title, old_plain, memo_json) in rows {
            let haystack =
                match serde_json::from_str::<Memo>(&memo_json) {
                    Ok(memo) => moment_core::search_haystack(&memo),
                    Err(_) => moment_core::SearchHaystack {
                        spaced: title
                            .unwrap_or_default()
                            .to_lowercase(),
                        plain: old_plain.to_lowercase(),
                    },
                };
            let spaced = Self::index_form(&haystack.spaced);
            let plain = Self::index_form(&haystack.plain);
            tx.execute(
                "UPDATE memos SET search_text = ?1, \
                 plain_text = ?2 WHERE id_text = ?3",
                params![spaced, plain, id_text],
            )?;
            tx.execute(
                "INSERT INTO memos_fts (id, spaced, plain) \
                 VALUES (?1, ?2, ?3)",
                params![id_text, spaced, plain],
            )?;
        }
        Self::set_meta_tx(
            &tx,
            "search_index_version",
            &SEARCH_INDEX_VERSION.to_string(),
        )?;
        tx.commit()?;
        Ok(())
    }

    /// 只读打开（原生自救 S4 专用）：以 SQLite
    /// READ_ONLY 方式打开既有库——不建表、不写盘，
    /// 源文件与 -wal/-shm 零触碰。失败面如实上抛：
    /// 文件不存在（CANTOPEN）、WAL 未 checkpoint 且
    /// -shm 不可建（CANTOPEN）、非 Moment 库（无
    /// memos 表，下方探针拦截）——调用方（Swift 门
    /// 面）据失败回退副本模式。探针只读 sqlite_master
    /// 元数据，不读任何备忘内容。
    pub fn open_readonly(path: &Path) -> Result<Self> {
        let conn = Connection::open_with_flags(
            path,
            rusqlite::OpenFlags::SQLITE_OPEN_READ_ONLY,
        )?;
        let tables: i64 = conn.query_row(
            "SELECT COUNT(*) FROM sqlite_master \
             WHERE type='table' AND name='memos'",
            [],
            |r| r.get(0),
        )?;
        if tables == 0 {
            return Err(StoreError::Io(std::io::Error::new(
                std::io::ErrorKind::InvalidData,
                "not a moment library (memos table missing)",
            )));
        }
        Ok(Store {
            conn,
            read_only: true,
            pending_merge: None,
        })
    }

    /// 是否为只读句柄（门面/测试判读用）。
    pub fn is_read_only(&self) -> bool {
        self.read_only
    }

    /// 全量替换式导入一个备份 ZIP（原版恢复语义）：流式
    /// 解析校验全包（附件边解边落暂存区，见
    /// [`StagingArea`]），校验通过才在单个事务里换库；
    /// 坏包/中途失败只弃暂存，活库逐字节不动。
    /// 文件导入：返回值与 import_backup_bytes 同形
    /// （统计 + 迁移回执）。迁移回执旧形态在此被
    /// 弃（_mig）——迁移通道剔除的条目（gallery 无
    /// 效条目/manifest 无效条目）对导入方不可见、
    /// 无从稽考（audit_perf_data_20261130 C-5）；
    /// 现随回执上交，FFI 侧并入结果串回传。
    pub fn import_backup(
        &mut self,
        zip_path: &Path,
    ) -> Result<(ImportStats, moment_core::MigrationStats)> {
        // 替换导入使待决合并计划作废（暂存随之回收）。
        self.pending_merge = None;
        let staging = StagingArea::beside(zip_path)?;
        let mut sink = StagingSink {
            area: &staging,
            counter: 0,
        };
        let file = std::fs::File::open(zip_path)?;
        let (pkg, mig) = moment_core::read_backup_zip_migrated_from(
            std::io::BufReader::new(file),
            &mut sink,
        )?;
        // 覆盖门（B-2 根治）：manifest 声明的附件缺包内
        // 条目即整包拒绝——落库即留悬空引用，校验不过
        // 活库逐字节不动（暂存随函数退出清理）。
        pkg.require_complete()?;
        let stats = self.apply_package(&pkg, true)?;
        Ok((stats, mig))
    }

    /// 从字节导入备份 ZIP（Worker 桥与演练台用）：校验与
    /// 落库口径与 import_backup 完全一致（core 迁移通道流
    /// 式读 + 单事务全量替换），只差输入形态与附件落点选
    /// 择。`store_attachments=false` 时附件走计数 sink 只
    /// 校验计数、不落盘不入库（Web 端附件留文件式存储的
    /// 口径，见阶段二报告）；=true 时附件落暂存区再流式
    /// 入库。统计仍按包内附件数报。
    pub fn import_backup_bytes(
        &mut self,
        bytes: &[u8],
        store_attachments: bool,
    ) -> Result<(ImportStats, moment_core::MigrationStats)> {
        // 同 import_backup：替换语义作废待决合并。
        self.pending_merge = None;
        if store_attachments {
            let staging = StagingArea::in_temp()?;
            let mut sink = StagingSink {
                area: &staging,
                counter: 0,
            };
            let (pkg, mig) = moment_core::read_backup_zip_migrated_from(
                std::io::Cursor::new(bytes),
                &mut sink,
            )?;
            pkg.require_complete()?;
            let stats = self.apply_package(&pkg, true)?;
            Ok((stats, mig))
        } else {
            let mut sink = moment_core::CountingSink::default();
            let (pkg, mig) = moment_core::read_backup_zip_migrated_from(
                std::io::Cursor::new(bytes),
                &mut sink,
            )?;
            // 覆盖门同口径：本面虽不落附件字节，换入的
            // manifest 声明集就是新库的附件真源集，缺条
            // 目的包换库后附件面（Web 的 IDB 店）永远凑
            // 不齐声明集，同拒。
            pkg.require_complete()?;
            let stats = self.swap_library(&pkg.backup, &pkg.manifest, None, pkg.stats)?;
            Ok((stats, mig))
        }
    }

    /// 已校验暂存包的落库（import_backup 与
    /// import_backup_bytes 共用）：store_attachments 时附
    /// 件从暂存文件流式入 blob。
    fn apply_package(
        &mut self,
        pkg: &moment_core::BackupPackage<StagedAttachment>,
        store_attachments: bool,
    ) -> Result<ImportStats> {
        self.swap_library(
            &pkg.backup,
            &pkg.manifest,
            store_attachments.then_some(&pkg.attachments),
            pkg.stats,
        )
    }

    /// 单事务全量替换：清库 → 逐篇插入 →（有暂存附件
    /// 时）附件流式入库 → manifest/avatars 落 meta →
    /// 归一版本戳落 meta，同事务提交。
    fn swap_library(
        &mut self,
        backup: &BackupFile,
        manifest: &moment_core::Manifest,
        staged: Option<&BTreeMap<String, StagedAttachment>>,
        pkg_stats: moment_core::BackupStats,
    ) -> Result<ImportStats> {
        let stats = ImportStats {
            memos: backup.memos.len(),
            attachments: pkg_stats.attachments,
            entries: pkg_stats.entries,
            expanded_bytes: pkg_stats.expanded_bytes,
        };

        let tx = self.conn.transaction()?;
        // 隔离键同事务清（audit_full_20261129
        // E-9）：旧库的 quarantine_json 是旧数据
        // 的坏行原文，换库后若不清，新库导出会
        // 把旧库隔离原文随包外流、且与新库隔离
        // 语义混淆。DELETE 只删该键，manifest/
        // avatars/normalize 戳在下方同事务重写。
        tx.execute_batch(
            "DELETE FROM memos; DELETE FROM attachments; DELETE FROM memos_fts; \
             DELETE FROM meta WHERE key = 'quarantine_json';",
        )?;
        // 种子生命周期随换库同事务收口（fix_demo_
        // backfill_after_import，与上方隔离键同纪律）：
        // 导入/恢复换入的库恰为备份内容——demo 补入
        // 问题由导入动作本身终结，同事务盖收口戳，
        // 冷启永不回填；首灌欠账与指南刷新两旗是旧
        // 库的生命周期状态，不许漏进新库（欠账旗漏入
        // 会令新库被修复支加种、指南旗漏入会令新库
        // 指南永不刷新），同事务清除、由新库自身内
        // 容重新判定。
        Self::set_meta_tx(&tx, SEED_DEMO_BACKFILL_KEY, "1")?;
        tx.execute(
            "DELETE FROM meta WHERE key IN (?1, ?2)",
            params![SEED_INCOMPLETE_KEY, GUIDE_REFRESH_KEY],
        )?;
        for memo in &backup.memos {
            Self::insert_memo(&tx, memo)?;
        }
        if let Some(attachments) = staged {
            for (id, staged_att) in attachments {
                Self::insert_attachment(&tx, id, staged_att)?;
            }
        }
        // manifest 存模型序列化（原生形，第五步建模）：库里
        // 从此只有原生形，导出直读直写、不再存原文。
        tx.execute(
            "INSERT OR REPLACE INTO meta (key, value) VALUES ('manifest_json', ?1)",
            params![serde_json::to_string(manifest)?],
        )?;
        let avatars_json = backup
            .avatars
            .as_ref()
            .map(|a| a.to_string())
            .unwrap_or_else(|| "null".to_string());
        tx.execute(
            "INSERT OR REPLACE INTO meta (key, value) VALUES ('avatars_json', ?1)",
            params![avatars_json],
        )?;
        Self::set_meta_tx(&tx, "normalize_version", &NORMALIZE_VERSION.to_string())?;
        tx.commit()?;
        Ok(stats)
    }

    /// 暂存附件流式入库：zeroblob 占位后 blob 增量写——
    /// 附件字节从暂存文件逐块过 SQLite blob 通道，不整
    /// 份进内存。
    fn insert_attachment(
        tx: &rusqlite::Transaction,
        id: &str,
        staged_att: &StagedAttachment,
    ) -> Result<()> {
        tx.execute(
            "INSERT INTO attachments (id, data) VALUES (?1, zeroblob(?2))",
            params![id, staged_att.len as i64],
        )?;
        let rowid = tx.last_insert_rowid();
        let mut blob = tx.blob_open("main", "attachments", "data", rowid, false)?;
        let mut file = std::fs::File::open(&staged_att.path)?;
        std::io::copy(&mut file, &mut blob)?;
        Ok(())
    }

    fn insert_memo(conn: &Connection, memo: &Memo) -> Result<()> {
        // prepare_cached（Lane T 实测）：导入是逐条插入的批量路径，
        // conn.execute 每条都重新 prepare 语句，语句缓存后复用。
        // FTS 不再逐条先 DELETE 再 INSERT（同实测）：trigram FTS5
        // 的逐行删除占了导入总耗时约八成（1000 篇 195ms→40ms）；
        // 调用方或先全量清空 memos_fts（整库替换路）、或先删
        // 该 id 行（upsert_memo_tx），此处 FTS 必无旧行，前置
        // 条件成立。
        // 搜索索引双形态（core::search_haystack 单源构造）：
        // search_text = spaced 小写形、plain_text = plain 小
        // 写形（旧形态 plain_text 存原样大小写正文，列义随
        // SEARCH_INDEX_VERSION=1 改判、旧库开库迁移重建；
        // 本列唯一消费方即 search 的 LIKE 候选路）。title 列
        // 保留原样标题（索引外消费面不变）。
        let id_json = serde_json::to_string(&memo.id)?;
        let id_text = memo.id.to_string();
        let haystack = moment_core::search_haystack(memo);
        let spaced = Self::index_form(&haystack.spaced);
        let plain = Self::index_form(&haystack.plain);
        conn.prepare_cached(
            "INSERT OR REPLACE INTO memos
             (id_json, id_text, title, pinned, created_ms, updated_ms, plain_text, search_text, memo_json)
             VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9)",
        )?
        .execute(params![
            id_json,
            id_text,
            memo.title,
            memo.pinned.unwrap_or(false) as i64,
            memo.created_at.to_millis(),
            memo.updated_at.to_millis(),
            plain,
            spaced,
            serde_json::to_string(memo)?,
        ])?;
        conn.prepare_cached(
            "INSERT INTO memos_fts (id, spaced, plain) VALUES (?1, ?2, ?3)",
        )?
        .execute(params![id_text, spaced, plain])?;
        Ok(())
    }

    /// 列表顺序与现行应用一致：置顶在前，其余按更新时间倒序。
    pub fn list_memos(&self) -> Result<Vec<Memo>> {
        let mut stmt = self.conn.prepare(
            "SELECT memo_json FROM memos ORDER BY pinned DESC, updated_ms DESC",
        )?;
        let rows = stmt.query_map([], |r| r.get::<_, String>(0))?;
        let mut out = Vec::new();
        for row in rows {
            out.push(serde_json::from_str(&row?)?);
        }
        Ok(out)
    }

    /// 逐篇容错列表（原生加载链口径）：单篇 JSON 损坏
    /// 不再整库抛错——坏行原文并入 meta 隔离键
    /// `quarantine_json`（与 core migrate 隔离同键同
    /// 形：条目为原文 JSON 值、不可解析者整串作字符
    /// 串条目；合并去重、原行不删不改），好篇照常返
    /// 回。隔离落盘失败则整体报错（宁阻断不丢原文）。
    /// 返回 (好篇, 本次发现的坏行数)。
    pub fn list_memos_tolerant(&self) -> Result<(Vec<Memo>, usize)> {
        self.list_memos_tolerant_impl(
            "SELECT memo_json FROM memos ORDER BY pinned DESC, updated_ms DESC",
        )
    }

    /// 导出序（创建时间正序）的容错版，供 export_backup。
    fn list_memos_tolerant_for_export(&self)
        -> Result<(Vec<Memo>, usize)>
    {
        self.list_memos_tolerant_impl(
            "SELECT memo_json FROM memos ORDER BY created_ms ASC",
        )
    }

    fn list_memos_tolerant_impl(
        &self,
        sql: &str,
    ) -> Result<(Vec<Memo>, usize)> {
        let raw_rows: Vec<String> = {
            let mut stmt = self.conn.prepare(sql)?;
            let rows = stmt.query_map([], |r| r.get::<_, String>(0))?;
            rows.collect::<std::result::Result<_, _>>()?
        };
        let mut out = Vec::new();
        let mut bad: Vec<serde_json::Value> = Vec::new();
        for raw in &raw_rows {
            match serde_json::from_str::<Memo>(raw) {
                Ok(m) => out.push(m),
                Err(_) => bad.push(
                    serde_json::from_str::<serde_json::Value>(raw)
                        .unwrap_or_else(|_| {
                            serde_json::Value::String(raw.clone())
                        }),
                ),
            }
        }
        let n_bad = bad.len();
        // 隔离落盘是读路径里的附带写：可写句柄落盘
        // 失败即整体报错（宁阻断不丢原文）；只读句
        // 柄（open_readonly）跳过落盘——坏行原文仍在
        // 源库行内未动，隔离语义由「不删不改原行」
        // 本身保全，计数照常返回供上层告知。
        if n_bad > 0 && !self.read_only {
            let existing = self.meta("quarantine_json")?;
            let (merged, _) = moment_core::merge_quarantine(
                existing.as_deref(),
                &bad,
            );
            self.conn.execute(
                "INSERT OR REPLACE INTO meta (key, value) \
                 VALUES ('quarantine_json', ?1)",
                params![merged],
            )?;
        }
        Ok((out, n_bad))
    }

    pub fn memo_count(&self) -> Result<usize> {
        Ok(self
            .conn
            .query_row("SELECT COUNT(*) FROM memos", [], |r| r.get::<_, i64>(0))?
            as usize)
    }

    pub fn attachment_count(&self) -> Result<usize> {
        Ok(self.conn.query_row(
            "SELECT COUNT(*) FROM attachments",
            [],
            |r| r.get::<_, i64>(0),
        )? as usize)
    }

    /// 单个附件的原始字节（原生端图片块渲染用）；不存在
    /// 返回 None。Web 端附件走文件式、不经此口。
    pub fn attachment_data(&self, id: &str) -> Result<Option<Vec<u8>>> {
        let mut stmt = self
            .conn
            .prepare("SELECT data FROM attachments WHERE id = ?1")?;
        let mut rows = stmt.query([id])?;
        match rows.next()? {
            Some(row) => Ok(Some(row.get::<_, Vec<u8>>(0)?)),
            None => Ok(None),
        }
    }

    /// 写入/覆盖一个附件（原生端添加图片/文件入口用）。
    /// name 非空时同步登记进 manifest（附件清单是文件
    /// 名的唯一真值源，与 Web att_name_in_manifest 口
    /// 径一致）：此前 put 只存字节不记名，原生新增的图
    /// 片在任何地方都查不到文件名，图片页标题只能回退
    /// 「图片」——记名在此一并落 manifest_json。
    pub fn put_attachment(
        &self,
        id: &str,
        data: &[u8],
        name: Option<&str>,
    ) -> Result<()> {
        // 既有 mime 先读出待合并（audit_full_
        // 20261129 E-8）：旧形态登记名时以空串覆
        // 盖既有 mime——经导入带 mime 的附件被原
        // 生端重存/改名后 mime 静默丢失，导出与
        // 按类型呈现随之降级。读在事务外先行
        // （本库单写者纪律下无并发写窗口）。
        let named = name.filter(|n| !n.trim().is_empty());
        let manifest_json = if let Some(name) = named {
            let mut manifest = self
                .meta("manifest_json")?
                .and_then(|s| moment_core::manifest_parse_lenient(&s))
                .unwrap_or_default();
            // 既有条目整份保留只换名：mime 与去重
            // 指纹（hash/size）同为条目真值，登记
            // 新名不得顺手抹掉（E-8 口径扩至指纹）。
            let mut entry = manifest
                .attachments
                .get(id)
                .cloned()
                .unwrap_or_default();
            entry.name = name.to_string();
            manifest
                .attachments
                .insert(id.to_string(), entry);
            Some(serde_json::to_string(&manifest)?)
        } else {
            None
        };
        // 两写同事务（E-8）：旧形态附件行与
        // manifest 登记两次独立 execute，中途失
        // 败/被杀即字节与名册半态（有字节查无名
        // 或反之）。unchecked_transaction 与本
        // 库 &self 写口径相容（单写者、无嵌套）。
        let tx = self.conn.unchecked_transaction()?;
        tx.execute(
            "INSERT INTO attachments (id, data) VALUES (?1, ?2)
             ON CONFLICT(id) DO UPDATE SET data = excluded.data",
            rusqlite::params![id, data],
        )?;
        if let Some(manifest_json) = manifest_json {
            tx.execute(
                "INSERT OR REPLACE INTO meta (key, value) \
                 VALUES ('manifest_json', ?1)",
                rusqlite::params![manifest_json],
            )?;
        }
        tx.commit()?;
        Ok(())
    }

    /// 附件入店漏斗（ios_sync 双端同规）：策略判
    /// 定单源 core::attach——无单文件门（Apple
    /// 备忘录标准，用户 2026-12-09）→ 内容去重
    /// （同 hash/size/name/
    /// type 候选回读逐字节复核，相等复用既有
    /// fid 并回填指纹）→ 新存字节 + manifest 登
    /// 记 {name, type, hash, size} 同事务。原生新
    /// 增入口（选图/选片/文件/粘贴/图库/背景）恒
    /// 经本漏斗；put_attachment 直写面保留给导
    /// 入/桥种子等既有 fid 落位路（导入不设门，
    /// 批一口径）。name/mime 可空（粘贴图无名无
    /// 型，去重键即空名空型同字节复用，与 Web
    /// 粘贴路 name/mime 由 File 给出的形态差异在
    /// 呈现标签面、不扩散到字节面）。
    pub fn store_attachment(
        &self,
        new_id: &str,
        data: &[u8],
        name: &str,
        mime: &str,
    ) -> Result<StoreAttachmentOutcome> {
        use moment_core::attach;
        let hash = attach::content_hash(data);
        let mut manifest = self
            .meta("manifest_json")?
            .and_then(|s| {
                moment_core::manifest_parse_lenient(&s)
            })
            .unwrap_or_default();
        for cand in attach::dedup_candidates(
            &manifest.attachments,
            name,
            mime,
            &hash,
            data.len(),
        ) {
            // 逐字节复核：哈希只作索引，碰撞或清
            // 单/字节漂移（候选字节已回收/被换）
            // 时不等即跳过、照常新存。
            // 长度先判：异长候选不整读旧字节
            // （大附件去重复核内存守卫）。
            let same_len = self
                .conn
                .query_row(
                    "SELECT length(data) FROM \
                     attachments WHERE id = ?1",
                    params![cand],
                    |r| r.get::<_, i64>(0),
                )
                .map(|n| n as usize == data.len())
                .unwrap_or(false);
            let hit = same_len
                && self
                    .attachment_data(&cand)?
                    .map(|old| old == data)
                    .unwrap_or(false);
            if hit {
                if let Some(e) =
                    manifest.attachments.get_mut(&cand)
                {
                    e.hash = hash.clone();
                    e.size = data.len() as u64;
                }
                let manifest_json =
                    serde_json::to_string(&manifest)?;
                self.conn.execute(
                    "INSERT OR REPLACE INTO meta \
                     (key, value) VALUES \
                     ('manifest_json', ?1)",
                    params![manifest_json],
                )?;
                return Ok(
                    StoreAttachmentOutcome::Reused(cand),
                );
            }
        }
        manifest.attachments.insert(
            new_id.to_string(),
            moment_core::AttachmentMeta {
                name: name.to_string(),
                mime: mime.to_string(),
                hash,
                size: data.len() as u64,
            },
        );
        let manifest_json = serde_json::to_string(&manifest)?;
        // 写入同事务：介质满（SQLITE_FULL）归
        // StorageFull 结局、事务回滚库零改动，
        // 用户面明确报存储不足；余错照常上抛。
        let write = (|| -> Result<()> {
            let tx = self.conn.unchecked_transaction()?;
            tx.execute(
                "INSERT INTO attachments (id, data) \
                 VALUES (?1, ?2) ON CONFLICT(id) \
                 DO UPDATE SET data = excluded.data",
                params![new_id, data],
            )?;
            tx.execute(
                "INSERT OR REPLACE INTO meta (key, \
                 value) VALUES ('manifest_json', ?1)",
                params![manifest_json],
            )?;
            tx.commit()?;
            Ok(())
        })();
        match write {
            Ok(()) => Ok(StoreAttachmentOutcome::New(
                new_id.to_string(),
            )),
            Err(e)
                if attach::is_storage_full_msg(
                    &e.to_string(),
                ) =>
            {
                Ok(StoreAttachmentOutcome::StorageFull)
            }
            Err(e) => Err(e),
        }
    }

    /// 附件清单中的文件名表（fid → name）：图片页标题
    /// 等按 Web 口径查 manifest 的入口。清单缺失或条
    /// 目无名时不出现在表内。
    pub fn attachment_names(
        &self,
    ) -> Result<std::collections::BTreeMap<String, String>> {
        let mut out = std::collections::BTreeMap::new();
        if let Some(raw) = self.meta("manifest_json")? {
            if let Some(m) = moment_core::manifest_parse_lenient(&raw) {
                for (fid, meta) in m.attachments {
                    if !meta.name.trim().is_empty() {
                        out.insert(fid, meta.name);
                    }
                }
            }
        }
        Ok(out)
    }

    /// 附件清单中的 MIME 表（fid → type）：条目 type
    /// 非空才入表（Web att_type_in_manifest 口径）。判图
    /// 走清单优先——type 在位时以其为准（image/ 开头
    /// 即图、非图否决），缺失才回落扩展名判定（Web
    /// att_file_is_image_raw）。原生 put 登记时 type 恒
    /// 空（导入清单才带 type），故本表通常只含导入项。
    pub fn attachment_types(
        &self,
    ) -> Result<std::collections::BTreeMap<String, String>> {
        let mut out = std::collections::BTreeMap::new();
        if let Some(raw) = self.meta("manifest_json")? {
            if let Some(m) = moment_core::manifest_parse_lenient(&raw) {
                for (fid, meta) in m.attachments {
                    if !meta.mime.trim().is_empty() {
                        out.insert(fid, meta.mime);
                    }
                }
            }
        }
        Ok(out)
    }

    /// 全部附件的实占字节（fid → length(data)，id 升
    /// 序）：回收页容量感知的唯一体积源——只读长度不
    /// 取字节本体，呈现侧按引用集对账求和（impl_
    /// recycle_autopurge）。
    pub fn attachment_sizes(
        &self,
    ) -> Result<std::collections::BTreeMap<String, i64>> {
        let mut stmt = self
            .conn
            .prepare(
                "SELECT id, length(data) FROM attachments \
                 ORDER BY id",
            )?;
        let rows = stmt.query_map([], |r| {
            Ok((r.get::<_, String>(0)?, r.get::<_, i64>(1)?))
        })?;
        let mut out = std::collections::BTreeMap::new();
        for row in rows {
            let (id, size) = row?;
            out.insert(id, size);
        }
        Ok(out)
    }

    /// 全部备忘的内容载荷字节（id → 载荷字节，
    /// id 升序）：回收页占用口径的内容面——逐篇
    /// 解析存储 JSON 后按 core 单点
    /// Memo::content_payload_bytes 计实际内容
    /// （文本/卡片载荷，结构包装与附件引用不
    /// 计；空篇恰为 0）。解析失败行（隔离面坏
    /// 篇）不入表：其内容不可读、载荷无从计，
    /// 呈现侧缺条目按 0 计（不虚报）。
    pub fn memo_content_sizes(
        &self,
    ) -> Result<std::collections::BTreeMap<String, i64>> {
        let mut stmt = self.conn.prepare(
            "SELECT id_text, memo_json FROM memos \
             ORDER BY id_text",
        )?;
        let rows = stmt.query_map([], |r| {
            Ok((r.get::<_, String>(0)?, r.get::<_, String>(1)?))
        })?;
        let mut out = std::collections::BTreeMap::new();
        for row in rows {
            let (id, json) = row?;
            if let Ok(memo) =
                serde_json::from_str::<Memo>(&json)
            {
                out.insert(id, memo.content_payload_bytes());
            }
        }
        Ok(out)
    }

    /// 全部附件 id（清单/诊断用）。
    pub fn attachment_ids(&self) -> Result<Vec<String>> {
        let mut stmt = self
            .conn
            .prepare("SELECT id FROM attachments ORDER BY id")?;
        let ids = stmt
            .query_map([], |r| r.get::<_, String>(0))?
            .collect::<std::result::Result<Vec<_>, _>>()?;
        Ok(ids)
    }

    /// avatars 原始映射：meta 'avatars_json' 的对象形（与
    /// 导入/同步整包落库、导出直读同一键同一表示，ZIP 互通
    /// 口径由此一致）。缺失、"null" 或非对象形一律视为空。
    fn avatars_value(&self) -> Result<serde_json::Map<String, serde_json::Value>> {
        let map = self
            .meta("avatars_json")?
            .and_then(|s| serde_json::from_str::<serde_json::Value>(&s).ok())
            .and_then(|v| match v {
                serde_json::Value::Object(m) => Some(m),
                _ => None,
            })
            .unwrap_or_default();
        Ok(map)
    }

    /// 全部备忘头像（备忘 id → 头像值）。头像值在 core 里
    /// 不建模透传，现行写入方（Web pick_avatar）存 data URL
    /// 字符串；此处只取字符串形条目。
    pub fn avatars_map(&self) -> Result<BTreeMap<String, String>> {
        Ok(self
            .avatars_value()?
            .into_iter()
            .filter_map(|(k, v)| v.as_str().map(|s| (k, s.to_string())))
            .collect())
    }

    /// 单篇头像的原始字节（即头像值字符串的 UTF-8 字节，
    /// 现行为 data URL）；无头像或值非字符串形返回 None。
    pub fn get_avatar(&self, memo_id: &str) -> Result<Option<Vec<u8>>> {
        Ok(self
            .avatars_value()?
            .get(memo_id)
            .and_then(|v| v.as_str())
            .map(|s| s.as_bytes().to_vec()))
    }

    /// 写入/覆盖单篇头像；None 删除该篇条目。只改
    /// 'avatars_json' 中该篇一项，其余条目原样保留；映射
    /// 清空后回落 "null"（与整包导入的缺省表示一致）。
    /// data 必须是头像值字符串的 UTF-8 字节（现行为
    /// data URL），非 UTF-8 直接报错、不落库。
    pub fn set_avatar(&mut self, memo_id: &str, data: Option<Vec<u8>>) -> Result<()> {
        let mut map = self.avatars_value()?;
        match data {
            Some(bytes) => {
                let s = String::from_utf8(bytes).map_err(|e| {
                    StoreError::Io(std::io::Error::new(
                        std::io::ErrorKind::InvalidData,
                        e,
                    ))
                })?;
                map.insert(memo_id.to_string(), serde_json::Value::String(s));
            }
            None => {
                map.remove(memo_id);
            }
        }
        let json = if map.is_empty() {
            "null".to_string()
        } else {
            serde_json::to_string(&serde_json::Value::Object(map))?
        };
        self.set_meta("avatars_json", &json)
    }

    /// 子串检索：命中判定单源在 core::search（双形
    /// 态 haystack 精确并集，D1 跨段/D2 跨字段带空
    /// 格/D3 meta 全命中，fix_search_dual_unify）；
    /// 本函数只做候选生成 + core 复验——SQL 候选须
    /// 为真命中的超集，假候选（索引 NUL 替换形等）
    /// 由复验剔除。候选路：
    /// - 索引现行且查询 ≥3 字符：FTS5 trigram 短语
    ///   （spaced/plain 双列任一含短语即候选；短语
    ///   子串语义经本地 SQLite 实测含空格/标点/
    ///   %/_/# 字面）；
    /// - 索引现行且查询 <3 字符：LIKE 双列扫描
    ///   （search_text/plain_text 均存小写形、查询
    ///   同规范化，Unicode 大小写对不漏）；
    /// - 索引非现行（只读旧库/迁移失败）或查询含
    ///   NUL（FTS 短语遇 NUL 报错、LIKE 遇 NUL 截
    ///   断，实测）：全表有序扫描，core 判定定真值。
    /// 返回命中的备忘 id（文本形），顺序同列表
    /// （pinned DESC, updated_ms DESC，与 list_memos
    /// 同序），不含待删项（deletedAt 在位）与解析
    /// 不过的坏行（C3-7 收口口径不变）。空查询回空
    /// 集是本列表 API 契约（core 判定层空查询恒命
    /// 中供 Web 列表过滤，两面不混）。
    pub fn search(&self, query: &str) -> Result<Vec<String>> {
        let q = moment_core::normalize_search_query(query);
        if q.is_empty() {
            return Ok(Vec::new());
        }
        // 三候选路同形产出 (id_text, memo_json)：FTS
        // 分支经 JOIN 回 memos 取列表序与原文，LIKE/
        // 全扫分支本就在 memos 上。复验解析量只随候
        // 选数走（全扫回退路随全库走、仅索引非现行
        // 或 NUL 查询时付）。
        let hits: Vec<(String, String)> =
            if q.contains('\0') || !self.search_index_current() {
                let mut stmt = self.conn.prepare(
                    "SELECT id_text, memo_json FROM memos \
                     ORDER BY pinned DESC, updated_ms DESC",
                )?;
                let rows = stmt.query_map([], |r| {
                    Ok((r.get::<_, String>(0)?, r.get::<_, String>(1)?))
                })?;
                rows.collect::<std::result::Result<_, _>>()?
            } else if q.chars().count() >= 3 {
                let phrase =
                    format!("\"{}\"", q.replace('"', "\"\""));
                let mut stmt = self.conn.prepare(
                    "SELECT m.id_text, m.memo_json FROM memos_fts \
                     JOIN memos m ON m.id_text = memos_fts.id \
                     WHERE memos_fts MATCH ?1 \
                     ORDER BY m.pinned DESC, m.updated_ms DESC",
                )?;
                let rows = stmt.query_map(params![phrase], |r| {
                    Ok((r.get::<_, String>(0)?, r.get::<_, String>(1)?))
                })?;
                rows.collect::<std::result::Result<_, _>>()?
            } else {
                // LIKE 通配符转义（AUD-A-02）：q 含 %/_
                // 时未转义会把通配当字面外命中（% 匹配
                // 全库、_ 单字通配），与 core contains
                // 字面口径分叉。转义符本身先转义，再转
                // %/_，模式以 ESCAPE '\' 求值——三者缺
                // 一不可（漏转 \ 时 \% 会被读成转义的
                // %）。双列同查：spaced-only 的短命中
                // （meta 词两字形 D3 短式）只在
                // search_text，plain-only 的跨段短命中
                // 只在 plain_text。
                let escaped = q
                    .replace('\\', "\\\\")
                    .replace('%', "\\%")
                    .replace('_', "\\_");
                let like = format!("%{escaped}%");
                let mut stmt = self.conn.prepare(
                    "SELECT id_text, memo_json FROM memos
                     WHERE search_text LIKE ?1 ESCAPE '\\'
                        OR plain_text LIKE ?1 ESCAPE '\\'
                     ORDER BY pinned DESC, updated_ms DESC",
                )?;
                let rows = stmt.query_map(params![like], |r| {
                    Ok((r.get::<_, String>(0)?, r.get::<_, String>(1)?))
                })?;
                rows.collect::<std::result::Result<_, _>>()?
            };
        Ok(hits
            .into_iter()
            .filter(|(_, json)| {
                matches!(
                    serde_json::from_str::<Memo>(json),
                    Ok(m) if m.deleted_at.is_none()
                        && moment_core::search_matches(&m, &q)
                )
            })
            .map(|(id, _)| id)
            .collect())
    }

    /// 导出备份 ZIP：memos.json（version 2，exportedAt 为导出
    /// 时刻，与原版行为一致）+ manifest.json（模型直出序列化）
    /// + attachments/<id> 原始字节。
    pub fn export_backup(&self, zip_path: &Path) -> Result<()> {
        // 容错序：坏篇隔离后照常导出（不再因单篇损坏
        // 整包失败），隔离原文随包附 quarantine.json。
        let (mut memos, _) = self.list_memos_tolerant_for_export()?;
        // 导出排除待删项（Web U3 口径：settings.rs 导出
        // 确认处对克隆 retain 非待删项同义）：撤销窗口
        // 内的备忘（deletedAt 在位）不进 ZIP——保持
        // 「已删除」语义；存储本体不动，窗口内撤销
        // 仍可恢复，其附件字节同理保留（待删引用在
        // 回收判据内，见 reclaim_orphans_tx）。
        // 附件面仍全表导出，但口径已随定删回收变更
        // （fix_orphan_attachment_gc，用户 2026-
        // 11-30 裁定）：定删落定时孤儿字节与清单条
        // 目已被回收，稳态下全表 ≈ 引用集；仅导入
        // 旧备份带入的存量孤儿会在下次定删前暂存于
        // 表内、随包一次，之后不再复现。
        memos.retain(|m| m.deleted_at.is_none());
        let avatars: Option<serde_json::Value> = self
            .meta("avatars_json")?
            .and_then(|s| serde_json::from_str(&s).ok())
            .filter(|v: &serde_json::Value| !v.is_null());
        // 种子收口状态随导出同行（库内 meta → 模型
        // 字段）：导入方据此（且导入本身强制收口）
        // 永不在导出库上回填演示篇。
        let seed_demo_backfilled =
            self.meta(SEED_DEMO_BACKFILL_KEY)?.as_deref() == Some("1");
        let backup = BackupFile {
            version: 2,
            exported_at: Some(Timestamp(
                chrono::Utc::now().format("%Y-%m-%dT%H:%M:%S%.3fZ").to_string(),
            )),
            memos,
            avatars,
            seed_demo_backfilled,
        };
        // manifest 存量是导入时落下的模型序列化（原生形）；
        // 旧版本写下的原文存量经迁移通道宽容解析兜底。无存
        // 量时为空清单原生形——旧的数组回退字符串
        // （refactor_remove_compat §2.12 双形）随第五步退役。
        let manifest = self
            .meta("manifest_json")?
            .and_then(|s| moment_core::manifest_parse_lenient(&s))
            .unwrap_or_default();

        let quarantine = self.meta("quarantine_json")?;
        let quarantine = quarantine
            .as_deref()
            .map(str::trim)
            .filter(|q| !q.is_empty() && *q != "[]");
        // 原子落盘（audit_perf_data_20261130 F9）：
        // 先写同目录 .tmp 再 rename 替换——旧形态直
        // 写最终路径，写半被杀留同名残包：占导出保留
        // 3 份的名额、可被误分享（恢复时校验会拒、数
        // 据安全，但用户先见坏包）。tmp 名以 .tmp 结
        // 尾，不匹配保留回收的「备份前缀 + .zip」名
        // 序口径；写/rename 失败顺手清 tmp 再报。
        // 流式写出（impl_backup_streaming_write）：
        // ZIP 直落 .tmp 文件，附件经 SqliteAttachment
        // Source 的 BLOB 增量读逐块压入——峰值内存与
        // 附件总量、最大单附件均解耦（旧形态：全表附
        // 件先装内存图、再整包构建字节，两份随包大小
        // 线性的驻留同存，实测 120MiB 包导出峰值增量
        // 157MiB）。
        let tmp_path = zip_path.with_extension("zip.tmp");
        let write_outcome = (|| -> Result<()> {
            let file = std::fs::File::create(&tmp_path)?;
            let mut source = SqliteAttachmentSource::load(&self.conn)?;
            let mut out = moment_core::write_backup_zip_to(
                std::io::BufWriter::new(file),
                &backup,
                &manifest,
                quarantine,
                &mut source,
            )?;
            out.flush()?;
            Ok(())
        })();
        if let Err(e) = write_outcome {
            let _ = std::fs::remove_file(&tmp_path);
            return Err(e);
        }
        if let Err(e) = std::fs::rename(&tmp_path, zip_path) {
            let _ = std::fs::remove_file(&tmp_path);
            return Err(e.into());
        }
        Ok(())
    }

    fn meta(&self, key: &str) -> Result<Option<String>> {
        let mut stmt = self.conn.prepare("SELECT value FROM meta WHERE key = ?1")?;
        let mut rows = stmt.query(params![key])?;
        match rows.next()? {
            Some(row) => Ok(Some(row.get(0)?)),
            None => Ok(None),
        }
    }

    pub fn get_meta(&self, key: &str) -> Result<Option<String>> {
        self.meta(key)
    }

    pub fn set_meta(&mut self, key: &str, value: &str) -> Result<()> {
        let tx = self.conn.transaction()?;
        Self::set_meta_tx(&tx, key, value)?;
        tx.commit()?;
        Ok(())
    }

    /// 删除一个 meta 键（不存在即无操作）：种子欠账
    /// 旗的清除面（收口后不留旗）。
    pub fn remove_meta(&mut self, key: &str) -> Result<()> {
        let tx = self.conn.transaction()?;
        tx.execute("DELETE FROM meta WHERE key = ?1", params![key])?;
        tx.commit()?;
        Ok(())
    }

    fn set_meta_tx(conn: &Connection, key: &str, value: &str) -> Result<()> {
        conn.execute(
            "INSERT OR REPLACE INTO meta (key, value) VALUES (?1, ?2)",
            params![key, value],
        )?;
        Ok(())
    }

    /// 单篇写入（FTS 行先删后插——insert_memo 的 FTS 前置
    /// 条件是整表已清，单行路径不成立，故此处独立处理）。
    fn upsert_memo_tx(conn: &Connection, memo: &Memo) -> Result<()> {
        let id_text = memo.id.to_string();
        conn.execute("DELETE FROM memos_fts WHERE id = ?1", params![id_text])?;
        Self::insert_memo(conn, memo)
    }

    /// 单行更新（一篇的新增/修改），自带事务。
    pub fn upsert_memo(&mut self, memo: &Memo) -> Result<()> {
        let tx = self.conn.transaction()?;
        Self::upsert_memo_tx(&tx, memo)?;
        tx.commit()?;
        Ok(())
    }

    /// 单行删除（备忘行 + FTS 行），自带事务。删除
    /// 落定的同一事务内顺带回收孤儿附件（fix_
    /// orphan_attachment_gc，用户 2026-11-30 裁
    /// 定）：这是全库唯一的定删漏斗——撤销窗结束
    /// commit、启动再水化过期真删、桥/救援永删
    /// （经 commitPendingDeletion 同路）与直删都
    /// 只经本函数，回收在此单点即全覆盖，不许在
    /// 任一调用方另补。回收口径见 reclaim_orphans
    /// _tx。删除前该篇的引用随行删除一并消失，扫
    /// 描在同事务内读到的恒是删后全库。
    pub fn remove_memo(&mut self, id_text: &str) -> Result<ReclaimStats> {
        let tx = self.conn.transaction()?;
        tx.execute("DELETE FROM memos WHERE id_text = ?1", params![id_text])?;
        tx.execute("DELETE FROM memos_fts WHERE id = ?1", params![id_text])?;
        let stats = Self::reclaim_orphans_tx(&tx)?;
        tx.commit()?;
        Ok(stats)
    }

    /// 孤儿回收子程（remove_memo 同事务快路与
    /// reclaim_orphans 独立兜底扫的唯一实现——
    /// 两路同归此点，不许各写一份）：全库扫描口
    /// 径——不只看刚删篇的附件，历史存量孤儿
    /// （旧版本定删从不回收、导入带入的未引用附
    /// 件、编辑内删块/换图滞留的失引字节）一并
    /// 清掉；死篇头像条目（avatars_json 键不在
    /// 存续篇集内）同程摘除。
    /// 判据：附件 id（attachments 字节行 ∪
    /// manifest 清单条目）被任一**存续行**（含待
    /// 删行——撤销窗内可恢复，引用照常保留）经
    /// core 普查单点（attachment_refs_in_memo_
    /// json）引用即保留；零引用才同摘字节行与清
    /// 单条目（两面同事务，不许只改一面）。
    /// 防误伤构造（feat_orphan_reclamation）：
    /// 引用扫描同事务内**双读**——同一扫描闭包
    /// 独立跑两遍，（引用集，存续集）须逐值一
    /// 致才动刀；任一遍未成（坏行）或两遍不一
    /// 致 → skipped 零回收（判据不全/不稳时误
    /// 删的代价是活数据丢失，不回收的代价仅为
    /// 字节滞留待下次）。
    /// 失败口径：清单不可宽容解析 → skipped 零
    /// 回收；avatars_json 不可解析为对象 → 仅头
    /// 像面跳过（avatars_skipped）；回收写本身
    /// 失败则 Err 上抛、整事务回滚（删除随之失
    /// 败、由调用方既有的保留登记/重 arm 自愈路
    /// 收口），绝不留半回收态。
    fn reclaim_orphans_tx(conn: &Connection) -> Result<ReclaimStats> {
        // 1) 引用扫描（删后全库逐行）：附件引用
        //    集与存续篇 id 集同遍产出；坏行回
        //    None（判据未成）。
        let scan = |conn: &Connection| -> Result<
            Option<(
                std::collections::BTreeSet<String>,
                std::collections::BTreeSet<String>,
            )>,
        > {
            let mut referenced: std::collections::BTreeSet<String> =
                std::collections::BTreeSet::new();
            let mut stmt =
                conn.prepare("SELECT memo_json FROM memos")?;
            let rows = stmt
                .query_map([], |r| r.get::<_, String>(0))?;
            for row in rows {
                let raw = row?;
                let value: serde_json::Value =
                    match serde_json::from_str(&raw) {
                        Ok(v) => v,
                        Err(_) => return Ok(None),
                    };
                referenced.extend(
                    moment_core::attachment_refs_in_memo_json(
                        &value,
                    ),
                );
            }
            let mut live_ids: std::collections::BTreeSet<String> =
                std::collections::BTreeSet::new();
            let mut stmt =
                conn.prepare("SELECT id_text FROM memos")?;
            let rows = stmt
                .query_map([], |r| r.get::<_, String>(0))?;
            for row in rows {
                live_ids.insert(row?);
            }
            Ok(Some((referenced, live_ids)))
        };
        // 双读对账：两遍逐值一致才动刀。
        let pass_a = scan(conn)?;
        let pass_b = scan(conn)?;
        let (referenced, live_ids) = match (pass_a, pass_b) {
            (Some(a), Some(b)) if a == b => a,
            _ => {
                return Ok(ReclaimStats {
                    skipped: true,
                    ..Default::default()
                });
            }
        };
        // 2) 清单读出：无存量视为空清单；有存量而
        //    不可宽容解析 → skipped（名册形态不明
        //    时动字节必与名册打架）。
        let manifest_raw: Option<String> = conn
            .query_row(
                "SELECT value FROM meta WHERE key = 'manifest_json'",
                [],
                |r| r.get(0),
            )
            .optional()?;
        let mut manifest = match &manifest_raw {
            None => moment_core::Manifest::default(),
            Some(raw) => match moment_core::manifest_parse_lenient(raw) {
                Some(m) => m,
                None => {
                    return Ok(ReclaimStats {
                        skipped: true,
                        ..Default::default()
                    });
                }
            },
        };
        // 3) 字节行清单（只取长度、不载字节本体）。
        let mut row_bytes: BTreeMap<String, u64> = BTreeMap::new();
        {
            let mut stmt = conn.prepare(
                "SELECT id, length(data) FROM attachments",
            )?;
            let rows = stmt.query_map([], |r| {
                Ok((r.get::<_, String>(0)?, r.get::<_, i64>(1)?))
            })?;
            for row in rows {
                let (id, len) = row?;
                row_bytes.insert(id, len.max(0) as u64);
            }
        }
        // 4) 孤儿集 = （字节行 ∪ 清单条目）− 引用集。
        let mut orphans: Vec<String> = row_bytes
            .keys()
            .chain(manifest.attachments.keys())
            .filter(|id| !referenced.contains(*id))
            .cloned()
            .collect::<std::collections::BTreeSet<_>>()
            .into_iter()
            .collect();
        orphans.sort();
        // 5) 两面同摘：字节行逐个删、清单条目逐个
        //    摘除后整表回写（同事务）。
        let mut bytes: u64 = 0;
        let mut manifest_dirty = false;
        for id in &orphans {
            conn.execute(
                "DELETE FROM attachments WHERE id = ?1",
                params![id],
            )?;
            if let Some(len) = row_bytes.get(id) {
                bytes += len;
            }
            if manifest.attachments.remove(id).is_some() {
                manifest_dirty = true;
            }
        }
        if manifest_dirty {
            conn.execute(
                "INSERT OR REPLACE INTO meta (key, value) \
                 VALUES ('manifest_json', ?1)",
                params![serde_json::to_string(&manifest)?],
            )?;
        }
        // 6) 死篇头像条目摘除（feat_orphan_
        //    reclamation）：avatars_json 以备忘
        //    id 为键——持引篇行已不存在的条目是
        //    记录级孤儿（旧形态定删从不摘、永久
        //    滞留）。判据与附件面同源（双读确证
        //    的存续集）；存量不可解析为对象 →
        //    头像面单独跳过、原样保留（avatars_
        //    skipped），不连坐附件面。空映射回
        //    落 "null"（set_avatar 的缺省表示）。
        let mut avatars: usize = 0;
        let mut avatar_bytes: u64 = 0;
        let mut avatars_skipped = false;
        let avatars_raw: Option<String> = conn
            .query_row(
                "SELECT value FROM meta \
                 WHERE key = 'avatars_json'",
                [],
                |r| r.get(0),
            )
            .optional()?;
        if let Some(raw) = &avatars_raw {
            match serde_json::from_str::<serde_json::Value>(raw) {
                Ok(serde_json::Value::Object(mut map)) => {
                    let dead_keys: Vec<String> = map
                        .keys()
                        .filter(|k| !live_ids.contains(*k))
                        .cloned()
                        .collect();
                    if !dead_keys.is_empty() {
                        for k in &dead_keys {
                            if let Some(v) = map.remove(k) {
                                avatars += 1;
                                avatar_bytes +=
                                    serde_json::to_string(&v)
                                        .map(|s| s.len() as u64)
                                        .unwrap_or(0);
                            }
                        }
                        let json = if map.is_empty() {
                            "null".to_string()
                        } else {
                            serde_json::to_string(
                                &serde_json::Value::Object(map),
                            )?
                        };
                        conn.execute(
                            "INSERT OR REPLACE INTO meta \
                             (key, value) \
                             VALUES ('avatars_json', ?1)",
                            params![json],
                        )?;
                    }
                }
                // "null" 是缺省表示（无条目），
                // 非对象/不可解析一律判据不全。
                Ok(serde_json::Value::Null) => {}
                _ => avatars_skipped = true,
            }
        }
        Ok(ReclaimStats {
            ids: orphans,
            bytes,
            skipped: false,
            avatars,
            avatar_bytes,
            avatars_skipped,
        })
    }

    /// 孤儿兜底扫（feat_orphan_reclamation）：
    /// 不删任何备忘，只回收已失引用的附件字节/
    /// 清单条目与死篇头像条目——回收子程与
    /// remove_memo 同事务快路共用同一实现
    /// （reclaim_orphans_tx），触发面独立：编
    /// 辑内删块/删图/换图、画廊删项等只改备忘
    /// 内容的路径不经定删漏斗，其失引字节靠本
    /// 扫（启动/低频由端侧调度）收口，不再等下
    /// 一次定删顺带。判据/防误伤/失败口径与回
    /// 收子程注释一致（双读一致才动刀、判不准
    /// 零回收）。
    pub fn reclaim_orphans(&mut self) -> Result<ReclaimStats> {
        let tx = self.conn.transaction()?;
        let stats = Self::reclaim_orphans_tx(&tx)?;
        tx.commit()?;
        Ok(stats)
    }

    /// 逐篇内容哈希（id 文本形 → memo_json 的 FNV-1a）：
    /// 迁移对账与差量同步的共同口径。
    pub fn memo_hashes(&self) -> Result<Vec<(String, u64)>> {
        let mut stmt = self.conn.prepare("SELECT id_text, memo_json FROM memos")?;
        let rows = stmt.query_map([], |r| {
            Ok((r.get::<_, String>(0)?, r.get::<_, String>(1)?))
        })?;
        let mut out = Vec::new();
        for row in rows {
            let (id, json) = row?;
            out.push((id, fnv1a_64(json.as_bytes())));
        }
        Ok(out)
    }

    /// 规范域逐篇哈希（全库聚合哈希的唯一域定义）：
    /// 域 = 可恢复的活库——与 export_backup 的收录
    /// 域恒等（同 export 的 Memo 解析口径）：deletedAt
    /// 在位的待删项不入域（撤销窗口内备忘不进 ZIP、
    /// 恢复后亦不复现，入域则任何在待删窗内取的哈
    /// 希都永不可达）；解析不过的坏行不入域（导出
    /// 只随包附 quarantine、不作备忘入包）。逐篇哈
    /// 希仍对存储原文 JSON 计算——无待删/坏行时与
    /// memo_hashes 逐值恒等，存量哈希含义不变。
    pub fn active_memo_hashes(&self) -> Result<Vec<(String, u64)>> {
        let mut stmt = self.conn.prepare("SELECT id_text, memo_json FROM memos")?;
        let rows = stmt.query_map([], |r| {
            Ok((r.get::<_, String>(0)?, r.get::<_, String>(1)?))
        })?;
        let mut out = Vec::new();
        for row in rows {
            let (id, json) = row?;
            match serde_json::from_str::<Memo>(&json) {
                Ok(m) if m.deleted_at.is_none() => {
                    out.push((id, fnv1a_64(json.as_bytes())));
                }
                _ => {}
            }
        }
        Ok(out)
    }

    /// 全库聚合哈希（规范域 = active_memo_hashes，
    /// 即随快照铸造/恢复对账/桥读数三方同源的唯一
    /// 定义点；聚合算法仍为自由函数 library_hash）。
    pub fn library_hash(&self) -> Result<u64> {
        Ok(library_hash(&self.active_memo_hashes()?))
    }

    /// 收缩安全闸的绝对下限：差集删除 ≤ 本值恒放行
    /// （小库全量收敛与归一隔离的少量掉篇不被误拦）；
    /// 超过本值且过半才触发拒绝（见 sync_library）。
    const SHRINK_GATE_ABS: usize = 8;

    /// 全量收敛同步（加载收敛/归一写回专用）：应用侧给
    /// 全量快照，本函数按逐篇哈希差量落库——内容未变的
    /// 篇零写入，变化的单行 upsert，快照里消失的删除；
    /// avatars 与归一版本戳同事务更新。
    /// 差集删除的调用方登记（B-7 根治）：本函数是差集
    /// 删除的唯一保留点，调用方只有三处——worker
    /// cmd_save_sync（save_full 加载收敛，全库真值由加
    /// 载链构造）、renormalize_library（经记账形
    /// sync_library_accounted，差集 = 隔离记账删除）、
    /// 测试。编辑保存链不经本函数：单
    /// 篇变更走 apply_memo_delta，删除由调用方显式透
    /// 传，不靠差集反推。差集删除带收缩安全闸（见函数
    /// 体），异常收缩整笔拒绝。
    /// extra_meta 与 replace_library 同形：调用方的库级
    /// 戳记（has_library/纪元）随本事务同笔落盘
    /// （audit_perf_data_20261130 F8）——旧形态由 worker
    /// 在 sync 提交后另起 set_meta 两笔补盖，两笔间被杀
    /// 即出现「内容新、戳记旧」，纪元门据此判旧强制重迁，
    /// dual 口径下还可能把最后一笔保存向下收敛掉。
    pub fn sync_library(
        &mut self,
        backup: &BackupFile,
        extra_meta: &[(&str, &str)],
    ) -> Result<SyncStats> {
        self.sync_library_accounted(backup, extra_meta, 0)
    }

    /// sync_library 的记账删除形（C3-4/5 交叉根治）：
    /// accounted_deletes = 差集删除中已被调用方逐篇记账
    /// 的篇数（renormalize 隔离坏篇：原文已落 quarantine，
    /// 删除有账可查）。收缩闸只对未记账删除下判——旧形
    /// 态下坏篇过半的库 renormalize 写回被闸整笔拒绝、
    /// 戳永不升、每冷启复现（B-4 自锁的闸侧变体）。
    /// accounted 只许由库内机制（renormalize）传入，外部
    /// 快照提交恒走 sync_library 的 0 记账。
    fn sync_library_accounted(
        &mut self,
        backup: &BackupFile,
        extra_meta: &[(&str, &str)],
        accounted_deletes: usize,
    ) -> Result<SyncStats> {
        let existing: std::collections::HashMap<String, u64> =
            self.memo_hashes()?.into_iter().collect();
        let mut seen: std::collections::HashSet<String> = std::collections::HashSet::new();
        for memo in &backup.memos {
            seen.insert(memo.id.to_string());
        }
        // 收缩安全闸（B-7 根治）：差集删除只在本全量收
        // 敛路径可达，而全量提交方必须是全库真值持有者
        // （加载收敛/归一写回）。提交相对库内异常收缩 =
        // 提交方快照不可信（部分加载/竞态收缩），整笔拒
        // 绝、库零改动：空快照对非空库恒拒；差集删除过
        // 半且绝对量 > 8 亦拒（小库与归一隔离的少量掉篇
        // 在下限内放行）。删除的正道是调用方经
        // apply_memo_delta 显式透传 delete，不靠差集反推。
        let would_delete = existing.keys().filter(|id| !seen.contains(*id)).count();
        // 记账删除不入闸判（见 sync_library_accounted）：
        // 全篇记账隔离时空提交亦放行（库收敛为空、原文
        // 全在 quarantine，非快照事故）。
        let unaccounted = would_delete.saturating_sub(accounted_deletes);
        let refuse = (!existing.is_empty()
            && backup.memos.is_empty()
            && accounted_deletes < existing.len())
            || (unaccounted > Self::SHRINK_GATE_ABS
                && unaccounted * 2
                    > existing.len().saturating_sub(accounted_deletes));
        if refuse {
            return Err(StoreError::SyncShrinkRefused {
                existing: existing.len(),
                submitted: backup.memos.len(),
                would_delete,
            });
        }
        let mut stats = SyncStats::default();
        let tx = self.conn.transaction()?;
        seen.clear();
        for memo in &backup.memos {
            let id_text = memo.id.to_string();
            seen.insert(id_text.clone());
            let json = serde_json::to_string(memo)?;
            let h = fnv1a_64(json.as_bytes());
            match existing.get(&id_text) {
                Some(&old) if old == h => stats.unchanged += 1,
                _ => {
                    Self::upsert_memo_tx(&tx, memo)?;
                    stats.upserted += 1;
                }
            }
        }
        for id_text in existing.keys() {
            if !seen.contains(id_text) {
                tx.execute("DELETE FROM memos WHERE id_text = ?1", params![id_text])?;
                tx.execute("DELETE FROM memos_fts WHERE id = ?1", params![id_text])?;
                stats.deleted += 1;
            }
        }
        let avatars_json = backup
            .avatars
            .as_ref()
            .map(|a| a.to_string())
            .unwrap_or_else(|| "null".to_string());
        Self::set_meta_tx(&tx, "avatars_json", &avatars_json)?;
        Self::set_meta_tx(&tx, "normalize_version", &NORMALIZE_VERSION.to_string())?;
        for (k, v) in extra_meta {
            Self::set_meta_tx(&tx, k, v)?;
        }
        // 种子收口单调盖戳（与 swap_library 同纪律的
        // 弱形态）：模型已收口才落戳，永不因一次未收
        // 口的写回清掉既有戳（收口是单向状态）。
        if backup.seed_demo_backfilled {
            Self::set_meta_tx(&tx, SEED_DEMO_BACKFILL_KEY, "1")?;
        }
        tx.commit()?;
        Ok(stats)
    }

    /// 单篇差量落库（B-1/B-7 根治后编辑保存链的存储落
    /// 点）：至多一篇 upsert 或一篇 delete + 信封 meta，
    /// 同一事务。成本只随变更篇大小走，与库规模无关——
    /// 取代旧热路径「整库快照 → sync_library 全表哈希比
    /// 对」的全量形态。
    /// - upsert：单行写入（upsert_memo_tx，FTS 同步维护）。
    /// - delete：调用方显式透传的删除——行 + FTS 行删除
    ///   与孤儿回收（reclaim_orphans_tx）同事务，与
    ///   remove_memo 的定删漏斗同实现，不靠差集反推。
    /// - avatars_json：Some 时整值落 meta（信封变更专用
    ///   笔，如头像设置）；delete 笔不传——删篇的死头像
    ///   条目由回收子程按存续集摘除，传应用侧旧值反而
    ///   会把已摘条目写回。
    /// - 归一戳/extra_meta/种子收口戳与 sync_library 同
    ///   纪律同事务落盘（F8）。
    /// 返回 delete 笔的回收统计（无 delete 时 None）。
    pub fn apply_memo_delta(
        &mut self,
        upsert: Option<&Memo>,
        delete: Option<&str>,
        avatars_json: Option<&str>,
        seed_backfilled: bool,
        extra_meta: &[(&str, &str)],
    ) -> Result<Option<ReclaimStats>> {
        let tx = self.conn.transaction()?;
        let mut reclaim = None;
        if let Some(memo) = upsert {
            Self::upsert_memo_tx(&tx, memo)?;
        }
        if let Some(id_text) = delete {
            tx.execute("DELETE FROM memos WHERE id_text = ?1", params![id_text])?;
            tx.execute("DELETE FROM memos_fts WHERE id = ?1", params![id_text])?;
            reclaim = Some(Self::reclaim_orphans_tx(&tx)?);
        }
        if let Some(a) = avatars_json {
            Self::set_meta_tx(&tx, "avatars_json", a)?;
        }
        Self::set_meta_tx(&tx, "normalize_version", &NORMALIZE_VERSION.to_string())?;
        for (k, v) in extra_meta {
            Self::set_meta_tx(&tx, k, v)?;
        }
        if seed_backfilled {
            Self::set_meta_tx(&tx, SEED_DEMO_BACKFILL_KEY, "1")?;
        }
        tx.commit()?;
        Ok(reclaim)
    }

    /// 整库替换（导入/迁移共用）：单事务清 memos+FTS →
    /// 逐篇插入 → manifest/avatars/归一戳 + extra_meta 落
    /// meta。附件表不动（Web 口径附件留文件式存储）。
    pub fn replace_library(
        &mut self,
        backup: &BackupFile,
        manifest_json: Option<&str>,
        extra_meta: &[(&str, &str)],
    ) -> Result<()> {
        let tx = self.conn.transaction()?;
        tx.execute_batch("DELETE FROM memos; DELETE FROM memos_fts;")?;
        for memo in &backup.memos {
            Self::insert_memo(&tx, memo)?;
        }
        if let Some(m) = manifest_json {
            Self::set_meta_tx(&tx, "manifest_json", m)?;
        }
        let avatars_json = backup
            .avatars
            .as_ref()
            .map(|a| a.to_string())
            .unwrap_or_else(|| "null".to_string());
        Self::set_meta_tx(&tx, "avatars_json", &avatars_json)?;
        Self::set_meta_tx(&tx, "normalize_version", &NORMALIZE_VERSION.to_string())?;
        for (k, v) in extra_meta {
            Self::set_meta_tx(&tx, k, v)?;
        }
        // 种子收口单调盖戳（同 sync_library 口径）。
        if backup.seed_demo_backfilled {
            Self::set_meta_tx(&tx, SEED_DEMO_BACKFILL_KEY, "1")?;
        }
        tx.commit()?;
        Ok(())
    }

    /// 开库整库重归一（方案 (b) 的开库半段）：meta 的
    /// normalize_version 低于 NORMALIZE_VERSION 时，把全
    /// 库以 Value 形态过 core::migrate 的**逐篇**归一通道
    /// （[`moment_core::normalize_stock_value`]，与加载路
    /// 径 `list_memos_tolerant` 的隔离语义同源同键）：
    /// 单篇结构坏行整篇隔离保全（原文先落 meta
    /// `quarantine_json`，再写回收敛），好篇归一后差量
    /// 写回并升戳。一篇坏行不再整库判死（B-4 根治：旧
    /// 形态走严格列表 + 整包归一 + 篇数守恒校验，坏行使
    /// 本函数恒 Err、升戳永败、每个冷启必复现）。返回
    /// 变更账（0 变更 = 已是现行版本或归一无变更，只升
    /// 戳）。写回经 sync_library：其以 backup.avatars 覆
    /// 写 avatars_json，故须把现行头像带回 backup，防
    /// 写回清头像（renormalize_preserves_avatars 锁）。
    pub fn renormalize_library(&mut self) -> Result<RenormalizeOutcome> {
        let cur: u32 = self
            .meta("normalize_version")?
            .and_then(|s| s.parse().ok())
            .unwrap_or(0);
        if cur >= NORMALIZE_VERSION {
            return Ok(RenormalizeOutcome::default());
        }
        // 原始行（导出序 = 创建时间正序，与旧严格列表同
        // 序）：逐行以 Value 读——归一作用于模型解析前
        // 的原文，旧形行（数值时间戳等）在此可救；JSON
        // 文本不可解析者整串作字符串条目隔离（与
        // list_memos_tolerant_impl 的条目形态一致）。
        let raw_rows: Vec<String> = {
            let mut stmt = self
                .conn
                .prepare("SELECT memo_json FROM memos ORDER BY created_ms ASC")?;
            let rows = stmt.query_map([], |r| r.get::<_, String>(0))?;
            rows.collect::<std::result::Result<_, _>>()?
        };
        if raw_rows.is_empty() {
            self.set_meta("normalize_version", &NORMALIZE_VERSION.to_string())?;
            return Ok(RenormalizeOutcome::default());
        }
        let mut entries: Vec<serde_json::Value> = Vec::with_capacity(raw_rows.len());
        let mut quarantined: Vec<serde_json::Value> = Vec::new();
        for raw in &raw_rows {
            match serde_json::from_str::<serde_json::Value>(raw) {
                Ok(v) => entries.push(v),
                Err(_) => quarantined.push(serde_json::Value::String(raw.clone())),
            }
        }
        let mut value = serde_json::json!({ "version": 2, "memos": entries });
        let outcome = moment_core::normalize_stock_value(&mut value);
        // 文本不可解析行的收敛同样是变更（行将离开主库、
        // 原文进隔离区），计入变更账以驱动写回。
        let changes = outcome.stats.total_changes() + quarantined.len();
        quarantined.extend(outcome.quarantined.iter().cloned());
        if changes == 0 {
            self.set_meta("normalize_version", &NORMALIZE_VERSION.to_string())?;
            return Ok(RenormalizeOutcome::default());
        }
        // 隔离原文先落盘保全，才可写回收敛（normalize_
        // stock_value 的调用契约）；合并去重使中途失败后
        // 的重试不重复堆积。
        if !quarantined.is_empty() {
            let existing = self.meta("quarantine_json")?;
            let (merged, _) =
                moment_core::merge_quarantine(existing.as_deref(), &quarantined);
            self.set_meta("quarantine_json", &merged)?;
        }
        let mut backup: BackupFile = serde_json::from_value(value)?;
        backup.avatars = self
            .meta("avatars_json")?
            .and_then(|s| serde_json::from_str::<serde_json::Value>(&s).ok())
            .filter(|v| !v.is_null());
        let n_quarantined = quarantined.len();
        // 写回差集 = 隔离收敛（原文已落 quarantine 记账），
        // 按记账删除过收缩闸——坏篇过半亦收敛升戳，不自锁。
        let accounted = raw_rows.len().saturating_sub(backup.memos.len());
        self.sync_library_accounted(&backup, &[], accounted)?;
        Ok(RenormalizeOutcome {
            changes,
            quarantined: n_quarantined,
        })
    }

    /// 开库归一（双端开库单点，C3-4）：renormalize_library
    /// 的降级形——失败不阻断开库（坏篇已逐篇隔离，残余
    /// 失败只随报告带回记 Diag、戳未升下个冷启重试）。
    /// Web Worker cmd_init 与原生 ffi open 共用本单点，
    /// 开库归一口径不再双端分叉（旧形态 ffi open 不归一）。
    /// 只读句柄不调用本函数（归一是写面）。
    pub fn renormalize_on_open(&mut self) -> RenormalizeReport {
        match self.renormalize_library() {
            Ok(outcome) => RenormalizeReport {
                outcome,
                error: None,
            },
            Err(e) => RenormalizeReport {
                outcome: RenormalizeOutcome::default(),
                error: Some(e.to_string()),
            },
        }
    }
}

#[cfg(test)]
mod avatar_tests {
    use super::*;

    #[test]
    fn avatar_roundtrip_and_meta_key() {
        let mut store = Store::open_in_memory().unwrap();
        // 空库：无头像、全量为空。
        assert_eq!(store.get_avatar("m1").unwrap(), None);
        assert!(store.avatars_map().unwrap().is_empty());

        // 写入两篇（data URL 形，与 Web 写入方同口径）。
        store
            .set_avatar("m1", Some(b"data:image/png;base64,AAA".to_vec()))
            .unwrap();
        store
            .set_avatar("m2", Some(b"data:image/jpeg;base64,BBB".to_vec()))
            .unwrap();
        assert_eq!(
            store.get_avatar("m1").unwrap().as_deref(),
            Some(b"data:image/png;base64,AAA".as_slice())
        );
        let map = store.avatars_map().unwrap();
        assert_eq!(map.len(), 2);
        assert_eq!(map["m2"], "data:image/jpeg;base64,BBB");

        // 落点锁：与导入/导出同一 meta 键、对象形 JSON。
        let raw = store.get_meta("avatars_json").unwrap().unwrap();
        let v: serde_json::Value = serde_json::from_str(&raw).unwrap();
        assert_eq!(v["m1"], "data:image/png;base64,AAA");

        // 覆盖一篇不扰另一篇；删除一篇只删该篇。
        store
            .set_avatar("m1", Some(b"data:image/png;base64,CCC".to_vec()))
            .unwrap();
        store.set_avatar("m2", None).unwrap();
        assert_eq!(
            store.get_avatar("m1").unwrap().as_deref(),
            Some(b"data:image/png;base64,CCC".as_slice())
        );
        assert_eq!(store.get_avatar("m2").unwrap(), None);

        // 删空后回落 "null"（整包导入的缺省表示）。
        store.set_avatar("m1", None).unwrap();
        assert_eq!(
            store.get_meta("avatars_json").unwrap().as_deref(),
            Some("null")
        );

        // 非 UTF-8 字节报错且不落库。
        assert!(store.set_avatar("m3", Some(vec![0xFF, 0xFE])).is_err());
        assert_eq!(store.get_avatar("m3").unwrap(), None);
    }

    #[test]
    fn avatar_survives_export_import() {
        // 导出 ZIP 的 memos.json 须带 avatars 对象（Web 互通）。
        let dir = std::env::temp_dir().join(format!(
            "moment-avatar-test-{}",
            std::process::id()
        ));
        std::fs::create_dir_all(&dir).unwrap();
        let zip_path = dir.join("out.zip");
        let mut store = Store::open_in_memory().unwrap();
        store
            .set_avatar("m9", Some(b"data:image/png;base64,ZZZ".to_vec()))
            .unwrap();
        store.export_backup(&zip_path).unwrap();

        let bytes = std::fs::read(&zip_path).unwrap();
        let (pkg, _mig) = parse_migrated_collect(&bytes);
        assert_eq!(
            pkg.backup.avatars.as_ref().unwrap()["m9"],
            "data:image/png;base64,ZZZ"
        );

        // 再导入到新库，头像经整包通道回到同一 meta 键。
        let mut store2 = Store::open_in_memory().unwrap();
        store2.import_backup(&zip_path).unwrap();
        assert_eq!(
            store2.get_avatar("m9").unwrap().as_deref(),
            Some(b"data:image/png;base64,ZZZ".as_slice())
        );
        std::fs::remove_dir_all(&dir).ok();
    }

    /// 暂存残留检查：目录内不得留 .moment-import-staging-*。
    fn assert_no_staging_left(dir: &Path) {
        let left: Vec<String> = std::fs::read_dir(dir)
            .unwrap()
            .filter_map(|e| e.ok())
            .map(|e| e.file_name().to_string_lossy().into_owned())
            .filter(|n| n.starts_with(".moment-import-staging-"))
            .collect();
        assert!(left.is_empty(), "staging dirs left behind: {left:?}");
    }

    #[test]
    fn oversize_package_imports_via_standard_entry() {
        // 无体积门在 storage 入口的接线锁（fix_backup_
        // zip_cap §六）：单附件 51MiB（越旧单文件限）的包
        // 经标准 import_backup 直接导入、附件逐字节落库、
        // 计账如实、暂存区事后无残留。旧分级形态下本包只
        // 能走自产专用面——该面已随裁定整组退役。
        use std::collections::BTreeMap;
        let dir = std::env::temp_dir().join(format!(
            "moment-oversize-import-test-{}",
            std::process::id()
        ));
        std::fs::create_dir_all(&dir).unwrap();
        let zip_path = dir.join("snap.zip");
        let backup = moment_core::BackupFile {
            version: 2,
            exported_at: None,
            memos: Vec::new(),
            avatars: None,
            seed_demo_backfilled: false,
        };
        let mut meta = BTreeMap::new();
        meta.insert(
            "big".to_string(),
            moment_core::AttachmentMeta {
                name: "big.bin".to_string(),
                mime: "application/octet-stream".to_string(), ..Default::default() },
        );
        let manifest = moment_core::Manifest {
            version: 1,
            attachments: meta,
        };
        let payload = vec![9u8; 51 * 1024 * 1024];
        let mut files = BTreeMap::new();
        files.insert("big".to_string(), payload.clone());
        let bytes = moment_core::write_backup_zip_to(
            std::io::Cursor::new(Vec::new()),
            &backup,
            &manifest,
            None,
            &mut files,
        )
        .unwrap()
        .into_inner();
        std::fs::write(&zip_path, &bytes).unwrap();

        let mut store = Store::open_in_memory().unwrap();
        let (stats, _mig) = store
            .import_backup(&zip_path)
            .expect("standard import must accept an oversize package");
        assert_eq!(stats.attachments, 1);
        assert!(stats.expanded_bytes > 51 * 1024 * 1024);
        assert_eq!(
            store.attachment_data("big").unwrap().as_deref(),
            Some(payload.as_slice())
        );
        assert_no_staging_left(&dir);
        std::fs::remove_dir_all(&dir).ok();
    }

    #[test]
    fn failed_import_leaves_library_untouched() {
        // validate-then-swap + 暂存隔离锁：附件中途损坏
        // （CRC 不符）的包导入失败，活库哈希与篇数逐值
        // 不动、暂存区无残留。
        use std::io::Write as _;
        let dir = std::env::temp_dir().join(format!(
            "moment-failed-import-test-{}",
            std::process::id()
        ));
        std::fs::create_dir_all(&dir).unwrap();

        let mut store = Store::open_in_memory().unwrap();
        let seed: Memo = serde_json::from_str(
            r#"{"id":"seed-1","createdAt":"2026-01-01T00:00:00.000Z","updatedAt":"2026-01-01T00:00:00.000Z","doc":[]}"#,
        )
        .unwrap();
        store.upsert_memo(&seed).unwrap();
        let hash_before = store.library_hash().unwrap();
        let count_before = store.memo_count().unwrap();

        // Stored 直存附件后翻转一字节（CRC 必不符）。
        let payload: Vec<u8> = (0..64 * 1024u32).map(|i| (i % 251) as u8).collect();
        let zip_path = dir.join("corrupt.zip");
        {
            let mut writer =
                zip::ZipWriter::new(std::fs::File::create(&zip_path).unwrap());
            let dopts = zip::write::SimpleFileOptions::default()
                .compression_method(zip::CompressionMethod::Deflated);
            let sopts = zip::write::SimpleFileOptions::default()
                .compression_method(zip::CompressionMethod::Stored);
            writer.start_file("memos.json", dopts).unwrap();
            writer
                .write_all(br#"{"version":2,"memos":[]}"#)
                .unwrap();
            writer.start_file("manifest.json", dopts).unwrap();
            writer
                .write_all(br#"{"version":1,"attachments":{}}"#)
                .unwrap();
            writer.start_file("attachments/a1", sopts).unwrap();
            writer.write_all(&payload).unwrap();
            writer.finish().unwrap();
        }
        let mut bytes = std::fs::read(&zip_path).unwrap();
        let pos = bytes
            .windows(256)
            .position(|w| w == &payload[..256])
            .expect("stored payload locatable");
        bytes[pos + 128] ^= 0xFF;
        std::fs::write(&zip_path, &bytes).unwrap();

        assert!(
            store.import_backup(&zip_path).is_err(),
            "crc-corrupt package must be rejected"
        );
        assert_eq!(store.library_hash().unwrap(), hash_before);
        assert_eq!(store.memo_count().unwrap(), count_before);
        assert_no_staging_left(&dir);
        std::fs::remove_dir_all(&dir).ok();
    }

    #[test]
    fn incomplete_attachment_package_rejected_library_untouched() {
        // B-2 覆盖门：manifest 声明 a1+a2、包内只有 a1
        // 条目——三条导入面（文件 / 字节落盘 / 字节计数）
        // 全拒，活库逐值不动；补齐 a2 后同包可导。
        use std::io::Write as _;
        let dir = std::env::temp_dir().join(format!(
            "moment-incomplete-import-test-{}",
            std::process::id()
        ));
        std::fs::create_dir_all(&dir).unwrap();
        let build = |entries: &[&str]| -> Vec<u8> {
            let mut buf = Vec::new();
            {
                let mut writer = zip::ZipWriter::new(std::io::Cursor::new(&mut buf));
                let opts = zip::write::SimpleFileOptions::default()
                    .compression_method(zip::CompressionMethod::Deflated);
                writer.start_file("memos.json", opts).unwrap();
                writer
                    .write_all(br#"{"version":2,"memos":[]}"#)
                    .unwrap();
                writer.start_file("manifest.json", opts).unwrap();
                writer
                    .write_all(
                        br#"{"version":1,"attachments":{"a1":{"name":"a1.bin","type":""},"a2":{"name":"a2.bin","type":""}}}"#,
                    )
                    .unwrap();
                for id in entries {
                    writer.start_file(format!("attachments/{id}"), opts).unwrap();
                    writer.write_all(format!("bytes-{id}").as_bytes()).unwrap();
                }
                let _ = writer.finish().unwrap();
            }
            buf
        };

        let mut store = Store::open_in_memory().unwrap();
        let seed: Memo = serde_json::from_str(
            r#"{"id":"seed-1","createdAt":"2026-01-01T00:00:00.000Z","updatedAt":"2026-01-01T00:00:00.000Z","doc":[]}"#,
        )
        .unwrap();
        store.upsert_memo(&seed).unwrap();
        let hash_before = store.library_hash().unwrap();

        let incomplete = build(&["a1"]);
        let zip_path = dir.join("incomplete.zip");
        std::fs::write(&zip_path, &incomplete).unwrap();
        let err = store.import_backup(&zip_path).unwrap_err().to_string();
        assert!(
            err.contains("incomplete") && err.contains("a2"),
            "file import must name the gap: {err}"
        );
        assert!(
            store.import_backup_bytes(&incomplete, true).is_err(),
            "bytes+store face must reject"
        );
        assert!(
            store.import_backup_bytes(&incomplete, false).is_err(),
            "bytes+count face must reject"
        );
        assert_eq!(store.library_hash().unwrap(), hash_before);
        assert_eq!(store.memo_count().unwrap(), 1);
        assert_no_staging_left(&dir);

        // 补齐后可导、附件逐 id 落库。
        let complete = build(&["a1", "a2"]);
        let (stats, _) = store.import_backup_bytes(&complete, true).unwrap();
        assert_eq!(stats.attachments, 2);
        assert_eq!(
            store.attachment_data("a2").unwrap().as_deref(),
            Some(b"bytes-a2".as_slice())
        );
        std::fs::remove_dir_all(&dir).ok();
    }

    #[test]
    fn bomb_package_imports_via_staging() {
        // 炸弹形包（小压缩包、高膨胀比、逻辑展开 ≥1GiB）
        // 按裁定正常导入完成：6 × 192MiB 零附件（deflate
        // 后整包仅约 1MiB 级）。内存有界的结构证据在 core
        // 层（sink 增量/落盘断言）；本测锁 storage 全链：
        // 暂存导入成功、计账 ≥1GiB、附件尺寸落库如实、
        // 暂存无残留。夹具与库都落在盘上（target 下），
        // 不走 /tmp tmpfs。
        use std::io::Write as _;
        const MIB: u64 = 1024 * 1024;
        let dir = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
            .join("../../target/test-storage-bomb")
            .join(format!("run-{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();
        let zip_path = dir.join("bomb.zip");
        {
            let mut writer =
                zip::ZipWriter::new(std::fs::File::create(&zip_path).unwrap());
            let opts = zip::write::SimpleFileOptions::default()
                .compression_method(zip::CompressionMethod::Deflated);
            writer.start_file("memos.json", opts).unwrap();
            writer
                .write_all(br#"{"version":2,"memos":[]}"#)
                .unwrap();
            writer.start_file("manifest.json", opts).unwrap();
            writer
                .write_all(br#"{"version":1,"attachments":{}}"#)
                .unwrap();
            let chunk = vec![0u8; MIB as usize];
            for i in 0..6 {
                writer
                    .start_file(format!("attachments/bomb{i}"), opts)
                    .unwrap();
                for _ in 0..192 {
                    writer.write_all(&chunk).unwrap();
                }
            }
            writer.finish().unwrap();
        }
        // 压缩包本体须远小于展开量（炸弹形前提）。
        let zip_len = std::fs::metadata(&zip_path).unwrap().len();
        assert!(
            zip_len < 16 * MIB,
            "bomb zip must stay small: {zip_len}"
        );

        let db_path = dir.join("bomb.db");
        let mut store = Store::open(&db_path).unwrap();
        let (stats, _mig) = store
            .import_backup(&zip_path)
            .expect("bomb-shaped package must import to completion");
        assert_eq!(stats.attachments, 6);
        assert!(
            stats.expanded_bytes >= 1024 * MIB,
            "expanded accounting must reach 1GiB: {}",
            stats.expanded_bytes
        );
        let one = store.attachment_data("bomb0").unwrap().unwrap();
        assert_eq!(one.len() as u64, 192 * MIB);
        drop(one);
        assert_no_staging_left(&dir);
        drop(store);
        std::fs::remove_dir_all(&dir).ok();
    }
}

#[cfg(test)]
mod quarantine_tests {
    use super::*;

    /// 逐篇容错：坏行隔离进 meta、好篇照常列出；重复
    /// 列出不重复堆积；严格路径仍对坏行抛错。
    #[test]
    fn tolerant_list_quarantines_bad_rows() {
        let store = Store::open_in_memory().unwrap();
        let good = r#"{"id":"m-good","title":"好篇","createdAt":"2026-01-01T00:00:00.000Z","updatedAt":"2026-01-01T00:00:00.000Z","doc":[]}"#;
        let bad = r#"{"id":123,"createdAt":5}"#;
        store
            .conn
            .execute(
                "INSERT INTO memos (id_json, id_text, title, pinned, created_ms, updated_ms, plain_text, memo_json) VALUES ('\"m-good\"', 'm-good', '好篇', 0, 1, 1, '', ?1)",
                params![good],
            )
            .unwrap();
        store
            .conn
            .execute(
                "INSERT INTO memos (id_json, id_text, title, pinned, created_ms, updated_ms, plain_text, memo_json) VALUES ('123', 'bad', '', 0, 2, 2, '', ?1)",
                params![bad],
            )
            .unwrap();

        // 严格路径本身仍抛错（容错是调用方选择，不下沉
        // 到严格列表语义里）。
        assert!(store.list_memos().is_err());

        let (memos, n) = store.list_memos_tolerant().unwrap();
        assert_eq!(memos.len(), 1);
        assert_eq!(n, 1);
        let q = store.get_meta("quarantine_json").unwrap().unwrap();
        let qv: serde_json::Value = serde_json::from_str(&q).unwrap();
        assert_eq!(qv.as_array().unwrap().len(), 1);
        // 条目为坏行原文的 JSON 值（与 migrate 隔离同形）。
        assert_eq!(qv[0]["id"], 123);

        // 再次列出：计数仍报 1（本次发现），隔离不膨胀。
        let (memos2, n2) = store.list_memos_tolerant().unwrap();
        assert_eq!(memos2.len(), 1);
        assert_eq!(n2, 1);
        let q2 = store.get_meta("quarantine_json").unwrap().unwrap();
        assert_eq!(q2, q);

        // 导出走容错且随包附 quarantine.json。
        let dir = std::env::temp_dir().join(format!(
            "moment-quarantine-test-{}",
            std::process::id()
        ));
        std::fs::create_dir_all(&dir).unwrap();
        let zip_path = dir.join("out.zip");
        store.export_backup(&zip_path).unwrap();
        let bytes = std::fs::read(&zip_path).unwrap();
        let text = String::from_utf8_lossy(&bytes);
        assert!(text.contains("quarantine.json"));
        std::fs::remove_dir_all(&dir).ok();
    }
}

#[cfg(test)]
mod renormalize_isolation_tests {
    use super::*;
    use serde_json::json;

    fn insert_raw(store: &Store, id_text: &str, created_ms: i64, raw: &str) {
        store
            .conn
            .execute(
                "INSERT INTO memos (id_json, id_text, title, pinned, created_ms, updated_ms, plain_text, memo_json) VALUES (?1, ?2, '', 0, ?3, ?3, '', ?4)",
                params![format!("\"{id_text}\""), id_text, created_ms, raw],
            )
            .unwrap();
    }

    /// B-4 负对照/回归锁：坏行（结构坏 + JSON 不可解析）
    /// 在位、戳落后时，renormalize 不得整库抛错——好篇
    /// 照常、坏篇原文进 quarantine_json、戳照常升。
    #[test]
    fn renormalize_quarantines_bad_rows_and_stamps() {
        let mut store = Store::open_in_memory().unwrap();
        insert_raw(
            &store,
            "g-1",
            1,
            r#"{"id":"g-1","title":"好篇","createdAt":"2026-01-01T00:00:00.000Z","updatedAt":"2026-01-01T00:00:00.000Z","doc":[]}"#,
        );
        // 旧形（毫秒数值时间戳）：严格解析不过、归一可救。
        insert_raw(
            &store,
            "o-1",
            2,
            r#"{"id":"o-1","createdAt":1767225600000,"updatedAt":1767225600000,"doc":[]}"#,
        );
        // 结构坏篇：归一后仍过不了模型解析 → 整篇隔离。
        insert_raw(&store, "bad", 3, r#"{"id":123,"createdAt":5}"#);
        // JSON 文本不可解析 → 整串作字符串条目隔离。
        insert_raw(&store, "broken", 4, r#"{"id":"x-1", broken"#);
        store.set_meta("normalize_version", "0").unwrap();

        let outcome = store.renormalize_library().unwrap();
        assert_eq!(outcome.quarantined, 2);
        assert!(outcome.changes > 0);
        // 好篇 + 被救回的旧形篇在库；坏行已收敛出 memos。
        assert_eq!(store.memo_count().unwrap(), 2);
        let (memos, n_bad) = store.list_memos_tolerant().unwrap();
        assert_eq!(memos.len(), 2);
        assert_eq!(n_bad, 0);
        // 隔离原文保全：对象条目与字符串条目各一。
        let q = store.get_meta("quarantine_json").unwrap().unwrap();
        let qv: serde_json::Value = serde_json::from_str(&q).unwrap();
        let entries = qv.as_array().unwrap();
        assert_eq!(entries.len(), 2);
        assert!(entries.iter().any(|e| e["id"] == json!(123)));
        assert!(entries
            .iter()
            .any(|e| e.as_str().is_some_and(|s| s.contains("broken"))));
        // 戳照常升；再跑为无-op、隔离不膨胀。
        assert_eq!(
            store.get_meta("normalize_version").unwrap().as_deref(),
            Some(NORMALIZE_VERSION.to_string().as_str())
        );
        let again = store.renormalize_library().unwrap();
        assert_eq!(again.changes, 0);
        assert_eq!(again.quarantined, 0);
        assert_eq!(store.get_meta("quarantine_json").unwrap().unwrap(), q);
    }

    /// C3-4/5 交叉负对照：坏篇过半（20 行 15 坏）时
    /// renormalize 写回差集删 15——旧形态被收缩安全闸
    /// 整笔拒绝、戳永不升、每冷启复现（自锁变体）。记
    /// 账删除（隔离原文已落 quarantine）须放行收敛升
    /// 戳；对照面：同一收缩经 sync_library 外部快照提
    /// 交仍被闸拒绝（save_chain_gate 锁）。
    #[test]
    fn renormalize_majority_bad_rows_converges_and_stamps() {
        let mut store = Store::open_in_memory().unwrap();
        for i in 0..5 {
            insert_raw(
                &store,
                &format!("g-{i}"),
                i,
                &format!(
                    r#"{{"id":"g-{i}","createdAt":"2026-01-01T00:00:00.000Z","updatedAt":"2026-01-01T00:00:00.000Z","doc":[]}}"#
                ),
            );
        }
        for i in 0..15 {
            insert_raw(
                &store,
                &format!("bad-{i}"),
                10 + i,
                r#"{"id":123,"createdAt":5}"#,
            );
        }
        store.set_meta("normalize_version", "0").unwrap();

        let report = store.renormalize_on_open();
        assert_eq!(report.error, None, "{}", report.to_line());
        assert_eq!(report.outcome.quarantined, 15);
        assert_eq!(store.memo_count().unwrap(), 5);
        assert_eq!(
            store.get_meta("normalize_version").unwrap().as_deref(),
            Some(NORMALIZE_VERSION.to_string().as_str())
        );
        let q = store.get_meta("quarantine_json").unwrap().unwrap();
        let entries: serde_json::Value = serde_json::from_str(&q).unwrap();
        assert_eq!(entries.as_array().unwrap().len(), 1, "同形坏篇去重保全");
        // 再跑无-op：不复现、不膨胀。
        let again = store.renormalize_on_open();
        assert_eq!(again.outcome, RenormalizeOutcome::default());
        assert_eq!(again.error, None);
    }

    /// 写回不得清掉头像（sync_library 以 backup.avatars
    /// 覆写 avatars_json，renormalize 构造的 backup 须把
    /// 现行头像带回）。
    #[test]
    fn renormalize_preserves_avatars() {
        let mut store = Store::open_in_memory().unwrap();
        store
            .set_avatar("g-1", Some(b"data:image/png;base64,AAA".to_vec()))
            .unwrap();
        // 严格可解析、但归一有变更（块类型旧名 music 待改
        // musicCard）：改前形态下 sync 写回会以空 avatars
        // 覆写 avatars_json。
        insert_raw(
            &store,
            "o-1",
            1,
            r#"{"id":"o-1","createdAt":"2026-01-01T00:00:00.000Z","updatedAt":"2026-01-01T00:00:00.000Z","doc":[{"type":"music","id":"o-p1","children":[{"text":""}]}]}"#,
        );
        store.set_meta("normalize_version", "0").unwrap();
        let outcome = store.renormalize_library().unwrap();
        assert!(outcome.changes > 0);
        assert_eq!(
            store.get_avatar("g-1").unwrap().as_deref(),
            Some(b"data:image/png;base64,AAA".as_slice())
        );
    }
}

#[cfg(test)]
mod search_tests {
    use super::*;

    fn memo_json(
        id: &str,
        updated: &str,
        pinned: bool,
        deleted: bool,
    ) -> Memo {
        let pin = if pinned { ",\"pinned\":true" } else { "" };
        let del = if deleted {
            ",\"deletedAt\":1767225600000"
        } else {
            ""
        };
        serde_json::from_str(&format!(
            r#"{{"id":"{id}","title":"松针泉边","createdAt":"2026-01-01T00:00:00.000Z","updatedAt":"{updated}"{pin}{del},"doc":[{{"type":"paragraph","id":"{id}-p1","children":[{{"text":"松针泉水"}}]}}]}}"#
        ))
        .unwrap()
    }

    /// C3-7 负对照：FTS（≥3 字）与 LIKE（<3 字）两分支
    /// 同序（pinned DESC, updated_ms DESC，同列表）且
    /// 均排除待删项。旧形态 FTS 无 ORDER BY（序随索引
    /// 内部）、两分支待删篇可被搜出，只靠上层过滤。
    #[test]
    fn search_orders_like_list_and_excludes_pending_deleted() {
        let mut store = Store::open_in_memory().unwrap();
        // 插入序与列表序故意错开：旧更新先插、置顶后插。
        store
            .upsert_memo(&memo_json(
                "m-old",
                "2026-01-01T00:00:00.000Z",
                false,
                false,
            ))
            .unwrap();
        store
            .upsert_memo(&memo_json(
                "m-new",
                "2026-01-03T00:00:00.000Z",
                false,
                false,
            ))
            .unwrap();
        store
            .upsert_memo(&memo_json(
                "m-pin",
                "2026-01-02T00:00:00.000Z",
                true,
                false,
            ))
            .unwrap();
        store
            .upsert_memo(&memo_json(
                "m-del",
                "2026-01-04T00:00:00.000Z",
                true,
                true,
            ))
            .unwrap();

        let expected = vec![
            "m-pin".to_string(),
            "m-new".to_string(),
            "m-old".to_string(),
        ];
        assert_eq!(store.search("松针泉").unwrap(), expected, "FTS 分支");
        assert_eq!(store.search("松针").unwrap(), expected, "LIKE 分支");
        // 待删篇仍在库（撤销语义不破），只是不入搜索域。
        assert_eq!(store.memo_count().unwrap(), 4);
    }
}

#[cfg(test)]
mod export_filter_tests {
    use super::*;

    /// 导出排除待删项（Web U3 口径）：deletedAt 在位
    /// 的备忘不进 ZIP；存储本体不动（列表仍含该篇、
    /// 标记仍在，撤销窗口语义不破）。清单 MIME 表仅
    /// type 非空条目入表。
    #[test]
    fn export_excludes_pending_deleted_and_types_surface() {
        let mut store = Store::open_in_memory().unwrap();
        let keep: Memo = serde_json::from_str(
            r#"{"id":"m-keep","title":"保留","createdAt":"2026-01-01T00:00:00.000Z","updatedAt":"2026-01-01T00:00:00.000Z","doc":[]}"#,
        )
        .unwrap();
        let pend: Memo = serde_json::from_str(
            r#"{"id":"m-pend","title":"待删","createdAt":"2026-01-02T00:00:00.000Z","updatedAt":"2026-01-02T00:00:00.000Z","deletedAt":1767225600000,"doc":[]}"#,
        )
        .unwrap();
        store.upsert_memo(&keep).unwrap();
        store.upsert_memo(&pend).unwrap();

        // 清单：f1 带 image type、f2 type 空、f3 非图 type。
        store
            .conn
            .execute(
                "INSERT OR REPLACE INTO meta (key, value) \
                 VALUES ('manifest_json', ?1)",
                params![
                    r#"{"version":1,"attachments":{"f1":{"name":"a.png","type":"image/png"},"f2":{"name":"b.bin","type":""},"f3":{"name":"c.txt","type":"text/plain"}}}"#
                ],
            )
            .unwrap();
        let types = store.attachment_types().unwrap();
        assert_eq!(types.len(), 2);
        assert_eq!(types["f1"], "image/png");
        assert_eq!(types["f3"], "text/plain");
        assert!(!types.contains_key("f2"));

        // 导出：包内只有保留篇；待删篇不进包。
        let dir = std::env::temp_dir().join(format!(
            "moment-export-filter-test-{}",
            std::process::id()
        ));
        std::fs::create_dir_all(&dir).unwrap();
        let zip_path = dir.join("out.zip");
        store.export_backup(&zip_path).unwrap();
        let bytes = std::fs::read(&zip_path).unwrap();
        let (pkg, _mig) =
            parse_migrated_collect(&bytes);
        assert_eq!(pkg.backup.memos.len(), 1);
        assert_eq!(pkg.backup.memos[0].id.as_str(), "m-keep");

        // 存储本体不动：两篇仍在、待删标记仍在。
        let (memos, _) = store.list_memos_tolerant().unwrap();
        assert_eq!(memos.len(), 2);
        let pend_after = memos
            .iter()
            .find(|m| m.id.as_str() == "m-pend")
            .unwrap();
        assert_eq!(pend_after.deleted_at, Some(1767225600000));
        std::fs::remove_dir_all(&dir).ok();
    }
}

#[cfg(test)]
mod library_hash_domain_tests {
    use super::*;

    fn memo(id: &str, deleted: bool) -> Memo {
        let mark = if deleted {
            ",\"deletedAt\":1767225600000"
        } else {
            ""
        };
        serde_json::from_str(&format!(
            "{{\"id\":\"{id}\",\"title\":\"篇{id}\",\"createdAt\":\"2026-01-01T00:00:00.000Z\",\"updatedAt\":\"2026-01-01T00:00:00.000Z\"{mark},\"doc\":[]}}"
        ))
        .unwrap()
    }

    /// 规范域（缺陷二定案）：待删项不入聚合哈希——
    /// 含待删项的全行聚合（memo_hashes 口径）与规
    /// 范域在同一库态下必然不等；规范域值与「只剩
    /// 活篇」的独立库恒等（恢复后可达性的根）。
    /// memo_hashes 本身保持全行（sync 差量预言不
    /// 动）。
    #[test]
    fn library_hash_excludes_pending_deleted() {
        let mut store = Store::open_in_memory().unwrap();
        store.upsert_memo(&memo("m-keep", false)).unwrap();
        store.upsert_memo(&memo("m-pend", true)).unwrap();

        assert_eq!(store.memo_hashes().unwrap().len(), 2);
        assert_eq!(store.active_memo_hashes().unwrap().len(), 1);

        let all_rows = library_hash(&store.memo_hashes().unwrap());
        let canonical = store.library_hash().unwrap();
        assert_ne!(canonical, all_rows);

        let mut solo = Store::open_in_memory().unwrap();
        solo.upsert_memo(&memo("m-keep", false)).unwrap();
        assert_eq!(canonical, solo.library_hash().unwrap());
    }

    /// 无待删/坏行时规范域与旧全行口径逐值恒等
    /// （存量快照清单哈希含义不变的根）。
    #[test]
    fn library_hash_matches_legacy_when_no_pending() {
        let mut store = Store::open_in_memory().unwrap();
        store.upsert_memo(&memo("m-a", false)).unwrap();
        store.upsert_memo(&memo("m-b", false)).unwrap();
        assert_eq!(
            store.library_hash().unwrap(),
            library_hash(&store.memo_hashes().unwrap())
        );
    }

    /// 待删窗内铸快照 → 恢复必达（缺陷二回归格）：
    /// 源库在待删窗内导出（ZIP 不收待删篇），导入
    /// 新库后两边规范域哈希恒等——旧全行口径下源
    /// 库铸时哈希含标记行、恢复后永不可达。
    #[test]
    fn snapshot_minted_in_pending_window_restores_to_same_hash() {
        let mut store = Store::open_in_memory().unwrap();
        store.upsert_memo(&memo("m-keep", false)).unwrap();
        store.upsert_memo(&memo("m-pend", true)).unwrap();
        let minted = store.library_hash().unwrap();

        let dir = std::env::temp_dir().join(format!(
            "moment-hash-domain-test-{}",
            std::process::id()
        ));
        std::fs::create_dir_all(&dir).unwrap();
        let zip_path = dir.join("snap.zip");
        store.export_backup(&zip_path).unwrap();

        let mut restored = Store::open_in_memory().unwrap();
        let (stats, _mig) = restored.import_backup(&zip_path).unwrap();
        assert_eq!(stats.memos, 1);
        assert_eq!(restored.library_hash().unwrap(), minted);
        std::fs::remove_dir_all(&dir).ok();
    }
}

#[cfg(test)]
mod readonly_tests {
    use super::*;

    /// 只读打开（S4）：既有库可读回、写路径被 SQLite
    /// 本层拒绝、坏行容错列出不因隔离落盘失败而整链
    /// 报错；不存在的路径与非 Moment 库如实失败（供
    /// Swift 门面回退副本模式）。
    #[test]
    fn readonly_open_reads_and_refuses_writes() {
        let dir = std::env::temp_dir().join(format!(
            "moment-storage-ro-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        std::fs::create_dir_all(&dir).unwrap();
        let path = dir.join("ro.db");
        {
            let mut store = Store::open(&path).unwrap();
            assert!(!store.is_read_only());
            let memo: Memo = serde_json::from_str(
                r#"{"id":"m-ro","title":"只读篇","createdAt":"2026-01-01T00:00:00.000Z","updatedAt":"2026-01-01T00:00:00.000Z","doc":[]}"#,
            )
            .unwrap();
            store.upsert_memo(&memo).unwrap();
            // 直插一行坏数据（绕过模型），验只读下容
            // 错列出不被隔离落盘拖垮。
            store
                .conn
                .execute(
                    "INSERT INTO memos (id_json, id_text, title, pinned, created_ms, updated_ms, plain_text, memo_json) VALUES ('\"m-bad\"', 'm-bad', '坏篇', 0, 1, 1, '', '{\"id\":123}')",
                    [],
                )
                .unwrap();
        }
        let ro = Store::open_readonly(&path).unwrap();
        assert!(ro.is_read_only());
        assert_eq!(ro.memo_count().unwrap(), 2);
        let (memos, bad) = ro.list_memos_tolerant().unwrap();
        assert_eq!(memos.len(), 1);
        assert_eq!(bad, 1);
        // 写被 SQLite 本层拒绝（upsert 走 &mut，这里
        // 用元数据写代表一切写面）。
        assert!(ro
            .conn
            .execute(
                "INSERT OR REPLACE INTO meta (key, value) VALUES ('x', 'y')",
                [],
            )
            .is_err());
        // 不存在路径：READ_ONLY 不建库、如实失败。
        assert!(Store::open_readonly(&dir.join("nope.db")).is_err());
        // 非 Moment 库（空文件）：探针拦截。
        let empty = dir.join("empty.db");
        std::fs::write(&empty, b"").unwrap();
        assert!(Store::open_readonly(&empty).is_err());
        std::fs::remove_dir_all(&dir).ok();
    }
}

#[cfg(test)]
mod search_like_escape_tests {
    use super::*;

    fn memo(id: &str, title: &str, updated: &str) -> Memo {
        serde_json::from_value(serde_json::json!({
            "id": id,
            "title": title,
            "createdAt": "2026-01-02T03:04:05.000Z",
            "updatedAt": updated,
            "doc": [
                { "type": "paragraph", "id": format!("{id}-p1"),
                  "children": [{ "text": "正文占位" }] }
            ]
        }))
        .unwrap()
    }

    /// AUD-A-02：<3 字符查询走 LIKE 回退，通配符
    /// （% / _）与转义符本身（\）必须按字面命中，
    /// 不得过宽（与 Web contains 口径一致）。
    #[test]
    fn short_query_like_wildcards_are_literal() {
        let mut store = Store::open_in_memory().unwrap();
        store
            .upsert_memo(&memo(
                "esc-pct", "进度100%达标",
                "2026-01-02T03:04:05.000Z"))
            .unwrap();
        store
            .upsert_memo(&memo(
                "esc-num", "进度1000达标",
                "2026-01-03T03:04:05.000Z"))
            .unwrap();
        store
            .upsert_memo(&memo(
                "esc-und", "变量a_b命名",
                "2026-01-04T03:04:05.000Z"))
            .unwrap();
        store
            .upsert_memo(&memo(
                "esc-any", "变量acb命名",
                "2026-01-05T03:04:05.000Z"))
            .unwrap();
        store
            .upsert_memo(&memo(
                "esc-bsl", "路径a\\b段",
                "2026-01-06T03:04:05.000Z"))
            .unwrap();

        // % 字面：只命中真含 % 的一篇（未转义会
        // 匹配全库 5 篇）。
        assert_eq!(
            store.search("%").unwrap(),
            vec!["esc-pct".to_string()]);
        // 0% 字面：不许 % 通配吞掉 esc-num 的 000。
        assert_eq!(
            store.search("0%").unwrap(),
            vec!["esc-pct".to_string()]);
        // _ 字面：只命中含下划线的一篇（未转义会
        // 以单字通配命中 acb 篇）。
        assert_eq!(
            store.search("a_").unwrap(),
            vec!["esc-und".to_string()]);
        assert_eq!(
            store.search("_").unwrap(),
            vec!["esc-und".to_string()]);
        // 转义符本身：单 \ 只命中含反斜杠的一篇
        // （漏转 \ 时模式 \% 会被读成转义的 %、转
        // 而命中 esc-pct，此断言即锁该序）。
        assert_eq!(
            store.search("\\").unwrap(),
            vec!["esc-bsl".to_string()]);
        // 正常短子串回归：LIKE 路径字面包含不坏。
        let mut hits = store.search("达标").unwrap();
        hits.sort();
        assert_eq!(
            hits,
            vec!["esc-num".to_string(),
                 "esc-pct".to_string()]);
    }
}


#[cfg(test)]
mod snapshot_zip_domain_tests {
    use super::*;

    fn memo(id: &str, deleted_at: Option<i64>) -> Memo {
        let mark = match deleted_at {
            Some(at) => format!(",\"deletedAt\":{at}"),
            None => String::new(),
        };
        serde_json::from_str(&format!(
            "{{\"id\":\"{id}\",\"title\":\"篇{id}\",\"createdAt\":\"2026-01-01T00:00:00.000Z\",\"updatedAt\":\"2026-01-01T00:00:00.000Z\"{mark},\"doc\":[]}}"
        ))
        .unwrap()
    }

    fn export_to_dir(
        store: &Store,
        tag: &str,
    ) -> (std::path::PathBuf, std::path::PathBuf) {
        let dir = std::env::temp_dir().join(format!(
            "moment-zip-domain-{tag}-{}",
            std::process::id()
        ));
        std::fs::create_dir_all(&dir).unwrap();
        let zip_path = dir.join("snap.zip");
        store.export_backup(&zip_path).unwrap();
        (dir, zip_path)
    }

    fn zip_memos(zip_path: &Path) -> Vec<Memo> {
        let bytes = std::fs::read(zip_path).unwrap();
        let (pkg, _mig) =
            parse_migrated_collect(&bytes);
        pkg.backup.memos
    }

    /// zip 收录域恒等（四方对齐的导出腿）：库内含已
    /// 删态行两态——软删窗内（deletedAt 刚落）与窗
    /// 外过期未清（deletedAt 久置、真删尚未跑）——
    /// 导出条目集与规范活篇域（active_memo_hashes
    /// 的 id 集）逐一恒等：已删行一条不入、活篇一
    /// 条不少、入包者无 deletedAt 标记。
    #[test]
    fn export_zip_domain_equals_active_domain() {
        let mut store = Store::open_in_memory().unwrap();
        store.upsert_memo(&memo("m-a", None)).unwrap();
        store.upsert_memo(&memo("m-b", None)).unwrap();
        // 软删窗内：deletedAt 为近时戳。
        store
            .upsert_memo(&memo("m-soft", Some(1_767_225_600_000)))
            .unwrap();
        // 窗外过期未清：deletedAt 为久远时戳的行仍在库。
        store
            .upsert_memo(&memo("m-stale", Some(1_700_000_000_000)))
            .unwrap();

        let active_ids: std::collections::BTreeSet<String> = store
            .active_memo_hashes()
            .unwrap()
            .into_iter()
            .map(|(id, _)| id)
            .collect();
        assert_eq!(active_ids.len(), 2);

        let (dir, zip_path) = export_to_dir(&store, "domain");
        let memos = zip_memos(&zip_path);
        let zip_ids: std::collections::BTreeSet<String> =
            memos.iter().map(|m| m.id.as_str().to_string()).collect();
        assert_eq!(zip_ids, active_ids);
        assert!(
            memos.iter().all(|m| m.deleted_at.is_none()),
            "入包备忘不得带 deletedAt 标记"
        );
        std::fs::remove_dir_all(&dir).ok();
    }

    /// 全链不复活（快照恢复的域恒等）：含已删态行
    /// 铸快照 → 导入新库 → 已删篇在新库全行域
    /// （memo_hashes）里无迹——不以活篇/标记行任
    /// 何形态复活；活篇集、聚合哈希与源库清单值
    /// （规范域哈希 + 活篇数）逐值一致。
    #[test]
    fn snapshot_restore_never_revives_deleted_rows() {
        let mut store = Store::open_in_memory().unwrap();
        store.upsert_memo(&memo("m-a", None)).unwrap();
        store.upsert_memo(&memo("m-b", None)).unwrap();
        store
            .upsert_memo(&memo("m-soft", Some(1_767_225_600_000)))
            .unwrap();
        store
            .upsert_memo(&memo("m-stale", Some(1_700_000_000_000)))
            .unwrap();
        let minted_hash = store.library_hash().unwrap();
        let minted_count = store.active_memo_hashes().unwrap().len();

        let (dir, zip_path) = export_to_dir(&store, "restore");
        let mut restored = Store::open_in_memory().unwrap();
        let (stats, _mig) = restored.import_backup(&zip_path).unwrap();
        assert_eq!(stats.memos, minted_count);
        assert_eq!(restored.library_hash().unwrap(), minted_hash);
        let all_rows: Vec<String> = restored
            .memo_hashes()
            .unwrap()
            .into_iter()
            .map(|(id, _)| id)
            .collect();
        assert_eq!(all_rows.len(), minted_count);
        assert!(!all_rows.iter().any(|id| id == "m-soft"));
        assert!(!all_rows.iter().any(|id| id == "m-stale"));
        std::fs::remove_dir_all(&dir).ok();
    }

    /// 附件收录域普查锁（现状登记，非规范域辖区）：
    /// 导出收录 attachments 全表——含仅被待删篇引
    /// 用的附件与暂存无主附件，恢复后随包回库。此
    /// 口径与 Web 导出一致（附件可被多篇共享引用，
    /// 按备忘域裁剪会误伤共享件），规范域只辖备忘
    /// 面。孤儿的生命周期已随 fix_orphan_attach
    /// ment_gc 变更（用户 2026-11-30 裁定）：孤儿
    /// 在定删落定时回收、不再长期滞留表内；本测试
    /// 构造的无主附件未经任何定删，仍在表内、仍全
    /// 表入包——导出面本身不裁剪的口径不变。本测
    /// 试锁现状防无声漂移：改口径须先改本测试并在
    /// 报告中重新论证。
    #[test]
    fn export_attachments_cover_whole_table_by_design() {
        let mut store = Store::open_in_memory().unwrap();
        store.upsert_memo(&memo("m-a", None)).unwrap();
        store
            .upsert_memo(&memo("m-soft", Some(1_767_225_600_000)))
            .unwrap();
        store.put_attachment("att-live", b"live", None).unwrap();
        store.put_attachment("att-deleted-ref", b"gone", None).unwrap();
        store.put_attachment("att-orphan", b"orphan", None).unwrap();

        let (dir, zip_path) = export_to_dir(&store, "atts");
        let bytes = std::fs::read(&zip_path).unwrap();
        let (pkg, _mig) =
            parse_migrated_collect(&bytes);
        let att_ids: std::collections::BTreeSet<String> =
            pkg.attachments.keys().cloned().collect();
        assert_eq!(
            att_ids,
            ["att-live", "att-deleted-ref", "att-orphan"]
                .into_iter()
                .map(String::from)
                .collect()
        );
        // 备忘面仍守规范域：已删篇不入包（附件全量
        // 不构成备忘复活面）。
        assert_eq!(pkg.backup.memos.len(), 1);
        std::fs::remove_dir_all(&dir).ok();
    }
}

#[cfg(test)]
mod audit_full_tests {
    use super::*;

    #[test]
    fn attachment_sizes_match_stored_bytes() {
        // 容量对账锁（impl_recycle_autopurge）：sizes
        // 必须逐值等于实存字节长度——空库空表、写入
        // 后逐 fid 对账、覆写后跟随新长度。
        let store = Store::open_in_memory().unwrap();
        assert!(store.attachment_sizes().unwrap().is_empty());
        store.put_attachment("a1", b"12345", None).unwrap();
        store
            .put_attachment("a2", b"xy", Some("n.png"))
            .unwrap();
        let sizes = store.attachment_sizes().unwrap();
        assert_eq!(sizes.get("a1"), Some(&5));
        assert_eq!(sizes.get("a2"), Some(&2));
        assert_eq!(sizes.len(), 2);
        store.put_attachment("a1", b"z", None).unwrap();
        assert_eq!(
            store.attachment_sizes().unwrap().get("a1"),
            Some(&1)
        );
    }

    #[test]
    fn memo_content_sizes_match_payload_caliber() {
        // 内容载荷对账锁（fix_recycle_footprint_
        // content）：空篇恰为 0（用户口径细化正对
        // 照）、文本篇逐值等于其文本 UTF-8 字节、
        // 纯引用篇（只有 fileId）为 0——结构包装
        // 与引用不许凑出非零。
        let mut store = Store::open_in_memory().unwrap();
        assert!(store.memo_content_sizes().unwrap().is_empty());
        let empty: Memo = serde_json::from_str(
            r#"{"id":"m-empty","createdAt":"2026-01-01T00:00:00.000Z",
                "updatedAt":"2026-01-01T00:00:00.000Z",
                "doc":[{"id":"b1","type":"paragraph",
                         "children":[{"text":""}]}]}"#,
        )
        .unwrap();
        store.upsert_memo(&empty).unwrap();
        let text: Memo = serde_json::from_str(
            r#"{"id":"m-text","title":"题","createdAt":"2026-01-01T00:00:00.000Z",
                "updatedAt":"2026-01-01T00:00:00.000Z",
                "doc":[{"id":"b1","type":"paragraph",
                         "children":[{"text":"中文ab"}]}]}"#,
        )
        .unwrap();
        store.upsert_memo(&text).unwrap();
        let refs_only: Memo = serde_json::from_str(
            r#"{"id":"m-img","createdAt":"2026-01-01T00:00:00.000Z",
                "updatedAt":"2026-01-01T00:00:00.000Z",
                "doc":[{"id":"b1","type":"image",
                         "attrs":{"fileId":"att-1"}}]}"#,
        )
        .unwrap();
        store.upsert_memo(&refs_only).unwrap();
        let sizes = store.memo_content_sizes().unwrap();
        assert_eq!(sizes.get("m-empty"), Some(&0));
        assert_eq!(sizes.get("m-text"), Some(&11));
        assert_eq!(sizes.get("m-img"), Some(&0));
        assert_eq!(sizes.len(), 3);
    }

    /// E-8：put_attachment 登记新名时保留既有
    /// mime；附件字节与名册同落。
    #[test]
    fn put_attachment_preserves_existing_mime() {
        let store = Store::open_in_memory().unwrap();
        store
            .conn
            .execute(
                "INSERT OR REPLACE INTO meta (key, value) \
                 VALUES ('manifest_json', ?1)",
                params![
                    r#"{"version":1,"attachments":{"att1":{"name":"old.png","type":"image/png"}}}"#
                ],
            )
            .unwrap();
        store
            .put_attachment("att1", b"bytes", Some("new.png"))
            .unwrap();
        let names = store.attachment_names().unwrap();
        assert_eq!(
            names.get("att1").map(|s| s.as_str()),
            Some("new.png")
        );
        let raw = store.get_meta("manifest_json").unwrap().unwrap();
        let m = moment_core::manifest_parse_lenient(&raw).unwrap();
        assert_eq!(m.attachments["att1"].mime, "image/png");
        // 无名写入不扰动名册、mime 仍在。
        store.put_attachment("att1", b"bytes2", None).unwrap();
        let raw2 = store.get_meta("manifest_json").unwrap().unwrap();
        let m2 = moment_core::manifest_parse_lenient(&raw2).unwrap();
        assert_eq!(m2.attachments["att1"].mime, "image/png");
        assert_eq!(m2.attachments["att1"].name, "new.png");
    }

    /// 大附件备份往返无门：13MiB 附件入店 →
    /// 导出 zip → 新库导入，字节逐值等（导入
    /// 流式暂存 + 单事务，不半截落盘）。
    #[test]
    fn large_attachment_backup_roundtrip() {
        let store = Store::open_in_memory().unwrap();
        let big: Vec<u8> = (0..13 * 1024 * 1024 + 7)
            .map(|i| (i % 251) as u8)
            .collect();
        store
            .store_attachment("big", &big, "big.bin", "")
            .unwrap();
        let dir = std::env::temp_dir().join(format!(
            "moment-large-att-{}",
            std::process::id()
        ));
        std::fs::create_dir_all(&dir).unwrap();
        let zip_path = dir.join("snap.zip");
        store.export_backup(&zip_path).unwrap();
        let mut store2 = Store::open_in_memory().unwrap();
        let (stats, _) =
            store2.import_backup(&zip_path).unwrap();
        assert_eq!(stats.attachments, 1);
        assert_eq!(
            store2.attachment_data("big").unwrap().unwrap(),
            big
        );
        let _ = std::fs::remove_dir_all(&dir);
    }

    /// ios_sync 入店漏斗：无单文件门（>12MiB
    /// 大附件照常入店，Apple 备忘录标准）、同键
    /// 同字节复用、异名各存、存量无指纹候选回
    /// 读复核 + 回填、候选字节漂移不误复用
    /// （负对照）。
    #[test]
    fn store_attachment_large_dedup_and_backfill() {
        let store = Store::open_in_memory().unwrap();
        let big = vec![7u8; 13 * 1024 * 1024 + 1];
        assert_eq!(
            store
                .store_attachment("big", &big, "b.bin", "")
                .unwrap(),
            StoreAttachmentOutcome::New("big".into())
        );
        assert_eq!(
            store.attachment_data("big").unwrap().unwrap().len(),
            big.len()
        );
        // 同 (name,type,字节) 复用既有 fid、不新增行。
        assert_eq!(
            store
                .store_attachment("a1", b"hello", "a.txt", "text/plain")
                .unwrap(),
            StoreAttachmentOutcome::New("a1".into())
        );
        assert_eq!(
            store
                .store_attachment("a2", b"hello", "a.txt", "text/plain")
                .unwrap(),
            StoreAttachmentOutcome::Reused("a1".into())
        );
        // 异名同字节各存（呈现标签口径）。
        assert_eq!(
            store
                .store_attachment("a3", b"hello", "b.txt", "text/plain")
                .unwrap(),
            StoreAttachmentOutcome::New("a3".into())
        );
        // 同名异字节新存。
        assert_eq!(
            store
                .store_attachment("a4", b"world", "a.txt", "text/plain")
                .unwrap(),
            StoreAttachmentOutcome::New("a4".into())
        );
        // 存量无指纹条目：直写落位后同键同字节
        // 回读复核复用并回填 hash/size。
        store
            .put_attachment("legacy", b"old-bytes", Some("l.txt"))
            .unwrap();
        assert_eq!(
            store
                .store_attachment("l2", b"old-bytes", "l.txt", "")
                .unwrap(),
            StoreAttachmentOutcome::Reused("legacy".into())
        );
        let raw = store.get_meta("manifest_json").unwrap().unwrap();
        let m = moment_core::manifest_parse_lenient(&raw).unwrap();
        assert!(!m.attachments["legacy"].hash.is_empty());
        assert_eq!(m.attachments["legacy"].size, 9);
        assert!(!m.attachments["a1"].hash.is_empty());
        // 负对照：候选字节被换（清单指纹与字节
        // 漂移）时不误复用、照常新存。
        store.put_attachment("a1", b"tampered", None).unwrap();
        assert_eq!(
            store
                .store_attachment("a5", b"hello", "a.txt", "text/plain")
                .unwrap(),
            StoreAttachmentOutcome::New("a5".into())
        );
    }

    /// E-9：换库同事务清旧库隔离原文，新库导出
    /// 不再随包外流旧隔离。
    #[test]
    fn swap_library_clears_quarantine() {
        let mut store = Store::open_in_memory().unwrap();
        store
            .conn
            .execute(
                "INSERT OR REPLACE INTO meta (key, value) \
                 VALUES ('quarantine_json', '[{\"id\":123}]')",
                [],
            )
            .unwrap();
        let backup = moment_core::BackupFile {
            version: 2,
            exported_at: None,
            memos: Vec::new(),
            avatars: None,
            seed_demo_backfilled: false,
        };
        let manifest = moment_core::Manifest::default();
        store
            .swap_library(
                &backup,
                &manifest,
                None,
                moment_core::BackupStats::default(),
            )
            .unwrap();
        assert!(
            store.get_meta("quarantine_json").unwrap().is_none()
        );
    }

    /// 种子收口随换库同行（fix_demo_backfill_after_
    /// import）：swap 同事务盖 demo 收口戳（与导入包
    /// 自带旗无关——导入动作本身终结补入问题），并
    /// 清掉旧库的欠账/指南两旗（不许漏进新库）。
    #[test]
    fn swap_library_settles_seed_state() {
        let mut store = Store::open_in_memory().unwrap();
        store.set_meta(SEED_INCOMPLETE_KEY, "1").unwrap();
        store.set_meta(GUIDE_REFRESH_KEY, "1").unwrap();
        let backup = moment_core::BackupFile {
            version: 2,
            exported_at: None,
            memos: Vec::new(),
            avatars: None,
            seed_demo_backfilled: false,
        };
        let manifest = moment_core::Manifest::default();
        store
            .swap_library(
                &backup,
                &manifest,
                None,
                moment_core::BackupStats::default(),
            )
            .unwrap();
        assert_eq!(
            store.get_meta(SEED_DEMO_BACKFILL_KEY).unwrap().as_deref(),
            Some("1")
        );
        assert!(store.get_meta(SEED_INCOMPLETE_KEY).unwrap().is_none());
        assert!(store.get_meta(GUIDE_REFRESH_KEY).unwrap().is_none());
    }

    /// sync/replace 的种子戳单调性（负对照）：未收口
    /// 模型的整库写回永不清既有戳；已收口模型写回
    /// 落戳。收口是单向状态，防「旧端写回把新库的
    /// 收口证据冲掉、冷启又回填」。
    #[test]
    fn sync_replace_seed_stamp_is_monotone() {
        let mut store = Store::open_in_memory().unwrap();
        let mut backup = moment_core::BackupFile {
            version: 2,
            exported_at: None,
            memos: Vec::new(),
            avatars: None,
            seed_demo_backfilled: false,
        };
        store.sync_library(&backup, &[]).unwrap();
        assert!(store.get_meta(SEED_DEMO_BACKFILL_KEY).unwrap().is_none());
        backup.seed_demo_backfilled = true;
        store.sync_library(&backup, &[]).unwrap();
        assert_eq!(
            store.get_meta(SEED_DEMO_BACKFILL_KEY).unwrap().as_deref(),
            Some("1")
        );
        backup.seed_demo_backfilled = false;
        store.replace_library(&backup, None, &[]).unwrap();
        assert_eq!(
            store.get_meta(SEED_DEMO_BACKFILL_KEY).unwrap().as_deref(),
            Some("1"),
            "未收口写回不得清除既有收口戳"
        );
    }

    /// 导出携带收口标记（库内 meta → 包内字段），未
    /// 收口库导出不带键（负对照，存量字节口径）。
    #[test]
    fn export_backup_carries_seed_flag() {
        use std::io::Read as _;
        let dir = std::env::temp_dir().join(format!(
            "moment-seed-export-test-{}",
            std::process::id()
        ));
        std::fs::create_dir_all(&dir).unwrap();
        let zip_path = dir.join("out.zip");
        let read_flag = |store: &Store| -> bool {
            store.export_backup(&zip_path).unwrap();
            let f = std::fs::File::open(&zip_path).unwrap();
            let mut za = zip::ZipArchive::new(f).unwrap();
            let mut s = String::new();
            za.by_name("memos.json")
                .unwrap()
                .read_to_string(&mut s)
                .unwrap();
            s.contains("\"seedDemoBackfilled\":true")
        };
        let mut store = Store::open_in_memory().unwrap();
        assert!(!read_flag(&store), "未收口库导出不得带标记");
        store.set_meta(SEED_DEMO_BACKFILL_KEY, "1").unwrap();
        assert!(read_flag(&store), "已收口库导出必须带标记");
        let _ = std::fs::remove_dir_all(&dir);
    }
}

#[cfg(test)]
mod orphan_gc_tests {
    use super::*;

    /// 带附件引用的备忘（doc 原样 JSON 注入，引用
    /// 形态由用例自定）。
    fn memo_with_doc(id: &str, doc: &str) -> Memo {
        serde_json::from_str(&format!(
            "{{\"id\":\"{id}\",\"title\":\"篇{id}\",\
             \"createdAt\":\"2026-01-01T00:00:00.000Z\",\
             \"updatedAt\":\"2026-01-01T00:00:00.000Z\",\
             \"doc\":{doc}}}"
        ))
        .unwrap()
    }

    fn image_doc(fid: &str) -> String {
        format!(
            "[{{\"id\":\"b1\",\"type\":\"image\",\
              \"attrs\":{{\"fileId\":\"{fid}\"}},\
              \"children\":[]}}]"
        )
    }

    #[test]
    fn reclaim_unreferenced_and_stock_orphans_on_remove() {
        let mut store = Store::open_in_memory().unwrap();
        store
            .upsert_memo(&memo_with_doc("m-a", &image_doc("att-a")))
            .unwrap();
        store
            .upsert_memo(&memo_with_doc("m-b", &image_doc("att-b")))
            .unwrap();
        store
            .put_attachment("att-a", b"aaaa", Some("a.png"))
            .unwrap();
        store
            .put_attachment("att-b", b"bb", Some("b.png"))
            .unwrap();
        // 存量孤儿：无任何备忘引用。
        store
            .put_attachment("att-stock", b"stock!", Some("s.png"))
            .unwrap();

        let stats = store.remove_memo("m-a").unwrap();
        assert!(!stats.skipped);
        // 刚删篇的附件 + 存量孤儿同扫回收（全库口径）。
        assert_eq!(stats.ids, vec!["att-a", "att-stock"]);
        assert_eq!(stats.bytes, 4 + 6);
        assert_eq!(store.attachment_data("att-a").unwrap(), None);
        assert_eq!(store.attachment_data("att-stock").unwrap(), None);
        // 仍被引用的字节与名册条目不动。
        assert_eq!(
            store.attachment_data("att-b").unwrap().as_deref(),
            Some(b"bb".as_slice())
        );
        let names = store.attachment_names().unwrap();
        assert!(!names.contains_key("att-a"));
        assert!(!names.contains_key("att-stock"));
        assert_eq!(names["att-b"], "b.png");
        assert_eq!(store.attachment_count().unwrap(), 1);
    }

    #[test]
    fn shared_reference_reclaimed_after_last_holder_removed() {
        let mut store = Store::open_in_memory().unwrap();
        // A 经 gallery items 引用、B 经 image 引用同一附件。
        let gallery_doc = "[{\"id\":\"b1\",\"type\":\"gallery\",\
            \"attrs\":{\"items\":[{\"fileId\":\"att-shared\"}]},\
            \"children\":[]}]";
        store
            .upsert_memo(&memo_with_doc("m-a", gallery_doc))
            .unwrap();
        store
            .upsert_memo(&memo_with_doc(
                "m-b",
                &image_doc("att-shared"),
            ))
            .unwrap();
        store
            .put_attachment("att-shared", b"shared", None)
            .unwrap();

        let s1 = store.remove_memo("m-a").unwrap();
        assert!(s1.ids.is_empty(), "共享引用须保留: {s1:?}");
        assert!(store.attachment_data("att-shared").unwrap().is_some());

        let s2 = store.remove_memo("m-b").unwrap();
        assert_eq!(s2.ids, vec!["att-shared"]);
        assert_eq!(store.attachment_data("att-shared").unwrap(), None);
    }

    #[test]
    fn pending_deleted_references_retain_until_commit() {
        let mut store = Store::open_in_memory().unwrap();
        // 待删行（deletedAt 在位）仍在表内、引用保留。
        let mut pending =
            memo_with_doc("m-p", &image_doc("att-p"));
        pending.deleted_at = Some(1_767_225_600_000);
        store.upsert_memo(&pending).unwrap();
        store
            .upsert_memo(&memo_with_doc("m-q", "[]"))
            .unwrap();
        store
            .put_attachment("att-p", b"pending", None)
            .unwrap();

        let s1 = store.remove_memo("m-q").unwrap();
        assert!(s1.ids.is_empty(), "待删引用须保留: {s1:?}");
        let s2 = store.remove_memo("m-p").unwrap();
        assert_eq!(s2.ids, vec!["att-p"]);
    }

    #[test]
    fn bg_image_reference_lifecycle() {
        // 背景图引用（feat_bg_image_option）：备忘级
        // bgImage {"fileId": …} 与块引用同判据——
        // 在用（篇存续）时任一其他篇定删不回收；
        // 持引篇定删后同事务回收。
        let mut store = Store::open_in_memory().unwrap();
        let bg_memo: Memo = serde_json::from_str(
            "{\"id\":\"m-bg\",\"title\":\"背景篇\",\
             \"createdAt\":\"2026-01-01T00:00:00.000Z\",\
             \"updatedAt\":\"2026-01-01T00:00:00.000Z\",\
             \"bgImage\":{\"fileId\":\"att-bg\"},\
             \"doc\":[]}",
        )
        .unwrap();
        store.upsert_memo(&bg_memo).unwrap();
        store
            .upsert_memo(&memo_with_doc("m-other", "[]"))
            .unwrap();
        store
            .put_attachment("att-bg", b"bgbytes", Some("bg.png"))
            .unwrap();

        let s1 = store.remove_memo("m-other").unwrap();
        assert!(
            s1.ids.is_empty(),
            "背景引用在用须保留: {s1:?}"
        );
        assert_eq!(
            store.attachment_data("att-bg").unwrap().as_deref(),
            Some(b"bgbytes".as_slice())
        );

        let s2 = store.remove_memo("m-bg").unwrap();
        assert_eq!(s2.ids, vec!["att-bg"]);
        assert_eq!(store.attachment_data("att-bg").unwrap(), None);
    }

    #[test]
    fn scan_failure_skips_reclaim_but_delete_lands() {
        let mut store = Store::open_in_memory().unwrap();
        store
            .upsert_memo(&memo_with_doc("m-a", "[]"))
            .unwrap();
        store
            .upsert_memo(&memo_with_doc("m-b", "[]"))
            .unwrap();
        store
            .put_attachment("att-x", b"orphan", None)
            .unwrap();
        // 坏行：memo_json 不是合法 JSON（直写 SQL
        // 造存量损坏形态）。
        store
            .conn
            .execute(
                "INSERT INTO memos (id_json, id_text, title, \
                 pinned, created_ms, updated_ms, plain_text, \
                 memo_json) VALUES ('\"m-bad\"', 'm-bad', \
                 '坏行', 0, 0, 0, '', 'not-json{')",
                [],
            )
            .unwrap();

        let s1 = store.remove_memo("m-a").unwrap();
        assert!(s1.skipped, "扫描未成须 skipped: {s1:?}");
        assert!(s1.ids.is_empty());
        // 删除照常落定、孤儿保留待下次。
        assert_eq!(store.memo_count().unwrap(), 2);
        assert!(store.attachment_data("att-x").unwrap().is_some());

        // 坏行移除后，下次定删恢复回收。
        store
            .conn
            .execute(
                "DELETE FROM memos WHERE id_text = 'm-bad'",
                [],
            )
            .unwrap();
        let s2 = store.remove_memo("m-b").unwrap();
        assert!(!s2.skipped);
        assert_eq!(s2.ids, vec!["att-x"]);
    }

    #[test]
    fn manifest_only_orphan_entry_reclaimed() {
        let mut store = Store::open_in_memory().unwrap();
        store
            .upsert_memo(&memo_with_doc("m-a", "[]"))
            .unwrap();
        // 只有清单条目、没有字节行的孤儿。
        store
            .set_meta(
                "manifest_json",
                "{\"version\":1,\"attachments\":{\
                 \"att-ghost\":{\"name\":\"g.png\",\
                 \"type\":\"image/png\"}}}",
            )
            .unwrap();
        let stats = store.remove_memo("m-a").unwrap();
        assert_eq!(stats.ids, vec!["att-ghost"]);
        assert_eq!(stats.bytes, 0);
        assert!(store.attachment_names().unwrap().is_empty());
    }

    #[test]
    fn avatar_and_export_untouched_by_reclaim() {
        let mut store = Store::open_in_memory().unwrap();
        store
            .upsert_memo(&memo_with_doc(
                "m-a",
                &image_doc("att-keep"),
            ))
            .unwrap();
        store
            .upsert_memo(&memo_with_doc("m-b", "[]"))
            .unwrap();
        store
            .put_attachment("att-keep", b"keep", None)
            .unwrap();
        store
            .put_attachment("att-drop", b"drop", None)
            .unwrap();
        store
            .set_avatar(
                "m-a",
                Some(b"data:image/png;base64,AAA".to_vec()),
            )
            .unwrap();

        let stats = store.remove_memo("m-b").unwrap();
        assert_eq!(stats.ids, vec!["att-drop"]);
        // 头像（meta data URL）不经附件表、回收不扰。
        assert_eq!(
            store.get_avatar("m-a").unwrap().as_deref(),
            Some(b"data:image/png;base64,AAA".as_slice())
        );
        // 导出包：回收件不在包内、引用件在。
        let dir = std::env::temp_dir().join(format!(
            "moment-gc-export-{}",
            std::process::id()
        ));
        std::fs::create_dir_all(&dir).unwrap();
        let zip_path = dir.join("out.zip");
        store.export_backup(&zip_path).unwrap();
        let bytes = std::fs::read(&zip_path).unwrap();
        let (pkg, _mig) = parse_migrated_collect(&bytes);
        assert!(pkg.attachments.contains_key("att-keep"));
        assert!(!pkg.attachments.contains_key("att-drop"));
        std::fs::remove_dir_all(&dir).ok();
    }

    // ── feat_orphan_reclamation：兜底扫与头像面 ──

    /// 主堆积路：编辑内换图/删块只改备忘内容
    /// （upsert），旧 fid 失引后字节与清单条目
    /// 滞留——无任何定删发生时，兜底扫
    /// reclaim_orphans 须把失引面清掉且不扰仍
    /// 被引用的字节；备忘本身一篇不删。
    #[test]
    fn sweep_reclaims_block_edit_orphans_without_any_delete() {
        let mut store = Store::open_in_memory().unwrap();
        store
            .upsert_memo(&memo_with_doc("m-a", &image_doc("att-old")))
            .unwrap();
        store
            .put_attachment("att-old", b"oldbytes", Some("old.png"))
            .unwrap();
        store
            .put_attachment("att-new", b"new!", Some("new.png"))
            .unwrap();
        // 存量孤儿（无引用、无清单外来源）。
        store
            .put_attachment("att-stock", b"stock", None)
            .unwrap();
        // 换图：内容改指 att-new，att-old 失引。
        store
            .upsert_memo(&memo_with_doc("m-a", &image_doc("att-new")))
            .unwrap();

        let stats = store.reclaim_orphans().unwrap();
        assert!(!stats.skipped);
        assert_eq!(stats.ids, vec!["att-old", "att-stock"]);
        assert_eq!(stats.bytes, 8 + 5);
        assert_eq!(store.attachment_data("att-old").unwrap(), None);
        assert_eq!(store.attachment_data("att-stock").unwrap(), None);
        assert_eq!(
            store.attachment_data("att-new").unwrap().as_deref(),
            Some(b"new!".as_slice())
        );
        let names = store.attachment_names().unwrap();
        assert!(!names.contains_key("att-old"));
        assert_eq!(names["att-new"], "new.png");
        // 扫不删篇。
        assert_eq!(store.memo_count().unwrap(), 1);
        // 幂等：第二扫零回收。
        let again = store.reclaim_orphans().unwrap();
        assert_eq!(again, ReclaimStats::default());
    }

    /// 负对照：形似孤儿但仍被引用者必须保留——
    /// 共享引用、待删行引用（撤销窗内可恢复）、
    /// 画廊 items 裸串引用、背景图引用，四形态
    /// 在兜底扫下逐个无损。
    #[test]
    fn sweep_negative_controls_keep_referenced_bytes() {
        let mut store = Store::open_in_memory().unwrap();
        store
            .upsert_memo(&memo_with_doc("m-a", &image_doc("att-shared")))
            .unwrap();
        store
            .upsert_memo(&memo_with_doc("m-b", &image_doc("att-shared")))
            .unwrap();
        let mut pending =
            memo_with_doc("m-p", &image_doc("att-pending"));
        pending.deleted_at = Some(1_767_225_600_000);
        store.upsert_memo(&pending).unwrap();
        // 画廊旧形裸串条目：归一前的存量行形态
        // （强类型 Node 无此字段、upsert 产不出，
        // 直写 SQL 造存量行——普查裸串口径的防
        // 线对象正是这类行）。
        store
            .conn
            .execute(
                "INSERT INTO memos (id_json, id_text, title, \
                 pinned, created_ms, updated_ms, plain_text, \
                 memo_json) VALUES ('\"m-g\"', 'm-g', \
                 '画廊篇', 0, 0, 0, '', \
                 '{\"id\":\"m-g\",\"title\":\"画廊篇\",\
                 \"doc\":[{\"id\":\"g1\",\"type\":\"gallery\",\
                 \"attrs\":{\"items\":[\"att-gal\"]},\
                 \"children\":[]}]}')",
                [],
            )
            .unwrap();
        let bg_memo: Memo = serde_json::from_str(
            "{\"id\":\"m-bg\",\"title\":\"背景篇\",\
             \"createdAt\":\"2026-01-01T00:00:00.000Z\",\
             \"updatedAt\":\"2026-01-01T00:00:00.000Z\",\
             \"bgImage\":{\"fileId\":\"att-bg\"},\"doc\":[]}",
        )
        .unwrap();
        store.upsert_memo(&bg_memo).unwrap();
        for (fid, bytes) in [
            ("att-shared", &b"shared"[..]),
            ("att-pending", &b"pending"[..]),
            ("att-gal", &b"gallery"[..]),
            ("att-bg", &b"bgbytes"[..]),
        ] {
            store.put_attachment(fid, bytes, None).unwrap();
        }

        let stats = store.reclaim_orphans().unwrap();
        assert!(!stats.skipped);
        assert!(
            stats.ids.is_empty(),
            "负对照不得回收: {stats:?}"
        );
        for (fid, bytes) in [
            ("att-shared", &b"shared"[..]),
            ("att-pending", &b"pending"[..]),
            ("att-gal", &b"gallery"[..]),
            ("att-bg", &b"bgbytes"[..]),
        ] {
            assert_eq!(
                store.attachment_data(fid).unwrap().as_deref(),
                Some(bytes),
                "{fid} 字节无损"
            );
        }
        assert_eq!(store.attachment_count().unwrap(), 4);
    }

    /// 死篇头像条目摘除：avatars_json 里持引篇
    /// 已不存在的条目（定删旧形态遗留）由兜底
    /// 扫摘除、活篇条目无损；且定删一篇带头像
    /// 的备忘时，其条目在 remove_memo 同事务内
    /// 一并摘除（不再永久滞留）。
    #[test]
    fn sweep_prunes_dead_avatar_entries_keeps_live() {
        let mut store = Store::open_in_memory().unwrap();
        store
            .upsert_memo(&memo_with_doc("m-a", "[]"))
            .unwrap();
        store
            .set_avatar(
                "m-a",
                Some(b"data:image/png;base64,LIVE".to_vec()),
            )
            .unwrap();
        // 死条目：无此备忘行（旧定删遗留形态）。
        store
            .set_avatar(
                "m-ghost",
                Some(b"data:image/png;base64,GHOST".to_vec()),
            )
            .unwrap();

        let stats = store.reclaim_orphans().unwrap();
        assert!(!stats.skipped && !stats.avatars_skipped);
        assert_eq!(stats.avatars, 1);
        assert!(stats.avatar_bytes > 0);
        assert_eq!(store.get_avatar("m-ghost").unwrap(), None);
        assert_eq!(
            store.get_avatar("m-a").unwrap().as_deref(),
            Some(b"data:image/png;base64,LIVE".as_slice())
        );

        // 定删同事务摘除：m-b 带头像定删后条目
        // 不留。
        store
            .upsert_memo(&memo_with_doc("m-b", "[]"))
            .unwrap();
        store
            .set_avatar(
                "m-b",
                Some(b"data:image/png;base64,BEE".to_vec()),
            )
            .unwrap();
        let s2 = store.remove_memo("m-b").unwrap();
        assert_eq!(s2.avatars, 1);
        assert_eq!(store.get_avatar("m-b").unwrap(), None);
        assert_eq!(
            store.get_avatar("m-a").unwrap().as_deref(),
            Some(b"data:image/png;base64,LIVE".as_slice())
        );
    }

    /// 兜底扫的跳过口径与定删快路同源：坏行在
    /// 位时整扫 skipped、附件与头像条目全保留；
    /// 坏行移除后恢复回收。
    #[test]
    fn sweep_skips_everything_on_unparseable_row() {
        let mut store = Store::open_in_memory().unwrap();
        store
            .upsert_memo(&memo_with_doc("m-a", "[]"))
            .unwrap();
        store
            .put_attachment("att-x", b"orphan", None)
            .unwrap();
        store
            .set_avatar(
                "m-ghost",
                Some(b"data:image/png;base64,GHOST".to_vec()),
            )
            .unwrap();
        store
            .conn
            .execute(
                "INSERT INTO memos (id_json, id_text, title, \
                 pinned, created_ms, updated_ms, plain_text, \
                 memo_json) VALUES ('\"m-bad\"', 'm-bad', \
                 '坏行', 0, 0, 0, '', 'not-json{')",
                [],
            )
            .unwrap();

        let s1 = store.reclaim_orphans().unwrap();
        assert!(s1.skipped, "扫描未成须 skipped: {s1:?}");
        assert!(s1.ids.is_empty() && s1.avatars == 0);
        assert!(store.attachment_data("att-x").unwrap().is_some());
        assert!(store.get_avatar("m-ghost").unwrap().is_some());

        store
            .conn
            .execute(
                "DELETE FROM memos WHERE id_text = 'm-bad'",
                [],
            )
            .unwrap();
        let s2 = store.reclaim_orphans().unwrap();
        assert!(!s2.skipped);
        assert_eq!(s2.ids, vec!["att-x"]);
        assert_eq!(s2.avatars, 1);
    }

    /// 头像面独立跳过：avatars_json 存量损坏
    /// （非对象）时只冻结头像面——附件面照常
    /// 回收、损坏原文逐字保留待人工处置。
    #[test]
    fn sweep_avatars_skipped_when_avatars_json_corrupt() {
        let mut store = Store::open_in_memory().unwrap();
        store
            .upsert_memo(&memo_with_doc("m-a", "[]"))
            .unwrap();
        store
            .put_attachment("att-x", b"orphan", None)
            .unwrap();
        store
            .conn
            .execute(
                "INSERT OR REPLACE INTO meta (key, value) \
                 VALUES ('avatars_json', 'corrupt{')",
                [],
            )
            .unwrap();

        let stats = store.reclaim_orphans().unwrap();
        assert!(!stats.skipped);
        assert!(stats.avatars_skipped);
        assert_eq!(stats.avatars, 0);
        assert_eq!(stats.ids, vec!["att-x"]);
        let raw: String = store
            .conn
            .query_row(
                "SELECT value FROM meta \
                 WHERE key = 'avatars_json'",
                [],
                |r| r.get(0),
            )
            .unwrap();
        assert_eq!(raw, "corrupt{");
    }
}

#[cfg(test)]
mod hashtag_search_tests {
    use super::*;

    fn memo(id: &str, body: &str, updated: &str) -> Memo {
        serde_json::from_value(serde_json::json!({
            "id": id,
            "title": format!("篇{id}"),
            "createdAt": "2026-01-02T03:04:05.000Z",
            "updatedAt": updated,
            "doc": [
                { "type": "paragraph", "id": format!("{id}-p1"),
                  "children": [{ "text": body }] }
            ]
        }))
        .unwrap()
    }

    /// 标签值搜索映射（2026-12-04 hashtag 恢复线
    /// 实测坐实并锁）：标签以纯文本 #值 存在于正文，
    /// 双形态 haystack 均含 # 原文（判定单源
    /// core::search，2026-12-08 双路统一后 FTS 双列
    /// spaced/plain 候选 + core 复验）——带 # 查询
    /// 只命中真带标签的篇，
    /// 不带 # 查询按值子串命中全部含值篇。两输入形
    /// 态都命中目标篇、无关篇与纯提及篇不被 # 查询
    /// 误命中（负对照），编辑改标签后旧值即时零命
    /// 中、新值命中（upsert 的 FTS 先删后插收敛）。
    #[test]
    fn hashtag_value_search_mapping() {
        let mut store = Store::open_in_memory().unwrap();
        store.upsert_memo(&memo("tag-a", "周末去爬山 #标签 好天气", "2026-01-02T03:04:05.000Z")).unwrap();
        store.upsert_memo(&memo("tag-b", "四天三夜 #旅行日记 完结", "2026-01-03T03:04:05.000Z")).unwrap();
        store.upsert_memo(&memo("tag-c", "普通正文没有标记", "2026-01-04T03:04:05.000Z")).unwrap();
        store.upsert_memo(&memo("tag-d", "标签在句中无井号", "2026-01-05T03:04:05.000Z")).unwrap();
        store.upsert_memo(&memo("lat-a", "trip notes #travel and #travel2024 end", "2026-01-06T03:04:05.000Z")).unwrap();
        store.upsert_memo(&memo("lat-b", "travel without hash", "2026-01-07T03:04:05.000Z")).unwrap();

        // 带 # ：只命中带标签篇（纯提及篇 tag-d /
        // lat-b 为负对照）。
        assert_eq!(store.search("#标签").unwrap(), vec!["tag-a".to_string()]);
        assert_eq!(store.search("#旅行日记").unwrap(), vec!["tag-b".to_string()]);
        assert_eq!(store.search("#travel").unwrap(), vec!["lat-a".to_string()]);
        assert_eq!(store.search("#travel2024").unwrap(), vec!["lat-a".to_string()]);
        // 不带 # ：按值命中全部含值篇（标签篇的正文
        // 本含值原文，一并命中是值映射的应有之义）。
        let mut hits = store.search("标签").unwrap();
        hits.sort();
        assert_eq!(hits, vec!["tag-a".to_string(), "tag-d".to_string()]);
        assert_eq!(store.search("旅行日记").unwrap(), vec!["tag-b".to_string()]);
        let mut hits = store.search("travel").unwrap();
        hits.sort();
        assert_eq!(hits, vec!["lat-a".to_string(), "lat-b".to_string()]);
        // 不存在的值：两形态皆空。
        assert!(store.search("#不存在的标签").unwrap().is_empty());
        assert!(store.search("不存在的值").unwrap().is_empty());

        // 紧贴前文（无空格分隔）同样成标签、同样命中。
        store.upsert_memo(&memo("mid-a", "爬山#标签紧贴前文", "2026-01-08T03:04:05.000Z")).unwrap();
        let mut hits = store.search("#标签").unwrap();
        hits.sort();
        assert_eq!(hits, vec!["mid-a".to_string(), "tag-a".to_string()]);
        // 编辑收敛：改标签后旧值零命中、新值命中。
        store.upsert_memo(&memo("mid-a", "爬山#新标签紧贴前文", "2026-01-09T03:04:05.000Z")).unwrap();
        assert_eq!(store.search("#标签").unwrap(), vec!["tag-a".to_string()]);
        assert_eq!(store.search("#新标签").unwrap(), vec!["mid-a".to_string()]);
        assert_eq!(store.search("新标签").unwrap(), vec!["mid-a".to_string()]);
    }
}

#[cfg(test)]
mod search_dual_unify_tests {
    use super::*;

    fn memo(
        id: &str,
        title: &str,
        updated: &str,
        pinned: bool,
        deleted: bool,
        doc: serde_json::Value,
    ) -> Memo {
        let mut v = serde_json::json!({
            "id": id, "title": title, "pinned": pinned,
            "createdAt": "2026-01-01T00:00:00.000Z",
            "updatedAt": updated, "doc": doc,
        });
        if deleted {
            v["deletedAt"] = serde_json::json!(1767225600000i64);
        }
        serde_json::from_value(v).unwrap()
    }

    fn para(id: &str, text: &str) -> serde_json::Value {
        serde_json::json!({
            "id": id, "type": "paragraph",
            "children": [{ "text": text }],
        })
    }

    /// 双路一致契约（fix_search_dual_unify）：同一夹
    /// 具集上，storage search（SQL 候选 + core 复
    /// 验）与 core search_matches 直判（Web 消费面
    /// 同谓词）逐查询同集同序——候选超集不变式由
    /// 本表锁，任一候选路漏检（FTS/LIKE/全扫回退）
    /// 即红。夹具与 probe_search_hits 同源形态
    /// （D1 跨段/D2 跨字段/D3 meta/待删/大小写/通
    /// 配字面），另加 Unicode 大小写与 NUL 两面。
    /// 显式期望值先行（行为锁），派生对照随后
    /// （双路恒等锁），不以派生值冒充期望。
    #[test]
    fn storage_search_matches_core_predicate() {
        // 列表序 = pinned DESC, updated_ms DESC，下
        // 表即期望序（待删篇置顶+最新仍排除）。
        let memos = vec![
            memo("pin", "置顶命中篇", "2026-01-02T00:00:00.000Z", true, false,
                 serde_json::json!([para("p1", "松针泉在置顶正文")])),
            memo("del", "待删命中篇", "2026-01-09T00:00:00.000Z", true, true,
                 serde_json::json!([para("p2", "松针泉在待删正文")])),
            memo("title", "松针泉标题篇", "2026-01-08T00:00:00.000Z", false, false,
                 serde_json::json!([para("p3", "无针正文甲")])),
            memo("body", "正文命中篇", "2026-01-07T00:00:00.000Z", false, false,
                 serde_json::json!([para("p4", "山间松针泉水清")])),
            memo("crosspara", "跨段篇", "2026-01-06T00:00:00.000Z", false, false,
                 serde_json::json!([para("p5", "段尾松针"), para("p6", "泉水潺潺")])),
            memo("crossfield", "跨界甲", "2026-01-05T00:00:00.000Z", false, false,
                 serde_json::json!([para("p7", "乙丙丁戊")])),
            memo("linkmeta", "链接卡篇", "2026-01-04T00:00:00.000Z", false, false,
                 serde_json::json!([
                     { "id": "c1", "type": "link-card",
                       "url": "https://example.com/x",
                       "meta": { "title": "卡片针词标题", "source": "Example" },
                       "children": [{ "text": "" }] },
                     para("p8", "普通正文"),
                 ])),
            memo("case", "大小写篇", "2026-01-03T00:00:00.000Z", false, false,
                 serde_json::json!([para("p9", "AlphaNeedle Émile 100% a_b #标签甲")])),
            memo("nul", "空字符篇", "2026-01-01T12:00:00.000Z", false, false,
                 serde_json::json!([para("p10", "前\0后针词")])),
            memo("plain", "无关篇", "2026-01-01T00:00:00.000Z", false, false,
                 serde_json::json!([para("p11", "完全无关的内容")])),
        ];
        let mut store = Store::open_in_memory().unwrap();
        for m in &memos {
            store.upsert_memo(m).unwrap();
        }
        let ids = |v: &[&str]| -> Vec<String> {
            v.iter().map(|s| s.to_string()).collect()
        };
        // D1：跨段短语双路同命中（旧 Web 漏检面）。
        assert_eq!(
            store.search("松针泉").unwrap(),
            ids(&["pin", "title", "body", "crosspara"]));
        // D2：跨字段带空格双路同命中（旧存储漏检
        // 面）；无空格跨字段仍不命中（不发明邻接）。
        assert_eq!(store.search("甲 乙").unwrap(), ids(&["crossfield"]));
        assert!(store.search("甲乙").unwrap().is_empty());
        // D3：meta.title 双路同命中（旧存储漏检
        // 面）；两字短式走 LIKE 双列同命中。
        assert_eq!(store.search("卡片针词").unwrap(), ids(&["linkmeta"]));
        assert_eq!(store.search("卡片").unwrap(), ids(&["linkmeta"]));
        // 空查询：存储列表 API 契约回空集（core 判
        // 定层恒命中，两面分工见 search 头注）。
        assert!(store.search("").unwrap().is_empty());
        assert!(store.search("   ").unwrap().is_empty());

        let queries = [
            "松针泉", "松针", "泉", " 松针泉 ", "待删命中",
            "甲 乙", "甲乙", "卡片针词", "卡片", "针词",
            "alphaneedle", "ALPHANEEDLE", "needle",
            "alpha needle", "émile", "ÉMILE", "ém",
            "100%", "%", "a_b", "_", "#标签甲", "标签甲",
            "后针词", "前\0后", "\0", "不存在的词组qxq",
            "example.com", "普通正文", "置顶",
        ];
        // 期望序基表（pinned→updated 降序，del 在
        // 位但恒排除）。
        let ordered: Vec<&Memo> = vec![
            &memos[0], &memos[1], &memos[2], &memos[3],
            &memos[4], &memos[5], &memos[6], &memos[7],
            &memos[8], &memos[9],
        ];
        for q in queries {
            let expected: Vec<String> = ordered
                .iter()
                .filter(|m| {
                    m.deleted_at.is_none()
                        && moment_core::search_matches(m, q)
                })
                .map(|m| m.id.to_string())
                .collect();
            assert_eq!(
                store.search(q).unwrap(),
                expected,
                "双路分叉 q={q:?}"
            );
        }
    }

    /// 旧库迁移 + 只读回退：旧形态库（plain_text
    /// 原样、FTS title/content、无版本戳，形态逐字
    /// 按统一前 SCHEMA）——只读打开不迁移、search
    /// 全扫回退仍双路一致（D2/D3 命中）；可写打开
    /// 迁移重建双形态索引并升戳，重开幂等、命中
    /// 不变，memo_json 原文不动。
    #[test]
    fn legacy_index_migrates_and_readonly_falls_back() {
        let dir = std::env::temp_dir().join(format!(
            "moment-search-migrate-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        std::fs::create_dir_all(&dir).unwrap();
        let path = dir.join("legacy.db");
        let crossfield = memo(
            "crossfield", "跨界甲", "2026-01-05T00:00:00.000Z",
            false, false,
            serde_json::json!([para("p1", "乙丙丁戊")]));
        let linkmeta = memo(
            "linkmeta", "链接卡篇", "2026-01-04T00:00:00.000Z",
            false, false,
            serde_json::json!([
                { "id": "c1", "type": "link-card",
                  "url": "https://example.com/x",
                  "meta": { "title": "卡片针词标题" },
                  "children": [{ "text": "" }] },
                para("p2", "普通正文"),
            ]));
        {
            let conn = Connection::open(&path).unwrap();
            conn.execute_batch(
                "CREATE TABLE memos (
                    id_json TEXT PRIMARY KEY, id_text TEXT NOT NULL,
                    title TEXT, pinned INTEGER NOT NULL DEFAULT 0,
                    created_ms INTEGER, updated_ms INTEGER,
                    plain_text TEXT NOT NULL, memo_json TEXT NOT NULL);
                 CREATE TABLE attachments (
                    id TEXT PRIMARY KEY, data BLOB NOT NULL);
                 CREATE TABLE meta (
                    key TEXT PRIMARY KEY, value TEXT NOT NULL);
                 CREATE VIRTUAL TABLE memos_fts USING fts5(
                    id UNINDEXED, title, content,
                    tokenize='trigram');",
            )
            .unwrap();
            for (m, plain) in [
                (&crossfield, "乙丙丁戊"),
                (&linkmeta, "普通正文"),
            ] {
                conn.execute(
                    "INSERT INTO memos (id_json, id_text, title, \
                     pinned, created_ms, updated_ms, plain_text, \
                     memo_json) VALUES (?1, ?2, ?3, 0, 1, ?4, ?5, ?6)",
                    params![
                        serde_json::to_string(&m.id).unwrap(),
                        m.id.to_string(),
                        m.title,
                        m.updated_at.to_millis(),
                        plain,
                        serde_json::to_string(m).unwrap(),
                    ],
                )
                .unwrap();
                conn.execute(
                    "INSERT INTO memos_fts (id, title, content) \
                     VALUES (?1, ?2, ?3)",
                    params![
                        m.id.to_string(),
                        m.title.clone().unwrap_or_default(),
                        plain,
                    ],
                )
                .unwrap();
            }
        }
        // 只读：不迁移（无戳），全扫回退保 D2/D3。
        let ro = Store::open_readonly(&path).unwrap();
        assert_eq!(
            ro.search("甲 乙").unwrap(),
            vec!["crossfield".to_string()]);
        assert_eq!(
            ro.search("卡片针词").unwrap(),
            vec!["linkmeta".to_string()]);
        assert_eq!(
            ro.search("卡片").unwrap(),
            vec!["linkmeta".to_string()]);
        drop(ro);
        // 可写：迁移升戳 + 双形态列就绪，命中不变。
        let store = Store::open(&path).unwrap();
        assert_eq!(
            store.meta("search_index_version").unwrap().as_deref(),
            Some("1"));
        let spaced: String = store
            .conn
            .query_row(
                "SELECT search_text FROM memos \
                 WHERE id_text = 'linkmeta'",
                [],
                |r| r.get(0),
            )
            .unwrap();
        assert!(spaced.contains("卡片针词标题"), "{spaced}");
        assert_eq!(
            store.search("甲 乙").unwrap(),
            vec!["crossfield".to_string()]);
        assert_eq!(
            store.search("卡片针词").unwrap(),
            vec!["linkmeta".to_string()]);
        drop(store);
        // 重开幂等：戳在位零重建、命中仍同。
        let store = Store::open(&path).unwrap();
        assert_eq!(
            store.search("甲 乙").unwrap(),
            vec!["crossfield".to_string()]);
        std::fs::remove_dir_all(&dir).ok();
    }
}
