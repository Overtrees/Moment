//! 附件入店策略单源（ios_sync，2026-12-08）：
//! 上限与去重口径原只在 Web `attach.rs` 一份，
//! iOS 原生入口未同步（fix_registered_batch1
//! §2 遗留）。策略判定下沉本模块双端消费：
//! Web 漏斗（IDB + manifest JSON）与 storage
//! 漏斗（SQLite + manifest_json，iOS 经 FFI）
//! 只留各自的字节存取与登记落盘，界、指纹、
//! 候选判定只此一处。
//!
//! 口径（批一裁定，双端同规）：单件 > 12MiB
//! 拒绝、恰 12MiB 接受，只管新增入店入口、
//! 导入路不设门；去重键 (hash, size, name,
//! type)，hash = fnv1a_64 十六进制只作索引，
//! 命中候选须回读逐字节复核才复用 fid（复核
//! 在各端漏斗）；异名同字节各存（manifest
//! 兼呈现标签）；存量条目无 hash 时同
//! name/type 候选回读复核、命中回填指纹。

use crate::backup::AttachmentMeta;
use std::collections::BTreeMap;

/// 单个附件字节上限（含界）：> 此值拒绝入店。
pub const MAX_ATTACHMENT_BYTES: usize = 12 * 1024 * 1024;

/// 字节长是否超上限（纯判定，入口预检与漏斗
/// 复检共用同一界）。
pub fn is_too_large(len: usize) -> bool {
    len > MAX_ATTACHMENT_BYTES
}

/// 内容指纹：fnv1a_64 单源，十六进制定宽。
pub fn content_hash(bytes: &[u8]) -> String {
    format!("{:016x}", crate::fnv1a_64(bytes))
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
    fn cap_boundary_inclusive() {
        assert!(!is_too_large(MAX_ATTACHMENT_BYTES));
        assert!(is_too_large(MAX_ATTACHMENT_BYTES + 1));
        assert!(!is_too_large(0));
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
