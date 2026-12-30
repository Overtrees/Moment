# verify_ios 分段 99：组 [434] BGAppRefresh
# 兜底补读（2026-12-30 等价调研推荐1：调用
# 触发+60s尾驻+离线队列维持，机会窗连桥拉
# 队列+diag异常拍冲发+续排下一窗）。负对照：
# handler 直 setTaskCompleted 不补读、未续排、
# 未连桥拉队列、diag 未冲发、完成非恰一次、
# 无自限预算任一即红。
echo "[434] BGAppRefresh兜底补读（负对照：直完成/未续排/未连桥即红）"
ord434=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
ops = code("MomentOps.swift")
live = code("MomentLiveOps.swift")
events = code("MomentBridgeEvents.swift")
checks = {
  # 注册面转单点：refresh handler 认
  # MomentBgRefresh.handle，不再直完成
  "handler_single": "MomentBgRefresh.handle" in live
      and "OPS bg refresh run" not in live,
  # 续排下一窗先行于补读
  "reschedule_first":
      ops.index("scheduleBackgroundTasks()")
      < ops.index("session.begin()"),
  # 窗内连桥拉队列：connectNow 认 bg-refresh
  # 来源、桥关/未配对/OPS 禁用即刻收口
  "connect_pull":
      'reason: "bg-refresh"' in ops
      and "bridge-off" in ops
      and "queueStatus?.pending" in ops,
  # diag 异常拍冲发：flushDiagNow 取消去抖
  # +聚合环+事件队列同冲，唤醒窗调用之
  "diag_flush": "func flushDiagNow()" in events
      and "flushDiagNow()" in ops,
  # 有界+恰一次：自限预算、finished 门、
  # expirationHandler 同门收尾
  "bounded_once": "windowBudget" in ops
      and "guard !finished" in ops
      and "expirationHandler" in ops
      and ops.count("setTaskCompleted") == 1,
  # 决策行带 src 分账
  "diag_src": "bg-refresh wake" in ops
      and "bg-refresh done" in ops
      and "src=bg-refresh" in ops,
  # 续排间隔认 15min 机会窗下限量级
  "earliest_15m": "addingTimeInterval(900)" in live,
}
bad = [k for k, v in checks.items() if not v]
print(",".join(bad))
PYEOF
)
[ -z "$ord434" ] && ok "CC434 BGAppRefresh兜底补读在位" \
  || bad "CC434 缺项：$ord434"
