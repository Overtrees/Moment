# verify_ios 分段 51：组 [316]（iOS 26 持续
# 处理+实况呈现锁）。负对照：取消后翻成功、
# 过期重复断、呈现终态与执行终态分叉、后台
# 冒充登记、通配 identifier 未登记、五语缺键
# 即红。
echo "[316] 持续处理取消即断/过期恰一次/呈现同源（负对照：取消翻成功、后台冒充登记即红）"
ord316=$(python3 - <<'PYEOF'
import json
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
cont = strip("MomentContinuedProcessing.swift")
host = strip("MomentBridgePluginHost.swift") + strip("MomentBridgePluginHostOps.swift")  # HostOps拆分合读（driveUI搬移，线K）
disp = strip("MomentBridgeTools.swift")
attrs = strip("MomentLiveOpsAttributes.swift")
widget = strip("MomentLiveOpsWidget.swift")
tail = open("build-app2.d/10-tail.sh").read()
core = open("build-app2.d/01-core.sh").read()
langs = {}
for code in ("zh-CN", "zh-TW", "en-US",
             "ja-JP", "ko-KR"):
    langs[code] = json.load(open(
        "../../web/lang/%s.json" % code))
checks = {
  # 纯核心：取消恰一次、取消后 finish 恒失败、
  # 心跳 90% 封顶、进度单调钳制
  "core_cancel_once":
      "mutating func cancel() -> Bool" in cont
      and "case .cancelled:" in cont
      and "state = .finished(false)" in cont
      and "total * 9 / 10" in cont,
  # 登记面：iOS26 门+前台门+动态 register+
  # strategy fail+拒降级记行
  "register_gates":
      "#available(iOS 26.0" in cont
      and "reason=not-foreground" in cont
      and "reason=unsupported-os" in cont
      and "BGContinuedProcessingTaskRequest" in cont
      and "request.strategy = .fail" in cont
      and "reason=submit-failed" in cont,
  # 过期单点断：expirationHandler->expire->
  # onCancel+实况收口
  "expire_cuts":
      "task.expirationHandler" in cont
      and "onCancel?()" in cont
      and "CONTINUED expired" in cont,
  # 插件面：begin/finish/progress 三挂点+
  # 取消后 call/ui 全拒 plugin_cancelled
  "plugin_hooks":
      "MomentContinuedProcessing" in host
      and "session.cancel()" in host
      and host.count('"plugin_cancelled"') >= 2
      and "kind: .plugin" in host,
  # MCP 长操作面：begin/finish 同挂点
  "mcp_hooks":
      "MomentContinuedProcessing" in disp
      and "kind: .bridgeOp" in disp,
  # 呈现同源：finish 入参即实况 result+后台
  # 通知尊重偏好
  "presentation_same_source":
      "result: ok ? .ok : .failed" in cont
      and "MomentLiveOps.notifyEnabled" in cont
      and 'case plugin = "plugin"' in attrs
      and "case .plugin:" in widget,
  # plist 通配+构建清单+五语键
  "plist_build_lang":
      "com.canopies.moment.continued.*" in tail
      and "MomentContinuedProcessing.swift" in core
      and all("liveops.continued_plugin" in d
              and "liveops.cancelled" in d
              for d in langs.values()),
  # 前缀按实际 Bundle ID 派生（负对照：写死
  # 原包名 continued 前缀即红）+plist 双前缀
  "prefix_derived_dual":
      "Bundle.main.bundleIdentifier" in cont
      and '"com.canopies.moment.continued."' not in cont
      and "app.tiger4240.lychee1720.continued.*" in tail
      and "app.tiger4240.lychee1720.bg.processing" in tail,
  # 桥会话级登记：connected 登记/终局收口单
  # 点+协调器接线+幂等守卫（负对照：逐调用
  # 登记或无终局收口即红）
  "bridge_session":
      "func beginBridgeSession()" in cont
      and "func endBridgeSession()" in cont
      and "func bridgeLinkChanged" in cont
      and "bridgeSessionId == nil" in cont
      and "CONTINUED bridge-session begin" in cont
      and open("MomentBridge.swift").read()
          .count("bridgeLinkChanged") >= 3,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord316" ] && ok "CC316 持续处理+实况呈现在位" \
  || bad "CC316 缺项：$ord316"
