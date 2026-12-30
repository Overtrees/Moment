# verify_ios 分段 143：组 [425] 波0 组字
# 零写+三指系统投递原型（方案 §2/§4）：
# composeZeroWriteProto Int 两档默认0、
# systemUndoGestureProto Bool 默认关，
# 桥白名单+错误串；档1全冻/档2算术折行
# 五类写者拦（strip/fix/量测/发布）、
# route 分责、系统开自研不绑双投不可能。
# 负对照：开关开自研绑定回潮/route 同
# 字面回潮/组字档内写者回潮即红。
echo "[425] 波0 组字零写两档+三指系统投递（负对照：自研绑定/route同字面/档内写者回潮即红）"
ord425=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
compose = code("MomentEditorCompose.swift")
tv = code("MomentEditorTextView.swift")
title = code("TitleTextField.swift")
runsig = code("MomentEditorRunSig.swift")
runview = code("MomentEditorRunView.swift")
etext = code("MomentEditorText.swift")
caret = code("MomentEditorCaretFollow.swift")
settings = code("MomentBridgeSettingsTools.swift")
drag = code("MomentDrag.swift")
lift = code("MomentDragLift.swift")
runlayout = code("MomentEditorRunLayout.swift")
eview = code("MomentEditorView.swift")
simcaret = code("MomentSimCaretAnchor.swift")
simreal = code("MomentSimComposeReal.swift")
simundo = code("MomentSimUndoBlocks.swift")

# ── 行为模型：档位×写者 → 允许写 ──
def writer_allowed(mode, kind):
    # 档0现行全允许；档1/2组字期五类全拦
    # （提交 reassert/runMap.shift 不入账）。
    return mode == 0
writers = ("strip", "fix", "measure", "publish")
model_ok = all(writer_allowed(0, k) for k in writers) \
    and all(not writer_allowed(m, k)
            for m in (1, 2) for k in writers)
