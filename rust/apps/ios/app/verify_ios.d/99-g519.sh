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
home = code("MomentHomeWidgets.swift") \
    + code("MomentHomeWidgetsBody.swift")  # 收口拆分合读
chan = code("MomentLiveStyle.swift")
wx = code("MomentWeather.swift") + code("MomentWeatherKeys.swift")  # SZ216拆分合读
grid = code("MomentHomeGrid.swift")
gridv = code("MomentHomeGridView.swift")
lang = open("../../web/lang/zh-CN.json").read()
attr = code("MomentLiveOpsAttributes.swift")
app = code("MomentApp.swift")
fmt = open("../../../crates/core/src/fmt.rs").read()
corewx = open("../../../crates/core/src/weather.rs").read()
ffi = open("../../../crates/ffi/src/lib.rs").read()
bind = open("../bindings/moment_ffi.swift").read()
wk = code("MomentBridgePluginConfig.swift")
layout = code("MomentBridgePluginConfigLayout.swift")
tail = open("build-app2.d/10-tail.sh").read()
proc = open("../../../../scripts/"
            "appintentsmetadataprocessor.py").read()
sim = open("../../../../scripts/"
           "revyl-sim-build.sh").read()
panel = open("../../web/plugin-host/panel.js").read()
liveops = code("MomentLiveOpsWidget.swift")
load = code("MomentLibraryLoad.swift")
lib = open("MomentLibrary.swift").read()

def tokens_ok(h):
    return "family == .systemSmall ? 12 : 16" in h \
        and "contentMarginsDisabled()" in h \
        and "size: 13 * scale" in h \
        and "size: 15 * scale" in h \
        and "size: 11 * scale" in h \
        and "? 20 : 22) * scale" in h \
        and "Divider()" in h \
        and "frame(height: rowHeight(shown.count))" in h

def fill_ok(h, c):
    return "? 5" in h and "? 3 : 3" in h \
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
    # 页眉图标无圆形包裹（2027-01-02 裁定）；
    # 唯一 Circle 底衬是新建圆钮（同日裁定
    # 重新设计），多一处即图标包裹回潮。
    return h.count("in: Circle()") == 1 \
        and ".foregroundStyle(headerTint)" in h \
        and "headerTint" in h

def guide_ok(l):
    return "尚未提供" not in l \
        and "计划中的独立第五层" not in l

def ab_ok(h, c, a, ap, lo="", fmt=fmt):
    # A+B（2027-01-02）：天气锚底/计数胶囊
    # 保留 accent 淡染/空态去重图标/分隔线
    # 淡化对齐/型名 muted 提亮/时间线刷新/
    # 预览示例/待办交互勾选队列认领/新建钮/
    # 大档摘要两行/计数 ExpandCount 语言单位单源。
    return "Spacer(minLength: 8)" in h \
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
        and "WidgetTodoCommand.enqueue" in h + lo \
        and "drainTodoCommands" in c \
        and "drainTodoCommands" in ap \
        and "moment://new-note" in h \
        and "row.excerpt" in h \
        and "excerpt: $0.snippet" in c \
        and "blockId: $0.2" in c \
        and 'hasPrefix("- [ ] ")' in c \
        and '"\\(block.id)#\\(i)"' in c \
        and '"- [x] "' in c \
        and 'canonicalAtomType(atom)' in c \
        and '"\\(block.id)@\\(aid)"' in c \
        and 'block.runs[ri]["_atom"] = atom' in c \
        and c.count("ExpandCount.format(") >= 3 \
        and '"12.3万"' in fmt and '"123.5k"' in fmt

