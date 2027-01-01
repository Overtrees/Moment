# verify_ios 分段 99：组 [372] 插件专属页
# （2026-12-28 用户裁定）：页眉锤子菜单
# 三选一专属页、默认商店、其他安装独立
# 卡仅开发者模式显+过渡。负对照：菜单
# 删项/门控删/三组同页任一即红。
echo "[372] 插件专属页锤子菜单/其他安装门控（负对照：删菜单项/删门控即红）"
ord372=$(python3 - <<'PYEOF'
import json, re
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
pl = code("MomentBridgePluginSettings.swift")
fl = code("MomentBridgePluginStoreFilter.swift")
bs = code("MomentBridgeSettings.swift")
ic = code("MomentIcons.swift")
panel = open("../../web/plugin-host/panel.js").read()
packs = {c: json.load(open(
    "../../web/lang/" + c + ".json"))
    for c in ["zh-CN", "zh-TW", "en-US",
              "ja-JP", "ko-KR"]}
def pages_ok(src):
    return all(x in src for x in (
        "case store, installed, developer",
        "switch page",
        "case .store:", "case .installed:",
        "case .developer:"))
def gated(src):
    i = src.find("private var developerToolsCard:")
    i = src.find("if store.developerMode {", i)
    j = src.find("otherInstallGroup", i)
    return 0 <= i < j and \
        ".transition(" in src[j:j + 300]
# 改判血统（2026-12-31 a85ff7c92 Web UIUX）：刷新钮
# 玻璃令牌在 .mn-store-refresh 样式规则块，旧锁认
# refresh-store 按钮标记后 700 字窗口随标记重排漂移
# 假红；改认规则块本体，判据（同档玻璃/实色回潮红）
# 不变，负对照同认规则块变异。
_m372 = re.search(
    r"\.mn-store-refresh\{([^}]*)\}", panel)
refresh_rule = _m372.group(1) if _m372 else ""
checks = {
  "pages_three": pages_ok(pl),
  "pages_mutation_red": not pages_ok(
      pl.replace("case .developer:",
                 "case .dev:")),
  "default_store":
      "pluginPage: PluginPage =\n        .store" in bs
      or "pluginPage: PluginPage = .store" in bs,
  "hammer_menu":
      "HammerSparkIcon" in bs
      and "PluginPage.allCases" in bs
      and "Icons.checkmark" in bs
      and "struct HammerSparkIcon" in ic
      and "ForgeGlyphIcon" not in bs + ic
      and "Icons.hammer" not in bs + ic,
  "hammer_weight_follow":
      # Phosphor hammer regular +
      # 爪尖左上三短芒火花（2026-12-31 定 B，
      # MIT 声明入 THIRD_PARTY_NOTICES）：
      # 双端单色 currentColor、偶奇
      # 填充；旧自绘/警告色回潮即红。
      "fontHub.legibility == .bold" in ic
      and "eoFill: true" in ic
      and "(23.56, 10.50)" in ic
      and "T.warning" not in ic.split(
          "struct HammerSparkIcon")[1]
      and "applyHammerWeight" in panel
      and 'data-hammer-body fill="currentColor"'
          in panel
      and 'data-hammer-spark stroke="currentColor"'
          in panel
      and "M1.9 3.8 0.4 3.0" in panel
      and "color-warning" not in panel.split(
          "plugin-page-menu")[1].split("</button>")[0]
      and "M251.34,112" in panel
      and "Copyright (c) 2023 Phosphor Icons"
          in open("../../../../THIRD_PARTY_NOTICES.md").read(),
  "hammer_icon_consistency":
      # 字形盒 22 双端、Phosphor 256
      # 坐标等比缩放、iOS 乘
      # chromeScale 同铬面缩放；盒 24/
      # 旧几何回潮即红。
      "size: 22 * SubpageLayout" in bs
      and "HammerSparkIcon(size: 24)" not in bs
      and 'width="22" height="22"' in panel
      and 'scale(0.084375)' in panel,
  "hammer_consistency_mutation_red":
      "M251.34,112" not in panel.replace(
              "M251.34,112", "M0,0")
      and 'data-hammer-spark stroke="currentColor"'
          not in panel.replace(
              'data-hammer-spark stroke="currentColor"',
              'data-hammer-spark stroke="red"'),
  "hammer_weight_mutation_red":
      "fontHub.legibility == .bold" not in
          ic.replace(
              "fontHub.legibility == .bold",
              "false")
      and panel.replace("applyHammerWeight()",
                        "applyHammerWeightX()")
          .count("applyHammerWeight()") == 0,
  "store_filter_first":
      pl.find("storeFilterCard")
          < pl.find("indexSection")
      and "categoryOpen" in fl
      and "Fmt.count(" in fl
      and "storeRefreshButton" in fl
      and "width: storeFilterRowHeight" in fl
      and "height: storeFilterRowHeight" in fl
      and "categoryChips" not in pl + fl,
  "no_group_labels":
      "plugin_tab_store_count" not in pl
      and "plugin_tab_installed_count" not in pl
      and pl.count("SectionHeader(") == 1,
  "menu_both_headers":
      bs.count("pluginPageMenu") >= 3
      and "trailing: sub == .plugins" in bs
      and "embeddedMenu: embedded" in bs
      and "wideSub" not in bs,
  "other_card_gated": gated(pl),
  "other_gate_mutation_red": not gated(
      pl.replace("private var developerToolsCard:",
                 "private var developerToolsCardX", 1)),
  "other_not_in_store_card":
      "otherInstallSection" not in pl
      and "showOtherInstall" not in pl,
  "page_transition":
      ".transition(.opacity.combined(" in pl
      and "value: page" in pl
      and "value: store.developerMode" in pl,
  "store_row_no_chevron_detail":
      "RowChevron" not in pl[pl.find(
          "private func indexRow"):pl.find(
          "func downloadFromIndex")]
      and "bridge.plugin_detail" in code(
          "MomentBridgePluginSkeleton.swift")
      and all(p.get("bridge.plugin_detail")
              for p in packs.values()),
  "refresh_glass_same_tier":
      # 刷新钮认筛选卡同档玻璃合成面
      # （2026-12-28 用户裁定，实色 cardBg
      # 提亮退役）：iOS 内容档合成圆面、
      # 筛选卡 glassCard 同源；Web glass-
      # content 令牌+滤镜，实色/无滤镜回潮红。
      "GlassCompositeFace(shape: Circle())"  # 2026-12-30 加回改判：刷新圆面内容档合成面
          in fl[fl.find("storeRefreshButton"):]
      and "face: .control"
          not in fl[fl.find("storeRefreshButton"):]
      and "T.cardBg" not in fl[fl.find(
          "storeRefreshButton"):]
      and ".glassCard(radius: Radius.panel)"
          in fl
      and "var(--glass-content-bg)" in refresh_rule
      and "var(--glass-content-filter)"
          in refresh_rule
      and "var(--card-bg)" not in refresh_rule
      and "backdrop-filter:none" not in refresh_rule,
  "refresh_glass_mutation_red":
      "GlassCompositeFace(shape: Circle())"  # 2026-12-30 加回改判：刷新圆面内容档合成面
          in fl[fl.find("storeRefreshButton"):]
      and "GlassCompositeFace(shape: Circle())"
          not in fl[fl.find(
              "storeRefreshButton"):].replace(
              "GlassCompositeFace(shape: Circle())",
              "Circle().fill(T.cardBg)")
      and "var(--glass-content-bg)" not in refresh_rule.replace(
          "var(--glass-content-bg)",
          "var(--card-bg)"),
  "row_dividers_breathing":
      pl.count("pluginRowDivider()") >= 2
      and "developerModeCard" in pl
      and "developerToolsCard" in pl
      and "T.borderSoft" in pl
      and pl.count("pair.offset > 0") >= 2
      and "var(--border-color)" in panel
      and "opts.last" in panel
      and "padding:14px 0" in panel,
  "row_dividers_mutation_red":
      pl.replace("pluginRowDivider()",
                 "pluginRowDividerX()")
          .count("pluginRowDivider()") < 2,
  "installed_row_no_run_chevron":
      "RowChevron" not in pl[pl.find(
          "private func pluginRow"):pl.find(
          "private func timeoutBanner")]
      and "bridge.plugin_run\"" not in pl[pl.find(
          "private func pluginRow"):pl.find(
          "private func timeoutBanner")]
      and "ui.detail = .installed(item.id)" in pl
      and "data-run" not in panel[panel.find(
          "function renderInstalled"):panel.find(
          "[data-act=check-updates]")],
  "detail_run_entry_both":
      "bridge.plugin_run" in open(
          "MomentBridgePluginDetail.swift").read()
      and "data-run" in panel[panel.find(
          "function detailHtml"):panel.find(
          "function aiGrantHtml")],
  "installed_row_mutation_red":
      "RowChevron" in (pl[pl.find(
          "private func pluginRow"):pl.find(
          "private func timeoutBanner")]
          + "RowChevron()"),
  "switch_on_light_blue":
      "static var switchOn" in open(
          "MomentTokens.swift").read()
      and pl.count(".tint(T.switchOn)") >= 3
      and ".tint(T.accent)" not in pl
      and "--color-switch-on" in open(
          "../../web/styles/tokens.css").read()
      and "var(--color-switch-on)" in panel
      and "color-success" not in open(
          "../../web/styles/panels.css").read()
          .split("recycle-slimbar")[1]
          .split("@media")[0],
  "switch_on_mutation_red":
      ".tint(T.switchOn)" not in pl.replace(
          ".tint(T.switchOn)", ".tint(T.accent)"),
  "run_mode_audit":
      "needsManualRun" in open(
          "MomentBridgePluginStoreFilter.swift").read()
      and "needsManualRun" in open(
          "MomentBridgePluginDetail.swift").read()
      and "plugin_auto_effective" not in open(
          "MomentBridgePluginDetail.swift").read()
      and "autoEffective" not in panel
      and "justify-content:center" in panel
      and "function needsManualRun" in panel
      and "maybeAutoRun" in panel
      and all(not p.get(
          "bridge.plugin_auto_effective")
          for p in packs.values()),
  "run_mode_mutation_red":
      "needsManualRun" not in panel.replace(
          "needsManualRun", "alwaysRun"),
  "config_input_hitbox":
      (lambda cf: cf.count(
          ".configInputBox(f14)") >= 3
          and "maxWidth: .infinity, minHeight: 44"
              in cf
          and "bridge.plugin_config_unset" in cf
          and 'type="password"' in panel
          and "flex:1;min-width:160px" in panel)(
          code("MomentBridgePluginConfigForm.swift")),
  "config_input_hitbox_mutation_red":
      ".configInputBox(f14)" not in code(
          "MomentBridgePluginConfigForm.swift")
          .replace(".configInputBox(f14)", ""),
  "detail_ux_both":
      (lambda d: "detailChrome" in d
          and "Icons.xmark" not in d
          and "Icons.chevronLeft" in d
          and "CompactTitle" in d
          and "bridge.plugin_detail_title" in d
          and "detailKV" in d
          and "PermGlyphIcon" in d
          and "detailAdvanced" in d
          and "DisclosureGroup" in d
          and "background(T.switchOn" in d
          and "background(T.accent" not in d
          and "plugin_scope_relation" not in d
          and 'Lang.t("tool." + $0)' in d)(
          code("MomentBridgePluginDetail.swift")
          + code("MomentBridgePluginDetailScope.swift"))
      and "function permParts" in panel
      and "bridge.plugin_advanced" in panel
      and "var(--color-switch-on)" in panel[
          panel.find("function detailHtml"):
          panel.find("// AI 详情段")]
      and "<details" in panel[
          panel.find("function detailHtml"):
          panel.find("// AI 详情段")]
      and all(all(p.get(k) for k in (
          "bridge.plugin_detail_title",
          "bridge.plugin_manual_run",
          "bridge.plugin_auto_chip",
          "bridge.plugin_not_installed",
          "bridge.plugin_advanced",
          "bridge.plugin_version",
          "bridge.plugin_author"))
          for p in packs.values()),
  "detail_sheet_bg_restored":
      # 材质恢复此前：详情 sheet 底回
      # T.bg 实底（此前无全透异常），
      # 双列布局与页眉浮层不动。
      ".presentationBackground(T.bg)" in pl
      and "Color.clear.overlayCard(radius: 0)"
          not in pl
      and ".background(T.bg)" not in code(
          "MomentBridgePluginDetail.swift")
      and "ZStack(alignment: .top)" in code(
          "MomentBridgePluginDetail.swift")
      and "SheetDualColumn" in code(
          "MomentBridgePluginDetail.swift"),
  "detail_sheet_bg_mutation_red":
      ".presentationBackground(T.bg)" not in
      pl.replace(
          ".presentationBackground(T.bg)",
          "Color.clear.overlayCard(radius: 0)"),
  "scope_sheet_bg_only_fix":
      # 全透异常只修权限调整一处：补
      # T.bg 呈现底（此前无底+内容根无
      # 底透出底页）；调用详情恢复此前
      # 无呈现底，双列布局两面不动。
      ".presentationBackground(T.bg)" in bs
      and "LazyVGrid" in code(
          "MomentBridgeScopeEditor.swift")
      and "SheetDualColumn" not in code(
          "MomentBridgeScopeEditor.swift")
      and "presentationBackground" not in code(
          "MomentBridgeAdvanced.swift")
      and "SheetDualColumn" not in code(
          "MomentBridgeAdvanced.swift"),
  "scope_sheet_bg_mutation_red":
      ".presentationBackground(T.bg)" not in
      bs.replace(
          ".presentationBackground(T.bg)",
          "Color.clear", 1)
      or "LazyVGrid" not in code(
          "MomentBridgeScopeEditor.swift").replace(
          "LazyVGrid", "VStack"),
  "detail_ux_mutation_red":
      "detailChrome" not in code(
          "MomentBridgePluginDetail.swift").replace(
          "detailChrome", "detailBare")
      and "Icons.xmark" in (
          code("MomentBridgePluginDetail.swift")
          + "Icons.xmark"),
  "sheet_dual_column":
      # 方案 A 弹窗内双列+页眉对齐底页：
      # 骨架 column 归栏双端同键、共享组件
      # 谓词认 bridgeTwoColumn/槽距/呼吸令
      # 牌、详情返回入右竖栏标题胶囊同高、
      # Web mn-detail-cols 容器双列+关闭钮
      # 顶认 landscape-chrome-top。
      "column: .right" in code(
          "MomentBridgePluginSkeleton.swift")
      and "struct SheetDualColumn" in code(
          "MomentSubpageLayout.swift")
      and "containerTier: true" in code(
          "MomentBridgePluginDetail.swift")
      and "ExtensionTier(" in code(
          "MomentSubpageLayout.swift")
      and "groupGutter" in code(
          "MomentSubpageLayout.swift")
      and "contentTop" in code(
          "MomentSubpageLayout.swift")
      and "railColumnWidth" in code(
          "MomentBridgePluginDetail.swift")
      and "chromeTopPad + 4" in code(
          "MomentBridgePluginDetail.swift")
      and "mn-detail-cols" in panel
      and 'column: "right"' in panel
      and "landscape-chrome-top" in panel,
  "sheet_dual_mutation_red":
      "struct SheetDualColumn" not in code(
          "MomentSubpageLayout.swift").replace(
          "struct SheetDualColumn",
          "struct SheetSingleColumn")
      and "mn-detail-cols" not in panel.replace(
          "mn-detail-cols", "mn-detail-single"),
  "sheet_dual_all_surfaces":
      # 全弹窗普查（方案 A 扩围）：自定义
      # sheet 逐个认 SheetDualColumn（详情/
      # 权限/调用详情/导出选项/多选导出），
      # 指南已 ChromeView 双列网格、系统
      # 选择器/分享/alert/dialog 认系统面
      # 不自研双列（登记豁免）。
      all("SheetDualColumn" in code(f) for f in (
          "MomentBridgePluginDetail.swift",
          "MomentExportPanel.swift",
          "MomentHomeMultiSelect.swift"))
      and "SheetDualColumn" not in code(
          "MomentBridgeScopeEditor.swift")
      and "SheetDualColumn" not in code(
          "MomentBridgeAdvanced.swift")
      and "cardGrid" in code(
          "MomentUserGuide.swift")
      and "ShareSheet" in code(
          "MomentEditorView.swift"),
  "mdbar_slash_right_rail":
      # 横屏斜杠钮右置（2026-12-28 真机）：
      # 竖栏形态钮心对齐右栏中心线令牌、
      # inline 居中（尾 Spacer 条件保留），
      # offset 单源在 DuoChrome 不散算。
      "mdBarSlashRightAligned" in code(
          "MomentDuoRail.swift")
      and "phoneRailCenterFromTrailing" in code(
          "MomentDuoRail.swift")
      and "mdBarSlashOffsetX" in code(
          "MomentEditorMdBar.swift")
      and "mdBarSlashRightAligned" in code(
          "MomentEditorMdBar.swift"),
  "mdbar_slash_right_mutation_red":
      "mdBarSlashOffsetX" not in code(
          "MomentEditorMdBar.swift").replace(
          "mdBarSlashOffsetX",
          "mdBarSlashCenteredX"),
  "lang_five": all(all(p.get(k) for k in (
      "bridge.plugin_tab_store",
      "bridge.plugin_page_menu_aria"))
      for p in packs.values()),
}
bad = [k for k, v in checks.items() if not v]
print("CC372 FAIL " + ",".join(bad) if bad
      else "CC372 OK")
PYEOF
)
if [ "$ord372" = "CC372 OK" ]; then
  ok "CC372 插件专属页/锤子菜单/其他安装门控齐"
else
  bad "CC372 缺项：$ord372"
fi
