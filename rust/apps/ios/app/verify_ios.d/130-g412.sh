# verify_ios 分段 130：组 [412] 287 组字
# 判别 Diag（只补记行不改校正/判带机制）：
# fixMarkedCaretEnd 入口恒记 intent/marked/
# sel 真值（intentDelta/selLag 形分桶
# logOnce、src=editor-compose、info 导出可
# 见级），异常形 warn 直记不去重吞；reveal
# visible/揭示两出口同带 svWin/adjTop/
# adjBottom/band/targetH/maxOffset/
# markedEnd。负对照：入口行撤除/src 改名/
# 异常改 logOnce/字段缺失/单出口漏带任一
# 即红；校正判据与判带逻辑锚同锁防顺手改。
echo "[412] 287组字判别Diag入口行+reveal字段（负对照：撤行/去重吞/缺字段即红）"
ord412=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
def audit(cp, cf):
    bad = []
    fix = cp.split("func fixMarkedCaretEnd(")[1].split(
        "private func writeMarkedCaretEnd")[0]
    # 入口行须在校正判别之前恒记（sel 已抵
    # 末的零行格正是判别缺口）。
    if "EDIT caret marked-entry" not in fix:
        bad.append("entry-missing")
    elif fix.find("EDIT caret marked-entry") > \
            fix.find(".markedCaretTarget("):
        bad.append("entry-after-decision")
    for need in ("intent=", "marked=", "sel=",
                 "intentDelta=", "selLag=",
                 "via=", "src=editor-compose",
                 "caret-marked-entry-",
                 "markedLen / 10", ".info, entryText"):
        if need not in fix:
            bad.append("entry-field:" + need)
    # 分桶键认 intentDelta/selLag 形（两候选
    # intent 末-1 与 sel 落定末-1 分桶可分）。
    key = fix.split("caret-marked-entry-")[1].split(
        ".info, entryText")[0] \
        if "caret-marked-entry-" in fix else ""
    if "intentDelta" not in key or "selLag" not in key:
        bad.append("entry-bucket-shape")
    # 异常必记不去重：无区间与越界形两处
    # warn 直记，entry 不得 trace 级。
    if fix.count("DiagLog.shared.log(.warn") < 1 \
            or "DiagLog.shared.log(\n                .warn, entryText" not in fix \
            or "no-marked-range" not in fix \
            or "anomaly=1" not in fix:
        bad.append("entry-anomaly-dedup")
    if ".trace" in fix:
        bad.append("entry-trace-level")
    # 校正机制未动锚：判据与写入单点照旧。
    if "intentLoc + intentLen == markedLen" not in cp \
            or "writeMarkedCaretEnd(target)" not in fix:
        bad.append("correction-mechanism-moved")
    rev = cf.split("func revealCaret(")[1].split(
        "func settleRevealCaret")[0]
    for need in ("svWin=", "adjTop=", "adjBottom=",
                 "band=", "targetH=", "maxOffset=",
                 "markedEnd=", "src=editor-caret"):
        if need not in rev:
            bad.append("reveal-field:" + need)
    # visible 与揭示两出口同带判别字段。
    if rev.count("+ revealDiag)") != 2:
        bad.append("reveal-diag-exits")
    # 判带逻辑锚（288 改判：静默须含下方 2 行；
    # 288 审计容差 0.5→2，带内恰容 3 行零
    # 容差致落点微差重试耗尽，锚随更新）。
    if "caretWin.minY >= bandTop - 2" not in rev \
            or "caretBottom + belowNeed" not in rev \
            or "<= belowBottom + 2" not in rev \
            or "sv.scrollRectToVisible(" not in rev:
        bad.append("reveal-band-moved")
    return bad
cp = code("MomentEditorCompose.swift")
cf = code("MomentEditorCaretFollow.swift")
problems = audit(cp, cf)
muts = [
    (cp.replace("EDIT caret marked-entry",
                "EDIT caret marked-x"), cf),
    (cp.replace("src=editor-compose",
                "src=editor-x"), cf),
    (cp.replace("DiagLog.shared.log(\n                .warn, entryText",
                "DiagLog.shared.logOnce(\"x\", .warn, entryText", 1), cf),
    (cp, cf.replace("maxOffset=", "maxOff=", 1)),
    (cp, cf.replace("+ revealDiag)", ")", 1)),
    (cp.replace("intentLoc + intentLen == markedLen",
                "true", 1), cf),
]
for mcp, mcf in muts:
    if not audit(mcp, mcf):
        problems.append("mutant-not-red")
print("412 " + ("OK" if not problems
                else "FAIL " + ";".join(problems)))
PYEOF
)
if [ "$ord412" = "412 OK" ]; then
  ok "412 287组字判别Diag在位（负对照变异红）"
else
  bad "412 287组字判别Diag锁未过：$ord412"
fi
