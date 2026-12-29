# verify_ios 分段 123：组 [405] 双栏组字
# 同根三面（283 真机视频：左栏输入行不可
# 见/右栏整页跳滚/光标停末字左侧/面板右
# 缘裁切）。机制：成员解析认栏截断、冻结
# 高写侧宽守卫+冻结账带宽、提交拍先落布
# 局再重断言、面板宽公式上限+裁切。287
# 锁收紧：ensureLayout 认函数切片审计
# （writeMarkedCaretEnd/reassertCompose-
# Caret 各自切片内、恒在选区写前），双变
# 异各替对应函数首处——单删任一/移选区写
# 后须红（旧全文件存在性审计删一处仍绿）。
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
ENSURE = "lm.ensureLayout(for: lm.documentRange)"
LAYOUT_FNS = ("func reassertComposeCaret",)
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
    # 函数切片审计：两函数各自 ensureLayout
    # 在位且恒在首处选区写之前（先落布局再
    # 写选区，移写后/单删任一即红）
    for fn in LAYOUT_FNS:
        span = fn_span(cp, fn)
        if span is None:
            bad.append("layout-fn-missing:" + fn)
            continue
        sl = cp[span[0]:span[1]]
        ei = sl.find(ENSURE)
        si = sl.find("selectedTextRange =")
        if ei < 0:
            bad.append("reassert-no-layout:" + fn)
        elif si < 0 or ei > si:
            bad.append("layout-after-selwrite:" + fn)
    # 292 改判（血统：287 两函数同认
    # ensure）：组字期 writeMarkedCaretEnd
    # 零 ensure/零 selection 通知对（逐键
    # 全文档重排+IME 重断言音节选区盖回
    # 末位校正），提交拍 reassert 保留
    # ensure 在选区写前（上审计）。
    span = fn_span(cp, "func writeMarkedCaretEnd")
    if span is None:
        bad.append("write-fn-missing")
    else:
        sl = cp[span[0]:span[1]]
        if ENSURE in sl or "selectionWillChange" in sl:
            bad.append("marked-write-rewrite")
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
def mut_in_fn(fn, mode):
    # 双变异：只动对应函数切片首处
    # ensureLayout（删 / 移选区写后）
    mut = dict(texts)
    cp = mut["MomentEditorCompose.swift"]
    span = fn_span(cp, fn)
    if span is None or ENSURE not in cp[span[0]:span[1]]:
        problems.append("mutant-anchor-miss:" + fn)
        return None
    sl = cp[span[0]:span[1]]
    if mode == "delete":
        sl = sl.replace(ENSURE, "_ = lm", 1)
    else:
        sl = sl.replace(ENSURE, "_ = lm", 1)
        lines = sl.split("\n")
        for idx, ln in enumerate(lines):
            if "selectedTextRange =" in ln:
                lines.insert(
                    idx + 1,
                    "        " + ENSURE)
                break
        sl = "\n".join(lines)
    mut["MomentEditorCompose.swift"] = (
        cp[:span[0]] + sl + cp[span[1]:])
    return mut
muts = [
    ("members-full-doc", mut_replace(
        "MomentEditorRunLayout.swift",
        "for: scopeBlocks, editor: ed",
        "for: ed.blocks, editor: ed")),
    ("frozen-unguarded", mut_replace(
        "MomentEditorRunView.swift",
        "abs(w - tv.bounds.width) < 0.5", "true")),
    ("panel-width", mut_replace(
        "MomentEditorSlashEstimate.swift",
        "min(360, viewW - 24,", "min(360, max(viewW - 24,")),
]
for fn in LAYOUT_FNS:
    muts.append(("delete-ensure:" + fn,
                 mut_in_fn(fn, "delete")))
    muts.append(("move-ensure:" + fn,
                 mut_in_fn(fn, "move")))
muts.append(("marked-ensure-back", mut_replace(
    "MomentEditorCompose.swift",
    "selectedTextRange = range\n    }",
    ENSURE + "\n        selectedTextRange = range\n    }")))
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
