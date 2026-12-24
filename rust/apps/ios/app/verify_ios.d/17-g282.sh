# verify_ios 分段 17：组 [282]（光标位长按系统菜单锁）。
echo "[282] 光标位长按认系统菜单不跳行（持焦折叠光标近旁长按否决系统选词、UIMenuController 系统编辑菜单锚原光标、光标外长按选词不变；负对照：删否决回系统选词跳行、菜单改自研动作、光标外也否决、删震动/放行决策行/时延行任一即红）"
ord282=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
t = strip("MomentEditorTextView.swift")
m = strip("MomentEditorText.swift")
checks = {
  # 裁决单点：长按分叉先段级否决、再光标近旁
  # 否决选词弹菜单，决策行带 caret 前后真值。
  "veto_decision": "caretLongPressMenuHit(point: point)" in t
      and "verdict=caret-menu" in t
      and "caretBefore=" in t
      and "src=editor-text" in t,
  # 近旁判据认光标矩形扩边且只限持焦折叠无组
  # 字——光标外/选区/非持焦长按全认系统。
  "caret_proximity": "caretRect(for: pos)" in m
      and "selectedRange.length == 0" in m
      and "markedTextRange == nil" in m
      and "isFirstResponder" in m,
  # 呈现认系统编辑菜单交互+系统建议动作，锚
  # 认原光标矩形，不自研菜单动作不移光标。
  "system_menu": "UIMenuController.shared.showMenu" in m
      and "selectedTextRange =" not in m.split(
          "caretLongPressMenuHit")[1],
  # 呈现前复核光标未动，动了弃呈现记行。
  "stale_guard": "verdict=caret-menu-skip" in m
      and "selectedRange.location == caret" in m,
  # 删层回系统（22:31 裁定）：不叠等值谓词/
  # 自备震动/已在位分支，近旁只认矩形扩边、
  # 呈现认系统 showMenu；只补放行/呈现决策行。
  "no_extra_layer": "prepareCaretMenuHaptic" not in m
      and "impactOccurred" not in m
      and "isMenuVisible" not in m,
  "allow_diag": "verdict=system-select" in t
      and "nearOff=" in t and "msHold=" in t,
  "present_diag": "verdict=caret-menu-present" in m
      and "msPresent=" in m
      and m.count("markedTextRange == nil") >= 2,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord282" ] && ok "LP282 光标位长按系统菜单在位、选词否决只限光标近旁" \
  || bad "LP282 光标位长按菜单缺项：$ord282"
