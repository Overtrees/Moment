//! 回收页与两态删除模型（feat_web_recycle_bin，用户
//! 2026-11-30 定：Web 同步原生回收页——机制/逻辑/交互/
//! UIUX/渲染细节与原生一致；同时消解双端删除模型分叉）。
//!
//! 真值源 = 原生 feat_recycle_bin（两态模型）与
//! feat_recycle_multiselect（多选规格）两报告及原生
//! MomentPendingDeletion.swift / MomentLibrary.swift /
//! MomentRecycleBin.swift 实现。纯判定核心（定删值键
//! 控裁定 / 回收集派生 / 登记序 / 最近一篇 / 孤儿附件
//! 判定 / 自动清理计划 / 占用口径）Phase 4 消融批下沉
//! core 单源（moment_core::recycle，iOS 经 FFI 同源
//! 消费）；本模块留 Web 执行面（软删 / 恢复 / 定删漏
//! 斗）收敛在本模块三个函数，首页 toast 撤销、回收页
//! 单篇与批量动作共用同一核心，不另起第二路。
//!
//! 两态模型：备忘只有「在库 / 在回收页」两态。软删 =
//! 打 deletedAt 标记落盘 + 登记进回收集（即本模块派生
//! 集）；定删只经 commit_pending_deletion 一条漏斗（回
//! 收页单篇/批量定删），漏斗内接孤儿附件回收（全库零
//! 引用才回收、与定删同笔收敛）；恢复经 restore_pending_deletion
//! 任意一篇。旧 8 秒撤销窗模型（到期真删 / 再水化按
//! 剩余窗分流一族）整套退役。toast 降为纯反馈 + 快捷
//! 撤销：呈现节奏沿旧窗 8 秒（UNDO_TOAST_MS，仅视
//! 觉），到点只收起 toast 本身、零状态副作用。
//! [218] 改判叠加：待删超 30 天启动自动定删（经同一
//! 漏斗、可关默认开）+ 回收页容量感知，见本文件
//! autopurge 段与原生 [218] 同规。
//!
//! Web 分账（与原生的形态差异，语义不变）：
//! · 原生定删走 storage 事务内 removeMemoWithReclaim
//!   （删行 + 回收同事务）；Web 备忘走 persist 增量写
//!   （SQLite save_sync 收敛 / IDB 镜像），附件字节恒
//!   在 IDB attachments 店——故 Web 漏斗为「删行落盘
//!   → 孤儿附件回收（IDB 字节 + manifest 登记）」的
//!   同笔收敛序，回收判据与原生 reclaim_orphans_tx
//!   同口径（待删篇的引用仍算引用、保留至其定删）。
//!   普查面分账：原生以存储原文走 core JSON walker；
//!   Web 备忘加载期已类型化 + 归一，普查走类型化遍
//!   历（meta 子树仍走 core walker），等价性由单测
//!   对账锁（见 orphan_attachment_ids 函数文档）。
//! · 原生页头走 ChromeView 双槽；Web 沿设置族子页头
//!   形态（editor-fab 左右钮 + 紧凑标题胶囊），槽位
//!   语义与三态派生与原生 headerState 逐项对应。

use std::collections::HashSet;

use dioxus::prelude::*;
use moment_core::BackupFile;

use crate::diag;
use crate::i18n;
use crate::icons;
use crate::persist;

/// toast 呈现时长（毫秒）：仅视觉节奏（沿旧撤销窗的
/// 8 秒手感），到点只收起 toast、不触任何删除状态。
pub(crate) const UNDO_TOAST_MS: u32 = 8_000;

// ── 纯判定核心：core 单源再出口 ─────────────
// Phase 4 消融批：纯簇本体移入 moment_core::recycle
// （唯一实现，单测随迁 core），此处只保名再出口供本
// 模块执行面/UI 与 main/settings 消费，零第二实现。
pub(crate) use moment_core::recycle::{
    autopurge_plan, collect_memo_refs, commit_verdict, orphan_attachment_ids,
    prune_manifest, recycle_count, recycle_entries, recycle_footprint, recycle_group,
    registration_order, CommitVerdict, RecycleEntry, RecycleGroup,
};

// ── 执行面（软删 / 恢复 / 定删漏斗）────────────────

async fn sleep_ms(ms: u32) {
    let mut eval = document::eval(&format!("setTimeout(() => dioxus.send(null), {ms});"));
    let _ = eval.recv::<serde_json::Value>().await;
}

/// toast 是否正呈现某篇（读借在本函数内释放，返回
/// owned bool）：调用方据返回值再 set。不得写成
/// `if undo_toast.read()... { undo_toast.set(..) }`
/// ——if 条件的临时读借存活至整个 if 表达式结束，
/// 体内 set 同信号必撞借 panic（probe_delete_undo
/// ② 实证：撤销点击后渲染期 unreachable、UI 冻结；
/// 基线撤销走 read().clone() 落 owned 值再 set 故
/// 无此雷，本线三处同形一并收敛于此）。
fn undo_toast_shows(undo_toast: Signal<Option<(String, i64)>>, id: &str) -> bool {
    undo_toast
        .read()
        .as_ref()
        .map(|(tid, _)| tid == id)
        .unwrap_or(false)
}

/// toast 呈现单点：置呈现值并 arm 纯呈现收起计时——
/// 计时到点仅当呈现值仍是本轮 (id, at) 时收起（连删
/// 时新 toast 不被旧计时误收）；收起零状态副作用。
fn present_undo_toast(mut undo_toast: Signal<Option<(String, i64)>>, id: String, at: i64) {
    undo_toast.set(Some((id.clone(), at)));
    spawn(async move {
        sleep_ms(UNDO_TOAST_MS).await;
        // 读判先落 owned bool（读借释放）再 set，同
        // undo_toast_shows 的借序纪律。
        let still_current = undo_toast.read().as_ref() == Some(&(id, at));
        if still_current {
            undo_toast.set(None);
        }
    });
}

