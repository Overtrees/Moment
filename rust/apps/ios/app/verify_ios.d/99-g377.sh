# verify_ios 分段 99：组 [377] iOS 栏几何
# 定版（2026-12-28）：正文内距 16→11 对称
# 右扩、双栏指示条隐藏、栏界只认中分隔
# 线、852 flow 单列口径、列表内距 28 登
# 记。负对照：内距回 16/单侧扩/指示条露
# 出/认单栏滚动/flow 入双栏任一即红。
echo "[377] 栏几何内距11对称/双栏指示条隐藏/线居中（负对照：单侧扩即红）"
ord377=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
vc = code("MomentEditorViewContent.swift")
hz = code("MomentEditorHotZone.swift")
duo = code("MomentDuoRail.swift")
men = code("MomentEditorMenus.swift")
runmap = code("MomentEditorRunMap.swift")
restore377 = code("MomentEditorScrollRestore.swift")
# independent 段（双栏面）与 flow 段切分
i = vc.find("if editor.twoPaneIndependent {")
j = vc.find("} else {", i)
ind = vc[i:j]
flow = vc[j:vc.find("var twoPaneRow", j)]
# ── 852 横屏量测账 ──────────────────────
# 安全区左右各 59、钮心距缘 35、钮半径
# 23、钮左缘距屏 58。内距同式 max(7,
# 35+23+12-59)=11，缘距屏 59+11=70，正文
# 与钮净空 70-58=12。
def pad(inset):
    return max(7, 35 + 23 + 12 - inset)
lead = trail = pad(59)
edge = 59 + lead
clearance = edge - (35 + 23)
single_w = 852 - 2 * edge
old_single_w = 852 - 2 * (59 + 16)
# 双栏：内容宽 712、线 1、栏视口等宽，
# 栏内 half=(gap-1)/2、gap=clamp(28,
# 734*0.032,52)=28，栏内容宽 355.5-13.5。
gap = min(52, max(28, 734 * 0.032))
half = (gap - 1) / 2
col_view = (single_w - 1) / 2
col_content = col_view - half
old_col_content = ((old_single_w - 1) / 2) - half
divider_x = edge + col_view + 0.5
# 负对照几何：旧内距 16 净空 17 不达 12；
# 只扩右（左 16/右 11）线偏屏心 2.5。
old_clearance = (59 + 16) - (35 + 23)
asym_divider = (59 + 16) + ((852 - 75 - 70 - 1) / 2) + 0.5
# ── 模式可达谓词（iOS 侧登记，供 Web 统
# 一）：syncWide baseWide=(安全区宽>=768
# 且高>=600)或宽>=1100；手机横屏支须
# twoPaneVisible 且 independent。852 安
# 全区 734x393：baseWide 假、开关可见
# 真，flow（independent 假）恒单列、只
# independent 入双栏；大屏 1180x820
# baseWide 真，flow 双栏可达。
def wide(safe_w, safe_h, visible, independent):
    base = (safe_w >= 768 and safe_h >= 600) \
        or safe_w >= 1100
    return base or (visible and independent)
# ── 列表内距登记（iOS 为准）：标记带 20
# （callout 缩放）+ 间距 8 = 文起点 28，
# Web 统一认此值；嵌套缩进 19/22 是另账
# 不混（RunRow indentBullet/Ordered）。
list_start = 20 + 8
checks = {
  "pad_token_single_source":
      "editorContentPad(insets.leading)" in duo
      and "editorContentPad(insets.trailing)" in duo
      and "max(7, Self.phoneRailCenterFromTrailing" in duo
      and "+ 23 + 12 - inset) : 16" in duo
      # 287 改判：面板锚消费入列，左右令牌
      # 消费恒等配对（单侧增删即红），不锁绝对数。
      and vc.count("duoChrome.editorContentLeadingPad")
          == vc.count("duoChrome.editorContentTrailingPad")
      and vc.count("duoChrome.editorContentLeadingPad") >= 3
      and ".padding(.leading, 16)" not in vc,
  "edge_70_clearance_12":
      lead - 11 == 0 and trail - 11 == 0 and edge - 70 == 0
      and clearance - 12 == 0
      and old_clearance - 17 == 0 and old_clearance - 12 != 0,
  "single_expand_10":
      single_w - 712 == 0
      and single_w - old_single_w - 10 == 0,
  "dual_each_expand_5":
      col_content - 342 == 0
      and col_content - old_col_content - 5 == 0,
  "divider_screen_center":
      abs(divider_x - 852 / 2) <= 1
      and abs(asym_divider - 852 / 2) > 1,
  "panel_anchor_lead_token":
      "duoChrome" in vc
      and ".editorContentLeadingPad" in vc
      and ".editorContentTrailingPad) / 2" in vc
      and "contentW - 16" not in men,
  # 双栏指示条隐藏：两栏各一 hidden，单
  # 列/flow 不隐藏（margin 净空面保留 2
  # 处）；删一处即红（负对照计数）。
  "dual_indicators_hidden":
      ind.count(".scrollIndicators(.hidden, axes: .vertical)") == 2
      and flow.count(".scrollIndicators(.hidden") == 0
      and vc.count("editorIndicatorMargin(duoChrome)") == 2
      and ind.replace(
          ".scrollIndicators(.hidden, axes: .vertical)",
          "", 1).count(".scrollIndicators(.hidden") == 1,
  # 栏界只认中分隔线：independent 段恰一
  # 条 1pt 分隔线、无栏边框叠加。
  "divider_only_boundary":
      ind.count(".frame(width: 1)") == 1
      and "Rectangle().fill(T.borderSoft)" in ind
      and ".border(" not in ind,
  # 滚动独立：两栏各一滚动面/探针/
  # 坐标系回报，逐栏基线分账（colY 双槽）。
  # 波0 改判：滚动面认 ProtoScrollSurface
  # 小容器（内含 ScrollView、开关关裸形
  # 现行），旧直挂 ScrollView 计数退役。
  "dual_scroll_independent":
      ind.count("ProtoScrollSurface(") == 2
      and "ScrollView {" in restore377
      and "scrollProbe(column: 0)" in ind
      and "scrollProbe(column: 1)" in ind
      # 287 改判（286 整替）：逐栏注册认
      # EditorScrollSurfaceProbe 分面，旧
      # scrollWinByKey 窗位账负对照零残留。
      and 'surface: "col0"' in ind
      and 'surface: "col1"' in ind
      and "scrollWinByKey" not in vc
      and "s.colY[col]" in vc + hz
      and "max(s.colY[0], s.colY[1])" in vc + hz,
  "mode_reachable_852_flow_single":
      "&& editor.twoPaneIndependent)" in vc
      and "duoChrome.twoPaneVisibleNow(size)" in vc
      and not wide(734, 393, True, False)
      and wide(734, 393, True, True)
      and wide(1180, 820, True, False)
      and not wide(734, 393, False, True),
  "list_indent_28_registered":
      list_start - 28 == 0
      and "20, style: .callout) + 8" in runmap
      and "ps.headIndent = start" in runmap,
}
for k, v in checks.items():
    print(k + "=" + ("1" if v else "0"))
PYEOF
)
if printf '%s\n' "$ord377" | grep -qv '=1$'; then
  bad "377 栏几何锁未过：$ord377"
else
  ok "377 内距11对称缘70净空12/双栏每栏+5线居中/指示条隐藏/852flow单列/列表28"
fi
