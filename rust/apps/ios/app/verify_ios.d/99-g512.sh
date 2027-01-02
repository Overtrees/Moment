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
cfg = code("MomentBridgePluginConfig.swift")
weather = code("MomentWeather.swift")
loc = code("MomentWeatherLocation.swift")

def preview_ok(c, f, w):
    seg = c[c.find("static func statusKind"):]
    seg = seg[:seg.find("static func timeText")]
    return all(x in seg for x in [
        'case "weatherkit": return "system"',
        'case "qweather", "caiyun": return provider',
        'guard hasNow, !failed else { return "stale" }',
        'default: return "updated"']) \
        and "weather.now ?? weather.lastKnown?.now" in c \
        and "weather.retryNow()" in c \
        and "系统天气" in c \
        and "和风天气（系统源暂不可用）" in c \
        and "暂未获取" in c and "上次 {time}" in c \
        and "你的密钥" in c \
        and "401" not in c[c.find("struct WeatherPreviewCard"):] \
        and "WeatherPreviewCard()" in f \
        and "var lastKnown" in w \
        and "func retryNow()" in w \
        and "func usesCustomKey" in w

def save_ok(f):
    return "private var isDirty: Bool" in f \
        and ".disabled(!isDirty)" in f \
        and "已保存 {time}，正在更新" in f \
        and "保存后立即更新预览与首页天气卡" in f \
        and "noticeGen" in f

def locate_ok(f, l, c):
    return all(x in l for x in [
        "case restricted", "case timeout",
        "locTimedOut ? .timeout : .failed",
        "var locationAuthorized: Bool"]) \
        and "locationAuthorized" in f \
        and "定位中…" in f \
        and ".accessibilityValue(ui.locating" in f \
        and "已填入当前位置，保存后更新" in f \
        and "定位超时，可再试或手填" in f \
        and "定位受系统限制" in f \
        and "openSettingsURLString" in f \
        and "去设置开启" in f \
        and "coordHighlight" in f \
        and "UIImpactFeedbackGenerator" in f \
        and "UINotificationFeedbackGenerator" in f \
        and "scaleEffect(configuration.isPressed" in c \
        and "? 0.97 : 1" in c

def secret_ok(f):
    return ".confirmationDialog(" in f \
        and "ui.confirmClearKey = field.key" in f \
        and "撤销清除" in f \
        and "密钥无效，已用内置源" in f \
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
  secret_ok(form.replace(
      "密钥无效，已用内置源", "已设置", 1)),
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
    return all([
        "weatherPluginId { return false }" in store,
        "excludeNet: true" in detail,
        "BridgePluginNetSection(item: item)" in detail,
        "plugin_scope_go_grant" in detail,
        "plugin_uninstalled" in detail,
    ])
mutant = wiring_ok(
    detail, store.replace(
        "weatherPluginId { return false }",
        "weatherPluginId { return true }", 1))
print("" if wiring_ok(detail, store)
      and not mutant else "detail-wiring")
PYEOF
)
[ -z "$ord512b" ] && ok "CC512 Detail接线在位" \
  || bad "CC512 Detail接线缺项：$ord512b"