def c_ok(h, c, a, w, wk, core, ffi, bind):
    # C 档：三源预报（WeatherKit daily/hourly、
    # 和风 3d/24h、彩云同载荷）+快照高低温/
    # 逐时存量兼容+天气 A 版式+动态字体叠乘
    # 钳制。配置面改判（2027-01-02 线2 恢复）：
    # processor 已建立配置意图形态、四型恒
    # AppIntentConfiguration，静态回潮即红。
    return "dailyForecast" in wk \
        and "hourlyForecast" in wk \
        and "conditionKey" in wk \
        and '"3d"' in w and '"24h"' in w \
        and "weatherParseQweatherForecast" in w \
        and "parse_qweather_forecast" in core \
        and "parse_caiyun_forecast" in core \
        and "weather_parse_qweather_forecast" in ffi \
        and "weatherParseQweatherForecast" in bind \
        and "applyForecast" in w \
        and "struct WidgetHour" in a \
        and "decodeIfPresent" in a \
        and "var hourly: [WidgetHour]" in a \
        and "s.high = now.high" in c \
        and "s.hourly = now.hourly" in c \
        and "hourlyStrip" in h \
        and "content.high" in h \
        and "? 34" not in h.split(
            "func weatherBody")[1].split(
            "hourlyStrip")[0] \
        and "alignment: .trailing" in h \
        and "AppIntentConfiguration(" in h \
        and "StaticConfiguration(" not in h \
        and "WidgetConfigurationIntent" in h \
        and "AppIntentTimelineProvider" in h \
        and "enum WidgetRowCap: String, AppEnum" in h \
        and "dynamicTypeSize" in h \
        and "min(1.35" in h \
        and "textScale(spec) * dyn" in h

def census_ok(h):
    # census+高度账令牌：内距14/16、页眉槽22
    # 字形16>型名13、主文15>细节11、行高
    # 小44/中30/大54、页眉下距6/8/14、
    # 温度38/40/58、scale系统族钳1.05、
    # 锁屏圆16/17 矩18/15/11。
    return "family == .systemSmall ? 12 : 16" in h \
        and "? 20 : 22) * scale" in h \
        and "size: 16 * scale" in h \
        and "size: 13 * scale" in h \
        and "size: 15 * scale" in h \
        and "size: 11 * scale" in h \
        and "? 33" in h and ": 30) * scale" in h \
        and ": 54) * scale" in h \
        and "? 6" in h.split(
            "var headerGap")[1].split(
            "var headerHeight")[0] \
        and "? 8 : 14" in h.split(
            "var headerGap")[1].split(
            "var headerHeight")[0] \
        and "? 36" in h and "? 40" in h \
        and ": 58) * scale" in h \
        and "? 1.15 : 1.05" in h \
        and "16 * min(scale, 1.15)" in h \
        and "17 * min(scale, 1.15)" in h \
        and "18 * min(scale, 1.15)" in h \
        and "accent.opacity(0.16)" in h

def height_ok(h):
    # 高度数值模型（行高=字号×1.21，scale
    # 上限1.05）：中档旧堆叠约244>158 为
    # 溢出根源；新账三档均入158/158/354，
    # 行型同账。令牌回潮即模型超高。
    if "? 36" not in h or "? 40" not in h \
            or "? 1.15 : 1.05" not in h \
            or "family == .systemLarge" not in h \
            or "if family == .systemLarge" not in h:
        return False
    s, lh = 1.05, 1.21
    small = 24 + 22*s + 4 + 36*s*lh + 4 \
        + (11+13)*s*lh + 3
    medium = 32 + 24*s + 6 + 40*s*lh + 4 \
        + (11+13)*s*lh + 2
    large = 32 + 26*s + 10 + 58*s*lh + 6 \
        + (13+18+15)*s*lh + 12 + 11*s*lh
    rows = (24 + 22*s + 4 + 33*s*3,
            32 + 24*s + 6 + 30*s*3,
            32 + 26*s + 10 + 54*s*5)
    return small <= 158 and medium <= 158 \
        and large <= 354 \
        and rows[0] <= 158 and rows[1] <= 158 \
        and rows[2] <= 354

def small_ok(h):
    # 小档四型158账+真机照片减法：3行33藏
    # detail标题13，页眉最近/置顶小档计数
    # 让位新建钮、待办计数纯数字、天气更新
    # 只中档，空态居中；中档行数不足行高
    # 72/42+摘要填底（内容区96不溢）。
    return "? 12 : 16" in h and "? 33" in h \
        and "? 3 : 3" in h \
        and "family == .systemSmall ? 13 : 15" in h \
        and "family != .systemSmall" in h \
        and "family == .systemSmall ? 4 : 5" in h \
        and "maxHeight: .infinity" in h \
        and 'content.kind == "recent"' in h \
        and "family == .systemMedium," in h \
        and "fixedSize(horizontal: true" in h \
        and "alignment: .center" in h \
        and "shown <= 1 ? 72" in h \
        and "shown == 2 ? 42" in h \
        and "shown.count <= 2" in h \
        and 'content.kind != "pinned"' in h \
        and 24 + 23.1 + 4 + 33 * 1.05 * 3 <= 158 \
        and 32 + 25.2 + 6 + 72 * 1.05 <= 158 \
        and 32 + 25.2 + 6 + 42 * 1.05 * 2 <= 158

