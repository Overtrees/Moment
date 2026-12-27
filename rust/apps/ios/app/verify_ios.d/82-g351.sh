# verify_ios 分段 82：组 [351] 权限两面融合
# 差项（2026-12-27）：设置-权限只留应用权限
# 三行（通知/定位/灵动岛）+互链句，扩展-权
# 限 2×2 格+调整 pill+互链句，两面分开不合
# 并清单不共用开关；半屏四行副标题与格说明
# 同源、超上限禁用注配对时未授、底部取消灰
# pill+保存蓝填充 pill、未授格弱化。负对照：
# 任一面回潮合并/共用开关/三行外组别即红。
echo "[351] 权限两面（负对照：合并清单/共用开关/三行外组别/半屏形态漂移即红）"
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
root = code("MomentSettings.swift")
packs = {c: json.load(open(
    "../../web/lang/" + c + ".json"))
    for c in ["zh-CN", "zh-TW", "en-US",
              "ja-JP", "ko-KR"]}
checks = {
  # 设置面三行单源 + 互链句在位，无三行外组别。
  "settings_three_rows":
      ".notifications, .location, .liveActivities,"
          in perm
      and "perm.app_title" in permv
      and "split_line" in permv
      and "unusedSection" not in permv
      and "declaredKinds" not in permv
      and "section_unused" not in permv,
  # 两面不合并不共用开关：设置面无 AI 格/调整
  # 编辑器，扩展面无应用权限行清单。
  "faces_separate":
      "permCell" not in permv
      and "BridgeScopeEditorView" not in permv
      and "ToggleRow" not in permv
      and "PermKind.activeKinds" not in bridge
      and "permissionGrid" in bridge
      and "perm_split_note" in bridge,
  # 扩展 2×2 四格 + 已授予态 + 未授弱化。
  "grid_2x2":
      all(f"permCell(.{g}" in bridge
          for g in ("eye", "pencil",
                    "wrench", "cursor"))
      and "plugin_scope_granted" in bridge
      and "opacity(granted ? 1 : 0.55)" in bridge,
  # 调整入口 pill 形态恒在、未配对禁用。
  "adjust_pill":
      "permission_adjust" in bridge
      and "in: Capsule())" in bridge
      and ".disabled(!bridge.isPaired)" in bridge,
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
      and "background(T.accent, in: Capsule())"
          in extux
      and "HStack(spacing: 12)" in extux,
  # 设置权限行副标题提 AI 权限去向。
  "root_subtitle_ai":
      "perm.ai_in_extensions" in root
      and all(p.get("perm.ai_in_extensions")
              for p in packs.values()),
  # 五语新键齐 + 格说明四句非空。
  "lang_five":
      all(all(p.get(k) for k in (
          "bridge.scope_over_cap",
          "bridge.pair_cap_view_note",
          "bridge.pair_cap_edit_note",
          "bridge.pair_cap_maintain_note",
          "bridge.pair_cap_uidrive_note"))
          for p in packs.values()),
}
bad = [k for k, v in checks.items() if not v]
print("NL351 FAIL " + ",".join(bad) if bad
      else "NL351 OK")
PYEOF
)
if [ "$ord351" = "NL351 OK" ]; then
  ok "NL351 权限两面（三行+互链/2×2+调整 pill/半屏四行双 pill/未授弱化）"
else
  bad "NL351 权限两面漂移：$ord351"
fi