# 档2涨高认算术、档1恒冻结（行为模型）。
def height(mode, frozen, marked, cap, step):
    if mode == 1:
        return frozen
    if mode == 2 and marked >= cap:
        return frozen + step * (marked // cap)
    return frozen
_fz, _cap, _step = 100, 40, 24
height_ok = height(1, _fz, 500, _cap, _step) == _fz \
    and height(2, _fz, _cap - 1, _cap, _step) == _fz \
    and height(2, _fz, _cap * 2, _cap, _step) \
        == _fz + _step * 2 \
    and height(2, _fz, _cap * 2, _cap, _step) != _fz
# ── 行为模型：三指投递单主 ──
def delivery(sys_on):
    return ("system", False) if sys_on \
        else ("custom", True)
deliv_ok = delivery(True) == ("system", False) \
    and delivery(False) == ("custom", True) \
    and delivery(True)[1] is False

# ── 负对照检测器 ──
def bind_detector(src):
    # attach 点自研绑定须在 !gate 门内。
    i = src.find("if !SystemUndoGestureGate.on")
    j = src.find("UndoSwipeEngine.engine(for: sv)")
    k = src.find("UndoGestureBar.bar(for: sv)")
    return 0 <= i < j and i < k
def route_detector(eng, swipe):
    return "route=engine-undo-manager" in eng \
        and "route=undo-swipe-engine" in swipe \
        and "route system-gesture" not in eng + swipe
def strip_detector(src):
    i = src.find("ComposeZeroWriteGate.mode > 0")
    j = src.find("tv.typingAttributes[.paragraphStyle]\n                = clean")
    return 0 <= i and (j < 0 or i < j) \
        and "would-strip=1" in src
bind_ok = bind_detector(drag) \
    and bind_detector(runlayout)
bind_neg = not bind_detector(
    drag.replace("if !SystemUndoGestureGate.on",
                 "if true"))
route_ok = route_detector(etext, lift)
route_neg = not route_detector(
    etext.replace("route=engine-undo-manager",
                  "route system-gesture"), lift)
strip_ok = strip_detector(compose)
strip_neg = not strip_detector(
    compose.replace("would-strip=1", "strip=1"))

checks = [
    model_ok and height_ok and deliv_ok
    and bind_ok and bind_neg and route_ok
    and route_neg and strip_ok and strip_neg,
    # 双开关默认关/档0+桥白名单/显式case/
    # 错误串+Int 值域校验
    '"moment.composeZeroWriteProto"' in compose
    and '"moment.systemUndoGestureProto"' in etext
    and '"moment.composeZeroWriteProto",' in settings
    and '"moment.systemUndoGestureProto",' in settings
    and 'case "moment.composeZeroWriteProto":' in settings
    and 'case "moment.systemUndoGestureProto":' in settings
    and "moment.composeZeroWriteProto, " in settings
    # D 线 systemBehaviorProto 入册尾串改判
    # （血统：注册表扩一键，旧尾串退役）
    and ('moment.systemBehaviorProto)"' in settings
         or "moment.systemBehaviorProto, " in settings)
    and "moment.systemUndoGestureProto, " in settings
    and "value(int 0...2) required" in settings
    and "ComposeZeroWriteGate.set(intValue" in settings
    and "SystemUndoGestureGate.set(value)" in settings,
    # strip 两相 would-strip 不写+fix 只记
    # entry（proto/fix=blocked）不写选区，
    # 四宿主同点（正文/标题/Field/Draft）
    "would-strip=1" in compose
    and 'ComposeProtoLedger.blocked("strip")' in compose
    and 'ComposeProtoLedger.blocked("fix")' in compose
    and '"fix=blocked "' in compose
    and compose.count("fixMarkedCaretEnd(") >= 3
    and "fixMarkedCaretEnd(" in tv
    and "fixMarkedCaretEnd(" in title,
    # 首拍冻结+sizeThatFits 恒回冻结高
    # （游程/块面/标题/字段）零量测
    "compose.frozenH = bounds.height" in tv
    and "ComposeZeroWriteGate.mode > 0" in runview
    and "height: etv.compose.frozenH" in runview
    and "height: etv.compose.frozenH" in etext
    and "compose.frozenH" in title
    and "session.frozenH" in compose,
    # flush 档1零量测零发布/档2算术折行
    # （容量+foldNeeded、无 caretRect/trueH
    # 在 proto 支）+心跳/reveal 组字期停
    'blocked("measure")' in runsig
    and 'blocked("publish")' in runsig
    and "via=arithmetic" in runsig
    and "ComposeSession.foldNeeded(" in runsig
    and "ComposeZeroWriteGate.mode > 0" in caret
    and "reason=compose-proto" in caret
    and "caretEventAt = now" in caret,
    # 决策行：marked-call/entry proto+
    # 提交汇总 compose-proto 全字段+
    # reassert 保留+关档清账
    "proto=\\(ComposeZeroWriteGate.mode)" in tv
    and "compose-proto round=" in compose
    and "keys=" in compose
    and "markedMax=" in compose
    and "lagMax=" in compose
    and "blocked={strip:" in compose
    and "src=editor-compose" in compose
    and "reassertComposeCaret" in compose
    and "ComposeProtoLedger.clear()" in compose
    and "noteCommit()" in runsig,
    # 三指：.default/.none 同拍+attach 不绑
    # +整树重建 .id+标题 undoManager nil
    # 不动+第二轨登记注释
    "SystemUndoGestureGate.on ? .default : .none" in tv
    and "@AppStorage(SystemUndoGestureGate.key)" in eview
    and "@AppStorage(ComposeZeroWriteGate.key)" in eview
    and ".id(\"proto-" in eview
    and "override var undoManager: UndoManager? { nil }"
        in title
    and "SystemUndoGestureGate" in drag,
    # 景扩：CaretAnchor proto/ComposeReal
    # 汇总捕获/UndoBlocks 系统投递
    "compose-proto" in simcaret
    and "compose-proto round=" in simreal
    and "system-undo-proto-on" in simundo
    and "system-undo-proto-off" in simundo,
    # 单文件 ≤1000（改动面）
    all(len(open(p).read().split("\n")) <= 1001
        for p in (
            "MomentEditorCompose.swift",
            "MomentEditorTextView.swift",
            "TitleTextField.swift",
            "MomentEditorRunSig.swift",
            "MomentEditorRunView.swift",
            "MomentEditorText.swift",
            "MomentEditorCaretFollow.swift",
            "MomentBridgeSettingsTools.swift",
            "MomentDrag.swift",
            "MomentDragLift.swift",
            "MomentEditorView.swift",
            "MomentEditorRunLayout.swift")),
]
bad = [i for i, c in enumerate(checks) if not c]
print("CC425 FAIL " + ",".join(map(str, bad))
      if bad else "CC425 OK")
PYEOF
)
echo "$ord425"
case "$ord425" in *"CC425 OK"*) ;; *) fail=1 ;; esac
