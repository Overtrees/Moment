# verify_ios 分段 137：组 [419] 滚动低风险批
# （2026-12-29）：行面 GeometryReader 四处
# 整替 onGeometryChange 两路（尺寸/位置快
# 照）+ SCROLLPERF 顶层求和/bg 独立账/扩桶。
# 负对照：GR 节点/onChange(geo 回潮、门关
# 查 global、半径出快照、哨兵回 rowW、嵌套
# 双计、bg 入帧桶、孤儿强制会话回潮任一红；
# 行为模型带旧形态负对照（旧码必红）。
echo "[419] 行几何两路整替+SCROLLPERF口径（负对照：旧形态回潮即红）"
ord419=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
block = code("MomentEditorBlockRow.swift")
runr = code("MomentEditorRunRow.swift")
perf = code("MomentHomePerf.swift")
menus = code("MomentEditorMenus.swift")
dexp = code("MomentEditorModelDragExport.swift")
drag = code("MomentEditorBlockRowDrag.swift")
lib = code("MomentLibraryTypes.swift")
vctx = code("MomentEditorViewContent.swift")
sstate = code("MomentEditorScrollState.swift")

# ── 行为模型：位置路三态 ──
# 镜像 RowGeometryFeed.writePosition 判据：
# 首帧写 content+win、门开全写、门关非首帧
# 不写；geoCb 只计门开；开门拍 epoch+1。
def pos_model(events):
    measured = False
    win_live = False
    geo_cb = 0
    epoch = 0
    writes = []
    for live, win in events:
        first = not measured
        if not first and win is None:
            win_live = False
            writes.append(None)
            continue
        if live:
            geo_cb += 1
        opening = live and win is not None \
            and not win_live
        writes.append(win)
        measured = True
        win_live = live and win is not None
        if opening:
            epoch += 1
    return geo_cb, epoch, writes

# 首帧门关（win 强制查得）→ 门关滚动派发
# （win nil）→ 开门拍 → 门开逐帧 → 关门
# → 再开门：geoCb 只计门开 4 次、epoch 两
# 开门拍各 +1、门关非首帧零写。
seq = [(False, 10), (False, None),
       (False, None), (True, 20), (True, 21),
       (True, 22), (False, None), (True, 30)]
cb, ep, wr = pos_model(seq)
pos_ok = cb == sum(1 for live, _ in seq if live) \
    and ep == 2 and wr[1] is None \
    and wr[2] is None and wr[6] is None
# 负对照：旧 onChange(rowGeometryLive) 形态
# 开门刷新不计 geoCb 且逐帧 transform 恒派
# 发——门关增量非零，模型必不等。
def pos_old(events):
    return sum(1 for _ in events), 2
pos_neg = pos_old(seq)[0] != cb

# ── 行为模型：尺寸路半径随面型 ──
def size_model(snaps, radius_in_snap):
    face_radius = -2
    prev = None
    for size, radius in snaps:
        key = (size, radius) if radius_in_snap \
            else (size,)
        if key == prev:
            continue
        prev = key
        if radius is not None:
            face_radius = radius
    return face_radius

# 同尺寸面型切换 quote(12)→无面(0)：新路
# 半径随变、旧路（半径只 onAppear/尺寸
# onChange）陈旧 12 必红。
snaps = [((300, 40), 12), ((300, 40), 0)]
size_ok = size_model(snaps, True) == 0
size_neg = size_model(snaps, False) != \
    size_model(snaps, True)

# ── 行为模型：顶层求和 ──
nested = {"mdPreviewMat", "runReload",
          "ensureLayout", "rowSnap",
          "rowContentCtor"}
bg = {"imgPrepare", "imgDiskPrepare"}
def top_ms(buckets):
    return sum(v for k, v in buckets.items()
               if v > 0.05 and k not in nested
               and k not in bg)
frame = {"blockRowMat": 10.0,
         "mdPreviewMat": 6.0,
         "rowMaterialize": 8.0,
         "runReload": 5.0,
         "ensureLayout": 3.0,
         "rowSnap": 2.0,
         "rowContentCtor": 1.0,
         "imgDiskPrepare": 7.0,
         "geoDispatch": 0.04,
         "kbClear": 1.5}
