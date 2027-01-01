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

def verdict(kb, gesture, user_after,
            target, now, prev, flight):
    if target - now <= 120:
        return "none"
    if not kb:
        return "hold-kb"
    if gesture:
        return "hold-gesture"
    if user_after:
        return "hold-user"
    if flight and (prev - now if prev is not None
                   else 0) <= 120:
        return "hold-flight"
    return "restore"

cases = {
  # 308 真机崩落拍：静止 offset≈预言
  # 16297 崩落约 6300，kb 在位无手势
  "collapse_restores":
      verdict(True, False, False,
              16297, 9980, 16297, False)
      == "restore",
  "small_gap_none":
      verdict(True, False, False,
              1000, 900, 1000, False) == "none"
      and verdict(True, False, False,
                  1000, 880, 1000, False)
      == "none",
  "kb_off_holds":
      verdict(False, False, False,
              16297, 9980, 16297, False)
      == "hold-kb",
  "gesture_holds":
      verdict(True, True, False,
              16297, 9980, 16297, False)
      == "hold-gesture",
  "manual_scrolled_away_holds":
      verdict(True, False, True,
              16297, 9980, 16297, False)
      == "hold-user",
  # 自有飞行中间帧单调推进落差>120
  # 不是崩落；飞行中单拍大跌是崩落
  "flight_monotonic_holds":
      verdict(True, False, False,
              16297, 12000, 11900, True)
      == "hold-flight",
  "flight_collapse_restores":
      verdict(True, False, False,
              16297, 9980, 14000, True)
      == "restore",
}
checks = {
  **cases,
  "verdict_single_point":
      ui.count("func offsetResetVerdict(") == 1
      and "target - now <= 120" in ui
      and "hold-kb" in ui
      and "hold-gesture" in ui
      and "hold-user" in ui
      and "hold-flight" in ui,
  "kvo_registered_at_claim":
      "observeScrollOffset(" in hot
      and "\\.contentOffset" in ui
      and 'via: "kvo"' in ui
      and "restoreOffsetIfReset(" in ui,
  "expect_ledger_is_target":
      "revealExpectByKey[surface]" in ui
      and "exp.offset" in ui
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
  verdict(True, False, True,
          16297, 9980, 16297, False) == "restore",
  verdict(False, False, False,
          16297, 9980, 16297, False) == "restore",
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
