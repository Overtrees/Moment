# verify_ios 分段 99：组 [467] 灵动岛调用
# 触发全套审计根治（2026-12-31）：①终局/
# 静默窗收口后尾随 ended 空转不复活会话；
# ②实况开关关即刻消退在位自有实况+长操作
# 不登记持续处理系统面；③桥长调用心跳刷
# staleDate；④场景/UITest ended 成败认真码。
echo "[467] 灵动岛全套审计（负对照：尾随复活/关开关驻留/长调用陈旧/恒报成功即红）"
ord467=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
live = code("MomentLiveOps.swift")
notify = code("MomentLiveOpsNotify.swift")
cont = code("MomentContinuedProcessing.swift")
scen = code("MomentBridgeScenariosEngine.swift")
uit = code("MomentBridgeUITestDriverRun.swift")

def judge(live, notify, cont, scen, uit):
    return {
        # ① 尾随 ended 守卫在 workEnded 记账前
        "stale_ended_guard":
            "guard bridgeScheduler.begun > 0"
            in live
            and live.index(
                "guard bridgeScheduler.begun > 0")
            < live.index(
                "bridgeScheduler.workEnded("),
        # ② 关开关消退在位 + 长操作登记门控
        "switch_off_ends_live":
            "func liveSwitchTurnedOff()" in live
            and "reason=user-off" in live
            and "liveSwitchTurnedOff()" in notify,
        "begin_gated":
            "if MomentLiveOps.liveActivityEnabled"
            in cont
            and "CONTINUED skip reason=live-off"
            in cont,
        # ③ 心跳起停成对
        "heartbeat":
            "startBridgeHeartbeat()" in live
            and "stopBridgeHeartbeat()" in live
            and "bridgeScheduler.inFlight > 0"
            in live,
        # ④ 成败认真码，无恒成功 ended 残留
        "scenario_success":
            "success: code == \"ok\"" in scen
            and "success: false" in scen,
        "uitest_success":
            "success: code == \"ok\"" in uit,
        # 拆文件守 1000 行
        "line_cap":
            live.count("\n") <= 1000,
    }

checks = judge(live, notify, cont, scen, uit)
neg = judge(
    live.replace(
        "guard bridgeScheduler.begun > 0",
        "guard true"),
    notify, cont, scen, uit)
checks["neg_stale_red"] = not all(neg.values())
neg2 = judge(
    live, notify.replace(
        "liveSwitchTurnedOff()", "noop()"),
    cont, scen, uit)
checks["neg_switch_red"] = not all(neg2.values())
bad = [k for k, v in checks.items() if not v]
print("OK" if not bad else "FAIL:" + ",".join(bad))
PYEOF
)
if [ "$ord467" != "OK" ]; then
  echo "  FAIL [467] $ord467"; fail=1
else
  echo "  ok [467] 灵动岛全套审计根治+双负对照"
fi
