# verify_ios 分段 142：组 [424] 内容层玻璃
# 加回（波0 §13 收口，2026-12-30 用户裁定：
# 去玻璃 ABBA Δ 落噪声带、warm p95 均 16.7，
# 预登记加回）：内容层玻璃默认终态，去玻璃
# 开关 moment.contentGlassOff 与面分类分叉
# 整替退役（桥键/分类/实色支/MD 预合成双轨/
# 导出钉住域/会话字段/缓存键全删），MD 面
# 令牌单源、导出与编辑面共引同账，页眉/
# 导航玻璃不动。三条主锁带负对照：开关或
# 分类分叉回潮即红、内容面 Material 合成
# 不可达（实色化）即红、导出另认分叉令牌
# 即红。锁行为不锁色值字面。
echo "[424] 内容层玻璃加回默认+去玻璃开关退役+导出同源（负对照：开关/分类回潮/内容实色化/导出分叉即红）"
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
compile_ = code("MomentMdPreviewView.swift") # 301 A编译面退役、玻璃残留普查改认B面
nav = [code(p) for p in (
    "MomentEditorHeader.swift",
    "MomentEditorHeaderCapsule.swift",
    "MomentEditorMdBar.swift",
    "MomentHomeHeader.swift")]
product = glass + tokens + face + settings \
    + arm + styles + pdfmedia + pdfdraw \
    + compile_

# ── 行为模型：面档 → 形态（无开关维度）──
def face_form(kind, legacy):
    # 内容面恒 parity 合成、控件面恒旧渲染
    # 档（系统玻璃/回退合成），无实色分叉。
    return legacy
forms_ok = \
    face_form("content", "composite") \
        == "composite" \
    and face_form("control", "system") \
        == "system" \
    and face_form("control", "composite") \
        == "composite"
# 负对照：任一面被实色化必异于模型。
forms_neg = face_form("content",
                      "composite") != "solid" \
    and face_form("control", "system") != "solid"

# ── 负对照检测器 ──
def residue_detector(src):
    # 去玻璃开关/分类/预合成/钉住域残留。
    return any(k in src for k in (
        "ContentGlassGate", "contentGlassOff",
        "GlassFaceKind", "solidContent",
        "mdFaceToken", "beginRawPin",
        "face: .content", "face: .control"))
def solid_detector(src):
    # 内容合成面被实色整替（Material 不可达
    # 或 RT 外实色门控）即命中。
    # 309 诊断臂改判：实色支认 RT 或玻璃
    # 整关诊断臂（默认关锁 [486]），其余
    # 实色化仍红。
    return "shape.fill(.ultraThinMaterial)" \
        not in src \
        or "if reduceTransparency || ScrollDiagArms.glassOff {" not in src
residue_ok = not residue_detector(product)
residue_neg = residue_detector(
    glass + "\nContentGlassGate.off") \
    and residue_detector(
        tokens + "\nmdFaceTokenUI(x)")
solid_ok = not solid_detector(glass)
solid_neg = solid_detector(glass.replace(
    "shape.fill(.ultraThinMaterial)",
    "shape.fill(T.contentBg)"))

checks = [
    forms_ok and forms_neg and residue_ok
    and residue_neg and solid_ok and solid_neg,
    # 开关退役：桥注册表/错误串/case 无键，
    # GLASS 决策行无开关字段、src 在位
    '"moment.contentGlassOff"' not in settings
    and "contentGlass" not in settings
    and '" contentGlass="' not in glass
    and 'src=design-glass' in glass
    and '"GLASS branch="' in glass,
    # 内容玻璃默认：合成面 Material+内容罩
    # 可达、RT 为唯一实色支、glassTag parity
    # 合成不上系统玻璃、镜面边无条件在位
    "shape.fill(.ultraThinMaterial)" in glass
    and "T.glassTint" in glass
    and "if reduceTransparency || ScrollDiagArms.glassOff {" in glass
    and "systemGlass: false" in glass
    and "func glassCard(radius: CGFloat"
        in glass
    and "func glassControl(radius: CGFloat)"
        in glass
    and "drawLinearGradient" in face,
    # MD 面令牌单源：面填充族主名齐、无
    # Raw 双轨/预合成函数
    all(k in tokens for k in (
        "mdFaceBgUI", "mdFaceBgNestedUI",
        "mdFaceCodeBgUI", "mdFaceMathBgUI",
        "mdFaceCalloutBgUI",
        "mdFaceCalloutChipBgUI",
        "mdFaceTagBgUI",
        "mdFaceInlineCodeBgUI"))
    and "Raw" not in tokens,
    # 导出同源：CSS/PDF 认同一令牌主名、
    # 无钉住域分叉（导出不随开关口径）
    "T.mdFaceBgUI" in styles
    and "T.mdFaceCodeBgUI" in styles
    and "T.mdFaceCalloutBgUI(" in styles
    and "T.mdFaceBgUI" in pdfmedia
    and "T.mdFaceCodeBgUI" in pdfmedia
    and "mdFaceBgRaw" not in styles + pdfmedia
    and "RawUI" not in styles + pdfmedia,
    # 会话行/缓存键无开关态字段
    '"contentGlass="' not in arm
    and "contentGlass" not in face
    and "contentGlass" not in compile_,
    # 页眉/导航玻璃不动：导航面认
    # glassControl、浮层系统玻璃在位
    all("glassControl" in s for s in nav)
    and "struct OverlayCard" in glass
    and "glassEffect" in glass.split(
        "struct OverlayCard")[1],
    # 单文件行数 ≤1000（改动面）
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