/// 软删一篇（首页两个左滑删除入口共用）：打标记 +
/// 落盘 + 亮撤销 toast。数据本体不删；重载靠标记全
/// 量再水化进回收集（见 main.rs 加载效应）。单篇
/// 路径恒清撤销组（组只属批量提交，impl_list_
/// multiselect）。
pub(crate) fn soft_delete_memo(
    mut data: Signal<BackupFile>,
    undo_toast: Signal<Option<(String, i64)>>,
    mut undo_group: Signal<Vec<String>>,
    mid: String,
) {
    let now = js_sys::Date::now() as i64;
    // 合流并集（2026-12-03 Web 合流批）：B-7 原地写 +
    // 单篇提取形态，生产守卫记行（diag_decision_coverage）
    // 以 found/already 两旗保留 not found / already
    // deleted 的区分记行。
    let mut found = false;
    let mut already = false;
    let memo = {
        let mut d = data.write();
        let mut out = None;
        if let Some(m) = d.memos.iter_mut().find(|m| m.id.to_string() == mid) {
            found = true;
            if m.deleted_at.is_none() {
                m.deleted_at = Some(now);
                out = Some(m.clone());
            } else {
                already = true;
            }
        }
        out
    };
    let Some(memo) = memo else {
        // 软删守卫记行（feat_web_diag_decision_coverage）。
        if !found {
            diag::log("APP", &format!("delete memo {mid} skipped: not found src=recycle"));
        } else if already {
            diag::log("APP", &format!("delete memo {mid} skipped: already deleted src=recycle"));
        }
        return;
    };
    diag::log("APP", &format!("delete memo {mid} (swipe, recycle bin)"));
    let envelope = persist::Envelope::of(&data.read());
    spawn(async move {
        let delta = persist::MemoDelta {
            upsert: Some(memo),
            delete: None,
            avatars_changed: false,
            envelope,
        };
        let _ = persist::save_memo_delta(&delta).await;
    });
    undo_group.set(Vec::new());
    present_undo_toast(undo_toast, mid, now);
}

/// 批量软删（首页多选删除，impl_list_multiselect）：
/// 与单篇同一标记路径——逐篇打 deletedAt（已标记者
/// 跳过、逐篇对账），一次落盘集提交，呈现收敛为一
/// 次撤销 toast：呈现值 = 末篇（最近一篇语义），撤
/// 销组 = 全部实标记篇 id（提交序），toast 撤销整
/// 组恢复（restore_pending_deletion 逐篇同核心）。
/// 返回实标记篇数（消费方对账面）。
pub(crate) fn soft_delete_memos(
    mut data: Signal<BackupFile>,
    undo_toast: Signal<Option<(String, i64)>>,
    mut undo_group: Signal<Vec<String>>,
    ids: Vec<String>,
) -> usize {
    let now = js_sys::Date::now() as i64;
    let mut backup = data.read().clone();
    let mut staged: Vec<String> = Vec::new();
    for id in &ids {
        if let Some(m) = backup.memos.iter_mut().find(|m| &m.id.to_string() == id) {
            if m.deleted_at.is_none() {
                m.deleted_at = Some(now);
                staged.push(id.clone());
            }
        }
    }
    if staged.is_empty() {
        diag::log("APP", "multi delete staged none (all already deleted)");
        return 0;
    }
    data.set(backup.clone());
    diag::log(
        "APP",
        &format!("multi delete staged n={} ids={}", staged.len(), staged.join(",")),
    );
    // 落盘随 B-7 保存链单篇化迁移（2026-12-03 Web 合
    // 流批）：旧全量增量保存已整组退役，批量路改逐篇
    // MemoDelta upsert（标记后形态），与单篇路同一
    // 保存单点。
    let envelope = persist::Envelope::of(&backup);
    let staged_memos: Vec<moment_core::Memo> = staged
        .iter()
        .filter_map(|id| persist::memo_clone(&backup, id))
        .collect();
    spawn(async move {
        for memo in staged_memos {
            let delta = persist::MemoDelta {
                upsert: Some(memo),
                delete: None,
                avatars_changed: false,
                envelope: envelope.clone(),
            };
            let _ = persist::save_memo_delta(&delta).await;
        }
    });
    let last = staged.last().cloned().unwrap_or_default();
    undo_group.set(staged.clone());
    present_undo_toast(undo_toast, last, now);
    staged.len()
}

/// 恢复任意一篇（回收页恢复、首页 toast 撤销共用核
/// 心，与原生 restorePendingDeletion 同体）：摘标记
/// 落盘 → 回列表；呈现中的 toast 若正是本篇一并收
/// 起。返回是否确有恢复（未登记/已恢复为 false）。
pub(crate) fn restore_pending_deletion(
    mut data: Signal<BackupFile>,
    mut undo_toast: Signal<Option<(String, i64)>>,
    id: &str,
) -> bool {
    // 合流并集（同 soft_delete_memo 口径）：B-7 原地写
    // + 单篇提取，生产守卫记行以两旗保留。
    let mut found = false;
    let mut not_deleted = false;
    let memo = {
        let mut d = data.write();
        let mut out = None;
        if let Some(m) = d.memos.iter_mut().find(|m| m.id.to_string() == id) {
            found = true;
            if m.deleted_at.is_some() {
                m.deleted_at = None;
                out = Some(m.clone());
            } else {
                not_deleted = true;
            }
        }
        out
    };
    let Some(memo) = memo else {
        // 恢复守卫记行（feat_web_diag_decision_coverage）。
        if !found {
            diag::log("APP", &format!("recycle restore id={id} skipped: not found src=recycle"));
        } else if not_deleted {
            diag::log("APP", &format!("recycle restore id={id} skipped: not deleted src=recycle"));
        }
        return false;
    };
    diag::log("APP", &format!("recycle restore id={id}"));
    let envelope = persist::Envelope::of(&data.read());
    spawn(async move {
        let delta = persist::MemoDelta {
            upsert: Some(memo),
            delete: None,
            avatars_changed: false,
            envelope,
        };
        let _ = persist::save_memo_delta(&delta).await;
    });
    if undo_toast_shows(undo_toast, id) {
        undo_toast.set(None);
    }
    true
}

/// [218] 自动清理开关偏好键（localStorage；缺失 = 开，
/// 与原生 UserDefaults recycleAutopurge 同规）。
pub const AUTOPURGE_PREF_KEY: &str = "moment_recycle_autopurge_v1";

