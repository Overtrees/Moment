# verify_ios 分段 63：组 [328]（扩展融合
# 改判 2026-12-27，血统：天气/权限入高级页
# →删高级页五组归位）。负对照：高级页/旧
# 路由回潮、天气不在通用、权限不在权限组、
# 诊断不在其他组、五语键缺失即红。
echo "[328] 设置五组归位（负对照：高级页回潮/天气权限诊断错组即红）"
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
  # 改判（354 设置分组差项）：天气归扩展、
  # 设置根不重复入口；扩展页承天气行+子页。
  "weather_in_general":
      '"settings.weather"' not in root
      and root.rfind('"settings.general"')
          < root.rfind('"settings.extensions_group"')
      and '"settings.weather"' in strip(
          "MomentBridgeSettings.swift"),
  "perm_in_permissions":
      root.rfind("dataSection")
      < root.rfind("permissionsSection")
      < root.rfind("otherSection")
      and '"perm.app_title"' in root,
  "diag_in_other":
      root.rfind('"settings.other"')
      < root.rfind('"guide.title"')
      < root.rfind('"settings.diag"'),
  "routes": all(s in adv for s in (
      "WeatherView()", "PermissionsView()",
      "DiagView(library:"))
      and '"openWeather"' in root
      and '"openPermissions"' in root
      and '"openDiag"' in root,
}
for code in ("zh-CN", "zh-TW", "en-US",
             "ja-JP", "ko-KR"):
    pack = json.load(open(
        "../../web/lang/%s.json" % code))
    if any(k not in pack for k in (
            "settings.general", "settings.other",
            "perm.app_title", "diag.entry_sub")):
        checks["lang_" + code] = False
print(",".join(k for k, v in checks.items()
               if not v))
PYEOF
)
[ -z "$ord328" ] && ok "CC328 设置五组归位在位" \
  || bad "CC328 缺项：$ord328"
