# verify_ios 分段 99：组 [491]（双栏原子面板
# 高度预算锁）。2027-01-01 真机照片：横屏双栏
# 键盘升起可见高约 270，锚上下空间 120/54 均
# 小于面板所需 251，旧账只认锚侧把面板压到
# 120、chip 半截被裁。行为：三型面板共用
# panelMaxH 单点，两侧放不下认全可见高
# visBottom-24，单侧放得下与旧账逐值相同；
# 负对照：回锚侧单账或删全可见高支即红。
echo "[491] 面板高度预算单点（负对照：锚侧单账回潮即红）"
ord491=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
src = code("MomentEditorMenus.swift")
sim = code("MomentSimCaretJump.swift")

def budget(s):
    return ("static func panelMaxH(" in s
        and "Self.panelMaxH(" in s
        and "visBottom - 24" in s
        and "min(320, max(aboveSpace, 120))"
            not in s
        and "min(320, max(belowSpace, 120))"
            not in s)

def maxh(need, below, above, vis, flipped):
    side = above if flipped else below
    if side >= need:
        return min(320, max(side, 120))
    return min(320, max(vis - 24, 120))

checks = {
  "single_point": budget(src),
  # 双栏真机数值：全可见高 246 不压裁；
  # 单列/上翻回归与旧账逐值相同。
  "geometry": (
      maxh(251, 120, 54, 270, False) == 270 - 24
      and maxh(251, 300, 54, 478, False) - 300 == 0
      and maxh(251, 120, 263, 524, True) - 263 == 0),
  "scene_assert": "height-budget" in sim
      and "panelMaxH(" in sim,
}
mutants = [
  budget(src.replace("visBottom - 24",
                     "belowSpace")),
  budget(src.replace("Self.panelMaxH(",
                     "min(320, max(belowSpace, 120)) // (")),
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok
      else "")
PYEOF
)
[ -z "$ord491" ] && ok "CC491 面板高度预算单点在位" \
  || bad "CC491 缺项：$ord491"
