# verify_ios 分段 65：组 [330]（状态优先四面
# 批锁：拓展主页/高级页/指南/权限页）。负对
# 照：合成状态退三行、权限调整直断无确认、
# 商店不自动拉/侧载回主区/开发者模式回插件
# 页、队列空态消失、调用无来源、详情图标
# 分叉、分类色回原始色、胶囊双档、通知实况
# 合键、指南回三组/编号胶囊/图标包裹、权限
# 8 项出请求钮即红。
echo "[330] 状态优先四面（负对照：退三行/直断/合键/三组/包裹/8项请求即红）"
ord330=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
ext = strip("MomentBridgeExtUX.swift")
adv = strip("MomentBridgeAdvanced.swift")
setv = strip("MomentBridgeSettings.swift") + strip("MomentBridgeExtUX.swift") + strip("MomentBridgeAdvanced.swift")
plug = strip("MomentBridgePluginSettings.swift") + strip("MomentBridgeExtUX.swift")
store = strip("MomentBridgePlugin.swift")
guide = strip("MomentUserGuide.swift")
perm = strip("MomentPermissions.swift")
permv = strip("MomentPermissionsView.swift")
live = strip("MomentLiveOps.swift")
cont = strip("MomentContinuedProcessing.swift")
checks = {
  "status_synth": "BridgeStatusSummary" in ext
      and "heroCard" in setv
      and "permissionGrid" in setv
      and "confirmAdjust" in setv
      and "disconnectAndRevoke()" in setv,
  "store_auto": "refreshIndex" in store
      and "indexFailed" in plug
      and "categoryChips" in plug
      and "showOtherInstall" in plug
      and "developerMode" not in plug.split(
          "timeoutBanner")[0].split("body")[1]
      if "body" in plug else False,
  "toast_detail_icon": "showToast" in plug
      and "iconSymbol: m.iconSymbol" in ext
      and "pluginBadge(symbol: data.iconSymbol"
          in ext
      and ".indigo" not in ext
      and "opacity(0.14)" not in ext
      and "opacity(0.14)" not in plug,
  "advanced_five": all(k in adv for k in (
          "statusGroup", "adv_automation",
          "adv_notify_group", "adv_records",
          "adv_developer", "runningSessions",
          "cancelSession", "failedOnly",
          "confirmDevMode")),
  "notify_live_split": "livePrefKey" in live
      and "migrateNotifyPrefs" in live
      and "notificationAuthStatus" in live
      and "cancelSession" in cont,
  "guide_four": "guide.g4_title" in guide
      and "searchResults" in guide
      and "GuideCatalog.faq" in guide
      and "initialAnchor" in guide
      and "RoundedRectangle" not in guide
      and "%02d\", index" not in guide,
  # 血统改判（2026-12-27 融合差项批，锁351）：
  # 三组呈现退役，设置面只留应用权限三行。
  "perm_three": "activeKinds" in perm
      and "unusedKinds" in perm
      and "unusedSection" not in permv
      and "userWordKey" in perm
      and "summaryCard" in permv
      and "split_line" in permv,
  "perm_unused_no_request":
      "!PermKind.unusedKinds.contains(kind)"
          in permv,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord330" ] && ok "CC330 状态优先四面在位" \
  || bad "CC330 缺项：$ord330"
