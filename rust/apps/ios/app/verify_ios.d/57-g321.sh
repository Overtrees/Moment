# verify_ios 分段 57：组 [321]（插件详情 UI 锁）。
# 负对照：详情 sheet 缺失、权限回行内展开/弹窗文本串、
# 分组或已授态缺失、卸载无确认、五语键缺失即红。
echo "[321] 插件详情 UI（负对照：无详情/权限文本串/卸载无确认/五语缺失即红）"
ord321=$(python3 - <<'PYEOF'
import json,glob
src=open("MomentBridgePluginSettings.swift").read() + open("MomentBridgeExtUX.swift").read() + open("MomentBridgePluginDetail.swift").read() + open("MomentBridgePluginDetailScope.swift").read()  # SZ216 拆分合读
langs={p.split("/")[-1][:-5]:json.load(open(p)) for p in glob.glob("../../web/lang/*.json")}
keys=["bridge.plugin_enabled","bridge.plugin_scope_granted",
 "bridge.plugin_scope_not_granted","bridge.plugin_uninstall_confirm",
 "bridge.plugin_uidrive_tap","bridge.plugin_uidrive_scroll",
 "bridge.plugin_uidrive_input"]
checks={
 "detail_sheet": "detailSheet" in src and ".sheet(item: $ui.detail" in src,
 "three_states": all(x in src for x in ["case installed","case index","case pending"]),
 "grouped_permissions": "groupedTools" in src and "scopeGranted" in src,
 "no_inline_expand": "expandedId" not in src and "pendingMessage" not in src,
 "uninstall_confirm": "plugin_uninstall_confirm" in src,
 "primary_actions": "detailPrimary" in src,
 "row_entry": src.count("RowChevron(") + src.count("RowChevron()") > 1,
 "five_lang_keys": all(all(k in d for k in keys) for d in langs.values()),
}
print(",".join(k for k,v in checks.items() if not v))
PYEOF
)
[ -z "$ord321" ] && ok "CC321 插件详情 UI 在位" \
  || bad "CC321 缺项：$ord321"
