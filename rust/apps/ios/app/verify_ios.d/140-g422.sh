# verify_ios 分段 140：组 [422]
# scrollPosition 落位正式接入（方案
# §12，2026-12-30 裁定）：未置键默认
# 开、显式 false 回退重试环，iOS17 id
# 形、逐面 id 盒、哨兵、微调武装/手滚
# 取消、pending 单次消费且关开关丢弃、
# 翻转全清、恢复整关门优先、五格+互扰
# 决策行。负对照：落位路径注入
# asyncAfter 重试环即红、手滚写回回写
# id 即红、旧 bool(forKey:) 未置键=关
# 模型与默认开必异。reveal 互扰认纯系
# 统揭示口径、不锁下扩 target。
echo "[422] scrollPosition落位正式接入默认开+回退开关+微调武装+五格决策行（负对照：重试环/手滚回写/旧默认关即红）"
ord422=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
restore = code("MomentEditorScrollRestore.swift")
vctx = code("MomentEditorViewContent.swift")
hot = code("MomentEditorHotZone.swift")
ui = code("MomentEditorUI.swift")
eview = code("MomentEditorView.swift")
settings = code("MomentBridgeSettingsTools.swift")
scene = code("MomentSimSettle.swift")

def segment(src, start, end):
    i = src.index(start)
    j = src.index(end, i)
    return src[i:j]

proto = segment(restore, "func protoRestore(",
                "extension EditorModel")
writeback = segment(restore,
                    "func protoNoteWriteback(",
                    "func protoExternalScroll(")

# ── 行为模型：微调落位 ──
# 镜像 targetOffset+clamp：终 offset
# 对 target 误差≤2（clamp 格认钳位）。
def trim(cur_top, cur_h, frac, top_pad,
         min_y, max_y):
    target = cur_top + frac * cur_h - top_pad
    return target, min(max(target, min_y), max_y)
cells = [
    # 文末 frac>1 clamp 到 maxY
    trim(5000, 80, 2.5, 159, 0, 4800),
    # 间隙 frac>1 不 clamp 精确落
    trim(2000, 70, 1.05, 159, 0, 4800),
    # 双栏逐面同式
    trim(1200, 60, 0.5, 90, 0, 3000),
    # 跨形态同式（面映射在外层）
    trim(3000, 90, 0.25, 159, 0, 4800),
]
trim_ok = cells[0][1] < cells[0][0] and all(
    abs(off - tgt) <= 2
    for tgt, off in cells[1:])
# 负对照：钳 frac=1 丢尾区必异。
trim_neg = trim(5000, 80, 1.0, 159, 0, 4800)[0] \
    != cells[0][0]
# specDelta 恒等：落位终 offset=curTop
# 时 delta=frac*curH-restingTopPad。
spec_ok = abs((cells[1][0] - 2000)
              - (1.05 * 70 - 159)) < 1e-9

# ── 行为模型：哨兵映射 ──
def sentinel(i):
    if i.startswith("gap:"):
        return "gap"
    if i.startswith("tail:"):
        return "tail"
    if i == "backlinks":
        return "backlinks"
    return None
sent_ok = [sentinel(x) for x in (
    "gap:u1", "tail:single", "backlinks",
    "u1")] == ["gap", "tail", "backlinks", None]
sent_neg = sentinel("gap:u1") is not None

# ── 行为模型：pending 单次消费 ──
def consume(state, view_w, gate_on=True):
    # 形态未定留 pending，消费即清零；
    # 关开关直接丢弃、再开不抢滚。
    if state is None:
        return state, False
    if not gate_on:
        return None, False
    if view_w == 0:
        return state, False
    return None, True
pend_ok = consume(["a"], 0) == (["a"], False) \
    and consume(["a"], 800) == (None, True) \
    and consume(None, 800) == (None, False) \
    and consume(["a"], 800, False) \
        == (None, False)

# ── 行为模型：开关默认开 ──
def gate_on(stored):
    # 未置键 None=默认开；显式值照认
    # （false=回退重试环）。
    return True if stored is None else stored
gate_ok = gate_on(None) is True \
    and gate_on(False) is False \
    and gate_on(True) is True
