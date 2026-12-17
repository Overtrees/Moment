//! 附件入店单点（内容去重，依据
//! docs/reports/refactor_behavior_wc_20261207.md §2 缺陷
//! 登记）：媒体路（handle_media_files）、附件路
//! （attach_one）、粘贴图（pasteImage）三入口此前各自
//! gen_id + put_attachment_blob + manifest 登记、重复附件
//! 不去重（同字节线性膨胀）。本模块收口为唯一入店漏斗：
//!
//! · 无单文件门（用户 2026-12-09 裁定，Apple 备忘录
//!   标准）：不设单文件上限，约束只来自实际存储介质
//!   （本地存储；iCloud/其他云服务接入后同理）。
//!   入店写失败按介质满归类——QuotaExceededError 投
//!   attach.storage_full 明确报存储不足，余错沿既有
//!   save_failed 支；本模块记 Diag 决策行。真流式
//!   （任务36）：漏斗收 Blob/File 本体——指纹经
//!   Blob.stream() 分块增量（blobio + core
//!   ContentHasher）、去重复核双流逐块比对、入店
//!   Blob 本体直落 IDB，整文件不驻留 JS/WASM 堆。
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
//!   并发双添加经 funnel_gate 整漏斗串行（尾巴1），
//!   后发必见先发登记、去重不被竞态绕过。
//! · 引用/回收口径不变：复用 fid 后多块共引同一字节，
//!   孤儿判定认存续引用集（core orphan_attachment_ids，
//!   W-b 对账口径）——删一篇仍有他篇引用即不回收，
//!   全零引用才回收字节 + 清单条目同笔，无需引用计数。

use dioxus::prelude::*;
use serde_json::{json, Value};
use std::collections::BTreeMap;
use wasm_bindgen::JsValue;

// 策略单源 core::attach（ios_sync 双端同规）：
// 指纹/候选/存储不足判定不在本文件另持副本。
use moment_core::attach::{dedup_candidates, is_storage_full_msg};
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

/// 入店失败：存储不足（介质满，用户面
/// attach.storage_full）、源 Blob 流读失败（用户
/// 面沿调用方既有 read_failed/save_failed 支）或
/// IDB put 一般失败（save_failed 支）。
pub(crate) enum StoreErr {
    StorageFull,
    Read(JsValue),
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

/// 入店串行门（尾巴1 并发去重根治）：漏斗全程
/// （manifest 快照→指纹→候选复核→put→登记）互斥。
/// 此前快照在指纹 await 前读：首发指纹窗内二次选同
/// 文件（大文件窗宽、真实路径），双 spawn 同读无此
/// 条目的旧快照、双双判无候选、双存两份字节两登记
/// ——去重被并发绕过。只把快照挪到指纹后仍留 put+
/// 登记窗竞态（后发指纹先完即双存），故整漏斗串行：
/// 后发等先发登记落地再读快照，必命中去重。批内本
/// 就逐个 await、媒体/附件/粘贴跨路并发改排队，指
/// 纹串行不增单发延迟。单线程 WASM：thread_local
/// 状态 + Waker 队列即可，无锁无新依赖。
mod funnel_gate {
    use std::cell::RefCell;
    use std::collections::VecDeque;
    use std::future::poll_fn;
    use std::task::{Poll, Waker};

    #[derive(Default)]
    struct Gate {
        busy: bool,
        next_id: u64,
        granted: u64,
        waiters: VecDeque<(u64, Waker)>,
    }

    thread_local! {
        static GATE: RefCell<Gate> = RefCell::new(Gate::default());
    }

    pub(super) struct Guard;

    impl Drop for Guard {
        fn drop(&mut self) {
            GATE.with(|g| {
                let mut g = g.borrow_mut();
                if let Some((id, waker)) = g.waiters.pop_front() {
                    // 忙位直传队首：granted 认领前新来者
                    // 仍排队，不插队不双持。
                    g.granted = id;
                    waker.wake();
                } else {
                    g.busy = false;
                }
            });
        }
    }

    /// 取门；回 (守卫, 是否排过队) 供 Diag 记决策。
    pub(super) async fn acquire() -> (Guard, bool) {
        let mut my_id = 0u64;
        let mut queued = false;
        poll_fn(|cx| {
            GATE.with(|g| {
                let mut g = g.borrow_mut();
                if my_id != 0 && g.granted == my_id {
                    g.granted = 0;
                    return Poll::Ready(());
                }
                if my_id == 0 && !g.busy {
                    g.busy = true;
                    return Poll::Ready(());
                }
                if my_id == 0 {
                    g.next_id += 1;
                    my_id = g.next_id;
                    queued = true;
                }
                // 同 id 只留最新 waker（重 poll 不重复入队）
                if let Some(slot) =
                    g.waiters.iter_mut().find(|(id, _)| *id == my_id)
                {
                    slot.1 = cx.waker().clone();
                } else {
                    g.waiters.push_back((my_id, cx.waker().clone()));
                }
                Poll::Pending
            })
        })
        .await;
        (Guard, queued)
    }