def temp_font_ok(h):
    # 大温度系统默认设计+恒常规字重
    # （2027-01-02 327 真机仍指太粗）：
    # 无 rounded/monospaced/描边叠加，
    # 温度段不认样式 weight。
    seg = h.split("func weatherBody")[1] \
        .split("hourlyStrip")[0]
    return "design:" not in h \
        and ".rounded" not in h \
        and "monospaced" not in h \
        and "weight: .regular" in seg \
        and ".semibold" not in seg.split(
            'Text("\\(temp)°")')[1].split(
            "Spacer")[0] \
        and 'Text("\\(temp)°")' in seg

def instant_ok(c, w, ap):
    # 操作后立即更新四型全是：发布单点
    # 写后读回+首拍立即全重载+1s尾拍不丢
    # 末拍，天气取数/失效直发不认首页签名，
    # 退后台强制重写立即重载。
    return "requestReload(force: force)" in c \
        and "pendingReload?.cancel()" in c \
        and "reloadAllTimelines()" in c \
        and "WidgetSnapshotStore.read(key)" in c \
        and "static func publishWeather()" in c \
        and w.count("publishWeather()") >= 3 \
        and "force: true" in ap

def sync_ok(c, a, ld):
    # 勾选双向同步（2027-01-02 真机不通）：
    # App Group 跨进程写后 synchronize、
    # 读前 CFPreferencesAppSynchronize；
    # 认领不只认 scenePhase（冷启加载完+
    # 发布漏斗每拍补认领）；已入队勾选在
    # 发布面叠加不被覆写回未勾。
    return a.count("synchronize()") >= 3 \
        and "CFPreferencesAppSynchronize" in a \
        and "syncFromDisk()" in a \
        and "drainTodoCommands(library: library)" in c \
        and "draining" in c \
        and "queued.contains" in c \
        and "drainTodoCommands(" in ld

def wx_head_ok(h, lay, pan):
    # 天气页眉去型名认位置+状况（2027-01-02
    # 用户裁定）：小组件 headerText 单源、
    # weatherBody 不再重复城市状况、逐时锚底
    # 填空洞；预览中卡 iOS/Web 同口径页眉
    # 认 place、右列只留高低温。
    seg = h.split("func weatherBody")[1] \
        .split("hourlyStrip")[0]
    return "var headerText" in h \
        and "Text(headerText)" in h \
        and "content.city" in h.split(
            "var headerText")[1].split(
            "systemBody")[0] \
        and "content.city" not in seg \
        and "content.condition" not in seg \
        and seg.count("Spacer(minLength: 8)") >= 1 \
        and "place.isEmpty" in lay \
        and lay.count("let place") == 1 \
        and "place || lt(" in pan \
        and pan.count("esc(place)") == 0

def guide_todo_ok(c, lb):
    # 种子指南练习待办不占小组件待办源
    # （2027-01-02 真机占位）：guide 篇 3 条
    # - [ ] 练习仍在篇内可勾，待办快照段
    # 排除 guide 篇；排除只认 todo 段，不波
    # 及最近/置顶（指南置顶照常显）。
    seg = c.split('case "todo":')[1] \
        .split('case "weather":')[0]
    return lb.count("- [ ] 试一试") == 3 \
        and 'memo.id != "guide"' in seg \
        and c.count('memo.id != "guide"') == 1

def small_icon_ok(h):
    # 小档图标减法+上色三层（2027-01-02
    # 评估落码）：小档最近/置顶/待办撤页眉
    # 图标（27pt 给型名/计数），天气图标/
    # 待办圈/新建钮保留，中大档保留；天气
    # headerTint 认 mono 回落 primary，
    # 状况色不留彩色例外。高度账不变
    # （页眉高认 frame 20/22 不认图标）。
    seg = h.split("var headerTint")[1] \
        .split("var inlineText")[0]
    return "var showHeaderIcon" in h \
        and "family != .systemSmall" in h \
        and 'content.kind == "weather"' in h.split(
            "var showHeaderIcon")[1].split(
            "systemBody")[0] \
        and "if showHeaderIcon {" in h \
        and 'spec.tint == "mono"' in seg \
        and "return .primary" in seg \
        and seg.index('spec.tint == "mono"') \
            < seg.index('content.kind == "weather"') \
        and "todoToggle(row)" in h \
        and '"moment://new-note"' in h \
        and 24 + 23.1 + 4 + 33 * 1.05 * 3 <= 158

