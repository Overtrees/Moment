# verify_ios 分段 143：组 [425] 三指系统
# 投递+组字 lag 校正保留（301 回退改判）：
# 组字零写原型退役，lag 校正恒开（fix 写
# 选区至组字尾、commit-skip 带 maxLag、
# 选区在组字尾）；三指 systemUndoGesture
# Proto 默认关、桥白名单、route 分责、
# 系统开自研不绑双投不可能。负对照：零写
# gate 回潮/自研绑定回潮/route 同字面即红。
echo "[425] 三指系统投递+lag校正保留（负对照：零写回潮/自研绑定/route同字面即红）"
ord425=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
compose = code("MomentEditorCompose.swift")
tv = code("MomentEditorTextView.swift")
title = code("TitleTextField.swift")
etext = code("MomentEditorText.swift")
settings = code("MomentBridgeSettingsTools.swift")
drag = code("MomentDrag.swift")
lift = code("MomentDragLift.swift")
runlayout = code("MomentEditorRunLayout.swift")
eview = code("MomentEditorView.swift")
simcaret = code("MomentSimCaretAnchor.swift")
simundo = code("MomentSimUndoBlocks.swift")
allcode = compose + tv + title + etext + settings + eview

def delivery(sys_on):
    return ("system", False) if sys_on \
        else ("custom", True)
deliv_ok = delivery(True) == ("system", False) \
    and delivery(False) == ("custom", True)
def lag_decide(intent_end, marked_len, sel_end):
    # lag 校正模型：intent 抵 marked 末且
    # sel 落后 → 写至组字尾；否则不写。
    if intent_end == marked_len and sel_end < marked_len:
        return marked_len
    return sel_end
_m, _lag = 10, 2
lag_ok = lag_decide(_m, _m, _m - _lag) == _m \
    and lag_decide(_m, _m, _m) == _m \
    and lag_decide(_m // 2, _m, _m // 2) == _m // 2 \
    and lag_decide(_m, _m, _m - _lag) != _m - _lag
def bind_detector(src):
    i = src.find("if !SystemUndoGestureGate.on")
    j = src.find("UndoSwipeEngine.engine(for: sv)")
    k = src.find("UndoGestureBar.bar(for: sv)")
    return 0 <= i < j and i < k
def route_detector(eng, swipe):
    return "route=engine-undo-manager" in eng \
        and "route=undo-swipe-engine" in swipe \
        and "route system-gesture" not in eng + swipe
bind_ok = bind_detector(drag) and bind_detector(runlayout)
bind_neg = not bind_detector(
    drag.replace("if !SystemUndoGestureGate.on", "if true"))
route_ok = route_detector(etext, lift)
route_neg = not route_detector(
    etext.replace("route=engine-undo-manager",
                  "route system-gesture"), lift)
checks = [
    deliv_ok and lag_ok and bind_ok and bind_neg
    and route_ok and route_neg,
    # 零写原型零残留（gate/ledger/toggle）
    "ComposeZeroWriteGate" not in allcode
    and "ComposeProtoLedger" not in allcode
    and "composeZeroWriteProto" not in allcode
    and "fix=blocked" not in compose,
    # lag 校正恒开：fix 写选区+commit-skip
    # maxLag+marked-entry 入口行+reassert
    "writeMarkedCaretEnd(target)" in compose
    and "commit-skip" in compose
    and "maxLag" in compose
    and "EDIT caret marked-entry" in compose
    and "reassertComposeCaret" in compose
    and compose.count("fixMarkedCaretEnd(") > 2
    and "fixMarkedCaretEnd(" in tv
    and "fixMarkedCaretEnd(" in title,
    # 三指开关默认关+桥白名单+显式 case
    '"moment.systemUndoGestureProto"' in etext
    and '"moment.systemUndoGestureProto",' in settings
    and 'case "moment.systemUndoGestureProto":' in settings
    and "SystemUndoGestureGate.set(value)" in settings,
    # 三指承载：.default/.none+整树重建
    "SystemUndoGestureGate.on ? .default : .none" in tv
    and "@AppStorage(SystemUndoGestureGate.key)" in eview
    and '.id("proto-' in eview
    and "SystemUndoGestureGate" in drag,
    # 景：caret lagfix 腿+UndoBlocks 系统投递
    "compose-lagfix" in simcaret
    and "system-undo-proto-on" in simundo
    and "system-undo-proto-off" in simundo,
    all(len(open(p).read().split("\n")) <= 1001
        for p in (
            "MomentEditorCompose.swift",
            "MomentEditorTextView.swift",
            "TitleTextField.swift",
            "MomentEditorText.swift",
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
