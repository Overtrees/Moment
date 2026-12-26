//! 回收（两态删除）纯逻辑单源（Phase 4 消融批，
//! 2026-12-07）：定删值键控裁定 / 回收集派生 / 登记
//! 序 / 最近一篇 / 计数 / 类型化引用普查 / 孤儿附件
//! 判定 / manifest 摘除 / 自动清理计划 / 占用口径。
//! 此前 Web `recycle.rs` 纯簇与 iOS
//! `MomentPendingDeletion.swift` 的
//! commitVerdict/latestId/registrationOrder/
//! autopurgePlan 各持一份同规实现；现唯一实现在此，
//! Web 直调本模块、iOS 经 FFI 自由函数消费（签名门
//! 面保留在 Swift 侧）。执行面（软删/恢复/定删漏斗/
//! 开关读写/UI）仍归各端。iOS 的 collectRefs/footprint
//! （raw dict 普查 + 内容载荷面）与本模块类型化普查
//! 形态不同，保留登记、未消融（见 Phase 4 报告）。
//! 行为等价证据：Web 原单测随迁本文件（金值表逐字
//! 保全），marks 面新增等价表与负对照。

use std::collections::{HashMap, HashSet};

use crate::backup::BackupFile;
use crate::model::{Memo, Node};

/// 自动清理阈值：待删登记满 30 天（毫秒）。Web 与
/// iOS（经 FFI autopurge 计划）同值同规，唯一定义
/// 在此；Swift 侧 autopurgeThresholdMs 常量保留为
/// 登记值、裁定不再读它。
pub const AUTOPURGE_THRESHOLD_MS: i64 = 30 * 86_400_000;

/// 定删提交裁定（值键控）：提交方捕获的标记时刻与现
/// 行登记时刻比对——恢复摘标即自动作废（Absent）、
/// 新一轮删除改写标记后旧提交不得动新轮（Stale）。
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum CommitVerdict {
    Commit,
    Absent,
    Stale,
}

pub fn commit_verdict(registered_at: Option<i64>, armed_at: i64) -> CommitVerdict {
    match registered_at {
        None => CommitVerdict::Absent,
        Some(at) if at == armed_at => CommitVerdict::Commit,
        Some(_) => CommitVerdict::Stale,
    }
}

/// 回收集条目（呈现派生）：id / 删除时刻 / 标题 / 块数。
#[derive(Clone, PartialEq, Debug)]
pub struct RecycleEntry {
    pub id: String,
    pub at_ms: i64,
    pub title: String,
    pub blocks: usize,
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
/// 序定序。回收集的唯一定义点：回收页行集、设置行
/// 计数、加载再水化计数都从备忘的 deletedAt 标记集派
/// 生，不另立第二状态源。
pub fn recycle_entries(memos: &[Memo]) -> Vec<RecycleEntry> {
    // 插入序构建（partition_point 二分落位）：不用
    // sort_by——新元素类型的排序泛型实例化在 wasm 口
    // 径下约 11 KB（Web §8 实测归因，见
    // feat_web_recycle_bin 报告）；回收集规模下插入构
    // 建足够，序口径与排序版逐项一致（降序、同值 id
    // 升序）。
    let mut out: Vec<RecycleEntry> = Vec::new();
    for e in memos.iter().filter_map(entry_of) {
        let pos = out.partition_point(|x| {
            x.at_ms > e.at_ms || (x.at_ms == e.at_ms && x.id < e.id)
        });
        out.insert(pos, e);
    }
    out
}

/// 回收页删除时间分组（2026-12-26 用户裁定：今天 /
/// 本周 / 更早）：输入 = 本地日差（今天 0、昨天 1，
/// 由各端本地日历派生——时区在平台面、core 不持时
/// 区）；未来时刻（时钟回拨）归今天，本周 = 此前
/// 7 天内（含恰 7 天、与首页 group.week 含端点同
/// 口径），更早 = 8 天起。Web 直调本函数、iOS 同
/// 阈值镜像并以静态锁对账（FFI 面不为呈现分组扩）。
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum RecycleGroup {
    Today,
    Week,
    Earlier,
}

pub fn recycle_group(day_diff: i64) -> RecycleGroup {
    if day_diff <= 0 {
        RecycleGroup::Today
    } else if day_diff <= 7 {
        RecycleGroup::Week
    } else {
        RecycleGroup::Earlier
    }
}

/// 登记序（marks 面，FFI 消费形）：标记集全量登记的
/// 确定顺序——atMs 升序、同值 id 升序。
pub fn registration_order_marks(marks: &[(String, i64)]) -> Vec<(String, i64)> {
    let mut marks: Vec<(String, i64)> = marks.to_vec();
    marks.sort_by(|a, b| a.1.cmp(&b.1).then_with(|| a.0.cmp(&b.0)));
    marks
}

/// 登记序（备忘面）：同 registration_order_marks，入
/// 参为全库备忘、只取带标记者。
pub fn registration_order(memos: &[Memo]) -> Vec<(String, i64)> {
    let marks: Vec<(String, i64)> = memos
        .iter()
        .filter_map(|m| m.deleted_at.map(|at| (m.id.to_string(), at)))
        .collect();
    registration_order_marks(&marks)
}

/// 最近一篇（marks 面，FFI 消费形）：deletedAt 最大
/// 者，同值按 id 升序取首——只由标记集决定、与迭代
/// 序无关。
pub fn latest_id_marks(marks: &[(String, i64)]) -> Option<String> {
    let mut best: Option<(i64, String)> = None;
    for (id, at) in marks {
        let better = match &best {
            None => true,
            Some((bat, bid)) => at > bat || (at == bat && id < bid),
        };
        if better {
            best = Some((*at, id.clone()));
        }
    }
    best.map(|(_, id)| id)
}

/// 最近一篇（备忘面）：同 latest_id_marks。
pub fn latest_pending_id(memos: &[Memo]) -> Option<String> {
    let marks: Vec<(String, i64)> = memos
        .iter()
        .filter_map(|m| m.deleted_at.map(|at| (m.id.to_string(), at)))
        .collect();
    latest_id_marks(&marks)
}

/// 回收集计数（设置行徽标与回收页同源）。
pub fn recycle_count(memos: &[Memo]) -> usize {
    memos.iter().filter(|m| m.deleted_at.is_some()).count()
}

/// 类型化引用普查：递归一篇备忘的类型化节点树收附件
/// 引用——attrs.fileId、items 条目 fileId、备忘级
/// bgImage、子节点递归；卡片 meta 是原始 Value 载
/// 荷，其子树走 core 普查单点
/// attachment_refs_in_memo_json 扫（fileId 键同权）。
/// 空串不算引用（归一口径，与 core walker 一致）。
fn collect_node_refs(n: &Node, out: &mut HashSet<String>) {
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
        for id in crate::attachment_refs_in_memo_json(meta) {
            out.insert(id);
        }
    }
    if let Some(children) = &n.children {
        for c in children {
            collect_node_refs(c, out);
        }
    }
}