def pencil_circle_ok(h):
    # 新建圆钮 A 斜铅笔+纸：直径三档同20
    # 对齐页眉标题/计数胶囊同高、自绘
    # PencilPaperGlyph 占圆径62%勿套SF
    # （plus/pencil/square.and.pencil 均禁）、
    # accent淡染圆底整圆热区，mono经
    # accent回落primary；页眉高小20/中大22
    # 下距6/8/14补偿总高账不变三档。
    seg = h.split('"moment://new-note"')[1] \
        .split("accessibilityLabel")[0]
    return "struct PencilPaperGlyph: Shape" in h \
        and "var pencilDiameter" in h \
        and "20 * scale" in h \
        and "pencilDiameter * 0.62" in h \
        and "PencilPaperGlyph()" in seg \
        and "pencilGlyphSize" in seg \
        and "pencilLine" in seg \
        and 'systemName: "plus"' not in h \
        and 'systemName: "pencil' not in h \
        and "square.and.pencil" not in h \
        and "plusDiameter" not in h \
        and "accent.opacity(0.16)" in seg \
        and "in: Circle())" in seg \
        and "contentShape(Circle())" in seg \
        and "frame(height: headerHeight)" in h \
        and 24 + 20*1.05 + 6 + 33*1.05*3 <= 158 \
        and 32 + 22*1.05 + 8 + 30*1.05*3 <= 158 \
        and 32 + 22*1.05 + 14 + 54*1.05*5 <= 354

def cfg_ok(h, t, pr, sm):
    # 四型可配置恢复三面锁（线2）：四配置意图
    # +默认值消费方在位、processor 认
    # WidgetConfigurationIntent/Never/枚举默认、
    # 10-tail 严格生成（无 relax）断言 Toggle+
    # 四配置+枚举、sim 守卫分面同步。任一面
    # 回退（静态/relax/缺型）即红。
    names = ("RecentWidgetConfigIntent",
             "PinnedWidgetConfigIntent",
             "TodoWidgetConfigIntent",
             "WeatherWidgetConfigIntent")
    return all(("struct " + n
                + ": WidgetConfigurationIntent") in h
               for n in names) \
        and h.count("static var isDiscoverable = false") >= 4 \
        and "e.rowCap = cfg.rows.value" in h \
        and "e.hideChecked = cfg.hideChecked" in h \
        and "e.showHourly = cfg.showHourly" in h \
        and "e.showSource = cfg.showSource" in h \
        and "AppIntents.WidgetConfigurationIntent" in pr \
        and "Swift.Never" in pr \
        and "an enum default case" in pr \
        and "RELAX_APP_INTENTS" not in t \
        and all(n in t for n in names) \
        and '"ToggleTodoWidgetIntent"' in t \
        and '"WidgetRowCap"' in t \
        and all(n in sm for n in names) \
        and "WidgetConfigurationIntent" in sm \
        and t.count('-primary-file "$HERE/'
                    'MomentLiveOpsWidget.swift"') >= 2 \
        and t.count('-primary-file "$HERE/'
                    'MomentHomeWidgets.swift"') >= 2 \
        and sm.count("skip appex-only") == 3 \
        and "MomentHomeWidgetsBody.swift) echo" in sm

