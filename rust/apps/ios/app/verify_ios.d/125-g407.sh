# verify_ios 分段 125：组 [407] 283 真机
# 异常根治并入 284/285 意图末位整替（组字期 caret 停末倒
# 数第二字左侧/组字文本压盖注意卡/横屏
# 输入行不可见栏间跳位/菜单溢出重叠；
# 页眉钮压正文为既定交互不在本锁）。
# 机制：marked 意图判别校正、折行认
# marked 末位+锚定增量封顶（304 改判：
# 真量测封顶致折行逐拍全文重排、msMeasure
# 占 msFlush 约 70%，整替锚高+行顶位移+
# 一行裕量，帧恒不矮于内容口径不变）
# +溢出裁切、探宽
# 净化+固有宽撤回+抗压缩降级、分界会话
# 冻结扩面、菜单窗高封顶+自然高内滚。
# 负对照：任一面回潮旧形态须红。
echo "[407] 283真机根治并入284（负对照：回潮即红）"
ord407=$(python3 - <<'PYEOF'
import glob
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
def audit(t):
    bad = []
    # 改判血统（2026-12-31 整替）：意图校正整删，改守零写者+钳制净化保留。
    cp = t.get("MomentEditorCompose.swift", "")
    if "fixMarkedCaretEnd" in cp or "markedCaretTarget" in cp:
        bad.append("marked-writer-back")
    if "func stripMarkedClampStyle" not in cp:
        bad.append("clamp-strip-gone")
    tv = t.get("MomentEditorTextView.swift", "")
    if "UIView.noIntrinsicMetric" not in tv:
        bad.append("intrinsic-width")
    rs = t.get("MomentEditorRunSig.swift", "")
    if "static func proposalWidth" not in rs:
        bad.append("proposal-sanitize")
    if "foldNeeded" in rs or "frozenH" in rs:
        bad.append("fold-ledger-back")
    # 310 诊断瘦身改判：compose measure
    # 决策行删，系统量测认行为锚（失效固
    # 有尺寸+光标行底发布），诊断串回潮红。
    if "invalidateIntrinsicContentSize()" not in rs \
            or "noteCaretWinBottom(tv)" not in rs \
            or "via=system-sizeThatFits" in rs:
        bad.append("system-measure-missing")
    for f in ("MomentEditorRunView.swift",
              "MomentEditorText.swift"):
        s = t.get(f, "")
        if "RunLayoutSig.proposalWidth" not in s:
            bad.append("proposal-host:" + f)
        if "UIScreen.main.bounds.width - 32" in s:
            bad.append("proposal-screen-fallback:" + f)
        if ".defaultLow, for: .horizontal" not in s:
            bad.append("compression:" + f)
    rr = t.get("MomentEditorRunRow.swift", "")
    if ".clipped()" not in rr:
        bad.append("run-overflow-clip")
    de = t.get("MomentEditorModelDragExport.swift", "")
    if "|| focusBlockId != nil" not in de:
        bad.append("boundary-freeze-focus")
    if "|| panelSessionActive" not in de:
        bad.append("boundary-freeze-panel")
    vp = t.get("MomentEditorViewPanels.swift", "")
    if "? duoChrome.winSize.height" not in vp:
        bad.append("menu-window-cap")
    if "vertical: true)" not in vp:
        bad.append("menu-natural-height")
    return bad
texts = {p: code(p) for p in glob.glob("*.swift")}
problems = audit(texts)
muts = [
    ("MomentEditorCompose.swift",
     "func stripMarkedClampStyle",
     "func fixMarkedCaretEnd"),
    ("MomentEditorTextView.swift",
     "UIView.noIntrinsicMetric", "0"),
    ("MomentEditorRunSig.swift",
     "invalidateIntrinsicContentSize()",
     "foldNeeded()"),
    ("MomentEditorRunView.swift",
     "RunLayoutSig.proposalWidth",
     "RunLayoutSig.make"),
    ("MomentEditorModelDragExport.swift",
     "|| focusBlockId != nil", ""),
    ("MomentEditorViewPanels.swift",
     "? duoChrome.winSize.height", "? ui.fullViewH"),
]
for f, a, b in muts:
    mut = dict(texts)
    mut[f] = mut[f].replace(a, b, 1)
    if not audit(mut):
        problems.append("mutant-not-red:" + f)
print("407 " + ("OK" if not problems
                else "FAIL " + ";".join(problems)))
PYEOF
)
if [ "$ord407" = "407 OK" ]; then
  ok "407 283真机根治五面在位（负对照变异红）"
else
  bad "407 283真机根治锁未过：$ord407"
fi
