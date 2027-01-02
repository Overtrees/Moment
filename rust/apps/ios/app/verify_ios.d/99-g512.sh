# verify_ios 分段 99：组 [512] 天气插件
# B 版 UIUX（2027-01-02 用户敲定模拟稿）：
# 预览卡同源三态用户话（系统/兜底明示/
# 暂未获取+上次+重试，自填显你的密钥，
# 不露鉴权细节）、保存脏态禁用+保存即
# 刷新、定位钮三态（按下微缩/定位中/
# 成功高亮）与拒绝/受限/超时分账、进页
# 未授权不弹窗、secret 清除确认可撤销、
# 密钥无效明示已用内置源。负对照：任一
# 机制回潮/文案回退即红。
echo "[512] 天气B版预览/定位/密钥状态（负对照：回潮即红）"
ord512=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
form = code("MomentBridgePluginConfigForm.swift")
cfg = code("MomentBridgePluginConfig.swift") + code("MomentBridgePluginConfigLayout.swift")
weather = code("MomentWeather.swift") + code("MomentWeatherKeys.swift")  # SZ216拆分合读
loc = code("MomentWeatherLocation.swift")

def preview_ok(c, f, w):
    seg = c[c.find("static func statusKind"):]
    seg = seg[:seg.find("static func timeText")]
    return all(x in seg for x in [
        'case "weatherkit": return "system"',
        'case "qweather", "caiyun": return provider',
        'guard hasNow, !failed else { return "stale" }',
        'default: return "updated"']) \
        and "weather.lastKnown?.now" in c \
        and "weather.retryNow()" in c \
        and "bridge.weather_preview_system" in c \
        and "bridge.weather_preview_qweather" in c \
        and "bridge.weather_preview_stale" in c and "bridge.weather_preview_last" in c \
        and "bridge.weather_preview_custom_key" in c \
        and "401" not in c[c.find("struct PluginPreviewCard"):] \
        and "PluginPreviewCard(decl: preview)" in f and "manifest.preview" in f and "weatherPluginId" not in f.split("PluginPreviewCard")[0].rsplit("VStack",1)[-1] \
        and '"widgetMedium"' in c \
        and all(x in c for x in ['"high"', '"low"', '"hourly"', "widgetMediumBody", "hourlyStrip"]) \
        and "var lastKnown" in w \
        and c.count('weight: .regular))') >= 2 \
        and "40, style: .largeTitle),\n                            weight: .regular" in c \
        and "func retryNow()" in w \
        and "func usesCustomKey" in w

def save_ok(f):
    return "private var isDirty: Bool" in f \
        and ".disabled(!isDirty)" in f \
        and "bridge.plugin_config_saved_at" in f \
        and "bridge.plugin_config_save_hint_weather" in f \
        and "noticeGen" in f

def locate_ok(f, l, c):
    return all(x in l for x in [
        "case restricted", "case timeout",
        "locTimedOut ? .timeout : .failed",
        "var locationAuthorized: Bool"]) \
        and "locationAuthorized" in f \
        and "bridge.plugin_config_locating" in f \
        and ".accessibilityValue(ui.locating" in f \
        and "bridge.plugin_config_location_filled" in f \
        and "bridge.plugin_config_location_timeout" in f \
        and "bridge.plugin_config_location_restricted" in f \
        and "openSettingsURLString" in f \
        and "bridge.plugin_config_location_open_settings" in f \
        and "coordHighlight" in f \
        and "UIImpactFeedbackGenerator" in f \
        and "UINotificationFeedbackGenerator" in f \
        and "scaleEffect(configuration.isPressed" in c \
        and "? 0.97 : 1" in c

def secret_ok(f):
    return ".confirmationDialog(" in f \
        and "ui.confirmClearKey = field.key" in f \
        and "bridge.plugin_config_clear_undo" in f \
        and "settings.weather_custom_rejected_builtin" in f \
        and "hasBuiltinKey" in f

def caps_ok():
    return all(
        len(open(p).read().split("\n")) - 1 <= 1000
        for p in ["MomentWeather.swift",
                  "MomentWeatherLocation.swift",
                  "MomentBridgePluginConfigForm.swift",
                  "MomentBridgePluginConfig.swift"])

checks = {
  "preview": preview_ok(cfg, form, weather),
  "save": save_ok(form),
  "locate": locate_ok(form, loc, cfg),
  "secret": secret_ok(form),
  "caps": caps_ok(),
}
mutants = [
  preview_ok(cfg.replace(
      'case "weatherkit": return "system"',
      'case "weatherkit": return "qweather"', 1),
      form, weather),
  save_ok(form.replace(".disabled(!isDirty)", "", 1)),
  locate_ok(form, loc.replace(
      "case timeout", "case failed2", 1), cfg),
  preview_ok(cfg, form.replace(
      "PluginPreviewCard(decl: preview)",
      "WeatherPreviewCard()", 1), weather),
  preview_ok(cfg.replace(
      '"widgetMedium"', '"widgetLarge"', 1),
      form, weather),
  preview_ok(cfg.replace(
      "40, style: .largeTitle),\n                            weight: .regular",
      "40, style: .largeTitle),\n                            weight: .bold", 1),
      form, weather),
  secret_ok(form.replace(
      "settings.weather_custom_rejected_builtin", "x", 1)),
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok else "")
PYEOF
)
[ -z "$ord512" ] && ok "CC512 天气B版预览/定位/密钥状态在位" \
  || bad "CC512 缺项：$ord512"
# Detail 接线锁：天气豁免运行钮/授权上提/
# 权限去授权/卸载反馈，负对照删豁免即红。
ord512b=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
detail = code("MomentBridgePluginDetail.swift") + code("MomentBridgePluginDetailScope.swift")
store = code("MomentBridgePluginStoreFilter.swift")
def wiring_ok(detail, store):
    # 联网独立卡单层：内段 embedded 去自带
    # 卡面（PluginDetailEmbedded 非内嵌加卡），
    # 只认调用方外卡；回 embedded 缺省即双层
    seg = detail[detail.find(
        "func detailAdvancedWithWeatherNet"):]
    return all([
        "weatherPluginId { return false }" in store,
        "excludeNet: true" in detail,
        "BridgePluginNetSection(" in seg
        and "embedded: true" in seg,
        seg.count(".glassCard(") == 1,
        "plugin_scope_go_grant" in detail,
        "plugin_uninstalled" in detail,
    ])
mutant = wiring_ok(
    detail, store.replace(
        "weatherPluginId { return false }",
        "weatherPluginId { return true }", 1))
mutant2 = wiring_ok(
    "item: item, embedded: false".join(
        detail.rsplit(
            "item: item, embedded: true", 1)),
    store)
print("" if wiring_ok(detail, store)
      and not mutant and not mutant2
      else "detail-wiring")
PYEOF
)
[ -z "$ord512b" ] && ok "CC512 Detail接线在位" \
  || bad "CC512 Detail接线缺项：$ord512b"
