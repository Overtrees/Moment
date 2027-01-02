# verify_ios 分段 101：组 [373] 天气根治
# （2026-12-28）：删扩展主页天气假已安装
# 行与独立天气页，key 迁天气插件 secret
# 配置（旧键一次性迁移），配置表单校验/
# 定位预填，首页卡认插件坐标/单位/key，
# 和风空彩云兜底。负对照：天气页/行回潮、
# 迁移丢 key、必填/范围静默保存、自动定
# 位覆盖已填、首页不认配置、和风空整链
# 早退，任一即红。
echo "[373] 天气根治（负对照：天气页回潮/迁移丢key/校验静默/定位覆盖/首页不认配置/和风空早退即红）"
ord373=$(python3 - <<'PYEOF'
import json, os
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
bridge = code("MomentBridgeSettings.swift")
settings = code("MomentSettings.swift") \
    + code("MomentSettingsAdvanced.swift")
config = code("MomentBridgePluginConfig.swift")
form = code("MomentBridgePluginConfigForm.swift")
extux = code("MomentBridgeExtUX.swift") + code("MomentBridgePluginDetail.swift")
weather = code("MomentWeather.swift") + code("MomentWeatherKeys.swift") + code("MomentWeatherLocation.swift")  # SZ216拆分合读
langs = {c: json.load(open(
    "../../web/lang/" + c + ".json"))
    for c in ("zh-CN", "zh-TW", "en-US",
              "ja-JP", "ko-KR")}
new_keys = [
    "bridge.plugin_config_example",
    "bridge.plugin_config_use_location",
    "bridge.plugin_config_location_denied",
    "bridge.plugin_config_location_failed",
    "bridge.plugin_config_field_required",
    "bridge.plugin_config_field_number",
    "bridge.plugin_config_field_range",
    "bridge.plugin_config_field_min",
    "bridge.plugin_config_field_max",
]
checks = {
  "no_weather_page": not os.path.exists(
        "MomentSettingsWeather.swift")
      and "WeatherView" not in bridge + settings
      and '"settings.weather"' not in bridge
      and "openWeather" not in settings,
  "key_migration": all(k in config for k in (
        "migrateLegacyWeatherKeys",
        '"qweatherKey"', '"caiyunKey"',
        '"weatherKey_" + legacy',
        "removeObject", "hostSecret",
        "old == nil"))
      and "pluginKey" in weather
      and "clearCustomKey" in weather,
  "schema_range_placeholder": all(
        k in config for k in (
            '"min", "max"', '"placeholder"',
            "minValue", "maxValue",
            "effectiveRange", "(-90, 90)",
            "(-180, 180)", "|min=", "|ph=")),
  "form_validation": all(k in form for k in (
        "plugin_config_field_required",
        "plugin_config_field_range",
        "plugin_config_field_number",
        "numericKeyboard",
        "numbersAndPunctuation",
        "placeholderText"))
      and "TextField(field.label" not in form
      and "SecureField(field.label" not in form,
  "secret_note_conditional":
      "contains(where:" in form
      and "$0.field.type == .secret" in form,
  "location_prefill": all(k in form for k in (
        "plugin_config_use_location",
        "locate(overwrite: false)",
        "locate(overwrite: true)",
        "plugin_config_location_denied",
        "requestCurrentCoords"))
      and "kCLLocationAccuracyKilometer" in weather
      and "startUpdatingLocation" not in weather,
  "detail_no_config_summary":
      extux.count("configLabels: m.config.map") == 1
      and "data.description != data.name" in extux
      and "data.description != data.version" in extux,
  "home_recognizes_plugin": all(
        k in weather for k in (
            "pluginConfig()", "weatherPluginId",
            "fahrenheit", "displayTemp",
            "cacheSignature",
            "invalidateAfterPluginConfigChange"))
      and "notifyWeatherIfNeeded" in config,
  "caiyun_fallback": "qwKey.isEmpty && cyKey.isEmpty" in weather
      and "fetchCaiyun" in weather,
  "lang_keys": all(k in d for d in langs.values()
                   for k in new_keys),
  "sizes": all(len(open(p).read().split("\n")) <= 1001
      for p in ("MomentBridgePluginConfig.swift",
                "MomentBridgePluginConfigForm.swift",
                "MomentBridgePluginPhase3.swift",
                "MomentWeather.swift",
                "MomentBridgeExtUX.swift",
                "MomentBridgeSettings.swift")),
}
bad = [k for k, v in checks.items() if not v]
print("CC373 FAIL " + ",".join(bad) if bad
      else "CC373 OK")
PYEOF
)
if [ "$ord373" = "CC373 OK" ]; then
  ok "CC373 天气根治在位（删页删行/key迁移/校验定位/首页认配置/彩云兜底）"
else
  bad "CC373 天气根治漂移：$ord373"
fi
