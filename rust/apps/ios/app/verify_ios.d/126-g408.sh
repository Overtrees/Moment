# verify_ios 分段 126：组 [408] 286 整替
# （横屏定位系统安全区+reveal单点、语法
# 骨架直打全项、完整骨架才触发样式含 ">"
# 单字负对照、超长组字 caret 区间形选区
# 整替、空段钳制不入组字输入面）。
# 负对照：任一面回潮旧形态须红。
echo "[408] 286整替（负对照：回潮即红）"
ord408=$(python3 - <<'PYEOF'
import glob
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
def audit(t):
    bad = []
    allswift = "\n".join(t.values())
    # A 横屏定位整替：三账整删、系统账在位
    for gone in ("func followCaret", "var kbPad",
                 "caretScrollMarker",
                 "observeScrollOffset",
                 "restoreFollowOffsetIfReset",
                 "editorKbBottomPad",
                 "editorTopPad(inputBand",
                 "dividerTopInset(inputBand",
                 "followTargetOffsetByKey"):
        if gone in allswift:
            bad.append("a-gone:" + gone)
    ev = t.get("MomentEditorView.swift", "")
    if ".safeAreaInset(edge: .bottom" not in ev:
        bad.append("a-capsule-inset")
    if ".ignoresSafeArea(.keyboard" not in ev:
        bad.append("a-measure-fullscreen")
    cf = t.get("MomentEditorCaretFollow.swift", "")
    if "scrollRectToVisible" not in cf:
        bad.append("a-reveal-system")
    if "func revealCaret" not in cf:
        bad.append("a-reveal-entry")
    if "contentOffset =" in cf:
        bad.append("a-no-offset-write")
    # B 骨架直打 + 完整性
    en = t.get("MomentEditorModelMdEnter.swift", "")
    for need in ("mdSkeletonEnterRoute",
                 "mdEnterTableHeader",
                 "isMixedSkeletonSegment",
                 "pasteIsSkeletonConstruct"):
        if need not in en:
            bad.append("b-enter:" + need)
    if 'return line.hasPrefix("> ")' not in en:
        bad.append("b-gt-single-plain")
    ho = t.get("MomentEditorModelMdHandoff.swift", "")
    if "commitMaterializeMixSegment" not in ho:
        bad.append("b-mix-materialize")
    # ">" 单字/空体不升格（完整骨架才触发）
    if "body.contains(where:" not in ho:
        bad.append("b-complete-body")
    # 组字 caret 区间形选区整替
    cp = t.get("MomentEditorCompose.swift", "")
    if "selLoc + selLen" not in cp:
        bad.append("compose-range-sel")
    if "selLen == 0,\n              selLoc >= markedStart" in cp:
        bad.append("compose-collapsed-gate")
    # 钳制不入组字输入面
    if "func stripClampStyle" not in cp:
        bad.append("clamp-strip")
    if "compose clamp-strip" not in cp:
        bad.append("clamp-strip-diag")
    rm = t.get("MomentEditorRunMap.swift", "")
    if "text.length == 0" not in rm:
        bad.append("clamp-nonempty-range")
    return bad
texts = {p: code(p) for p in glob.glob("*.swift")}
problems = audit(texts)
muts = [
    ("MomentEditorView.swift",
     ".safeAreaInset(edge: .bottom",
     ".overlay(edge: .bottom"),
    ("MomentEditorCaretFollow.swift",
     "scrollRectToVisible", "scrollTo"),
    ("MomentEditorModelMdEnter.swift",
     'return line.hasPrefix("> ")',
     'return line.hasPrefix(">")'),
    ("MomentEditorCompose.swift",
     "selLoc + selLen", "selLoc"),
    ("MomentEditorCompose.swift",
     "func stripClampStyle",
     "func stripStyle"),
    ("MomentEditorRunMap.swift",
     "text.length == 0", "true"),
]
for f, a, b in muts:
    mut = dict(texts)
    mut[f] = mut[f].replace(a, b, 1)
    if not audit(mut):
        problems.append("mutant-not-red:" + f)
print("408 " + ("OK" if not problems
                else "FAIL " + ";".join(problems)))
PYEOF
)
if [ "$ord408" = "408 OK" ]; then
  ok "408 286整替五面在位（负对照变异红）"
else
  bad "408 286整替锁未过：$ord408"
fi
