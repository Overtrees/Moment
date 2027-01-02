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
    return "? 6" in h and "? 3 : 2" in h \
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

checks = {
  "tokens": tokens_ok(home),
  "fill": fill_ok(home, chan),
  "icon": icon_ok(home, chan, wx, grid, gridv),
  "guide": guide_ok(lang),
  "bare": bare_ok(home),
}
mutants = [
  tokens_ok(home.replace(
      "contentMarginsDisabled()", "")),
  fill_ok(home.replace("? 6", "? 4", 1), chan),
  icon_ok(home.replace("content.weatherSymbol",
      '"cloud.sun.fill"'), chan, wx, grid, gridv),
  guide_ok(lang + "尚未提供"),
  bare_ok(home + ".background(accent, in: Circle())"),
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok
      else "")
PYEOF
)
[ -z "$ord519" ] && ok "CC519 精细度/动态图标/指南更正在位" \
  || bad "CC519 缺项：$ord519"
