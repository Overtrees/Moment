# verify_ios 分段 99：组 [495]（岛面样式
# 扩展+官方特性补格）。2027-01-01 用户裁定
# 做：样式插件 themeLayout.live 段声明、
# 设为当前三面（灵动岛/锁屏/小组件）同生
# 效。通道：ContentState.style 下发岛/锁
# 屏、共享钥匙串+reloadAllTimelines 下发
# 小组件（App Group 定调不加）。官方审计
# 补格：小组件 accessory 三族+large、深链
# new-note、无障碍装饰隐藏。负对照：任一
# 面脱钩/通道断/族回潮即红。
echo "[495] 岛面样式三面同源（负对照：脱钩即红）"
ord495=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
attr = code("MomentLiveOpsAttributes.swift")
widget = code("MomentLiveOpsWidget.swift")
theme = code("MomentThemeLayout.swift")
chan = code("MomentLiveStyle.swift")
ops = code("MomentLiveOps.swift")
detail = code("MomentThemeLayoutDetail.swift")
app = code("MomentApp.swift")

def spec_ok(a):
    return all(k in a for k in [
        "struct LiveStyleSpec", "var encoded",
        "static func decode",
        "keychainService", "var style: String"])

def channel_ok(c, t, o):
    return ("LiveStyleChannel.publish" in t
        and "reloadAllTimelines" in c
        and "restyleAll" in c
        and "SecItemUpdate" in c
        and o.count("style: Self.currentStyle") - 3 == 0
        and "func restyleAll" in o)

def surfaces_ok(w):
    return (w.count("decode(s.style)") == 2
        and "liveStyleFromKeychain" in w
        and "spec: spec" in w
        and "backgroundOpacity(spec)" in w
        and "keylineTint(tint)" in w
        and "activityBackgroundTint" in w
        and "isStale" in w)

def families_ok(w, a):
    return all(k in w for k in [
        ".systemLarge", ".accessoryCircular",
        ".accessoryRectangular",
        ".accessoryInline",
        "moment://new-note",
        "accessibilityHidden(true)"]) \
        and '"new-note"' in a

def preview_ok(d):
    return ("livePreview" in d
        and "bridge.theme_live_preview" in d)

checks = {
  "spec": spec_ok(attr),
  "channel": channel_ok(chan, theme, ops),
  "surfaces": surfaces_ok(widget),
  "families": families_ok(widget, app),
  "preview": preview_ok(detail),
}
mutants = [
  channel_ok(chan.replace(
      "reloadAllTimelines", "gone", 1),
      theme, ops),
  surfaces_ok(widget.replace(
      "decode(s.style)", "decode(\"\")", 1)),
  families_ok(widget.replace(
      ".accessoryCircular", ".systemSmall", 1),
      app),
  spec_ok(attr.replace(
      "keychainService", "gone", 1)),
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok
      else "")
PYEOF
)
[ -z "$ord495" ] && ok "CC495 岛面样式三面同源在位" \
  || bad "CC495 缺项：$ord495"
