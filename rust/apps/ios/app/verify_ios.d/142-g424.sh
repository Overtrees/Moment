# verify_ios 分段 142：组 [424] 波0 内容层
# 去玻璃开关（方案 §13）：单键默认关=现行
# 逐字不变、面分类 content/control 单点、
# 开态 content 实色+MD 面令牌预合成 α=1、
# 导航/浮层两态不变、导出恒 Raw、会话行
# contentGlass 字段。三条主锁带负对照：
# 关态现实色支即红、开态 content 触
# Material/glassEffect 即红、导航分类随
# 开关分叉即红。锁行为不锁色值字面
# （预合成认公式模型、Raw 值只认在位）。
echo "[424] 内容层去玻璃开关默认关+分类单点+开态实色预合成+导航不变（负对照：关态实色/开态玻璃可达/导航分叉即红）"
ord424=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
glass = code("MomentGlass.swift")
tokens = code("MomentMdFaceTokens.swift")
face = code("MomentMdFace.swift")
settings = code("MomentBridgeSettingsTools.swift")
arm = code("MomentScrollArm.swift")
styles = code("MomentExportStyles.swift")
pdfmedia = code("MomentExportPdfDrawMedia.swift")
pdfdraw = code("MomentExportPdfDraw.swift")
compile_ = code("MomentSingleHostCompile.swift")
a5 = [code(p) for p in (
    "MomentMdFace.swift",
    "MomentEditorBlockRow.swift",
    "MomentMdBlockViews.swift",
    "MomentBlockViews.swift",
    "MomentCardBlockView.swift")]
nav = [code(p) for p in (
    "MomentEditorHeader.swift",
    "MomentEditorHeaderCapsule.swift",
    "MomentEditorMdBar.swift",
    "MomentHomeHeader.swift")]

# ── 行为模型：分类×开关 → 面形态 ──
def face_form(kind, off, legacy):
    # 开且 content 整替实色；余认旧渲染档。
    return "solid" if (off and kind == "content") \
        else legacy
forms_ok = \
    face_form("content", False, "composite") \
        == "composite" \
    and face_form("content", False, "system") \
        == "system" \
    and face_form("content", True, "composite") \
        == "solid" \
    and face_form("content", True, "system") \
        == "solid" \
    and face_form("control", False, "system") \
        == "system" \
    and face_form("control", True, "system") \
        == "system" \
    and face_form("control", True, "composite") \
        == "composite"
# 负对照：关态现实色/导航随开关变必异。
forms_neg = face_form("content", False,
                      "composite") != "solid" \
    and face_form("control", True, "system") \
        == face_form("control", False, "system")

# ── 行为模型：面令牌预合成 α·F+(1−α)·根底 ──
def blend(fg, alpha, root):
    return tuple(alpha * f + (1 - alpha) * b
                 for f, b in zip(fg, root)) + (1.0,)
# 浅/深根底成对（T.bg 两档），任一 α 面
# 令牌开态 α 恒 1、通道恒在 [0,1]。
blend_ok = all(
    blend((1, 1, 1), a, root)[3] == 1.0
    and all(0 <= c <= 1
            for c in blend((0.2, 0.5, 0.9), a,
                           root)[:3])
    for a in (0.03, 0.10, 0.45, 0.84, 0.92)
    for root in ((0.855, 0.890, 0.941),
                 (0.0, 0.0, 0.0)))
# 关态令牌恒 Raw（α 原样保留不预合成）。
def token_alpha(off, raw_alpha):
    return 1.0 if off else raw_alpha
token_ok = token_alpha(False, 0.84) == 0.84 \
    and token_alpha(True, 0.84) == 1.0 \
    and token_alpha(False, 0.10) != 1.0

# ── 负对照检测器 ──
def solid_gate_detector(src):
    # 实色支只许 off∧content 门控。
    return "let solidContent = ContentGlassGate.off" \
        in src and "face == .content" in src \
        and "if !solidContent" in src
def nav_detector(src):
    # 导航面不认开关（无分叉引用）。
    return "ContentGlassGate" not in src
gate_ok = solid_gate_detector(glass)
gate_neg = not solid_gate_detector(
    glass.replace("let solidContent = "
                  "ContentGlassGate.off",
                  "let solidContent = true"))
nav_ok = all(nav_detector(s) for s in nav)
nav_neg = not nav_detector(
    nav[0] + "\nContentGlassGate.off")

