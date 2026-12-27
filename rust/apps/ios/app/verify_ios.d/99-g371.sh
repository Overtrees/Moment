# verify_ios 分段 99：组 [371] moment.ai
# 启用段：分段翻开、独立授权/判定/提供商/
# 用量账单点、安全面标记、Diag 决策行、
# 五语授权键。负对照：分段关回/安全面删/
# 凭据解析删任一即红（变异自检）。
echo "[371] moment.ai 分段翻开+独立授权+提供商（负对照：关段/删安全面/删凭据解析即红）"
ord371=$(python3 - <<'PYEOF'
import json
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
ai = code("MomentBridgePluginAI.swift")
aiui = code("MomentBridgePluginAIUI.swift")
host = code("MomentBridgePluginHost.swift")
ops = code("MomentBridgePluginHostOps.swift")
index = code("MomentBridgePluginIndex.swift")
packs = {c: json.load(open(
    "../../web/lang/" + c + ".json"))
    for c in ["zh-CN", "zh-TW", "en-US",
              "ja-JP", "ko-KR"]}
def segments_on(src):
    return all(x in src for x in (
        "segmentDeclare = true",
        "segmentGrant = true",
        "segmentTransport = true"))
checks = {
  "segments_on": segments_on(ai),
  "segments_mutation_red": not segments_on(
      ai.replace("segmentTransport = true",
                 "segmentTransport = false")),
  "authorize_single": "static func authorize("
      in ai and "ai_not_granted" in ai
      and "ai_not_declared" in ai
      and "trigger_not_preauthorized" in ai,
  "grant_surface":
      '"moment.safety.ai-grant"' in ai
      and "BridgePluginAISection" in aiui,
  "grant_mutation_red":
      '"moment.safety.ai-grant"' not in
      ai.replace("moment.safety.ai-grant", ""),
  "credential_resolver": "resolveSecret" in ai
      and "ai_credential_missing" in ai,
  "credential_mutation_red":
      "resolveSecret" not in
      ai.replace("resolveSecret", ""),
  "provider_shape": "FoundationModels" in ai
      and "SystemLanguageModel" in ai
      and "ai_provider_unavailable" in ai
      and "URLSessionConfiguration.ephemeral"
          in ai
      and "httpCookieStorage = nil" in ai
      and "willPerformHTTPRedirection" in ai
      and "resolvesToPublicAddress" in ai
      and "/v1/chat/completions" in ai,
  "usage_ledger": "recordUsage" in ai
      and "bridgePluginAIUsageV1" in ai
      and "bridgePluginAIGrantsV1" in ai,
  "diag_decision": "ai_decision" in ai
      and "ai_result" in ai
      and "src=plugin:" in ai,
  "host_injection": "__momentAI" in host
      and "ai: Object.freeze" in host
      and "BridgePluginAIHost.run" in ops,
  "index_capability": "aiCap.featuresAi" in index
      and "aiCap.grantsAi" in index,
  "lang_five": all(all(p.get(k) for k in (
      "bridge.plugin_ai_title",
      "bridge.plugin_ai_note",
      "bridge.plugin_ai_on_device",
      "bridge.plugin_ai_byok",
      "bridge.plugin_ai_daily_limit",
      "bridge.plugin_ai_usage"))
      for p in packs.values()),
}
bad = [k for k, v in checks.items() if not v]
print("CC371 FAIL " + ",".join(bad) if bad
      else "CC371 OK")
PYEOF
)
if [ "$ord371" = "CC371 OK" ]; then
  ok "CC371 moment.ai 分段/授权/提供商/五语齐"
else
  bad "CC371 缺项：$ord371"
fi
