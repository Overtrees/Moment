# verify_ios 分段 123：组 [405] 双栏组字
# 同根三面（283 真机视频：左栏输入行不可
# 见/右栏整页跳滚/光标停末字左侧/面板右
# 缘裁切）。机制：成员解析认栏截断、冻结
# 高写侧宽守卫+冻结账带宽、提交拍先落布
# 局再重断言、面板宽公式上限+裁切。负对
# 照：任一面回潮旧形态须红。
echo "[405] 双栏组字同根（负对照：回潮即红）"
ord405=$(python3 - <<'PYEOF'
import glob
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
def audit(t):
    bad = []
    rl = t.get("MomentEditorRunLayout.swift", "")
    if "scopeBlocks" not in rl or "columnsActive" not in rl:
        bad.append("members-not-column-scoped")
    if "for: ed.blocks, editor: ed" in rl:
        bad.append("members-full-doc")
    for f in ("MomentEditorRunView.swift",
              "MomentEditorText.swift"):
        s = t.get(f, "")
        if "abs(w - tv.bounds.width) < 0.5" not in s:
            bad.append("frozen-write-unguarded:" + f)
        if "frozenW = w" not in s:
            bad.append("frozenW-missing:" + f)
    cp = t.get("MomentEditorCompose.swift", "")
    if "var frozenW" not in cp:
        bad.append("frozenW-field")
    if "ensureLayout(for: lm.documentRange)" not in cp:
        bad.append("reassert-no-layout")
    se = t.get("MomentEditorSlashEstimate.swift", "")
    if "min(360, viewW - 24," not in se:
        bad.append("panel-width-formula")
    mn = t.get("MomentEditorMenus.swift", "")
    if ".frame(width: panelW)\n            .clipped()" not in mn:
        bad.append("panel-not-clipped")
    return bad
texts = {p: code(p) for p in glob.glob("*.swift")}
problems = audit(texts)
muts = [
    ("MomentEditorRunLayout.swift",
     "for: scopeBlocks, editor: ed",
     "for: ed.blocks, editor: ed"),
    ("MomentEditorRunView.swift",
     "abs(w - tv.bounds.width) < 0.5", "true"),
    ("MomentEditorCompose.swift",
     "lm.ensureLayout(for: lm.documentRange)", "_ = lm"),
    ("MomentEditorSlashEstimate.swift",
     "min(360, viewW - 24,", "min(360, max(viewW - 24,"),
]
for f, a, b in muts:
    mut = dict(texts)
    mut[f] = mut[f].replace(a, b, 1)
    if not audit(mut):
        problems.append("mutant-not-red:" + f)
print("405 " + ("OK" if not problems
                else "FAIL " + ";".join(problems)))
PYEOF
)
if [ "$ord405" = "405 OK" ]; then
  ok "405 双栏组字同根四面在位（负对照变异红）"
else
  bad "405 双栏组字锁未过：$ord405"
fi
