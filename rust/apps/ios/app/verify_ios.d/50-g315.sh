# verify_ios 分段 50：组 [315]（档3 指令队列
# +快捷指令 Intent 锁）。负对照：无标记离线
# 假装入队、队列无上限静默丢、过期仍下发、
# 加密帧被中继解密、重下发重复执行、吊销不
# 清队列、Intent 绕宿主权限门即红。
echo "[315] 离线队列上限/TTL/去重/吊销清队+三Intent宿主门（负对照：静默丢、过期下发、重复执行即红）"
ord315=$(python3 - <<'PYEOF'
import json
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
proto = strip("MomentBridgeProtocol.swift")
disp = strip("MomentBridgeTools.swift")
coord = strip("MomentBridge.swift")
settings = strip("MomentBridgeSettings.swift") + strip("MomentBridgeExtUX.swift") + strip("MomentBridgeAdvanced.swift")
ios27 = strip("MomentIOS27.swift")
worker = open("../../../../bridge/relay/"
              "worker.js").read()
langs = {}
for code in ("zh-CN", "zh-TW", "en-US",
             "ja-JP", "ko-KR"):
    langs[code] = json.load(open(
        "../../web/lang/%s.json" % code))
checks = {
  # 清单两新工具 + 中继描述符同批（58 件）
  "manifest_58": all(
      ('"%s"' % n) in proto
      and ('name: "%s"' % n) in worker
      for n in ("queue_list", "queue_result")),
  # 入队口径：_queue 标记才入队、无标记维持
  # app_offline、在线剥标记不进设备帧
  "enqueue_optin":
      "args._queue" in worker
      and "enqueueCall" in worker
      and '"app_offline"' in worker
      and "delete clean._queue" in worker,
  # 上限/TTL：pending 50 满回 queue_full、
  # TTL 钳制、过期标 expired 不下发
  "caps_ttl_expire":
      "QUEUE_PENDING_MAX = 50" in worker
      and '"queue_full"' in worker
      and "QUEUE_TTL_MAX_MS" in worker
      and "queueExpire" in worker
      and '"expired"' in worker,
  # 回前台下发：completeAuth 触发 drain、
  # 顺序逐条、_queueId 随帧、queue_status 帧
  "drain_on_auth":
      "drainQueue(ws)" in worker
      and "_queueId: next.queueId" in worker
      and '"queue_status"' in worker
      and '"queue_status"' in coord,
  # App 去重：已执行集落盘上限 100、命中回
  # deduped 不重复执行、done 收口落账
  "app_dedupe":
      "bridgeQueueExecutedIds" in disp
      and '"deduped": true' in disp
      and "markQueueExecuted(queueId)" in disp,
  # 中继执行两件：App 误达回 relay-executed，
  # 结果未知回 queue_not_found，list 不回参数
  # [342] 改判：中继四件集单源迁声明层
  "relay_executed":
      "relayExecutedTools" in disp
      and "relay-executed" in disp
      and '"queue_not_found"' in worker,
  # 吊销清队列
  "revoke_clears":
      'storage.delete("queue")' in worker,
  # 三 Intent：后台执行、宿主门复用（插件宿
  # 主 run + 协调器 connectNow）、通知尊重偏好
  "intents":
      all(n in ios27 for n in (
          "RunOpsSuiteIntent", "FetchQueueIntent",
          "RunPluginIntent"))
      and ios27.count("openAppWhenRun: Bool = false") >= 3
      and "BridgePluginHost.shared.run(" in ios27
      and 'connectNow(reason: "intent_queue")' in ios27
      and "MomentLiveOps.notifyEnabled" in ios27
      and "app.moment.official." in ios27,
  # 扩展页队列呈现 + 自动化指引 + 五语键齐
  # 2026-12-31 改判：队列摘要精简单源
  # BridgeQueueSummary，旧五状态长串键退役
  "settings_lang":
      "BridgeQueueSummary" in settings
      and "bridge.adv_shortcuts" in settings
      and all(
          "bridge.queue_summary" in d
          and "bridge.queue_status" not in d
          and "bridge.adv_shortcuts" in d
          and "bridge.intent_ops_title" in d
          and "bridge.intent_queue_title" in d
          and "bridge.intent_plugin_title" in d
          for d in langs.values()),
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord315" ] && ok "CC315 档3队列+快捷指令在位" \
  || bad "CC315 缺项：$ord315"
