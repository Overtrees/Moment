//! 新建未编辑不保存（用户 2026-12-15）：内容指纹单源。
//!
//! 判据：本次新建的备忘在退出编辑页时，若全字段指纹与创建
//! 时刻的初始指纹等值，即视为未编辑、整条丢弃（不进回收
//! 页）；任一字段偏离即保存。编辑后删空 / 撤销回初始态同
//! 按等值判（登记口径）：指纹只看终态，不看过程——旧
//! hasTyped 闩锁（打过字再删光也算 typed）不再参与本判
//! 定，仅留空占位提示消费。
//!
//! 指纹字段全集（编辑页可写面逐项审计）：
//! - doc：正文全块（含标签——标签是正文行内文本，无独立
//!   字段；卡片/附件/表格等块型全在 doc 内）；
//! - title：标题（空串与 None 同值——落盘口径
//!   build_memo_update 本就把空串写成 None）；
//! - bg_color：背景色；
//! - avatar：本篇头像（backup.avatars[memoId]，备忘外
//!   字段，须单独入指纹）；
//! - locked：锁定标记（feat_note_lock，编辑页更多菜单
//!   有写路——只锁定的新建空篇是用户显式动作，退出
//!   不得按未编辑丢弃）。
//! 不入指纹（登记理由）：layout/twopane 是视图偏好且含
//! 自动落锚的派生写入（columns 落锚非用户编辑），只切双
//! 栏的新建空篇退出仍丢弃、全局双栏偏好（localStorage）
//! 不受影响；pinned 编辑页无写路（列表面操作，届时备忘
//! 已保存收口）；bg_image Web 无写路（core 承载字段，新
//! 建恒 None）；deleted_at 是显式软删标记（列表删除走回
//! 收页，与本机制无关）；created_at/updated_at 是时间戳
//! 非内容（updated_at 随每次 persist bump，入指纹会使等
//! 值永不成立）。
//!
//! doc 规范化（等值须跨基础设施形态成立）：
//! - 递归剥 id：块 id 是会话寻址基础设施，删空重建的空段
//!   id 必与创建时不同，不剥则删空永不等值；
//! - 顶层空段落整段摘除：尾随空段在打开时即模型化
//!   （materialize_trails）、回车续段/删空都会增减空段，
//!   空段是编辑基础设施不是内容；空的其他块型（空标题/
//!   空待办/空代码块等）保留——那是用户插入的结构；
//! - 空文本行内叶摘除、false 行内标记摘除：删空后残留的
//!   空叶/关标记与从未输入等值。
//! 规范化只用于指纹比较，不回写 doc 本体。

use moment_core::{Memo, Node};
use serde_json::Value;

/// 新建备忘内容指纹（创建时刻快照与退出时刻现值同构）。
#[derive(Clone, Debug, PartialEq)]
pub(crate) struct Fingerprint {
    doc: String,
    title: Option<String>,
    bg_color: Option<String>,
    avatar: Option<String>,
    locked: bool,
}

impl Fingerprint {
    /// 由编辑会话信号现值构造（doc/title/bg/avatar/locked 五面）。
    pub(crate) fn of(
        doc: &[Node],
        title: &str,
        bg_color: &Option<String>,
        avatar: &Option<String>,
        locked: bool,
    ) -> Self {
        Fingerprint {
            doc: canonical_doc(doc),
            title: norm_title(Some(title)),
            bg_color: bg_color.clone(),
            avatar: avatar.clone(),
            locked,
        }
    }

    /// 由备忘本体 + 头像构造（创建登记、persist 漏斗门、
    /// wiki 换篇结算三处共用，与信号面同口径）。
    pub(crate) fn of_memo(memo: &Memo, avatar: Option<&str>) -> Self {
        Fingerprint {
            doc: canonical_doc(&memo.doc),
            title: norm_title(memo.title.as_deref()),
            bg_color: memo.bg_color.clone(),
            avatar: avatar.map(|s| s.to_string()),
            locked: memo.is_locked(),
        }
    }

    /// 与初始指纹的差异字段名（Diag 决策行用；空 = 等值
    /// 未编辑）。字段序固定 doc/title/bg/avatar。
    pub(crate) fn diff_fields(&self, initial: &Fingerprint) -> Vec<&'static str> {
        let mut out = Vec::new();
        if self.doc != initial.doc {
            out.push("doc");
        }
        if self.title != initial.title {
            out.push("title");
        }
        if self.bg_color != initial.bg_color {
            out.push("bg");
        }
        if self.avatar != initial.avatar {
            out.push("avatar");
        }
        if self.locked != initial.locked {
            out.push("locked");
        }
        out
    }
}

fn norm_title(t: Option<&str>) -> Option<String> {
    match t {
        Some(s) if !s.is_empty() => Some(s.to_string()),
        _ => None,
    }
}

/// doc 规范形 JSON（见模块注三条规范化）。
fn canonical_doc(doc: &[Node]) -> String {
    let nodes: Vec<Value> = doc
        .iter()
        .filter(|n| !is_empty_para(n))
        .map(|n| canonical_node(n))
        .collect();
    serde_json::to_string(&nodes).unwrap_or_default()
}

