//! 附件入店单点（fix1 附件超大拒绝 + 内容去重，依据
//! docs/reports/refactor_behavior_wc_20261207.md §2 缺陷
//! 登记）：媒体路（handle_media_files）、附件路
//! （attach_one）、粘贴图（pasteImage）三入口此前各自
//! gen_id + put_attachment + manifest 登记，无大小拒绝面
//! （12MiB 全量入 IDB、配额耗尽才呈现）、重复附件不去重
//! （同字节线性膨胀）。本模块收口为唯一入店漏斗：
//!
//! · 上限：全仓无附件单件口径（导入包体积限额已于
//!   2026-11-29 用户裁定全删，见 core backup_zip 头注；
//!   DEVELOPMENT.md「导入包 50MB」为旧口径残留），故以
//!   探针实证的 12MiB 为界立拒绝面——单件 > 12MiB 拒绝
//!   入店（恰 12MiB 接受，上限含界），入口先以
//!   File.size 预检免整读入内存，漏斗内再以字节长复检
//!   （粘贴路字节已在手边、且防入口漏检）。拒绝的用户面
//!   由调用方投 errbadge attach.too_large（与既有三支
//!   同式），本模块记 Diag 决策行。
//! · 去重：manifest 条目增登内容指纹 {hash, size}
//!   （hash = core fnv1a_64 十六进制，与对账哈希单源）。
//!   同 (hash, size, name, type) 命中候选后回读既有字节
//!   逐字节复核，相等才复用既有 fid 跳过入店——FNV 只作
//!   索引、碰撞/清单与字节漂移时复核不等即照常新存，
//!   不会把不同字节误认同一附件。name/type 入去重键的
//!   依据：manifest 条目同时是字节登记与呈现标签（文件
//!   行名/图片判定 manifest 优先，见 blocks.rs），同字节
//!   异名是两个不同标签的附件，复用 fid 会让后者显示
//!   前者名——故异名同字节仍各存一份（登记口径）。
//!   存量条目无 hash（旧版/导入）：同 name/type 候选同样
//!   回读复核，命中复用并回填 hash/size，后续走索引路。
//! · 引用/回收口径不变：复用 fid 后多块共引同一字节，
//!   孤儿判定认存续引用集（core orphan_attachment_ids，
//!   W-b 对账口径）——删一篇仍有他篇引用即不回收，
//!   全零引用才回收字节 + 清单条目同笔，无需引用计数。

use serde_json::{json, Value};
use wasm_bindgen::JsValue;

/// 单个附件字节上限（含界）：> 此值拒绝入店。
pub(crate) const MAX_ATTACHMENT_BYTES: usize = 12 * 1024 * 1024;

/// 入店结局：新存（fid 为调用方预生成的 new_fid）或
/// 去重复用既有 fid。
pub(crate) enum Stored {
    New(String),
    Reused(String),
}

impl Stored {
    pub(crate) fn fid(&self) -> &str {
        match self {
            Stored::New(f) | Stored::Reused(f) => f,
        }
    }
}

/// 入店失败：超大拒绝（用户面 attach.too_large）或
/// IDB put 失败（用户面沿调用方既有 save_failed 支）。
pub(crate) enum StoreErr {
    TooLarge,
    Put(JsValue),
}

/// 字节长是否超上限（纯判定，入口 File.size 预检与
/// 漏斗复检共用同一界）。
pub(crate) fn is_too_large(len: usize) -> bool {
    len > MAX_ATTACHMENT_BYTES
}

/// 内容指纹：core FNV-1a 64 单源，十六进制定宽。
fn content_hash(bytes: &[u8]) -> String {
    format!("{:016x}", moment_core::fnv1a_64(bytes))
}

/// 去重候选 fid 集（纯判定）：manifest.attachments 中
/// name/type 相同，且（hash/size 与新字节一致，或存量
/// 条目尚无 hash 待回读复核）的条目。序按清单键序
/// （serde_json Map 默认 BTree 序，确定性）。
fn dedup_candidates(
    man: &Value,
    name: &str,
    mime: &str,
    hash: &str,
    size: usize,
) -> Vec<String> {
    let Some(atts) = man.get("attachments").and_then(|a| a.as_object()) else {
        return Vec::new();
    };
    atts.iter()
        .filter(|(_, e)| {
            e.get("name").and_then(|v| v.as_str()) == Some(name)
                && e.get("type").and_then(|v| v.as_str()) == Some(mime)
                && match e.get("hash").and_then(|v| v.as_str()) {
                    Some(h) => {
                        h == hash
                            && e.get("size").and_then(|v| v.as_u64())
                                == Some(size as u64)
                    }
                    None => true,
                }
        })
        .map(|(fid, _)| fid.clone())
        .collect()
}

