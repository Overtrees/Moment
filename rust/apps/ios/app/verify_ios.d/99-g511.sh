# verify_ios 分段 99：组 [511] 插件面
# UIUX 反馈层（按下态单源/触感/toast 定时
# 关闭播报/触发防抖/行热区/开关单源/主题
# 禁用令牌色对）：机制锁不锁数值字面，
# 负对照回潮即红。详情/配置表单面不在本锁
# 范围（并行线占用），其 .plain 不计。
echo "[511] 插件面反馈层（负对照：回潮即红）"
ord511=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
ext = code("MomentBridgeExtUX.swift")
settings = code("MomentBridgePluginSettings.swift")
trigger = code("MomentBridgePluginTriggerUI.swift")
ai = code("MomentBridgePluginAIUI.swift")
plain_free = [
    "MomentBridgePluginSettings.swift",
    "MomentBridgePluginCommands.swift",
    "MomentBridgeAdvanced.swift",
    "MomentThemeLayoutDetail.swift",
    "MomentExportThemeSettings.swift",
    "MomentIconPack.swift",
    "MomentBlockLayout.swift",
    "MomentCardLayout.swift",
    "MomentCardStyleSettings.swift",
]
style_files = [
    "MomentThemeLayoutDetail.swift",
    "MomentExportThemeSettings.swift",
    "MomentIconPack.swift",
    "MomentBlockLayout.swift",
    "MomentCardLayout.swift",
]

def press_ok(e, files):
    return "struct PluginPressStyle" in e \
        and "T.pressBg" in e \
        and "scaleEffect" in e \
        and "enum BridgeHaptics" in e \
        and all(".buttonStyle(.plain)"
                not in code(f) for f in files)

def toast_ok(e, s):
    return "func showToast" in s \
        and "FailToast.announce" in s \
        and "BridgeHaptics.success()" in s \
        and "BridgeHaptics.failure()" in s \
        and "scheduleToastDismiss" in s \
        and "ui.detail != nil" in s \
        and "onClose" in e \
        and "struct BridgeInlineStatus" in e

def trigger_ok(t):
    return "handled" in t \
        and "bridgeHitTarget()" in t \
        and "BridgeInlineStatus" in t \
        and "plugin_trigger_run_now" in t

def rows_ok(s):
    return s.count("contentShape(Rectangle())") >= 2 \
        and "ui.downloadingId == entry.id" in s \
        and "plugin_link_downloading" in s

def switch_ok(s, a):
    return s.count(".momentSwitch()") >= 3 \
        and ".labelsHidden()" not in s \
        and "plugin_ai_daily_limit" in a \
        and "accessibilityValue" in a

def theme_ok(texts):
    return all(
        "opacity(isCurrent" not in t
        and "T.glassLabelAccent" in t
        and "T.fillAccent18" in t
        for t in texts)

checks = {
  "press": press_ok(ext, plain_free),
  "toast": toast_ok(ext, settings),
  "trigger": trigger_ok(trigger),
  "rows": rows_ok(settings),
  "switch": switch_ok(settings, ai),
  "theme": theme_ok([code(f) for f in style_files]),
}
mutants = [
  press_ok(ext.replace("T.pressBg", "Color.clear"),
           plain_free),
  toast_ok(ext, settings.replace(
      "scheduleToastDismiss", "noop")),
  trigger_ok(trigger.replace("handled", "seen")),
  rows_ok(settings.replace(
      "ui.downloadingId == entry.id", "false")),
  switch_ok(settings.replace(
      ".momentSwitch()", ".labelsHidden()"), ai),
  theme_ok([code(style_files[0]).replace(
      "T.fillAccent18", "T.switchOn")]),
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok else "")
PYEOF
)
[ -z "$ord511" ] && ok "CC511 插件面反馈层在位" \
  || bad "CC511 缺项：$ord511"