fn pref_storage() -> Option<web_sys::Storage> {
    web_sys::window()
        .and_then(|w| w.local_storage().ok())
        .flatten()
}

/// [218] 自动清理开关读数：缺失默认开、显式 "0" 才关。
pub fn autopurge_enabled() -> bool {
    pref_storage()
        .and_then(|s| s.get_item(AUTOPURGE_PREF_KEY).ok().flatten())
        .map(|v| v != "0")
        .unwrap_or(true)
}

/// [218] 自动清理开关写数（"1"/"0" 形态，与 diag autodel 同）。
/// 返回落盘回读是否与目标值一致：存储不可用、写失败或
/// 回读不符均 false，调用方据此记 Diag 决策行（断点可
/// 读，不静默吞写失败）。
pub fn set_autopurge_enabled(on: bool) -> bool {
    let want = if on { "1" } else { "0" };
    match pref_storage() {
        Some(s) => {
            s.set_item(AUTOPURGE_PREF_KEY, want).is_ok()
                && s.get_item(AUTOPURGE_PREF_KEY).ok().flatten().as_deref() == Some(want)
        }
        None => false,
    }
}

/// [218] 启动自动清理（与原生 Library.runRecycleAutopurge
/// 同规）：计划经纯核 autopurge_plan，执行逐篇走现行
/// 定删漏斗 commit_pending_deletion（值键控三态守卫），
/// 不新开删除路径。每启动恒记决策行；只读形态由漏斗
/// 内守卫处置。
pub fn autopurge_at_launch(
    data: Signal<BackupFile>,
    manifest: Signal<String>,
    undo_toast: Signal<Option<(String, i64)>>,
) {
    let enabled = autopurge_enabled();
    let entries = registration_order(&data.read().memos);
    let plan = autopurge_plan(&entries, enabled, js_sys::Date::now() as i64);
    // 自动清理跳过锁定篇（无验证面不真删锁定内容）：
    // 跳过计数记行，用户在回收页手动定删时先验证。
    let locked_ids: HashSet<String> = data
        .read()
        .memos
        .iter()
        .filter(|m| m.is_locked())
        .map(|m| m.id.to_string())
        .collect();
    let (due, skipped_locked) = autopurge_partition(&plan, &locked_ids);
    let mut purged = 0usize;
    for (id, at) in &due {
        if commit_pending_deletion(data, manifest, undo_toast, id, *at) {
            purged += 1;
        }
    }
    if skipped_locked > 0 {
        diag::log(
            "RECYCLE",
            &format!("autopurge skipped_locked={skipped_locked} src=note-lock"),
        );
    }
    diag::trace(
        "RECYCLE",
        &format!(
            "autopurge check enabled={} due={} purged={} skipped_locked={}",
            if enabled { 1 } else { 0 },
            plan.len(),
            purged,
            skipped_locked
        ),
    );
}

/// 自动清理计划分流：锁定篇跳过并计数，其余照常
/// 定删。纯函数供断言负对照。
fn autopurge_partition(
    plan: &[(String, i64)],
    locked_ids: &HashSet<String>,
) -> (Vec<(String, i64)>, usize) {
    let mut due = Vec::new();
    let mut skipped = 0usize;
    for item in plan {
        if locked_ids.contains(&item.0) {
            skipped += 1;
        } else {
            due.push(item.clone());
        }
    }
    (due, skipped)
}

/// 定删漏斗（全 Web 唯一真删出口）：值键控裁定通过
/// 才删行落盘，随后同笔回收孤儿附件（IDB 字节 +
/// manifest 登记）。回收页单篇/批量定删只经此函数。
/// 返回是否确有定删（Absent/Stale 为 false 并记行）。
pub(crate) fn commit_pending_deletion(
    mut data: Signal<BackupFile>,
    mut manifest: Signal<String>,
    mut undo_toast: Signal<Option<(String, i64)>>,
    id: &str,
    armed_at: i64,
) -> bool {
    let registered_at = data
        .read()
        .memos
        .iter()
        .find(|m| m.id.to_string() == id)
        .and_then(|m| m.deleted_at);
    match commit_verdict(registered_at, armed_at) {
        CommitVerdict::Commit => {}
        CommitVerdict::Absent => {
            diag::log("APP", &format!("recycle purge skipped id={id} (absent) src=recycle"));
            return false;
        }
        CommitVerdict::Stale => {
            diag::log("APP", &format!("recycle purge skipped id={id} (stale) src=recycle"));
            return false;
        }
    }
    // 全局唯一定删删行点（§46 锁）：就地写守卫内摘行，
    // 不再整库克隆 + set 整表。
    {
        let mut backup = data.write();
        backup.memos.retain(|m| m.id.to_string() != id);
    }
    // 回收普查仍需删后全库快照（含回收集引用集）：冷
    // 路径的只读快照、非保存链，不走单篇口径。
    let backup = data.read().clone();
    diag::log("APP", &format!("delete memo {id} (purge, recycle bin)"));
    if undo_toast_shows(undo_toast, id) {
        undo_toast.set(None);
    }
    let envelope = persist::Envelope::of(&data.read());
    let id_owned = id.to_string();
    spawn(async move {
        let delta = persist::MemoDelta {
            upsert: None,
            delete: Some(id_owned),
            avatars_changed: false,
            envelope,
        };
        let _ = persist::save_memo_delta(&delta).await;
        reclaim_after_purge(backup, manifest).await;
    });
    true
}

