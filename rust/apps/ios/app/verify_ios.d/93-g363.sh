# verify_ios 分段 93：组 [363] 锁定过渡优化
# 批三 iOS 一致性（2026-12-27）：双端反馈等
# 价（解锁无 toast、触感+announcement；锁定
# /移除/立即锁定成功 toast+播报）、导出免二
# 次定档（会话 30s/票据 60s/后台失效）与备
# 份/定删取消保留确认面、取消静默失败分型
# （userFallback/notInteractive 归取消、生物
# 识别不可用归 unavailable 不误报失败）、无
# 障碍（已解锁入 label 认 aria_unlocked、图
# 标 accessibilityHidden 统一）、减动效（门/
# 遮屏/toast 120ms 纯淡、toast 常态 160ms
# easeOut 去 spring 位移）、菜单锁形 lock/
# lock.open 分态且立即锁定同形。负对照：解
# 锁 toast 回潮/取消误报/确认面先关/已解锁
# 回 hint/spring 位移回潮/立即锁定异形即红。
echo "[363] 锁定过渡批三一致性（负对照：解锁toast回潮/取消误报/确认先关/spring回潮即红）"
ord363=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
lock = code("MomentNoteLock.swift")
diag = code("MomentDiag.swift")
eview = code("MomentEditorView.swift")
grid = code("MomentHomeGrid.swift")
panels = code("MomentEditorViewPanels.swift")
multi = code("MomentHomeMultiSelect.swift")
backup = code("MomentSettingsBackup.swift")
recycle = code("MomentRecycleBin.swift")
def seg(s, a, b):
    i = s.find(a)
    if i < 0:
        return ""
    j = s.find(b, i + len(a))
    return s[i:j if j >= 0 else len(s)]
unlock_seg = seg(lock, "func unlock(",
                 "func verifyForExport")
gate_seg = seg(lock, "struct NoteLockGateView",
               "struct NoteLockPrivacyShieldView")
menu_seg = seg(lock, "var noteLockMenuRow",
               "extension ListView")
toast_seg = seg(diag, "struct FailToastOverlay",
                "final class DiagLog")
menuitem_seg = seg(panels, "func menuItem(",
                   "extension EditorView")
notice_seg = seg(multi, "if multiLockedCount > 0",
                 "if multiSelect.sheetStage == .format")
backup_seg = seg(backup, "if isExport,",
                 "ui.confirmExport = false\n"
                 "                            ui.confirmImport")
checks = {
  # 解锁反馈等价 Web：无 toast、触感保留、
  # 成功 announcement 播报 done_unlocked。
  "unlock_feedback": "showSuccess" not in unlock_seg
      and "successHaptic" in unlock_seg
      and "FailToast.announce" in unlock_seg
      and '"lock.done_unlocked"' in unlock_seg,
  # 成功播报单点：announce 发 announcement，
  # showSuccess 同拍播报（锁定/移除/立即锁
  # 定/导出完成全经此点）。
  "success_announce": "static func announce" in diag
      and "notification: .announcement" in diag
      and "Self.announce(message)" in diag,
  # 取消静默分型：userFallback/notInteractive
  # 归取消不误报失败，生物识别不可用归
  # unavailable，消费方取消支静默无 toast。
  "cancel_types": all(x in lock for x in (
      "LAError.userFallback",
      "LAError.notInteractive",
      "LAError.biometryNotAvailable",
      "LAError.biometryNotEnrolled",
      "case .cancelled, .busy"))
      and lock.count("case .cancelled, .busy") >= 4,
  # 导出免二次定档注账：会话 30s/票据 60s/
  # 后台失效/失败保留阶段（356 同锁，本组
  # 认定档不回退）。
  "export_skip": all(x in lock for x in (
      "addingTimeInterval(60)",
      "timeIntervalSince($0) <= 30",
      "ticket invalidate",
      "retained stage=")),
  # 备份取消保留态：含锁定先验证、确认面
  # 验证后才关、取消保留 diag、验证中禁用。
  "backup_retained": all(x in backup for x in (
      "backupLockVerifying",
      "LOCK backup retained",
      "func runBackupExport",
      ".disabled(ui.backupLockVerifying)"))
      and "verifyForLockedAction" in backup_seg
      and "runBackupExport()" in backup,
  # 定删取消保留态同族：确认面不先关。
  "purge_retained": all(x in recycle for x in (
      "purgeLockVerifying",
      "LOCK purge retained",
      ".disabled(ui.purgeLockVerifying)")),
  # 已解锁入 label（aria_unlocked），hint
  # 只留遮蔽预告、hint_unlocked 不回潮。
  "unlocked_label": '"lock.aria_unlocked"' in grid
      and '"lock.hint_unlocked"' not in grid
      and '"lock.hint_open"' in grid,
  # 图标 accessibilityHidden 统一：门返回/
  # 锁形/验证槽、菜单图标/chevron、toast
  # 图标/转圈、多选预告图标/转圈。
  "icons_hidden": gate_seg.count(
          "accessibilityHidden(true)") >= 3
      and menuitem_seg.count(
          "accessibilityHidden(true)") >= 2
      and toast_seg.count(
          "accessibilityHidden(true)") >= 2
      and notice_seg.count(
          "accessibilityHidden(true)") >= 2,
  # 减动效：门三支 120ms 纯淡（reduceMotion
  # 认 0.12）、遮屏单源 120ms、toast 减动
  # 120/常态 160 easeOut 且 spring/位移零
  # 残留于 toast 段。
  "reduce_motion": "shieldFadeDuration = 0.12" in lock
      and eview.count("reduceMotion") >= 2
      and "0.12" in eview
      and "? 0.12 : 0.16" in toast_seg
      and ".transition(.opacity)" in toast_seg
      and ".spring" not in toast_seg
      and ".move(edge:" not in toast_seg
      and ".offset(y:" not in toast_seg,
  # 菜单锁形分态：锁定 lock/移除 lock.open，
  # 立即锁定同形 lock（lockFill 异形不回潮
  # 于菜单段）。
  "menu_lock_shapes": "Icons.lockOpen" in menu_seg
      and menu_seg.count("icon: Icons.lock,") >= 1
      and "Icons.lockFill" not in menu_seg,
  "size": len(open("MomentNoteLock.swift")
              .read().split("\n")) <= 1001,
}
bad = [k for k, v in checks.items() if not v]
print(",".join(bad))
PYEOF
)
[ -z "$ord363" ] && ok "CC363 锁定过渡批三一致性在位" \
  || bad "CC363 缺项：$ord363"
