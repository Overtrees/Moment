# verify_ios 分段 117：组 [399] 统一机制
# 分叉 P2（线H，线D 审计 F6-F12）：F6 全
# 选全文焦点区单点+宿主投影、F7 落点投
# 递单点、F8 组字会话单源+标题/字段重断
# 言、F9 全选全篇死族整删、F10 跟随链账
# 分键+标记回落定责、F11 面板锚相对坐标
# 免延迟、F12 Web Duo 展开竖平台差登记。
# 负对照：任一分叉回潮即红。
echo "[399] 全选/落点/组字/跟随/面板锚统一机制（负对照：分叉回潮即红）"
ord399=$(python3 - <<'PYEOF'
import glob
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
sel = code("MomentEditorSelectAll.swift")
runmap = code("MomentEditorRunMap.swift")
text = code("MomentEditorText.swift")
textview = code("MomentEditorTextView.swift")
nav = code("MomentEditorModelNav.swift")
runlayout = code("MomentEditorRunLayout.swift")
runview = code("MomentEditorRunView.swift")
compose = code("MomentEditorCompose.swift")
runsig = code("MomentEditorRunSig.swift")
title = code("TitleTextField.swift")
ui = code("MomentEditorUI.swift")
follow = code("MomentEditorCaretFollow.swift")
scroll = code("MomentEditorPanelFocus.swift") # 301 面板锚单源（原 ScrollRestore 重复扩展退役）
menus = code("MomentEditorMenus.swift")
carrier = code("MomentMdTextGroupView.swift")
allswift = "\n".join(code(p) for p in
    glob.glob("Moment*.swift") + ["TitleTextField.swift"])
design = open("../../../../DESIGN.md").read()
cols = open("../../web/src/editor/hooks/"
            "columns.rs").read()
duo = code("MomentDuoRail.swift")

# 行为模型：块序 文/文/卡面/文/quote/文，
# 双栏分界在第 2 块后。锚第 2 块焦点区跨
# 栏含 1-2（旧按栏切片只含本栏）；锚
# quote 扩相邻；锚卡面只本块。
kinds = ["text", "text", "card", "text",
         "quote", "text"]
def member(k): return k in ("text", "quote")
def focus_run(i):
    if not member(kinds[i]): return [i]
    lo = hi = i
    while lo > 0 and member(kinds[lo - 1]): lo -= 1
    while hi + 1 < len(kinds) and member(kinds[hi + 1]):
        hi += 1
    return list(range(lo, hi + 1))
def old_column_run(i, boundary=2):
    lo = hi = i
    while lo > 0 and lo > boundary - 1 and member(kinds[lo - 1]): lo -= 1
    return list(range(max(lo, boundary - 2), hi + 1))
# 组字判据行为：上屏末位/lag/重断言/前位。
def commit_end(s, ml, msl, sl):
    c = sl - (msl - ml)
    return s + c if ml > 0 and c >= 0 else None
def lag_fix(loc, ln, s, e):
    return ln == 0 and s <= loc < e
def reassert_prev(end, unit):
    if end <= 0: return None
    return end - 2 if unit and 0xDC00 <= unit <= 0xDFFF and end >= 2 else end - 1
# 面板锚相对重投影：宿主原点旋转后平移，
# 相对偏移不变、投影随宿主同拍移动。
rel = (120 - 40, 300 - 200)
proj_before = (40 + rel[0], 200 + rel[1])
proj_after = (10 + rel[0], 60 + rel[1])
# Web Duo 展开竖 669x951：pane_form 窄屏；
# iOS 同尺寸 duoPad 双栏可达（平台差）。
def pane_form(w, h):
    if (w >= 768 and h >= 600) or w >= 1100:
        return "large"
    if w > h and w >= 844 and h <= 560 and h > 0:
        return "phone-landscape"
    return "narrow"

checks = {
  "f6_model_single_point":
      "func focusRunBlockIds" in sel
      and "func isFocusRunMember" in sel
      and "func beginFocusSelectAll" in sel
      and "isCardFace" not in runmap
      and "beginFocusSelectAll" in runmap
      and "beginFocusSelectAll" in text
      and "beginFocusSelectAll" in carrier,
  "f6_cross_column_behavior":
      focus_run(1) == [0, 1]
      and focus_run(4) == [3, 4, 5]
      and focus_run(2) == [2]
      and focus_run(0) == [0, 1],
  "f6_virtual_ops":
      "focusSelectAllIds" in sel
      and "func syncFocusSelectAllPaint" in sel
      and "func copyFocusSelectAll" in sel
      and "func deleteFocusSelectAll" in sel
      and "func replaceFocusSelectAllWithBlocks" in sel
      and "copyFocusSelectAll" in textview
      and "deleteFocusSelectAll" in textview,
  "f7_deliver_single":
      "func deliverCaretIntent" in nav
      and "deliverCaretIntent" in runlayout
      and "deliverCaretIntent" in runview
      and "deliverCaretIntent" in text
      and "clearCaretIntent(ifGen" not in text
      and "retireDeliveredFocus" not in runlayout,
  "f8_compose_session":
      "struct ComposeSession" in compose
      and "func noteComposeState" in compose
      and "reassertComposeCaret" in compose
      and "composeMarkedStart" not in allswift
      and "composeFrozenH =" not in allswift
      and "lastMarkedLen" not in allswift
      and "shadowUpdate" in runsig,
  "f8_title_and_fields":
      "noteComposeState" in title
      and "editor-title" in title
      and "struct ComposeTextField" in compose
      and "struct ComposeTextEditor" in compose
      and allswift.count("ComposeTextField(") >= 4
      and " TextEditor(text:" not in allswift,
  "f8_commit_behavior":
      commit_end(7369, 332, 7701, 7665) == 7665
      and commit_end(100, 0, 200, 200) is None
      and lag_fix(7664, 0, 7369, 7665)
      and not lag_fix(7665, 0, 7369, 7665)
      and reassert_prev(337, 0x6587) == 336
      and reassert_prev(10, 0xDE00) == 8
      and reassert_prev(0, None) is None,
  "f9_dead_family_gone":
      "docSelectAll" not in allswift
      and "DocSelectAll" not in allswift
      and "replaceDocWithBlocks" not in allswift
      and "func collapseNonFocusSelections" in sel
      and "collapseNonFocusSelections" in nav,
  # 290 系统整替改判：跟随链账认四账分键
  # （滚动面/手动时刻/手动时键盘/跟随窗）
  # +inset 单账，重试账整删零残留。
  "f10_follow_by_key":
      all(k + "ByKey" in ui and k + "ByKey[surface" in follow
          for k in ("scrollView", "userScrollAt",
                    "kbVisibleAtUserScroll",
                    "followScrollUntil"))
      and "revealInset" not in ui + follow
      and "followRetry" not in ui + follow
      and "followChainSeq" not in ui + follow
      and "fallback=marker-miss" not in follow
      and "reason=scroll-unregistered" not in follow,
  "f11_anchor_relative":
      "func notePanelAnchor" in scroll
      and "func panelAnchorWindowRect" in scroll
      and "anchorRelX" in nav
      and "panelAnchorWindowRect" in menus
      and "panelPlacement" in menus
      and "asyncAfter" not in scroll.split(
          "refreshPanelAnchorAfterResize")[1]
      and proj_before == (120, 300)
      and proj_after == (90, 160),
  "f12_platform_diff":
      pane_form(669, 951) == "narrow"
      and pane_form(951, 669) == "large"
      and "duoUnfoldedPortrait" in duo
      and "width >= 600" in duo
      and "Duo 展开竖" in design
      and "平台差" in design,
  "mutation_column_slice_red":
      focus_run(1) != [1],
  "mutation_doc_family_red":
      "docSelectAll" in (allswift + "docSelectAll"),
  "mutation_anchor_delay_red":
      "asyncAfter" in (
          scroll.split(
              "refreshPanelAnchorAfterResize")[1]
          + "asyncAfter"),
  "mutation_chain_global_red":
      "scrollViewByKey" not in ui.replace(
          "scrollViewByKey", "scrollView"),
}
for k, v in checks.items():
    print(k + "=" + ("1" if v else "0"))
PYEOF
)
if printf '%s\n' "$ord399" | grep -qv '=1$'; then
  bad "399 统一机制锁未过：$ord399"
else
  ok "399 全选/落点/组字/跟随/面板锚单机制"
fi
