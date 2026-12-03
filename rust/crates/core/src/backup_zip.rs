//! 备份 ZIP 的读写：包结构 = memos.json + manifest.json +
//! attachments/<id> 原始字节。
//!
//! 读取面口径（用户 2026-11-29 裁定组）：**不设任何体积
//! 限额、防爆不靠体积门**——条目数、单文件大小、解压总
//! 量、整包字节全不限，导入只剩结构校验（zip 格式、必
//! 备条目、模型解析、迁移归一）；防解压炸弹靠解析的内
//! 存模型本身：解析器从文件/游标**增量读**，逐条目以有
//! 界缓冲解码，附件字节边解边交给调用方的
//! [`AttachmentSink`]（原生落暂存文件），解析器自身不
//! 持有任何附件字节——小包解出 GiB 级内容也只占一格
//! 缓冲的内存。解压总量与条目数只**计账**（见
//! [`BackupStats`]，供导入统计与 Diag），不作拒绝判据。
//!
//! 沿革：旧「整包 50MiB」限额长在读侧，库长过限额当天
//! 自产 zip 回读即被自己的校验拒（2026-11-29 桥验收实
//! 证：52MiB 自产 zip 回读 TooLarge、全部写前快照门瘫
//! 痪、用户备份只出不进）；当日先按出处分级（外来保留
//! 解压炸弹三限、自产不限），同日用户改判三限全删 +
//! 防爆从根解决——分级（BackupReadPolicy）与自产专用
//! 读面随之整组退役，整包驻留的解析模型同批换成流式
//! （见 docs/reports/fix_backup_zip_cap.md §六）。
//!
//! 驻留边界（如实登记）：memos.json / manifest.json 两
//! 个文本条目整条读入内存（备忘文本量级，结构累积的对
//! 象本体）；附件永不整包驻留。写侧（write_backup_zip）
//! 仍是整包内存构建——导出是用户主动触发的单向产出、
//! 不构成校验门，其流式化另行留账（报告 §六）。
//! 本模块只依赖 zip 的 deflate（纯 Rust 后端），可在 wasm 目标
//! 下编译——Web 端与原生端共用同一套包格式代码。

use std::collections::BTreeMap;
use std::io::{Cursor, Read, Seek, Write};

use crate::backup::{BackupFile, Manifest};
use crate::migrate::MigrationStats;

/// 解码计账（只记不拦）：条目总数、全部条目解压字节总
/// 量、附件解压字节量，随解析增量累积，供导入统计与
/// Diag 报数。任何数值都不作拒绝判据——全仓不存在以
/// 体积拒绝导入的分支。
#[derive(Debug, Clone, Copy, Default, PartialEq, Eq)]
pub struct BackupStats {
    /// zip 内条目总数（含非附件条目）。
    pub entries: usize,
    /// 实际解压读出的字节总量（文本条目 + 附件）。
    pub expanded_bytes: u64,
    /// 附件条目数。
    pub attachments: usize,
    /// 附件解压字节量。
    pub attachment_bytes: u64,
    /// manifest 声明却缺 ZIP 条目的附件数（覆盖缺口计
    /// 账，见 [`BackupPackage::missing_attachments`]；
    /// 只记不拦——拒绝与否由导入落点以
    /// [`BackupPackage::require_complete`] 判）。
    pub missing_attachments: usize,
}

/// 附件接收端：解析器逐条目把解码流交给 sink，sink 决
/// 定落点（暂存文件 / 计数丢弃 / 收集成内存），解析器
/// 自身不持有任何附件字节。契约：`store` 必须把
/// `reader` 读尽——读尽时 zip 层完成该条目的 CRC 校
/// 验，损坏在此报错、整包解析失败。
pub trait AttachmentSink {
    /// sink 交回的附件句柄（暂存文件引用 / 字节数 /
    /// 字节本体等），随包带回调用方。
    type Output;
    fn store(&mut self, id: &str, reader: &mut dyn Read) -> Result<Self::Output>;
}

