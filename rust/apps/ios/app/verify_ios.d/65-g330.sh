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
ext = strip("MomentBridgeExtUX.swift") + strip("MomentBridgePluginDetail.swift") + strip("MomentBridgePluginSettings.swift") # 线N合读随详情拆分
adv = strip("MomentBridgeAdvanced.swift")
setv = strip("MomentBridgeSettings.swift") + strip("MomentBridgeExtUX.swift") + strip("MomentBridgeAdvanced.swift")
plug = strip("MomentBridgePluginSettings.swift") + strip("MomentBridgePluginStoreFilter.swift") + strip("MomentBridgeExtUX.swift")
store = strip("MomentBridgePlugin.swift") + strip("MomentBridgePluginIndexPage.swift")  # 改判血统（2026-12-31 真分页）：refreshIndex 迁分页状态机分册，读面随迁
guide = strip("MomentUserGuide.swift")
perm = strip("MomentPermissions.swift")
permv = strip("MomentPermissionsView.swift")
live = strip("MomentLiveOps.swift") + strip("MomentLiveOpsNotify.swift")  # 改判血统（2026-12-31 汇合拆分）：通知偏好/授权迁 LiveOpsNotify 分册，读面随迁
cont = strip("MomentContinuedProcessing.swift")
checks = {
  "status_synth": "BridgeStatusSummary" in ext
      and "heroCard" in setv
      and "permissionGrid" in setv
      and "confirmAdjust" in setv
      and "disconnectAndRevoke()" in setv,
  "store_auto": "refreshIndex" in store
      and "indexFailed" in plug
      and "storeFilterCard" in plug
      and "otherInstallGroup" in plug
      and "if store.developerMode" in plug
      # 2026-12-27 改判：开发模式移插件页
      # 已安装组下（原负对照回插件页即红作
      # 废，用户裁定归位）。
      and "developerGroup" in plug
      and plug.find("installedGroup")
          < plug.find("developerGroup"),
  "toast_detail_icon": "showToast" in plug
      and "iconSymbol: m.iconSymbol" in ext
      and "pluginBadge(symbol: data.iconSymbol"
          in ext
      and ".indigo" not in ext
      and "opacity(0.14)" not in ext
      and "opacity(0.14)" not in plug,
  # 后台任务四组（开发者组迁插件页，
  # adv_developer/confirmDevMode 认 plug）。
  "advanced_five": all(k in adv for k in (
          "statusGroup", "adv_automation",
          "adv_notify_group", "adv_records",
          "runningSessions",
          "cancelSession", "failedOnly"))
      and "adv_developer" in plug
      and "confirmDevMode" in plug
      and "developerGroup" not in adv,
  "notify_live_split": "livePrefKey" in live
      and "migrateNotifyPrefs" in live
      and "notificationAuthStatus" in live
      and "cancelSession" in cont,
  "guide_four": "guide.g4_title" in guide
      and "searchResults" in guide
      and "GuideSkeleton.faqBlocks" in guide
      and "initialAnchor" in guide
      and "RoundedRectangle" not in guide
      and "%02d\", index" not in guide,
  # 血统改判（2026-12-27 19:43，锁368）：
  # 摘要卡正在被使用+AI描述保留，权限请求
  # 组只留未授权+已声明2。
  # 分期二改判：全集认声明表（授权组+已声
  # 明组表行），旧三集合零残留。
  "perm_full": "static let table: [PermItem]" in perm
      and "group: .declared" in perm
      and "activeKinds" not in perm
      and "unused: true" in perm
      and "grantKinds" not in perm
      and "declaredKinds" not in perm
      and "unusedKinds" not in perm
      and "unusedSection" not in permv
      and "userWordKey" in perm
      and "summaryCard" in permv
      and '"perm.group_request"' in permv
      and '"perm.group_declared"' in permv
      and '"perm.split_line"' in permv
      and '"perm.in_use_title"' in permv
      and "showBridge" not in permv,
  "perm_unused_no_request":
      "hasRequestSurface && !unused" in perm
      and "item.showsRequest(status)" in permv,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord330" ] && ok "CC330 状态优先四面在位" \
  || bad "CC330 缺项：$ord330"