/// 定删后的孤儿附件回收（漏斗内收口，独立 async
/// fn）：以删后全库（含回收集）引用普查为准，零引用
/// 才摘 IDB 字节 + manifest 登记。独立成 fn 是收敛
/// 口径（定删 spawn 只剩落盘 + 本 fn 两段 await 的
/// 薄壳、回收体一处可读）；§8 体积实测为中性（抽取
/// 前后 ±1 KB 级，见报告 §8 账）。
async fn reclaim_after_purge(backup: BackupFile, mut manifest: Signal<String>) {
    let stored = persist::attachment_ids().await;
    if stored.is_empty() {
        // 空集跳过记行（feat_web_diag_decision_coverage）：
        // 此前与「回收了 0 个」不可分。
        diag::log("ATTACH", "reclaim skipped: no stored attachments src=recycle");
        return;
    }
    // 删后全库快照 = 漏斗已落盘的 backup 克隆（含回
    // 收集内的篇，其引用仍算引用）。
    let orphans = orphan_attachment_ids(&backup, &stored);
    if orphans.is_empty() {
        diag::log("ATTACH", "reclaim skipped: no orphans (all referenced) src=recycle");
        return;
    }
    let _ = persist::delete_attachments(&orphans).await;
    let raw = manifest.read().clone();
    if let Some(next) = prune_manifest(&raw, &orphans) {
        manifest.set(next.clone());
        let _ = persist::save_manifest(&next).await;
    }
    diag::log(
        "ATTACH",
        &format!("reclaim n={} ids={}", orphans.len(), orphans.join(",")),
    );
}

/// 删除时刻文案（对齐原生 Fmt.backupWhen）：今天/
/// 昨天 + HH:MM，或 M/D + HH:MM（本地时区、24 时
/// 制——Web 既有时刻口径）。
fn deleted_when(at_ms: i64) -> String {
    let d = js_sys::Date::new(&wasm_bindgen::JsValue::from_f64(at_ms as f64));
    let now = js_sys::Date::new_0();
    let same_day = |a: &js_sys::Date, b: &js_sys::Date| {
        a.get_full_year() == b.get_full_year()
            && a.get_month() == b.get_month()
            && a.get_date() == b.get_date()
    };
    let yesterday = js_sys::Date::new(&wasm_bindgen::JsValue::from_f64(
        now.get_time() - 86_400_000.0,
    ));
    let hm = format!("{:02}:{:02}", d.get_hours(), d.get_minutes());
    if same_day(&d, &now) {
        format!("{} {}", i18n::t("group.today"), hm)
    } else if same_day(&d, &yesterday) {
        format!("{} {}", i18n::t("group.yesterday"), hm)
    } else {
        format!("{}/{} {}", d.get_month() + 1, d.get_date(), hm)
    }
}

/// 本地日差（今天 0、昨天 1）：分组派生输入，
/// 与 iOS Calendar 日差同口径；core recycle_group
/// 认阈值（今天/本周 1–7/更早 ≥8）。
fn deleted_day_diff(at_ms: i64) -> i64 {
    let ymd = |ms: i64| {
        let d = js_sys::Date::new(&wasm_bindgen::JsValue::from_f64(ms as f64));
        (
            d.get_full_year() as i64,
            d.get_month() as i64 + 1,
            d.get_date() as i64,
        )
    };
    let (y, m, d) = ymd(at_ms);
    let (ty, tm, td) = ymd(js_sys::Date::now() as i64);
    crate::timeutil::days_from_civil(ty, tm, td)
        - crate::timeutil::days_from_civil(y, m, d)
}

// ── 回收页（设置页数据区二级页）────────────────────

/// 页头三态单点派生（对齐原生 headerState）：普通 /
/// 多选未全选 / 多选已全选。页头两槽、全选钮文案、
/// 底部动作钮呈现只读此派生。回收集为空恒普通态。
#[derive(Clone, Copy, PartialEq, Eq)]
enum HeaderState {
    Normal,
    Selecting { all_selected: bool },
}

/// 退出多选（对齐原生 exitSelecting）：清勾选 + 退
/// 模式 + Diag 出行。确认钮与批量动作完成共用。
fn exit_selecting(
    mut selection: Signal<HashSet<String>>,
    mut selecting: Signal<bool>,
) {
    selection.write().clear();
    selecting.set(false);
    diag::trace("RECYCLE", "select_end");
}

/// 勾选集按呈现序的快照（批量动作的目标集派生）。
fn live_targets(
    entries: &[RecycleEntry],
    selection: &HashSet<String>,
) -> Vec<RecycleEntry> {
    entries
        .iter()
        .filter(|e| selection.contains(&e.id))
        .cloned()
        .collect()
}

/// 批量恢复（底部动作钮的执行体）：逐条走恢复同核
/// 心、执行序 = 呈现序。独立普通函数（不进事件闭包
/// 本体）：Dioxus 事件闭包的单态化会把闭包体整段计
/// 入每处监听实例，批量逻辑收敛在此一处（§8 归因）。
fn restore_batch(
    data: Signal<BackupFile>,
    undo_toast: Signal<Option<(String, i64)>>,
    targets: &[RecycleEntry],
) {
    diag::log("RECYCLE", &format!("restore_batch n={}", targets.len()));
    for t in targets {
        restore_pending_deletion(data, undo_toast, &t.id);
    }
}

/// 批量定删（确认底表主钮的执行体）：逐条走定删漏
/// 斗（每篇以其呈现捕获的标记时刻裁定）、执行序 =
/// 呈现序。独立普通函数的缘由同 restore_batch。
fn purge_batch(
    data: Signal<BackupFile>,
    manifest: Signal<String>,
    undo_toast: Signal<Option<(String, i64)>>,
    targets: &[RecycleEntry],
) {
    diag::log("RECYCLE", &format!("purge_batch n={}", targets.len()));
    for t in targets {
        commit_pending_deletion(data, manifest, undo_toast, &t.id, t.at_ms);
    }
}

