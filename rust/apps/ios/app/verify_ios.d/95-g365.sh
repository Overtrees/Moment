# verify_ios 分段 95：组 [365] 设置/扩展
# 12 条重构 + 双列适配（2026-12-27 用户
# 裁定）：设置去分组头/副标题只留状态、
# 编辑/通知/诊断入口退役功能归位、应用
# 权限在扩展卡下、关于改版本号；扩展去
# 分组头/副标题、插件单入口、去自动化、
# 高级改后台任务；插件商店/已安装独立
# 卡组先商店后已安装、开发模式在已安装
# 下；界面视觉合并深色文字大小、背景色
# 三选行内。双列按内容特性：设置左视觉
# 扩展右数据其他、扩展左控制右子页、插
# 件组内行双列、视觉左背景编辑右文字。
# 负对照：任一旧入口/组头/tab 回潮即红。
echo "[365] 设置扩展12条+双列（负对照：旧入口/组头/tab/自动化回潮即红）"
ord365=$(python3 - <<'PYEOF'
import json
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
root = code("MomentSettings.swift")
adv = code("MomentSettingsAdvanced.swift")
tsize = code("MomentTextSize.swift")
app = code("MomentApp.swift")
bridge = code("MomentBridgeSettings.swift")
plug = code("MomentBridgePluginSettings.swift")
status = code("MomentBridgeAdvanced.swift")
panel = open("../../web/plugin-host/panel.js").read()
wmain = open("../../web/src/main.rs").read()
packs = {c: json.load(open(
    "../../web/lang/" + c + ".json"))
    for c in ["zh-CN", "zh-TW", "en-US",
              "ja-JP", "ko-KR"]}
checks = {
  # 1/5/12 设置四卡状态文本、版本号、
  # 界面视觉与语言同卡。
  # 2026-12-28 settingsRows 改判：四卡序
  # 认声明表段序，状态源认表 status 字段。
  "settings_cards":
      tsize.find('key: "visual"')
      < tsize.find('key: "extensions"')
      < tsize.find('key: "data"')
      < tsize.find('key: "other"')
      and "SectionHeader(" not in root
      and tsize.count("status: .") >= 6
      and "SettingsVersionRow()" in root,
  # 2/4/6/7 编辑通知诊断入口退役、功能
  # 归位（视觉页编辑卡/应用权限全集含
  # 通知/扩展记录与诊断）。
  "retired_entries":
      "menu.twopane" not in root
      and "perm.item_notifications" not in root
      and '"settings.diag"' not in root
      and "menu.twopane" not in tsize
      and "SettingsLiveToggleRow" not in tsize
      # 分期二改判：全集含通知/定位认声明
      # 表首两行（表序通知在定位前）。
      and code("MomentPermissions.swift").find(
              "kind: .notifications")
          < code("MomentPermissions.swift").find(
              "kind: .location")
      and "bridge.records_diag_title" in bridge,
  # 3 应用权限在扩展卡扩展项下方唯一。
  # 2026-12-30 差项B改判：骨架 appPermissions
  # 改 both、内嵌 permRows 退役，标题键单处。
  "perm_in_extensions":
      tsize.count('"perm.app_title"') == 1
      and tsize.find('key: "extensions"')
      < tsize.find('"perm.app_title"')
      < tsize.find('key: "data"'),
  # 8/9/10 扩展无组头副标题、插件单入
  # 口、去自动化、高级改后台任务。
  "extensions_page":
      "SectionHeader(" not in bridge
      and "page_subtitle" not in bridge
      and "plugin_store_title" not in bridge
      and "store_count_row" not in bridge
      and "installed_count_row" not in bridge
      and "adv_automation" not in bridge
      and "advanced_title" not in bridge
      and "bridge.background_tasks" in bridge
      and bridge.count("openSub(.plugins)") == 1,
  # 11 插件商店/已安装独立卡组序 + 开发
  # 模式在已安装下 + 空态常驻。
  "plugin_groups":
      0 <= plug.find("storeGroup")
      < plug.find("installedGroup")
      < plug.find("developerGroup")
      and "pickerStyle(.segmented)" not in plug
      and "plugin_empty" in plug
      and "plugin_index_empty" in plug
      and "developerGroup" not in status,
  # 12 背景色三选行内 + 根面消费 + 文字
  # 大小独立卡。
  "visual_page":
      all(k in tsize for k in (
          "settings.background",
          "settings.theme_system",
          "settings.theme_light",
          "settings.theme_dark",
          "pickerStyle(.segmented)",
          "TextSizeRow()",
          "BackgroundModeStore"))
      and "settings.edit_group" not in tsize
      and "SectionHeader(" not in tsize
      and "editRows" not in tsize
      and "SettingsLiveToggleRow" not in tsize
      and "preferredColorScheme" in app
      and "backgroundMode.colorScheme" in app,
  # 双列账：设置谓词+槽距单源、扩展左控
  # 制右子页容器谓词、插件组内双列、视
  # 觉双列左背景编辑右文字。
  "two_column":
      "settingsTwoColumn" in root
      and "SubpageTier" in root
      and "groupGutter" in root
      and "wide" in bridge
      and "subContent(route," in bridge and "masterDetail" in bridge
      and "dualColumn" in plug
      and "settingsTwoColumn" in tsize
      and tsize.find("backgroundCard")
          < tsize.find("textCard"),
  # Web 同构（2026-12-30）：扩展主页记录与
  # 诊断直达 DiagView、后台任务保留运行状
  # 态面；两行同入 advanced 旧形回潮即红。
  "web_diag_entry":
      'homeRow("diag", t.recordsDiag' in panel
      and 'homeRow("advanced", t.backgroundTask' in panel
      and 'homeRow("advanced", t.recordsDiag' not in panel
      and '"moment-open-diag"' in panel
      and '"moment-open-diag"' in wmain
      and 'nav.go(target)' in wmain,
  # 五语新键齐、退役键清零。
  "lang_five":
      all(all(p.get(k) for k in (
          "settings.visual",
          "settings.background",
          "settings.version",
          "bridge.background_tasks"))
          for p in packs.values())
      and all(all(k not in p for k in (
          "bridge.advanced_title",
          "bridge.adv_status",
          "bridge.page_subtitle",
          "bridge.plugins_note",
          "diag.entry_sub", "perm.app_sub"))
          for p in packs.values()),
}
bad = [k for k, v in checks.items() if not v]
print("CC365 FAIL " + ",".join(bad) if bad
      else "CC365 OK")
PYEOF
)
if [ "$ord365" = "CC365 OK" ]; then
  ok "CC365 设置扩展12条+双列适配在位"
else
  bad "CC365 缺项：$ord365"
fi
