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

use dioxus::prelude::*;
use serde_json::{json, Value};
use std::collections::BTreeMap;
use wasm_bindgen::JsValue;

// 策略单源 core::attach（ios_sync 双端同规）：
// 上限/指纹/候选判定不在本文件另持副本。
pub(crate) use moment_core::attach::{
    is_too_large, MAX_ATTACHMENT_BYTES,
};
use moment_core::attach::{content_hash, dedup_candidates};
use moment_core::AttachmentMeta;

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

/// manifest JSON → core 条目表（候选判定入
/// core 前的形态转换；非对象条目按空条目计，
/// 与旧 JSON 直读口径同：name/type 不合即非
/// 候选）。
fn manifest_entries(
    man: &Value,
) -> BTreeMap<String, AttachmentMeta> {
    let Some(atts) =
        man.get("attachments").and_then(|a| a.as_object())
    else {
        return BTreeMap::new();
    };
    atts.iter()
        .map(|(fid, e)| {
            (
                fid.clone(),
                AttachmentMeta {
                    name: e
                        .get("name")
                        .and_then(|v| v.as_str())
                        .unwrap_or_default()
                        .to_string(),
                    mime: e
                        .get("type")
                        .and_then(|v| v.as_str())
                        .unwrap_or_default()
                        .to_string(),
                    hash: e
                        .get("hash")
                        .and_then(|v| v.as_str())
                        .unwrap_or_default()
                        .to_string(),
                    size: e
                        .get("size")
                        .and_then(|v| v.as_u64())
                        .unwrap_or_default(),
                },
            )
        })
        .collect()
}

/// manifest 登记收口（attachq）：字节落地/复用确认后
/// 新鲜重读信号、同步段内插入条目并 set、再经世代队
/// 列落盘。旧形态调用方在 put await 前读整表、await 后
/// 整表 set+save——并发插入时后到者以旧基底覆盖先到
/// 者登记（字节+块在、manifest 条目丢，导出/呈现面
/// 缺声明）；put 入保序队列后 await 窗口更宽，必须在
/// 落地后重读。重读→set 无 await 间隔，单线程内不交
/// 错；save_manifest 同键合并只落最新整表，而最新整
/// 表已含先到者条目（信号 set 先于落盘提交）。
async fn register_manifest(
    mut manifest: Signal<String>,
    fid: &str,
    entry: Value,
) {
    let mut man: Value = serde_json::from_str(&manifest.read())
        .unwrap_or_else(|_| json!({"version": 1}));
    if !man.get("attachments").map(|a| a.is_object()).unwrap_or(false) {
        man["attachments"] = json!({});
    }
    man["attachments"][fid] = entry;
    let man_str = man.to_string();
    manifest.set(man_str.clone());
    let _ = crate::persist::save_manifest(&man_str).await;
}

/// 附件入店漏斗：超大拒绝 → 内容去重（命中复用既有
/// fid、不入店）→ 新存字节（保序队列落地）+ manifest
/// 登记 {name, type, hash, size}（register_manifest
/// 新鲜重读收口，调用方不再持整表）。复用时回填指纹
/// 同经登记收口。new_fid 由调用方预生成（gen_id 在
/// editor 域），复用时弃置不用。manifest 信号由调用
/// 方传入（呈现层同源信号）。
pub(crate) async fn store_attachment(
    manifest: Signal<String>,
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
    let man: Value = serde_json::from_str(&manifest.read())
        .unwrap_or_else(|_| json!({"version": 1}));
    let hash = content_hash(bytes);
    for cand in dedup_candidates(&manifest_entries(&man), name, mime, &hash, bytes.len()) {
        // 逐字节复核：哈希只作索引，碰撞或清单/字节漂移
        // （候选字节已回收/被换）时不等即跳过、照常新存。
        let hit = crate::persist::get_attachment(&cand)
            .await
            .map(|old| old == bytes)
            .unwrap_or(false);
        if hit {
            // 存量条目回填指纹，后续同文件走索引路免回读
            // 同名异内容候选。登记以新鲜整表为准：候选条
            // 目若已被并发回收摘除，不复活整条、只在仍在
            // 册时回填。
            let cur: Value = serde_json::from_str(&manifest.read())
                .unwrap_or_else(|_| json!({"version": 1}));
            if let Some(entry) = cur
                .get("attachments")
                .and_then(|a| a.get(&cand))
                .cloned()
            {
                let mut entry = entry;
                entry["hash"] = json!(hash);
                entry["size"] = json!(bytes.len());
                register_manifest(manifest, &cand, entry).await;
            }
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
    register_manifest(
        manifest,
        &new_fid,
        json!({"name": name, "type": mime, "hash": hash, "size": bytes.len()}),
    )
    .await;
    Ok(Stored::New(new_fid))
}

#[cfg(test)]
mod tests {
    use super::*;

    /// 形态转换：hash/size 缺失条目转空指纹（core
    /// 存量候选口径），非对象 attachments 回空表。
    #[test]
    fn manifest_entries_conversion() {
        let man = json!({"version": 1, "attachments": {
            "hit": {"name": "a.txt", "type": "text/plain", "hash": "abc", "size": 3},
            "legacy": {"name": "a.txt", "type": "text/plain"}
        }});
        let entries = manifest_entries(&man);
        assert_eq!(entries["hit"].hash, "abc");
        assert_eq!(entries["hit"].size, 3);
        assert!(entries["legacy"].hash.is_empty());
        assert!(manifest_entries(&json!({"attachments": []})).is_empty());
    }
}