/// 附件入店漏斗：超大拒绝 → 内容去重（命中复用既有
/// fid、不入店）→ 新存字节 + manifest 登记
/// {name, type, hash, size}。man 由调用方持有并负责
/// 落盘（save_manifest）；复用时 man 可能被回填指纹，
/// 调用方照常落盘即可。new_fid 由调用方预生成（gen_id
/// 在 editor 域），复用时弃置不用。
pub(crate) async fn store_attachment(
    man: &mut Value,
    name: &str,
    mime: &str,
    bytes: &[u8],
    new_fid: String,
) -> Result<Stored, StoreErr> {
    if is_too_large(bytes.len()) {
        crate::diag::log_warn(
            "ATTACH",
            &format!(
                "attach too large rejected: {name} {mime} {}B > {}B cap",
                bytes.len(),
                MAX_ATTACHMENT_BYTES
            ),
        );
        return Err(StoreErr::TooLarge);
    }
    if !man.get("attachments").map(|a| a.is_object()).unwrap_or(false) {
        man["attachments"] = json!({});
    }
    let hash = content_hash(bytes);
    for cand in dedup_candidates(man, name, mime, &hash, bytes.len()) {
        // 逐字节复核：哈希只作索引，碰撞或清单/字节漂移
        // （候选字节已回收/被换）时不等即跳过、照常新存。
        let hit = crate::persist::get_attachment(&cand)
            .await
            .map(|old| old == bytes)
            .unwrap_or(false);
        if hit {
            // 存量条目回填指纹，后续同文件走索引路免回读
            // 同名异内容候选。
            man["attachments"][&cand]["hash"] = json!(hash);
            man["attachments"][&cand]["size"] = json!(bytes.len());
            crate::diag::log(
                "ATTACH",
                &format!(
                    "attach dedup hit: reuse {cand} for {name} {}B (skip store)",
                    bytes.len()
                ),
            );
            return Ok(Stored::Reused(cand));
        }
        crate::diag::log(
            "ATTACH",
            &format!(
                "attach dedup candidate {cand} bytes differ for {name}, storing new"
            ),
        );
    }
    crate::persist::put_attachment(&new_fid, bytes)
        .await
        .map_err(StoreErr::Put)?;
    man["attachments"][&new_fid] =
        json!({"name": name, "type": mime, "hash": hash, "size": bytes.len()});
    Ok(Stored::New(new_fid))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn cap_boundary_inclusive() {
        assert!(!is_too_large(MAX_ATTACHMENT_BYTES));
        assert!(is_too_large(MAX_ATTACHMENT_BYTES + 1));
        assert!(!is_too_large(0));
    }

    #[test]
    fn candidates_match_hash_name_type() {
        let man = json!({"version": 1, "attachments": {
            "hit": {"name": "a.txt", "type": "text/plain", "hash": "abc", "size": 3},
            "diffname": {"name": "b.txt", "type": "text/plain", "hash": "abc", "size": 3},
            "difftype": {"name": "a.txt", "type": "text/markdown", "hash": "abc", "size": 3},
            "diffhash": {"name": "a.txt", "type": "text/plain", "hash": "def", "size": 3},
            "diffsize": {"name": "a.txt", "type": "text/plain", "hash": "abc", "size": 4},
            "legacy": {"name": "a.txt", "type": "text/plain"},
            "legacy-diffname": {"name": "c.txt", "type": "text/plain"}
        }});
        let cands = dedup_candidates(&man, "a.txt", "text/plain", "abc", 3);
        assert_eq!(cands, vec!["hit".to_string(), "legacy".to_string()]);
    }

    #[test]
    fn candidates_empty_without_attachments() {
        assert!(dedup_candidates(&json!({"version": 1}), "a", "t", "h", 1).is_empty());
        assert!(dedup_candidates(&json!({"attachments": []}), "a", "t", "h", 1).is_empty());
    }

    #[test]
    fn hash_stable_and_content_sensitive() {
        assert_eq!(content_hash(b"moment"), content_hash(b"moment"));
        assert_ne!(content_hash(b"moment"), content_hash(b"Moment"));
        assert_eq!(content_hash(b"").len(), 16);
    }
}
