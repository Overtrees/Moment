# verify_ios 分段 129：组 [411] 扩展分档
# 整替（2026-12-29 用户裁定）：谓词认容器
# W/H 单源 A/B/C/D，B/C 特性双列子页 push、
# D 条件左主右子、弹窗认 sheet 容器、route
# 单源跨档迁移。负对照：wideSub 回潮、B/C
# 主从、诊断/弹窗直读整窗 tier 任一即红。
echo "[411] 扩展分档A/B/C/D+route迁移（负对照：wideSub/整窗谓词回潮即红）"
ord411=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
lay = code("MomentSubpageLayout.swift")
bs = code("MomentBridgeSettings.swift")
pl = code("MomentBridgePluginSettings.swift")
dt = code("MomentBridgePluginDetail.swift")
adv = code("MomentBridgeAdvanced.swift")
diag = code("MomentDiagView.swift")
scope = code("MomentBridgeScopeEditor.swift")
tsv = open("../../../../scripts/sim_scenes.tsv").read()

def tier(w, h):
    # 行为镜像：阈值由令牌派生 432/892。
    if w < 432: return "A"
    if w >= 892: return "D"
    if 0 < h <= 560: return "B"
    return "C"

def wide_sub_ok(src):
    return "wideSub" not in src

def whole_window_ok(src):
    return all(x not in src for x in (
        "diagTwoColumn", "bridgeTwoColumn",
        "SheetDualColumn<EmptyView"))

checks = {
  # 谓词单源：阈值派生不写死、分支序
  # A→D→B→C、主从仅 D、特性双列非 A。
  "tier_predicate":
      "enum ExtensionTier" in lay
      and "2 * SubpageTier.minColumnWidth" in lay
      and "2 * featureMinWidth" in lay
      and "landscapeMaxHeight: CGFloat = 560" in lay
      and lay.index("containerW < Self.featureMinWidth")
          < lay.index(">= Self.masterDetailMinWidth")
          < lay.index("<= Self.landscapeMaxHeight")
      and "var masterDetail: Bool { self == .d }" in lay
      and "var featureTwoColumn: Bool { self != .a }" in lay,
  "tier_behavior":
      tier(393, 852) == "A" and tier(712, 393) == "B"
      and tier(550, 900) == "C" and tier(712, 1180) == "C"
      and tier(964, 834) == "D" and tier(431, 400) == "A"
      and tier(432, 560) == "B" and tier(891, 900) == "C"
      and tier(892, 900) == "D",
  # route 单源迁移：D 目的地 nil 且 pop 回
  # 写不清 route，A/B/C 认 route push；
  # selected/chevron 仅主从态，锤子不寄居
  # 主眉（主 ChromeView 无 trailing）。
  "route_single_source":
      wide_sub_ok(bs)
      and "get: { extTier.masterDetail" in bs
      and "set: { if !extTier.masterDetail {" in bs
      and bs.count("selected: masterDetail")
          == bs.count("openSub(.")
      and bs.count("chevron: !masterDetail")
          == bs.count("openSub(.")
      and "embeddedMenu: embedded" in bs
      and "trailing: sub == .plugins" in bs,
  "wide_sub_mutation_red":
      not wide_sub_ok(bs + "nav.wideSub = .plugins"),
  # 主页归栏：左 hero+安全、右权限+入口、
  # 未配对空态常驻（scopes_none+四格未授）。
  "home_columns":
      bs.index("private var leftGroup")
          < bs.index("private func rightGroup")
      and "heroCard" in bs[bs.index("leftGroup"):
          bs.index("rightGroup")]
      and "securityCard" in bs[bs.index("leftGroup"):
          bs.index("rightGroup")]
      and "permissionGrid" in bs[bs.index("rightGroup"):
          bs.index("controlGroup")]
      and "bridge.scopes_none" in bs
      and "resident: true" in bs
      and "resident: false" in bs,
  # 插件：筛选置顶、双列裸网格、开发者
  # 左模式右工具（其他安装入工具栏）。
  "plugin_columns":
      pl.index("storeFilterCard")
          < pl.index("indexSection")
      and "if dualColumn {" in pl
      and "developerModeCard" in pl
      and "developerToolsCard" in pl
      and pl.index("developerToolsCard")
          < pl.index("otherInstallGroup",
                       pl.index("developerToolsCard"))
      and "ExtensionTier(containerW: containerW" in pl,
  # 详情弹窗认 sheet 容器、动作底栏认
  # safeAreaInset 悬浮（421 改判：布局列
  # 占位+实底硬裁卡面平角退役，认系统滚
  # 动边缘）；权限调整 2x2+置底不
  # 劈栏；调用单列。
  "sheet_container":
      # 汇合改判（2026-12-30）：主从对比增
      # leftWidthForContainer 后调用多行化，
      # 判据认构造+containerTier 两锚不锁排版。
      "SheetDualColumn(" in dt
      and "containerTier: true" in dt
      and "GeometryReader { geo in" in lay
      and "containerTier: Bool = false" in lay
      and ".safeAreaInset(edge: .bottom)" in dt
      and "T.bg.opacity(0.92)" not in dt
      and "part: .bar" in dt and "part: .scroll" in dt
      and "LazyVGrid" in scope
      and "safeAreaInset(edge: .bottom)" in scope
      and "SheetDualColumn" not in scope
      and "SheetDualColumn" not in adv,
  # 后台左状态自动化通知右记录；诊断归栏
  # 不变、整页+右栏同体、谓词认容器。
  "status_diag_columns":
      "ExtensionTier(containerW: containerW" in adv
      and adv.index("statusGroup")
          < adv.index("recordsGroup")
      and "embedded: Bool = false" in diag
      and "diagDual" in diag
      and "settingsGroup" in diag
      and "historyGroup" in diag,
  # 诊断/弹窗禁直读整窗 tier（负对照）。
  "no_whole_window_tier":
      whole_window_ok(diag) and whole_window_ok(scope)
      and whole_window_ok(adv) and whole_window_ok(dt),
  "whole_window_mutation_red":
      not whole_window_ok(diag + "tier.diagTwoColumn")
      and not whole_window_ok(
          scope + "SheetDualColumn<EmptyView, EmptyView>.dual"),
  # matrix 景落点：扩展面入 matrix surfaces
  # + 插件/诊断截图景行在册。
  "matrix_scenes":
      all(x in tsv for x in (
          "subpage-bridge-plugins",
          "subpage-bridge-diag"))
      and tsv.count("MomentBridgeSettings") >= 4
      and "matrix-ipad" in tsv,
  "size": all(
      len(open(f).read().split("\n")) <= 1001
      for f in ("MomentBridgeSettings.swift",
                "MomentBridgePluginSettings.swift",
                "MomentBridgePluginDetail.swift",
                "MomentDiagView.swift",
                "MomentSubpageLayout.swift")),
}
bad = [k for k, v in checks.items() if not v]
print("CC411 FAIL " + ",".join(bad) if bad
      else "CC411 OK")
PYEOF
)
if [ "$ord411" = "CC411 OK" ]; then
  ok "CC411 扩展分档整替在位"
else
  bad "CC411 缺项：$ord411"
fi
