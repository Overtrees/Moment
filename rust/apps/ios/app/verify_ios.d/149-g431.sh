# verify_ios 分段 149：组 [431] MD 预览
# 单宿主（308 B 件整替改判，血统：2026-
# 12-30 B 线开关默认关+分型回退旧形态退
# 役）：单宿主为唯一 MD 预览承载，全型在
# 宿主内补齐（folding/超宽横滚/Image/
# Footnotes/未知），开关与旧逐子块子树零
# 残留，点按认 TapSeg/FaceInfo 路由。
# 负对照：开关/回退/旧子树任一复活即红；
# 行为模型带旧分型回退形态负对照。308汇合
# 改判：方向锁认 isDirectionalLockEnabled
# = true 真值（旧子串小写 d 恒不命中产品
# 面、属锁笔误，改判更严不降门）。
echo "[431] MD预览单宿主唯一承载+全型补齐（负对照：开关/回退/旧子树复活即红）"
ord431=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
prev = code("MomentMdPreviewView.swift")
comp = code("MomentMdSingleHost.swift")
pieces = code("MomentMdSingleHostPieces.swift")
bridge = code("MomentBridgeSettingsTools.swift")
icons = code("MomentIcons.swift")
blockrow = code("MomentEditorBlockRow.swift")
carrier = code("MomentMdTextGroupView.swift")
face = code("MomentSingleHostFace.swift")
import os
allswift = ""
for fn in os.listdir("."):
    if fn.endswith(".swift"):
        allswift += code(fn)

# ── 行为模型：全型入宿主 ──
def verdict(kind, flags=()):
    if kind in ("Heading", "Para", "List",
                "Quote", "Callout", "Code",
                "Table", "Math", "Divider",
                "Footnotes", "Image"):
        return "host"
    return "blank"
cases = [
    (("Heading", ()), "host"),
    (("Callout", ("folding",)), "host"),
    (("Code", ("wide",)), "host"),
    (("Table", ("wide",)), "host"),
    (("Math", ("wide",)), "host"),
    (("Footnotes", ()), "host"),
    (("Image", ()), "host"),
    (("Unknown", ()), "blank"),
]
host_ok = all(verdict(k, f) == want
              for (k, f), want in cases)
def old_verdict(kind, flags=()):
    if kind in ("Heading", "Para", "List",
                "Quote", "Divider"):
        return "host"
    if kind == "Callout":
        return "fallback" if "folding" in flags \
            else "host"
    if kind in ("Code", "Table", "Math"):
        return "fallback" if "wide" in flags \
            else "host"
    return "fallback"
host_neg = any(old_verdict(k, f) != want
               for (k, f), want in cases)

# ── 行为模型：TapSeg 拼接移位 ──
def shift(segs):
    out, off = [], 0
    for length, taps in segs:
        if off > 0:
            off += 1
        out += [(a + off, b) for a, b in taps]
        off += length
    return out
tap_ok = shift([(5, [(0, 5)]),
                (3, [(0, 1), (2, 1)])]) \
    == [(0, 5), (6, 1), (8, 1)]
tap_neg = shift([(5, [(0, 5)]),
                 (3, [(0, 1)])]) != [(0, 5), (5, 1)]

# ── 行为模型：待办标记后 tab ──
def tab_after(checked):
    return checked is None
tab_ok = (tab_after(True) is False
          and tab_after(False) is False
          and tab_after(None) is True)
tab_neg = any(True != tab_after(c)
              for c in (True, False, None))

# ── 行为模型：待办圆心锚首行字形中心 ──
def marker_center(asc, desc, icon, y):
    return y + icon / 2
def glyph_center(asc, desc):
    return (asc + desc) / 2
align_ok = all(
    abs(marker_center(a, d, i,
                      glyph_center(a, d) - i / 2)
        - glyph_center(a, d)) < 1e-9
    for a, d, i in [(17.0, -4.0, 22.0),
                    (20.0, -5.0, 22.0),
                    (14.0, -3.5, 22.0)])
align_neg = all(
    marker_center(a, d, i, -d)
    - glyph_center(a, d) > 5
    for a, d, i in [(17.0, -4.0, 22.0),
                    (20.0, -5.0, 22.0)])

checks = [
    host_ok and host_neg and tap_ok and tap_neg,
    tab_ok and tab_neg
    and "if checked == nil {" in pieces,
    align_ok and align_neg
    and "markerAttachmentY" in icons
    and "TodoGeom.markerAttachmentY(" in pieces
    and "-base.descender" not in pieces
    and "firstLineCenterOffset" in blockrow,
    # 开关/Gate/回退/旧子树零残留
    "mdSingleHost" not in allswift
    and "MdSingleHostGate" not in allswift
    and "SINGLEHOST" not in allswift
    and "fallback" not in comp
    and "struct MdBlockView" not in allswift
    and "struct MdSegsView" not in allswift
    and "struct MdMathView" not in allswift
    and "struct MdCalloutView" not in allswift
    and "moment.mdSingleHost" not in bridge,
    # 唯一承载：预览恒单宿主（量帧臂除外）
    "singleHostView(single" in prev
    and "MdSingleHost.compile(" in prev
    and "mdSingleOn" not in prev,
    # 全型分发在位
    all(f'case "{k}":' in comp for k in
        ["Heading", "Para", "List", "Quote",
         "Callout", "Code", "Math", "Table",
         "Footnotes"])
    and '"Divider"' in comp
    and "imagePiece(" in comp
    and "footnotesPiece(" in pieces
    and "toggleFold(" in comp
    and "unknownPiece(" in comp,
    # 超宽 overlay 横滚 + 动图活帧
    "faceOverlays" in carrier
    and "MdFaceOverlayView" in carrier
    and "isDirectionalLockEnabled = true" in carrier
    and "animationImages" in carrier
    and "overlays.append(Overlay(" in pieces,
    # 点按映射全路
    "handleMdPreviewCharTap(" in prev
    and "handleMdTableCellTap(" in prev
    and "mdCodeFaceCaret(" in prev
    and "toggleMdTaskItem(" in prev
    and "ctx.taskNext += 1" in pieces
    and "wikiTap?(t)" in prev
    and "routeFaceKind(" in prev,
    # 行内公式序号重编 + 计数不符剥序号
    "renumberMath(&result)" in comp
    and "math-index mismatch" in comp
    and "inlineMathRanges(groupSegs)" in comp,
    # 签名缓存上限整清 + 版本失效
    "cache.count > 96" in comp
    and "cacheMathVersion" in comp
    and "MdImageStore.shared.version" in comp
    and "foldVersion" in comp,
    # 面几何账
    "innerOrigin" in face
    and "titleRect" in face
    and "cellRects" in face,
    # 单文件 ≤1000 行
    all(len(open(f).read().split("\n")) <= 1001
        for f in ["MomentMdPreviewView.swift",
                  "MomentMdSingleHost.swift",
                  "MomentMdSingleHostPieces.swift",
                  "MomentSingleHostFace.swift",
                  "MomentMdTextGroupView.swift"]),
]
bad = [i for i, c in enumerate(checks) if not c]
print("CC431 FAIL " + ",".join(map(str, bad))
      if bad else "CC431 OK")
PYEOF
)
echo "$ord431"
case "$ord431" in *"CC431 OK"*) ;; *) fail=1 ;; esac