/// 回收卡：卡面整认首页卡单源（list.rs MemoRow 同
/// 结构同类：img-card/list-item、img-cover 定高、
/// img-body/item-left、TagList、summarize 摘要封顶
/// 图 60/文 80、cover_source/has_image 派生），仅
/// meta 前缀换删除时间；多选勾选圈 + 已选描边加
/// 恢复语义（执行经底部恢复钮、逻辑零改）。
#[component]
fn RecycleCard(
    memo: moment_core::Memo,
    at_ms: i64,
    checked: bool,
    selecting: bool,
    manifest: Signal<String>,
    gen: Signal<u32>,
    on_toggle: EventHandler<String>,
    on_single: EventHandler<String>,
) -> Element {
    let mid = memo.id.to_string();
    let pinned = memo.pinned.unwrap_or(false);
    let locked = memo.is_locked();
    let manifest_raw = manifest.read().clone();
    // 卡面单源派生（含锁定遮蔽，list::card_face）：
    // 回收卡与首页卡同格同布局，锁定篇只保标题与
    // 删除时间，正文/标签/缩略图遮蔽。
    let face = crate::list::card_face(
        &memo,
        &manifest_raw,
        crate::note_lock::session_unlocked(&mid),
    );
    let is_image_card = face.is_image_card;
    let cover_el = if face.masked {
        rsx! {
            div { class: "img-cover img-cover-locked", aria_hidden: "true",
                span { class: "lock-cover-orb",
                    { icons::Icon(icons::IconProps { name: "lock".to_string(), size: 18, stroke_width: "1.8".to_string(), stroke: "var(--text-secondary)".to_string() }) }
                }
            }
        }
    } else {
        match &face.cover {
            Some(crate::list::CoverSource::File(fid)) => rsx! {
                crate::list::CoverImg { file_id: fid.clone(), gen, manifest }
            },
            Some(crate::list::CoverSource::Url(u)) => rsx! {
                img { class: "img-cover", src: "{u}", alt: "", draggable: "false" }
            },
            None => rsx! {
                div { class: "img-cover" }
            },
        }
    };
    let summary = crate::list::Summary {
        preview: face.preview.clone(),
        tags: face.tags.clone(),
    };
    let title_text = face.title.clone();
    let meta_prefix = i18n::tf(
        "recycle.deleted_at",
        &[("when", &deleted_when(at_ms))],
    );
    let wrap_cls = if checked {
        "recycle-card-wrap selected"
    } else {
        "recycle-card-wrap"
    };
    rsx! {
        div {
            class: "{wrap_cls}",
            key: "{mid}",
            role: "button",
            aria_pressed: if selecting { "{checked}" } else { "" },
            aria_label: "{title_text} {meta_prefix}",
            // 多选态键盘可达（批三）：入 Tab 序，
            // Enter/Space 与点按同勾选；普通态纯
            // 展示不入 Tab 序。
            tabindex: if selecting { "0" } else { "-1" },
            onclick: {
                let mid = mid.clone();
                move |_| {
                    // 单篇入口可发现：普通态点卡即
                    // 入多选并勾选本篇，底部恢复/
                    // 彻底删除随即作用于本篇；多选
                    // 态点卡切换勾选。
                    if selecting {
                        on_toggle.call(mid.clone());
                    } else {
                        on_single.call(mid.clone());
                    }
                }
            },
            onkeydown: {
                let mid = mid.clone();
                move |e: Event<KeyboardData>| {
                    if selecting
                        && crate::settings::is_activate_key(&e)
                    {
                        e.prevent_default();
                        on_toggle.call(mid.clone());
                    }
                }
            },
            if selecting {
                span {
                    class: if checked { "recycle-check on" } else { "recycle-check" },
                    dangerous_inner_html: if checked {
                        "{icons::svg_markup(\"check-circle\", 20, \"2\", \"currentColor\")}"
                    } else {
                        "{icons::svg_markup(\"circle\", 20, \"2\", \"currentColor\")}"
                    },
                }
            }
            if is_image_card {
                div { class: "img-card",
                    {cover_el}
                    div { class: "img-body",
                        div { class: "img-text",
                            div { class: "t",
                                if pinned { span { class: "pin-dot pin-dot-img" } }
                                // 图文卡遮蔽态只留封面中央锁，
                                // 内联锁仅会话已解锁显（单锁）。
                                if locked && !face.masked {
                                    span { class: "lock-badge lock-badge-open", aria_hidden: "true",
                                        { icons::Icon(icons::IconProps { name: "lock-open".to_string(), size: 13, stroke_width: "2.2".to_string(), stroke: "var(--text-secondary)".to_string() }) }
                                    }
                                }
                                span { class: "img-card-title-text", "{title_text}" }
                                crate::list::TagList { tags: summary.tags.clone() }
                            }
                            div { class: "m",
                                if face.masked {
                                    span { class: "lock-skel lock-skel-row", aria_hidden: "true", span { class: "lock-skel-bar" } }
                                    span { "{meta_prefix}" }
                                } else {
                                    span { "{meta_prefix}" }
                                    span { class: "glass-label recycle-meta-text", "· {summary.preview}" }
                                }
                            }
                        }
                    }
                }
            } else {
                div { class: "list-item",
                    div { class: "item-left",
                        div { class: "item-title recycle-card-title",
                            div { class: "item-title-main",
                                if pinned { span { class: "pin-dot" } }
                                if locked {
                                    span { class: if face.masked { "lock-badge" } else { "lock-badge lock-badge-open" }, aria_hidden: "true",
                                        { icons::Icon(icons::IconProps { name: if face.masked { "lock".to_string() } else { "lock-open".to_string() }, size: 13, stroke_width: "2.2".to_string(), stroke: "var(--text-secondary)".to_string() }) }
                                    }
                                }
                                span { class: "item-title-text", "{title_text}" }
                            }
                            crate::list::TagList { tags: summary.tags.clone() }
                        }
                        div { class: "item-meta recycle-card-meta",
                            if face.masked {
                                span { class: "lock-skel", aria_hidden: "true",
                                    span { class: "lock-skel-bar" }
                                    span { class: "lock-skel-bar" }
                                    span { class: "lock-skel-bar" }
                                }
                                span { "{meta_prefix}" }
                            } else {
                                span { class: "recycle-meta-text", "{meta_prefix}\u{00a0}\u{00a0}{summary.preview}" }
                            }
                        }
                    }
                }
            }
        }
    }
}

