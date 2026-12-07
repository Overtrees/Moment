//! 回收页与两态删除模型（feat_web_recycle_bin，用户
//! 2026-11-30 定：Web 同步原生回收页——机制/逻辑/交互/
//! UIUX/渲染细节与原生一致；同时消解双端删除模型分叉）。
//!
//! 真值源 = 原生 feat_recycle_bin（两态模型）与
//! feat_recycle_multiselect（多选规格）两报告及原生
//! MomentPendingDeletion.swift / MomentLibrary.swift /
//! MomentRecycleBin.swift 实现。本模块是 Web 侧等值实
//! 现：纯判定核心（定删值键控裁定 / 回收集派生 / 登记
//! 序 / 最近一篇 / 孤儿附件判定）逐项对齐原生
//! PendingDeletionCore；执行面（软删 / 恢复 / 定删漏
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
use moment_core::{BackupFile, Memo};

use crate::diag;
use crate::i18n;
use crate::icons;
use crate::persist;

/// toast 呈现时长（毫秒）：仅视觉节奏（沿旧撤销窗的
/// 8 秒手感），到点只收起 toast、不触任何删除状态。
pub(crate) const UNDO_TOAST_MS: u32 = 8_000;

// ── 纯判定核心（对齐原生 PendingDeletionCore）──────

/// 定删提交裁定（值键控）：提交方捕获的标记时刻与现
/// 行登记时刻比对——恢复摘标即自动作废（Absent）、
/// 新一轮删除改写标记后旧提交不得动新轮（Stale）。
/// 与原生 commitVerdict 逐项同义。
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub(crate) enum CommitVerdict {
    Commit,
    Absent,
    Stale,
}

pub(crate) fn commit_verdict(registered_at: Option<i64>, armed_at: i64) -> CommitVerdict {
    match registered_at {
        None => CommitVerdict::Absent,
        Some(at) if at == armed_at => CommitVerdict::Commit,
        Some(_) => CommitVerdict::Stale,
    }
}

/// 回收集条目（呈现派生）：id / 删除时刻 / 标题 / 块数。
#[derive(Clone, PartialEq)]
pub(crate) struct RecycleEntry {
    pub(crate) id: String,
    pub(crate) at_ms: i64,
    pub(crate) title: String,
    pub(crate) blocks: usize,
}

fn entry_of(m: &Memo) -> Option<RecycleEntry> {
    m.deleted_at.map(|at| RecycleEntry {
        id: m.id.to_string(),
        at_ms: at,
        title: m.title.clone().unwrap_or_default(),
        blocks: m.doc.len(),
    })
}

/// 回收集派生（页面呈现序）：全库带 deletedAt 标记的
/// 备忘，按删除时刻降序（最近删的在前）、同值 id 升
/// 序定序——与原生回收页 entries 同口径，呈现不随迭
/// 代序漂移。回收集的唯一定义点：回收页行集、设置行
/// 计数、加载再水化计数都从备忘的 deletedAt 标记集派
/// 生，不另立第二状态源。
pub(crate) fn recycle_entries(memos: &[Memo]) -> Vec<RecycleEntry> {
    // 插入序构建（partition_point 二分落位）：不用
    // sort_by——新元素类型的排序泛型实例化在 wasm 口
    // 径下约 11 KB（§8 实测归因，见 feat_web_recycle_
    // bin 报告）；回收集规模下插入构建足够，序口径与
    // 排序版逐项一致（降序、同值 id 升序）。
    let mut out: Vec<RecycleEntry> = Vec::new();
    for e in memos.iter().filter_map(entry_of) {
        let pos = out.partition_point(|x| {
            x.at_ms > e.at_ms || (x.at_ms == e.at_ms && x.id < e.id)
        });
        out.insert(pos, e);
    }
    out
}

