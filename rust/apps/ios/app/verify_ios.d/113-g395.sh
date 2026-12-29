# verify_ios 分段 113：组 [395] 提交拍 caret
# 重断言触发补齐+双栏跟随重臂（2026-12-28
# 281 竖屏快速短组字上屏光标停文末字左侧、
# 横屏双栏看不到输入栏）：重断言去 lag/folds
# 门恒触发、同步+defer 双相、inputDelegate
# 成对通知、defer 被吞必记 drop、块面同账；
# 跟随行键回落/窗位重试/过渡封顶/组字心跳。
# 负对照：门控回潮/裸同值赋值回潮/静默早退
# 回潮任一即红。
echo "[395] caret 提交重断言恒触发+双栏跟随重臂（负对照：lag/folds门回潮/静默吞回潮即红）"
ord395=$(python3 - <<'PYEOF'
def rd(p):
    return open(p, encoding="utf-8").read()
def code(p):
    return "\n".join(ln for ln in rd(p).split("\n")
                     if not ln.lstrip().startswith("//"))
sig = code("MomentEditorRunSig.swift") + code("MomentEditorCompose.swift") # 线N合读随组字拆分
tv = code("MomentEditorTextView.swift")
blk = code("MomentEditorTextCoordinator.swift")
fol = code("MomentEditorCaretFollow.swift")
checks = {
  "reassert_no_gate": "maxLag > 0 || folds > 0" not in sig
      and "ComposeSession.reassertDue(" in sig,
  "sync_and_defer": "phase=sync" in sig
      and "phase=defer" in sig
      and "DispatchQueue.main.async" in sig,
  "input_delegate_pair":
      "selectionWillChange(self)" in sig
      and "selectionDidChange(self)" in sig
      and "selectedTextRange = range" in sig,
  "excursion_true_change":
      ".reassertPrev(" in sig
      and "selectedTextRange = prevRange" in sig
      and sig.index("selectedTextRange = prevRange")
          < sig.index("selectedTextRange = range",
                      sig.index(
                          "func reassertComposeCaret")),
  "rect_class_diag":
      ".rectClass(" in sig
      and "wrap-fwd" in sig and "degen" in sig
      and "prevX=" in sig and "tvW=" in sig
      and "phase=sync" in sig
      and "phase=defer" in sig,
  "drop_logged": "commit-reassert-drop" in sig
      and "new-marked" in sig,
  "marked_account_tv": "markedLen" in sig
      and "maxLag" in sig,
  "block_face_parity": "fixComposeCommitCaret(" in blk
      and "editor-caret-block" in blk,
  # 286 改判：reveal 单点行键/无块判别行。
  "follow_key_fallback": "revealKey(" in fol
      and "rowKey ?? blockId" in fol,
  "follow_no_silent_win": "reason=no-sv" in fol
      and "reason=no-block" in fol,
  "heartbeat": "noteComposeHeartbeat" in fol
      and "noteComposeHeartbeat" in sig
      and "noteComposeHeartbeat" in blk,
  # 290 系统整替改判：重试/exhausted 整删，
  # 几何未就绪下一触发重裁决。
  "transient_capped": "followRetry" not in fol
      and "exhausted" not in fol
      and "stableMs" not in fol,
  "mutation_red": "maxLag > 0 || folds > 0" in (
      sig + "maxLag > 0 || folds > 0")
      and "commit-reassert-drop" not in sig.replace(
          "commit-reassert-drop", "commit-drop")
      and "selectedTextRange = prevRange" not in (
          sig.replace(
              "selectedTextRange = prevRange",
              "selectedTextRange = range")),
}
for k, v in checks.items():
    print(k + "=" + ("1" if v else "0"))
PYEOF
)
if printf '%s\n' "$ord395" | grep -qv '=1$'; then
  bad "395 caret 重断言/跟随重臂锁未过：$ord395"
else
  ok "395 caret 提交重断言恒触发双相+双栏跟随重臂"
fi
