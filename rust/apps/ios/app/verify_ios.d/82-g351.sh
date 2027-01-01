# verify_ios 分段 82：组 [351] 权限两面融合
# 差项（2026-12-27 改判）：设置-权限全集两
# 组（权限请求未授权+已声明2、摘要卡正在
# 被使用+AI描述保留），扩展
# -AI 权限单卡分组（D 方案 2×2 格+调整钮
# 并底行，配对显钮/未配对空态常驻），两面分开不合
# 并清单不共用开关；半屏四行副标题与格说明
# 同源、超上限禁用注配对时未授、底部取消灰
# pill+保存蓝填充 pill、未授格弱化。负对照：
# 任一面回潮合并/共用开关/全集缺组/互链即红。
echo "[351] 权限两面（负对照：合并清单/共用开关/全集缺组/描述误删/半屏形态漂移即红）"
ord351=$(python3 - <<'PYEOF'
import json
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
perm = code("MomentPermissions.swift")
permv = code("MomentPermissionsView.swift")
bridge = code("MomentBridgeSettings.swift")
extux = code("MomentBridgeExtUX.swift") + code("MomentBridgeScopeEditor.swift")  # SZ216 拆分合读
icons = code("MomentIcons.swift") + code("MomentPermIcons.swift")  # SZ216拆分合读
root = code("MomentSettings.swift")
packs = {c: json.load(open(
    "../../web/lang/" + c + ".json"))
    for c in ["zh-CN", "zh-TW", "en-US",
              "ja-JP", "ko-KR"]}
cg = bridge[bridge.index("private var leftGroup"):
            bridge.index("private var pageContainerW")]
grid = bridge[bridge.index("private var permissionGrid"):
              bridge.index("private var pluginSection")]
cell = grid[grid.index("private func permCell"):]
checks = {
  # 设置面全集单源（改判19:43：摘要卡
  # 正在被使用+描述保留），无 sheet 跳转。
  "settings_full_rows":
      # 分期二改判：全集认声明表行（授权组
      # 尾行+已声明两行 group 标注）。
      "kind: .liveActivities" in perm
      and "kind: .siri" in perm
      and "kind: .background" in perm
      and "kind: .pushEnv" in perm
      and perm.count("group: .declared") == 2
      and "activeKinds" not in perm
      and "activeKinds" not in permv
      and '"perm.group_request"' in permv
      and '"perm.group_declared"' in permv
      and "PermItem.summaryCounts(" in permv
      and "PermItem.declaredItems" in permv
      and '"perm.split_line"' in permv
      and '"perm.in_use_title"' in permv
      and "showBridge" not in permv
      and "unusedSection" not in permv
      and "section_unused" not in permv,
  # 两面不合并不共用开关：设置面无 AI 格/调整
  # 编辑器，扩展面无应用权限行清单。
  "faces_separate":
      "permCell" not in permv
      and "BridgeScopeEditorView" not in permv
      and "ToggleRow" not in permv
      and "PermKind.grantKinds" not in bridge
      and "PermKind.declaredKinds" not in bridge
      and "permissionGrid" in bridge
      # 2026-12-27 改判：互链副标题随扩展
      # 页副标题退役清零，两面靠入口分工。
      and "perm_split_note" not in bridge,
  # 扩展 2×2 四格（D 方案改判）：格高56、
  # 图标28、标题 f16完整不截断、除外小字、
  # 已授绿圆勾/未授灰圆勾禁止态、读屏保留
  # 已授/未授语义；负对照描述键/已授字
  # 回潮格内即红（详细说明只在调整面）。
  # D 方案改判（54fe893f+21:04）：格高56、
  # 图标28、除外改名下小字（徽章退场）、
  # 状态只认圆勾不加状态词。309 校准再
  # 改判：格高48、图标/圆勾统一18同水
  # 平线、除外小字与键随扩展去描述退役
  # 零残留。
  "grid_2x2":
      all(f"permCell(.{g}" in grid
          for g in ("eye", "pencil",
                    "wrench", "cursor"))
      and "spacing: 10" in grid
      and "pair_cap_" not in grid
      and "minHeight: 48" in cell
      and "size: 18" in cell
      and "bridge.exclusion_locked" not in cell
      and "bridge.exclusion_confirm" not in cell
      and "PermExclusionBadge(" not in cell
      and "size: f16, weight: .bold" in cell
      and ".lineLimit(1)" in cell
      and "PermGrantCheck(granted: granted)" in cell
      and ".lock" not in cell
      and ".shield" not in cell
      and "accessibilityLabel(" in cell
      and "plugin_scope_granted" in cell
      and "plugin_scope_not_granted" in cell
      and "glassCard" not in cell
      and "T.capsuleTintOpacity / 2" in cell
      and "cornerRadius: Radius.panel" in cell
      and ".padding(.horizontal, 12)" in cell
      and "struct PermGrantCheck" in icons
      and "T.success" in icons
      and "struct PermExclusionBadge" in icons
      # 小标圆面认系统玻璃（2026-12-28 定版），
      # 自绘实心罩层圆回潮即红。
      and ".glassCircleBadge()" in icons
      and "Circle().fill(T.glassControlTint)"
          not in icons,
  # 单张 glassCard 卡片分组：卡 padding
  # 横16纵14、纵向间距8，sheet 保留。
  "card_group":
      grid.count("glassCard") == 1
      and "spacing: 8" in grid
      and ".padding(.horizontal, 16)" in grid
      and ".padding(.vertical, 14)" in grid
      and "permission_adjust" in grid
      and "LazyVGrid" in grid
      and "glassCard" in grid
      and grid.index("LazyVGrid")
          < grid.index("permission_adjust")
          < grid.index("glassCard")
      and "BridgeScopeEditorView" in grid
      and "confirmAdjust" in grid,
  # 调整入口 pill 右对齐居底行（网格下方）；
  # 仅配对时显，无未配对禁用态。
  "adjust_pill":
      "permission_adjust" in grid
      and "in: Capsule())" in grid
      and "Spacer(minLength: 4)" in grid
      and "LazyVGrid" in grid
      and grid.index("LazyVGrid")
          < grid.index("Spacer(minLength: 4)")
          < grid.index("permission_adjust")
      and ".disabled(!bridge.isPaired)"
          not in bridge,
  # 配对才显：controlGroup 条件呈现，出现/
  # 消失淡入上移、减动效纯淡入，0.22
  # easeOut 认 isPaired。
  "paired_only":
      cg.count("permissionGrid") == 1
      and "if bridge.isPaired" in cg
      and cg.index("if bridge.isPaired")
          < cg.index("permissionGrid")
      and ".transition(reduceMotion" in cg
      and ".offset(y: 8)" in cg
      and ".offset(y: -8)" in cg
      and "accessibilityReduceMotion" in bridge
      and ".easeOut(duration: 0.22)" in cg
      and "value: bridge.isPaired" in cg,
  # 半屏四行副标题同源格说明 + 超上限禁用注。
  "editor_rows":
      all(k in extux for k in (
          "pair_cap_view_note",
          "pair_cap_edit_note",
          "pair_cap_maintain_note",
          "pair_cap_uidrive_note",
          "scope_over_cap", "overCap"))
      and extux.count("ToggleRow(") >= 4,
  # 底部取消灰 pill + 保存蓝填充 pill 并排。
  "editor_pills":
      "plugin_cancel" in extux
      and "scope_save" in extux
      and "background(T.switchOn, in: Capsule())"
          in extux
      and "HStack(spacing: 12)" in extux,
  # 应用权限只在扩展分组、状态摘要行尾
  # （2026-12-27 改判，原副标题提 AI 去
  # 向退役）。
  # 线N改判：应用权限行认声明表extensions卡
  "root_subtitle_ai":
      'key: "appPermissions"' in code("MomentTextSize.swift")
      and "status: .permSummary" in code("MomentTextSize.swift")
      and "perm.ai_in_extensions" not in root
      and all("perm.ai_in_extensions" not in p
              for p in packs.values()),
  # 五语新键齐 + 格说明四句非空 + 分组/
  # 描述/正在被使用键齐。
  "lang_five":
      all(all(p.get(k) for k in (
          "bridge.scope_over_cap",
          "bridge.pair_cap_view_note",
          "bridge.pair_cap_edit_note",
          "bridge.pair_cap_maintain_note",
          "bridge.pair_cap_uidrive_note",
          "perm.group_request",
          "perm.group_declared",
          "perm.split_line",
          "perm.in_use_title",
          "perm.in_use_none"))
          for p in packs.values()),
}
bad = [k for k, v in checks.items() if not v]
print("NL351 FAIL " + ",".join(bad) if bad
      else "NL351 OK")
PYEOF
)
if [ "$ord351" = "NL351 OK" ]; then
  ok "NL351 权限两面（请求组未授权+摘要卡正在被使用描述保留/AI权限单卡分组配对才显/半屏四行双 pill/未授弱化）"
else
  bad "NL351 权限两面漂移：$ord351"
fi
