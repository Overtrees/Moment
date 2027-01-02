# verify_ios 分段 99：组 [516] 小组件全型
# 进图库（2027-01-02 用户裁定：全部做出来
# 放在小组件页面、去除后台任务页「小组件
# 内容」选项；各型 displayName/description
# 与实际型对应，不一型冒充全型）。行为：
# 最近/置顶/待办/天气四型各独立 Widget 入
# Bundle、小/中/大三档、型别快照键全型
# 发布、设置面无内容源选型行、样式仍认
# themeLayout.live 骨架槽位。负对照：删一型/
# 名称回一型冒充/选型行回潮/large 缺档即红。
echo "[516] 小组件全型进图库（负对照：删型/冒充/选型回潮/缺档即红）"
ord516=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
attr = code("MomentLiveOpsAttributes.swift")
bundle = code("MomentLiveOpsWidget.swift")
home = code("MomentHomeWidgets.swift")
chan = code("MomentLiveStyle.swift")
adv = code("MomentBridgeAdvanced.swift")

KINDS = ["recent", "pinned", "todo", "weather"]
WIDGETS = ["MomentRecentWidget",
    "MomentPinnedWidget", "MomentTodoWidget",
    "MomentWeatherWidget"]
NAMES = ["最近笔记", "置顶笔记",
    "今日待办", "天气"]
DESCS = ["显示最近编辑的笔记",
    "显示置顶的笔记", "显示未完成的待办",
    "显示当前天气"]

def skeleton_ok(a):
    return all(k in a for k in [
        "enum WidgetSkeleton",
        "contentSources"]
        + ['"%s"' % k for k in KINDS]
        + ['defaultContentSource = "recent"',
           '"themeLayout.live"', "styleSlots",
           '"systemSmall"', '"systemMedium"',
           '"systemLarge"']) \
        and '"newNote"' not in a

def gallery_ok(b, h):
    return all(w + "()" in b for w in WIDGETS) \
        and all("struct %s: Widget" % w in h
                for w in WIDGETS) \
        and all(n in h or n in attr
                for n in NAMES) \
        and all(d in h or d in attr for d in DESCS) \
        and "configurationDisplayName" in h \
        and "typeName(kind)" in h \
        and "最近笔记 / 今日待办" not in h

def families_ok(h):
    seg = h[h.find(".supportedFamilies"):]
    seg = seg[:seg.find("])") + 2]
    return all(k in seg for k in [
        ".systemSmall", ".systemMedium",
        ".systemLarge"])

def channel_ok(c, a):
    return "for kind in WidgetSkeleton" in c \
        and ".contentSources" in c \
        and "snapshotKey(kind)" in c \
        and "selectedKind" not in c \
        and "widgetContentKind" not in c \
        and all('case "%s":' % k in c
                for k in KINDS) \
        and "snapshotKey(" in a

def settings_ok(a):
    return all(k not in a for k in [
        "moment.widget.kind",
        "moment.widget.style",
        "bridge.widget_content",
        "widgetKind", "widgetStyleName"])

checks = {
  "skeleton": skeleton_ok(attr),
  "gallery": gallery_ok(bundle, home),
  "families": families_ok(home),
  "channel": channel_ok(chan, attr),
  "settings": settings_ok(adv),
}
mutants = [
  gallery_ok(bundle.replace(
      "MomentPinnedWidget()", "", 1), home),
  gallery_ok(bundle, home.replace(
      "typeDescription(kind)",
      '"最近笔记 / 今日待办 / 天气 / 新建"', 1)),
  settings_ok(adv + '\n"moment.widget.kind"'),
  families_ok(home.replace(
      ".systemLarge", ".systemSmall", 1)),
  channel_ok(chan.replace(
      "for kind in WidgetSkeleton",
      "for kind in [WidgetSkeleton", 1), attr),
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok
      else "")
PYEOF
)
[ -z "$ord516" ] && ok "CC516 小组件全型进图库在位" \
  || bad "CC516 缺项：$ord516"
