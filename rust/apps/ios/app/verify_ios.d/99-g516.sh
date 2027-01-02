# verify_ios 分段 99：组 [516] 小组件骨架
# （2027-01-02 用户裁定骨架默认生效、样式
# 走插件）。行为：骨架声明单源含内容源
# 槽位（默认最近笔记）/样式槽位
# （themeLayout.live）/尺寸小中大三档；
# 内容通道与快照缺省认骨架默认、appex
# supportedFamilies 三档全开、设置面骨架
# 配置行显生效样式名。负对照：默认改型/
# large 缺档/样式状态行删即红。
echo "[516] 小组件骨架（负对照：默认改型/缺档/删样式行即红）"
ord516=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
attr = code("MomentLiveOpsAttributes.swift")
widget = code("MomentLiveOpsWidget.swift")
chan = code("MomentLiveStyle.swift")
adv = code("MomentBridgeAdvanced.swift")

def skeleton_ok(a):
    return all(k in a for k in [
        "enum WidgetSkeleton",
        "contentSources", '"recent"',
        '"todo"', '"weather"', '"newNote"',
        'defaultContentSource = "recent"',
        '"themeLayout.live"', "styleSlots",
        '"systemSmall"', '"systemMedium"',
        '"systemLarge"'])

def default_ok(a, c):
    return ("WidgetSkeleton\n        .defaultContentSource"
            in a or "WidgetSkeleton.defaultContentSource" in a) \
        and "WidgetSkeleton.defaultContentSource" in c \
        and "WidgetSkeleton.contentSources" in c

def families_ok(w):
    seg = w[w.find(".supportedFamilies"):]
    seg = seg[:seg.find("])") + 2]
    return all(k in seg for k in [
        ".systemSmall", ".systemMedium",
        ".systemLarge"])

def config_ok(a):
    return all(k in a for k in [
        "moment.widget.kind",
        "moment.widget.style",
        "bridge.widget_style_note",
        "widgetStyleName",
        "ThemeLayoutSelection"])

checks = {
  "skeleton": skeleton_ok(attr),
  "default": default_ok(attr, chan),
  "families": families_ok(widget),
  "config": config_ok(adv),
}
mutants = [
  skeleton_ok(attr.replace(
      'defaultContentSource = "recent"',
      'defaultContentSource = "newNote"', 1)),
  families_ok(widget.replace(
      ".systemLarge", ".systemSmall", 1)),
  config_ok(adv.replace(
      "moment.widget.style", "moment.widget.gone", 1)),
  default_ok(attr, chan.replace(
      "WidgetSkeleton.defaultContentSource",
      '"newNote"', 1)),
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok
      else "")
PYEOF
)
[ -z "$ord516" ] && ok "CC516 小组件骨架在位" \
  || bad "CC516 缺项：$ord516"
