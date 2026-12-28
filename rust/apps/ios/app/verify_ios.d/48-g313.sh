# verify_ios 分段 48：组 [313]（诊断联动
# 上报锁）。负对照：diag.stream 未授维护可
# 订、快照工具脱 ops 集、环无上限/丢弃不
# 计数、插件未声明诊断工具或索引缺件、
# 安装不明示隐私面即红。
echo "[313] 诊断联动 diag.stream 维护门/聚合环/官方插件八件（负对照：未授可订、环无界即红）"
ord313=$(python3 - <<'PYEOF'
import json, hashlib
root = "../../../.."
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
events = strip("MomentBridgeEvents.swift")
tools = strip("MomentBridgeToolSets.swift") + strip("MomentBridgeTools.swift")  # SZ216 拆分合读
proto = strip("MomentBridgeProtocol.swift")
diag = strip("MomentDiag.swift")
psettings = strip("MomentBridgePluginSettings.swift") + strip("MomentBridgeExtUX.swift") + strip("MomentBridgePluginDetail.swift")
idx = json.load(open(root + "/bridge/plugins/index.json"))
by_id = {e["id"]: e for e in idx["plugins"]}
entry = by_id.get("app.moment.official.diag-linkage", {})
plugin = open(root + "/bridge/plugins/examples/"
              "diag-linkage.mplugin").read()
checks = {
  # 主题入册且归维护层，订阅未授拒
  "topic_ops_gate":
      '"diag.stream"' in events
      and "opsTopics" in events
      and 'scopes.contains("ops")' in events
      and "scope_denied" in events,
  # 聚合环上限+丢最旧计数+去抖+异常计数
  "ring_bounded":
      "diagRingCap = 500" in events
      and "diagDropped +=" in events
      and "anomalyCounts" in events
      and "deadline: .now() + 2" in events,
  # trace 不入、自身行过滤防反馈环
  "no_feedback":
      "DiagLevel.trace" in events
      and "src=bridge-events" in events
      and "onEntry" in diag,
  # 快照工具入清单+ops 集+分发路由
  "snapshot_tool_ops":
      '"diag_stream_snapshot"' in proto
      and tools.count('"diag_stream_snapshot"') >= 2,
  # 插件声明诊断工具、索引八件 sha 对账
  "plugin_declared":
      entry.get("tools") == [
          "diag_stream_snapshot",
          "bridge_status", "app_state"]
      and len(idx["plugins"]) >= 8
      and hashlib.sha256(open(
          root + "/bridge/plugins/examples/"
          "diag-linkage.mplugin",
          "rb").read()).hexdigest()
          == entry.get("sha256")
      and 'moment.call("diag_stream_snapshot"'
          in plugin
      and "droppedDiag" in plugin
      and "recentDecisionLines" in plugin,
  # 安装明示隐私面五语
  "privacy_notice":
      "bridge.plugin_diag_privacy" in psettings
      and all(
          "bridge.plugin_diag_privacy" in json.load(
              open("../../web/lang/%s.json" % c))
          for c in ("zh-CN", "zh-TW", "en-US",
                    "ja-JP", "ko-KR")),
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord313" ] && ok "CC313 诊断联动在位" \
  || bad "CC313 缺项：$ord313"