/// 登记序（对齐原生 registrationOrder）：标记集全量
/// 登记的确定顺序——atMs 升序、同值 id 升序。加载再
/// 水化的 Diag 记序与批量执行的稳定序取此派生。
pub(crate) fn registration_order(memos: &[Memo]) -> Vec<(String, i64)> {
    let mut marks: Vec<(String, i64)> = memos
        .iter()
        .filter_map(|m| m.deleted_at.map(|at| (m.id.to_string(), at)))
        .collect();
    marks.sort_by(|a, b| a.1.cmp(&b.1).then_with(|| a.0.cmp(&b.0)));
    marks
}

/// 最近一篇（对齐原生 latestId）：deletedAt 最大者，
/// 同值按 id 升序取首——只由标记集决定。
pub(crate) fn latest_pending_id(memos: &[Memo]) -> Option<String> {
    let mut best: Option<(i64, String)> = None;
    for m in memos {
        if let Some(at) = m.deleted_at {
            let id = m.id.to_string();
            let better = match &best {
                None => true,
                Some((bat, bid)) => at > *bat || (at == *bat && id < *bid),
            };
            if better {
                best = Some((at, id));
            }
        }
    }
    best.map(|(_, id)| id)
}

/// 回收集计数（设置行徽标与回收页同源）。
pub(crate) fn recycle_count(memos: &[Memo]) -> usize {
    memos.iter().filter(|m| m.deleted_at.is_some()).count()
}

/// 类型化引用普查（Web 普查面）：递归一篇备忘的类
/// 型化节点树收附件引用——attrs.fileId、items 条目
/// fileId、备忘级 bgImage、子节点递归；卡片 meta 是
/// 原始 Value 载荷，其子树走 core 普查单点
/// attachment_refs_in_memo_json 扫（fileId 键同权）。
/// 空串不算引用（归一口径，与 core walker 一致）。
fn collect_node_refs(n: &moment_core::Node, out: &mut HashSet<String>) {
    if let Some(fid) = &n.attrs.file_id {
        if !fid.is_empty() {
            out.insert(fid.clone());
        }
    }
    if let Some(items) = &n.attrs.items {
        for it in items {
            if let Some(fid) = &it.file_id {
                if !fid.is_empty() {
                    out.insert(fid.clone());
                }
            }
        }
    }
    if let Some(meta) = &n.meta {
        for id in moment_core::attachment_refs_in_memo_json(meta) {
            out.insert(id);
        }
    }
    if let Some(children) = &n.children {
        for c in children {
            collect_node_refs(c, out);
        }
    }
}

fn collect_memo_refs(m: &Memo, out: &mut HashSet<String>) {
    if let Some(fid) = m.bg_image.as_ref().and_then(|b| b.file_id.as_ref()) {
        if !fid.is_empty() {
            out.insert(fid.clone());
        }
    }
    for n in &m.doc {
        collect_node_refs(n, out);
    }
}

/// 孤儿附件判定（纯函数）：给定删除后仍在库的备忘全
/// 集（含回收集内的篇——其引用仍算引用）与附件店在
/// 册 id 全集，返回零引用可回收的 id（升序）。
///
/// 普查面分账：原生普查走 core 的原始 JSON 全树递
/// 归（attachment_refs_in_memo_json），因为其存储层
/// 持有原文、未归一形状也须扫到；Web 的备忘在加载
/// 期已经过类型化解析 + 归一通道——未知键在解析时
/// 不透传、旧形已归一，内存模型即 Web 的数据真值，
/// 原文面在 Web 内存中不存在。故 Web 普查走类型化
/// 遍历（collect_memo_refs），与 core walker 在类型
/// 化可表示形状上逐项等价（单测对账锁：同组备忘序
/// 列化后走 core walker 的引用集 == 类型化普查集，
/// 含 meta 内嵌 fileId 与多层 children）。整库
/// to_string/to_value 往返普查曾试过：整库序列化实
/// 例化约 15 KB（§8 实测），且每次定删整库双序列化
/// 本身就是浪费——类型化遍历一并免除。
pub(crate) fn orphan_attachment_ids(
    remaining: &BackupFile,
    stored_ids: &[String],
) -> Vec<String> {
    let mut referenced: HashSet<String> = HashSet::new();
    for m in &remaining.memos {
        collect_memo_refs(m, &mut referenced);
    }
    let mut out: Vec<String> = stored_ids
        .iter()
        .filter(|id| !referenced.contains(*id))
        .cloned()
        .collect();
    out.sort();
    out
}

