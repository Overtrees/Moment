# verify_ios 分段 122：组 [404] Swift 可选
# 类型后缀换行断裂禁（线L，CI 52264842024
# ios-simulator scenes-gate sim-build 红实证：
# MomentEditorScrollRestore.swift:290 参数
# 类型 `[Anchor]` 与可选后缀 `? = nil` 分行，
# Swift 后缀 `?` 须与类型同行，行首 `?` 被
# 解析为三元/新参数致 expected ',' separator
# 连锁 retry() 缺参）。同族全扫：全仓 Swift
# 行首 `?` 后接 =/)/, 仅此一处；行首三元
# `? 表达式` 与 `??` 合法不在禁列。负对照：
# 变异把后缀拆回下一行即红。同族续：SZ216
# 拆分残留孤儿属性（线N批八 94e63fea 拆
# HotZone 时 backlinksSection 本体留
# ViewContent、doc+@ViewBuilder 残留扩展尾
# 致 expected declaration，本地 typecheck
# 预检 b2872735 实证 errors=1）——属性行后
# 紧跟闭合括号即孤儿，变异回插即红。
echo "[404] 可选后缀同行（负对照：拆行回潮即红）"
ord404=$(python3 - <<'PYEOF'
import glob, re
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
# 行首可选后缀断裂：`?` 后紧跟 = / ) / ,
# （三元行首 `? expr`、`??` 不命中）。
split_opt = re.compile(r"^\s*\?\s*(=|\)|,)", re.M)
# 孤儿属性：属性独行后紧跟闭合括号（声明
# 本体被拆走残留），合法属性后必跟声明。
orphan_attr = re.compile(
    r"^\s*@\w+(\([^)]*\))?\s*\n\s*\}", re.M)
def audit(texts):
    bad = []
    for name, t in texts.items():
        if split_opt.search(t):
            bad.append("split-optional:" + name)
        if orphan_attr.search(t):
            bad.append("orphan-attr:" + name)
    sr = texts.get("MomentEditorScrollRestore.swift", "")
    if "[ScrollRestoreStore.Anchor]? = nil" not in sr:
        bad.append("retry-sig")
    if "retry()" not in sr or "retry(pending," not in sr:
        bad.append("retry-callers")
    return bad
texts = {p: code(p) for p in
         glob.glob("*.swift")}
problems = audit(texts)
# 负对照变异：后缀拆回下一行须被同一审计抓红。
mut = dict(texts)
mut["MomentEditorScrollRestore.swift"] = mut[
    "MomentEditorScrollRestore.swift"].replace(
    "[ScrollRestoreStore.Anchor]? = nil",
    "[ScrollRestoreStore.Anchor]\n                ? = nil")
if not audit(mut):
    problems.append("mutant-not-red")
mut2 = dict(texts)
hz = "MomentEditorHotZone.swift"
mut2[hz] = mut2[hz].replace(
    "}\n\nstruct EditorScrollSurfaceProbe",
    "    @ViewBuilder\n}\n\nstruct EditorScrollSurfaceProbe", 1)
if not audit(mut2):
    problems.append("mutant2-not-red")
print("404 " + ("OK" if not problems
                else "FAIL " + ";".join(problems)))
PYEOF
)
if [ "$ord404" = "404 OK" ]; then
  ok "404 可选后缀同行+retry签名/调用方在位（负对照变异红）"
else
  bad "404 可选后缀锁未过：$ord404"
fi
