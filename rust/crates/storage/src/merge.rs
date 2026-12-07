//! 合并导入落库（产品审计 P-05）：与整库替换
//! （swap_library）并列的第二条导入链。流程三段：
//! preview（流式解析校验 + 与现库分类对账，只读
//! 不落库，计划与暂存附件挂 Store.pending_merge）
//! → apply（单事务落计划：插篇/插附件/清单与头像
//! 合并，现库其余内容逐字节不动）/ cancel（弃计
//! 划，暂存随 Drop 整目录回收，活库零触碰）。
//! 分类与变换的语义单点在 moment_core::merge，本
//! 文件只负责现库取数（逐篇模型/附件字节流式比
//! 对）与事务落库。

use std::collections::{BTreeMap, BTreeSet};
use std::io::Read;
use std::path::Path;

use rusqlite::{params, OptionalExtension as _};

use super::{
    Result, StagedAttachment, StagingArea, StagingSink, Store, StoreError,
    SEED_DEMO_BACKFILL_KEY,
};

/// 待决合并计划：preview 解析出的包（附件在暂存
/// 区）+ 合并计划 + 迁移回执。暂存区随本结构同
/// 生共死——结构被弃（cancel/被新 preview 顶替/
/// Store 析构）时暂存目录整删，活库不受影响。
pub struct PendingMerge {
    #[allow(dead_code)]
    staging: StagingArea,
    pkg: moment_core::BackupPackage<StagedAttachment>,
    plan: moment_core::MergePlan,
    mig: moment_core::MigrationStats,
}

/// 合并落库统计（与预览同源：计数取自计划预览）。
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct MergeStats {
    pub added: usize,
    pub identical: usize,
    pub copies: usize,
    pub already_merged: usize,
    pub attachments_added: usize,
    pub attachments_duplicate: usize,
    pub attachments_conflicting: usize,
}

impl MergeStats {
    fn from_preview(p: &moment_core::MergePreview) -> Self {
        MergeStats {
            added: p.new_memos.len(),
            identical: p.identical_count,
            copies: p.conflicts.len(),
            already_merged: p.already_merged_count,
            attachments_added: p.new_attachment_ids.len(),
            attachments_duplicate: p.duplicate_attachment_count,
            attachments_conflicting: p.conflicting_attachment_ids.len(),
        }
    }
}

fn invalid(msg: &str) -> StoreError {
    StoreError::Io(std::io::Error::new(
        std::io::ErrorKind::InvalidData,
        msg.to_string(),
    ))
}

impl Store {
    /// 合并预览：流式解析校验备份 ZIP（与替换导入
    /// 同一迁移通道），与现库逐篇/逐附件分类对账，
    /// 返回预览与迁移回执。只读不落库——唯一附带
    /// 写是现库取数走 list_memos_tolerant 时对存量
    /// 坏行的隔离记账（读路径既有行为，非合并引
    /// 入）。计划挂 pending_merge，须由 apply 或
    /// cancel 消费；重复 preview 以新计划顶替旧的。
    pub fn preview_merge_backup(
        &mut self,
        zip_path: &Path,
        copy_title_suffix: &str,
    ) -> Result<(moment_core::MergePreview, moment_core::MigrationStats)> {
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
        // 覆盖门（C3-6）：合并导入与替换导入/validate 同
        // 一 require_complete 判据、落计划前整包拒绝——
        // manifest 声明附件缺条目的包合并落库会留悬空引
        // 用（merged_manifest 只登记实落字节，引用篇照插）。
        // 旧形态只靠双端 UI 在 stage 校验段先行拦截，API
        // 本体无门（调用方约定非机制）；现收口 preview 单
        // 点，拒绝时无待决计划、活库零触碰（暂存随退出清）。
        pkg.require_complete()?;
        let plan = self.plan_against_current(&pkg, copy_title_suffix)?;
        let preview = plan.preview.clone();
        let mig_out = mig.clone();
        self.pending_merge = Some(PendingMerge {
            staging,
            pkg,
            plan,
            mig,
        });
        Ok((preview, mig_out))
    }