# 负对照：旧 bool(forKey:) 未置键=关，
# 与正式默认开必异。
gate_neg = False != gate_on(None)

# ── 负对照检测器 ──
def retry_detector(seg):
    # 原型路径禁 asyncAfter 重试环。
    return "asyncAfter" not in seg
def writeback_detector(seg):
    # 写回只许记账 lastWritebackId，永不
    # 回写 id：回写使顶行锚定常驻，组字
    # 折行时系统逐折写 offset 跳顶
    # （2026-12-30 真机）。写 offset/武装
    # 微调同红。
    bad = ["contentOffset", "protoTrimByKey["
           "surface] =\n                EditorUI",
           "box.id =", "scrollPosition"]
    return all(b not in seg for b in bad) \
        and "box.lastWritebackId = id" in seg
retry_ok = retry_detector(proto)
retry_neg = not retry_detector(
    proto + "\nDispatchQueue.main.asyncAfter("
    "deadline: .now() + 0.05) { retry() }")
wb_ok = writeback_detector(writeback)
wb_neg = not writeback_detector(
    writeback + "\n        box.id = id")

# ── 行为模型：锚定武装窗 ──
# id 只由恢复武装、微调解除；手滚/组字
# 折行写回只记账不武装，组字期无锚写
# offset。负对照：写回回写 id 即常驻。
def anchor_step(armed, event, wid=None):
    if event == "restore":
        return wid
    if event in ("trim", "external"):
        return None
    if event == "writeback":
        return armed
    return armed
seq = [("writeback", "u1"), ("restore", "u2"),
       ("writeback", "u2"), ("trim", None),
       ("writeback", "u3"), ("writeback", "u4")]
state, states = None, []
for ev, wid in seq:
    state = anchor_step(state, ev, wid)
    states.append(state)
anchor_ok = states == [None, "u2", "u2",
                       None, None, None]
def anchor_step_buggy(armed, event, wid=None):
    if event == "writeback":
        return wid
    return anchor_step(armed, event, wid)
state = None
for ev, wid in seq:
    state = anchor_step_buggy(state, ev, wid)
anchor_neg = state is not None

