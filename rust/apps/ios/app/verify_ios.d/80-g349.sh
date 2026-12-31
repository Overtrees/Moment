# verify_ios 分段 80：组 [349] 锁定卡面方案 A
# （2026-12-27 用户敲定）：单锁语言（标题前内
# 联锁标占布局格、右上角 overlay 锁零残留）、
# 封面斜纹面、骨架占位、meta 只留时间、已解
# 锁开锁形、双端同值。负对照：overlay 锁回
# 归/骨架摘除/标题不让位/双端任一面缺失即红。
echo "[349] 锁定卡面方案A（负对照：overlay锁回归/骨架缺失/标题不让位/双端缺面即红）"
ord349=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
grid = code("MomentHomeGrid.swift")
lock = code("MomentNoteLock.swift") + code("MomentNoteLockFace.swift")
rows = code("MomentHomeRows.swift")
web = code("../../web/src/list.rs")
recycle = code("../../web/src/recycle.rs")
css = open("../../web/styles/base.css").read()
checks = {
  # 单锁：overlay 锁零残留，内联徽标三卡型在位。
  # 改判血统（2026-12-31 noteCardLayout）：右上角
  # overlay 现为置顶 corner 圆点（非锁），判据收窄
  # 为 overlay 段内无锁徽标/锁图标，单锁判据不变。
  "single_lock": all(
      "NoteLockBadge" not in seg
      and "Icons.lock" not in seg
      for seg in [s[:400] for s in grid.split(
          "overlay(alignment: .topTrailing)")[1:]])
      and grid.count("NoteLockBadge(masked: masked)")
          >= 3
      and "struct NoteLockBadge" in lock,
  # 图文卡遮蔽态不双锁：封面中央锁为唯一锁，
  # 内联锁仅会话已解锁显（2026-12-27 真机图
  # 裁定，负对照双显回潮即红）。
  "cover_no_double": "memo.locked && !masked" in grid
      and "showLockBadge: !masked" in grid
      and "locked && !face.masked" in web
      and "locked && !face.masked" in recycle,
  # 标题让位：布局核心锁标区参与定额。
  "title_yield": "lockZone" in rows
      and "locked: memo.locked" in grid,
  # 封面斜纹面 + 玻璃圆（iOS/Web 同值）。
  "cover_face": "opacity(0.08)" in lock
      and "opacity(0.06)" in lock
      and "width: 44, height: 44" in lock
      and "lock-cover-orb" in web
      and "lock-cover-orb" in recycle
      and "repeating-linear-gradient(45deg" in css,
  # 骨架：方卡三条/行卡一条，双端在位。
  "skeleton": "bars: [0.92, 0.78, 0.54]" in grid
      and "bars: [0.46]" in grid
      and "lock-skel" in web
      and "lock-skel" in recycle
      and ".lock-skel-bar" in css,
  # meta 只留时间：遮蔽分支不拼摘要。
  "meta_time_only": "masked ? metaPrefix" in grid
      and "face.masked" in web,
  # 已解锁开锁形双端常显。
  "open_state": "Icons.lockOpen" in lock
      and "lock-open" in web
      and "lock-badge-open" in css,
}
bad = [k for k, v in checks.items() if not v]
print("NL349 FAIL " + ",".join(bad) if bad
      else "NL349 OK")
PYEOF
)
if [ "$ord349" = "NL349 OK" ]; then
  ok "NL349 锁定卡面方案A（单锁/标题让位/斜纹封面/骨架/meta只留时间/开锁态双端）"
else
  bad "NL349 锁定卡面方案A漂移：$ord349"
fi
