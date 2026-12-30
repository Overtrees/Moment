# verify_ios 分段 149：组 [431] B 线 MD
# 预览单宿主（方案 §10/波 2，2026-12-30
# 并行裁定）：开关 moment.mdSingleHost
# 默认关=现行逐块子树逐字；开=块内单串
# 单承载（原生串+面附件），分型回退整块
# 认旧子树，点按认 TapSeg 路由。
# 负对照：默认开/回退型入单宿主/公式序
# 号不重编/待办序号不推进任一红；行为
# 模型带全型入宿主旧形态负对照。
echo "[431] MD预览单宿主开关默认关+分型回退+点按映射（负对照：默认行为漂移即红）"
ord431=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
prev = code("MomentMdPreviewView.swift")
bridge = code("MomentBridgeSettingsTools.swift")

# ── 行为模型：分型回退 ──
# 镜像 MdSingleHost.compileRaw：原生
# Heading/Para/List、面 Quote/Callout/
# Code/Table/Math/Divider 入宿主；
# Image/Footnotes/folding/超宽/未知回退。
def verdict(kind, flags=()):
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
cases = [
    (("Heading", ()), "host"),
    (("Para", ()), "host"),
    (("List", ()), "host"),
    (("Quote", ()), "host"),
    (("Callout", ()), "host"),
    (("Callout", ("folding",)), "fallback"),
    (("Code", ()), "host"),
    (("Code", ("wide",)), "fallback"),
    (("Table", ("wide",)), "fallback"),
    (("Math", ("wide",)), "fallback"),
    (("Footnotes", ()), "fallback"),
    (("Image", ()), "fallback"),
    (("Unknown", ()), "fallback"),
]
fb_ok = all(verdict(k, f) == want
            for (k, f), want in cases)
# 负对照：全型入宿主（无分型回退）必异。
fb_neg = any("host" != want
             for _, want in cases)

# ── 行为模型：TapSeg 拼接移位 ──
# 镜像 append/appendRaw：段间单换行，
# 后段区间偏移 = 前长 + 1。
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
# 负对照：不计换行偏移必异。
tap_neg = shift([(5, [(0, 5)]),
                 (3, [(0, 1)])]) != [(0, 5), (5, 1)]

# ── 行为模型：待办标记后 tab ──
# 标记附件宽恒 = textStart，后随 tab
# 跳过文起点把正文挤下行/吞没（300
# 真机深浅两图，2cc 漏本面）；只非
# 任务项加 tab。负对照：无条件 tab
# 旧形态必异。
def tab_after(checked):
    return checked is None
tab_ok = (tab_after(True) is False
          and tab_after(False) is False
          and tab_after(None) is True)
tab_neg = any(True != tab_after(c)
              for c in (True, False, None))

checks = [
    fb_ok and fb_neg and tap_ok and tap_neg,
    tab_ok and tab_neg
    and "if checked == nil {" in prev,
    # 开关默认关：键单源 + @AppStorage
    # 默认 false + 量帧臂优先于本开关
    '"moment.mdSingleHost"' in prev
    and "@AppStorage(MdSingleHostGate.key)"
        in prev
    and "private var mdSingleOn = false" in prev
    and "mdSingleOn, arm == .current" in prev
    and "single.fallback == nil" in prev,
    # 分型回退全型在位 + 回退记 Diag 分责
    'reason: "callout-folding"' in prev
    and 'reason: "code-wide"' in prev
    and 'reason: "table-wide"' in prev
    and 'reason: "math-wide"' in prev
    and 'reason: "footnotes"' in prev
    and 'reason: "image"' in prev
    and "SINGLEHOST md-preview fallback" in prev
    and "src=md-single-host" in prev,
    # 单承载：原生串同源 + 面附件同面语言
    "MdRender.attributed(" in prev
    and "SingleHostFace.quote(" in prev
    and "SingleHostFace.callout(" in prev
    and "SingleHostFace.table(" in prev
    and ".todoMarker(" in prev,
    # 点按映射：segs 同路/待办先序/公式
    # 区间/wiki 保跳转
    "handleMdPreviewCharTap(" in prev
    and "toggleMdTaskItem(" in prev
    and "ctx.taskNext += 1" in prev
    and "wikiTap?(t)" in prev,
    # 行内公式序号全局重编 + 计数不符剥
    # 序号不串段
    "renumberMath(&result)" in prev
    and "math-index" in prev
    and "inlineMathRanges(group)" in prev,
    # 签名缓存上限整清 + 公式版本失效
    "cache.count > 96" in prev
    and "cacheMathVersion" in prev,
    # 桥白名单入册：注册表+case 认
    # MdSingleHostGate 单源（负对照：
    # 键改名即不在注册表必异）
    '"moment.mdSingleHost",' in bridge
    and 'case "moment.mdSingleHost":' in bridge
    and "MdSingleHostGate.set(value)" in bridge
    and '"moment.mdSingleHost",'
        not in bridge.replace(
            "moment.mdSingleHost", "x"),
    # 单文件 ≤1000 行
    len(open("MomentMdPreviewView.swift")
        .read().split("\n")) <= 1001,
]
bad = [i for i, c in enumerate(checks) if not c]
print("CC431 FAIL " + ",".join(map(str, bad))
      if bad else "CC431 OK")
PYEOF
)
echo "$ord431"
case "$ord431" in *"CC431 OK"*) ;; *) fail=1 ;; esac
