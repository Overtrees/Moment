# verify_ios 分段 99：组 [499]（锁屏卡呈现
# 窗口+终态驻留+信息密度+失败直达）。
# 2027-01-01 真机：锁屏卡从没见过。定因呈
# 现窗口太短——桥活动完成即 immediate 消
# 退、操作类只驻 15s，用户锁屏时已消退。
# 行为：终态驻留认 lingerSeconds 单源（完
# 成 60s/失败 120s，dismissalPolicy 时长，
# 开关关/清扫仍 immediate）；长任务显预计
# 剩余 etaLabel+计数/百分比，短任务只显步
# 名；失败态深链 failed=1 直达失败筛选。
# 负对照：驻留回 immediate/15s、密度判据
# 脱钩、失败链回普通链即红。
echo "[499] 锁屏驻留+密度+失败直达（负对照：immediate 回潮即红）"
ord499=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
widget = code("MomentLiveOpsWidget.swift")
ops = code("MomentLiveOps.swift") + code("MomentLiveOpsLabels.swift")  # SZ216拆分合读
attrs = code("MomentLiveOpsAttributes.swift")
app = code("MomentApp.swift")
adv = code("MomentBridgeAdvanced.swift")

def linger_ok(o):
    return ("static func lingerSeconds" in o
        and "result == .ok ? 30 : 60" in o
        and "Self.lingerSeconds(" in o
        and "addingTimeInterval(15)" not in o
        and "linger=" in o)

def bridge_ok(o):
    seg = o.split("func endBridgeLive", 1)[1] \
        .split("func sweepBridge", 1)[0] \
        if "func endBridgeLive" in o else ""
    return "immediate: true" not in seg

def eta_ok(o, a):
    return ("static func etaLabel" in o
        and "elapsed >= 30" in o
        and "etaLabel:" in o
        and "var etaLabel" in a)

def density_ok(w):
    return ("func liveOpsShowsProgress" in w
        and w.count("liveOpsShowsProgress(s)") >= 3
        and "func liveOpsCount" in w
        and "Text(liveOpsCount(s))" in w
        and w.count("DynamicIslandExpandedRegion(") == 4
        and "LiveOpBadge" in w
        and "s.etaLabel" in w)

def failed_ok(w, app, adv, o):
    return ("background-tasks?failed=1" in w
        and w.count("liveOpsFailedDeepLink") >= 3
        and "pendingFailureDetail = true" in app
        and "consumeFailureDetail()" in adv
        and "ui.failedOnly = true" in adv
        and "static var pendingFailureDetail" in o)

checks = {
  "linger": linger_ok(ops),
  "bridge": bridge_ok(ops),
  "eta": eta_ok(ops, attrs),
  "density": density_ok(widget),
  "failed": failed_ok(widget, app, adv, ops),
}
mutants = [
  linger_ok(ops.replace(
      "result == .ok ? 30 : 60",
      "result == .ok ? 15 : 15", 1)),
  bridge_ok(ops.replace(
      "step: Lang.t(failed",
      "immediate: true, step: Lang.t(failed", 1)
      if "func endBridgeLive" in ops else ops),
  eta_ok(ops.replace(
      "elapsed >= 30", "elapsed >= 0", 1), attrs),
  density_ok(widget.replace(
      "liveOpsShowsProgress(s)", "true", 3)),
  failed_ok(widget.replace(
      "background-tasks?failed=1",
      "background-tasks", 1), app, adv, ops),
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok
      else "")
PYEOF
)
[ -z "$ord499" ] && ok "CC499 终态驻留30/60+密度+失败直达在位" \
  || bad "CC499 缺项：$ord499"
