# verify_ios 分段 91：组 [361] 锁定过渡优化
# 批二 iOS（2026-12-27）：揭示门/正文同
# 220ms easeOut offset6、解锁取消 toast、
# 菜单预建推迟一帧；立即锁定关毕交叉
# 160ms 门全亮；菜单冻结快照关毕再翻状
# 态、首次说明锁定前确认 alert/toast 不
# 叠；多选验证中固定槽转圈+整栏禁用+勾
# 选冻结、卡面 200ms crossfade、旧快照不
# 落锁；锁定图背景不等待派生并行备妥；
# 门面红字预留一行+180ms 淡入、验证钮
# 150ms 切换。负对照：任一旧值/旧路回潮
# （toast/同拍翻/快照落锁/等待派生）即红。
echo "[361] 锁定过渡批二iOS（负对照：toast回潮/同拍翻/快照落锁/等派生即红）"
ord361=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
lock = code("MomentNoteLock.swift")
eview = code("MomentEditorView.swift")
eui = code("MomentEditorUI.swift")
app = code("MomentApp.swift")
multi = code("MomentHomeMultiSelect.swift") + code("MomentHomeMultiSelectActions.swift")
grid = code("MomentHomeGrid.swift")
host = code("MomentEditorTransitionHost.swift")
menu = lock[lock.index("var noteLockMenuRow"):]
menu = menu[:menu.index("extension ListView")]
apply_seg = lock[lock.index("private func applyLock"):]
gate = lock[lock.index("struct NoteLockGateView"):]
gate = gate[:gate.index("struct NoteLockPrivacyShieldView")]
checks = {
  # 揭示同 220/offset6、解锁无 toast、预建一帧。
  # 改判（批三）：减动效三元 0.12:0.22 认值
  # 不认 duration 前缀；done_unlocked 只许
  # announcement 播报、toast 回潮仍红。
  "reveal": eview.count("0.22") >= 2
      and eview.count("? 0.12 :") >= 3
      and ".offset(y: 6)" in eview
      and ".offset(y: -6)" in eview
      and 'announce(Lang.t("lock.done_unlocked"))'
          in lock
      and 'showSuccess(\n                Lang.t("lock.done_unlocked"))'
          not in lock
      and "successHaptic(src: src)" in lock
      and eview.count("DispatchQueue.main.async {") >= 2
      and "if !ui.menuBuilt { ui.menuBuilt = true }"
          in eview,
  # 立即锁定：关毕 220 后交叉 160、门全亮。
  "lock_now_cross": "lockGateCrossfade" in eui
      and "ui.lockGateCrossfade" in eview
      and "? 0.12 : 0.16" in eview
      and menu.count("deadline: .now() + 0.22") >= 2
      and "lockGateCrossfade = true" in menu,
  # 菜单冻结：showMenu=false 在翻 locked 前、
  # verifying 关毕才复位；首次确认在验证前。
  "menu_freeze_first": menu.index("ui.showMenu = false")
      < menu.index("editor.locked = target")
      and menu.index("confirmFirstLockIfNeeded")
      < menu.index(".authenticate(")
      and "noteFirstLockIfNeeded" not in lock
      and "firstConfirmPending" in app
      and "resolveFirstConfirm" in app
      and '"lock.first_body"' in app,
  # 多选验证中：固定槽转圈+整栏禁用+勾选冻。
  "multi_verifying": ".frame(width: 20, height: 20)"
          in multi
      and "ProgressView()" in multi
      and ".disabled(multiSelect.lockVerifying)"
          in multi
      and "guard !lockVerifying else { return }" in multi
      and "!active, !lockVerifying" in multi
      and "multiSelect.lockVerifying = true" in lock,
  # 卡面 200 crossfade + 旧快照不落锁。
  "card_flip_snapshot":
      "duration: 0.20" in grid
      and "value: masked" in grid
      and grid.count(".transition(.opacity)") >= 2
      and "library.memos.first(" in apply_seg
      and "var it = memo" not in apply_seg
      and "confirmFirstLockIfNeeded" in apply_seg,
  # 锁定图背景不等待、并行备妥记账。
  "bg_parallel": "via=lock-nowait" in host
      and "via=lock-parallel" in host
      and "isUnlocked(editor.item.id)" in host
      and host.index("via=lock-nowait")
      < host.index("bgPrepTimeoutMs))"),
  # 门面防跳：预留一行+180 淡入、钮 150 切换。
  "gate_no_jump": ': " ")' in gate
      and "duration: 0.18" in gate
      and gate.count("duration: 0.15") >= 2
      and gate.count(".transition(.opacity)") >= 2,
  "size": len(open("MomentNoteLock.swift")
              .read().split("\n")) <= 1001,
}
bad = [k for k, v in checks.items() if not v]
print(",".join(bad))
PYEOF
)
[ -z "$ord361" ] && ok "CC361 锁定过渡批二iOS在位" \
  || bad "CC361 缺项：$ord361"