checks = [
    # 正式接入默认开：键单源+未置键认
    # object ?? true+@AppStorage 默认
    # true+桥白名单/分支/错误串；旧
    # bool(forKey:) 默认关读法回潮即红
    '"moment.scrollPositionProto"' in restore
    and ".object(forKey: key) as? Bool ?? true"
        in restore
    and "bool(forKey: key)" not in restore
    and "@AppStorage(ScrollPositionProtoGate.key)"
        in eview
    and "var scrollPositionProto = true" in eview
    and "var scrollPositionProto = false"
        not in eview
    and '"moment.scrollPositionProto",' in settings
    and 'case "moment.scrollPositionProto":'
        in settings
    # 改判（2026-12-30 内容层玻璃加回）：
    # 去玻璃键退役，错误串认 composeZero
    # WriteProto 尾随键且无 contentGlassOff。
    and "moment.scrollPositionProto, " in settings
    and "moment.composeZeroWriteProto, " in settings
    and "contentGlassOff" not in settings,
    # 入口决策行 logOnce 带 src 与开关值
    "scroll-pos-proto-" in restore
    and "on=\\(on ? 1 : 0)" in restore
    and 'noteEntry("capture")' in restore
    and 'noteEntry("restore")' in restore,
    # iOS17 形 id+anchor .top，不用
    # iOS18 ScrollPosition 值类型/
    # UnitPoint 分数锚
    ".scrollPosition(" in restore
    and "anchor: .top" in restore
    and "ScrollPosition(" not in restore
    and "UnitPoint" not in proto,
    # 逐面独立 id 盒存 EditorUI+小容器
    # 观察，四面全挂容器
    "final class ScrollPosBox" in ui
    and "func scrollPosBox(" in ui
    and "struct ProtoScrollSurface" in restore
    and "@ObservedObject var box" in restore
    and all(f'scrollPosBox("{s}")' in vctx
            for s in ("single", "flow",
                      "col0", "col1")),
    # scrollTargetLayout 挂四面行栈
    # （rowStack 单列+双栏、flow 栏栈+
    # 外层栈）+columnRows 补 id
    vctx.count("protoTargetLayout("
               "scrollPositionProto)") >= 4
    and ".scrollTargetLayout()" in restore
    and vctx.count(".id(unit.key)") >= 2,
    # 哨兵：gap/tail/backlinks，写回
    # 映射前块 frac>1 不当锚块
    '"gap:\\(unit.key)"' in hot
    and '"tail:\\(tailSurface)"' in hot
    and '"tail:flow"' in vctx
    and '"backlinks"' in vctx
    and "sentinelKind" in restore
    and "fracGt1=1" in restore
    and "anchorBlock=prev" in restore,
    # capture/pick/store/映射不动锚格式
    "static func pick(" in restore
    and "static func restoreSurface(" in restore
    and "attemptScrollRestore(anchors, left: 30)"
        in restore,
    # pending 一份 syncWide/onAppear
    # 单次消费、形态未定不重试环；关
    # 开关 pending-drop 丢弃不带入
    "protoPendingAnchors" in ui
    and 'consumeProtoPending(src: "onAppear")'
        in restore
    and 'consumeProtoPending(src: "syncWide")'
        in vctx
    and "pending-wait" in restore
    and "pending-drop" in restore
    and "reason=gate-off" in restore,
    # 恢复整关门优先于默认开落位：
    # restore 入口 off 守卫在 proto 支
    # 之前（2×2 B/D 臂零恢复不绕过）
    restore.index("scroll-restore-off-restore")
        < restore.index(
            "ui.protoPendingAnchors = anchors"),
    # 开关翻转全清：pending/武装/陈旧
    # id 清零+世代递增，EditorView
    # onChange 单点接线
    "func protoDisarmAll(" in restore
    and "disarm-all" in restore
    and "ui.protoTrimByKey = [:]" in restore
    and ".onChange(of: scrollPositionProto)"
        in eview
    and 'protoDisarmAll(reason: "toggle")'
        in eview,
    # 微调武装：世代+期望 unitKey+
    # 至多等 2 拍；手滚取消零 offset 写
    "protoTrimGen" in ui
    and "beatsLeft: 2" in proto
    and "arm.gen == gen" in proto
    and "trim-cancel" in proto
    and '"gate-off" : "user-scroll"' in proto
    and "reason=user-scroll" in restore
    and "userScrollAtByKey[surface]" in proto
    and "isDragging" in proto
    and "isTracking" in proto,
    # 恢复写 id 前手势在途整段放弃
    "restore-cancel" in proto,
    # 微调公式+clamp+页眉种子认终 offset
    "specDelta" in proto
    and "frac * row.h" in proto
    and "seedScrollHeader(surface: surface"
        in proto
    and "err=" in proto,
    # 五格决策行：tail-card/gap/header/
    # dual/cross-form
    all(f'"{c}"' in restore for c in (
        "tail-card", "gap", "cross-form",
        "dual"))
    and "cell=header" in restore
    and "cell=\\(cell)" in proto,
    # 互扰：find/reveal 前 disarm 留痕，
    # 纯系统揭示不锁下扩 target
    'reason: "find"' in vctx
    and vctx.count('reason: "reveal"') >= 8
    and "scroll-pos-proto disarm" in proto,
    # 景五格腿齐（原型开跑+关开关清理）
    "ScrollPositionProtoGate.set(true)" in scene
    and "ScrollPositionProtoGate.set(false)"
        in scene
    and all(k in scene for k in (
        "proto-header-nostore", "proto-gap-",
        "proto-cross-form", "proto-no-pullback",
        "wide-tail-restore", "wide-ind-restore")),
    trim_ok and trim_neg and spec_ok
    and sent_ok and sent_neg and pend_ok
    and gate_ok and gate_neg,
    retry_ok and retry_neg and wb_ok and wb_neg
    and anchor_ok and anchor_neg,
]
bad = [i for i, c in enumerate(checks) if not c]
print("CC422 FAIL " + ",".join(map(str, bad))
      if bad else "CC422 OK")
PYEOF
)
echo "$ord422"
case "$ord422" in *"CC422 OK"*) ;; *) fail=1 ;; esac
