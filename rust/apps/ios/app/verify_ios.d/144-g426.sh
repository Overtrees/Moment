# verify_ios 分段 144：组 [426] 波0
# transform 侧补桶（方案 §11）：onGeometry-
# Change transform 求值入 geoTransform-<src>
# 顶层桶（滚动内容面乘法观察者全入、单例
# 面不入），会话行扩 geoTransformMs/N/
# PerFrame/MsPerFrame/MaxMs、长帧行扩
# geoTransform 本帧总量，既有字段序不变。
# 负对照：桶缺失（任一消费点未包/子桶改
# 名）/transform 内加派发（写状态/记行/
# 计数）/桶入嵌套父表或 bg 账任一即红。
echo "[426] 波0 transform侧补桶geoTransform（负对照：桶缺失/transform内派发即红）"
ord426=$(python3 - <<'PYEOF'
import re
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
perf = code("MomentHomePerf.swift")
block = code("MomentEditorBlockRow.swift")
runr = code("MomentEditorRunRow.swift")
mdprev = code("MomentMdPreviewView.swift")
mathv = code("MomentMathViews.swift")
mdblock = code("MomentMdBlockViews.swift")
hot = code("MomentEditorHotZone.swift")
vctx = code("MomentEditorViewContent.swift")
scoped = {
    "MomentEditorBlockRow.swift": block,
    "MomentMdPreviewView.swift": mdprev,
    "MomentMathViews.swift": mathv,
    "MomentMdBlockViews.swift": mdblock,
    "MomentEditorHotZone.swift": hot,
    "MomentEditorViewContent.swift": vctx,
}
# 单例面排除清单（非滚动乘法项不入桶）。
excluded = (
    "MomentExportPanel.swift",
    "MomentEditorMenus.swift",
    "MomentEditorViewPanels.swift",
    "MomentSettings.swift",
    "MomentDiagView.swift",
    "MomentDuoRail.swift",
)
buckets = (
    "geoTransform-blockSize", "geoTransform-blockPos",
    "geoTransform-runSize", "geoTransform-runPos",
    "geoTransform-faceSize", "geoTransform-facePos",
    "geoTransform-mdSub", "geoTransform-mdBox",
    "geoTransform-mathFace", "geoTransform-tableCell",
    "geoTransform-hotZone", "geoTransform-settle",
)

# ── 行为模型：transform 求值 vs action 派发 ──
# 值未变帧：transform 逐观察者求值、action
# 零派发——旧账 geoCb=0 读不出求值量，新账
# N=观察者数；值变帧两者同增。
def frame_model(observers, changed):
    return {"geoTransformN": observers,
            "geoCbN": changed}
observers, changed = 64, 3
still = frame_model(observers, 0)
moved = frame_model(observers, changed)
eval_ok = still["geoTransformN"] == observers \
    and still["geoCbN"] == 0 \
    and moved["geoTransformN"] == observers \
    and moved["geoCbN"] == changed
# 负对照：只认 action 的旧模型在值未变帧
# 把求值量读成 0，与新账必不等。
eval_neg = still["geoCbN"] != still["geoTransformN"]

# ── 行为模型：子桶汇总+顶层求和+长帧占比 ──
sub = {"geoTransform-mdSub": (1.20, 40),
       "geoTransform-blockPos": (0.30, 17),
       "geoTransform-hotZone": (0.02, 1)}
tot_ms = sum(v[0] for v in sub.values())
tot_n = sum(v[1] for v in sub.values())
frames = 58
agg_ok = abs(tot_ms - 1.52) < 1e-9 and tot_n == frames \
    and abs(tot_n / frames - 1.0) < 1e-9 \
    and abs(tot_ms / frames - 1.52 / 58) < 1e-9
# 顶层求和含 geoTransform 子桶（>0.05 过
# 滤同口径）、嵌套/bg 排除不变。
nested = {"mdPreviewMat", "runReload",
          "ensureLayout", "rowSnap",
          "rowContentCtor"}
bg = {"imgPrepare", "imgDiskPrepare"}
def top_ms(b):
    return sum(v for k, v in b.items()
               if v > 0.05 and k not in nested
               and k not in bg)
frame = {"geoTransform-mdSub": 0.80,
         "geoTransform-blockPos": 0.20,
         "geoTransform-hotZone": 0.01,
         "mdPreviewMat": 6.0,
         "imgDiskPrepare": 7.0,
         "blockRowMat": 10.0}
top_ok = abs(top_ms(frame) - 11.0) < 1e-9
# 负对照：geoTransform 入嵌套父表则顶层
# 少计 1.0、长帧占比读数必偏。
top_neg = abs(top_ms(frame) - 10.0) > 0.5
# 长帧占比 = 本帧 geoTransform 总量/帧 ms。
share_ok = abs((0.80 + 0.20 + 0.01) / 40.0
               - 0.02525) < 1e-9

# ── 负对照检测器 ──
def bucket_detector(srcs):
    joined = "\n".join(srcs.values()) \
        + block + runr
    return all('"%s"' % b in joined
               for b in buckets)
def wrap_detector(src):
    # 作用域文件内 onGeometryChange 与
    # geoTransform 包裹一一对应（行两路认
    # transformSize/Pos 参数传递、字面量在
    # 调用点，包裹点计 geoTransform( 出现）。
    return src.count(".onGeometryChange") \
        == src.count("geoTransform(")
FORBIDDEN = (
    r"\b(block|frameStore|editor|ui)\.\w+\s*=[^=]",
    r"countAlways", r"DiagLog",
    r"noteGeometryRefreshed", r"updateScrollY",
    r"settleRevealCaret", r"\.height\s*=[^=]",
    r"mdPreviewSubFrames\[", r"mdMathFaceFrames\[",
    r"mdTableCellFrames\[",
)
def dispatch_detector(src):
    # transform 区 = geoTransform( 起至其后
    # 首个 } action: 止；区内只许只读求值，
    # 任一写状态/派发痕迹即红。settle 单行
    # 形同认此界。
    for m in re.finditer(r"geoTransform\(", src):
        end = src.find("} action:", m.start())
        if end < 0:
            return False
        region = src[m.start():end]
        if any(re.search(p, region)
               for p in FORBIDDEN):
            return False
    return True

all_src = dict(scoped)
all_src["MomentEditorRunRow.swift"] = runr
bucket_ok = bucket_detector(all_src)
bucket_neg = not bucket_detector(
    {k: v.replace("geoTransform-mdSub",
                  "geoTransform-mdX")
     for k, v in all_src.items()})
wrap_ok = all(wrap_detector(s)
              for s in scoped.values())
wrap_neg = not wrap_detector(
    mdprev.replace(
        'ScrollPerfBuckets.geoTransform(\n'
        '                            "geoTransform-mdSub") {',
        "(", 1))
disp_ok = all(dispatch_detector(s)
              for s in scoped.values())
disp_neg = not dispatch_detector(
    mdprev.replace("proxy.size.height",
                   "frameStore.boxH = proxy.size.height",
                   1)) \
    and not dispatch_detector(
        hot.replace("geo.frame(in:",
                    "updateScrollY(0, column: nil)\n"
                    "                    geo.frame(in:",
                    1))

checks = [
    eval_ok and eval_neg and agg_ok and top_ok
    and top_neg and share_ok
    and bucket_ok and bucket_neg
    and wrap_ok and wrap_neg
    and disp_ok and disp_neg,
    # helper：未起臂直通零时间读、计数保真
    # countZero、桶名认调用点字面量
    "static func geoTransform<T>(" in perf
    and "guard isArmed else { return body() }"
        in perf
    and "countZero: true" in perf
    and "countZero: Bool = false" in perf
    and "guard seconds > 0 || countZero" in perf,
    # 消费点全入：12 子桶字面量+行两路参数
    # 传递（block/run 调用点分名）
    all('"%s"' % b in (block + runr + mdprev
                       + mathv + mdblock + hot
                       + vctx) for b in buckets)
    and "transformSize: \"geoTransform-blockSize\""
        in block
    and "transformPos: \"geoTransform-runPos\""
        in runr
    and vctx.count("geoTransform-settle")
        == vctx.count(".onGeometryChange"),
    # 单例面不入桶（范围棘轮）
    all("geoTransform" not in code(p)
        for p in excluded),
    # 顶层桶：不入嵌套父表/bg 账
    "geoTransform" not in perf.split(
        "nestedParents")[1].split("]")[0]
    and "geoTransform" not in perf.split(
        "bgBucketNames")[1].split("]")[0]
    and 'hasPrefix("geoTransform-")' in perf,
    # 会话行扩字段+既有字段序兼容（新字段
    # 在 geoCbFaceN 后、ctx 前）+src 在位
    all(f in perf for f in (
        "geoTransformMs=", "geoTransformN=",
        "geoTransformPerFrame=",
        "geoTransformMsPerFrame=",
        "geoTransformMaxMs=",
        "geoCbFaceN=", "geoDispatchMs=",
        "longResidMs=", "bgMs=",
        '"SCROLLPERF session seq=',
        '"src=\\(source) "'))
    and perf.index("geoCbFaceN=")
        < perf.index("geoTransformMs=")
        < perf.index("buckets \\(bucketSummary"),
    # 长帧行本帧总量恒列+src 在位
    '"geoTransform=\\(fmtMsFine(geoTransformMs))"'
        in perf
    and '"SCROLLPERF frame ms=' in perf
    and "fmtMsFine" in perf,
    # action 侧既有账不动（geoCb/geoDispatch
    # 写者与计数点保留，零派发变化）
    '"geoDispatch"' in block
    and 'countAlways("geoCbMdSub")' in mdprev
    and 'countAlways("geoCbMdBox")' in mdprev
    and '"geoCbFace"' in block,
    # 单文件 ≤1000（改动面）
    all(len(open(p).read().split("\n")) <= 1001
        for p in (
            "MomentHomePerf.swift",
            "MomentEditorBlockRow.swift",
            "MomentEditorRunRow.swift",
            "MomentMdPreviewView.swift",
            "MomentMathViews.swift",
            "MomentMdBlockViews.swift",
            "MomentEditorHotZone.swift",
            "MomentEditorViewContent.swift")),
]
bad = [i for i, c in enumerate(checks) if not c]
print("CC426 FAIL " + ",".join(map(str, bad))
      if bad else "CC426 OK")
PYEOF
)
echo "$ord426"
case "$ord426" in *"CC426 OK"*) ;; *) fail=1 ;; esac
