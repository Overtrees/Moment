# verify_ios 分段 76：组 [346]（原 [342] 与
# 宿主 API 一期 iOS 组 [342] 撞号、后到顺延
# [346]，2026-12-27 静态门抽取 duplicate 根
# 治，断言内容不变；高级页推送
# 开关授权状态文本即时刷新，2026-12-27 真机
# 报：开启/关闭后状态文本不即时、返回重进才
# 变）。机制：开关写者 setNotifyEnabled 在系统
# 授权请求回调落定后才重读授权态回交消费方，
# 与权限页 finishRequest 同机制；消费方不得在
# 调用后抢先读授权态（弹窗未答读旧态）。负对
# 照：回调丢弃、消费方抢先读、完成不写状态
# 文本，任一即红。
echo "[346] 推送开关授权态即时刷新（负对照：回调丢弃/抢先读旧态即红）"
ord346=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
live = code("MomentLiveOps.swift") + code("MomentLiveOpsNotify.swift")  # 改判血统（2026-12-31 汇合拆分）：setNotifyEnabled 迁 LiveOpsNotify 分册，读面随迁
adv = code("MomentBridgeAdvanced.swift")
ext = code("MomentBridgeExtUX.swift")
# 融合批删高级页：权限摘要迁设置根页，
# summary_scenephase 指向随迁（2026-12-27
# 合并包合入改判，判据强度不变）。
setadv = code("MomentSettings.swift")
panel = open("../../web/plugin-host/panel.js").read()
# 改判：Web 胶水外置 connection.js，
# host 现读面随迁（plugin_host.rs 只装载）。
host = open("../../web/plugin-host/connection.js").read()
setter = live.split("static func setNotifyEnabled")[1] \
    .split("static var notifyEnabled")[0]
toggle = adv.split("bridge.notify\"")[1] \
    .split("divider")[0]
checks = {
  "callback_reread":
      "requestAuthorization" in setter
      and "notificationAuthStatus(completion)"
          in setter,
  "off_reread":
      setter.count(
          "notificationAuthStatus(completion)") >= 2,
  "consumer_waits":
      "setNotifyEnabled(" in toggle
      and "ui.authStatus = $0" in toggle
      and ".notificationAuthStatus" not in toggle,
  "hero_no_caps_dup":
      "status_connected_caps" not in ext
      and 'Lang.t("bridge.state_connected")' in ext,
  "summary_scenephase":
      "onChange(of: scenePhase)" in setadv
      and "permCenter.refreshAll()" in setadv,
  # Web 扩展消费面改判（2026-12-27 合并包
  # 合入）：panel 现读认 relay.getState()
  # 单一真源（旧 relay.state() 形态退役），
  # 快照 paired 只作 host 回落字段、panel
  # 不消费；host 双 getter 现读
  # MomentRelayClient.getState()。
  # 改判：panel 现读优先、快照字段只作
  # 无现读注入时回落（序位锁）；connection
  # 现读 MomentRelayClient.getState()。
  "web_relay_live":
      "relay.getState()" in panel
      and panel.index("relay.getState()")
          < panel.index("relay.paired")
      and "MomentRelayClient.getState()" in panel
      and "MomentRelayClient" in host
      and ".getState()" in host,
}
bad = [k for k, v in checks.items() if not v]
print("CC346 FAIL " + ",".join(bad) if bad
      else "CC346 OK")
PYEOF
)
if [ "$ord346" = "CC346 OK" ]; then
  ok "CC346 推送开关授权态即时刷新（回调落定重读回交/消费方不抢先读旧态）"
else
  bad "CC346 推送开关授权态刷新漂移：$ord346"
fi