checks = {
  "tokens": tokens_ok(home),
  "fill": fill_ok(home, chan),
  "icon": icon_ok(home, chan, wx, grid, gridv),
  "guide": guide_ok(lang),
  "bare": bare_ok(home),
  "ab": ab_ok(home, chan, attr, app, liveops),
  "c": c_ok(home, chan, attr, wx, wk,
            corewx, ffi, bind),
  "census": census_ok(home),
  "height": height_ok(home),
  "instant": instant_ok(chan, wx, app),
  "small": small_ok(home),
  "tempfont": temp_font_ok(home),
  "sync": sync_ok(chan, attr, load),
  "wxhead": wx_head_ok(home, layout, panel),
  "guidetodo": guide_todo_ok(chan, lib),
  "smallicon": small_icon_ok(home),
  "pencilcircle": pencil_circle_ok(home),
  "cfg": cfg_ok(home, tail, proc, sim),
  "caps": all(
      len(open(p).read().split("\n")) - 1 <= 1000
      for p in ["MomentHomeWidgets.swift",
                "MomentHomeWidgetsBody.swift",
                "MomentLiveOpsWidget.swift"]),
}
mutants = [
  tokens_ok(home.replace(
      "contentMarginsDisabled()", "")),
  fill_ok(home.replace("? 5", "? 4", 1), chan),
  icon_ok(home.replace("content.weatherSymbol",
      '"cloud.sun.fill"'), chan, wx, grid, gridv),
  guide_ok(lang + "尚未提供"),
  bare_ok(home + ".background(accent, in: Circle()) x in: Circle()"),
  ab_ok(home.replace("policy: .after(next)",
      "policy: .never"), chan, attr, app),
  ab_ok(home, chan.replace("ExpandCount.format(",
      "String("), attr, app),
  ab_ok(home.replace("Button(intent:",
      "Button(action:"), chan, attr, app),
  c_ok(home.replace("AppIntentConfiguration(",
      "StaticConfiguration("), chan, attr, wx,
      wk, corewx, ffi, bind),
  cfg_ok(home.replace(
      "struct TodoWidgetConfigIntent", "struct X"),
      tail, proc, sim),
  cfg_ok(home, tail + " RELAX_APP_INTENTS",
      proc, sim),
  cfg_ok(home, tail,
      proc.replace("WidgetConfigurationIntent", "X"),
      sim),
  cfg_ok(home, tail.replace(
      '-primary-file "$HERE/MomentLiveOpsWidget.swift"',
      '-primary-file "$HERE/MomentLiveOpsAttributes.swift"'),
      proc, sim),
  cfg_ok(home, tail, proc,
      sim.replace("skip appex-only", "skip x", 1)),
  cfg_ok(home, tail, proc,
      sim.replace("WeatherWidgetConfigIntent", "X")),
  c_ok(home.replace("min(1.35", "min(9.99"),
      chan, attr, wx, wk, corewx, ffi, bind),
  c_ok(home, chan, attr,
      wx.replace('"24h"', '"24x"'),
      wk, corewx, ffi, bind),
  census_ok(home.replace("? 33", "? 44", 1)),
  census_ok(home.replace(
      "size: 16 * scale", "size: 15 * scale", 1)),
  c_ok(home.replace("alignment: .trailing",
      "alignment: .leading", 1), chan, attr, wx,
      wk, corewx, ffi, bind),
  height_ok(home.replace("? 40", "? 46", 1)),
  height_ok(home.replace(
      "? 1.15 : 1.05", "? 1.15 : 1.35", 1)),
  census_ok(home.replace(": 30) * scale", ": 34) * scale", 1)),
  instant_ok(chan.replace(
      "requestReload(force: force)", ""),
      wx, app),
  small_ok(home.replace("? 33", "? 44", 1)),
  small_ok(home.replace("shown <= 1 ? 72",
      "shown <= 1 ? 30", 1)),
  small_ok(home.replace(
      "family == .systemSmall ? 13 : 15",
      "family == .systemSmall ? 14 : 15", 1)),
  instant_ok(chan,
      wx.replace("publishWeather()", "x()"),
      app),
  temp_font_ok(home.replace(
      "weight: .regular",
      "weight: .semibold", 1)),
  sync_ok(chan, attr.replace(
      "CFPreferencesAppSynchronize", "x"), load),
  sync_ok(chan.replace(
      "queued.contains", "x.contains"), attr, load),
  sync_ok(chan, attr, load.replace(
      "drainTodoCommands(", "x(")),
  wx_head_ok(home.replace(
      "Text(headerText)",
      "Text(content.heading)", 1), layout, panel),
  wx_head_ok(home, layout, panel.replace(
      "place || lt(", "lt(", 1)),
  guide_todo_ok(chan.replace(
      'memo.id != "guide"', "true", 1), lib),
  small_icon_ok(home.replace(
      "if showHeaderIcon {", "if true {", 1)),
  small_icon_ok(home.replace(
      'if spec.tint == "mono" { return .primary }',
      "", 1)),
  pencil_circle_ok(home.replace(
      "contentShape(Circle())", "", 1)),
  pencil_circle_ok(home.replace(
      "20 * scale", "26 * scale", 1)),
  pencil_circle_ok(home.replace(
      "PencilPaperGlyph()",
      'Image(systemName: "plus")', 1)),
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok
      else "")
PYEOF
)
[ -z "$ord519" ] && ok "CC519 精细度/动态图标/指南更正在位" \
  || bad "CC519 缺项：$ord519"
