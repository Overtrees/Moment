//! 合并导入计划（产品审计 P-05）：把一个备份包并入现
//! 库的分类与变换单点——与整库替换（validate-then-
//! swap）并列的第二种导入语义。替换面（storage 落库 /
//! Web persist）只消费本模块的计划，不各自实现分类，
//! 防双端语义漂移。
//!
//! 分类口径（逐篇，以备忘 id 为键）：
//! - 新增：id 不在现库 → 原样并入。
//! - 相同：id 在现库且模型全等（Memo 模型相等——键
//!   序/缺省形差异经模型归一，不按原文字符串比）→
//!   跳过，现库不动。
//! - 冲突：id 在现库且内容不同 → 现库保留，备份篇以
//!   副本并入：新 id + 标题加来源标记（后缀由调用方
//!   按当前语言传入，本模块不持文案）。
//!
//! 副本 id 确定性派生：`{原id}-bak-{fnv1a(备份篇规
//! 范形):016x}`，同名占用且内容不同则续 `-2`、`-3`。
//! 确定性使重复合并同一备份幂等：第二次合并时副本
//! 已在库且与变换结果全等 → 记 already_merged 跳
//! 过，不无限增殖副本。
//!
//! 附件口径（以 fileId 为键）：不在现库 → 并入；
//! 在现库且字节全等（由调用方预先比对后以
//! same_attachment_ids 告知）→ 去重跳过；在现库
//! 且字节不同 → 保留现库字节并在预览中点名
//! （conflicting），不静默覆盖。清单（manifest）
//! 合并只为已落库字节登记条目，不产生孤儿条目。

use std::collections::{BTreeMap, BTreeSet};

use serde::Serialize;
use serde_json::Value;

use crate::backup::{BackupFile, Manifest};
use crate::hash::fnv1a_64;
use crate::model::Memo;

/// 预览中的单篇引用（新增篇）。
#[derive(Debug, Clone, PartialEq, Eq, Serialize)]
#[serde(rename_all = "camelCase")]
pub struct MergeMemoRef {
    pub id: String,
    pub title: Option<String>,
}

/// 预览中的冲突篇：现库 id/标题 + 将并入的副本
/// id/标题，逐篇列出供确认面展示。
#[derive(Debug, Clone, PartialEq, Eq, Serialize)]
#[serde(rename_all = "camelCase")]
pub struct MergeConflict {
    pub id: String,
    pub title: Option<String>,
    pub copy_id: String,
    pub copy_title: Option<String>,
}

/// 合并预览：导入确认面与落库统计的共同数据源。
/// 计数与清单同源（清单 len 即计数，不另存副本数）。
#[derive(Debug, Clone, Default, PartialEq, Eq, Serialize)]
#[serde(rename_all = "camelCase")]
pub struct MergePreview {
    /// 备份包内备忘总数（按 id 去重后）。
    pub incoming_memos: usize,
    /// 新增篇清单。
    pub new_memos: Vec<MergeMemoRef>,
    /// 相同跳过篇数。
    pub identical_count: usize,
    /// 冲突篇清单（将以副本并入）。
    pub conflicts: Vec<MergeConflict>,
    /// 冲突篇的副本已在库且全等（重复合并同一备
    /// 份的幂等命中）篇数。
    pub already_merged_count: usize,
    /// 备份包内附件总数。
    pub incoming_attachments: usize,
    /// 新增附件 id 清单（字节将并入）。
    pub new_attachment_ids: Vec<String>,
    /// 字节全等去重附件数。
    pub duplicate_attachment_count: usize,
    /// 同 id 字节不同附件（保留现库字节）id 清单。
    pub conflicting_attachment_ids: Vec<String>,
}

/// 合并计划：预览 + 落库面要执行的变换本体。
#[derive(Debug, Clone, PartialEq)]
pub struct MergePlan {
    pub preview: MergePreview,
    /// 实际插入的备忘（新增篇原形 + 冲突副本变换
    /// 形），按备份内顺序。
    pub insert_memos: Vec<Memo>,
    /// 实际并入字节的附件 id（已排序）。
    pub insert_attachment_ids: Vec<String>,
    /// 字节已在库的重复附件 id（清单条目可补登
    /// 记，字节不动）。
    pub duplicate_attachment_ids: Vec<String>,
    /// 头像随迁表：（备份内原 id → 落库 id），只
    /// 含实际插入篇（新增篇同 id、副本篇为新 id）。
    pub avatar_rekeys: Vec<(String, String)>,
}

