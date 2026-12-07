//! 编辑会话状态机判定单源（W1）：组字/焦点/双态提交/斜杠
//! 套用的决策收敛一处。纯判定层——signal 与副作用留在
//! 原写点，判定改调本模块，行为等价、Diag 决策行不变。
//! 卡块状态只作只读输入，不入本模块（冻结零触碰）。

/// 行内斜杠命令单源：不改块类型，由 JS 桥对选区就地执行。
/// Rust 点击路直接消费；JS 键盘路经 bridge_wire 注入
/// `window.__mnInlineActs` 消费，JS 内不再手写第二份字面量。
pub(super) const INLINE_ACTS: &[&str] =
    &["bold", "italic", "highlight", "code", "strikethrough", "hashtag"];

/// 双态源码编辑退出判定（AL-5 焦点转移即提交）。
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(super) enum MdExit {
    /// 无 MdEdit 或焦点仍在同块：不提交。
    KeepSame,
    /// 斜杠面板为原块开着：面板交互不提交（关面板时对账补提）。
    KeepPanel,
    /// 焦点落不同块：清编辑态并落盘。
    Commit,
}

/// 焦点转移事件 → MdExit。`md_bid` 为当前 MdEdit 块，
/// `to_bid` 为焦点落点，`panel_bid` 为斜杠面板宿主块。
pub(super) fn md_exit_on_focus_transfer(
    md_bid: Option<&str>,
    to_bid: &str,
    panel_bid: Option<&str>,
) -> MdExit {
    let Some(old) = md_bid else {
        return MdExit::KeepSame;
    };
    if old == to_bid {
        return MdExit::KeepSame;
    }
    if panel_bid == Some(old) {
        return MdExit::KeepPanel;
    }
    MdExit::Commit
}

/// 斜杠套用路由分类（键盘/点击/选区三路共用判定）。
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(super) enum SlashRoute {
    /// 行内命令：JS 桥就地包裹（源码态走字面标记路）。
    Inline,
    /// 链接表单：开表单钉 (bid, offset)，提交按坐标插入。
    LinkForm,
    /// 其余：strip 令牌后 op_convert / op_md_apply。
    Convert,
}

pub(super) fn slash_route(act: &str) -> SlashRoute {
    if INLINE_ACTS.contains(&act) {
        SlashRoute::Inline
    } else if act == "link" {
        SlashRoute::LinkForm
    } else {
        SlashRoute::Convert
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn md_exit_transfer_table() {
        // 无 MdEdit：恒不提交
        assert_eq!(md_exit_on_focus_transfer(None, "b", None), MdExit::KeepSame);
        // 同块内移动：不提交（AL-5 裁定）
        assert_eq!(
            md_exit_on_focus_transfer(Some("a"), "a", None),
            MdExit::KeepSame
        );
        // 面板为原块开着：不提交
        assert_eq!(
            md_exit_on_focus_transfer(Some("a"), "b", Some("a")),
            MdExit::KeepPanel
        );
        // 面板为他块开着：照常提交
        assert_eq!(
            md_exit_on_focus_transfer(Some("a"), "b", Some("c")),
            MdExit::Commit
        );
        // 焦点落不同块/新建段/离页：提交
        assert_eq!(
            md_exit_on_focus_transfer(Some("a"), "b", None),
            MdExit::Commit
        );
    }

    #[test]
    fn slash_route_table() {
        for act in INLINE_ACTS {
            assert_eq!(slash_route(act), SlashRoute::Inline, "{act}");
        }
        assert_eq!(slash_route("link"), SlashRoute::LinkForm);
        for act in ["heading1", "todo", "codeBlock", "image", "gallery", "formula"] {
            assert_eq!(slash_route(act), SlashRoute::Convert, "{act}");
        }
    }
}
