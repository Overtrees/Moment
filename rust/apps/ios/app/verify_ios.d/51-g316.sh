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
  # 桥会话调用触发登记（2026-12-30 19:57 裁
  # 定取代待命登记）：connected 不登记、实际
  # 工作 noteBridgeTask 登记、完成尾驻清退、
  # 终局收口（负对照：连接态登记/无尾驻清退
  # /续期无在飞仍续命即红）
  "bridge_session":
      "func beginBridgeSession(renewal: Bool = false," in cont
      and "func endBridgeSession()" in cont
      and "func bridgeLinkChanged" in cont
      and "beginBridgeSession()" not in
          cont.split("func bridgeLinkChanged")[1]
              .split("private func scheduleBridgeIdleEnd")[0]
      and "beginBridgeSession(" in
          cont.split("func noteBridgeTask")[1]
              .split("func clearBridgeTask")[0]
      and "scheduleBridgeIdleEnd()" in
          cont.split("func noteBridgeTask")[1]
              .split("func clearBridgeTask")[0]
      and "CONTINUED bridge-session idle-end" in cont
      and "bridgeSessionId == nil" in cont
      and "CONTINUED bridge-session begin" in cont
      and open("MomentBridge.swift").read()
          .count("bridgeLinkChanged") >= 3,
  # 心跳进度可见：步进认总量比例、每拍占比
  # ≥0.1%（负对照：86400 总量固定 +1 的
  # 0.001%/拍恒停初值即红）+心跳 bump 刷
  # 新行内快照（负对照：只写系统 Progress
  # 不 bump，app 内进度恒停初值即红）
  "heartbeat_visible":
      __import__("re").search(
          r"done = min\(cap, done \+ max\(1, "
          r"total / (\d+)\)\)", cont) is not None
      and 1 / int(__import__("re").search(
          r"done = min\(cap, done \+ max\(1, "
          r"total / (\d+)\)\)", cont).group(1))
          >= 0.001
      and "self.bump()" in cont.split(
          "func startHeartbeat")[1].split(
          "func finish")[0]
      # 实况同拍：心跳段须调 LiveOps.update
      # 携 done/total（负对照：只写系统
      # Progress，灵动岛/锁屏 done 恒 0 即红）
      and "MomentLiveOps.shared.update(" in
          cont.split("func startHeartbeat")[1]
              .split("func finish")[0],
  # 按次呈现定版：待命会话不入任务行、完成
  # 短驻、桥按次行转记（负对照：会话行挂着
  # 或完成即消失无提示即红）
  "per_task_presentation":
      "!$0.value.isBridgeSession" in cont
      and "finishedSnapshots" in cont
      and "func noteBridgeTask" in cont
      and "func clearBridgeTask" in cont
      and "noteBridgeTask" in open(
          "MomentLiveOps.swift").read(),
  # 失败态整替：清扫不闪失败、待命过期不发
  # 失败通知、失败短驻（负对照：aborted 清扫
  # /会话失败通知/失败留 600s 即红）
  "failure_presentation":
      "result: .aborted" not in open(
          "MomentLiveOps.swift").read()
      and "if !s.isBridgeSession" in cont
      and "bridgeScheduler.isFailed" in open(
          "MomentLiveOps.swift").read(),
  # 待命过期正常收口+呈现失败判据（2026-12-30
  # 真机：桥会话系统过期回 false 呈岛面任务
  # 失败；诊断 invalid_params 翻岛。负对照：
  # 待命走 cancel/分发器认 code==ok 即红）
  "standby_expire_and_failure_class":
      "func markNormalEnd() -> Bool" in cont
      and "case .normalEnd:" in cont
      and "CONTINUED expired-standby" in cont
      and "s.core.markNormalEnd()" in cont
      and "countsAsFailure" in disp
      and 'success: code == "ok"' not in disp
      and "diagOpsTools.contains(name)" in disp
      # 主动续期负对照：过期后补 success 不覆盖
      # 系统失败呈现，须过期前收口+续登记；
      # 无续期调度即红
      and "CONTINUED standby-renew" in cont
      and "scheduleStandbyRenewal" in cont
      and "beginBridgeSession(renewal: true)" in cont
      and "func beginBridgeSession(renewal: Bool" in cont,
  # 灵动岛黑圆适配：compact/minimal 认进度环
  # （负对照：黑圆内仅小图标无进度即红）
  "island_ring":
      open("MomentLiveOpsWidget.swift").read()
          .count("LiveOpRing(") >= 2
      and ".trim(from: 0, to: fraction)" in open(
          "MomentLiveOpsWidget.swift").read(),
  # 系统岛面标题写者（2026-12-30 真机 300：
  # 自有样式扩展未捆绑 BUNDLE_WIDGET_EXT=0，
  # 真机岛面是持续处理系统面；从不 updateTitle
  # +副题同词+分数≈0 呈黑条没样式。负对照：
  # noteBridgeTask 不写岛面/心跳覆写真实计数
  # /终态词常驻不回待命即红）
  "island_system_title":
      "task.updateTitle(" in cont
      and "CONTINUED island-title" in cont
      and "writer?(title, subtitle)" in
          cont.split("func noteBridgeTask")[1]
              .split("func clearBridgeTask")[0]
      and "self.bridgeTask != nil" in
          cont.split("func startHeartbeat")[1]
              .split("func finish")[0]
      and "writer?(title, standby)" in
          cont.split("func clearBridgeTask")[1]
              .split("func cancelSession")[0]
      and "BUNDLE_WIDGET_EXT=0" in tail,
  # 副题贴合当前步骤（2026-12-30 真机 301：
  # 待命登记/消退回落副题=标题同词「桥连接/
  # 桥连接」。映射：待命=保活词、执行中=工具
  # 名+计数、终态=完成/失败词，标题副题永不
  # 重复。负对照：任一写者副题回落标题即红）
  "island_subtitle_mapping":
      "writer?(title, title)" not in cont
      and "subtitle: title" not in cont
      and cont.count("liveops.bridge_standby") >= 2
      and "subtitle == title" in
          cont.split("func noteBridgeTask")[1]
              .split("func clearBridgeTask")[0]
      and "title=\\(title) sub=\\(subtitle)" in cont
      and "title=\\(title) sub=\\(standby)" in cont,
  # 无扩展不假 request（2026-12-30 真机 301：
  # appex 未捆绑时前台 request 回成功但三态
  # 无扩展绘制=假在位、后台 visibility 连发。
  # 负对照：删探测门/认构建开关字面即红）
  "no_widget_no_request":
      "widgetExtensionBundled" in open(
          "MomentLiveOps.swift").read()
      and 'subdirectory: "PlugIns"' in open(
          "MomentLiveOps.swift").read()
      and "reason=no-widget-ext" in open(
          "MomentLiveOps.swift").read()
      and open("MomentLiveOps.swift").read()
          .index("widgetExtensionBundled else")
          < open("MomentLiveOps.swift").read()
          .index("Activity.request("),
}
# 实况开关门控 BG 系统面（2026-12-30 全面排
# 查缺格：开关只门控自有 Activity、待命/会话
# 照常登记岛面照显。负对照：begin 无开关门/
# 关开关不收口在位会话/开关写者不转发即红）
checks["live_switch_gates_bg"] = (
    "reason=live-off" in cont
    and "MomentLiveOps.liveActivityEnabled" in
        cont.split("func beginBridgeSession")[1]
            .split("func scheduleStandbyRenewal")[0]
    and "func liveSwitchChanged(on: Bool)" in cont
    and "endBridgeSession()" in
        cont.split("func liveSwitchChanged")[1]
            .split("func clearBridgeSession")[0]
    and "liveSwitchChanged(on: on)" in
        (open("MomentLiveOps.swift").read()
         + open("MomentLiveOpsNotify.swift")
             .read())
    and "CONTINUED live-switch" in cont)
# widgetURL 深链后台任务页（锁屏+灵动岛双面
# 同认单源、scheme 登记、onOpenURL 入系统面
# 队列直达 .status。负对照：任一面缺 widgetURL
# /scheme 未登记/深链不直达子页即红）
_app = open("MomentApp.swift").read()
_home = open("MomentHome.swift").read()
checks["widget_deeplink"] = (
    widget.count(".widgetURL(liveOpsDeepLink)") >= 2
    and "moment://background-tasks" in widget
    and "CFBundleURLSchemes" in tail
    and "<string>moment</string>" in tail
    and ".onOpenURL" in _app
    and '"background-tasks"' in _app
    and "case backgroundTasks" in
        open("MomentIOS27.swift").read()
    and "openBackgroundTasks()" in _home
    and "bridgeInitialStatus = true" in _home)
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord316" ] && ok "CC316 持续处理+实况呈现在位" \
  || bad "CC316 缺项：$ord316"
