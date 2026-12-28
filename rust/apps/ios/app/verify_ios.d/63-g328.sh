# verify_ios 分段 63：组 [328]（扩展融合
# 改判 2026-12-27，血统：天气/权限入高级页
# →删高级页五组归位）。负对照：高级页/旧
# 路由回潮、天气不在通用、权限不在权限组、
# 诊断不在其他组、五语键缺失即红。
echo "[328] 设置四卡归位（负对照：高级页回潮/天气权限诊断错位即红）"
ord328=$(python3 - <<'PYEOF'
import json
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
root = strip("MomentSettings.swift")
adv = strip("MomentSettingsAdvanced.swift")
checks = {
  "no_advanced_page":
      "struct AdvancedView" not in adv
      and '"settings.advanced"' not in root
      and '"openAdvanced"' not in root
      and "advancedTwoColumn" not in strip(
          "MomentSubpageLayout.swift"),
  # 2026-12-27 重构改判：天气归扩展插件
  # 卡、应用权限只在扩展分组、诊断不在设
  # 置（扩展后台任务面）、无分组标题键。
  # 2026-12-28 改判：独立天气页与扩展
  # 主页天气行全删，天气归插件详情。
  "weather_in_general":
      '"settings.weather"' not in root
      and '"settings.general"' not in root
      and '"settings.extensions_group"'
          not in root
      and '"settings.weather"' not in strip(
          "MomentBridgeSettings.swift"),
  # 2026-12-28 settingsRows 改判：卡序/行
  # 归属认声明表（MomentTextSize 表段）。
  "perm_in_permissions":
      (lambda t: t.find('key: "extensions"')
          < t.find('"perm.app_title"')
          < t.find('key: "data"'))(
          strip("MomentTextSize.swift"))
      and "permissionsSection" not in root,
  "diag_in_other":
      '"settings.diag"' not in root
      and '"bridge.records_diag_title"' in strip(
          "MomentBridgeSettings.swift")
      and '"settings.visual"' in strip(
          "MomentTextSize.swift"),
  "routes": all(s in adv for s in (
      "PermissionsView(",
      "DiagView(library:"))
      and "WeatherView()" not in adv
      and '"openWeather"' not in root
      and '"openPermissions"' in root
      and '"openDiag"' in root,
}
for code in ("zh-CN", "zh-TW", "en-US",
             "ja-JP", "ko-KR"):
    pack = json.load(open(
        "../../web/lang/%s.json" % code))
    if any(k not in pack for k in (
            "settings.visual",
            "settings.background",
            "settings.version",
            "bridge.background_tasks",
            "perm.app_title")) or \
            "diag.entry_sub" in pack:
        checks["lang_" + code] = False
print(",".join(k for k, v in checks.items()
               if not v))
PYEOF
)
[ -z "$ord328" ] && ok "CC328 设置四卡归位在位" \
  || bad "CC328 缺项：$ord328"
