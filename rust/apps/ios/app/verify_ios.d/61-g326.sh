# verify_ios 分段 61：组 [326]（链接直装第三
# 方插件锁）。负对照：http 链接放行、重定向
# 降级放行、超限整包下载、sha 片段不对账、
# 验签/声明绕过 preview、失败不逐项呈现、
# 五语缺键即红。
echo "[326] 链接直装插件（负对照：http/降级/超限/验签绕过即红）"
ord326=$(python3 - <<'PYEOF'
import json
idx = open("MomentBridgePluginIndex.swift").read()
pl = open("MomentBridgePluginSettings.swift").read() + open("MomentBridgePluginSettingsActions.swift").read() + open("MomentBridgeExtUX.swift").read()
link = idx[idx.index("enum BridgePluginLink"):]
langs = {}
for code in ("zh-CN", "zh-TW", "en-US",
             "ja-JP", "ko-KR"):
    langs[code] = json.load(open(
        "../../web/lang/%s.json" % code))
keys = (
    "bridge.plugin_link_install",
    "bridge.plugin_link_placeholder",
    "bridge.plugin_link_downloading",
    "bridge.plugin_link_note",
    "bridge.plugin_link_err_invalid",
    "bridge.plugin_link_err_https",
    "bridge.plugin_link_err_download",
    "bridge.plugin_link_err_too_large",
    "bridge.plugin_link_err_sha",
    "bridge.plugin_link_err_signature",
    "bridge.plugin_link_err_unsigned",
    "bridge.plugin_link_err_source",
    "bridge.plugin_link_err_declaration")
checks = {
  "https_only_parse":
      'comps.scheme?.lowercased() == "https"'
      in link
      and "plugin_link_https_required" in link
      and "plugin_link_invalid" in link,
  "redirect_no_downgrade":
      "willPerformHTTPRedirection" in link
      and '!= "https"' in link
      and "completionHandler(nil)" in link,
  "size_cap_streaming":
      "plugin_download_too_large" in link
      and "expectedContentLength" in link
      and "buffer.count" in link
      and "maxSourceBytes" in link,
  "sha_fragment_reconcile":
      '"sha256"' in link
      and "plugin_sha_mismatch" in link
      and "SHA256.hash" in link
      and "comps.fragment = nil" in link,
  "preview_same_chain":
      "BridgePluginStore.shared.preview" in link,
  "diag_host_only":
      "src=plugin-link" in link
      and "host=\\(host)" in link,
  "ui_entry_and_confirm":
      "bridge.plugin_link_install" in pl
      and "installFromLink()" in pl
      and "ui.pending = pkg" in pl,
  "failure_itemized":
      all(c in pl for c in (
          "plugin_link_err_invalid",
          "plugin_link_err_https",
          "plugin_link_err_download",
          "plugin_link_err_too_large",
          "plugin_link_err_sha",
          "plugin_link_err_signature",
          "plugin_link_err_unsigned",
          "plugin_link_err_source",
          "plugin_link_err_declaration")),
  "keys_five_lang":
      all(all(k in d for k in keys)
          for d in langs.values()),
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord326" ] && ok "CC326 链接直装在位" \
  || bad "CC326 缺项：$ord326"
