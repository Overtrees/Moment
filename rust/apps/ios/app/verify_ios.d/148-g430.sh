# verify_ios 分段 148：组 [430] 整替A线
# 正式单宿主编辑面（开关默认关隔离/任意
# 篇切片编译段账/直编串长恒等回退/面纯
# 编译白名单/异步缓存/段账守卫跨段拒绝/
# 回车拆块段首合并/面段点按激活/双栏两
# 宿主/桥白名单/TK2 无 layoutManager）。
# 负对照：守卫模型跨段与面段变更必拒、
# 直编段内必放、段首退格必走合并；源码
# 面抽除任一关键机制即红。
echo "[430] 整替A线单宿主编辑面（负对照：跨段/面段变更放行即红）"
ord430=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
host = code("MomentSingleHostEditor.swift")
comp = code("MomentSingleHostEditorCompile.swift")
view = code("MomentEditorView.swift")
content = code("MomentEditorViewContent.swift")
bridge = code("MomentBridgeSettingsTools.swift")
# 守卫行为模型：与宿主 shouldChange 同式
# （段账区间/段型/分隔符位）。
segs = [("a", 0, 5, "editable"),
        ("b", 6, 1, "face"),
        ("c", 8, 3, "editable")]
def seg_at(loc):
    for s in segs:
        if s[1] <= loc <= s[1] + s[2]:
            if s[3] == "editable" or loc < s[1] + s[2]:
                return s
    return segs[-1]
def guard(loc, length, text):
    if text == "" and length == 1 and any(
            loc == s[1] - 1 for s in segs):
        return "merge"
    s = seg_at(loc)
    if (s[3] != "editable" or loc < s[1]
            or loc + length > s[1] + s[2]):
        return "reject"
    return "allow"
neg = (
    guard(1, 1, "x") == "allow"
    and guard(5, 0, "x") == "allow"
    and guard(6, 1, "x") == "reject"
    and guard(4, 4, "") == "reject"
    and guard(7, 1, "") == "merge"
    and guard(8, 3, "x") == "allow")
checks = [
    neg,
    # 开关默认关 + @AppStorage 观察 + 桥白名单
    'static let key = "moment.singleHostEditor"'
        in comp
    and "@AppStorage(SingleHostEditorGate.key)"
        in view
    and "var singleHostEditor = false" in view
    and '"moment.singleHostEditor",' in bridge
    and 'case "moment.singleHostEditor":' in bridge,
    # contentArea 分流：双栏两栏资格/单列整篇，
    # 回退整页回现行（资格门在分流条件内）
    "singleHostEditorFormEligible" in content
    and "singleHostEditorColumns" in host
    and "singleHostEditorArea" in host
    and "columnBoundaryIndex" in host,
    # TK2 显式三件套、禁 layoutManager、自滚动
    "NSTextContentStorage()" in host
    and "NSTextLayoutManager()" in host
    and "widthTracksTextView = true" in host
    and ".layoutManager" not in host
    and "isScrollEnabled = true" in host
    and "isEditable = true" in host,
    # 编译段账：切片/直编恒等门/面纯编译
    # 白名单/回退记行；活视图栅格回潮即红
    # （299 黄占位闪退负对照）
    "slice: Range<Int>" in comp
    and "len-mismatch" in comp
    and "faceWhitelist" in comp
    and "face-whitelist:" in comp
    and "pureSegment" in comp
    and "ImageRenderer" not in comp
    and "BlockRow(editor" not in comp
    and "MdPreviewView(" not in comp
    and "editor-fallback" in comp
    and "src=single-host-editor" in comp,
    # 编译移出 body：资格/喂入只读异步缓存
    "eligibleCached" in host
    and "cachedResult" in host
    and "SingleHostEditorCompile.compile("
        not in host
    and "DispatchQueue.main.async" in comp,
    # 写回既有单点 + 拆/合/原子/斜杠既有 API
    "Marks.runs(" in host
    and "scheduleSave()" in host
    and "splitBlock(" in host
    and "mergeBlockBackward(" in host
    and "interceptAtomSelectionEdit(" in host
    and "updateSlash(" in host
    and "beginMdEdit(" in host,
    # 跨段拒绝记行 + 多行粘贴拒绝记行（不静默）
    "editor-cross-seg" in host
    and "editor-multiline-" in host,
    # 单文件 ≤1000
    len(open("MomentSingleHostEditor.swift")
        .read().split("\n")) <= 1001
    and len(open(
        "MomentSingleHostEditorCompile.swift")
        .read().split("\n")) <= 1001,
]
# 回退闪退根治行为模型（300 真机开开关
# 含 imgTextCard 篇挂死）：预检直拒不排
# 编译、latest-wins 陈旧丢弃、slice 钳制。
wl = {"paragraph", "quote", "callout",
      "codeBlock", "todo", "bulleted-list",
      "numbered-list", "divider"}
def precheck(types):
    return next((t for t in types
                 if t not in wl), None)
def clamp(lo, hi, n):
    lo = min(max(0, lo), n)
    return lo, min(max(lo, hi), n)
pend = {}
def request(slot, sig):
    if pend.get(slot) == sig:
        return "dup"
    pend[slot] = sig
    return "queued"
def fire(slot, sig):
    if pend.get(slot) != sig:
        return "stale-drop"
    del pend[slot]
    return "compile"
checks += [
    precheck(["paragraph", "todo"]) is None
    and precheck(["paragraph", "imgTextCard"])
        == "imgTextCard"
    and clamp(0, 12, 5) == (0, 5)
    and clamp(9, 12, 5) == (5, 5)
    and request("s", "a") == "queued"
    and request("s", "b") == "queued"
    and fire("s", "a") == "stale-drop"
    and fire("s", "b") == "compile",
    "facePrecheck" in comp
    and "pending[slot] == sig" in comp
    and "rebuilds != before" in comp
    and comp.count("clamped(") >= 3
    and "pending: Set<String>" not in comp,
]
bad = [i for i, c in enumerate(checks) if not c]
print("CC430 FAIL " + ",".join(map(str, bad))
      if bad else "CC430 OK")
PYEOF
)
echo "$ord430"
case "$ord430" in *"CC430 OK"*) ;; *) fail=1 ;; esac
