# verify_ios 分段 99：组 [487]（310 锚
# 行整删+KVO 同拍恢复守卫复活锁；309
# 锁 [484] 随锚行退役不复用号）。行为
# 模型认判据单点 offsetResetVerdict：
# kb 在位/无手势/未手动滚开/落差>120
# 才同拍恢复，飞行窗单调推进 hold、
# 飞行中大跌恢复。负对照：判据任一门
# 删/手动接管不清预言账/锚行回潮即红。
echo "[487] 锚行整删+飞行回308+KVO同拍恢复守卫（负对照：删判据门/手动抢回/锚行回潮即红）"
ord487=$(python3 - <<'PYEOF'
import glob

def code(p):
    return "\n".join(
        ln for ln in open(p).read().splitlines()
        if not ln.strip().startswith("//"))

ui = code("MomentEditorUI.swift")
hot = code("MomentEditorHotZone.swift")
fol = code("MomentEditorCaretFollow.swift")
content = code("MomentEditorViewContent.swift")
restore = code("MomentEditorScrollRestore.swift")
allswift = "\n".join(code(p) for p in
                     glob.glob("Moment*.swift"))

# 241 三件模型：合法域钳制恒优先
# (kb/动画/预言账无关,手势除外)、
# 动画窗内不恢复目标、观测账实测
def verdict(now, target, kb, gesture,
            animating, user_after,
            min_y, max_y):
    legal = min(max(now, min_y), max_y)
    clamped = (min(max(target, min_y), max_y)
               if target is not None else None)
    gap = (clamped if clamped is not None
           else now) - now
    if gesture:
        return ("hold-gesture"
                if abs(legal - now) > 0.5
                or gap > 120 else "none")
    if abs(legal - now) > 0.5:
        return "clamp-legal"
    if animating:
        return "hold-flight" if gap > 120 else "none"
    if not kb:
        return "hold-kb" if gap > 120 else "none"
    if user_after:
        return "hold-user" if gap > 120 else "none"
    return "restore" if gap > 120 else "none"

cases = {
  # 308 崩落拍静止恢复
  "collapse_restores":
      verdict(9980, 16297, True, False,
              False, False, -100, 20000)
      == "restore",
  "small_gap_none":
      verdict(900, 1000, True, False,
              False, False, -100, 20000)
      == "none",
  "kb_off_holds_target":
      verdict(9980, 16297, False, False,
              False, False, -100, 20000)
      == "hold-kb",
  # 241①收键盘越合法域:kb 关/无预言
  # 账/动画窗内均钳制恒优先
  "clamp_legal_kb_off_no_target":
      verdict(6378, None, False, False,
              False, False, -100, 6083)
      == "clamp-legal",
  "clamp_legal_beats_animating":
      verdict(6378, 16297, True, False,
              True, False, -100, 6083)
      == "clamp-legal",
  "gesture_holds_even_illegal":
      verdict(6378, None, False, True,
              False, False, -100, 6083)
      == "hold-gesture",
  "manual_scrolled_away_holds":
      verdict(9980, 16297, True, False,
              False, True, -100, 20000)
      == "hold-user",
  # 241②动画窗内大跌同 hold 不 snap
  # (240 互打 34 次),落定复检恢复
  "flight_monotonic_holds":
      verdict(12000, 16297, True, False,
              True, False, -100, 20000)
      == "hold-flight",
  "flight_collapse_also_holds":
      verdict(9980, 16297, True, False,
              True, False, -100, 20000)
      == "hold-flight",
}
checks = {
  **cases,
  "verdict_single_point":
      ui.count("func offsetResetVerdict(") == 1
      and "clamp-legal" in ui
      and "gap > 120" in ui
      and "hold-kb" in ui
      and "hold-gesture" in ui
      and "hold-user" in ui
      and "hold-flight" in ui,
  # 241③观测账只认实测:两写点均认
  # sv.contentOffset.y/now 实测值,
  # 恢复写不预写目标
  "observed_actual_only":
      "offsetObservedByKey[surface] = clamped"
      not in ui
      and "offsetObservedByKey[surface] = writeY"
      not in ui
      and ui.count(
          "offsetObservedByKey[surface] =") == 2,
  "kvo_registered_at_claim":
      "observeScrollOffset(" in hot
      and "\\.contentOffset" in ui
      and 'via: "kvo"' in ui
      and "restoreOffsetIfReset(" in ui,
  "expect_ledger_is_target":
      "revealExpectByKey[surface]" in ui
      and "exp?.offset" in ui
      and "ui.revealExpectByKey[surface] = (" in fol,
  "decision_lines_restored":
      "EDIT caret offset-reset" in ui
      and "EDIT caret transient-hold" in ui
      and "src=editor-caret" in ui
      and "offsetjump" in fol,
  "manual_takeover_clears_expect":
      "ui.revealExpectByKey[surface] = nil" in hot
      and "ui.revealFlightByKey[surface] = nil" in hot,
  "kb_hide_clears_expect":
      "revealExpectByKey = [:]" in ui
      and "revealFlightByKey = [:]" in ui,
  "restore_writer_clears_first":
      "ui.revealExpectByKey[item.surface] = nil"
      in restore,
  "flight_back_308":
      "revealFlightByKey" in fol
      and "sv.setContentOffset(" in fol
      and "act=extend" in fol
      and "act=hold" not in fol
      and "EDIT caret reveal coalesce" not in fol
      and "act=trailing" in fol
      and "act=extend" in fol,
  # 310 输入态诊断瘦身：删重复拍/中间
  # 态，留文末监控/offsetjump/落点终
  # 态/守卫判据行，导出可见级不变
  "diag_slim_deleted":
      all(x not in allswift for x in (
          "EDIT caret reveal coalesce",
          "act=hold",
          "EDIT compose measure",
          "EDIT compose prewarm",
          "EDIT caret typing",
          "EDIT caret present",
          "EDIT caret deliver consumed")),
  "diag_slim_kept":
      all(x in allswift for x in (
          "EDIT caret compose-geo",
          "EDIT caret marked-call",
          "EDIT caret reveal offsetjump",
          "EDIT caret reveal key=",
          "EDIT caret reveal scroll",
          "EDIT caret offset-reset",
          "EDIT caret transient-hold",
          "EDIT caret tv-reveal suppressed",
          "EDIT compose clamp-strip",
          "EDIT compose shift",
          "EDIT compose cost",
          "EDIT kb frame",
          "EDIT caret reveal skip",
          "act=extend", "act=trailing",
          "act=overshoot")),
  "anchor_ban":
      ".scrollPosition(" not in allswift
      and "scrollTargetLayout" not in allswift
      and "scrollAnchor" not in allswift
      and "scrollToAnchor(" not in allswift
      and "defaultScrollAnchor" not in content,
}
# 变异负对照：删任一判据门/手动清账/
# 锚行回潮，模型或源码锚恰红
mutants = [
  verdict(9980, 16297, True, False,
          False, True, -100, 20000) == "restore",
  verdict(9980, 16297, False, False,
          False, False, -100, 20000) == "restore",
  verdict(9980, 16297, True, False,
          True, False, -100, 20000) == "restore",
  verdict(6378, None, False, False,
          False, False, -100, 6083) != "clamp-legal",
  "ui.revealExpectByKey[surface] = nil"
  not in hot.replace(
      "ui.revealExpectByKey[surface] = nil", ""),
  ".scrollPosition(" not in (
      allswift + ".scrollPosition(id: x)"),
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok
      else "")
PYEOF
)
[ -z "$ord487" ] && ok "CC487 KVO守卫判据+锚行禁令在位" \
  || bad "CC487 缺项：$ord487"
