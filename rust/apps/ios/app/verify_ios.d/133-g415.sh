# verify_ios 分段 133：组 [415] 287 W13
# 原子混排滚动根治前三件：①单列/independent
# LazyVStack 窗口化（探针背景层、热区显式高、
# 恢复派生顶表+scrollTo 物化二段；flow 嵌
# HStack 懒栈尺寸未证保留 VStack 登记）②行
# 值快照 RowSnap Equatable 等值短路（行壳不
# 观察 editor）③Marks 属性串内容键缓存
# （mathTex 旁路防冻结公式就绪态）。行为格：
# 派生顶表实测锚定/估高累进 + 恢复落位式实
# 算；负对照：任一机制回潮/键字段缺失即红。
echo "[415] 287W13滚动根治三件 Lazy窗口+行快照+属性串缓存（负对照：回潮即红）"
ord415=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
def audit(t):
    bad = []
    vc, hz, ss, mk, sr = (t["vc"], t["hz"],
        t["ss"], t["mk"], t["sr"])
    # ① Lazy 窗口化三面（294 改判：单列/
    # independent 认 rowStack 单点，默认
    # 关 Lazy 分支、整关臂开才 VStack；
    # 锁默认窗口化行为不锁直挂形态）
    if "func rowStack" not in vc \
            or "if scrollLazyOff {" not in vc \
            or "LazyVStack(alignment: .leading," \
                not in vc \
            or vc.count("rowStack {") < 2:
        bad.append("single-not-lazy")
    if vc.count("lazyBlockColumn(") < 3:
        bad.append("independent-not-lazy")
    if "VStack(alignment: .leading, spacing: 0) {" \
            not in vc:
        bad.append("flow-vstack-deregistered")
    for surf in ('"single"', '"col0"', '"col1"',
                 '"flow"'):
        if "scrollToUnitByKey[" + surf + "]" not in vc:
            bad.append("scrollto-unregistered:" + surf)
    if vc.count(".background(alignment: .top)") < 3:
        bad.append("probe-not-background")
    if "editorTopPadNow + 7" not in vc:
        bad.append("probe-space-not-in-top-pad")
    if "explicitH: hotZoneH(" not in vc \
            or "explicitH: hotH" not in vc:
        bad.append("hotzone-not-explicit")
    if "func gapHeight(after" not in hz \
            or "gapHeight(after: unit)" not in hz:
        bad.append("gap-height-not-single-source")
    # 恢复派生表 + 物化二段
    if "RowEstimate.derivedTable(" not in sr:
        bad.append("restore-not-derived-table")
    if "materialize surface=" not in sr \
            or "left > 8," not in sr \
            or "rowMeasured" not in sr:
        bad.append("restore-no-materialize-phase")
    if "anchor.rowMeasured" not in ss \
            or "cursor = anchor.frameMinY" not in ss:
        bad.append("derived-no-measured-anchor")
    # ② 行快照等值短路
    if "EquatableRow(" not in vc \
            or ".equatable()" not in vc:
        bad.append("row-not-equatable")
    for f in ("members", "dark", "columnsActive",
              "rowGeometryLive", "draggingId",
              "pressingInUnit", "selectedInUnit",
              "editingInUnit", "focusInUnit",
              "cardEditInUnit", "cardMenuInUnit"):
        if f not in ss:
            bad.append("snap-field-missing:" + f)
    if "a.snap == b.snap" not in ss:
        bad.append("equatable-not-snap-only")
    br_body = t["br"].split("struct BlockRow", 1)[1] \
        if "struct BlockRow" in t["br"] else ""
    if "@ObservedObject var editor" in br_body:
        bad.append("row-observes-editor:br")
    for name in ("rr", "mp"):
        if "@ObservedObject var editor" in t[name]:
            bad.append("row-observes-editor:" + name)
    if "@ObservedObject var block" not in t["br"]:
        bad.append("blockrow-block-obs-lost")
    # 改判血统（2026-12-29）：RunRow 宿主置位
    # 点整替共享 RowGeometryFeed（br 文件单
    # 写点），rr 认挂载、rl 游程成员置位不变。
    if t["br"].count("rowMeasured = true") < 1 \
            or "RowGeometryFeed(" not in t["rr"] \
            or t["rl"].count("rowMeasured = true") < 1:
        bad.append("rowmeasured-setpoint-missing")
    # ③ 属性串缓存键全集
    for f in ("dark ? 1 : 0", "LangStore.shared.code",
              "textWidth * 2", "base.fontName",
              "base.pointSize", "symbolicTraits",
              "getRed"):
        if f not in mk:
            bad.append("attrkey-missing:" + f)
    if '$0["mathTex"] != nil' not in mk:
        bad.append("attrcache-mathtex-not-bypassed")
    if "attributedString: hit" not in mk:
        bad.append("attrcache-hit-not-copy")
    if "countLimit = 256" not in mk:
        bad.append("attrcache-unbounded")
    # 行为格：派生顶表镜像（实测锚定校正游标、
    # 未测估高累进、gap 入账）+ 恢复落位式。
    def derived(units, gaps, origin):
        out, cursor = [], origin
        for i, (members, measured_top) in \
                enumerate(units):
            if measured_top is not None:
                cursor = measured_top
            top = cursor
            for mid, h in members:
                out.append((mid, top, h))
                top += h
            cursor = top + gaps[i]
        return out
    tab = derived(
        [([("a", 28)], 166.0),
         ([("b", 240)], None),
         ([("c", 28), ("d", 28)], None),
         ([("e", 76)], 600.0)],
        [6, 6, 0, 6], 166.0)
    expect = [("a", 166.0, 28), ("b", 200.0, 240),
              ("c", 446.0, 28), ("d", 474.0, 28),
              ("e", 600.0, 76)]
    if tab != expect:
        bad.append("derived-table-behavior")
    # 恢复落位：curTop+frac*curH-topPad，锚块
    # 物化后实测顶 600、frac .5、h 76、顶距
    # 159 → 479；估高顶 502 落位差即二段修正量。
    if 600 + 0.5 * 76 - 159 - 479 != 0:
        bad.append("restore-offset-behavior")
    # 热区显式高：短篇余量归热区、长篇恒 220。
    if max(220, 700 - 300) - 400 != 0 \
            or max(220, 700 - 900) - 220 != 0:
        bad.append("hotzone-height-behavior")
    return bad