/// 计数 sink：边解边计数、字节即弃——校验/计数面专用。
/// 解码全程只有 io::copy 的一格缓冲在内存里。
#[derive(Debug, Default)]
pub struct CountingSink {
    /// 已过的附件条目数。
    pub files: usize,
    /// 已过的附件字节总量。
    pub bytes: u64,
}

impl AttachmentSink for CountingSink {
    type Output = u64;
    fn store(&mut self, _id: &str, reader: &mut dyn Read) -> Result<u64> {
        let n = std::io::copy(reader, &mut std::io::sink())?;
        self.files += 1;
        self.bytes += n;
        Ok(n)
    }
}

/// 收集 sink：附件整条读入内存（小包消费方与测试用；
/// Web 应用导入的落点是 OPFS 逐份写文件、其 persist 层
/// 当前以整份字节为输入单位，故走本 sink——口径差登
/// 记见报告 §六）。解析仍逐条目增量，只是字节在 sink
/// 侧累积。
#[derive(Debug, Default, Clone, Copy)]
pub struct CollectingSink;

impl AttachmentSink for CollectingSink {
    type Output = Vec<u8>;
    fn store(&mut self, _id: &str, reader: &mut dyn Read) -> Result<Vec<u8>> {
        let mut buf = Vec::new();
        reader.read_to_end(&mut buf)?;
        Ok(buf)
    }
}

/// 一个完整解析校验过的备份包。manifest 已建模（第五步）：
/// 读入即 `Manifest` 模型、写出由模型序列化，原文透传退役。
/// 附件以 sink 交回的句柄 `T` 承载（暂存文件引用 / 字节
/// 数 / 字节本体），包本体不预设附件在内存里。
#[derive(Debug, Clone, PartialEq)]
pub struct BackupPackage<T> {
    pub backup: BackupFile,
    pub manifest: Manifest,
    pub attachments: BTreeMap<String, T>,
    /// 解析期计账（只记不拦，见 [`BackupStats`]）。
    pub stats: BackupStats,
    /// 附件覆盖缺口：manifest 声明的附件 id 中没有对
    /// 应 ZIP 条目的那些（升序）。校验方向单向——
    /// manifest 含未被备忘引用的条目是现行设计，只查
    /// 「声明 ⊆ 实有条目」；ZIP 里多出的未声明条目不
    /// 在此列（照常收录）。缺口非空的包导入落库即留
    /// 悬空引用，导入落点必须先过
    /// [`BackupPackage::require_complete`]。
    pub missing_attachments: Vec<String>,
}

impl<T> BackupPackage<T> {
    /// 导入落库前的覆盖门：manifest 声明的每个附件都
    /// 必须有 ZIP 条目在包内，缺一即整包拒绝（导入方
    /// 据此报「附件不完整，请重新导入」）。校验/计数
    /// 等只读消费方不经本门，仍可读缺口包做计账。
    pub fn require_complete(&self) -> Result<()> {
        if self.missing_attachments.is_empty() {
            Ok(())
        } else {
            Err(BackupZipError::IncompleteAttachments(
                self.missing_attachments.clone(),
            ))
        }
    }
}

#[derive(Debug)]
pub enum BackupZipError {
    Zip(zip::result::ZipError),
    Json(serde_json::Error),
    Io(std::io::Error),
    MissingEntry(&'static str),
    /// manifest 声明的附件在包内没有条目（id 升序）：
    /// 导入落库会留悬空引用，整包拒绝。
    IncompleteAttachments(Vec<String>),
}

impl std::fmt::Display for BackupZipError {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            BackupZipError::Zip(e) => write!(f, "zip: {e}"),
            BackupZipError::Json(e) => write!(f, "json: {e}"),
            BackupZipError::Io(e) => write!(f, "io: {e}"),
            BackupZipError::MissingEntry(n) => write!(f, "backup missing entry: {n}"),
            BackupZipError::IncompleteAttachments(ids) => write!(
                f,
                "backup attachments incomplete: {} declared entries missing from package ({})",
                ids.len(),
                ids.join(",")
            ),
        }
    }
}
impl std::error::Error for BackupZipError {}
impl From<zip::result::ZipError> for BackupZipError {
    fn from(e: zip::result::ZipError) -> Self {
        BackupZipError::Zip(e)
    }
}
impl From<serde_json::Error> for BackupZipError {
    fn from(e: serde_json::Error) -> Self {
        BackupZipError::Json(e)
    }
}
impl From<std::io::Error> for BackupZipError {
    fn from(e: std::io::Error) -> Self {
        BackupZipError::Io(e)
    }
}

