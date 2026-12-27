# verify_ios 分段 83：组 [353] 扩展主页四段
# 差项（2026-12-27）：页副标题 + 连接→权限
# 2×2→插件段（天气已安装/商店件数/已安装
# 件数）→高级段（自动化/记录与诊断），入口
# 三行作段首行；Web 连接槽无权限摘要重复
# 行、2×2 说明认 pair_cap 单源。负对照：段
# 序回潮/天气行或诊断入口缺席/商店已安装
# 不直达分段/重复行回潮/五语缺键即红。
echo "[353] 扩展主页四段（负对照：段序错位/天气诊断缺席/重复行回潮即红）"
ord353=$(python3 - <<'PYEOF'
import json
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
bridge = code("MomentBridgeSettings.swift")
plugin = code("MomentBridgePluginSettings.swift")
panel = open("../../web/plugin-host/panel.js").read()
conn = open("../../web/plugin-host/connection.js").read()
packs = {c: json.load(open(
    "../../web/lang/" + c + ".json"))
    for c in ["zh-CN", "zh-TW", "en-US",
              "ja-JP", "ko-KR"]}
# 段序只认 controlGroup 组装序位。
cg = bridge[bridge.index("private var controlGroup"):]
cg = cg[:cg.index("private var pageContainerW")]
order = [cg.index(x) for x in (
    "bridge.page_subtitle", "heroCard",
    "securityCard", "permissionGrid",
    "pluginSection", "advancedSection")]
keys = ("bridge.page_subtitle",
        "bridge.weather_installed_note",
        "bridge.plugin_store_title",
        "bridge.store_count_row",
        "bridge.installed_count_row",
        "bridge.advanced_title",
        "bridge.records_diag_title")
checks = {
  "section_order": order == sorted(order),
  "plugin_rows": all(x in bridge for x in (
      "bridge.weather_installed_note",
      "bridge.store_count_row",
      "bridge.installed_count_row",
      "openPlugins(.index)",
      "openPlugins(.installed)",
      "openSub(.weather)", "WeatherView()"))
      and "initialTab" in plugin,
  "advanced_rows": all(x in bridge for x in (
      "bridge.advanced_title",
      "bridge.adv_automation",
      "bridge.records_diag_title",
      "initialCategory: .ext")),
  "entry_rows": bridge.count("SetRow(") >= 7
      and "permissionGrid" in cg,
  "web_no_dup": "permission-line" not in conn
      and "permissionHtml" not in conn
      and "data-home-row" in panel
      and "page-subtitle" in panel
      and "bridge.pair_cap_" in panel,
  "cap_notes_aligned": all(
      packs[c]["bridge.pair_cap_" + k + "_note"]
      in panel
      for c in packs
      for k in ("view", "edit", "maintain",
                "uidrive")),
  "five_lang_keys": all(
      all(packs[c].get(k) for k in keys)
      for c in packs)
      and packs["zh-CN"]["bridge.page_subtitle"]
          == "连接 AI 助手、插件与自动化",
  "size": len(open("MomentBridgeSettings.swift")
              .read().split("\n")) <= 1001,
}
bad = [k for k, v in checks.items() if not v]
print(",".join(bad))
PYEOF
)
[ -z "$ord353" ] && ok "CC353 扩展主页四段在位" \
  || bad "CC353 缺项：$ord353"
