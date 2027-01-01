# verify_ios 分段 130：组 [412] 组字判别
# Diag（改判血统 2026-12-31 整替：校正入口
# 行整删，判别认 marked-call 入口事实+
# compose-geo 只记账）；reveal 决策行字段
# svWin/adjTop/adjBottom/band/targetH/
# below/offsetjump。负对照：写者回潮/字段
# 缺失即红。
echo "[412] 组字判别Diag marked-call+reveal字段（负对照：写者回潮/缺字段即红；改判血统 2026-12-31 整替）"
ord412=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
def audit(cp, cf):
    bad = []
    # 改判血统（2026-12-31 整替）：校正入口行整删，
    # 判别行认 marked-call（入口事实）+compose-geo
    # 只记账；写者回潮即红。
    tv = open("MomentEditorTextView.swift").read()
    if "EDIT caret marked-call" not in tv:
        bad.append("marked-call-missing")
    if "intent=" not in tv or "src=editor-caret" not in tv:
        bad.append("marked-call-fields")
    if "fixMarkedCaretEnd" in cp + tv:
        bad.append("writer-back")
    rev = cf.split("func revealCaret(")[1].split(
        "func settleRevealCaret")[0]
    for need in ("svWin=", "adjTop=", "adjBottom=",
                 "band=", "targetH=", "below=",
                 "offsetjump", "src=editor-caret"):
        if need not in rev:
            bad.append("reveal-field:" + need)
    # 290 系统整替：单出口决策行，带认
    # inset 单账双边、target 只向下扩。
    if "EDIT caret reveal key=" not in rev:
        bad.append("reveal-diag-exits")
    if "revealMarginTop" not in rev \
            or "revealMarginBottom" not in rev \
            or "belowNeed" not in rev \
            or "scrollToAnchor(" not in rev \
            or "sv.setContentOffset(" in rev:
        bad.append("reveal-band-moved")
    return bad
cp = code("MomentEditorCompose.swift")
cf = code("MomentEditorCaretFollow.swift")
problems = audit(cp, cf)
muts = [
    (cp + "\nfunc fixMarkedCaretEnd() {}", cf),
    (cp, cf.replace("adjBottom=", "adjBot=", 1)),
    (cp, cf.replace("revealMarginTop",
                    "revealMarginGone")),
]
for mcp, mcf in muts:
    if not audit(mcp, mcf):
        problems.append("mutant-not-red")
print("412 " + ("OK" if not problems
                else "FAIL " + ";".join(problems)))
PYEOF
)
if [ "$ord412" = "412 OK" ]; then
  ok "412 组字判别Diag在位（负对照变异红）"
else
  bad "412 组字判别Diag锁未过：$ord412"
fi