/// 标题变换：原标题 + 来源标记后缀；无标题篇以标
/// 记本体（去首尾空白）为标题，保证副本在列表可辨。
fn copy_title(title: &Option<String>, suffix: &str) -> Option<String> {
    match title {
        Some(t) if !t.trim().is_empty() => Some(format!("{t}{suffix}")),
        _ => Some(suffix.trim().to_string()),
    }
}

/// 副本 id 派生基串（确定性，见模块头）。
fn copy_id_base(orig_id: &str, canonical_json: &str) -> String {
    format!(
        "{orig_id}-bak-{:016x}",
        fnv1a_64(canonical_json.as_bytes())
    )
}

/// 计算合并计划。`current` 为现库备忘（id → 模型），
/// `same_attachment_ids` 为调用方已比对确认字节全
/// 等的附件 id 集（必须是 incoming ∩ current 的子
/// 集，集外同 id 一律按字节冲突处理）。
pub fn plan_merge(
    current: &BTreeMap<String, Memo>,
    incoming: &BackupFile,
    current_attachment_ids: &BTreeSet<String>,
    incoming_attachment_ids: &BTreeSet<String>,
    same_attachment_ids: &BTreeSet<String>,
    copy_title_suffix: &str,
) -> MergePlan {
    // 备份内同 id 多条：以最后一条为准（与替换导
    // 入 INSERT OR REPLACE 的落库结果一致）。
    let mut incoming_by_id: BTreeMap<String, Memo> = BTreeMap::new();
    for m in &incoming.memos {
        incoming_by_id.insert(m.id.to_string(), m.clone());
    }

    let mut preview = MergePreview {
        incoming_memos: incoming_by_id.len(),
        incoming_attachments: incoming_attachment_ids.len(),
        ..MergePreview::default()
    };
    let mut insert_memos: Vec<Memo> = Vec::new();
    let mut planned: BTreeMap<String, Memo> = BTreeMap::new();
    let mut avatar_rekeys: Vec<(String, String)> = Vec::new();

    let mut processed: BTreeSet<String> = BTreeSet::new();
    for m in &incoming.memos {
        let id = m.id.to_string();
        // 同 id 只处理一次（内容以 incoming_by_id 的
        // 末条为准，与上方去重口径一致）。
        if !processed.insert(id.clone()) {
            continue;
        }
        let m = &incoming_by_id[&id];
        match current.get(&id) {
            None => {
                preview.new_memos.push(MergeMemoRef {
                    id: id.clone(),
                    title: m.title.clone(),
                });
                planned.insert(id.clone(), m.clone());
                insert_memos.push(m.clone());
                avatar_rekeys.push((id.clone(), id));
            }
            Some(cur) => {
                if cur == m {
                    preview.identical_count += 1;
                    continue;
                }
                // 冲突：派生副本 id 并变换；候选被占
                // 用时先比全等（幂等命中）再续号。
                let canonical = serde_json::to_string(m)
                    .expect("Memo serialization is infallible");
                let base = copy_id_base(&id, &canonical);
                let mut n = 1u32;
                loop {
                    let candidate = if n == 1 {
                        base.clone()
                    } else {
                        format!("{base}-{n}")
                    };
                    let mut t = m.clone();
                    t.id = crate::model::Id(candidate.clone());
                    t.title = copy_title(&m.title, copy_title_suffix);
                    let existing = planned
                        .get(&candidate)
                        .or_else(|| current.get(&candidate));
                    match existing {
                        Some(e) if *e == t => {
                            preview.already_merged_count += 1;
                            break;
                        }
                        Some(_) => {
                            n += 1;
                            continue;
                        }
                        None => {
                            preview.conflicts.push(MergeConflict {
                                id: id.clone(),
                                title: m.title.clone(),
                                copy_id: candidate.clone(),
                                copy_title: t.title.clone(),
                            });
                            planned.insert(candidate.clone(), t.clone());
                            insert_memos.push(t);
                            avatar_rekeys.push((id.clone(), candidate));
                            break;
                        }
                    }
                }
            }
        }
    }

    let mut insert_attachment_ids: Vec<String> = Vec::new();
    let mut duplicate_attachment_ids: Vec<String> = Vec::new();
    for id in incoming_attachment_ids {
        if !current_attachment_ids.contains(id) {
            insert_attachment_ids.push(id.clone());
        } else if same_attachment_ids.contains(id) {
            duplicate_attachment_ids.push(id.clone());
        } else {
            preview
                .conflicting_attachment_ids
                .push(id.clone());
        }
    }
    preview.new_attachment_ids = insert_attachment_ids.clone();
    preview.duplicate_attachment_count = duplicate_attachment_ids.len();

    MergePlan {
        preview,
        insert_memos,
        insert_attachment_ids,
        duplicate_attachment_ids,
        avatar_rekeys,
    }
}