    #[cfg(test)]
    mod tests {
        use super::*;
        use std::future::Future;
        use std::pin::Pin;
        use std::sync::Arc;
        use std::task::{Context, Wake};

        struct Noop;
        impl Wake for Noop {
            fn wake(self: Arc<Self>) {}
        }

        fn poll_once<F: Future>(f: &mut Pin<Box<F>>) -> Poll<F::Output> {
            let w = Waker::from(Arc::new(Noop));
            f.as_mut().poll(&mut Context::from_waker(&w))
        }

        /// 串行语义：持门时第二取门 Pending，释放后
        /// 队首认领、第三者仍排队（忙位直传不插队）。
        #[test]
        fn gate_serializes_fifo() {
            let mut a = Box::pin(acquire());
            let (guard_a, queued_a) = match poll_once(&mut a) {
                Poll::Ready(v) => v,
                Poll::Pending => panic!("首取应直达"),
            };
            assert!(!queued_a);
            let mut b = Box::pin(acquire());
            assert!(poll_once(&mut b).is_pending());
            let mut c = Box::pin(acquire());
            assert!(poll_once(&mut c).is_pending());
            drop(guard_a);
            // b 已被 granted，c 在 b 认领前不得插队
            assert!(poll_once(&mut c).is_pending());
            let (guard_b, queued_b) = match poll_once(&mut b) {
                Poll::Ready(v) => v,
                Poll::Pending => panic!("队首应认领"),
            };
            assert!(queued_b);
            assert!(poll_once(&mut c).is_pending());
            drop(guard_b);
            let (_guard_c, queued_c) = match poll_once(&mut c) {
                Poll::Ready(v) => v,
                Poll::Pending => panic!("次位应认领"),
            };
            assert!(queued_c);
        }
    }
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

/// 附件入店漏斗：内容去重（命中复用既有
/// fid、不入店）→ 新存 Blob 本体（保序队列落地）
/// + manifest 登记 {name, type, hash, size}
/// （register_manifest 新鲜重读收口，调用方不再持
/// 整表）。复用时回填指纹同经登记收口。new_fid 由
/// 调用方预生成（gen_id 在 editor 域），复用时弃
/// 置不用。manifest 信号由调用方传入（呈现层同源
/// 信号）。源为 Blob/File 本体（任务36）：指纹流
/// 式增量、复核双流比对、入店零整读。
pub(crate) async fn store_attachment(
    manifest: Signal<String>,
    name: &str,
    mime: &str,
    blob: &web_sys::Blob,
    new_fid: String,
) -> Result<Stored, StoreErr> {
    // 串行门守全程（见 funnel_gate）：快照必须在门内
    // 读，后发等先发登记落地后才判候选。
    let (_gate, queued) = funnel_gate::acquire().await;
    if queued {
        crate::diag::log(
            "ATTACH",
            &format!("attach funnel queued: {name} (concurrent store)"),
        );
    }
    let man: Value = serde_json::from_str(&manifest.read())
        .unwrap_or_else(|_| json!({"version": 1}));
    let (hash, size) = crate::blobio::hash_blob(blob)
        .await
        .map_err(StoreErr::Read)?;
    for cand in dedup_candidates(
        &manifest_entries(&man),
        name,
        mime,
        &hash,
        size as usize,
    ) {
        // 逐字节复核（双流逐块）：哈希只作索引，碰撞
        // 或清单/字节漂移（候选字节已回收/被换）时不
        // 等即跳过、照常新存；候选读失败同不等口径。
        let hit = match crate::persist::get_attachment_blob(&cand).await {
            Some(old) => crate::blobio::blobs_equal(&old, blob)
                .await
                .unwrap_or(false),
            None => false,
        };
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
                entry["size"] = json!(size);
                register_manifest(manifest, &cand, entry).await;
            }
            crate::diag::log(
                "ATTACH",
                &format!(
                    "attach dedup hit: reuse {cand} for {name} {size}B (skip store) src=attach-store"
                ),
            );
            return Ok(Stored::Reused(cand));
        }
        crate::diag::log(
            "ATTACH",
            &format!(
                "attach dedup candidate {cand} bytes differ for {name}, storing new src=attach-store"
            ),
        );
    }
    crate::persist::put_attachment_blob(&new_fid, blob)
        .await
        .map_err(|e| {
            if is_storage_full_msg(&format!("{e:?}")) {
                crate::diag::log_warn(
                    "ATTACH",
                    &format!("attach storage full: {name} {size}B src=attach-store"),
                );
                StoreErr::StorageFull
            } else {
                StoreErr::Put(e)
            }
        })?;
    register_manifest(
        manifest,
        &new_fid,
        json!({"name": name, "type": mime, "hash": hash, "size": size}),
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
