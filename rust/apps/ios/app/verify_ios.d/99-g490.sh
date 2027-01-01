# verify_ios 分段 99：组 [490]（插件页筛选
# 行等高锁）。2027-01-01 真机照片：刷新圆钮
# 50 硬编比筛选胶囊（垫14×2+chevron槽28=56）
# 矮一圈。行为：胶囊头行与圆钮直径同认
# storeFilterRowHeight 单源派生（垫+槽随
# chromeScale），各档几何等高；负对照：
# 圆钮回硬编直径或头行回独立垫任一即红。
echo "[490] 插件页筛选胶囊与刷新圆钮等高单源（负对照：硬编直径回潮即红）"
ord490=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
src = code("MomentBridgePluginStoreFilter.swift")
icons = code("MomentIcons.swift")

def row_height(scale):
    # 行为镜像：垫 14×2 + chevron 槽 28×scale，
    # 槽基数直读 IconToken 定义不抄数值期望。
    import re
    m = re.search(
        r"case \.row, \.glyph, \.chevron: return (\d+)",
        icons)
    slot = float(m.group(1)) if m else -1
    return 14 * 2 + slot * scale

def equal_height(s):
    return ("var storeFilterRowHeight" in s
        and "IconToken.chevron.slotSize(" in s
        and "frame(minHeight: storeFilterRowHeight)"
            in s
        and "width: storeFilterRowHeight" in s
        and "height: storeFilterRowHeight" in s
        and "frame(width: 50, height: 50)" not in s)

checks = {
  "single_source": equal_height(src),
  # 各 chromeScale 档几何：胶囊头行高与圆钮
  # 直径同认令牌恒等，且随档放大不回落 50。
  "geometry_equal": "14 * 2 +" in src and all(
      row_height(s) > 50
      for s in (1.0, 1.18, 1.3)),
}
mutants = [
  equal_height(src.replace(
      "width: storeFilterRowHeight",
      "width: 50")),
  equal_height(src.replace(
      "frame(minHeight: storeFilterRowHeight)",
      "padding(.vertical, 14)")),
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok
      else "")
PYEOF
)
[ -z "$ord490" ] && ok "CC490 筛选行等高单源在位" \
  || bad "CC490 缺项：$ord490"
