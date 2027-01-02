# verify_ios 分段 99：组 [518] 小组件优化
# （2027-01-02 审计八项用户敲定效果图）：
# 令牌根色底、型名主层级+计数、逐行行集
# 与逐行深链、逐型特征（待办圈/置顶标记/
# 天气时效来源）、空态动作深链、锁屏三档
# 声明、渲染模式分支、图库五语、字号槽位
# 消费。负对照：淡染底回潮/逐行链删/空态
# 动作删/锁屏档删/渲染分支删即红。
echo "[518] 小组件优化八项（负对照：回潮即红）"
ord518=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
home = code("MomentHomeWidgets.swift") \
    + code("MomentHomeWidgetsBody.swift")  # 收口拆分合读
attr = code("MomentLiveOpsAttributes.swift")
chan = code("MomentLiveStyle.swift")

def bg_ok(h, a):
    return "widgetRoot(spec)" in h \
        and "func widgetRoot" in a \
        and "0xDAE3F0" in a \
        and "accent.opacity(\n" not in h

def rows_ok(h, a, c):
    return "struct WidgetRow" in a \
        and "var rows: [WidgetRow]" in a \
        and "decodeIfPresent" in a \
        and "Link(destination:" in h \
        and "moment://note/" in h \
        and "relativeLabel" in c \
        and "widget_count_notes" in c \
        and "widget_todo_open" in c

def kind_ok(h, c):
    return '"circle"' in h \
        and "widget_pinned_mark" in c \
        and "widget_updated" in c \
        and "widget_source_qweather" in c \
        and "updatedLabel" in h \
        and "sourceLabel" in h

def empty_ok(h, a, c):
    return "emptyAction" in h \
        and "emptyLink" in a \
        and "moment://new-note" in c \
        and "widget_empty_action_new" in c

def family_ok(h, a):
    seg = h[h.find(".supportedFamilies"):]
    seg = seg[:seg.find("])") + 2]
    return all(k in seg for k in [
        ".systemSmall", ".systemMedium",
        ".systemLarge", ".accessoryCircular",
        ".accessoryRectangular",
        ".accessoryInline"]) \
        and "accessoryCircular" in a

def render_ok(h, a):
    return "renderingMode != .fullColor" in h \
        and "textScale(spec)" in h \
        and "typeDescription" in a \
        and "Locale.current" in a \
        and "Pinned notes" in a \
        and '"Moment "' not in h

checks = {
  "bg": bg_ok(home, attr),
  "rows": rows_ok(home, attr, chan),
  "kind": kind_ok(home, chan),
  "empty": empty_ok(home, attr, chan),
  "family": family_ok(home, attr),
  "render": render_ok(home, attr),
}
mutants = [
  bg_ok(home.replace("widgetRoot(spec)",
      "accent.opacity(0.10)"), attr),
  rows_ok(home.replace("Link(destination:",
      "Group {"), attr, chan),
  kind_ok(home.replace('"circle"',
      '"checkmark"'), chan),
  empty_ok(home, attr, chan.replace(
      "moment://new-note", "moment://home")),
  family_ok(home.replace(
      ".accessoryInline])", "])", 1), attr),
  render_ok(home.replace(
      "renderingMode != .fullColor",
      "false"), attr),
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok
      else "")
PYEOF
)
[ -z "$ord518" ] && ok "CC518 小组件优化八项在位" \
  || bad "CC518 缺项：$ord518"
