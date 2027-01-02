# verify_ios 分段 99：组 [496]（灵动岛展开
# 态右侧空白根治）。2027-01-01 真机 313：
# 展开态只有左侧徽章、右侧空白。定因：岛
# 底恒黑不随明暗翻转，展开区标题/步名认
# .primary/.secondary、tint 认 dyn 浅色档，
# 浅色模式黑/深色压黑底不可见。行为：岛
# 面七区同认 islandDark 深色环境单点、展
# 开文字认 islandText/islandSecondary 白/
# 次白单源、四区内容在席；锁屏卡不挂深色
# 环境（明暗自适应）。负对照：任一区脱钩/
# 文字回 primary/secondary 即红。
echo "[496] 灵动岛展开四区可见（负对照：黑字压黑底回潮即红）"
ord496=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
widget = code("MomentLiveOpsWidget.swift")
attrs = code("MomentLiveOpsAttributes.swift")
ops = code("MomentLiveOps.swift")
# 岛面闭包段：dynamicIsland 起至文件内
# 小组件段前，锁屏卡段不在内。
island = widget.split("dynamicIsland: {", 1)[1] \
    .split("MomentHomeEntry", 1)[0] \
    if "dynamicIsland: {" in widget else ""
lock = widget.split("dynamicIsland: {", 1)[0]

def regions_ok(w):
    return all(k in w for k in [
        "DynamicIslandExpandedRegion(.leading)",
        "DynamicIslandExpandedRegion(.center)",
        "DynamicIslandExpandedRegion(.trailing)",
        "DynamicIslandExpandedRegion(.bottom)",
        "compactLeading:", "compactTrailing:",
        "minimal:"])

def dark_ok(w):
    return ("func islandDark()" in w
        and "environment(\\.colorScheme, .dark)" in w
        and w.count(".islandDark()") >= 7)

def text_ok(w):
    return ("static var islandText" in attrs
        and "static var islandSecondary" in attrs
        and "LiveOpStyle.islandText" in w
        # 次白两面：展开 center 步名 + bottom
        # 计数（旧第三面为哈希 detail 行，
        # 2027-01-02 4f53 去哈希整删）。
        and w.count("islandSecondary") >= 2
        # 标题认动态帧（2027-01-02 4f53：
        # 终态标题认首失败步帧标题、opTitle
        # 只回落），锁屏/展开 center 两面同认。
        and w.count("Text(s.title.isEmpty") >= 2
        and w.count("? a.opTitle : s.title") >= 2
        and "Text(s.stepLabel)" in w)

def lock_ok(l):
    return ".islandDark()" not in l

def diag_ok(o):
    return ("titleEmpty=" in o
        and "stepEmpty=" in o
        and "OPS live start" in o)

checks = {
  "regions": regions_ok(island),
  "dark": dark_ok(widget),
  "text": text_ok(widget),
  "lock": lock_ok(lock),
  "diag": diag_ok(ops),
}
mutants = [
  dark_ok(widget.replace(
      ".islandDark()", ".gone()", 3)),
  text_ok(widget.replace(
      "LiveOpStyle.islandText",
      ".primary", 1)),
  text_ok(widget.replace(
      "? a.opTitle : s.title",
      "? a.opTitle : a.opTitle")),
  text_ok(widget.replace(
      "islandSecondary", "gone", 1)),
  regions_ok(island.replace(
      "DynamicIslandExpandedRegion(.center)",
      "DynamicIslandExpandedRegion(.gone)", 1)),
  lock_ok(lock + ".islandDark()"),
  diag_ok(ops.replace("titleEmpty=", "gone=", 1)),
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok
      else "")
PYEOF
)
[ -z "$ord496" ] && ok "CC496 灵动岛展开四区深色环境+白字在位" \
  || bad "CC496 缺项：$ord496"