/// 清单合并：现库为底，只为已落库字节登记备份条
/// 目——新增附件登记其条目；重复附件（字节已在
/// 库）现库缺条目时补登；字节冲突附件保留现库条
/// 目。不引用不存在字节的条目不写入（无孤儿）。
pub fn merged_manifest(
    current: &Manifest,
    incoming: &Manifest,
    plan: &MergePlan,
) -> Manifest {
    let mut out = current.clone();
    for id in plan
        .insert_attachment_ids
        .iter()
        .chain(plan.duplicate_attachment_ids.iter())
    {
        if !out.attachments.contains_key(id) {
            if let Some(meta) = incoming.attachments.get(id) {
                out.attachments.insert(id.clone(), meta.clone());
            }
        }
    }
    out
}

/// 头像合并：现库为底，插入篇的头像随迁到落库
/// id（副本篇改键到副本 id）；未插入篇（相同/
/// 已合并）的现库头像不动，备份侧头像不覆盖现库。
pub fn merged_avatars(
    current: Option<&Value>,
    incoming: Option<&Value>,
    rekeys: &[(String, String)],
) -> Option<Value> {
    // 备份侧无头像对象（旧备份/无头像库）：现库头
    // 像原样保留——合并无权抹掉现库头像。
    let Some(inc) = incoming.and_then(|v| v.as_object()) else {
        return current.cloned();
    };
    let mut out: serde_json::Map<String, Value> = current
        .and_then(|v| v.as_object().cloned())
        .unwrap_or_default();
    let mut changed = false;
    for (src, dst) in rekeys {
        if let Some(v) = inc.get(src) {
            out.insert(dst.clone(), v.clone());
            changed = true;
        }
    }
    if !changed {
        return current.cloned();
    }
    Some(Value::Object(out))
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::model::{Id, Timestamp};

    fn memo(id: &str, title: &str, body: &str) -> Memo {
        Memo {
            id: Id(id.to_string()),
            title: Some(title.to_string()),
            created_at: Timestamp("2026-01-01T00:00:00.000Z".to_string()),
            updated_at: Timestamp("2026-01-01T00:00:00.000Z".to_string()),
            doc: vec![crate::model::Node {
                text: Some(body.to_string()),
                ..Default::default()
            }],
            ..Default::default()
        }
    }

    fn backup(memos: Vec<Memo>) -> BackupFile {
        BackupFile {
            version: 2,
            exported_at: None,
            memos,
            avatars: None,
            seed_demo_backfilled: false,
            seed_mix_appended: false,
            seed_studio_appended: false,
        }
    }

    fn cur(memos: Vec<Memo>) -> BTreeMap<String, Memo> {
        memos
            .into_iter()
            .map(|m| (m.id.to_string(), m))
            .collect()
    }

    const SUFFIX: &str = "（来自备份）";

    #[test]
    fn classifies_new_identical_conflict() {
        let current = cur(vec![
            memo("1", "同篇", "正文"),
            memo("2", "冲突篇", "现库正文"),
        ]);
        let incoming = backup(vec![
            memo("1", "同篇", "正文"),
            memo("2", "冲突篇", "备份正文"),
            memo("3", "新篇", "新正文"),
        ]);
        let plan = plan_merge(
            &current,
            &incoming,
            &BTreeSet::new(),
            &BTreeSet::new(),
            &BTreeSet::new(),
            SUFFIX,
        );
        assert_eq!(plan.preview.incoming_memos, 3);
        assert_eq!(plan.preview.identical_count, 1);
        assert_eq!(plan.preview.new_memos.len(), 1);
        assert_eq!(plan.preview.new_memos[0].id, "3");
        assert_eq!(plan.preview.conflicts.len(), 1);
        let c = &plan.preview.conflicts[0];
        assert_eq!(c.id, "2");
        assert_eq!(c.copy_title.as_deref(), Some("冲突篇（来自备份）"));
        assert!(c.copy_id.starts_with("2-bak-"));
        // 插入本体 = 新篇 + 副本，现库冲突篇不入。
        assert_eq!(plan.insert_memos.len(), 2);
        assert!(plan
            .insert_memos
            .iter()
            .all(|m| m.id.to_string() != "2"));
        assert_eq!(
            plan.avatar_rekeys,
            vec![
                ("2".to_string(), c.copy_id.clone()),
                ("3".to_string(), "3".to_string()),
            ]
        );
    }

    #[test]
    fn remerge_is_idempotent() {
        let current = cur(vec![memo("2", "冲突篇", "现库正文")]);
        let incoming = backup(vec![memo("2", "冲突篇", "备份正文")]);
        let plan1 = plan_merge(
            &current,
            &incoming,
            &BTreeSet::new(),
            &BTreeSet::new(),
            &BTreeSet::new(),
            SUFFIX,
        );
        assert_eq!(plan1.preview.conflicts.len(), 1);
        // 把副本落库后再合并同一备份：副本全等命中，
        // 不再生成新副本。
        let mut current2 = current.clone();
        for m in &plan1.insert_memos {
            current2.insert(m.id.to_string(), m.clone());
        }
        let plan2 = plan_merge(
            &current2,
            &incoming,
            &BTreeSet::new(),
            &BTreeSet::new(),
            &BTreeSet::new(),
            SUFFIX,
        );
        assert_eq!(plan2.preview.conflicts.len(), 0);
        assert_eq!(plan2.preview.already_merged_count, 1);
        assert!(plan2.insert_memos.is_empty());
    }

    #[test]
    fn copy_id_collision_with_edited_copy_suffixes() {
        // 副本被用户编辑过（同派生 id、内容不同）：
        // 续 -2 号，不覆盖已编辑副本。
        let incoming = backup(vec![memo("2", "冲突篇", "备份正文")]);
        let plan0 = plan_merge(
            &cur(vec![memo("2", "冲突篇", "现库正文")]),
            &incoming,
            &BTreeSet::new(),
            &BTreeSet::new(),
            &BTreeSet::new(),
            SUFFIX,
        );
        let copy_id = plan0.preview.conflicts[0].copy_id.clone();
        let mut edited = plan0.insert_memos[0].clone();
        edited.doc = vec![crate::model::Node {
            text: Some("用户改过".to_string()),
            ..Default::default()
        }];
        let current = cur(vec![
            memo("2", "冲突篇", "现库正文"),
            edited,
        ]);
        let plan = plan_merge(
            &current,
            &incoming,
            &BTreeSet::new(),
            &BTreeSet::new(),
            &BTreeSet::new(),
            SUFFIX,
        );
        assert_eq!(plan.preview.conflicts.len(), 1);
        assert_eq!(
            plan.preview.conflicts[0].copy_id,
            format!("{copy_id}-2")
        );
    }

    #[test]
    fn untitled_conflict_gets_marker_title() {
        let mut inc = memo("2", "x", "备份正文");
        inc.title = None;
        let mut curm = memo("2", "x", "现库正文");
        curm.title = None;
        let plan = plan_merge(
            &cur(vec![curm]),
            &backup(vec![inc]),
            &BTreeSet::new(),
            &BTreeSet::new(),
            &BTreeSet::new(),
            " (from backup)",
        );
        assert_eq!(
            plan.preview.conflicts[0].copy_title.as_deref(),
            Some("(from backup)")
        );
    }

    #[test]
    fn attachment_classification() {
        let current_atts: BTreeSet<String> =
            ["a", "b", "c"].iter().map(|s| s.to_string()).collect();
        let incoming_atts: BTreeSet<String> =
            ["b", "c", "d"].iter().map(|s| s.to_string()).collect();
        let same: BTreeSet<String> = ["b".to_string()].into_iter().collect();
        let plan = plan_merge(
            &BTreeMap::new(),
            &backup(vec![]),
            &current_atts,
            &incoming_atts,
            &same,
            SUFFIX,
        );
        assert_eq!(plan.preview.incoming_attachments, 3);
        assert_eq!(plan.insert_attachment_ids, vec!["d".to_string()]);
        assert_eq!(plan.duplicate_attachment_ids, vec!["b".to_string()]);
        assert_eq!(
            plan.preview.conflicting_attachment_ids,
            vec!["c".to_string()]
        );
        assert_eq!(plan.preview.duplicate_attachment_count, 1);
    }

    #[test]
    fn manifest_merge_registers_only_landed_bytes() {
        use crate::backup::AttachmentMeta;
        let mut cur_m = Manifest::default();
        cur_m.attachments.insert(
            "a".to_string(),
            AttachmentMeta {
                name: "a.png".into(),
                mime: "image/png".into(), ..Default::default() },
        );
        let mut inc_m = Manifest::default();
        for id in ["a", "b", "c", "d"] {
            inc_m.attachments.insert(
                id.to_string(),
                AttachmentMeta {
                    name: format!("{id}.png"),
                    mime: "image/png".into(),
                    ..Default::default()
                },
            );
        }
        let current_atts: BTreeSet<String> =
            ["a", "b", "c"].iter().map(|s| s.to_string()).collect();
        let incoming_atts: BTreeSet<String> =
            ["b", "c", "d"].iter().map(|s| s.to_string()).collect();
        let same: BTreeSet<String> = ["b".to_string()].into_iter().collect();
        let plan = plan_merge(
            &BTreeMap::new(),
            &backup(vec![]),
            &current_atts,
            &incoming_atts,
            &same,
            SUFFIX,
        );
        let merged = merged_manifest(&cur_m, &inc_m, &plan);
        // a 现库条目保留；b 重复附件补登；d 新增登记；
        // c 字节冲突不登记（现库无条目也不补备份的）。
        assert_eq!(merged.attachments.len(), 3);
        assert!(merged.attachments.contains_key("a"));
        assert!(merged.attachments.contains_key("b"));
        assert!(merged.attachments.contains_key("d"));
        assert!(!merged.attachments.contains_key("c"));
    }

    #[test]
    #[test]
    fn avatars_absent_incoming_keeps_current() {
        // 负对照：备份侧无 avatars（None 或非对象）
        // 时现库头像必须原样保留，合并无权抹除。
        let cur = serde_json::json!({"m1": "data:image/png;base64,AAA"});
        assert_eq!(
            merged_avatars(Some(&cur), None, &[("x".into(), "y".into())]),
            Some(cur.clone())
        );
        let not_obj = serde_json::json!("null");
        assert_eq!(
            merged_avatars(Some(&cur), Some(&not_obj), &[]),
            Some(cur)
        );
        assert_eq!(merged_avatars(None, None, &[]), None);
    }

    #[test]
    fn avatars_rekey_to_copy_and_keep_current() {
        let current = serde_json::json!({"2": "data:cur", "9": "data:keep"});
        let incoming = serde_json::json!({"2": "data:bak", "3": "data:new"});
        let rekeys = vec![
            ("2".to_string(), "2-bak-x".to_string()),
            ("3".to_string(), "3".to_string()),
        ];
        let merged =
            merged_avatars(Some(&current), Some(&incoming), &rekeys)
                .unwrap();
        let obj = merged.as_object().unwrap();
        // 现库原篇头像不被备份覆盖；副本挂备份头像；
        // 新增篇挂其头像；无关条目保留。
        assert_eq!(obj["2"], serde_json::json!("data:cur"));
        assert_eq!(obj["2-bak-x"], serde_json::json!("data:bak"));
        assert_eq!(obj["3"], serde_json::json!("data:new"));
        assert_eq!(obj["9"], serde_json::json!("data:keep"));
        // 无随迁命中时原样返回（含 None 形）。
        assert_eq!(
            merged_avatars(None, Some(&incoming), &[]),
            None
        );
    }
}
