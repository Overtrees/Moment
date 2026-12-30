# verify_ios 分段 141：组 [423] 波0 单宿主
# 判别原型（方案 §10）：双键默认关、资格
# 三重+整篇回退、TK2 显式构造、逐型分发
# 齐、ABBA 序、表面重捕获、会话行字段。
# 2026-12-30 改判（295 真机判读红）：folding
# callout 按面降级入附件不再整篇回退，驱动
# 回退臂认回退宿主滚动面不 abort。
# 负对照：触 .layoutManager 即红、原型面
# 混入 LazyVStack/ScrollView 即红、资格
# 放宽非种子即红、folding 整篇回退旧形态
# 即红、驱动原型臂只认原型面即红；行为模
# 型带旧形态对照。
echo "[423] 单宿主判别原型双键默认关+资格整篇回退+TK2显式+ABBA（负对照：layoutManager/Lazy混入/非种子放宽即红）"
ord423=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
proto = code("MomentSingleHostProto.swift")
compile_ = code("MomentSingleHostCompile.swift")
face = code("MomentSingleHostFace.swift")
arm = code("MomentScrollArm.swift")
eview = code("MomentEditorView.swift")
vctx = code("MomentEditorViewContent.swift")
settings = code("MomentBridgeSettingsTools.swift")

# ── 行为模型：资格三重 ──
def eligible(on, seed, wide, fallback):
    return on and seed in ("mix", "studio") \
        and not wide and fallback is None
elig_ok = eligible(True, "mix", False, None) \
    and eligible(True, "studio", False, None) \
    and not eligible(False, "mix", False, None) \
    and not eligible(True, "other", False, None) \
    and not eligible(True, "guide", False, None) \
    and not eligible(True, "mix", True, None) \
    and not eligible(True, "mix", False,
                     "table-wide")
# 负对照：放宽非种子必异。
elig_neg = eligible(True, "other", False, None) \
    is False

# ── 行为模型：folding callout 面降级 ──
# 默认开合认 MdCalloutView 初值：无符展开、
# "+" 展开含正文、"-" 收起只标题；三态皆
# 入附件不整篇回退（旧门 folding 非空即
# fallback=callout-folding 为负对照形态）。
def callout_face(folding):
    return {"in_face": True,
            "body": folding != "-",
            "chevron": folding is not None}
fold_ok = callout_face(None) == {
        "in_face": True, "body": True,
        "chevron": False} \
    and callout_face("+") == {
        "in_face": True, "body": True,
        "chevron": True} \
    and callout_face("-") == {
        "in_face": True, "body": False,
        "chevron": True}
def old_folding_gate(folding):
    return "callout-folding" \
        if folding is not None else None
fold_neg = old_folding_gate("-") is not None \
    and callout_face("-")["in_face"]

# ── 行为模型：驱动回退宿主捕获 ──
# 原型臂：原型面在席认原型面，回退无原型
# 面认回退宿主面，两面皆缺才无面（有界
# abort）；旧形只认原型面回退必无面。
def capture(proto_arm, proto_sv, host_sv):
    if proto_arm and proto_sv:
        return "proto"
    return "host" if host_sv else None
cap_ok = capture(True, True, True) == "proto" \
    and capture(True, False, True) == "host" \
    and capture(False, False, True) == "host" \
    and capture(True, False, False) is None
def old_capture(proto_arm, proto_sv, host_sv):
    if proto_arm:
        return "proto" if proto_sv else None
    return "host" if host_sv else None
cap_neg = old_capture(True, False, True) is None \
    and capture(True, False, True) == "host"

# ── 行为模型：ABBA 序 ──
def abba(cycles):
    return [False, True, True, False] * cycles
abba_ok = abba(3) == [False, True, True, False,
                      False, True, True, False,
                      False, True, True, False] \
    and len(abba(3)) == len(abba(1)) * 3 \
    and abba(3).count(True) * 2 == len(abba(3))
# 冷热：首现行/首原型 cold，余 warm。
def colds(seq):
    seen = set(); out = []
    for x in seq:
        out.append(x not in seen); seen.add(x)
    return out
cold_ok = colds(abba(3))[:4] == \
    [True, True, False, False] \
    and sum(colds(abba(3))) == 2

# ── 负对照检测器 ──
def tk1_detector(src):
    # 触 tv.layoutManager 即回退 TK1。
    return ".layoutManager" not in src
def lazy_detector(src):
    return "LazyVStack" not in src \
        and "ScrollView(" not in src \
        and "ScrollViewReader" not in src
tk1_ok = tk1_detector(proto)
tk1_neg = not tk1_detector(
    proto + "\n_ = tv.layoutManager")
lazy_ok = lazy_detector(proto) \
    and lazy_detector(compile_)
lazy_neg = not lazy_detector(
    proto + "\nLazyVStack { }")

