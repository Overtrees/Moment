# verify_ios 分段 90：组 [360] 锁定过渡优化
# 批一 iOS（2026-12-27）：①authEpoch 代次防
# 护——切后台/离开重锁递增、authenticate 成
# 功落账前校验不符转 stale 丢弃记 Diag（会
# 话入集/导出票据/批量落锁同经此门）；②图
# 片页压栈不重锁——重锁挂宿主 endSession 真
# 正离开（pop 到根/替换），编辑页 onDisap-
# pear 两路零重锁，看图返回保持会话；③自动
# 验证等 push 落定——onAppear 不即弹、挂
# settleTick 落定门、落定 +60ms 再验证；④回
# 前台遮屏单时钟——120ms 淡完再触发验证、
# 不与淡出同拍。负对照：代次校验摘除/重锁
# 回 onDisappear/onAppear 即弹/遮屏回 160 同
# 拍即红。
echo "[360] 锁定过渡批一（负对照：代次摘除/压栈重锁/即弹/同拍即红）"
ord360=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
lock = code("MomentNoteLock.swift")
eview = code("MomentEditorView.swift")
host = code("MomentEditorTransitionHost.swift")
auth = lock[lock.index("func authenticate"):]
auth = auth[:auth.index("\n    func unlock")]
relock = lock[lock.index("func relock"):]
relock = relock[:relock.index("\n    func noteScenePhase")]
scene = lock[lock.index("func noteScenePhase"):]
scene = scene[:scene.index("\n    private func raiseShield")]
endsess = host[host.index("private func endSession"):]
auto = eview[eview.index("func autoUnlockIfGated"):]
auto = auto[:auto.index("\n    var body")]
checks = {
  # ①代次：捕获/比对/stale/Diag 决策行齐，
  # 后台与重锁双递增点，stale 消费同取消
  # 静默（导出/守卫/菜单/批量四 switch）。
  "epoch_gate": all(x in auth for x in (
      "let epochAtStart = authEpoch",
      "epochAtStart != authEpoch",
      "LOCK auth discard epoch",
      "result = .stale"))
      and "authEpoch += 1" in relock
      and "authEpoch += 1" in scene
      and lock.count(
          "case .cancelled, .busy, .stale") >= 4
      and "case .stale:" in eview,
  # ②压栈不重锁：编辑页零 editor-leave 重
  # 锁，真离开单点在宿主 endSession 且先于
  # closeSession；图片页仍经宿主 push。
  "image_no_relock":
      'src: "editor-leave"' not in eview
      and 'src: "editor-leave"' in endsess
      and endsess.index("relock(")
          < endsess.index("closeSession")
      and "pushViewController(ivc" in host,
  # ③落定门：onAppear 认 settleTick>0 才排、
  # settleTick 落定拍同排、+60ms 常数单源、
  # 排程延迟到拍复查遮屏/在飞。
  "settle_gate": all(x in eview for x in (
      "if editor.settleTick > 0",
      ".onChange(of: editor.settleTick)",
      ".gateSettleDelayMs"))
      and "static let gateSettleDelayMs = 60"
          in lock
      and ".milliseconds(afterMs)" in auto
      and "lockSession.privacyShield" in auto
      and ".onAppear { autoUnlockIfGated() }"
          not in eview,
  # ④遮屏单时钟：120ms 常数单源、淡出动画
  # 与卸载同认、回前台验证延迟认淡完拍。
  "shield_clock":
      "static let shieldFadeDuration = 0.12"
          in lock
      and scene.count("Self.shieldFadeDuration")
          >= 2
      and "duration: 0.16" not in scene
      and ".shieldFadeDuration * 1000" in eview,
  "size": len(open("MomentNoteLock.swift")
              .read().split("\n")) <= 1001,
}
bad = [k for k, v in checks.items() if not v]
print(",".join(bad))
PYEOF
)
[ -z "$ord360" ] && ok "CC360 锁定过渡批一在位" \
  || bad "CC360 缺项：$ord360"
