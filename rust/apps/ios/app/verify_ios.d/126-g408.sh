# verify_ios 分段 126：组 [408] 286 整替
# （横屏定位系统安全区+reveal单点、语法
# 骨架直打全项、完整骨架才触发样式含 ">"
# 单字负对照、超长组字 caret 区间形选区
# 整替、空段钳制不入组字输入面；287
# forge-divider 根治：双端列表标记后空格/
# 制表/行尾收紧 + 分隔线 commit 臂前置 +
# 行为格；MIXMAP-3 引用升格 bodyStart 新形
# + 缩进引用负对照）。
# 负对照：任一面回潮旧形态须红。
echo "[408] 286整替（负对照：回潮即红）"
ord408=$(python3 - <<'PYEOF'
import glob, re
WEB = "md-session.js"
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
def fn_slice(s, marker):
    i = s.find(marker)
    if i < 0:
        return ""
    j = s.find("{", i)
    if j < 0:
        return ""
    depth = 0
    for k in range(j, len(s)):
        if s[k] == "{":
            depth += 1
        elif s[k] == "}":
            depth -= 1
            if depth == 0:
                return s[i:k + 1]
    return s[i:]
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
    # 改判血统（2026-12-31 287W11+避让单账汇合）：
    # 胶囊停靠退 safeAreaInset（横屏落键盘后证伪），
    # 改认 MdBar 键盘帧底距+忽略底安全区；inset
    # 回潮即红。
    mdbar = t.get("MomentEditorMdBar.swift", "")
    if ".safeAreaInset(edge: .bottom" in ev \
            or "+ duoChrome.kbCapsuleGap)" not in mdbar \
            or ".ignoresSafeArea(.all, edges: .bottom)" \
            not in mdbar:
        bad.append("a-capsule-inset")
    if ".ignoresSafeArea(.keyboard" not in ev:
        bad.append("a-measure-fullscreen")
    cf = t.get("MomentEditorCaretFollow.swift", "")
    if "setContentOffset" not in cf \
            or "editorRevealMargins" not in cf:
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
    # C forge-divider：iOS mdListItem 收紧
    # （标记后空格/制表/行尾，过宽回潮即红）
    md = fn_slice(t.get("MomentEditorModelMd.swift", ""),
                  "static func mdListItem")
    if not md:
        bad.append("c-mdListItem-missing")
    if 'rest.first == "-" {' in md:
        bad.append("c-bullet-overwide")
    if 'rest.count == 1 || rest[1] == " "' not in md:
        bad.append("c-bullet-guard")
    if "d + 1 == rest.count" not in md:
        bad.append("c-ordered-guard")
    # 分隔线完整骨架 commit 臂恒在列表支前
    route = fn_slice(en, "func mdSkeletonEnterRoute")
    di = route.find('"divider-commit"')
    li = route.find("mdListItem")
    if '["---", "***", "___"].contains(t)' not in route:
        bad.append("c-divider-shape")
    if di < 0 or li < 0 or di > li:
        bad.append("c-divider-before-list")
    # Web mdItemOf 行为格：抽三式正则实跑
    # （任务/子弹/有序序），---/***/___ 非项
    # 靠上 divider-commit 臂提交、-x/1.x 不续、
    # - 甲续「- 」、-/- 空项 body 空走 drop、
    # 1. 甲续「2. 」。
    web = fn_slice(t.get(WEB, ""), "function mdItemOf")
    pats = re.findall(r"line\.match\(/(.+)/\)", web)
    if len(pats) != web.count("nextPrefix:"):
        bad.append("c-web-itemof-shape")
    else:
        try:
            rxs = [re.compile(p) for p in pats]
        except re.error:
            rxs = []
            bad.append("c-web-itemof-regex")
        def item_of(line):
            for idx, rx in enumerate(rxs):
                m = rx.match(line)
                if m:
                    if idx == 0:
                        return ("- [ ] ", m.group(1))
                    if idx == 1:
                        return ("- ", m.group(1) or "")
                    return (str(int(m.group(1)) + 1)
                            + ". ", m.group(2) or "")
            return None
        grid = [("---", None), ("***", None),
                ("___", None), ("-x", None),
                ("1.x", None),
                ("- 甲", ("- ", "甲")),
                ("-", ("- ", "")),
                ("- ", ("- ", "")),
                ("-\t甲", ("- ", "甲")),
                ("1. 甲", ("2. ", "甲")),
                ("1.", ("2. ", "")),
                ("1. ", ("2. ", "")),
                ("1.\t甲", ("2. ", "甲"))]
        for line, want in grid:
            if item_of(line) != want:
                bad.append("c-grid:" + repr(line))
    # D MIXMAP-3 引用升格正文首新形
    # old+lead+1+(空格?1:0)，缩进引用 lead
    # 入账（旧硬编码 +2 回潮即红）
    if "bodyStart: old + lead + 1" not in ho:
        bad.append("d-quote-bodystart")
    if "+ gtSpace" not in ho or "let gtSpace" not in ho:
        bad.append("d-quote-gtspace")
    # 组字 caret 区间形选区整替
    cp = t.get("MomentEditorCompose.swift", "")
    mct = fn_slice(cp, "static func markedCaretTarget")
    if "selLoc + selLen" not in mct \
            or "intentLoc + intentLen == markedLen" not in mct:
        bad.append("compose-range-sel")
    # 改判血统（2026-12-31 锁449）：折叠门负对照收窄至 markedCaretTarget 段内
    # ——growthLagTarget 合法折叠判据（selLen==0+区间内）同字面入文件，全文件
    # 子串误伤；区间形整替判据本体（markedCaretTarget 不认折叠门）不变。
    if "selLen == 0," in mct:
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
texts[WEB] = code(
    "../../web/src/editor/js/md-session.js")
problems = audit(texts)
muts = [
    ("MomentEditorMdBar.swift",
     "+ duoChrome.kbCapsuleGap)",
     "+ duoChrome.kbCapsuleGone)"),
    ("MomentEditorCaretFollow.swift",
     "setContentOffset", "scrollTo"),
    ("MomentEditorModelMdEnter.swift",
     'return line.hasPrefix("> ")',
     'return line.hasPrefix(">")'),
    ("MomentEditorCompose.swift",
     "selLoc + selLen\n                  <= markedStart + markedLen",
     "selLoc <= markedStart + markedLen"),
    ("MomentEditorCompose.swift",
     "func stripClampStyle",
     "func stripStyle"),
    ("MomentEditorRunMap.swift",
     "text.length == 0", "true"),
    # 过宽子弹回潮（--- 再被认项续行）
    ("MomentEditorModelMd.swift",
     'if rest.first == "-",\n'
     '           rest.count == 1 || rest[1] == " "\n'
     '            || rest[1] == "\\t" {',
     'if rest.first == "-" {'),
    ("MomentEditorModelMd.swift",
     "d + 1 == rest.count", "true"),
    ("MomentEditorModelMdEnter.swift",
     '"divider-commit"', '"kind-commit"'),
    (WEB, r"/^[ \t]*-(?:[ \t](.*))?$/",
     r"/^\s*-\s?(.*)$/"),
    # 缩进引用负对照：公式退回硬编码 +2
    ("MomentEditorModelMdHandoff.swift",
     "bodyStart: old + lead + 1\n"
     "                            + gtSpace",
     "bodyStart: old + 2"),
]
for f, a, b in muts:
    mut = dict(texts)
    if a not in mut[f]:
        problems.append("mutant-anchor-miss:" + f)
        continue
    mut[f] = mut[f].replace(a, b, 1)
    if not audit(mut):
        problems.append(
            "mutant-not-red:" + f + ":" + a[:24])
print("408 " + ("OK" if not problems
                else "FAIL " + ";".join(problems)))
PYEOF
)
if [ "$ord408" = "408 OK" ]; then
  ok "408 286整替五面+divider/MIXMAP-3在位（负对照变异红）"
else
  bad "408 286整替锁未过：$ord408"
fi
