# verify_ios 分段 123：组 [405] 双栏组字
# 同根三面（283 真机视频：左栏输入行不可
# 见/右栏整页跳滚/光标停末字左侧/面板右
# 缘裁切）。机制：成员解析认栏截断、冻结
# 高写侧宽守卫+冻结账带宽、提交拍先落布
# 局再重断言、面板宽公式上限+裁切。287
# 改判血统（2026-12-31 整替）：冻结/重断言
# 审计整删，改守零冻结零写者+系统量测。
# 负对照：任一面回潮旧形态须红。
echo "[405] 双栏组字同根（负对照：回潮即红）"
ord405=$(python3 - <<'PYEOF'
import glob
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
def fn_span(s, marker):
    i = s.find(marker)
    if i < 0:
        return None
    j = s.find("{", i)
    if j < 0:
        return None
    depth = 0
    for k in range(j, len(s)):
        if s[k] == "{":
            depth += 1
        elif s[k] == "}":
            depth -= 1
            if depth == 0:
                return (i, k + 1)
    return (i, len(s))
def audit(t):
    bad = []
    rl = t.get("MomentEditorRunLayout.swift", "")
    if "scopeBlocks" not in rl or "columnsActive" not in rl:
        bad.append("members-not-column-scoped")
    if "for: ed.blocks, editor: ed" in rl:
        bad.append("members-full-doc")
    # 改判血统（2026-12-31 整替）：冻结写侧/
    # 重断言 ensure 审计整删，改守零冻结消费+
    # 零选区写者（回潮即红）。
    for f in ("MomentEditorRunView.swift",
              "MomentEditorText.swift"):
        s2 = t.get(f, "")
        if "frozenH" in s2 or "frozenW" in s2:
            bad.append("frozen-back:" + f)
        if "tv.sizeThatFits(CGSize(" not in s2:
            bad.append("system-size-missing:" + f)
    cp = t.get("MomentEditorCompose.swift", "")
    for gone in ("reassertComposeCaret",
                 "fixMarkedCaretEnd", "ComposeSession"):
        if gone in cp:
            bad.append("writer-back:" + gone)
    se = t.get("MomentEditorSlashEstimate.swift", "")
    if "min(360, viewW - 24," not in se:
        bad.append("panel-width-formula")
    mn = t.get("MomentEditorMenus.swift", "")
    if ".frame(width: panelW)\n            .clipped()" not in mn:
        bad.append("panel-not-clipped")
    return bad
texts = {p: code(p) for p in glob.glob("*.swift")}
problems = audit(texts)
def mut_replace(f, a, b):
    mut = dict(texts)
    if a not in mut[f]:
        problems.append("mutant-anchor-miss:" + f)
        return None
    mut[f] = mut[f].replace(a, b, 1)
    return mut
muts = [
    ("members-full-doc", mut_replace(
        "MomentEditorRunLayout.swift",
        "for: scopeBlocks, editor: ed",
        "for: ed.blocks, editor: ed")),
    ("frozen-back", mut_replace(
        "MomentEditorRunView.swift",
        "tv.sizeThatFits(CGSize(",
        "frozenH + tv.sizeThatFits(CGSize(")),
    ("writer-back", mut_replace(
        "MomentEditorCompose.swift",
        "func stripMarkedClampStyle",
        "func fixMarkedCaretEnd")),
    ("panel-width", mut_replace(
        "MomentEditorSlashEstimate.swift",
        "min(360, viewW - 24,", "min(360, max(viewW - 24,")),
]
for label, mut in muts:
    if mut is not None and not audit(mut):
        problems.append("mutant-not-red:" + label)
print("405 " + ("OK" if not problems
                else "FAIL " + ";".join(problems)))
PYEOF
)
if [ "$ord405" = "405 OK" ]; then
  ok "405 双栏组字同根四面在位（负对照变异红）"
else
  bad "405 双栏组字锁未过：$ord405"
fi
