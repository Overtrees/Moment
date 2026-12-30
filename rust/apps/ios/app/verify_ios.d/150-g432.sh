# verify_ios 分段 150：组 [432] G 线
# mdBar/斜杠 accessory 化（用户 2026-12-29
# 整替裁定、12-30 并行）：开关默认关旧承
# 载逐字不变，开则内容面复用（mdBar-
# Content/slashPanel 单源）入系统
# inputAccessoryView，悬浮层/占位/reveal
# capsuleBand 同退防键盘帧双计，原子/链
# 接/查找/标题不入。行为模型：模式判据
# 全格（关恒 none、斜杠优先、资格假恒
# none）+ 带高单式 + slash cap 横竖格。
# 负对照：任一接线腿抽除模型判红。
echo "[432] mdBar/斜杠accessory承载开关隔离（负对照：接线腿缺失/双计回潮即红）"
ord432=$(python3 - <<'PYEOF'
import re
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
acc = code("MomentEditorMdBar.swift")
bar = code("MomentEditorMdBar.swift")
menus = code("MomentEditorMenus.swift")
text = code("MomentEditorText.swift")
runview = code("MomentEditorRunView.swift")
follow = code("MomentEditorCaretFollow.swift")
bridge = code("MomentBridgeSettingsTools.swift")
def decide(gate, kind, eligible):
    if not gate:
        return "none"
    if kind == "slash":
        return "slash"
    return "mdBar" if eligible else "none"
mode_cells = [
    (decide(False, "slash", True), "none"),
    (decide(False, "none", True), "none"),
    (decide(True, "slash", False), "slash"),
    (decide(True, "slash", True), "slash"),
    (decide(True, "atom", False), "none"),
    (decide(True, "link", False), "none"),
    (decide(True, "none", False), "none"),
    (decide(True, "none", True), "mdBar"),
]
# 相对判据（272 棘轮不抬基线）：cap 上下限与
# slash 底距直读产品 EditorAccessoryMode 单源
# 解析（解析失败即红、无硬编回落），期望认入参
# 关系（胶囊+间距 / min(面板,cap)+底距 /
# clamp(窗高半数,下限,上限)），不抄乘积字面。
_cap_m = re.search(
    r"min\((\d+), max\((\d+), winH \* 0\.5\)\)",
    acc)
_pad_m = re.search(
    r"min\(panelContentH, panelMaxH\) \+ (\d+)",
    acc)
# accessory mdBar 呼吸距直读单源（300 真机
# 胶囊贴键盘面板呈半盖根治）：上/下距均须
# > 悬浮贴键盘间距量级，带高认三段和。
_top_m = re.search(
    r"mdBarTopPad: CGFloat = (\d+)", acc)
_bot_m = re.search(
    r"mdBarBottomGap: CGFloat = (\d+)", acc)
cap_hi = int(_cap_m.group(1)) if _cap_m else -1
cap_lo = int(_cap_m.group(2)) if _cap_m else -1
slash_pad = int(_pad_m.group(1)) if _pad_m else -1
md_top = int(_top_m.group(1)) if _top_m else -1
md_bot = int(_bot_m.group(1)) if _bot_m else -1
def slash_max_h(win_h):
    return min(cap_hi, max(cap_lo, win_h * 0.5))
def height(mode, capsule, gap, panel, cap):
    if mode == "none":
        return 0
    if mode == "mdBar":
        return md_top + capsule + md_bot
    return min(panel, cap) + slash_pad
_capsule, _gap = 32, 1
_panel_lo, _panel_hi = 200, 400
_win_mid, _win_tall, _win_huge, _win_short = \
    390, 852, 1180, 200
height_cells = [
    cap_hi > cap_lo > 0 and slash_pad > 0,
    height("none", _capsule, _gap,
           cap_hi, cap_hi) == 0,
    md_top > _gap and md_bot > _gap,
    height("mdBar", _capsule, _gap, 0, cap_hi)
        == md_top + _capsule + md_bot,
    abs(height("mdBar", 41.6, _gap, 0, cap_hi)
        - (md_top + 41.6 + md_bot)) < 1e-9,
    height("slash", _capsule, _gap,
           _panel_lo, cap_hi)
        == _panel_lo + slash_pad,
    height("slash", _capsule, _gap,
           _panel_hi, cap_hi)
        == cap_hi + slash_pad,
    slash_max_h(_win_mid) == _win_mid * 0.5,
    slash_max_h(_win_tall) == cap_hi,
    slash_max_h(_win_huge) == cap_hi,
    slash_max_h(_win_short) == cap_lo,
    height("slash", _capsule, _gap, _panel_hi,
           slash_max_h(_win_mid))
        == slash_max_h(_win_mid) + slash_pad,
]
def legs(acc_s, bar_s, menus_s, text_s,
         runview_s, follow_s):
    return [
        'static let key = "moment.editorAccessoryProto"'
            in acc_s
        and "static func decide(gateOn: Bool,"
            in acc_s
        and "static func slashMaxH(winH: CGFloat)"
            in acc_s,
        "var mdBarContent: some View" in bar_s
        and "facade.mdBarContent" in acc_s
        and "func slashPanel(maxH: CGFloat)"
            in menus_s
        and "facade.slashPanel(maxH: panelMaxH)"
            in acc_s
        and "applySlashFromSelection(" in bar_s
        and "openSlashBrowse()" in bar_s,
        acc_s.count("inputAccessoryView =") >= 2
        and "inputAccessoryView" not in text_s
        and "inputAccessoryView" not in runview_s
        and text_s.count(
            "EditorAccessoryHost.attach(") == 2
        and runview_s.count(
            "EditorAccessoryHost.attach(") == 2
        and "EditorAccessoryHost.sync(" in bar_s,
        "!EditorAccessoryGate.on" in bar_s
        and "func mdBarEligible(kbVisible: Bool)"
            in bar_s
        and 'editor.panelKind == "slash"'
            in menus_s
        and "atomEditPanel(maxH: maxH)" in menus_s
        and "linkFormPanel(maxH: maxH)" in menus_s,
        "let capsuleBand = mdBarPresented"
            in follow_s
        and "mdBarPresented\n                       ? duoChrome.mdBarCapsuleH"
            in bar_s,
        "src=editor-accessory" in acc_s
        and "reloadInputViews()" in acc_s
        and "intrinsicContentSize" in acc_s,
        # 带高定高前提+底边不扩张（300 半盖
        # 根治腿）：flexibleHeight 在位、根视
        # 图只忽略横向安全区、mdBar 内容认
        # 呼吸距单源不认悬浮 gap。
        ".flexibleHeight" in acc_s
        and "edges: .horizontal" in acc_s
        and ".ignoresSafeArea()" not in acc_s
        and acc_s.count("mdBarBottomGap") >= 3
        and acc_s.count("mdBarTopPad") >= 3,
    ]
full = legs(acc, bar, menus, text, runview,
            follow)
mutants = [
    (acc.replace("moment.editorAccessoryProto",
                 "x"), bar, menus, text, runview,
     follow),
    (acc, bar.replace("var mdBarContent", "x"),
     menus, text, runview, follow),
    (acc, bar, menus,
     text.replace("EditorAccessoryHost.attach(",
                  "x("), runview, follow),
    (acc, bar.replace("!EditorAccessoryGate.on",
                      "true"), menus, text,
     runview, follow),
    (acc, bar, menus.replace(
        'editor.panelKind == "slash"', "false"),
     text, runview, follow),
    (acc, bar, menus, text, runview,
     follow.replace(
         "let capsuleBand = mdBarPresented",
         "let capsuleBand = true")),
    (acc.replace(".flexibleHeight", "x"),
     bar, menus, text, runview, follow),
    (acc.replace("edges: .horizontal",
                 "edges: .all"),
     bar, menus, text, runview, follow),
]
checks = [
    all(a == b for a, b in mode_cells),
    all(height_cells),
    all(full),
    all(not all(legs(*m)) for m in mutants),
    # 桥白名单入册：注册表+case 认
    # EditorAccessoryGate 单源（负对照：
    # 键改名即不在注册表必异）
    '"moment.editorAccessoryProto",' in bridge
    and 'case "moment.editorAccessoryProto":'
        in bridge
    and "EditorAccessoryGate.set(value)" in bridge
    and '"moment.editorAccessoryProto",'
        not in bridge.replace(
            "moment.editorAccessoryProto", "x"),
    len(open("MomentEditorMdBar.swift")
        .read().split("\n")) <= 1001,
]
bad = [i for i, c in enumerate(checks) if not c]
print("CC432 FAIL " + ",".join(map(str, bad))
      if bad else "CC432 OK")
PYEOF
)
echo "$ord432"
case "$ord432" in *"CC432 OK"*) ;; *) fail=1 ;; esac
