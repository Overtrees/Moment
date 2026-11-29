//! 备份 ZIP 的读写：包结构 = memos.json + manifest.json +
//! attachments/<id> 原始字节。体积限额按读取面分级（见
//! [`BackupReadPolicy`]）：外来文件沿用原版校验限额（条目
//! 3000 / 单文件 50MiB / 解压总量 200MiB）防解压炸弹；自产
//! 包（桥快照铸造/回读/恢复）不限额——限额若加在自产面，
//! 库长过限额当天导出与快照即被自己的校验拒（2026-11-29
//! 桥验收实证：52MiB 自产 zip 回读 TooLarge、全部写前快照
//! 门瘫痪，见 docs/reports/fix_backup_zip_cap.md）。
//! 旧「整包 50MiB」限额已删：压缩后字节数不是风险维度
//! （字节在调用方已整段驻留内存，膨胀风险由解压总量计
//! 账单独管），且它正是顶穿点。
//! 本模块只依赖 zip 的 deflate（纯 Rust 后端），可在 wasm 目标
//! 下编译——Web 端与原生端共用同一套包格式代码。

use std::collections::BTreeMap;
use std::io::{Cursor, Read, Write};

use crate::backup::{BackupFile, Manifest};
use crate::migrate::MigrationStats;

/// 外来文件限额（仅 [`BackupReadPolicy::External`] 生效）：
/// 解压炸弹防线——条目数、单条目解压后大小、全部内容解压
/// 后总量。内存里成包的体积与库本体同阶，这三项管的是
/// 「小文件解压成大内存」的放大比，不是库的合法规模。
pub const MAX_ENTRIES: usize = 3000;
pub const MAX_ENTRY_BYTES: u64 = 50 * 1024 * 1024;
pub const MAX_EXPANDED_BYTES: u64 = 200 * 1024 * 1024;

/// 备份包读取面分级：同一个解析器、两套限额口径，按包的
/// 出处在调用点声明，不按内容猜。
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum BackupReadPolicy {
    /// 外来文件（用户经文件选择器导入的备份，来源不可
    /// 信）：全套限额生效。
    External,
    /// 自产包（本应用经同一构建器写出、存放在应用沙盒
    /// 内的桥快照）：不限额。自产包的体积由库本体决定，
    /// 读不回自产包等于备份/快照功能随库增长自动失效。
    Own,
}

impl BackupReadPolicy {
    fn enforces_limits(self) -> bool {
        matches!(self, BackupReadPolicy::External)
    }
}

/// 一个完整解析校验过的备份包。manifest 已建模（第五步）：
/// 读入即 `Manifest` 模型、写出由模型序列化，原文透传退役。
#[derive(Debug, Clone, PartialEq)]
pub struct BackupPackage {
    pub backup: BackupFile,
    pub manifest: Manifest,
    pub attachments: BTreeMap<String, Vec<u8>>,
}

