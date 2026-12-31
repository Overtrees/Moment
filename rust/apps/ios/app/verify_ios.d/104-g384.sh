# verify_ios 分段 104：组 [384] 骨架三期
# 插件详情段序+模型增强参数面声明表
# （skeletonVersion=1，双端同键同序）：
# 声明表驱动渲染迭代、未知键跳过留 Diag
# src=skeleton、显隐/安全面宿主不变。负
# 对照：段序交换/键改名/collapsible 摘除/
# 参数行交换/未知降级摘除/构建名单缺一
# 任一即红（变异复跑同一提取器）。
echo "[384] 骨架三期详情段序/参数行声明表驱动（负对照：序交换/未知降级摘除即红）"
ord384=$(python3 - <<'PYEOF'
import glob, re
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
skel = code("MomentBridgePluginSkeleton.swift")
detail = code("MomentBridgePluginDetail.swift")
settings = code("MomentBridgePluginSettings.swift")
aiui = code("MomentBridgePluginAIUI.swift")
build = "".join(open(f).read() for f in
                sorted(glob.glob("build-app2.d/*.sh")))

KEY_SEQ = ["header", "permissions", "actions",
           "enableConfig", "advanced",
           "commands", "ai", "triggers", "net",
           "actionBar", "primary", "confirm",
           "version", "author",
           "note", "target", "modeSwitch",
           "dailyLimit", "usage",
           "storeInstall", "storeUpdatable",
           "storeDetail", "installedUpdatable"]
def keys(src):
    return re.findall(r'key: "([A-Za-z]+)"', src)
def segment(src, start, end):
    i = src.find(start)
    j = src.find(end, i + len(start)) if i >= 0 else -1
    return src[i:j] if 0 <= i < j else ""
def mode_keys(src, mode, nxt):
    return keys(segment(src, "." + mode + ": [",
                        "." + nxt + ": ["))
def advanced_ok(src):
    seg = segment(src, 'key: "advanced", children: [',
                  '.init(key: "actionBar")')
    # 改判血统（272相对化）：可折叠数认子段键数派生
    return keys(seg)[1:] == ["commands", "ai",
                             "triggers", "net"] \
        and seg.count("collapsible: true") == len(keys(seg)[1:]) \
        and re.findall(r'labelKey:\s*"([^"]+)"', seg) \
            == ["bridge.plugin_commands",
                "bridge.plugin_ai_title",
                "bridge.plugin_trigger_title",
                "bridge.plugin_net_title"]
def header_rows(src):
    return re.findall(
        r'key: "(\w+)",\s*labelKey: "([^"]+)",'
        r'\s*valueSource: \.(\w+)', src)
def capability_rows(src):
    rows = re.findall(
        r'key: "(\w+)", kind: \.(\w+)'
        r'(,\s*expandsPerMode: true)?', src)
    kind = {"toggle": "switch"}
    return [(k, kind.get(t, t), bool(x))
            for k, t, x in rows]
CAP = [("note", "note", False),
       ("target", "keyValue", False),
       ("modeSwitch", "switch", True),
       ("dailyLimit", "stepper", False),
       ("usage", "statusRow", False)]
def table_ok(src):
    return "skeletonVersion = 1" in src \
        and keys(src) == KEY_SEQ \
        and mode_keys(src, "installed", "store") \
            == ["enableConfig", "advanced",
                "commands", "ai", "triggers",
                "net", "actionBar"] \
        and mode_keys(src, "store", "pending") \
            == ["primary"] \
        and keys(segment(src, ".pending: [",
                         "headerRows")) == ["confirm"] \
        and advanced_ok(src) \
        and header_rows(src) == [
            ("version", "bridge.plugin_version",
             "version"),
            ("author", "bridge.plugin_author",
             "author")] \
        and capability_rows(src) == CAP \
        and 'case toggle = "switch"' in src
def unknown_ok(detail_src, aiui_src, skel_src):
    return all(x in detail_src for x in (
        'surface: "detail"',
        'surface: "advanced"',
        'surface: "actions-installed"',
        'surface: "actions-store"',
        'surface: "actions-pending"')) \
        and 'surface: "capability"' in aiui_src \
        and detail_src.count("noteUnknownSection") >= 5 \
        and "noteUnknownSection" in aiui_src \
        and "DiagLog.shared.logOnce" in skel_src \
        and "unknown_section" in skel_src \
        and "src=skeleton" in skel_src
def build_ok(src):
    ref = lambda n: src.count(
        '"$HERE/' + n + '"')
    return ref("MomentBridgePluginSkeleton.swift") \
        == ref("MomentBridgePluginDetail.swift") \
        == ref("MomentBridgePluginAIUI.swift") > 0 \
        and src.count('-primary-file "$HERE/'
            'MomentBridgePluginSkeleton.swift"') == 1 \
        and src.count(
            '"$OUT/bridge_pluginskeleton.o"') == 2
checks = {
  "table_v1_order": table_ok(skel),
  "order_swap_mutation_red": not table_ok(
      skel.replace('key: "header"', 'key: "TMP"')
          .replace('key: "permissions"',
                   'key: "header"')
          .replace('key: "TMP"',
                   'key: "permissions"')),
  "unknown_key_mutation_red": not table_ok(
      skel.replace('key: "advanced"',
                   'key: "advancedX"')),
  "collapsible_mutation_red": not table_ok(
      skel.replace("collapsible: true",
                   "collapsible: false", 1)),
  "capability_swap_mutation_red": not table_ok(
      skel.replace('key: "note"', 'key: "TMP"')
          .replace('key: "target"', 'key: "note"')
          .replace('key: "TMP"', 'key: "target"')),
  # 2026-12-29 改判：归栏过滤收骨架单点
  # detailColumnSections，详情认该单点
  # 迭代（原直读 detailSections 血统）。
  "detail_render_iterates":
      "ForEach(BridgePluginSkeleton" in detail
      and ".detailColumnSections(" in detail
      and ".headerRows" in detail
      and "row.labelKey" in detail
      and "row.valueSource" in detail
      and detail.count(".actionSubsections(for: mode)") == 1
      and "detailActionKeys(\n                        .installed, part)" in detail
      and "detailActionKeys(\n                    .store, part)" in detail
      and "detailActionKeys(\n                .pending, part)" in detail
      and all('case "' + k + '":' in detail
              for k in ("header", "permissions",
                        "actions", "enableConfig",
                        "advanced",
                        "actionBar", "primary",
                        "confirm", "commands",
                        "ai", "triggers", "net")),
  "advanced_host_visibility":
      ".advancedSubsections.filter" in detail
      and "detailAdvancedVisible" in detail
      and "!m.phase3.commands.isEmpty" in detail
      and "m.phase3.ai != nil" in detail
      and "!m.phase3.triggers.isEmpty" in detail
      and "!m.net.isEmpty" in detail
      and "if pair.element.collapsible" in detail
      and "DisclosureGroup(" in detail
      and "ui.detailAdvanced" in detail,
  "capability_render_iterates":
      ".capabilityRows" in aiui
      and all('case "' + k + '":' in aiui
              for k in ("note", "target",
                        "modeSwitch", "dailyLimit",
                        "usage"))
      and "ForEach(decl.modes" in aiui
      and "BridgePluginAIHost" in aiui
      and aiui.count("grantSurface") >= 3
      and "saveGrant(" in aiui,
  "unknown_downgrade_diag":
      unknown_ok(detail, aiui, skel),
  "unknown_removal_mutation_red":
      not unknown_ok(
          detail.replace("noteUnknownSection",
                         "noteDropped"), aiui, skel),
  "safety_surfaces_unchanged":
      "moment.safety.plugin-detail-actions"
          in detail
      and "moment.safety.plugin-install-confirm"
          in detail
      and "Button(role: .destructive)" in detail
      and ".confirmationDialog(" in detail
      and "store.uninstall(id)" in detail
      and "if item.package.needsManualRun"
          in detail,
  "action_bar_row": all(x in detail for x in (
      'case "actionBar":', "HStack(spacing: 16)",
      "* 0.7", "* 0.3", "Capsule().stroke(",
      "? .leading : .center"))
      and "bridge.plugin_auto_effective" not in detail
      and 'case "run":' not in detail
      and 'case "uninstall":' not in detail,
  "row_badges_table":
      all(x in skel for x in (
          "rowBadges", "surface: .store",
          "condition: .notInstalled",
          "condition: .updatable",
          "condition: .installed",
          "bridge.plugin_badge_updatable",
          "bridge.plugin_detail",
          "bridge.plugin_index_install",
          "bridge.plugin_index_update_available"))
      and settings.count(".rowBadge(") >= 2
      and "badge.labelKey" in settings
      and "badge.tone" in settings
      and "badge.kind == .action" in settings,
  "row_badges_mutation_red":
      not table_ok(skel.replace(
          'key: "storeUpdatable"',
          'key: "storeDetailX"')),
  "build_registered": build_ok(build),
  "build_missing_mutation_red": not build_ok(
      build.replace(
          '"$HERE/MomentBridgePluginSkeleton.swift"',
          '"$HERE/MomentBridgePluginSkeletonX.swift"',
          1)),
  "single_file_cap": all(
      len(open(f).read().split("\n")) <= 1000
      for f in ("MomentBridgePluginSkeleton.swift",
                "MomentBridgePluginDetail.swift",
                "MomentBridgePluginAIUI.swift")),
}
bad = [k for k, v in checks.items() if not v]
print("CC384 FAIL " + ",".join(bad) if bad
      else "CC384 OK")
PYEOF
)
if [ "$ord384" = "CC384 OK" ]; then
  ok "CC384 骨架三期声明表/渲染迭代/未知降级齐"
else
  bad "CC384 缺项：$ord384"
fi