checks = [
    forms_ok and forms_neg and blend_ok
    and token_ok and gate_ok and gate_neg
    and nav_ok and nav_neg,
    # 单键默认关+桥白名单/显式 case/错误串
    # +置键 GLASS 决策行+不热切换（无
    # @AppStorage 观察本键）
    '"moment.contentGlassOff"' in glass
    and '"moment.contentGlassOff",' in settings
    and 'case "moment.contentGlassOff":'
        in settings
    and "moment.contentGlassOff, " in settings  # 波0 425 双键续入改判
    and "ContentGlassGate.set(value)" in settings
    and "GlassFace.logDecision()" in settings
    and '" contentGlass="' in glass
    and 'src=design-glass' in glass
    and "@AppStorage(ContentGlassGate.key)"
        not in glass + settings + face,
    # 关态逐字不变：令牌关回 Raw、分类与
    # 旧渲染档分离（glassCard/glassControl
    # 缺省分类、glassTag content 同支）
    "guard ContentGlassGate.off else" in tokens
    and "return raw" in tokens
    and "enum GlassFaceKind" in glass
    and "face: GlassFaceKind = .content"
        in glass
    and "face: GlassFaceKind = .control"
        in glass
    and "systemGlass: false,\n                           face: .content"
        in glass,
    # A 类 5 处改归 content（callout chip/
    # 代码语言 chip×2/音乐胶囊×2）+ LiftFrame
    # 豁免 control+商店刷新圆 control
    all("face: .content" in s for s in a5)
    and "face: .control" in glass
    and "face: .control" in code(
        "MomentBridgePluginStoreFilter.swift"),
    # 开态 content 无 Material/glassEffect
    # 可达：系统支 !solidContent 门控、合成
    # 面实色支在 Material 支前、原子 chip
    # 镜面渐变开态跳过
    "if !solidContent, #available(iOS 26.0, *)"
        in glass
    and glass.find("ContentGlassGate.off\n"
                   "                && face == .content")
        < glass.find("shape.fill(.ultraThinMaterial)")
    and "if !ContentGlassGate.off {" in face,
    # 面令牌族 Raw/预合成双轨齐（Bg/
    # BgNested/CodeBg/MathBg/CalloutBg/
    # CalloutChipBg/TagBg/InlineCodeBg）+
    # 预合成公式认根底 bgUI 且 α=1
    all(k in tokens for k in (
        "mdFaceBgRawUI", "mdFaceBgNestedRawUI",
        "mdFaceCodeBgRawUI", "mdFaceMathBgRawUI",
        "mdFaceCalloutBgRawUI",
        "mdFaceCalloutChipBgRawUI",
        "mdFaceTagBgRawUI",
        "mdFaceInlineCodeBgRawUI",
        "mdFaceTokenUI", "bgUI.resolvedColor",
        "alpha: 1)")),
    # 导出恒 Raw 产品终态：CSS/PDF 主题认
    # Raw+钉住域覆盖同步导出链
    "T.mdFaceBgRawUI" in styles
    and "T.mdFaceCodeBgRawUI" in styles
    and "T.mdFaceBgRawUI" in pdfmedia
    and "beginRawPin" in styles
    and "beginRawPin" in pdfdraw
    and "beginRawPin" in glass,
    # 会话行 contentGlass 字段+原子栅格/
    # 单宿主签名缓存键含开关态防串图
    '"contentGlass="' in arm
    and "contentGlassOff" in face
    and "contentGlassOff" in compile_,
    # 导航/浮层两态不变：OverlayCard/
    # GlassCircleBadge 本体无开关引用
    "ContentGlassGate" not in glass.split(
        "struct OverlayCard")[1],
    # 单文件行数 ≤1000（改动面+拆分新文件）
    all(len(open(p).read().split("\n")) <= 1001
        for p in (
            "MomentGlass.swift",
            "MomentMdFace.swift",
            "MomentMdFaceTokens.swift",
            "MomentBridgeSettingsTools.swift",
            "MomentScrollArm.swift")),
]
bad = [i for i, c in enumerate(checks) if not c]
print("CC424 FAIL " + ",".join(map(str, bad))
      if bad else "CC424 OK")
PYEOF
)
echo "$ord424"
case "$ord424" in *"CC424 OK"*) ;; *) fail=1 ;; esac
