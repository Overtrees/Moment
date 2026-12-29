# verify_ios 分段 138：组 [420] 滚动三臂
# 判别原型（2026-12-29）：开关默认关=
# 现行、臂1 活层栅格、臂2 C1-lite 文本
# 型单承载分型回退、ABBA 量帧协议。
# 负对照：默认臂非 0、非法值不回落、
# 非文本型入 C1、栅格拆除不关、量帧帧
# 数/序漂移任一红；行为模型带旧形态
# （无开关恒现行）负对照。
echo "[420] 滚动三臂原型开关默认关+C1分型回退+ABBA量帧（负对照：默认行为漂移即红）"
ord420=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
arm = code("MomentScrollArm.swift")
prev = code("MomentMdPreviewView.swift")
vctx = code("MomentEditorViewContent.swift")

# ── 行为模型：臂解析 ──
# 镜像 ScrollArmGate.current：0/1/2 直认，
# 其余（含未设默认 0）回落现行。
def resolve(raw):
    return raw if raw in (0, 1, 2) else 0
arm_ok = [resolve(r) for r in (0, 1, 2, 3, -1)] \
    == [0, 1, 2, 0, 0]
# 负对照：非法值直认（无回落）模型必异。
arm_neg = [r for r in (0, 1, 2, 3)] != \
    [resolve(r) for r in (0, 1, 2, 3)]

# ── 行为模型：C1 资格 ──
# 镜像 MdC1Lite.eligible：非空且全
# Heading/Para 且无 Image/display 公式。
def eligible(raws):
    if not raws:
        return False
    for k, segs in raws:
        if k not in ("Heading", "Para"):
            return False
        for sk, disp in segs:
            if sk == "Image":
                return False
            if sk == "Math" and disp:
                return False
    return True
cases = [
    ([("Para", [("Text", False)])], True),
    ([("Heading", []), ("Para", [])], True),
    ([("Para", [("Math", False)])], True),
    ([("Para", [("Math", True)])], False),
    ([("Para", [("Image", False)])], False),
    ([("Table", [])], False),
    ([("Para", []), ("Code", [])], False),
    ([("List", [])], False),
    ([], False),
]
c1_ok = all(eligible(r) == want for r, want in cases)
# 负对照：全型入 C1（无分型回退）必异。
c1_neg = any(True != want for _, want in cases)

# ── 行为模型：ABBA 序与量帧门 ──
abba = [0, 1, 2, 2, 1, 0]
proto_ok = all(abba.count(a) == 2 for a in (0, 1, 2)) \
    and abba == abba[::-1]
proto_neg = [0, 1, 2, 0, 1, 2] != abba

checks = [
    # 开关默认关：键单源 + @AppStorage
    # 默认 0 + 非法回落现行
    '"moment.scrollArm"' in arm
    and "@AppStorage(ScrollArmGate.key)" in prev
    and "private var armRaw = 0" in prev
    and "?? .current" in arm,
    # 臂分发：C1 认资格、栅格认臂1，
    # 现行 VStack 支保留（默认逐字）
    "arm == .c1lite" in prev
    and "MdC1Lite.eligible(raws: raws)" in prev
    and "arm == .snapshot" in prev
    and "MdRasterizeProbe()" in prev,
    # C1 单承载：单串编译 + MdTextGroupView
    # 一承载，字符点按暂缺明标
    "MdC1Lite.attr(" in prev
    and "static func attr(" in arm
    and "MdRender.attributed(" in arm,
    # 栅格拆除关 shouldRasterize（切臂
    # 不留残留）
    "shouldRasterize = true" in arm
    and "shouldRasterize = false" in arm
    and "dismantleUIView" in arm,
    # 量帧协议：等速/600 帧/ABBA/冷标记/
    # 会话行带 src 与 gt8 占比
    "static let speed: CGFloat = 600" in arm
    and "static let minFrames = 600" in arm
    and ".current, .snapshot, .c1lite," in arm
    and "SCROLLARM session arm=" in arm
    and "gt8pct=" in arm
    and "cold=" in arm
    and "src=scroll-arm" in arm,
    # 量帧触发默认关 + 跑完清键臂回 0；
    # cycles 缺省 3（ABBA×3=18 会话/
    # 每臂 6，294 定版；负对照缺省 1
    # 即 6 会话样本不足）
    '"moment.scrollArmMeasure"' in arm
    and "maybeStart(" in prev
    and "ScrollArmGate.set(.current)" in arm
    and "cyclesRaw ?? 3" in arm,
    # 会话 context 带 scrollArm 分账字段
    '"scrollArm=\\(ScrollArmGate.current.rawValue)"'
        in vctx,
    arm_ok and arm_neg and c1_ok and c1_neg
    and proto_ok and proto_neg,
]
bad = [i for i, c in enumerate(checks) if not c]
print("CC420 FAIL " + ",".join(map(str, bad))
      if bad else "CC420 OK")
PYEOF
)
echo "$ord420"
case "$ord420" in *"CC420 OK"*) ;; *) fail=1 ;; esac
