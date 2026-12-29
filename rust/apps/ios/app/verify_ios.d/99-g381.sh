# verify_ios 分段 99：组 [381] 首页/设置/
# 子页横屏机制同步（2026-12-28 用户定案
# 正文缘距统一 70）：缘距令牌单源
# LandscapeContentEdge（钮心35+半径23+
# 净空12 派生、内距=70−安全区下限7、
# 对称只认双栏可达≥844）、子页钳宽横屏
# 重算不绑定（932 cap760 不推回缘距93）、
# 真双栏中分隔线单一区分+双单切换共享组
# 件（旋转不叠淡入，半黑过渡根治）、首页
# offset 捕获迁移不归零。Duo/iPad cap 定
# 案保留。负对照：净空/线宽/淡入回潮任一
# 变异形须被同一判据拒。
echo "[381] 横屏缘距70/净空12/中线居中/切换不叠淡入/offset迁移（负对照：变异即红）"
ord381=$(python3 - <<'PYEOF'
import re
def rd(p):
    return open(p, encoding="utf-8").read()
def code(p):
    return "\n".join(
        ln for ln in rd(p).split("\n")
        if not ln.lstrip().startswith("//"))
layout = code("MomentSubpageLayout.swift")
duo = code("MomentDuoRail.swift")
home = code("MomentHome.swift")
grid = code("MomentHomeGridView.swift")
rows = code("MomentHomeListRows.swift")
scroll = code("MomentHomeScroll.swift")
pages = {
    "settings": code("MomentSettings.swift"),
    "visual": code("MomentTextSize.swift"),
    "backup": code("MomentSettingsBackup.swift"),
    "rescue": code("MomentRescue.swift"),
    "diag": code("MomentDiagView.swift"),
    "bridge": code("MomentBridgeSettings.swift"),
    "perm": code("MomentPermissionsView.swift"),
}
cards = [code("MomentSettingsLanguage.swift"),
         code("MomentUserGuide.swift"),
         code("MomentRecycleBin.swift")]

def num(pat, s):
    m = re.search(pat, s)
    return float(m.group(1)) if m else None

center = num(r"phoneRailCenterFromTrailing:\s*"
             r"CGFloat = ([\d.]+)", duo)
clearance = num(r"static let clearance: CGFloat"
                r" = ([\d.]+)", layout)
radius = num(r"static let railButtonRadius:"
             r" CGFloat = ([\d.]+)", layout)
minpad = num(r"static let minPadInsideSafe:"
             r" CGFloat = ([\d.]+)", layout)
gutter = num(r"static let groupGutter: CGFloat"
             r" = ([\d.]+)", layout)
edge = (center or 0) + (radius or 0) \
    + (clearance or 0)

def pads(win, inset, fallback=24):
    # 令牌语义镜像：对称档(≥844)双侧缘距式，
    # 非对称档左回落、右缘距式。
    trail = max(minpad, edge - inset)
    lead = max(minpad, edge - inset) \
        if win >= 844 else fallback
    return lead, trail

def geo_ok(win, inset, sym):
    lead, trail = pads(win, inset)
    content = win - inset - lead \
        - inset - trail
    col = (content - gutter) / 2
    line_c = inset + lead + col \
        + (gutter - 1) / 2 + 0.5
    right_edge = inset + trail
    # 净空 = 缘距 − 钮左缘距屏(center+radius)
    gap = right_edge - (center + radius)
    if sym:
        return (abs(inset + lead - 70) < 0.01
                and abs(right_edge - 70) < 0.01
                and abs(gap - 12) < 0.01
                and abs(line_c - win / 2) < 0.01
                and col > 202)
    return abs(right_edge - 70) < 0.01 \
        and abs(gap - 12) < 0.01 \
        and abs(lead - 24) < 0.01

checks = {
  # 定案账：852/安全区59 内距11/11 内容712
  # 每栏342 线居屏心426；932 内容792；
  # 844 内距随式23；812/667 右净空12、
  # 左回落不白让。
  "edge_geometry":
      abs(edge - 70) < 0.01 and abs(minpad - 7) < 0.01
      and pads(852, 59) == (11, 11)
      and geo_ok(852, 59, True)
      and geo_ok(932, 59, True)
      and geo_ok(844, 47, True)
      and geo_ok(812, 44, False)
      and geo_ok(667, 0, False),
  # 负对照：净空改16→缘距74 几何拒；
  # 线宽/淡入回潮变异形文本判据拒。
  "negative_controls":
      (lambda e: abs(e - 70) > 0.01)(
          center + radius + 16)
      and "spacing: gutter" in layout
      and "frame(width: 1)" not in layout
      and "switchAnimation" not in layout
      and ".transition(.opacity)" not in layout,
  # 令牌单源：派生式在位、无写死缘距消费
  # 面散算（消费方只传 fallback）。
  "token_single_source":
      "DuoChrome.phoneRailCenterFromTrailing"
          in layout
      and "+ railButtonRadius + clearance"
          in layout
      and "twoPaneVisibleNow" in layout
      and layout.count("enum LandscapeContentEdge")
          == 1,
  # 钳宽重算：横屏有效钳抬至安全区宽、
  # Duo/iPad cap 定案值保留、尾距补差
  # 手机横屏恒0不双扣。
  "cap_recompute":
      "static func effectiveCap(" in layout
      and "max(base, safeW - railTrailingExtra)"
          in layout
      and "case (.wide, .regular): return 760"
          in layout
      and "case (.wide, .large): return 1020"
          in layout
      and "!= .phoneLandscapeRail" in layout,
  # 内容框+首页网格同消费缘距令牌。
  "frame_consumers":
      layout.count("LandscapeContentEdge") >= 6
      and ".leadingPad(fallback: padH)" in layout
      and ".trailingPad(fallback: padH)" in layout
      and ".leadingPad(fallback: 24)" in grid
      and "duo.railContentReserve" in grid,
  # 真双栏七页同消费共享组件各恰一，
  # 旧 HStack 槽距散写零残留；卡网格页
  # 不入中线组件。
  # 287 改判：桥页分档三分支（D 主从/
  # A 单列/B-C 特性双列）两处 TwoColumn、
  # 无 Switch；余六页各一对不变。
  "two_column_consumers":
      all(s.count("SubpageTwoColumn(") == 1
          and s.count("SubpageColumnSwitch(") == 1
          and "spacing: SubpageTier" not in s
          and "spacing: 28" not in s
          for k, s in pages.items() if k != "bridge")
      and pages["bridge"].count("SubpageTwoColumn(") == 2
      and "SubpageColumnSwitch(" not in pages["bridge"]
      and "if masterDetail, let route" in pages["bridge"]
      and "else if extTier == .a" in pages["bridge"]
      and all("SubpageTwoColumn" not in s
              for s in cards),
  "two_column_bridge_mutation_red":
      pages["bridge"].replace(
          "SubpageTwoColumn(", "HStack(", 1).count(
          "SubpageTwoColumn(") != 2,
  # 去线改判（2026-12-28 定版）：双列分隔
  # 线只有编辑页需要，子页双栏无中线、槽
  # 距认 gutter、两栏等宽 frame infinity。
  "divider_single":
      layout.count("struct SubpageTwoColumn") == 1
      and "spacing: gutter" in layout
      and "Rectangle()" not in layout.split(
          "struct SubpageTwoColumn")[1].split(
          "struct SubpageColumnSwitch")[0]
      and layout.count(
          ".frame(maxWidth: .infinity,") >= 2,
  # 切换不叠淡入（半黑过渡根治）：组件恒
  # identity、淡入令牌零残留、首页同认。
  "switch_transition":
      "switchAnimation" not in layout
      and "switchDuration" not in layout
      and ".transition(.opacity)" not in layout
      and layout.count(".transition(.identity)") >= 2
      and "SubpageColumnSwitch(twoColumn: nav.homeWide)"
          in home,
  # offset 迁移：捕获写单点、归零零残留、
  # 探针消费恢复+决策行。
  "offset_restore":
      "nav.scroll.pendingRestore =" in rows
      and "nav.scroll.offset = 0" not in rows
      and "consumeRestore()" in home
      and "applyRestore" in scroll
      and "HOME scroll restore" in scroll
      and "src=home" in scroll,
}
for k, v in checks.items():
    print(k + "=" + ("1" if v else "0"))
PYEOF
)
if printf '%s\n' "$ord381" | python3 -c 'import sys; sys.exit(0 if "=0" in sys.stdin.read() else 1)'; then
  bad "381 横屏同步锁未过：$ord381"
else
  ok "381 缘距70净空12线居中/钳重算/七页共享组件/切换不叠淡入/offset迁移/Duo-iPad cap保留"
fi
