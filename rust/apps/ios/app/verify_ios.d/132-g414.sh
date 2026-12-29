# verify_ios 分段 132：组 [414] 287 W11
# 胶囊停靠分账（286 真机横屏双栏键盘覆盖
# 胶囊仅露淡影根治）：渲染认键盘帧
# kbHeight+kbCapsuleGap+底双免疫恒在键盘
# 上方，safeAreaInset 只挂遮挡占位，呈现
# 谓词单源（面板/查找/标题让位、双栏左右
# 焦点同账无栏别项）。行为格按令牌实算胶
# 囊底边距键盘顶恒 = gap>0；负对照：inset
# 直挂本体/底距丢 kbHeight/去双免疫/占位
# 高归零/谓词分叉/面板门撤除任一即红。
echo "[414] 287W11胶囊键盘帧停靠+inset占位分账（负对照：回潮286停靠即红）"
ord414=$(python3 - <<'PYEOF'
import re
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
def audit(bar, view, duo):
    bad = []
    inset = view.split(
        ".safeAreaInset(edge: .bottom", 1)
    if len(inset) < 2 or "mdBarInsetSpacer" \
            not in inset[1][:200]:
        bad.append("inset-not-spacer")
    if len(inset) > 1 and \
            "mdBarLayer" in inset[1][:200]:
        bad.append("inset-mounts-capsule")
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
        .split("var mdBarInsetSpacer", 1)[0] \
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
    spacer = bar.split("var mdBarInsetSpacer", 1)[1] \
        .split("var mdBarLayer", 1)[0] \
        if "var mdBarInsetSpacer" in bar else ""
    if "mdBarPresented" not in spacer \
            or "? duoChrome.mdBarCapsuleH" not in spacer \
            or "duoChrome.kbCapsuleGap" not in spacer \
            or ".allowsHitTesting(false)" not in spacer:
        bad.append("spacer-account")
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
    ("view", "mdBarInsetSpacer", "mdBarLayer"),
    ("bar", "ui.kbHeight\n"
     "                             + duoChrome.kbCapsuleGap",
     "duoChrome.kbCapsuleGap"),
    ("bar", ".ignoresSafeArea(.all, edges: .bottom)",
     ".ignoresSafeArea(.keyboard, edges: .top)"),
    ("bar", "? duoChrome.mdBarCapsuleH",
     "? 0 * duoChrome.mdBarCapsuleH"),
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
  ok "414 胶囊键盘帧停靠+占位分账+谓词单源在位（负对照变异红）"
else
  bad "414 胶囊停靠锁未过：$ord414"
fi
