# verify_ios 分段 64：组 [329]（编辑页横屏
# 控件入右竖栏方案 A 锁）。负对照：判定回
# duoRail 独判、竖屏几何漂移、横屏竖栏缺
# 位、正文右预留缺失、胶囊恒扣 124、面板
# 锚写死 59/16、无障碍顺序分叉即红。
echo "[329] 编辑页横屏竖栏/正文预留/胶囊扣减/面板锚随钮（负对照：duoRail独判、写死锚、竖屏漂移即红）"
ord329=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
header = strip("MomentEditorHeader.swift")
duo = strip("MomentDuoRail.swift")
content = strip("MomentEditorViewContent.swift")
panels = strip("MomentEditorViewPanels.swift")
export = strip("MomentExportPanel.swift")
checks = {
  # 判定同单点：homeForm != .inline 入竖栏，
  # duoRail 独判退役
  "form_single_point":
      "duo.homeForm != .inline" in header
      and "duo.homeForm == .duoRail" not in header,
  # 竖栏几何认令牌：顶距/钮距/列宽/右距/
  # offset 全走 DuoChrome 单点（顶20/钮距
  # 14/钮心48 由令牌承载）
  "rail_tokens":
      all(n in header for n in (
          "duo.railTopPad", "DuoChrome.railSpacing",
          "duo.railColumnWidth",
          "duo.railTrailingPad", "duo.railOffsetX"))
      and "landscapeRailTopPad: CGFloat = 20" in duo
      and "railSpacing: CGFloat = 14" in duo
      and "railCenterFromTrailing: CGFloat = 48"
          in duo,
  # 竖屏几何不变：inline 分支横距16/顶距
  # chromeTopPad/坞居中 Spacer 结构在位
  "portrait_unchanged":
      ".padding(.horizontal, 16)" in header
      and ".padding(.top, duo.chromeTopPad)"
          in header,
  # 正文右预留：三面（单列/独立/flow）同
  # 消费 editorContentTrailingPad，手机横
  # 屏认 railContentReserve、其余恒16
  "content_reserve":
      content.count(
          "duoChrome.editorContentTrailingPad")
          >= 3
      and "homeForm == .phoneLandscapeRail" in duo
      and "editorContentPad(insets.trailing)" in duo
      and "max(7, Self.phoneRailCenterFromTrailing" in duo,
  # 胶囊宽按形态扣减：竖栏扣左16+右预留，
  # inline 扣124×缩放
  "capsule_deduct":
      "16 + duo.railContentReserve" in header
      and "124 * duo.chromeScale" in header,
  # 面板锚认 moreBtnFrame 实测帧：顶=钮底
  # +6、右缘齐钮、帧缺失回落59/16；菜单
  # 与导出同消费，写死59退役
  # 改判（横屏菜单多移根治）：锚认编辑
  # ZStack 本地帧 moreBtnLocalFrame，定义
  # 单点在 Panels、菜单与导出同消费。
  "panel_anchor":
      "ui.moreBtnLocalFrame" in panels
      and "f.maxY" in panels
      and "menuPanelTopPad" in panels
      and "menuPanelTrailingPad" in panels
      and "menuPanelTopPad" in export
      and "menuPanelTrailingPad" in export
      and ".padding(.top, 59)" not in panels
      and ".padding(.top, 59)" not in export,
  # 无障碍顺序显式排序：返回3>坞2>更多1
  "a11y_order":
      "accessibilitySortPriority(3)" in header
      and "accessibilitySortPriority(2)" in header
      and "accessibilitySortPriority(1)" in header,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord329" ] && ok "CC329 编辑页横屏竖栏在位" \
  || bad "CC329 缺项：$ord329"
