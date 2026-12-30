# verify_ios 分段 73：组 [338]（合入顺延，原 I 线 70/335 与 F 线冲突）（卡片行
# chevron 小圆包裹，272 批用户 22:57/22:58
# 裁定）。负对照：裸 chevron 字形/文本 ›/
# 自绘折线回潮、圆径或光学偏移令牌漂移、
# 消费方漏迁回散写、槽宽改动伤行高左缘，
# 任一即红。非卡片行 chevron 白名单：
# 查找上下钮（EditorViewPanels chevronDown）、
# MD callout 折叠（MdBlockViews chevronDown；
# 2026-12-30 波0 单宿主面栅格同面 folding
# chevron 入白名单，SingleHostFace 栅格绘
# 同字形同账、非卡片行）、
# 页头返回 chevronLeft 与斜杠代码字形不在面内。
echo "[338] 卡片行chevron小圆包裹（负对照：裸字形/文本形/折线回潮、令牌漂移、消费方漏迁即红）"
ord338=$(python3 - <<'PYEOF'
import glob
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
icons = code("MomentIcons.swift")
tokens = code("MomentTokens.swift")
allswift = {p: code(p) for p in glob.glob("Moment*.swift")}
joined = "\n".join(allswift.values())
# 消费方普查：文件 -> RowChevron 调用下限
# （SetRow 本体 1 覆盖全部 SetRow 行）。
consumers = {
  "MomentSettingsAdvanced.swift": 1,
  "MomentUserGuide.swift": 3,
  # 改判（351）：未授组退役，权限页
  # RowChevron 消费 3→2。
  "MomentPermissionsView.swift": 2,
  # 改判（2026-12-28）：插件设置行迁详情/
  # 配置骨架，消费认 ConfigForm 分组行。
  "MomentBridgePluginConfigForm.swift": 1,
  "MomentBridgePluginStoreFilter.swift": 1,
  "MomentBridgeAdvanced.swift": 1,
  "MomentBridgeExtUX.swift": 1,
  "MomentDiagView.swift": 1,
  "MomentTextSize.swift": 1,
  "MomentEditorViewPanels.swift": 1,
  "MomentExportPanel.swift": 1,
}
checks = {
  "token": all(k in icons for k in (
      "case row, glyph, chevron, plugin",
      "chevronCircleDiameter: CGFloat = 24",
      "chevronOpticalOffsetX: CGFloat = -0.4",
      "case .row, .glyph, .chevron: return 28",
      "struct RowChevron: View",
      "Circle().fill(T.chevronCircleBg)",
      "T.textSecondary",
      "opticalOffsetX(scale: s)",
      ".degrees(expanded ? 90 : 0)"))
      and "chevronCircleBg" in tokens,
  "consumers": all(
      allswift.get(f, "").count("RowChevron(") >= n
      or allswift.get(f, "").count("RowChevron()") >= n
      for f, n in consumers.items()),
  "no_bare": "chevronGlyph" not in joined
      and "PermGuideGlyph" not in joined
      and '"›"' not in joined
      and all(
          "Icons.chevronRight" not in src
          for f, src in allswift.items()
          if f != "MomentIcons.swift")
      and all(
          "Icons.chevronDown" not in src
          for f, src in allswift.items()
          # 查找上下钮随 FindBar 拆分迁出
          # Panels，白名单随迁（同面同钮）。
          if f not in ("MomentEditorViewPanels.swift",
                       "MomentEditorFindBar.swift",
                       "MomentMdBlockViews.swift",
                       # 波0 单宿主 callout 面栅格
                       # 同面 folding chevron。
                       "MomentSingleHostFace.swift")),
  "expanded_single": all(k in joined for k in (
      "RowChevron(expanded: ui.showQueueDetail)",
      # showOtherInstall 折叠随三专属页退役。
      # showUnused 展开行随未授组退役（351）。
      "RowChevron(expanded: ui.categoryOpen)",
      "RowChevron(expanded: model.expanded)")),
  # 可读性（2026-12-28 菜单压图卡）：圆底/
  # 字形升档、菜单副文认玻璃标签；弹窗不染
  # （用户裁定回退染白：中性浮层裸系统玻璃、
  # 回退罩层恢复 0.60/0.543，tint 染层回潮
  # 即红，负对照）。
  "readable": all(k in tokens for k in (
      "dynA(0x000000, 0.12, 0xFFFFFF, 0.16)",
      "dyn(0x48494F, 0xD1D1D6)",
      "dynA(0xFFFFFF, 0.60, 0x1C1C1E, 0.543)"))
      and "if let tint { g = g.tint(tint) }" in
          allswift.get("MomentGlass.swift", "")
      and "tint ?? T.glassOverlayTint" not in
          allswift.get("MomentGlass.swift", "")
      and "T.glassLabel" in allswift.get(
          "MomentEditorViewPanels.swift", "")
      and "0xAEAEB2" not in tokens,
  # 标题胶囊铬面档（2026-12-28 真机纯白实心）：
  # CompactTitle 认 glassControl 系统玻璃、
  # Web .page-title.compact 认 control 令牌；
  # 回潮浮层 overlay 档即红。
  "title_chrome": (
      ".glassControl(radius: Radius.panelS)" in
          allswift.get("MomentSubpageLayout.swift", "")
      and ".overlayCard" not in
          allswift.get("MomentSubpageLayout.swift", "")
              .split("struct CompactTitle")[1]
              .split("\n}\n")[0]
      and "background: var(--glass-control-bg)" in
          open("../../web/styles/base.css").read()
              .split(".page-title.compact {")[1]
              .split("}")[0]
      and "--glass-overlay" not in
          open("../../web/styles/base.css").read()
              .split(".page-title.compact {")[1]
              .split("}")[0]),
  "line_cap": all(
      len(open(f).read().split("\n")) - 1 <= 1000
      for f in consumers),
}
bad = [k for k, v in checks.items() if not v]
print("CC338 FAIL " + ",".join(bad) if bad
      else "CC338 OK")
PYEOF
)
if [ "$ord338" = "CC338 OK" ]; then
  ok "CC338 卡片行chevron小圆包裹单源（圆径24弱底/次级色/光学偏移/槽28不变/裸形零残留）"
else
  bad "CC338 卡片行chevron小圆包裹漂移：$ord338"
fi
