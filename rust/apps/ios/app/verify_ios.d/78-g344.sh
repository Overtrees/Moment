# verify_ios 分段 78：组 [344]（扩展融合
# iOS，2026-12-27 用户裁定）。负对照：设置
# 高级页/旧路由回潮、五组乱序、双栏开关入
# 设置、应用权限与 AI 四层混面、2×2 格退
# 行、正式符号散用 SF、诊断双入口/双引擎/
# 筛选缺档、通知授权回扩展面、推送不标来
# 源、灵动岛授权偏好混面、五语缺键即红。
echo "[344] 扩展融合分面（负对照：高级页回潮/权限混面/诊断双入口/通知混面即红）"
ord344=$(python3 - <<'PYEOF'
import glob, json, re
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
root = code("MomentSettings.swift")
shared = code("MomentSettingsAdvanced.swift")
bridge = code("MomentBridgeSettings.swift")
extux = code("MomentBridgeExtUX.swift")
status = code("MomentBridgeAdvanced.swift")
diag = code("MomentDiagView.swift")
icons = code("MomentIcons.swift")
live = code("MomentLiveOps.swift")
permv = code("MomentPermissionsView.swift")
guide = code("MomentUserGuide.swift")
duo = code("MomentDuoRail.swift")
edmodel = code("MomentEditorModelDragExport.swift")
edpanels = code("MomentEditorViewPanels.swift")
edcontent = code("MomentEditorViewContent.swift")
allswift = "\n".join(code(p) for p in
                     glob.glob("Moment*.swift"))
packs = {c: json.load(open(
    "../../web/lang/%s.json" % c))
    for c in ("zh-CN", "zh-TW", "en-US",
              "ja-JP", "ko-KR")}
new_keys = ("settings.general", "settings.other",
    "perm.app_title", "perm.app_sub",
    "diag.entry_sub", "diag.filter_app",
    "diag.filter_ext", "diag.today_summary",
    "diag.today_breakdown",
    "guide.weather_title", "guide.weather_body",
    "guide.go_weather", "notify.source_ext",
    "notify.source_app")
checks = {
  # 五组序 + 通用三行序 + 无双栏开关
  "five_groups": (
      [root.rfind(x) for x in (
          "generalSection", "extensionsSection",
          "dataSection", "permissionsSection",
          "otherSection")]
      == sorted(root.rfind(x) for x in (
          "generalSection", "extensionsSection",
          "dataSection", "permissionsSection",
          "otherSection"))
      and root.rfind('"settings.language"')
          < root.rfind('"settings.weather"')
      and "toggleTwoPane" not in root
      and "twoPaneRow" not in root),
  # 旧高级页路由零残留（扩展运行状态除外）
  "no_settings_advanced": all(
      x not in allswift for x in (
          "struct AdvancedView",
          '"settings.advanced"',
          '"openAdvanced"',
          "advancedTwoColumn",
          "subpage-advanced")),
  # 入口单一：诊断行恰一、DiagView 构造恰一
  "diag_entry_single": (
      root.count("nav.open(.diag)") == 2
      and allswift.count("DiagView(library:") == 1
      and "DiagView(library:" in shared
      and "settings.diag" not in bridge
      and "settings.diag" not in status
      and "DiagView(" not in bridge
      and "DiagView(" not in status),
  # 权限分面：应用面在设置、AI 四层 2x2 在扩展
  "perm_split":
      "glyph: .shield" in root
      and "permissionGrid" in bridge
      and "LazyVGrid" in bridge
      and all(f"permCell(.{g}" in bridge
              for g in ("eye", "pencil",
                        "wrench", "cursor"))
      and "permCell" not in permv
      and "BridgeScopeEditorView" in bridge,
  # 正式符号整组单源、SF 盾/扳手/光标退役
  "perm_glyphs":
      "enum PermGlyph" in icons
      and "case shield, eye, pencil, wrench, cursor" in icons
      and "lineWidth: 2 * k" in icons
      and all(x not in allswift for x in (
          "Icons.shield",
          "Icons.wrenchAndScrewdriver",
          "Icons.cursorarrowClick2"))
      and all(f"glyph: .{g}" in extux
              for g in ("eye", "pencil",
                        "wrench", "cursor")),
  # 运行状态定名 + 通知偏好在扩展、授权不在
  "status_and_notify":
      '"bridge.adv_status"' in bridge
      and '"bridge.group_advanced"' not in bridge
      and "setNotifyEnabled" in status
      and "adv_auth" not in status
      and "notificationAuthStatus" not in status
      and "notifications" in permv,
  # 灵动岛：授权在应用权限页、偏好在运行状态
  "live_split":
      "liveActivities" in code(
          "MomentPermissions.swift")
      and "setLiveActivityEnabled" in status
      and "setLiveActivityEnabled" not in permv,
  # 诊断分视图：摘要卡 + 五档筛选 + src
  "diag_split_view":
      "diag.today_summary" in diag
      and "diagTodayBreakdown" in diag
      and "filterChips" in diag
      and "case all, app, ext, warn, error"
          in shared
      and "func diagSrc" in shared
      and "func diagIsExt" in shared
      and "src=" in diag,
  # 推送来源标单源、两消费面同认扩展类
  "notify_source":
      "enum NotifySource" in live
      and "sourcedTitle" in live
      and code("MomentContinuedProcessing.swift")
          .count("sourcedTitle(.ext") == 1
      and code("MomentIOS27.swift")
          .count("sourcedTitle(.ext") == 1,
  # 天气指南指路 + 动作直达
  "guide_weather":
      '"weather"' in guide
      and "guide.weather_body" in guide
      and "onOpenWeather" in guide
      and "onOpenWeather" in shared,
  # 双栏三形态：手机横屏显/竖屏隐、Duo/iPad
  # 显；手机默认关、Duo/iPad 默认开；存量
  # mode 优先不回改；设置面无第二开关。
  "two_pane_forms": (
      "enum TwoPaneForm" in duo
      and "form == .duoPad" in duo
      and "width >= 844" in duo
      and "duoFolded" in duo
      and "duoUnfolded" in duo
      and "form == .duoFolded" in duo
      and "width >= 600" in duo
      and "twoPaneVisibleNow" in edpanels
      and "twoPaneRow" in edpanels
      and "twoPaneRow" not in root
      and 'mode == "independent"' in edmodel
      and "if rawLayout != nil { return true }"
          in edmodel
      and "twoPaneDefaultOn(form)" in edmodel
      and "editorIndependentScroll." in edmodel
      and "twoPaneVisibleNow(size)" in edcontent
      and "editor.twoPaneIndependent"
          in edcontent),
  # 五语新键齐 + 副标题一句（无换行）
  "five_lang": all(
      all(k in p for k in new_keys)
      and "\n" not in p["diag.entry_sub"]
      and "\n" not in p["perm.app_sub"]
      for p in packs.values()),
}
print(",".join(k for k, v in checks.items()
               if not v))
PYEOF
)
[ -z "$ord344" ] && ok "CC344 扩展融合分面在位" \
  || bad "CC344 缺项：$ord344"