checks = [
    elig_ok and elig_neg and abba_ok and cold_ok
    and fold_ok and fold_neg
    and cap_ok and cap_neg,
    tk1_ok and tk1_neg and lazy_ok and lazy_neg,
    # 双键默认关：键单源+@AppStorage 默认
    # false+桥白名单/分支/错误串
    '"moment.singleHostProto"' in proto
    and '"moment.singleHostMeasure"' in proto
    and "@AppStorage(SingleHostGate.protoKey)"
        in eview
    and "var singleHostProto = false" in eview
    and "var singleHostMeasure = false" in eview
    and '"moment.singleHostProto",' in settings
    and '"moment.singleHostMeasure",' in settings
    and 'case "moment.singleHostProto":'
        in settings
    and 'case "moment.singleHostMeasure":'
        in settings
    and "moment.singleHostMeasure, " in settings,  # 2026-12-29 波0去玻璃改判：错误串尾随 contentGlassOff 键
    # 资格三重+整篇回退入口：contentArea
    # 顶部分支认 singleHostEligible，编译
    # 回退非 nil 不入面
    "singleHostEligible" in vctx
    and "singleHostArea" in vctx
    and "seedEligible" in proto
    and '"mix"' in proto and '"studio"' in proto
    and "!ui.wide" in proto
    and "result.fallback == nil" in proto,
    # TK2 显式构造三件套+只读+自滚动+
    # 不预跑 ensureLayout 全文
    "NSTextContentStorage()" in proto
    and "NSTextLayoutManager()" in proto
    and "NSTextContainer(" in proto
    and "widthTracksTextView = true" in proto
    and "addTextLayoutManager" in proto
    and "textContainer: coord.container" in proto
    and "isEditable = false" in proto
    and "isSelectable = false" in proto
    and "ensureLayout" not in proto,
    # 几何：contentInset 顶+7/底、滚动喂
    # updateScrollY、表面登记 noteSurface
    "editorTopPadNow + 7" in proto
    and "editorBottomPad(dual: false)" in proto
    and "updateScrollY(y)" in proto
    and "func noteSurface" in proto
    and 'scrollViewByKey["single"]' in proto,
    # 逐型分发齐：Heading/Para/List 原生、
    # Quote/Callout/Code/Table/Math/
    # Divider 面、Footnotes/未知回退
    all(f'case "{k}":' in compile_ for k in (
        "Heading", "Para", "List", "Quote",
        "Callout", "Code", "Math", "Table",
        "Footnotes"))
    and '"Divider"' in compile_
    and "MdRender.attributed" in compile_
    and "InlineDerive.buildBlock" in compile_
    and "TodoGeom.textStart" in compile_
    and "headIndent" in compile_,
    # 回退枚举齐：自然宽/Image/Footnotes/
    # 未知/非 paragraph 整篇回退 + Diag
    # SINGLEHOST fallback 带 src；folding
    # 面降级（整篇回退旧门零残留、默认开合
    # 认 folding != "-"、foldingN 入账、
    # 面 chevron 双向字形）
    all(r in compile_ for r in (
        "code-wide",
        "table-wide", "math-wide", '"image"',
        '"footnotes"', "unknown:",
        "non-paragraph:"))
    and "callout-folding" not in compile_
    and 'folding == "-"' in compile_
    and "foldingN += 1" in compile_
    and "folding: folding" in compile_
    and "Icons.chevronDown" in face
    and "Icons.chevronUp" in face
    and "SINGLEHOST fallback reason=" in compile_
    and "src=single-host-proto" in compile_,
    # math pending 占位 28 记账不回退+
    # 签名缓存+rebuilds
    "mathPending += 1" in compile_
    and "width: 28, height: 28" in face
    and "cachedSig" in compile_
    and "rebuilds += 1" in compile_,
    # 面令牌：mdFace 内距/半径/callout 底
    # padV 入面高（61ca9244 口径）
    "T.mdFaceRadius" in face
    and "T.mdFaceQuotePadV" in face
    and "T.mdFaceQuoteTextX" in face
    and "T.mdFaceCalloutBgUI" in face
    and "padV * 2 + headH" in face
    and "T.mdTableCellPadH" in face,
    # ABBA 驱动：队列序+自动翻键+臂0 窗口
    # 化生产默认+落定 1.8+归一顶 startY
    "[false, true, true, false]" in arm
    and "setProto(currentProto)" in arm
    and "ScrollLazyGate.set(false)" in arm
    and "singleHostMode" in arm
    and "adjustedContentInset" in arm,
    # 表面逐会话重捕获：pending 登记+登记
    # 表认原型面、回退认回退宿主（重捕获
    # 单点落定/tick 同认）、编译账登记单点
    # 资格判当拍入账、跑完/abort 关 proto
    "noteSurface(host: host)" in arm
    and "pendingSurface" in arm
    and "SingleHostRegistry.shared" in arm
    and "func recaptureSurface()" in arm
    and arm.count("recaptureSurface()") >= 3
    and "HostScroll.view(from: pendingHost)" in arm
    and "func noteCompile(" in proto
    and proto.count("noteCompile(result)") >= 2
    and '"fallback"' in proto
    and arm.count("setProto(false)") >= 2,
    # 会话行字段齐+churnGate=na-proto+
    # entryBlockMs 同报
    all(f in arm for f in (
        "proto=", "hostKind=", "tk2=",
        "viewportLen=", "contentH=", "faceN=",
        "attrLen=", "mathPending=", "foldingN=",
        "rebuilds=",
        "fallback=", "na-proto",
        "entryBlockMs=")),
    # 单文件行数 ≤1000（新三文件+改动面）
    all(len(open(p).read().split("\n")) <= 1001
        for p in (
            "MomentSingleHostProto.swift",
            "MomentSingleHostCompile.swift",
            "MomentSingleHostFace.swift",
            "MomentEditorView.swift",
            "MomentEditorViewContent.swift",
            "MomentScrollArm.swift")),
]
bad = [i for i, c in enumerate(checks) if not c]
print("CC423 FAIL " + ",".join(map(str, bad))
      if bad else "CC423 OK")
PYEOF
)
echo "$ord423"
case "$ord423" in *"CC423 OK"*) ;; *) fail=1 ;; esac
