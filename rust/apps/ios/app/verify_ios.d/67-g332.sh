# verify_ios 分段 67：组 [332]（扩展全链路，
# 2026-12-26）。负对照：read 门退役、原地
# 补授回断开重配、状态无时刻、connecting
# 无看门狗、终局计数不清、错误码不归类、
# 索引详情缺 uiDrive/network、Web 快照无
# generatedAt 即红。
echo "[332] 扩展全链路（负对照：read门/补授/新鲜度退役即红）"
ord332=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
tools = strip("MomentBridgeTools.swift")
crypto = strip("MomentBridgeCrypto.swift")
bridge = strip("MomentBridge.swift")
ext = strip("MomentBridgeExtUX.swift") + strip("MomentBridgeScopeEditor.swift") + strip("MomentBridgePluginDetail.swift")  # SZ216 拆分合读（线N补详情）
plug = strip("MomentBridgePlugin.swift")
index = strip("MomentBridgePluginIndex.swift")
web = open("../../web/src/plugin_host.rs").read()
checks = {
  "read_gate": 'requires read scope' in tools
      and 'scopes.contains("read")' in crypto,
  "scope_inplace": "func updateScopes" in bridge
      and "relayScopes" in bridge
      and "BridgeScopeEditorView" in ext,
  "freshness": all(k in bridge for k in (
      "queueStatusAt", "stateChangedAt",
      "lastPongAtPub", "connecting_watchdog"))
      and "indexUpdatedAt" in plug,
  "terminal_clear": "queueStatus = nil" in bridge,
  "error_map": all(k in ext for k in (
      "bridge.call_timeout", "bridge.call_busy",
      "bridge.call_expired",
      "bridge.call_disabled")),
  "index_detail": "let uiDrive" in index
      and "let network" in index
      and "e.uiDrive" in ext
      and "e.network" in ext,
  "web_snapshot": "generatedAt" in web,
}
bad = [k for k, v in checks.items() if not v]
print("CC332 FAIL " + ",".join(bad) if bad
      else "CC332 OK")
PYEOF
)
if [ "$ord332" = "CC332 OK" ]; then
  ok "CC332 read门/原地补授/新鲜度/错误归类/Web快照时刻"
else
  bad "CC332 扩展全链路漂移：$ord332"
fi