    /// 落库待决合并计划（单事务）：插新篇与冲突副
    /// 本、并入新附件字节、清单/头像按 core 合并规
    /// 则落 meta。无待决计划或只读句柄如实报错。
    /// 种子收口与替换导入同纪律：合并前库为空且
    /// 有篇并入时，导入动作本身终结 demo 补入问
    /// 题，同事务盖收口戳；非空库合并生命周期旗
    /// 一律不动。
    pub fn apply_merge_backup(
        &mut self,
    ) -> Result<(MergeStats, moment_core::MigrationStats)> {
        if self.read_only {
            return Err(invalid("read-only store cannot apply merge"));
        }
        let pending = self
            .pending_merge
            .take()
            .ok_or_else(|| invalid("no pending merge preview"))?;
        let PendingMerge {
            staging: _staging,
            pkg,
            plan,
            mig,
        } = pending;

        // 事务前读（事务借用连接后不能再走 &self 读面）。
        let pre_count = self.memo_count()?;
        let cur_manifest = self
            .meta("manifest_json")?
            .and_then(|s| moment_core::manifest_parse_lenient(&s))
            .unwrap_or_default();
        let merged_manifest =
            moment_core::merged_manifest(&cur_manifest, &pkg.manifest, &plan);
        let cur_avatars: Option<serde_json::Value> = self
            .meta("avatars_json")?
            .and_then(|s| serde_json::from_str(&s).ok());
        let merged_avatars = moment_core::merged_avatars(
            cur_avatars.as_ref(),
            pkg.backup.avatars.as_ref(),
            &plan.avatar_rekeys,
        );
        let stats = MergeStats::from_preview(&plan.preview);

        let tx = self.conn.transaction()?;
        for memo in &plan.insert_memos {
            Self::insert_memo(&tx, memo)?;
        }
        for id in &plan.insert_attachment_ids {
            let staged = pkg
                .attachments
                .get(id)
                .expect("plan attachment ids come from the parsed package");
            Self::insert_attachment(&tx, id, staged)?;
        }
        tx.execute(
            "INSERT OR REPLACE INTO meta (key, value) VALUES ('manifest_json', ?1)",
            params![serde_json::to_string(&merged_manifest)?],
        )?;
        let avatars_json = merged_avatars
            .as_ref()
            .map(|v| v.to_string())
            .unwrap_or_else(|| "null".to_string());
        tx.execute(
            "INSERT OR REPLACE INTO meta (key, value) VALUES ('avatars_json', ?1)",
            params![avatars_json],
        )?;
        if pre_count == 0 && !plan.insert_memos.is_empty() {
            Self::set_meta_tx(&tx, SEED_DEMO_BACKFILL_KEY, "1")?;
        }
        tx.commit()?;
        Ok((stats, mig))
    }

    /// 取消待决合并：弃计划与暂存，活库零触碰。
    /// 无待决计划时为空操作（幂等）。
    pub fn cancel_merge_backup(&mut self) {
        self.pending_merge = None;
    }

    /// 是否有待决合并计划（门面/测试判读用）。
    pub fn has_pending_merge(&self) -> bool {
        self.pending_merge.is_some()
    }

    /// 现库取数 + core 计划：逐篇走容错列表的模型
    /// 形（坏行不在分类面内，其 id 若被备份篇占用
    /// 会在落库时以 INSERT OR REPLACE 顶替——与替
    /// 换导入对坏行的口径一致）；附件同 id 逐个流
    /// 式比对字节（长度先行、再逐块比，不整份驻
    /// 留）。
    fn plan_against_current(
        &self,
        pkg: &moment_core::BackupPackage<StagedAttachment>,
        copy_title_suffix: &str,
    ) -> Result<moment_core::MergePlan> {
        let (memos, _bad) = self.list_memos_tolerant()?;
        let current: BTreeMap<String, moment_core::Memo> = memos
            .into_iter()
            .map(|m| (m.id.to_string(), m))
            .collect();
        let current_atts: BTreeSet<String> =
            self.attachment_ids()?.into_iter().collect();
        let incoming_atts: BTreeSet<String> =
            pkg.attachments.keys().cloned().collect();
        let mut same: BTreeSet<String> = BTreeSet::new();
        for id in incoming_atts.intersection(&current_atts) {
            if self.staged_bytes_equal(id, &pkg.attachments[id])? {
                same.insert(id.clone());
            }
        }
        Ok(moment_core::plan_merge(
            &current,
            &pkg.backup,
            &current_atts,
            &incoming_atts,
            &same,
            copy_title_suffix,
        ))
    }

    /// 暂存附件与库内同 id 附件的字节全等比对：
    /// 长度不等直接否；等长时 blob 与暂存文件同
    /// 步逐块读比，任一块不同即否。全程只有两格
    /// 64KiB 缓冲驻留。
    fn staged_bytes_equal(
        &self,
        id: &str,
        staged: &StagedAttachment,
    ) -> Result<bool> {
        let row: Option<(i64, i64)> = self
            .conn
            .query_row(
                "SELECT rowid, length(data) FROM attachments WHERE id = ?1",
                params![id],
                |r| Ok((r.get(0)?, r.get(1)?)),
            )
            .optional()?;
        let Some((rowid, len)) = row else {
            return Ok(false);
        };
        if len < 0 || len as u64 != staged.len {
            return Ok(false);
        }
        let mut blob =
            self.conn
                .blob_open("main", "attachments", "data", rowid, true)?;
        let mut file = std::fs::File::open(&staged.path)?;
        let mut bbuf = vec![0u8; 64 * 1024];
        let mut fbuf = vec![0u8; 64 * 1024];
        loop {
            let bn = read_full(&mut blob, &mut bbuf)?;
            let fnn = read_full(&mut file, &mut fbuf)?;
            if bn != fnn {
                return Ok(false);
            }
            if bn == 0 {
                return Ok(true);
            }
            if bbuf[..bn] != fbuf[..fnn] {
                return Ok(false);
            }
        }
    }
}

/// 读满缓冲或读到 EOF：返回实际字节数（0 = EOF）。
/// blob 与文件读都可能短读，逐块比对前须对齐块界。
fn read_full(
    r: &mut impl Read,
    buf: &mut [u8],
) -> std::io::Result<usize> {
    let mut n = 0;
    while n < buf.len() {
        match r.read(&mut buf[n..]) {
            Ok(0) => break,
            Ok(k) => n += k,
            Err(e) if e.kind() == std::io::ErrorKind::Interrupted => {
                continue
            }
            Err(e) => return Err(e),
        }
    }
    Ok(n)
}
