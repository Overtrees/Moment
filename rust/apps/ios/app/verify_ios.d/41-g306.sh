# verify_ios 分段 41：组 [306]（合入时与 MCP 锁 [303] 撞号顺延）（使用指南+手势合并锁）。
echo "[306] 使用指南入口/分节/手势合并/空态一次性提示（负对照：手势独立页回潮/指南节缺失/提示无条件常驻即红）"
ord306=$(python3 - <<'PYEOF'
import os
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
g = strip("MomentUserGuide.swift")
st = strip("MomentSettings.swift")
checks = {
  "guide_entry": 'nav.open(.guide)' in st
      and '"guide.title"' in st,
  "guide_sections": all(
      f'"guide.s{i}_title"' in g for i in range(1, 8)),
  "gestures_merged": '"gestures.swipe_name"' in g
      and not os.path.exists("MomentSettingsGestures.swift")
      and "GesturesView" not in st,
  "hint_once": "guide.hintDismissed" in g
      and "GuideHintRow" in strip("MomentHomeGridEmpty.swift"),
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord306" ] && ok "CC306 使用指南在位" \
  || bad "CC303 缺项：$ord306"
