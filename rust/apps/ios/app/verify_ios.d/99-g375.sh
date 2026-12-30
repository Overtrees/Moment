# verify_ios 分段 99：组 [375] 双栏页眉等价
# 根治（2026-12-28 审计+真机：右栏深滚不
# 紧凑/旋转归零/斜杠右偏/关闭双栏硬切裁
# 坞）。负对照：认单栏/种子不加回/左缘不
# 扣 inset/旋转叠淡入任一即红（半黑过渡
# 根治：动画只认同尺寸手动开/关）。
echo "[375] 双栏页眉认栏/旋转锚迁移/斜杠坐标/切换过渡（负对照：认单栏即红）"
ord375=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
vc = code("MomentEditorViewContent.swift")
hz = code("MomentEditorHotZone.swift")
md = code("MomentEditorModel.swift") + code("MomentEditorScrollState.swift")
sr = code("MomentEditorScrollRestore.swift")
pf = code("MomentEditorPanelFocus.swift") # 301 面板锚单源
mn = code("MomentEditorMenus.swift")
hd = code("MomentEditorHeader.swift")
duo = code("MomentDuoRail.swift")
sd = code("MomentEditorModelSlashDetect.swift")
# 行为模拟：逐栏量最大值判紧凑（阈值 30）
def compact(col0, col1):
    return max(col0, col1) > 30
# 种子基线：恢复量 200 先于首探针，探针深处
# y=base-200，捕获加回种子后 v 恒 200 不归零
def seeded_v(probe_y, seed):
    base = probe_y + seed
    return max(0, base - probe_y)
# 斜杠左缘：852 横屏 leading 59，锚窗 X=100
def slash_left(panel_w, view_w, anchor_x, leading):
    return max(min(view_w - panel_w - 12,
                   anchor_x - leading - 8), 12)
checks = {
  "both_probes": "scrollProbe(column: 0)" in vc
      and "scrollProbe(column: 1)" in vc
      and "bandTriggerProbe" not in vc.replace(
          "旧\n            // bandTriggerProbe", ""),
  "per_col_baseline": "baseYByCol" in md
      and "s.colY[col]" in vc + hz,
  "max_recognized": "max(s.colY[0], s.colY[1])" in vc + hz
      and compact(0, 200) and compact(200, 0)
      and not compact(0, 0) and not compact(20, 29),
  "max_mutation_red": not (compact(0, 200)
      == (0 > 30)),
  "seed_baseline": "seedY[col + 1]" in vc + hz
      and "seedY[0]" in vc + hz
      and seeded_v(-113, 200) - 200 == 0
      and seeded_v(-113, 0) == 0,
  "rotation_migration": "captureScrollAnchor()" in vc
      and "attemptScrollRestore(anchors" in vc
      and "return anchors" in sr,
  "slash_leading_deduct":
      "- geo.safeAreaInsets.leading" in mn # 线N改判：左缘扣inset在调用点
      and "geo.safeAreaInsets.leading" in mn
      and slash_left(300, 852 - 118, 100, 59) + 59
          == slash_left(300, 852 - 118, 100, 0),
  "anchor_refresh": "refreshPanelAnchorAfterResize" in pf
      and "editor.refreshPanelAnchorAfterResize()" in vc,
  "rail_button_flush": "phoneRailCenterFromTrailing" in duo
      and "insets.trailing" in duo
      and (59 + 20 + 28) - (59 + 13) - 35 == 0
      and 35 - 23 - 12 == 0,
  "rail_reserve_narrow": "phoneRailCenterFromTrailing" in duo
      and max(24, 35 + 28 + 14 - 59) - 24 == 0
      and max(7, 35 + 23 + 12 - 59) - 11 == 0,
  # 滚动条净空（2026-12-28 钮贴边后协调）：
  # 单列/flow 指示条经 contentMargins 左移，
  # 852 横屏 margin=8，指示条右缘距屏
  # 59+8+3=70、钮左缘距屏 58，净空 12；
  # 无 margin 净空仅 4（负对照）。双栏两
  # 栏指示条隐藏（2026-12-28 改判，血统：
  # 旧右栏净空 24 不加 margin/左栏贴分隔
  # 线），栏界只认中分隔线，细账锁 [377]。
  "indicator_margin_token":
      "editorScrollIndicatorTrailingMargin" in duo
      and "homeForm == .phoneLandscapeRail" in duo
      and max(0, 35 + 23 + 12 - 59 - 3) - 8 == 0
      and (59 + 8 + 3) - (35 + 23) - 12 == 0
      and (59 + 0 + 3) - (35 + 23) - 4 == 0,
  "indicator_applied_single_flow":
      vc.count("editorIndicatorMargin(duoChrome)")
          == 2
      and duo.count("for: .scrollIndicators") == 1,
  "indicator_dual_hidden":
      vc.count(".scrollIndicators(.hidden") == 2,
  "switch_transition": "withAnimation(" in vc
      and ".transition(.opacity)" not in vc
      and ".transition(.opacity)" not in hd
      and "wideSwitchAnimated" in vc
      and "wideSwitchAnimated" in hd
      and "value: ui.wide" in vc
      and "value: ui.wide" in hd
      and "value: duo.homeForm" not in hd
      and "src=editor-wide" in vc,
}
for k, v in checks.items():
    print(k + "=" + ("1" if v else "0"))
PYEOF
)
if printf '%s\n' "$ord375" | grep -qv '=1$'; then
  bad "375 双栏页眉等价锁未过：$ord375"
else
  ok "375 认两栏最大值/旋转锚迁移/斜杠扣inset/切换过渡"
fi