#[derive(Debug)]
pub enum BackupZipError {
    Zip(zip::result::ZipError),
    Json(serde_json::Error),
    Io(std::io::Error),
    MissingEntry(&'static str),
    /// 超限说明在构造点按限额常量拼成完整句子（哪个维度、
    /// 上限多少），调用方原样透出即为用户可读错误。
    TooLarge(String),
}

impl std::fmt::Display for BackupZipError {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            BackupZipError::Zip(e) => write!(f, "zip: {e}"),
            BackupZipError::Json(e) => write!(f, "json: {e}"),
            BackupZipError::Io(e) => write!(f, "io: {e}"),
            BackupZipError::MissingEntry(n) => write!(f, "backup missing entry: {n}"),
            BackupZipError::TooLarge(w) => write!(f, "backup too large: {w}"),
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

/// 解析并校验一个备份 ZIP 的全部内容（主线口径：memos.json
/// 与 manifest.json 须为现行原生形，旧形态在此解析失败）。
/// 校验不过，调用方一行数据都不该动。旧备份走
/// [`read_backup_zip_migrated`]（D2 迁移通道入口）。
pub fn read_backup_zip(bytes: &[u8]) -> Result<BackupPackage> {
    Ok(read_package(bytes, false, BackupReadPolicy::External)?.0)
}

/// 经迁移通道解析一个备份 ZIP：memos.json 与 manifest.json
/// 先以原始 JSON 过 core::migrate 归一（旧形态只在此处
/// 合法），再交模型解析；返回包与归一命中统计。用户导入
/// 备份的唯一入口（去兼容第三步 D2 / 第四步收紧 / 第五步
/// manifest 建模）。
pub fn read_backup_zip_migrated(
    bytes: &[u8],
) -> Result<(BackupPackage, MigrationStats)> {
    let (pkg, stats) = read_package(bytes, true, BackupReadPolicy::External)?;
    Ok((pkg, stats.unwrap_or_default()))
}

/// 自产包的迁移通道读（[`BackupReadPolicy::Own`]）：桥快照
/// 的回读校验与按快照恢复专用——包由本应用自产、存沙盒
/// 内，出处可信，不设体积限额。除限额面外与
/// [`read_backup_zip_migrated`] 逐项同口径（结构校验、旧
/// 形态归一、validate-then-swap 的校验全量不变）。
pub fn read_backup_zip_migrated_own(
    bytes: &[u8],
) -> Result<(BackupPackage, MigrationStats)> {
    let (pkg, stats) = read_package(bytes, true, BackupReadPolicy::Own)?;
    Ok((pkg, stats.unwrap_or_default()))
}

fn read_package(
    bytes: &[u8],
    migrated: bool,
    policy: BackupReadPolicy,
) -> Result<(BackupPackage, Option<MigrationStats>)> {
    let limited = policy.enforces_limits();
    let mut archive = zip::ZipArchive::new(Cursor::new(bytes))?;
    if limited && archive.len() > MAX_ENTRIES {
        return Err(BackupZipError::TooLarge(format!(
            "entry count over the {MAX_ENTRIES}-entry limit"
        )));
    }

    let memos_json = read_entry(&mut archive, "memos.json", limited)?;
    let (backup, mut mig_stats) = if migrated {
        let mut value: serde_json::Value = serde_json::from_slice(&memos_json)?;
        let stats = crate::migrate::normalize_value(&mut value);
        (serde_json::from_value::<BackupFile>(value)?, Some(stats))
    } else {
        (serde_json::from_slice(&memos_json)?, None)
    };

    let manifest_bytes = read_entry(&mut archive, "manifest.json", limited)?;
    let manifest: Manifest = if let Some(stats) = mig_stats.as_mut() {
        let mut value: serde_json::Value = serde_json::from_slice(&manifest_bytes)?;
        crate::migrate::normalize_manifest_value(&mut value, stats);
        serde_json::from_value::<Manifest>(value)?
    } else {
        serde_json::from_slice(&manifest_bytes)?
    };

    let mut attachments: BTreeMap<String, Vec<u8>> = BTreeMap::new();
    let mut expanded: u64 = memos_json.len() as u64 + manifest_bytes.len() as u64;
    for i in 0..archive.len() {
        let mut entry = archive.by_index(i)?;
        let name = entry.name().to_string();
        if let Some(id) = name.strip_prefix("attachments/") {
            if id.is_empty() {
                continue;
            }
            if limited && entry.size() > MAX_ENTRY_BYTES {
                return Err(BackupZipError::TooLarge(format!(
                    "attachment over the {} MiB per-file limit",
                    MAX_ENTRY_BYTES / 1024 / 1024
                )));
            }
            let mut buf = Vec::new();
            entry.read_to_end(&mut buf)?;
            expanded += buf.len() as u64;
            if limited && expanded > MAX_EXPANDED_BYTES {
                return Err(BackupZipError::TooLarge(format!(
                    "expanded content over the {} MiB limit",
                    MAX_EXPANDED_BYTES / 1024 / 1024
                )));
            }
            attachments.insert(id.to_string(), buf);
        }
    }

    Ok((
        BackupPackage {
            backup,
            manifest,
            attachments,
        },
        mig_stats,
    ))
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

fn read_entry(
    archive: &mut zip::ZipArchive<Cursor<&[u8]>>,
    name: &'static str,
    limited: bool,
) -> Result<Vec<u8>> {
    match archive.by_name(name) {
        Ok(mut entry) => {
            if limited && entry.size() > MAX_ENTRY_BYTES {
                return Err(BackupZipError::TooLarge(format!(
                    "{name} over the {} MiB per-file limit",
                    MAX_ENTRY_BYTES / 1024 / 1024
                )));
            }
            let mut buf = Vec::new();
            entry.read_to_end(&mut buf)?;
            Ok(buf)
        }
        Err(zip::result::ZipError::FileNotFound) => Err(BackupZipError::MissingEntry(name)),
        Err(e) => Err(BackupZipError::Zip(e)),
    }
}