pub fn collect_memo_refs(m: &Memo, out: &mut HashSet<String>) {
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
/// 原文面在 Web 内存中不存在。故本判定走类型化遍
/// 历（collect_memo_refs），与 core walker 在类型化
/// 可表示形状上逐项等价（单测对账锁：同组备忘序列
/// 化后走 core walker 的引用集 == 类型化普查集，含
/// meta 内嵌 fileId 与多层 children）。
pub fn orphan_attachment_ids(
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
pub fn prune_manifest(raw: &str, ids: &[String]) -> Option<String> {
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

/// 自动清理计划（纯函数）：开关关 → 空；到期 =
/// now − 登记时刻 严格大于阈值（恰 30 天整不算超
/// 期）。计划序 = 登记序（at 升序、同值 id 升序）。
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

/// 回收占用口径（纯函数，类型化面）：待删篇引用 − 在
/// 库篇引用 = 独占集；返回（独占附件数，字节合
/// 计），缺 sizes 的 fid 计 0。iOS footprint 另含内
/// 容载荷面、走 raw dict 普查，未消融（登记）。
pub fn recycle_footprint(
    memos: &[Memo],
    sizes: &HashMap<String, usize>,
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

#[cfg(test)]
mod tests {
    use super::*;
    use crate::model::{Id, Timestamp};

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

    // 分组边界：今天/未来归今天、恰 7 天入本周、
    // 8 天入更早（负对照：7/8 两侧各一格）。
    #[test]
    fn recycle_group_boundaries() {
        assert_eq!(recycle_group(0), RecycleGroup::Today);
        assert_eq!(recycle_group(-3), RecycleGroup::Today);
        assert_eq!(recycle_group(1), RecycleGroup::Week);
        assert_eq!(recycle_group(7), RecycleGroup::Week);
        assert_eq!(recycle_group(8), RecycleGroup::Earlier);
        assert_ne!(recycle_group(8), RecycleGroup::Week);
    }

    #[test]
    fn verdict_matches_native_table() {
        assert_eq!(commit_verdict(None, 5), CommitVerdict::Absent);
        assert_eq!(commit_verdict(Some(5), 5), CommitVerdict::Commit);
        assert_eq!(commit_verdict(Some(9), 5), CommitVerdict::Stale);
        // 负对照：旧轮捕获（armed 早于登记）不得放行，
        // 在位键控形态在此输入上恒放行、与本裁定分叉。
        assert_ne!(commit_verdict(Some(10_050), 10_003), CommitVerdict::Commit);
    }

    // [218] 自动清理计划：恰 30 天整不算超期、+1ms 到
    // 期、未超期不动、关开关空计划、计划序 = 登记序。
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
            autopurge_plan(&[e("b", 10), e("a", 10), e("c", 5)], true, now),
            vec![e("c", 5), e("a", 10), e("b", 10)]
        );
        assert_eq!(AUTOPURGE_THRESHOLD_MS, 30 * 86_400_000);
    }

    // [218] 占用口径：独占计入、共享扣除、缺 sizes 计 0。
    #[test]
    fn footprint_exclusive_only() {
        let with_ref = |id: &str, deleted: Option<i64>, fid: &str| {
            let mut m = memo(id, deleted);
            m.doc = vec![Node {
                node_type: Some("image".to_string()),
                attrs: {
                    let mut a = crate::model::Attrs::default();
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
        let sizes: HashMap<String, usize> = [
            ("shared".to_string(), 50usize),
            ("solo".to_string(), 100usize),
        ]
        .into_iter()
        .collect();
        assert_eq!(recycle_footprint(&memos, &sizes), (2, 100));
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
        // 条目字段金值：标题/块数/at 逐项。
        let first = &recycle_entries(&memos)[0];
        assert_eq!(first.title, "t-c");
        assert_eq!(first.at_ms, 300);
        assert_eq!(first.blocks, 0);
        assert!(recycle_entries(&[memo("x", None)]).is_empty());
        assert_eq!(recycle_count(&[]), 0);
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
    fn marks_face_matches_memo_face() {
        // FFI marks 面与备忘面等价（iOS 消费形）：同组
        // 标记集两面逐值相等，含空集与同值定序；输入序
        // 打乱结果不变（负对照：迭代序依赖在此红）。
        let marks = vec![
            ("b".to_string(), 100i64),
            ("a".to_string(), 100),
            ("c".to_string(), 50),
        ];
        let memos = vec![memo("b", Some(100)), memo("a", Some(100)), memo("c", Some(50))];
        assert_eq!(registration_order_marks(&marks), registration_order(&memos));
        assert_eq!(latest_id_marks(&marks), latest_pending_id(&memos));
        let shuffled = vec![marks[2].clone(), marks[0].clone(), marks[1].clone()];
        assert_eq!(registration_order_marks(&shuffled), registration_order_marks(&marks));
        assert_eq!(latest_id_marks(&shuffled).as_deref(), Some("a"));
        assert_eq!(latest_id_marks(&[]), None);
        assert!(registration_order_marks(&[]).is_empty());
    }

    #[test]
    fn orphans_only_zero_reference() {
        // 存活篇引用 att-live；待删篇引用 att-pending
        // （仍算引用、保留）；att-orphan 零引用可回收。
        let mut live = memo("live", None);
        live.doc = vec![Node {
            node_type: Some("image".to_string()),
            attrs: {
                let mut a = crate::model::Attrs::default();
                a.file_id = Some("att-live".to_string());
                a
            },
            ..Default::default()
        }];
        let mut pending = memo("pend", Some(10));
        pending.doc = vec![Node {
            node_type: Some("image".to_string()),
            attrs: {
                let mut a = crate::model::Attrs::default();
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
            seed_mix_appended: false,
            seed_studio_appended: false,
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
        gallery.doc = vec![Node {
            node_type: Some("gallery".to_string()),
            attrs: {
                let mut a = crate::model::Attrs::default();
                a.items = Some(vec![
                    crate::model::GalleryEntry {
                        file_id: Some("att-gal".to_string()),
                        url: None,
                    },
                    crate::model::GalleryEntry {
                        file_id: None,
                        url: Some("https://x/y.jpg".to_string()),
                    },
                ]);
                a
            },
            ..Default::default()
        }];
        let mut nested = memo("n", None);
        nested.bg_image = Some(crate::model::BgImageRef {
            file_id: Some("att-bg".to_string()),
        });
        nested.doc = vec![Node {
            node_type: Some("callout".to_string()),
            children: Some(vec![Node {
                node_type: Some("image".to_string()),
                attrs: {
                    let mut a = crate::model::Attrs::default();
                    a.file_id = Some("att-child".to_string());
                    a
                },
                meta: Some(serde_json::json!({"cover": {"fileId": "att-meta"}})),
                ..Default::default()
            }]),
            ..Default::default()
        }];
        let memos = vec![gallery, nested];
        let mut via_json: HashSet<String> = HashSet::new();
        for m in &memos {
            let v = serde_json::to_value(m).unwrap();
            for id in crate::attachment_refs_in_memo_json(&v) {
                via_json.insert(id);
            }
        }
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
        // 负对照：坏 JSON / 无 attachments 表恒 None。
        assert!(prune_manifest("not json", &["a".to_string()]).is_none());
        assert!(prune_manifest(r#"{"version":1}"#, &["a".to_string()]).is_none());
    }
}