pub type Result<T> = std::result::Result<T, BackupZipError>;

/// 流式解析并校验一个备份 ZIP 的全部内容（主线口径：
/// memos.json 与 manifest.json 须为现行原生形，旧形态在
/// 此解析失败）。`src` 是文件或游标（增量读，不整包驻
/// 留）；附件逐条目以解码流交给 `sink`，解析器不持有附
/// 件字节。校验不过，调用方一行数据都不该动。旧备份走
/// [`read_backup_zip_migrated_from`]（D2 迁移通道入口）。
pub fn read_backup_zip_from<R: Read + Seek, S: AttachmentSink>(
    src: R,
    sink: &mut S,
) -> Result<BackupPackage<S::Output>> {
    Ok(read_package(src, false, sink)?.0)
}

/// 经迁移通道流式解析一个备份 ZIP：memos.json 与
/// manifest.json 先以原始 JSON 过 core::migrate 归一
/// （旧形态只在此处合法），再交模型解析；返回包与归一
/// 命中统计。用户导入备份的唯一入口（去兼容第三步 D2 /
/// 第四步收紧 / 第五步 manifest 建模）。
pub fn read_backup_zip_migrated_from<R: Read + Seek, S: AttachmentSink>(
    src: R,
    sink: &mut S,
) -> Result<(BackupPackage<S::Output>, MigrationStats)> {
    let (pkg, stats) = read_package(src, true, sink)?;
    Ok((pkg, stats.unwrap_or_default()))
}

fn read_package<R: Read + Seek, S: AttachmentSink>(
    src: R,
    migrated: bool,
    sink: &mut S,
) -> Result<(BackupPackage<S::Output>, Option<MigrationStats>)> {
    let mut archive = zip::ZipArchive::new(src)?;
    let mut stats = BackupStats {
        entries: archive.len(),
        ..BackupStats::default()
    };

    let memos_json = read_entry(&mut archive, "memos.json")?;
    stats.expanded_bytes += memos_json.len() as u64;
    let (backup, mut mig_stats) = if migrated {
        let mut value: serde_json::Value = serde_json::from_slice(&memos_json)?;
        let stats = crate::migrate::normalize_value(&mut value);
        (serde_json::from_value::<BackupFile>(value)?, Some(stats))
    } else {
        (serde_json::from_slice(&memos_json)?, None)
    };

    let manifest_bytes = read_entry(&mut archive, "manifest.json")?;
    stats.expanded_bytes += manifest_bytes.len() as u64;
    let manifest: Manifest = if let Some(stats) = mig_stats.as_mut() {
        let mut value: serde_json::Value = serde_json::from_slice(&manifest_bytes)?;
        crate::migrate::normalize_manifest_value(&mut value, stats);
        serde_json::from_value::<Manifest>(value)?
    } else {
        serde_json::from_slice(&manifest_bytes)?
    };

    let mut attachments: BTreeMap<String, S::Output> = BTreeMap::new();
    for i in 0..archive.len() {
        let mut entry = archive.by_index(i)?;
        let name = entry.name().to_string();
        if let Some(id) = name.strip_prefix("attachments/") {
            if id.is_empty() {
                continue;
            }
            // 解码流先过计账读头再进 sink：字节计数在解
            // 决面单点累积，与 sink 落点无关、只记不拦。
            let mut counted = CountingReader {
                inner: &mut entry,
                count: 0,
            };
            let out = sink.store(id, &mut counted)?;
            stats.attachment_bytes += counted.count;
            stats.expanded_bytes += counted.count;
            stats.attachments += 1;
            attachments.insert(id.to_string(), out);
        }
    }

    // 覆盖缺口计账（解析面单点）：manifest 声明键减去
    // 实有条目键。方向单向（见 BackupPackage 字段注）；
    // BTreeMap 键序即升序，缺口表天然有序。
    let missing_attachments: Vec<String> = manifest
        .attachments
        .keys()
        .filter(|id| !attachments.contains_key(*id))
        .cloned()
        .collect();
    stats.missing_attachments = missing_attachments.len();

    Ok((
        BackupPackage {
            backup,
            manifest,
            attachments,
            stats,
            missing_attachments,
        },
        mig_stats,
    ))
}