fn is_empty_para(n: &Node) -> bool {
    n.node_type.as_deref() == Some("paragraph") && n.plain_text().is_empty()
}

fn canonical_node(n: &Node) -> Value {
    let mut v = serde_json::to_value(n).unwrap_or(Value::Null);
    canonical_value(&mut v);
    v
}

fn canonical_value(v: &mut Value) {
    match v {
        Value::Object(map) => {
            map.remove("id");
            // false 行内标记与缺失同值（删空残留的关标记）。
            for k in [
                "bold",
                "italic",
                "underline",
                "strikethrough",
                "code",
                "highlight",
            ] {
                if map.get(k) == Some(&Value::Bool(false)) {
                    map.remove(k);
                }
            }
            // 空文本行内叶摘除（children 内 text=="" 且无
            // type 者）；摘空后 children 整键移除，与无
            // children 形态同值。
            if let Some(Value::Array(kids)) = map.get_mut("children") {
                kids.retain(|k| !is_empty_text_leaf(k));
                for k in kids.iter_mut() {
                    canonical_value(k);
                }
                if kids.is_empty() {
                    map.remove("children");
                }
            }
            for (_, val) in map.iter_mut() {
                if val.is_object() {
                    canonical_value(val);
                }
            }
        }
        Value::Array(items) => {
            for it in items.iter_mut() {
                canonical_value(it);
            }
        }
        _ => {}
    }
}

fn is_empty_text_leaf(v: &Value) -> bool {
    let Some(map) = v.as_object() else {
        return false;
    };
    map.get("type").is_none()
        && map.get("text").and_then(|t| t.as_str()) == Some("")
}

#[cfg(test)]
mod tests {
    use super::*;

    fn para(id: Option<&str>, text: &str) -> Node {
        Node {
            node_type: Some("paragraph".to_string()),
            id: id.map(|s| s.to_string()),
            children: Some(vec![Node {
                text: Some(text.to_string()),
                ..Default::default()
            }]),
            ..Default::default()
        }
    }

    fn fp(doc: &[Node]) -> Fingerprint {
        Fingerprint::of(doc, "", &None, &None, false)
    }

    #[test]
    fn creation_empty_para_equals_trail_and_rebuilt_empty() {
        // 创建形（单空段带 id / wiki 形无 id）与打开后尾随
        // 空段模型化、删空重建（异 id、多空段）全等值。
        let created = fp(&[para(Some("b1"), "")]);
        assert_eq!(created, fp(&[para(None, "")]));
        assert_eq!(
            created,
            fp(&[para(Some("b9"), ""), para(Some("b10"), "")])
        );
        assert_eq!(created, fp(&[]));
    }

    #[test]
    fn typed_then_deleted_equals_initial_but_structure_remains() {
        let created = fp(&[para(Some("b1"), "")]);
        // 打字删空：空叶残留 + 关标记残留仍等值。
        let mut leaf = Node {
            text: Some(String::new()),
            ..Default::default()
        };
        leaf.bold = Some(false);
        let deleted = Node {
            node_type: Some("paragraph".to_string()),
            id: Some("b2".to_string()),
            children: Some(vec![leaf]),
            ..Default::default()
        };
        assert_eq!(created, fp(&[deleted]));
        // 负对照：正文有字 / 空标题结构 / 分隔线均偏离。
        assert_ne!(created, fp(&[para(Some("b1"), "字")]));
        let heading = Node {
            node_type: Some("heading".to_string()),
            children: Some(vec![Node {
                text: Some(String::new()),
                ..Default::default()
            }]),
            ..Default::default()
        };
        assert_ne!(created, fp(&[heading]));
        let divider = Node {
            node_type: Some("divider".to_string()),
            ..Default::default()
        };
        assert_ne!(created, fp(&[divider]));
    }

    #[test]
    fn each_field_deviation_is_named() {
        let doc = vec![para(Some("b1"), "")];
        let initial = Fingerprint::of(&doc, "题", &None, &None, false);
        // 标题清空（wiki 新建改标题）是编辑，偏离 title。
        let cleared = Fingerprint::of(&doc, "", &None, &None, false);
        assert_eq!(cleared.diff_fields(&initial), vec!["title"]);
        // 空串与 None 同值：无题新建标题未动等值。
        let untitled = Fingerprint::of(&doc, "", &None, &None, false);
        let untitled2 = Fingerprint::of_memo(
            &Memo {
                doc: doc.clone(),
                ..Default::default()
            },
            None,
        );
        assert_eq!(untitled, untitled2);
        let bg = Fingerprint::of(&doc, "题", &Some("#fff".into()), &None, false);
        assert_eq!(bg.diff_fields(&initial), vec!["bg"]);
        let av = Fingerprint::of(&doc, "题", &None, &Some("data:x".into()), false);
        assert_eq!(av.diff_fields(&initial), vec!["avatar"]);
        let body = Fingerprint::of(&[para(None, "正")], "题", &None, &None, false);
        assert_eq!(body.diff_fields(&initial), vec!["doc"]);
        // 只锁定新建空篇（feat_note_lock）是显式编辑，
        // 偏离 locked、退出不丢弃。
        let locked = Fingerprint::of(&doc, "题", &None, &None, true);
        assert_eq!(locked.diff_fields(&initial), vec!["locked"]);
    }
}
