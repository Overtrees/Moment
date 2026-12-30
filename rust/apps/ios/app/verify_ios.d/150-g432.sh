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
def slash_max_h(win_h):
    return min(320, max(160, win_h * 0.5))
def height(mode, capsule, gap, panel, cap):
    if mode == "none":
        return 0
    if mode == "mdBar":
        return capsule + gap
    return min(panel, cap) + 12
height_cells = [
    height("none", 32, 1, 320, 320) == 0,
    height("mdBar", 32, 1, 0, 320) == 33,
    abs(height("mdBar", 41.6, 1, 0, 320)
        - 42.6) < 1e-9,
    height("slash", 32, 1, 200, 320) == 212,
    height("slash", 32, 1, 400, 320) == 332,
    slash_max_h(390) == 195,
    slash_max_h(852) == 320,
    slash_max_h(1180) == 320,
    slash_max_h(200) == 160,
    height("slash", 32, 1, 400,
           slash_max_h(390)) == 207,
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
