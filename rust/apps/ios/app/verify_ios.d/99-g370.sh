# verify_ios 分段 99：组 [370] moment.net
# 传输+确认面（276 合批）：分段翻开、判定/
# 授权/确认/传输单点、安全面标记、Diag
# 决策行、五语确认键。负对照：分段关回/
# 安全面删/凭据解析删任一即红（变异自检）。
echo "[370] moment.net 分段翻开+确认面+传输（负对照：关段/删安全面/删凭据解析即红）"
ord370=$(python3 - <<'PYEOF'
import json
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
net = code("MomentBridgePluginNet.swift")
transport = code(
    "MomentBridgePluginNetTransport.swift")
# 取材面随拆分迁移：__momentNet 注入在 Host、
# BridgePluginNet.run 调用在 HostOps（守单文件
# 1000 行拆出），合读两件（275 前置根治）。
host = code("MomentBridgePluginHost.swift") \
    + code("MomentBridgePluginHostOps.swift")
plugin = code("MomentBridgePlugin.swift")
extux = code("MomentBridgeExtUX.swift") + code("MomentBridgePluginDetail.swift") # 线N合读随详情拆分
uidrive = code("MomentBridgeUIDrive.swift")
index = code("MomentBridgePluginIndex.swift")
packs = {c: json.load(open(
    "../../web/lang/" + c + ".json"))
    for c in ["zh-CN", "zh-TW", "en-US",
              "ja-JP", "ko-KR"]}
def segments_on(src):
    return all(x in src for x in (
        "segmentDeclare = true",
        "segmentConfirm = true",
        "segmentTransport = true"))
checks = {
  "segments_on": segments_on(net),
  "segments_mutation_red": not segments_on(
      net.replace("segmentTransport = true",
                  "segmentTransport = false")),
  "authorize_single": "static func authorize("
      in net and "net_not_granted" in net
      and "net_confirmation_unavailable" in net,
  "confirm_surface":
      '"moment.safety.net-confirm"' in net
      and "presentConfirm" in net,
  "confirm_mutation_red":
      '"moment.safety.net-confirm"' not in
      net.replace("moment.safety.net-confirm", ""),
  "credential_resolver": "resolveCredential" in net
      and "net_credential_missing" in net,
  "transport_shape":
      "URLSessionConfiguration.ephemeral" in transport
      and "httpCookieStorage = nil" in transport
      and "willPerformHTTPRedirection" in transport
      and "getaddrinfo" in transport
      and "net_response_too_large" in transport,
  "diag_decision": "net_decision" in transport
      and "net_result" in transport
      and "src=plugin:" in transport,
  "host_injection": "__momentNet" in host
      and "net: Object.freeze" in host
      and "BridgePluginNet.run" in host,
  "manifest_signature": "canonicalSegment(m.net)"
      in plugin
      and "plugin net declaration invalid" in plugin,
  "index_capability": "canonicalSegment(m.net)"
      in index and "netCap.featuresNet" in index,
  "lang_five": all(all(p.get(k) for k in (
      "bridge.plugin_net_confirm",
      "bridge.plugin_net_send",
      "bridge.plugin_net_purpose",
      "bridge.plugin_net_target",
      "bridge.plugin_net_body",
      "bridge.plugin_net_title",
      "bridge.plugin_net_note",
      "bridge.plugin_net_grant"))
      for p in packs.values()),
  # 授权勾选写者锁：详情段在位且经
  # saveGrant 写账、安全面登记双向、变异
  # 删写者/删标记即红。
  "grant_ui": "BridgePluginNetSection" in net
      and "BridgePluginNet.saveGrant(" in net
      and "BridgePluginNetSection(" in extux,
  "grant_ui_mutation_red":
      "BridgePluginNet.saveGrant(" not in
      net.replace("BridgePluginNet.saveGrant(", ""),
  "grant_surface":
      '"moment.safety.net-grant"' in net
      and '"moment.safety.net-grant"' in uidrive,
  "grant_surface_mutation_red":
      '"moment.safety.net-grant"' not in
      uidrive.replace(
          '"moment.safety.net-grant"', ""),
}
bad = [k for k, v in checks.items() if not v]
print("CC370 FAIL " + ",".join(bad) if bad
      else "CC370 OK")
PYEOF
)
if [ "$ord370" = "CC370 OK" ]; then
  ok "CC370 moment.net 分段/确认面/传输/五语齐"
else
  bad "CC370 缺项：$ord370"
fi
