# verify_ios 分段 99：组 [519] 小组件精细度
# +动态天气图标+指南过时更正（2027-01-02
# 用户敲定效果图）：四型同令牌同节奏（内距
# 分档/型名退后/主文细节分级/行高分隔线/
# 小2中3大6填满/天气温度恒主位/锁屏圆形
# 主数矩形双行），天气图标认实际状况单源
# （小组件/锁屏/首页同认），指南删「尚未
# 提供」过时描述。负对照：令牌回潮/行数
# 回退/图标写死/过时文案回潮即红。
echo "[519] 小组件精细度与动态天气图标（负对照：回潮即红）"
ord519=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
home = code("MomentHomeWidgets.swift")
chan = code("MomentLiveStyle.swift")
wx = code("MomentWeather.swift")
grid = code("MomentHomeGrid.swift")
gridv = code("MomentHomeGridView.swift")
lang = open("../../web/lang/zh-CN.json").read()
attr = code("MomentLiveOpsAttributes.swift")
app = code("MomentApp.swift")
fmt = open("../../../crates/core/src/fmt.rs").read()

def tokens_ok(h):
    return "family == .systemSmall ? 14 : 16" in h \
        and "contentMarginsDisabled()" in h \
        and "size: 13 * scale" in h \
        and "size: 15 * scale" in h \
        and "size: 11 * scale" in h \
        and "22 * scale" in h \
        and "Divider()" in h \
        and "frame(height: rowHeight)" in h

def fill_ok(h, c):
    return "? 5" in h and "? 3 : 2" in h \
        and "prefix(6)" in c \
        and "tempSize" in h \
        and "mainNumber" in h \
        and "rectSub" in h

def icon_ok(h, c, w, g, gv):
    return "var symbol: String" in w \
        and "cloud.bolt.rain.fill" in w \
        and "moon.stars.fill" in w \
        and "weatherSymbol = now.symbol" in c \
        and "content.weatherSymbol" in h \
        and "w.symbol" in g \
        and "w.symbol" in gv

def bare_ok(h):
    # 图标无圆形包裹（2027-01-02 用户裁定）：
    # 页眉图标本体 accent 直显，Circle 底衬
    # 零残留（待办行 circle 字形本体不在此列）。
    return "in: Circle()" not in h \
        and ".foregroundStyle(headerTint)" in h \
        and "headerTint" in h

def guide_ok(l):
    return "尚未提供" not in l \
        and "计划中的独立第五层" not in l

def ab_ok(h, c, a, ap, fmt=fmt):
    # A+B（2027-01-02）：天气锚底/计数胶囊
    # 保留 accent 淡染/空态去重图标/分隔线
    # 淡化对齐/型名 muted 提亮/时间线刷新/
    # 预览示例/待办交互勾选队列认领/新建钮/
    # 大档摘要两行/计数 ExpandCount 语言单位单源。
    return "Spacer(minLength: 12)" in h \
        and "accent.opacity(0.16)" in h \
        and "in: Capsule())" in h \
        and "size: 22 * scale" not in h \
        and "Divider()" in h \
        and ".opacity(0.5)" in h \
        and "LiveOpStyle.muted" in h \
        and "policy: .after(next)" in h \
        and "30 * 60" in h \
        and "context.isPreview" in h \
        and ".preview(kind)" in h \
        and "static func preview" in a \
        and "ToggleTodoWidgetIntent" in h \
        and "Button(intent:" in h \
        and "WidgetTodoCommand.enqueue" in h \
        and "drainTodoCommands" in c \
        and "drainTodoCommands" in ap \
        and "moment://new-note" in h \
        and "row.excerpt" in h \
        and "excerpt: $0.snippet" in c \
        and "blockId: $0.2" in c \
        and c.count("ExpandCount.format(") >= 3 \
        and '"12.3万"' in fmt and '"123.5k"' in fmt

checks = {
  "tokens": tokens_ok(home),
  "fill": fill_ok(home, chan),
  "icon": icon_ok(home, chan, wx, grid, gridv),
  "guide": guide_ok(lang),
  "bare": bare_ok(home),
  "ab": ab_ok(home, chan, attr, app),
}
mutants = [
  tokens_ok(home.replace(
      "contentMarginsDisabled()", "")),
  fill_ok(home.replace("? 5", "? 4", 1), chan),
  icon_ok(home.replace("content.weatherSymbol",
      '"cloud.sun.fill"'), chan, wx, grid, gridv),
  guide_ok(lang + "尚未提供"),
  bare_ok(home + ".background(accent, in: Circle())"),
  ab_ok(home.replace("policy: .after(next)",
      "policy: .never"), chan, attr, app),
  ab_ok(home, chan.replace("ExpandCount.format(",
      "String("), attr, app),
  ab_ok(home.replace("Button(intent:",
      "Button(action:"), chan, attr, app),
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok
      else "")
PYEOF
)
[ -z "$ord519" ] && ok "CC519 精细度/动态图标/指南更正在位" \
  || bad "CC519 缺项：$ord519"
