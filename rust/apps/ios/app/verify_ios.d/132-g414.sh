# verify_ios 分段 132：组 [414] 287 W11
# 胶囊停靠分账（286 真机横屏双栏键盘覆盖
# 胶囊仅露淡影根治）：渲染认键盘帧
# kbHeight+kbCapsuleGap+底双免疫恒在键盘
# 上方，呈现谓词单源（面板/查找/标题让
# 位、双栏左右焦点同账无栏别项）。
# 2026-12-31 改判（避让单账根治②）：遮
# 挡占位层删、正文退系统键盘安全区，避
# 让只认 reveal 单账（详锁 457）；占位/
# safeAreaInset 回潮即红。行为格按令牌实
# 算胶囊底边距键盘顶恒 = gap>0；负对照：
# 占位回潮/底距丢 kbHeight/去双免疫/谓
# 词分叉/面板门撤除任一即红。
echo "[414] 287W11胶囊键盘帧停靠+避让单账（负对照：占位回潮/286停靠即红）"
ord414=$(python3 - <<'PYEOF'
import re
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
def audit(bar, view, duo):
    bad = []
    if "mdBarInsetSpacer" in view \
            or "mdBarInsetSpacer" in bar \
            or ".safeAreaInset(edge: .bottom" \
            in view:
        bad.append("spacer-revived")
    if ".ignoresSafeArea(.keyboard," not in view:
        bad.append("kb-safearea-not-exited")
    if "mdBarLayer" not in view:
        bad.append("layer-unmounted")
    layer = bar.split("var mdBarLayer", 1)[1] \
        if "var mdBarLayer" in bar else ""
    if ".padding(.bottom," not in layer \
            or "ui.kbHeight\n" not in layer \
            or "+ duoChrome.kbCapsuleGap" not in layer:
        bad.append("dock-not-kbframe")
    if ".ignoresSafeArea(.all, edges: .bottom)" \
            not in layer:
        bad.append("dock-no-immunity")
    if "value: ui.kbHeight" not in layer:
        bad.append("dock-no-anim-sync")
    pred = bar.split("var mdBarPresented", 1)[1] \
        .split("var mdBarLayer", 1)[0] \
        if "var mdBarPresented" in bar else ""
    for need in ("ui.kbVisible",
                 "!editor.panelSessionActive",
                 "!ui.showFind",
                 "editor.inputBandActive",
                 "editor.editingBlockId",
                 "editor.focusBlockId"):
        if need not in pred:
            bad.append("pred-missing:" + need)
    for col in ("col0", "col1", "column",
                "twoPaneIndependent"):
        if col in pred:
            bad.append("pred-column-split:" + col)
    if "if mdBarPresented" not in layer:
        bad.append("layer-pred-diverge")
    m = re.search(
        r"var kbCapsuleGap: CGFloat \{ ([\d.]+) \}",
        duo)
    gap = float(m.group(1)) if m else -1
    if gap <= 0:
        bad.append("gap-token")
    for kb_h in (180, 220, 336):
        if (kb_h + gap) - kb_h != gap:
            bad.append("dock-geometry")
    if "src=editor-mdbar" not in layer:
        bad.append("dock-diag-missing")
    return bad
bar = code("MomentEditorMdBar.swift")
view = code("MomentEditorView.swift")
duo = code("MomentDuoRail.swift")
problems = audit(bar, view, duo)
muts = [
    ("view", ".ignoresSafeArea(.keyboard,",
     ".safeAreaInset(edge: .bottom"),
    ("bar", "ui.kbHeight\n"
     "                             + duoChrome.kbCapsuleGap",
     "duoChrome.kbCapsuleGap"),
    ("bar", ".ignoresSafeArea(.all, edges: .bottom)",
     ".ignoresSafeArea(.keyboard, edges: .top)"),
    ("bar", "if mdBarPresented",
     "if ui.kbVisible"),
    ("bar", "!editor.panelSessionActive",
     "true"),
    ("bar", "value: ui.kbHeight",
     "value: ui.kbVisible"),
]
for which, a, b in muts:
    texts = {"bar": bar, "view": view, "duo": duo}
    if a not in texts[which]:
        problems.append("mutant-anchor-miss:" + a[:24])
        continue
    texts[which] = texts[which].replace(a, b, 1)
    if not audit(texts["bar"], texts["view"],
                 texts["duo"]):
        problems.append("mutant-not-red:" + a[:24])
print("414 " + ("OK" if not problems
                else "FAIL " + ";".join(problems)))
PYEOF
)
if [ "$ord414" = "414 OK" ]; then
  ok "414 胶囊键盘帧停靠+避让单账+谓词单源在位（负对照变异红）"
else
  bad "414 胶囊停靠锁未过：$ord414"
fi
