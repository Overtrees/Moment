//! 附件入店策略单源（ios_sync，2026-12-08）：
//! 上限与去重口径原只在 Web `attach.rs` 一份，
//! iOS 原生入口未同步（fix_registered_batch1
//! §2 遗留）。策略判定下沉本模块双端消费：
//! Web 漏斗（IDB + manifest JSON）与 storage
//! 漏斗（SQLite + manifest_json，iOS 经 FFI）
//! 只留各自的字节存取与登记落盘，界、指纹、
//! 候选判定只此一处。
//!
//! 口径（用户 2026-12-09 裁定，Apple 备忘录
//! 标准）：无公开单文件上限、不设单文件门，
//! 约束只来自实际存储介质（本地存储；iCloud/
//! 其他云服务接入后同理），存储不足时明确
//! 报错 attach.storage_full；去重键 (hash, size, name,
//! type)，hash = fnv1a_64 十六进制只作索引，
//! 命中候选须回读逐字节复核才复用 fid（复核
//! 在各端漏斗）；异名同字节各存（manifest
//! 兼呈现标签）；存量条目无 hash 时同
//! name/type 候选回读复核、命中回填指纹。

use crate::backup::AttachmentMeta;
use std::collections::BTreeMap;

/// 存储不足判定单源（纯判定）：SQLite
/// SQLITE_FULL / Web QuotaExceededError 等
/// 介质满信号归一——无单文件门后，入店失败
/// 的用户面只分存储不足与一般失败两类。
pub fn is_storage_full_msg(msg: &str) -> bool {
    let m = msg.to_ascii_lowercase();
    m.contains("quotaexceeded")
        || m.contains("sqlite_full")
        || m.contains("database or disk is full")
        || m.contains("no space left")
        || m.contains("disk full")
        || m.contains("storage full")
}

/// 内容指纹：fnv1a_64 单源，十六进制定宽。
/// 分块增量（64KiB/块）：大附件不另驻留副本、
/// 峰值只一份字节本体，结果与整算逐值等。
pub fn content_hash(bytes: &[u8]) -> String {
    let mut hasher = ContentHasher::new();
    hasher.update(bytes);
    hasher.finish()
}

/// 增量内容指纹（真流式入店）：字节分块喂入、
/// 不驻留本体，结果与 content_hash 整算逐值等。
/// 双端流式漏斗（storage spool / Web Blob
/// stream）共用本单点。
#[derive(Debug, Clone)]
pub struct ContentHasher {
    h: u64,
    len: u64,
}

impl Default for ContentHasher {
    fn default() -> Self {
        Self::new()
    }
}

impl ContentHasher {
    pub fn new() -> Self {
        Self {
            h: crate::FNV1A_64_OFFSET,
            len: 0,
        }
    }
    pub fn update(&mut self, chunk: &[u8]) {
        self.h = crate::fnv1a_64_update(self.h, chunk);
        self.len += chunk.len() as u64;
    }
    pub fn len(&self) -> u64 {
        self.len
    }
    pub fn is_empty(&self) -> bool {
        self.len == 0
    }
    pub fn finish(&self) -> String {
        format!("{:016x}", self.h)
    }
}

/// 去重候选 fid 集（纯判定）：manifest 条目中
/// name/type 相同，且（hash/size 与新字节一
/// 致，或存量条目尚无 hash 待回读复核）的条
/// 目。序按 BTreeMap 键序（确定性）。
pub fn dedup_candidates(
    attachments: &BTreeMap<String, AttachmentMeta>,
    name: &str,
    mime: &str,
    hash: &str,
    size: usize,
) -> Vec<String> {
    attachments
        .iter()
        .filter(|(_, e)| {
            e.name == name
                && e.mime == mime
                && if e.hash.is_empty() {
                    true
                } else {
                    e.hash == hash && e.size == size as u64
                }
        })
        .map(|(fid, _)| fid.clone())
        .collect()
}

#[cfg(test)]
mod tests {
    use super::*;

    fn meta(
        name: &str,
        mime: &str,
        hash: &str,
        size: u64,
    ) -> AttachmentMeta {
        AttachmentMeta {
            name: name.into(),
            mime: mime.into(),
            hash: hash.into(),
            size,
        }
    }

    #[test]
    fn storage_full_classification() {
        assert!(is_storage_full_msg(
            "QuotaExceededError: probe quota"
        ));
        assert!(is_storage_full_msg(
            "database or disk is full"
        ));
        assert!(is_storage_full_msg("SQLITE_FULL"));
        assert!(!is_storage_full_msg("constraint failed"));
    }

    #[test]
    fn hash_chunked_equals_whole() {
        // 跨 64KiB 块界大字节：分块指纹与整算等。
        let big: Vec<u8> = (0..200_000u32)
            .map(|i| (i % 251) as u8)
            .collect();
        assert_eq!(
            content_hash(&big),
            format!("{:016x}", crate::fnv1a_64(&big))
        );
    }

    #[test]
    fn candidates_match_hash_name_type() {
        let mut atts = BTreeMap::new();
        atts.insert("hit".into(), meta("a.txt", "text/plain", "abc", 3));
        atts.insert("diffname".into(), meta("b.txt", "text/plain", "abc", 3));
        atts.insert("difftype".into(), meta("a.txt", "text/markdown", "abc", 3));
        atts.insert("diffhash".into(), meta("a.txt", "text/plain", "def", 3));
        atts.insert("diffsize".into(), meta("a.txt", "text/plain", "abc", 4));
        atts.insert("legacy".into(), meta("a.txt", "text/plain", "", 0));
        atts.insert("legacy-diffname".into(), meta("c.txt", "text/plain", "", 0));
        let cands =
            dedup_candidates(&atts, "a.txt", "text/plain", "abc", 3);
        assert_eq!(cands, vec!["hit".to_string(), "legacy".to_string()]);
    }

    #[test]
    fn candidates_empty_without_attachments() {
        assert!(dedup_candidates(
            &BTreeMap::new(),
            "a",
            "t",
            "h",
            1
        )
        .is_empty());
    }

    #[test]
    fn hash_stable_and_content_sensitive() {
        assert_eq!(content_hash(b"moment"), content_hash(b"moment"));
        assert_ne!(content_hash(b"moment"), content_hash(b"Moment"));
        assert_eq!(content_hash(b"").len(), 16);
    }
}
