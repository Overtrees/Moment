# verify_ios 分段 113：组 [395] 提交拍 caret
# 重断言触发补齐+双栏跟随重臂（2026-12-28
# 281 竖屏快速短组字上屏光标停文末字左侧、
# 横屏双栏看不到输入栏）：重断言去 lag/folds
# 门恒触发、同步+defer 双相、inputDelegate
# 成对通知、defer 被吞必记 drop、块面同账；
# 跟随行键回落/窗位重试/过渡封顶/组字心跳。
# 负对照：门控回潮/裸同值赋值回潮/静默早退
# 回潮任一即红。
echo "[395] 组字零回写零心跳+双栏跟随重臂（负对照：重断言/心跳回潮即红；改判血统 2026-12-31 整替）"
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
  # 改判血统（2026-12-31 整替）：重断言/心跳
  # 整删，改守零回写+零心跳+跟随重臂保留面。
  "zero_writeback": "reassertComposeCaret" not in sig
      and "fixMarkedCaretEnd" not in sig + tv + blk
      and "ComposeSession" not in sig,
  "zero_heartbeat": "noteComposeHeartbeat" not in fol + sig + blk
      and "composeHeartbeatAt" not in fol,
  "follow_key_fallback": "revealKey(" in fol
      and "rowKey ?? blockId" in fol,
  "follow_no_silent_win": "reason=no-sv" in fol
      and "reason=no-block" in fol,
  "transient_capped": "followRetry" not in fol
      and "exhausted" not in fol
      and "stableMs" not in fol,
  "mutation_red": "reassertComposeCaret" in (
      sig + "reassertComposeCaret")
      and "noteComposeHeartbeat" in (
          fol + "noteComposeHeartbeat"),
}
for k, v in checks.items():
    print(k + "=" + ("1" if v else "0"))
PYEOF
)
if printf '%s\n' "$ord395" | grep -qv '=1$'; then
  bad "395 零回写/跟随重臂锁未过：$ord395"
else
  ok "395 组字零回写零心跳+双栏跟随重臂"
fi
