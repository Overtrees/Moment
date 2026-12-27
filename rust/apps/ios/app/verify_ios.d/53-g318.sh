# verify_ios 分段 53：组 [318]（扩展页子页
# 拆分锁）。负对照：插件/高级整组回主页面、
# 入口无摘要、宽屏非左主右子、子页非
# body 直挂目的地、插件无分段即红。
echo "[318] 扩展页子页拆分（负对照：整组回主页面/无摘要/宽屏非左主右子即红）"
ord318=$(python3 - <<'PYEOF'
import json
b = open("MomentBridgeSettings.swift").read() + open("MomentBridgeExtUX.swift").read() + open("MomentBridgeAdvanced.swift").read()
pl = open("MomentBridgePluginSettings.swift").read() + open("MomentBridgeExtUX.swift").read()
ctrl = b[b.index("private var controlGroup"):
         b.index("private var statusGroup")]
body = b[b.index("    var body: some View"):]
checks = {
  "main_no_plugin_group":
      "BridgePluginSectionView(" not in ctrl
      and "statusGroup" not in ctrl,
  "entry_rows_summary":
      "pluginsSummary" in ctrl
      and "statusSummary" in ctrl
      and ctrl.count("SetRow(") >= 2,
  "wide_left_main_right_sub":
      "subContent(nav.wideSub)" in body
      and "controlGroup" in body,
  "compact_push_direct":
      ".navigationDestination(item: Binding(" in b
      and "subPage(sub)" in b,
  "sub_content_single":
      b.count("BridgePluginSectionView(") == 1
      and "case .status:" in b,
  # 2026-12-27 改判：tab 分段退役，商店/
  # 已安装独立卡组先商店后已安装、开发模
  # 式在已安装下。
  "plugin_segmented":
      "pickerStyle(.segmented)" not in pl
      and 0 <= pl.find("storeGroup")
      < pl.find("installedGroup")
      < pl.find("developerGroup"),
  "notify_note_current":
      "队列" in json.load(open(
          "../../web/lang/zh-CN.json"))[
              "perm.note_notifications"]
      and "快捷指令" in json.load(open(
          "../../web/lang/zh-CN.json"))[
              "perm.note_notifications"],
  "keys_five_lang": all(
      all(k in json.load(open(
          "../../web/lang/%s.json" % c))
          for k in ("bridge.plugins_summary_full",
                    "bridge.queue_empty",
                    "bridge.plugin_tab_installed"))
      for c in ("zh-CN", "zh-TW", "en-US",
                "ja-JP", "ko-KR")),
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord318" ] && ok "CC318 扩展页子页拆分在位" \
  || bad "CC318 缺项：$ord318"
