# verify_ios 分段 84：组 [354] 设置分组差项
# （2026-12-27 用户敲定）：通用子组外观[主
# 题→文字大小→语言]/编辑[双栏→灵动岛]/
# 通知[系统授权状态]，扩展组头「扩展」不
# 与行叠字+已连接副标题，数据[备份→回收
# 站自动清理状态→存储占用]，其他[指南→
# 诊断.app 预置→关于版本→联系同卡]；天
# 气/AI 四层/自动化不在设置重复。负对照：
# 天气行回通用/组头叠字/诊断未预置 .app/
# 关于独立卡/回收站旧名任一回潮即红。
echo "[354] 设置分组（负对照：天气回通用/叠字/诊断未预置/关于独立卡/旧名即红）"
ord354=$(python3 - <<'PYEOF'
import json
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
root = code("MomentSettings.swift")
adv = code("MomentSettingsAdvanced.swift")
packs = {c: json.load(open(
    "../../web/lang/" + c + ".json"))
    for c in ["zh-CN", "zh-TW", "en-US",
              "ja-JP", "ko-KR"]}
gen = root[root.find("generalSection"):
           root.find("extensionsSection")]
order = [gen.find(k) for k in (
    "settings.appearance_group",
    "SettingsThemeRow",
    "TextSizeRow",
    "settings.language",
    "settings.edit_group",
    "menu.twopane",
    "SettingsLiveToggleRow",
    "settings.notify_group",
    "perm.item_notifications")]
checks = {
  # 通用子组序位行为锁（外观/编辑/通知）。
  "general_subgroups":
      all(x >= 0 for x in order)
      and order == sorted(order),
  # 已归扩展不在设置重复：天气行/搜索条目
  # 零残留（路由本体保留供扩展/指南指路）。
  "no_weather_dup":
      '"settings.weather"' not in root
      and 'id: "weather"' not in root,
  # 扩展组头认 extensions_group 不叠字，
  # 已连接副标题认新键、死键不回潮。
  "extensions_header":
      "settings.extensions_group" in root
      and 'Lang.t("settings.extensions")'
          not in root
      and "settings.extensions_sub_connected"
          in root
      and all("bridge.subtitle" not in p
              for p in packs.values()),
  # 数据三行：回收站副标题自动清理状态 +
  # 存储占用行在位，旧名回收站改名落定。
  "data_rows":
      "settingsRecycleMeta" in root
      and "recycleAutopurgeEnabled" in adv
      and "settings.storage_usage" in root
      and "settingsStorageMeta" in root
      and packs["zh-CN"]["recycle.title"]
          == "回收站"
      and packs["zh-TW"]["recycle.title"]
          == "回收站",
  # 诊断行预置 .app、关于与联系并入其他
  # 组同卡（无独立 aboutSection）。
  "other_diag_about":
      "initialCategory: .app" in adv
      and "SettingsAboutRow()" in root
      and "SettingsContactRow()" in root
      and "aboutSection" not in root,
  # 灵动岛开关认 LiveOps 单源、主题行认
  # 系统深浅不造第二开关。
  "live_theme_single_source":
      "MomentLiveOps.liveActivityEnabled"
          in adv
      and "setLiveActivityEnabled" in adv
      and "settings.theme_system" in adv,
  # 五语新键齐平。
  "lang_five":
      all(all(p.get(k) for k in (
          "settings.appearance_group",
          "settings.edit_group",
          "settings.notify_group",
          "settings.extensions_sub_connected",
          "settings.storage_usage",
          "settings.storage_usage_sub"))
          for p in packs.values()),
}
bad = [k for k, v in checks.items() if not v]
print("NL354 FAIL " + ",".join(bad) if bad
      else "NL354 OK")
PYEOF
)
if [ "$ord354" = "NL354 OK" ]; then
  ok "NL354 设置分组（通用三子组/扩展去叠字/数据三行/诊断.app/关于并卡）"
else
  bad "NL354 设置分组漂移：$ord354"
fi