/// 回收页：行集由回收集派生单点（recycle_entries）
/// 驱动。普通模式卡片纯展示（标题 / 删除时间 / 块
/// 数）；多选模式行首勾选圈、整行点按勾选，底部悬
/// 浮胶囊（左恢复 / 右彻底删除）作用于勾选集、未勾
/// 选置灰；定删走 C6 形态二次确认底表（文案带已选
/// 篇数）。形态沿设置族子页：editor-fab 页头钮 +
/// 紧凑标题胶囊 + backup-card 行卡。
#[component]
pub(crate) fn RecycleBinView(
    data: Signal<BackupFile>,
    manifest: Signal<String>,
    gen: Signal<u32>,
    undo_toast: Signal<Option<(String, i64)>>,
    /// 离页态（Nav::go_back 出场窗口），语义同 SettingsView。
    closing: bool,
    on_back: EventHandler<()>,
) -> Element {
    let mut selecting = use_signal(|| false);
    let mut selection = use_signal(|| HashSet::<String>::new());
    let mut confirm_purge = use_signal(|| false);
    // 定删含锁定先验证（门在确认表之上）。
    let mut purge_auth = use_signal(|| false);

    let entries = recycle_entries(&data.read().memos);
    let entry_count = entries.len();
    use_hook(move || {
        if !closing {
            diag::trace("RECYCLE", &format!("enter n={entry_count}"));
        }
    });
    // 布局决策行：入页量测容器内容宽与条目网格
    // （.recycle-grid）实际列数（计算样式轨数），
    // 列数认首页公式媒体式（600 三列/1130 四列/
    // 1600 五列，panels.css 同式），但记行认实际
    // 触发不认阈值推算（推算漏横屏高 ≤560 三列
    // 与封顶后实际轨数）；真机日志可逐面读列数
    // 是否落定。
    let mut layout_logged = use_signal(|| false);
    use_effect(move || {
        if closing || *layout_logged.read() {
            return;
        }
        layout_logged.set(true);
        if let Some(raw) = diag::batch(
            "(()=>{const pc=document.querySelector('.recycle-page .page-content');\
             if(!pc)return '';const cs=getComputedStyle(pc);\
             const w=pc.clientWidth-parseFloat(cs.paddingLeft)-parseFloat(cs.paddingRight);\
             const en=document.querySelector('.recycle-grid');\
             const es=en?getComputedStyle(en):null;\
             const d=es?es.display:'none';\
             const cols=es&&d==='grid'?es.gridTemplateColumns.split(' ').filter(Boolean).length:1;\
             return [Math.round(w),d,cols].join(' ');})()",
        ) {
            let mut it = raw.split_whitespace();
            let usable: i64 = it.next().and_then(|v| v.parse().ok()).unwrap_or(0);
            let disp = it.next().unwrap_or("?");
            let cols: i64 = it.next().and_then(|v| v.parse().ok()).unwrap_or(1);
            diag::log(
                "RECYCLE",
                &format!(
                    "layout cols={cols} usable={usable} display={disp} empty={} src=recycle",
                    if entry_count == 0 { 1 } else { 0 }
                ),
            );
        }
    });

    // 勾选集与行集对账（派生）：失效 id 不计入呈现与
    // 动作目标（对齐原生 pruneSelection 的可观测语义）。
    let live_selection = live_targets(&entries, &selection.read());
    let header_state = if *selecting.read() && !entries.is_empty() {
        HeaderState::Selecting {
            all_selected: live_selection.len() == entries.len(),
        }
    } else {
        HeaderState::Normal
    };
    let is_selecting = matches!(header_state, HeaderState::Selecting { .. });
    let all_selected = matches!(
        header_state,
        HeaderState::Selecting { all_selected: true }
    );
    let sel_empty = live_selection.is_empty();
    let sel_count = live_selection.len();
    let sel_locked_n = {
        let ids: HashSet<String> = live_selection.iter().map(|e| e.id.clone()).collect();
        data.read()
            .memos
            .iter()
            .filter(|m| ids.contains(&m.id.to_string()) && m.is_locked())
            .count()
    };

    // 分组呈现预组装：entries 呈现序内按删除时
    // 间分组（今天/本周/更早，core recycle_group
    // 认阈值），卡面数据认备忘本体（摘要/封面派
    // 生在 RecycleCard 内走首页单源）。
    let groups: Vec<(&str, String, Vec<(RecycleEntry, moment_core::Memo, bool)>)> = {
        let memos = &data.read().memos;
        [
            (RecycleGroup::Today, "today", i18n::t("group.today")),
            (RecycleGroup::Week, "week", i18n::t("recycle.group_week")),
            (RecycleGroup::Earlier, "earlier", i18n::t("recycle.group_earlier")),
        ]
        .into_iter()
        .filter_map(|(g, key, title)| {
            let items: Vec<_> = entries
                .iter()
                .filter(|e| recycle_group(deleted_day_diff(e.at_ms)) == g)
                .filter_map(|e| {
                    memos
                        .iter()
                        .find(|m| m.id.to_string() == e.id)
                        .map(|m| {
                            (
                                e.clone(),
                                m.clone(),
                                selection.read().contains(&e.id),
                            )
                        })
                })
                .collect();
            if items.is_empty() {
                None
            } else {
                Some((key, title, items))
            }
        })
        .collect()
    };
    // 各动作 handler 的目标集快照（闭包各持一份）。
    let all_ids: Vec<String> = entries.iter().map(|e| e.id.clone()).collect();
    let targets_restore = live_selection.clone();
    let targets_purge = live_selection.clone();
    let targets_purge_auth = live_selection;

    // [218] 容量感知 + 自动清理开关（与原生回收页同位
    // 同规）：占用经纯核 recycle_footprint 对账（待删
    // 独占附件字节，异步取 IDB 尺寸后落定）；开关默认
    // 开、写 localStorage 偏好。
    let mut footprint = use_signal(|| Option::<(usize, usize)>::None);
    let mut autopurge_on = use_signal(autopurge_enabled);
    let ids_key = {
        let mut ids: Vec<&str> = entries.iter().map(|e| e.id.as_str()).collect();
        ids.sort();
        ids.join(",")
    };
    use_effect(use_reactive((&ids_key,), move |_| {
        let memos = data.read().memos.clone();
        spawn(async move {
            let mut pending_refs: HashSet<String> = HashSet::new();
            for m in &memos {
                if m.deleted_at.is_some() {
                    collect_memo_refs(m, &mut pending_refs);
                }
            }
            let mut sizes = std::collections::HashMap::new();
            for fid in &pending_refs {
                if let Some(n) = persist::attachment_size(fid).await {
                    sizes.insert(fid.clone(), n);
                }
            }
            footprint.set(Some(recycle_footprint(&memos, &sizes)));
        });
    }));

    // 笔记卡样式容器类（与首页同单点派生；
    // 回收卡认首页卡面同源、同样式）。
    let note_card_cls =
        crate::note_card_layout::classes_from_storage();
    let content_class = if closing {
        "page-content page-slide-out page-content-wide"
    } else {
        "page-content page-slide-in page-content-wide"
    };

    rsx! {
        div { class: "recycle-page",
            // 页头左槽：普通 = 返回钮；多选 = 全选/取消
            // 全选文字胶囊（原生左槽同位同义）。
            if is_selecting {
                button {
                    class: "recycle-head-capsule",
                    // 横屏竖栏形态转圆形图标钮（线 AD，
                    // 同首页搜索钮先例）：文字 span 隐藏、
                    // 图标 span 显形，aria-label 恒留全选
                    // 语义；非横屏图标 span 隐藏逐值不变。
                    aria_label: if all_selected {
                        i18n::t("recycle.deselect_all")
                    } else {
                        i18n::t("recycle.select_all")
                    },
                    onclick: move |_| {
                        if all_selected {
                            selection.write().clear();
                            diag::trace("RECYCLE", "select_none");
                        } else {
                            let n = all_ids.len();
                            selection.set(all_ids.iter().cloned().collect());
                            diag::trace("RECYCLE", &format!("select_all n={n}"));
                        }
                    },
                    span { class: "recycle-head-icon", dangerous_inner_html: "{icons::svg_markup(\"todo\", 20, \"2.5\", \"currentColor\")}" }
                    span { class: "recycle-head-text",
                        if all_selected {
                            "{i18n::t(\"recycle.deselect_all\")}"
                        } else {
                            "{i18n::t(\"recycle.select_all\")}"
                        }
                    }
                }
            } else {
                button {
                    class: "editor-fab left",
                    aria_label: "{i18n::t(\"editor.back_aria\")}",
                    onclick: move |_| on_back.call(()),
                    span { dangerous_inner_html: "{icons::back_markup()}" }
                }
            }
            // 页头右槽：普通 = 编辑钮（集空不显示）；多
            // 选 = 确认钮（退出多选）。
            if is_selecting {
                button {
                    class: "editor-fab right",
                    aria_label: "{i18n::t(\"recycle.confirm\")}",
                    onclick: move |_| exit_selecting(selection, selecting),
                    span { dangerous_inner_html: "{icons::svg_markup(\"check\", 20, \"2.5\", \"currentColor\")}" }
                }
            } else if !entries.is_empty() {
                button {
                    class: "editor-fab right",
                    aria_label: "{i18n::t(\"recycle.edit\")}",
                    onclick: move |_| {
                        selecting.set(true);
                        diag::trace(
                            "RECYCLE",
                            &format!("select_begin n={entry_count}"),
                        );
                    },
                    span { dangerous_inner_html: "{icons::svg_markup(\"edit\", 20, \"2.5\", \"currentColor\")}" }
                }
            }
            div {
                // 多选态标题胶囊隐藏（对齐原生 headerState
                // 多选形态：titleHidden），普通态恒显。
                class: "page-title compact",
                style: if is_selecting { "visibility:hidden;opacity:0;pointer-events:none;" } else { "visibility:visible;opacity:1;pointer-events:none;" },
                "{i18n::t(\"recycle.title\")}"
            }
            div { class: "{content_class} cq",
                div {
                    // 改版形态（2026-12-26 用户裁定）：
                    // 胶囊瘦条全宽置顶 + 分组首页式网
                    // 格，空态同形态（瘦条 + 全宽空态
                    // 卡）；多选底补让位。
                    class: if is_selecting {
                        "recycle-body selecting"
                    } else if entries.is_empty() {
                        "recycle-body empty"
                    } else {
                        "recycle-body"
                    },
                    // [218] 管理胶囊瘦条：计数·占用 /
                    // 描述 / 自动清理开关同条，间距认
                    // panels.css 回收节令牌节奏（横距
                    // 16/纵距 12/元素间距 16、窄宽描
                    // 述折次行不挤不截）；计数认日志
                    // count_label 单源。容量异步落定
                    // 前占位「…」，条恒在不跳版。
                    // 段序认 settingsRows recycleMain 段（骨架分期四）。
                    for srow in crate::settings::settings_rows("recycle", "recycleMain") {
                    if srow.kind == "autopurge" {
                    div { class: "backup-card recycle-slimbar",
                        div { class: "recycle-capacity",
                            {
                                // 多选态容量位换已选计数
                                // （与底部动作钮同数），
                                // 普通态显总量与占用。
                                if is_selecting {
                                    i18n::tf("list.multi_selected_n", &[("n", &sel_count.to_string())])
                                } else {
                                    let size = match *footprint.read() {
                                        Some((_, fp_bytes)) => moment_core::format_bytes(fp_bytes as u64),
                                        None => "…".to_string(),
                                    };
                                    i18n::tf("recycle.capacity", &[("n", &moment_core::count_label(entry_count as u64)), ("size", &size)])
                                }
                            }
                        }
                        div { class: "recycle-autopurge-note",
                            if is_selecting {
                                "{i18n::t(\"recycle.autopurge_note\")}"
                            } else if entries.is_empty() {
                                "{i18n::t(\"recycle.autopurge_note\")}"
                            } else {
                                "{i18n::t(\"recycle.single_hint\")}"
                            }
                        }
                        div { class: "recycle-autopurge-cluster",
                            span { class: "recycle-autopurge-label", "{i18n::t(\"recycle.autopurge\")}" }
                            button {
                                class: "editor-column-toggle-track recycle-autopurge-toggle",
                                role: "switch",
                                aria_checked: "{*autopurge_on.read()}",
                                aria_label: "{i18n::t(\"recycle.autopurge\")}",
                                onclick: move |_| {
                                    let from = *autopurge_on.read();
                                    let on = !from;
                                    autopurge_on.set(on);
                                    let persisted = set_autopurge_enabled(on);
                                    diag::log("RECYCLE", &format!(
                                        "autopurge_toggle -> {} event=tap from={} verdict=apply dest=localStorage:{} persisted={} reason={} src=recycle",
                                        if on { "on" } else { "off" },
                                        if from { "on" } else { "off" },
                                        AUTOPURGE_PREF_KEY,
                                        if persisted { 1 } else { 0 },
                                        if persisted { "user_toggle" } else { "storage_write_failed_ui_only_reenter_reverts" },
                                    ));
                                },
                                span { class: "editor-column-toggle-knob" }
                            }
                        }
                    }
                    } else if srow.kind == "list" {
                    if entries.is_empty() {
                        div { class: "backup-card",
                            div { class: "recycle-empty", "{i18n::t(\"recycle.empty\")}" }
                        }
                    } else {
                        for (key, title, items) in groups.iter() {
                            div { class: "recycle-group", key: "{key}",
                                div { class: "recycle-group-head", "{title}" }
                                div { class: "recycle-grid {note_card_cls}",
                                    for (e, memo, checked) in items.iter() {
                                        RecycleCard {
                                            key: "{e.id}",
                                            memo: memo.clone(),
                                            at_ms: e.at_ms,
                                            checked: *checked,
                                            selecting: is_selecting,
                                            manifest,
                                            gen,
                                            on_toggle: move |eid: String| {
                                                let mut sel = selection.write();
                                                if sel.contains(&eid) {
                                                    sel.remove(&eid);
                                                } else {
                                                    sel.insert(eid);
                                                }
                                            },
                                            on_single: move |eid: String| {
                                                selection.set([eid].into_iter().collect());
                                                selecting.set(true);
                                                diag::trace("RECYCLE", "select_single n=1");
                                            },
                                        }
                                    }
                                }
                            }
                        }
                    }
                    } else {
                        { crate::settings::settings_note_unknown(srow.key, "recycle"); rsx! {} }
                    }
                    }
                }
            }
            // 底部悬浮动作钮（仅多选）：与页头悬浮钮同
            // 层同法——fixed 浮置、不占布局流；恢复左、
            // 定删右，作用于勾选集，未勾选置灰。确认
            // 弹窗呈现期间底栏自动隐藏（线 BS，双端
            // 同谓词：底栏与确认面互斥，弹窗关闭后
            // 恢复）。
            if is_selecting && !*confirm_purge.read() {
                div { class: "recycle-actions",
                    button {
                        class: "recycle-action-btn restore",
                        disabled: sel_empty,
                        onclick: move |_| {
                            restore_batch(data, undo_toast, &targets_restore);
                            exit_selecting(selection, selecting);
                        },
                        "{i18n::t(\"recycle.restore\")} · {sel_count}"
                    }
                    button {
                        class: "recycle-action-btn purge",
                        disabled: sel_empty,
                        onclick: move |_| confirm_purge.set(true),
                        "{i18n::t(\"recycle.purge\")} · {sel_count}"
                    }
                }
            }
            // 批量定删二次确认（C6 定案形态，与备份确认
            // 底表同面：透明遮罩点按取消、标题/消息居
            // 中、按钮纵列、主钮 danger 实色）。
            if *confirm_purge.read() {
                div {
                    class: "backup-modal-scrim",
                    onclick: move |_| confirm_purge.set(false),
                    onkeydown: move |e: Event<KeyboardData>| {
                        if e.key() == Key::Escape {
                            confirm_purge.set(false);
                        }
                    },
                    div {
                        class: "backup-modal",
                        role: "dialog",
                        aria_modal: "true",
                        aria_label: "{i18n::t(\"recycle.purge_batch_title\")}",
                        onclick: move |e| e.stop_propagation(),
                        div { class: "backup-modal-title",
                            "{i18n::t(\"recycle.purge_batch_title\")}"
                        }
                        div { class: "backup-modal-msg",
                            "{i18n::tf(\"recycle.purge_batch_msg\", &[(\"n\", &sel_count.to_string())])}"
                            if sel_locked_n > 0 {
                                div { class: "backup-locked-note",
                                    "{i18n::tf(\"lock.purge_locked_note\", &[(\"n\", &sel_locked_n.to_string())])}"
                                }
                            }
                        }
                        div { class: "backup-modal-actions",
                            button {
                                class: "backup-btn danger-solid",
                                onclick: move |_| {
                                    if sel_locked_n > 0 {
                                        diag::log("RECYCLE", &format!("purge auth gate locked={sel_locked_n} src=note-lock"));
                                        purge_auth.set(true);
                                        return;
                                    }
                                    confirm_purge.set(false);
                                    purge_batch(data, manifest, undo_toast, &targets_purge);
                                    exit_selecting(selection, selecting);
                                },
                                "{i18n::t(\"recycle.purge\")}"
                            }
                            button {
                                class: "backup-btn secondary",
                                onclick: move |_| confirm_purge.set(false),
                                "{i18n::t(\"action.cancel\")}"
                            }
                        }
                    }
                }
            }
            if *purge_auth.read() {
                crate::note_lock::AuthGate {
                    danger: true,
                    title: i18n::t("lock.purge_verify_title"),
                    subtitle: i18n::tf(
                        "lock.purge_locked_msg",
                        &[("n", &sel_locked_n.to_string())],
                    ),
                    on_success: move |_| {
                        purge_auth.set(false);
                        confirm_purge.set(false);
                        purge_batch(data, manifest, undo_toast, &targets_purge_auth);
                        exit_selecting(selection, selecting);
                    },
                    on_cancel: move |_| purge_auth.set(false),
                }
            }
        }
    }
}

#[cfg(test)]
mod autopurge_lock_tests {
    use super::*;

    /// 自动清理跳过锁定并计数；负对照——无锁定全
    /// 到期、全锁定全跳过。
    #[test]
    fn autopurge_skips_locked_with_count() {
        let plan = vec![
            ("a".to_string(), 1i64),
            ("b".to_string(), 2i64),
            ("c".to_string(), 3i64),
        ];
        let locked: HashSet<String> = ["b".to_string()].into_iter().collect();
        let (due, skipped) = autopurge_partition(&plan, &locked);
        assert_eq!(due.len(), 2);
        assert_eq!(skipped, 1);
        let (due, skipped) = autopurge_partition(&plan, &HashSet::new());
        assert_eq!((due.len(), skipped), (3, 0));
        let all: HashSet<String> = plan.iter().map(|p| p.0.clone()).collect();
        let (due, skipped) = autopurge_partition(&plan, &all);
        assert_eq!((due.len(), skipped), (0, 3));
    }
}