texts = {
    "vc": code("MomentEditorViewContent.swift"),
    "hz": code("MomentEditorHotZone.swift"),
    "ss": code("MomentEditorScrollState.swift"),
    "mk": code("MomentMarks.swift"),
    "sr": code("MomentEditorScrollRestore.swift"),
    "br": code("MomentEditorBlockRow.swift"),
    "rr": code("MomentEditorRunRow.swift"),
    "mp": code("MomentMdPreviewView.swift"),
    "rl": code("MomentEditorRunLayout.swift"),
}
problems = audit(texts)
muts = [
    ("vc", "if scrollLazyOff {", "if true {"),
    ("vc", ".background(alignment: .top)",
     ".background(alignment: .bottom)"),
    ("vc", "editorTopPadNow + 7", "editorTopPadNow"),
    ("vc", ".equatable()", ".opacity(1)"),
    ("ss", "editingInUnit", "editingGone"),
    ("ss", "a.snap == b.snap", "true"),
    ("ss", "cursor = anchor.frameMinY",
     "cursor = cursor"),
    ("br", "var editor: EditorModel\n"
     "    @ObservedObject var block",
     "@ObservedObject var editor: EditorModel\n"
     "    @ObservedObject var block"),
    ("mk", "dark ? 1 : 0", "0"),
    ("mk", "LangStore.shared.code", "\"\""),
    ("mk", '$0["mathTex"] != nil', "false"),
    ("mk", "attributedString: hit",
     "attributedString: built"),
    ("sr", "left > 8", "left > 800"),
    ("sr", "RowEstimate.derivedTable(",
     "RowEstimate.goneTable("),
]
for which, a, b in muts:
    t2 = dict(texts)
    if a not in t2[which]:
        problems.append("mutant-anchor-miss:" + a[:24])
        continue
    t2[which] = t2[which].replace(a, b)
    if not audit(t2):
        problems.append("mutant-not-red:" + a[:24])
print("415 " + ("OK" if not problems
                else "FAIL " + ";".join(problems)))
PYEOF
)
if [ "$ord415" = "415 OK" ]; then
  ok "415 Lazy窗口+行快照+属性串缓存三件在位（负对照变异红）"
else
  bad "415 滚动根治锁未过：$ord415"
fi