# 顶层 = 10+8+1.5（小桶过滤、嵌套/bg 排除）
top_ok = abs(top_ms(frame) - 19.5) < 1e-9
top_neg = abs(sum(frame.values()) - 19.5) > 1

# ── 行为模型：face==row 对账 ──
# radius 非 nil：face 尺寸/位置恒等行盒；
# radius nil（image/gallery）：行盒写者不
# 碰 face，分支面写者独占（互斥）。
def face_model(radius, row_size, row_min,
               face_size, face_min):
    if radius is not None:
        return row_size, row_min
    return face_size, face_min
face_ok = face_model(12, (300, 40), (0, 100),
                     (0, 0), (0, 0)) == \
    ((300, 40), (0, 100)) and \
    face_model(None, (300, 40), (0, 100),
               (280, 200), (10, 110)) == \
    ((280, 200), (10, 110))

checks = [
    # 四处整替：行面 GR/onChange(geo 零残留
    # 棘轮（注释已剥，代码面判）
    "GeometryReader {" not in block
    and "GeometryReader {" not in runr
    and "onChange(of: geo" not in block
    and "onChange(of: geo" not in runr
    and block.count("RowFaceGeometryFeed(") == 2
    and "geoCb: \"geoCbBlockFrame\"" in block
    and "geoCb: \"geoCbRunFrame\"" in runr
    and '"geoCbFace"' in block,
    # 两路快照：半径入尺寸快照、位置门控
    # 变换（门关非首帧不查 global）、三态
    # 写者与开门拍判据在位
    all(f in block for f in (
        "struct RowSizeSnap: Equatable",
        "var radius: CGFloat?",
        "struct RowPosSnap: Equatable",
        "var winMin: CGPoint?",
        "winMin: editor.rowGeometryLive",
        "|| !block.rowMeasured",
        "guard first || snap.winMin != nil",
        "block.geoWinLive",
        "noteGeometryRefreshed(",
        "if block.height != snap.size.height"))
    and "var geoWinLive = false" in lib,
    # face 两路：只认 contentMin（winMin nil）、
    # 与行盒写者互斥（radius nil 不写 face）
    "winMin: nil" in block
    and "radius: liftFaceRadius" in block
    and "if let r = snap.radius" in block,
    # 哨兵四守卫认 rowMeasured（rowW 只认
    # 行宽本身，不再兼任 winMin 有效）
    "$0.rowMeasured" in menus
    and "if b.rowMeasured { return b.winMinY }"
        in menus
    and "guard b.rowMeasured, b.rowW > 0"
        in dexp
    and "else if block.rowMeasured," in drag,
    # 计数口径：blockRowAppear 行 onAppear、
    # geoCb 分名入会话行、geoDispatch 写者
    '"blockRowAppear"' in block
    and ".onAppear" in block
    and all(f in perf for f in (
        "geoCbRunFrameN=", "geoCbFaceN=",
        'counterDelta("geoCbRunFrame")',
        'counterDelta("geoCbFace")'))
    and '"geoDispatch"' in block,
    # SCROLLPERF：嵌套父表/顶层求和/bg 独立
    # 账+锁串行化/matN/扩桶显式字段/resid 注
    all(f in perf for f in (
        "nestedParents", "bgBucketNames",
        "static func topLevelMs",
        "bgBuckets", "NSLock()",
        "matN=", "rowSnapMs=", "runRowMatMs=",
        "bgMs=", "longResidNote=topOnly-gt0.05",
        'bg["imgDiskPrepare"]'))
    and '"rowSnap"' in vctx
    and '"rowContentCtor"' in sstate
    and '"runRowMat"' in runr,
    # 孤儿强制会话删除（红线三）
    "beginForcedSession" not in perf
    and "endForcedSession" not in perf
    and "var forced" not in perf,
    # 行为模型 + 负对照
    pos_ok and pos_neg and size_ok and size_neg
    and top_ok and top_neg and face_ok,
]
bad = [i for i, c in enumerate(checks) if not c]
print("CC419 FAIL " + ",".join(map(str, bad))
      if bad else "CC419 OK")
PYEOF
)
echo "$ord419"
case "$ord419" in *"CC419 OK"*) ;; *) fail=1 ;; esac
