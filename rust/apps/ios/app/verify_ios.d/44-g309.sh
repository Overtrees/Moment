# verify_ios 分段 44：组 [309]（扩展页五组重组锁）。
echo "[309] 扩展页五组序/通知归高级/状态合并（负对照：组头缺失或乱序、通知回控制面、插件标题双显、权限行回配对卡即红）"
ord309=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
b = strip("MomentBridgeSettings.swift") + strip("MomentBridgeExtUX.swift") + strip("MomentBridgeAdvanced.swift")
pl = strip("MomentBridgePluginSettings.swift") + strip("MomentBridgeExtUX.swift")
def idx(s, t):
    return s.find(t)
# 287 改判：分组标题退役，卡序认定义序
# hero/安全/权限/插件入口/后台入口。
order = [idx(b, k) for k in (
    "private var heroCard",
    "private var securityCard",
    "private var permissionGrid",
    "private var pluginSection",
    "private var advancedSection")]
# 272 批 H 线：确认流锚点随合并页改 pairPending
pairing = b[idx(b, "func pairPending("):]
perm = b[idx(b, "private var permissionGrid"):idx(b, "private var pluginSection")]
adv = b[idx(b, "private var statusGroup"):]
checks = {
  "five_groups_ordered": all(i >= 0 for i in order)
      and order == sorted(order)
      and "SectionHeader(" not in strip(
          "MomentBridgeSettings.swift")
      and all(f'"bridge.{k}"' not in b for k in (
          "group_connection", "group_pairing",
          "group_permissions", "adv_status",
          "link_status")),
  "status_merged": "BridgeStatusSummary.text(bridge)" in b
      and idx(b, "BridgeStatusSummary.text(bridge)")
          < idx(b, "private var securityCard")
      and "stateReasonKey" in b[
          :idx(b, "private var securityCard")],
  "notify_in_advanced": '"bridge.notify"' in adv
      and idx(adv, '"bridge.notify"')
          < idx(adv, '"bridge.recent_calls"')
      and '"bridge.notify"' not in b[
          :idx(b, "private var statusGroup")],
  "permission_split": "scopes_none" in perm
      and "permCell(" in perm
      and "overview_title" not in pairing
      and "scopes_none" not in pairing,
  "plugin_title_single": b.count(
          '"bridge.plugins_title"') == 1
      and '"bridge.plugins_title"' not in pl,
  # 候选能力用户话（查看/修改/维护）+ 插件
  # 权限跟随配对勾选，旧分层键退役
  "cap_user_words": all(
      f'"bridge.cap_{k}"' in b
      and f'"bridge.pair_cap_{k}_note"' in b
      for k in ("view", "edit", "maintain"))
      and "bridge.scope_" not in b
      and "pair_scope" not in b,
  # 配对链呈现（发起失败反馈/开始自动开启/
  # 确认中禁取消/过期重开/吊销确认文案；
  # 方案 A 主按钮组件化，opsDisabled 改判入参）
  "pairing_chain": "pairStartFailed" in b
      and '"bridge.pair_start_failed_note"' in b
      and '"bridge.pair_restart"' in b
      and '"bridge.disconnect_confirm"' in b
      and "disabled: bridge.opsDisabled" in b
      and ".disabled(!bridge.enabled" not in b,
}
import json
for code in ("zh-CN", "zh-TW", "en-US",
             "ja-JP", "ko-KR"):
    pack = json.load(open(
        f"../../web/lang/{code}.json"))
    if any(f"bridge.{k}" not in pack for k in (
            "cap_view", "cap_edit",
            "cap_maintain", "pair_cap_view_note",
            "pair_cap_edit_note",
            "pair_cap_maintain_note")) or any(
            f"bridge.{k}" in pack for k in (
            "group_connection", "group_pairing",
            "group_permissions", "adv_status",
            "link_status")):
        checks[f"group_keys_{code}"] = False
    if any(f"bridge.{k}" in pack for k in (
            "scope_read", "scope_write", "scope_ops",
            "pair_scope_read_note",
            "pair_scope_write_note",
            "pair_scope_ops_note")):
        checks[f"old_cap_keys_{code}"] = False
print(",".join(k for k, v in checks.items() if not v))
PYEOF
) || ord309="python-error"
[ -z "$ord309" ] && ok "CC309 五组重组在位" \
  || bad "CC309 缺项：$ord309"
