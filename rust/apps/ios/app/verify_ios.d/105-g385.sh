# verify_ios 分段 105：组 [385] 调用记录
# 呈现（2026-12-28 用户真机问调用失败：
# note_locked 标已拦截不计失败、导出核对
# failPath 自检探针 _probe 不入记录）。
# 负对照：拦截回失败文案/失败筛选含拦截/
# 探针入账/AI 路可藏记录任一即红。
echo "[385] 调用记录拦截/探针（负对照：探针入账即红）"
ord385=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
ext = code("MomentBridgeExtUX.swift")
adv = code("MomentBridgeAdvanced.swift")
tools = code("MomentBridgeTools.swift")
panel = open(
    "../../web/plugin-host/panel.js").read()
host = open(
    "../../web/plugin-host/host.js").read()
relay = open(
    "../../web/plugin-host/relay-client.js").read()
plugin = open(
    "../../../../bridge/plugins/examples/"
    "export-audit.mplugin").read()
checks = {
  "ios_blocked_label":
      'case "note_locked":' in ext
      and "bridge.call_blocked" in ext
      and "static func isFailure" in ext,
  "ios_failed_excludes_blocked":
      "BridgeCallLabel.isFailure($0.code)" in adv
      and '$0.code != "ok"' not in adv,
  "ios_probe_skip_record":
      'removeValue(forKey: "_probe")' in tools
      and "let isProbe = localCall" in tools
      and "if isProbe {" in tools
      and "BRIDGE probe tool=" in tools,
  "web_blocked_label":
      "callBlocked" in panel
      and 'c.code === "note_locked"' in panel
      and "callResultLabel(c)" in panel
      and "callResultLabel(first)" in panel,
  "web_probe_skip_record":
      "const isProbe = a._probe === true" in host
      and host.count("if (!isProbe) hooks.onCall") == 2
      and "delete args0._probe;" in relay,
  "plugin_probe_marked":
      plugin.count("_probe: true") == 2
      and "stat.blocked++" in plugin,
}
for k, v in checks.items():
    print(k + "=" + ("1" if v else "0"))
PYEOF
)
if printf '%s\n' "$ord385" | grep -qv '=1$'; then
  bad "385 调用记录拦截/探针锁未过：$ord385"
else
  ok "385 note_locked已拦截不计失败 failPath探针不入记录"
fi
