# verify_ios 分段 94：组 [364] 隐私遮屏收窄
# （2026-12-27 用户裁定）：仅锁定篇正文在屏
# （编辑页会话已解锁、会话集非空）切后台才
# 遮；首页/设置/其他页不遮；回前台待自动验
# 证标记同门。Web 同口径 shield_worthy 已在
# 过渡批二落地，本组只锁 iOS 单点。负对照：
# raiseShield 摘守卫/待验证回无条件置位即红。
echo "[364] 遮屏收窄（负对照：守卫摘除/无条件置位即红）"
ord364=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
lock = code("MomentNoteLock.swift")
scene = lock[lock.index("func noteScenePhase"):]
raise_ = lock[lock.index("private func raiseShield"):]
raise_ = raise_[:raise_.index("\n}")]
checks = {
  # 纯判定单源：会话非空才值得升屏。
  "worthy": "static func shieldWorthy" in lock
      and "sessionCount > 0" in lock,
  # 升屏单点守卫先于 privacyShield 置位，
  # inactive/background/@unknown 三路同门。
  "raise_guard":
      "shieldWorthy" in raise_
      and raise_.index("shieldWorthy")
          < raise_.index("privacyShield = true")
      and scene.count("raiseShield()") >= 3,
  # 待自动验证标记认同一判定，不无条件置位。
  "pending_gate":
      "pendingBackgroundAutoVerify = Self.shieldWorthy"
          in scene
      and "pendingBackgroundAutoVerify = true"
          not in scene,
}
bad = [k for k, v in checks.items() if not v]
print(",".join(bad))
PYEOF
)
[ -z "$ord364" ] && ok "CC364 遮屏收窄在位" \
  || bad "CC364 缺项：$ord364"