/// manifest 登记摘除（纯函数）：把回收附件的条目从
/// manifest JSON 的 attachments 表摘除；无变化返回
/// None（调用方不写回）。
pub(crate) fn prune_manifest(raw: &str, ids: &[String]) -> Option<String> {
    let mut v: serde_json::Value = serde_json::from_str(raw).ok()?;
    let atts = v.get_mut("attachments")?.as_object_mut()?;
    let before = atts.len();
    for id in ids {
        atts.remove(id);
    }
    if atts.len() == before {
        return None;
    }
    serde_json::to_string(&v).ok()
}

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
            diag::log("APP", &format!("delete memo {mid} skipped: not found"));
        } else if already {
            diag::log("APP", &format!("delete memo {mid} skipped: already deleted"));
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
            diag::log("APP", &format!("recycle restore id={id} skipped: not found"));
        } else if not_deleted {
            diag::log("APP", &format!("recycle restore id={id} skipped: not deleted"));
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

/// [218] 自动清理阈值：待删登记满 30 天（与原生
/// PendingDeletionCore.autopurgeThresholdMs 同值同规）。
pub const AUTOPURGE_THRESHOLD_MS: i64 = 30 * 86_400_000;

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

/// [218] 自动清理计划（纯函数）：开关关 → 空；到期 =
/// now − 登记时刻 严格大于阈值（恰 30 天整不算超期）。
/// 计划序 = 登记序（at 升序、同值 id 升序）。与原生
/// PendingDeletionCore.autopurgePlan 逐项同规。
pub fn autopurge_plan(entries: &[(String, i64)], enabled: bool, now_ms: i64) -> Vec<(String, i64)> {
    if !enabled {
        return Vec::new();
    }
    let mut due: Vec<(String, i64)> = entries
        .iter()
        .filter(|(_, at)| now_ms - at > AUTOPURGE_THRESHOLD_MS)
        .cloned()
        .collect();
    due.sort_by(|a, b| a.1.cmp(&b.1).then_with(|| a.0.cmp(&b.0)));
    due
}

/// [218] 回收占用口径（纯函数）：待删篇引用 − 在库篇
/// 引用 = 独占集（与原生 PendingDeletionCore.footprint
/// 同规）；返回（独占附件数，字节合计），缺 sizes 的
/// fid 计 0。
pub fn recycle_footprint(
    memos: &[Memo],
    sizes: &std::collections::HashMap<String, usize>,
) -> (usize, usize) {
    let mut pending_refs: HashSet<String> = HashSet::new();
    let mut live_refs: HashSet<String> = HashSet::new();
    for m in memos {
        let mut refs = HashSet::new();
        collect_memo_refs(m, &mut refs);
        if m.deleted_at.is_some() {
            pending_refs.extend(refs);
        } else {
            live_refs.extend(refs);
        }
    }
    let exclusive: Vec<&String> = pending_refs.difference(&live_refs).collect();
    let bytes = exclusive
        .iter()
        .map(|f| sizes.get(f.as_str()).copied().unwrap_or(0))
        .sum();
    (exclusive.len(), bytes)
}

/// [218] 字节格式化（与原生 ExportFormat.bytes 同规：
/// <1KB 原数 B、<1MB 一位小数 KB、其余一位小数 MB）。
pub fn format_bytes(n: usize) -> String {
    if n < 1024 {
        format!("{n} B")
    } else if n < 1024 * 1024 {
        format!("{:.1} KB", n as f64 / 1024.0)
    } else {
        format!("{:.1} MB", n as f64 / (1024.0 * 1024.0))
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
    let mut purged = 0usize;
    for (id, at) in &plan {
        if commit_pending_deletion(data, manifest, undo_toast, id, *at) {
            purged += 1;
        }
    }
    diag::trace(
        "RECYCLE",
        &format!(
            "autopurge check enabled={} due={} purged={}",
            if enabled { 1 } else { 0 },
            plan.len(),
            purged
        ),
    );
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
            diag::log("APP", &format!("recycle purge skipped id={id} (absent)"));
            return false;
        }
        CommitVerdict::Stale => {
            diag::log("APP", &format!("recycle purge skipped id={id} (stale)"));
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
        diag::log("ATTACH", "reclaim skipped: no stored attachments");
        return;
    }
    // 删后全库快照 = 漏斗已落盘的 backup 克隆（含回
    // 收集内的篇，其引用仍算引用）。
    let orphans = orphan_attachment_ids(&backup, &stored);
    if orphans.is_empty() {
        diag::log("ATTACH", "reclaim skipped: no orphans (all referenced)");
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
    undo_toast: Signal<Option<(String, i64)>>,
    /// 离页态（Nav::go_back 出场窗口），语义同 SettingsView。
    closing: bool,
    on_back: EventHandler<()>,
) -> Element {
    let mut selecting = use_signal(|| false);
    let mut selection = use_signal(|| HashSet::<String>::new());
    let mut confirm_purge = use_signal(|| false);

    let entries = recycle_entries(&data.read().memos);
    let entry_count = entries.len();
    use_hook(move || {
        if !closing {
            diag::trace("RECYCLE", &format!("enter n={entry_count}"));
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

    // 行呈现数据预组装（标题回退 / meta 文案单点）。
    let rows: Vec<(RecycleEntry, bool, String, String)> = entries
        .iter()
        .map(|e| {
            let title = if e.title.is_empty() {
                i18n::t("list.untitled")
            } else {
                e.title.clone()
            };
            let meta = i18n::tf(
                "recycle.meta",
                &[
                    ("when", &deleted_when(e.at_ms)),
                    ("n", &e.blocks.to_string()),
                ],
            );
            (e.clone(), selection.read().contains(&e.id), title, meta)
        })
        .collect();
    // 各动作 handler 的目标集快照（闭包各持一份）。
    let all_ids: Vec<String> = entries.iter().map(|e| e.id.clone()).collect();
    let targets_restore = live_selection.clone();
    let targets_purge = live_selection;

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

    let content_class = if closing {
        "page-content page-slide-out"
    } else {
        "page-content page-slide-in"
    };

    rsx! {
        div { class: "recycle-page",
            // 页头左槽：普通 = 返回钮；多选 = 全选/取消
            // 全选文字胶囊（原生左槽同位同义）。
            if is_selecting {
                button {
                    class: "recycle-head-capsule",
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
                    if all_selected {
                        "{i18n::t(\"recycle.deselect_all\")}"
                    } else {
                        "{i18n::t(\"recycle.select_all\")}"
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
            div { class: "{content_class}",
                div {
                    class: if is_selecting { "recycle-body selecting" } else { "recycle-body" },
                    // [218] 概要卡（用户 2026-12-07 裁定形态）：
                    // 容量行、分隔线、自动清理行（右侧绿色
                    // toggle，复用编辑器开关轨道/钮、开态走
                    // --color-success 既有变量，作用域规则在
                    // panels.css 回收节）、说明行。容量异步
                    // 落定前占位「…」，行恒在不跳版。
                    div { class: "backup-card recycle-summary-card",
                        div { class: "recycle-capacity",
                            {
                                let size = match *footprint.read() {
                                    Some((_, fp_bytes)) => format_bytes(fp_bytes),
                                    None => "…".to_string(),
                                };
                                i18n::tf("recycle.capacity", &[("n", &entry_count.to_string()), ("size", &size)])
                            }
                        }
                        div { class: "about-div" }
                        div { class: "set-row recycle-autopurge-row",
                            div { class: "item-left",
                                div { class: "item-title",
                                    span { class: "item-title-text", "{i18n::t(\"recycle.autopurge\")}" }
                                }
                            }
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
                                        "autopurge_toggle -> {} event=tap from={} verdict=apply dest=localStorage:{} persisted={} reason={}",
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
                        div { class: "recycle-autopurge-note", "{i18n::t(\"recycle.autopurge_note\")}" }
                    }
                    if entries.is_empty() {
                        div { class: "backup-card",
                            div { class: "recycle-empty", "{i18n::t(\"recycle.empty\")}" }
                        }
                    } else {
                        div { class: "backup-card",
                            for (idx, (e, checked, title, meta)) in rows.iter().enumerate() {
                                if idx > 0 {
                                    div { class: "about-div" }
                                }
                                {
                                    let eid = e.id.clone();
                                    let checked = *checked;
                                    rsx! {
                                        div {
                                            key: "{e.id}",
                                            class: "recycle-row",
                                            onclick: move |_| {
                                                if *selecting.read() {
                                                    let mut sel = selection.write();
                                                    if sel.contains(&eid) {
                                                        sel.remove(&eid);
                                                    } else {
                                                        sel.insert(eid.clone());
                                                    }
                                                }
                                            },
                                            if is_selecting {
                                                span {
                                                    class: if checked { "recycle-check on" } else { "recycle-check" },
                                                    dangerous_inner_html: if checked {
                                                        "{icons::svg_markup(\"check-circle\", 20, \"2\", \"currentColor\")}"
                                                    } else {
                                                        "{icons::svg_markup(\"circle\", 20, \"2\", \"currentColor\")}"
                                                    },
                                                }
                                            }
                                            div { class: "item-left",
                                                div { class: "item-title",
                                                    span { class: "item-title-text", "{title}" }
                                                }
                                                div { class: "item-meta", "{meta}" }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
            // 底部悬浮动作钮（仅多选）：与页头悬浮钮同
            // 层同法——fixed 浮置、不占布局流；恢复左、
            // 定删右，作用于勾选集，未勾选置灰。
            if is_selecting {
                div { class: "recycle-actions",
                    button {
                        class: "recycle-action-btn restore",
                        disabled: sel_empty,
                        onclick: move |_| {
                            restore_batch(data, undo_toast, &targets_restore);
                            exit_selecting(selection, selecting);
                        },
                        "{i18n::t(\"recycle.restore\")}"
                    }
                    button {
                        class: "recycle-action-btn purge",
                        disabled: sel_empty,
                        onclick: move |_| confirm_purge.set(true),
                        "{i18n::t(\"recycle.purge\")}"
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
                    div {
                        class: "backup-modal",
                        onclick: move |e| e.stop_propagation(),
                        div { class: "backup-modal-title",
                            "{i18n::t(\"recycle.purge_batch_title\")}"
                        }
                        div { class: "backup-modal-msg",
                            "{i18n::tf(\"recycle.purge_batch_msg\", &[(\"n\", &sel_count.to_string())])}"
                        }
                        div { class: "backup-modal-actions",
                            button {
                                class: "backup-btn danger-solid",
                                onclick: move |_| {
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
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use moment_core::model::{Id, Timestamp};

    fn memo(id: &str, deleted_at: Option<i64>) -> Memo {
        Memo {
            id: Id(id.to_string()),
            title: Some(format!("t-{id}")),
            created_at: Timestamp::from_millis(1_700_000_000_000).unwrap(),
            updated_at: Timestamp::from_millis(1_700_000_000_000).unwrap(),
            deleted_at,
            ..Default::default()
        }
    }

    #[test]
    fn verdict_matches_native_table() {
        assert_eq!(commit_verdict(None, 5), CommitVerdict::Absent);
        assert_eq!(commit_verdict(Some(5), 5), CommitVerdict::Commit);
        assert_eq!(commit_verdict(Some(9), 5), CommitVerdict::Stale);
    }

    // [218] 自动清理计划：恰 30 天整不算超期、+1ms 到期、
    // 未超期不动、关开关空计划、计划序 = 登记序。
    #[test]
    fn autopurge_plan_boundary_switch_order() {
        let day: i64 = 86_400_000;
        let now: i64 = 100 * day;
        let e = |id: &str, at: i64| (id.to_string(), at);
        assert!(autopurge_plan(&[e("edge", now - 30 * day)], true, now).is_empty());
        assert_eq!(
            autopurge_plan(&[e("due", now - 30 * day - 1)], true, now),
            vec![e("due", now - 30 * day - 1)]
        );
        assert!(autopurge_plan(&[e("fresh", now - day)], true, now).is_empty());
        assert!(autopurge_plan(&[e("due", 0)], false, now).is_empty());
        assert_eq!(
            autopurge_plan(
                &[e("b", 10), e("a", 10), e("c", 5)],
                true,
                now
            ),
            vec![e("c", 5), e("a", 10), e("b", 10)]
        );
    }

    // [218] 占用口径：独占计入、共享扣除、缺 sizes 计 0。
    #[test]
    fn footprint_exclusive_only() {
        let with_ref = |id: &str, deleted: Option<i64>, fid: &str| {
            let mut m = memo(id, deleted);
            m.doc = vec![moment_core::Node {
                node_type: Some("image".to_string()),
                attrs: {
                    let mut a = moment_core::model::Attrs::default();
                    a.file_id = Some(fid.to_string());
                    a
                },
                ..Default::default()
            }];
            m
        };
        let memos = vec![
            with_ref("live", None, "shared"),
            with_ref("pend1", Some(10), "shared"),
            with_ref("pend2", Some(20), "solo"),
            with_ref("pend3", Some(30), "nosize"),
        ];
        let sizes: std::collections::HashMap<String, usize> = [
            ("shared".to_string(), 50usize),
            ("solo".to_string(), 100usize),
        ]
        .into_iter()
        .collect();
        assert_eq!(recycle_footprint(&memos, &sizes), (2, 100));
    }

    // [218] 字节格式化与原生 ExportFormat.bytes 同规。
    #[test]
    fn format_bytes_thresholds() {
        assert_eq!(format_bytes(0), "0 B");
        assert_eq!(format_bytes(1023), "1023 B");
        assert_eq!(format_bytes(1024), "1.0 KB");
        assert_eq!(format_bytes(1536), "1.5 KB");
        assert_eq!(format_bytes(1024 * 1024), "1.0 MB");
    }

    #[test]
    fn entries_sorted_desc_with_id_tiebreak() {
        let memos = vec![
            memo("b", Some(100)),
            memo("a", Some(100)),
            memo("c", Some(300)),
            memo("d", None),
        ];
        let ids: Vec<String> = recycle_entries(&memos)
            .iter()
            .map(|e| e.id.clone())
            .collect();
        assert_eq!(ids, vec!["c", "a", "b"]);
        assert_eq!(recycle_count(&memos), 3);
        assert_eq!(latest_pending_id(&memos).as_deref(), Some("c"));
    }

    #[test]
    fn registration_order_asc_with_id_tiebreak() {
        let memos = vec![memo("b", Some(100)), memo("a", Some(100)), memo("c", Some(50))];
        assert_eq!(
            registration_order(&memos),
            vec![
                ("c".to_string(), 50),
                ("a".to_string(), 100),
                ("b".to_string(), 100)
            ]
        );
        // 最近一篇：atMs 最大；同值取 id 升序首。
        let tie = vec![memo("b", Some(100)), memo("a", Some(100))];
        assert_eq!(latest_pending_id(&tie).as_deref(), Some("a"));
    }

    #[test]
    fn orphans_only_zero_reference() {
        // 存活篇引用 att-live；待删篇引用 att-pending
        // （仍算引用、保留）；att-orphan 零引用可回收。
        let mut live = memo("live", None);
        live.doc = vec![moment_core::Node {
            node_type: Some("image".to_string()),
            attrs: {
                let mut a = moment_core::model::Attrs::default();
                a.file_id = Some("att-live".to_string());
                a
            },
            ..Default::default()
        }];
        let mut pending = memo("pend", Some(10));
        pending.doc = vec![moment_core::Node {
            node_type: Some("image".to_string()),
            attrs: {
                let mut a = moment_core::model::Attrs::default();
                a.file_id = Some("att-pending".to_string());
                a
            },
            ..Default::default()
        }];
        let stored = vec![
            "att-live".to_string(),
            "att-orphan".to_string(),
            "att-pending".to_string(),
        ];
        let remaining = BackupFile {
            version: 2,
            exported_at: None,
            memos: vec![live, pending],
            avatars: None,
            seed_demo_backfilled: false,
        };
        assert_eq!(
            orphan_attachment_ids(&remaining, &stored),
            vec!["att-orphan".to_string()]
        );
    }

    #[test]
    fn typed_census_matches_core_json_walker() {
        // 对账锁：同组备忘序列化后走 core JSON walker
        // 的引用集 == 类型化普查的引用集（普查面分账
        // 的等价前提）。引用位覆盖：attrs.fileId /
        // gallery items / 多层 children / bgImage /
        // meta 内嵌 fileId / 空串不计。
        let mut gallery = memo("g", None);
        gallery.doc = vec![moment_core::Node {
            node_type: Some("gallery".to_string()),
            attrs: {
                let mut a = moment_core::model::Attrs::default();
                a.items = Some(vec![
                    moment_core::model::GalleryEntry {
                        file_id: Some("att-gal".to_string()),
                        url: None,
                    },
                    moment_core::model::GalleryEntry {
                        file_id: None,
                        url: Some("https://x/y.jpg".to_string()),
                    },
                ]);
                a
            },
            ..Default::default()
        }];
        let mut nested = memo("n", None);
        nested.bg_image = Some(moment_core::model::BgImageRef {
            file_id: Some("att-bg".to_string()),
        });
        nested.doc = vec![moment_core::Node {
            node_type: Some("callout".to_string()),
            children: Some(vec![moment_core::Node {
                node_type: Some("image".to_string()),
                attrs: {
                    let mut a = moment_core::model::Attrs::default();
                    a.file_id = Some("att-child".to_string());
                    a
                },
                meta: Some(serde_json::json!({"cover": {"fileId": "att-meta"}})),
                ..Default::default()
            }]),
            ..Default::default()
        }];
        let memos = vec![gallery, nested];
        // core walker 侧（序列化整篇走单点）。
        let mut via_json: HashSet<String> = HashSet::new();
        for m in &memos {
            let v = serde_json::to_value(m).unwrap();
            for id in moment_core::attachment_refs_in_memo_json(&v) {
                via_json.insert(id);
            }
        }
        // 类型化普查侧。
        let mut via_typed: HashSet<String> = HashSet::new();
        for m in &memos {
            collect_memo_refs(m, &mut via_typed);
        }
        assert_eq!(via_json, via_typed);
        assert!(via_typed.contains("att-gal"));
        assert!(via_typed.contains("att-bg"));
        assert!(via_typed.contains("att-child"));
        assert!(via_typed.contains("att-meta"));
    }

    #[test]
    fn prune_manifest_removes_only_reclaimed() {
        let raw = r#"{"version":1,"attachments":{"a":{"name":"x"},"b":{"name":"y"}}}"#;
        let next = prune_manifest(raw, &["a".to_string()]).unwrap();
        assert!(next.contains("\"b\""));
        assert!(!next.contains("\"a\""));
        assert!(prune_manifest(raw, &["zzz".to_string()]).is_none());
    }
}