/// 计账读头：包在条目解码流外层，只数流过的字节。
struct CountingReader<'a> {
    inner: &'a mut (dyn Read + 'a),
    count: u64,
}

impl Read for CountingReader<'_> {
    fn read(&mut self, buf: &mut [u8]) -> std::io::Result<usize> {
        let n = self.inner.read(buf)?;
        self.count += n as u64;
        Ok(n)
    }
}

/// 隔离区条目名：存量加载隔离出的结构坏篇原文随备份导出
/// 时的附带文件（JSON 数组文档）。导入侧不读此条目（包内
/// 未知条目本就忽略），坏篇原文因此能随备份离开设备被抢
/// 救、又不污染 memos.json 的严格导入口径。
pub const QUARANTINE_ENTRY: &str = "quarantine.json";

/// 组装一个备份 ZIP（原生形）：memos.json 与 manifest.json
/// 均由模型直出序列化，附件逐 id 写原始字节。
pub fn write_backup_zip(
    backup: &BackupFile,
    manifest: &Manifest,
    attachments: &BTreeMap<String, Vec<u8>>,
) -> Result<Vec<u8>> {
    write_backup_zip_impl(backup, manifest, attachments, None)
}

/// 同 [`write_backup_zip`]，另附隔离区原文条目
/// （[`QUARANTINE_ENTRY`]，内容为隔离区文档序列化原文）。
pub fn write_backup_zip_with_quarantine(
    backup: &BackupFile,
    manifest: &Manifest,
    attachments: &BTreeMap<String, Vec<u8>>,
    quarantine_json: &str,
) -> Result<Vec<u8>> {
    write_backup_zip_impl(backup, manifest, attachments, Some(quarantine_json))
}

fn write_backup_zip_impl(
    backup: &BackupFile,
    manifest: &Manifest,
    attachments: &BTreeMap<String, Vec<u8>>,
    quarantine_json: Option<&str>,
) -> Result<Vec<u8>> {
    let mut writer = zip::ZipWriter::new(Cursor::new(Vec::new()));
    let opts = zip::write::SimpleFileOptions::default()
        .compression_method(zip::CompressionMethod::Deflated);
    writer.start_file("memos.json", opts)?;
    writer.write_all(serde_json::to_string(backup)?.as_bytes())?;
    writer.start_file("manifest.json", opts)?;
    writer.write_all(serde_json::to_string(manifest)?.as_bytes())?;
    if let Some(q) = quarantine_json {
        writer.start_file(QUARANTINE_ENTRY, opts)?;
        writer.write_all(q.as_bytes())?;
    }
    for (id, data) in attachments {
        writer.start_file(format!("attachments/{id}"), opts)?;
        writer.write_all(data)?;
    }
    let cursor = writer.finish()?;
    Ok(cursor.into_inner())
}

fn read_entry<R: Read + Seek>(
    archive: &mut zip::ZipArchive<R>,
    name: &'static str,
) -> Result<Vec<u8>> {
    match archive.by_name(name) {
        Ok(mut entry) => {
            let mut buf = Vec::new();
            entry.read_to_end(&mut buf)?;
            Ok(buf)
        }
        Err(zip::result::ZipError::FileNotFound) => Err(BackupZipError::MissingEntry(name)),
        Err(e) => Err(BackupZipError::Zip(e)),
    }
}
