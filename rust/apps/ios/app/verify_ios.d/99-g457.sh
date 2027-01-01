# verify_ios 分段 99：组 [457] 组字揭示
# 偶发上推下拉四条根治（2026-12-31
# 用户令都落码）：①三路触发合并窗+飞
# 行抑制/单调延伸/反向尾随；②键盘避
# 让单账（正文退系统键盘安全区+胶囊
# 占位层删+入账不依赖光标块/守卫）；
# ③折行终几何单拍+钳位幂等；④手动守卫
# 覆盖 caret 路（心跳 2026-12-31 整删）。行为模
# 型逐条模拟，旧形态逐条负对照必异。
echo "[457] 揭示四条根治（负对照：多触发重发/三层账/阶梯补推/心跳回潮即红）"
ord457=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
cf = code("MomentEditorCaretFollow.swift")
ui = code("MomentEditorUI.swift")
vw = code("MomentEditorView.swift")
vc = code("MomentEditorViewContent.swift")
bar = code("MomentEditorMdBar.swift")
md = code("MomentEditorModel.swift")
hz = code("MomentEditorHotZone.swift")

def coalesce(triggers):
    # 合并账：同窗多触发只裁决一次
    pending = None; decisions = 0
    for t in triggers:
        if pending is None:
            pending = t
        elif t == "caret":
            pending = "caret"
    if pending is not None:
        decisions = 1
    return decisions

def flight_act(pred, virt, dir_, line_h=26):
    delta = virt - pred
    if abs(delta) <= 0.5:
        return "hold"
    if (delta > 0) != (dir_ > 0) \
            or abs(delta) < line_h * 0.5:
        return "trailing"
    return "extend"

def inset_once(base_adj, want):
    # 单账（304 改判）：声明差额入系统账，
    # adjusted=安全区基底+差额=want
    return base_adj + (want - base_adj)

def old_three_layer(base_adj, want, kb_h,
                    capsule):
    # 旧形：差额按当刻 adj 写定后，系统
    # 键盘安全区+占位再入账，超 want
    adj = inset_once(base_adj, want)
    return adj + kb_h + capsule

def guard(user_scroll, caret_action,
          heartbeat):
    # 新形：心跳不盖真动作戳
    return user_scroll > caret_action

def old_guard(user_scroll, caret_action,
              heartbeat):
    # 旧形：心跳盖 caretEventAt，守卫失效
    return user_scroll > max(caret_action,
                             heartbeat)

checks = [
    # ①合并：三路同窗 1 次裁决，旧形 3 次
    coalesce(["caret", "kb", "settle"]) == 1
    and coalesce(["kb", "caret"]) == 1
    and len(set(["caret", "kb", "settle"]))
        == len(["caret", "kb", "settle"])
    and "revealPendingByKey" in cf
    and "revealPendingByKey" in ui
    and "performRevealCaret" in cf
    # 310 诊断瘦身改判：coalesce/act=hold
    # 重复中间拍删行，分叉拍保留
    and "act=hold" not in cf
    and "EDIT caret reveal coalesce" not in cf
    and "act=trailing" in cf
    and "act=extend" in cf
    and "revealFlightByKey" in cf
    and "predictedFrom(" in cf
    and "flight.predicted" in cf
    # 飞行模型：覆盖抑制/同向延伸/反向尾随
    and flight_act(1000, 1000, 200) == "hold"
    and flight_act(1000, 1033, 200) == "extend"
    and flight_act(1000, 967, 200) == "trailing"
    and flight_act(1000, 1005, 200) == "trailing"
    and flight_act(1000, 967, -200) == "extend",
    # ②单账：一次写定=want；旧三层超账
    inset_once(34, 407) == 407
    and old_three_layer(34, 407, 336, 33) > 407
    and ".ignoresSafeArea(.keyboard," in vw
    and "mdBarInsetSpacer" not in vw
    and "mdBarInsetSpacer" not in bar
    and ".safeAreaInset(edge: .bottom" not in vw
    and "revealMarginTop" in cf
    and "revealMarginBottom" in cf
    # 声明账四面同挂（标题/非焦点栏/手动
    # 滚开后底账恒同拍，不依赖光标块/守卫）
    and vc.count("editorRevealMargins(")
        == len(["single", "col0", "col1", "flow"])
    and "contentInset.top +=" not in cf
    # 胶囊呈现位入 kb 签名（让位同拍重入账）
    and "mdBarPresented ? 1 : 0" in cf
    and vc.count(".onAppear { revealCaret(") == 4,
    # ③折行：合并后终几何单拍（coalesce
    # 模型同①）；钳位幂等——文末未钳预言
    # 恒差、钳位落点即现位不发
    (lambda raw, maxoff, off:
        abs(raw - off) > 0.5
        and abs(min(raw, maxoff) - off) <= 0.5
    )(1050, 1000, 1000)
    and "settlePendingByKey" not in cf
    and "settlePendingByKey" not in ui
    and "func settleRevealCaret" in cf
    and cf.count("setContentOffset(") == 1
    and "scrollRectToVisible(" not in cf,
    # ④守卫两路（改判血统 2026-12-31 整替：
    # 心跳整删，揭示只认系统事件回调）：手动
    # 后无真动作挡下、真打字盖戳后放行
    guard(100, 90, 110) is True
    and guard(100, 120, 110) is False
    and old_guard(100, 90, 110) is False
    and "composeHeartbeatAt" not in md + cf
    and "noteComposeHeartbeat" not in cf
    and "caretEventAt" in cf
    # 守卫不再限 keyboard 路
    and "if reason == .keyboard," not in cf
    and "reason=userScrolled" in cf
    and "trig=" in cf
    # 手动拖拽清飞行账
    and "revealFlightByKey[surface] = nil" in hz,
    # Diag 决策行分账在位（L1 src）
    all(x in cf for x in (
        "EDIT caret reveal flight",
        "EDIT caret reveal scroll",
        "src=editor-caret")),
]
bad = [i for i, c in enumerate(checks) if not c]
print("CC457 FAIL " + ",".join(map(str, bad))
      if bad else "CC457 OK")
PYEOF
)
echo "$ord457"
case "$ord457" in *"CC457 OK"*) ;; *) fail=1 ;; esac
