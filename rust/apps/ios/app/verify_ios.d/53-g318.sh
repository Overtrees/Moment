# verify_ios 分段 53：组 [318]（扩展页子页
# 拆分锁）。负对照：插件/高级整组回主页面、
# 入口无摘要、宽屏非左主右子、子页非
# body 直挂目的地、插件无分段即红。
echo "[318] 扩展页子页拆分（负对照：整组回主页面/无摘要/宽屏非左主右子即红）"
ord318=$(python3 - <<'PYEOF'
import json, re
b = open("MomentBridgeSettings.swift").read() + open("MomentBridgeExtUX.swift").read() + open("MomentBridgeAdvanced.swift").read()
row = open("MomentSettingsAdvanced.swift").read()
tok = open("MomentTokens.swift").read()
m = re.search(r"updateBadgeBg.*?dyn\(0x([0-9A-Fa-f]+),\s*0x([0-9A-Fa-f]+)\)", tok, re.S)
def lum(h):
    v = int(h, 16)
    return 0.2126 * (v >> 16 & 255) + 0.7152 * (v >> 8 & 255) + 0.0722 * (v & 255)
pl = open("MomentBridgePluginSettings.swift").read() + open("MomentBridgeExtUX.swift").read()
home = open("MomentBridgeSettings.swift").read()
ctrl = b[b.index("private var leftGroup"):
         b.index("private func statusGroup")]
body = b[b.index("    var body: some View"):]
checks = {
  "main_no_plugin_group":
      "BridgePluginSectionView(" not in ctrl
      and "statusGroup" not in ctrl,
  "entry_rows_summary":
      "pluginsUpdateBadge" in ctrl
      and "statusSummary" in ctrl
      and ctrl.count("SetRow(") >= 2,
  # 2026-12-28 插件行只留可更新胶囊：>0 才
  # 显、=0 nil 隐藏不占位，旧全量摘要零残留，
  # 胶囊红实心白字且深色填充更暗（认亮度序
  # 不锁色值字面）。
  "update_badge_only":
      "pluginStore.updateCount > 0" in b
      and "plugins_summary_full" not in b
      and "statusBadge" in row
      and "T.updateBadgeBg" in row
      and "T.onAccent" in row
      and m is not None
      and lum(m.group(2)) < lum(m.group(1)),
  # 2026-12-28 后台任务行只显时序最新一条：
  # 队列候选认计数>0+queueStatusAt、调用认
  # atMs、缺时间戳降级 0、同刻队列优先；
  # 主页无「队列为空」常驻与双行拼接、失败
  # 后缀退役，子页明细空态保留。
  # 2026-12-31 改判：动态单选认待执行，
  # 帧时刻竞时（queueStatusAt/atMs）退役
  "bg_status_latest_only":
      "private var statusSummary: String?" in home
      and "if pending > 0 { return queue }" in home
      and "q.atMs >= c.atMs" not in home
      and "bridge.queue_empty" not in home
      and "queue_failed_suffix" not in b
      and '"\\n" + first' not in home
      and "bridge.queue_empty" in b,
  "wide_left_main_right_sub":
      "subContent(route," in body and "masterDetail" in body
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
          for k in ("bridge.plugins_update_badge",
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
