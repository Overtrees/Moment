# verify_ios 分段 134：组 [416] 插件详情
# 横屏双列根治（2026-12-29 真机照片）：
# 商店/待装动作全入底栏致右栏滚动面空置、
# 内容只占左半；底栏横距写死与内容缘距
# 不同账、浮层压权限行。归栏认模式内容、
# 底栏入布局列占位+缘距同账。负对照：
# 权限恒左/底栏浮层/横距写死任一回潮红。
echo "[416] 插件详情横屏双列分布+底栏同账（负对照：右栏空置/浮层压内容回潮即红）"
ord416=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
sk = code("MomentBridgePluginSkeleton.swift")
dt = code("MomentBridgePluginDetail.swift")
lay = code("MomentSubpageLayout.swift")
tsv = open("../../../../scripts/sim_scenes.tsv").read()

def columns(mode):
    # 行为镜像：骨架归栏表（段→栏）。
    perm = "right" if mode in ("store", "pending") \
        else "left"
    scroll = ["enableConfig", "advanced"] \
        if mode == "installed" else []
    left = ["header"] + (["permissions"]
                         if perm == "left" else [])
    right = (["permissions"]
             if perm == "right" else []) + scroll
    return left, right

def bar_ok(src):
    seg = src.split("func detailSheet")[1] \
        .split("func detailSection")[0]
    return ("safeAreaInset" not in seg
            and "VStack(spacing: 0)" in seg
            and seg.index("SheetDualColumn")
                < seg.index("part: .bar")
            and "LandscapeContentEdge" in seg
            and ".padding(.horizontal" not in seg)

checks = {
  # 归栏单源：骨架 columnByMode 声明+
  # column(for:) 解析，商店/待装权限右栏。
  "column_by_mode":
      "columnByMode" in sk
      and ".store: .right" in sk
      and ".pending: .right" in sk
      and "func column(" in sk
      and "columnByMode[mode] ?? column" in sk,
  # 三模式双列分布：左右栏皆非空（右半
  # 无整片空白），单列序 header 先行。
  "both_columns_filled":
      all(columns(m)[0] and columns(m)[1]
          for m in ("installed", "store",
                    "pending"))
      and columns("pending") == (
          ["header"], ["permissions"])
      and columns("installed")[1] == [
          "enableConfig", "advanced"],
  # 详情渲染认模式归栏：左右栏同走
  # column(for:) 过滤、actions 段不入
  # 滚动栏（底栏/右栏分面不变）。
  "detail_renders_by_mode":
      "func detailColumnSections(" in dt
      and "column(for: detailMode(target))" in dt
      and dt.count("detailColumnSections(") == 3
      and '$0.key != "actions"' in dt
      and "part: .scroll" in dt
      and "part: .bar" in dt,
  # 底栏同账：入布局列占位零覆盖、横距
  # 认缘距式与双列内容同源（禁写死 20）。
  "bar_in_layout_same_edge":
      bar_ok(dt)
      and "leadingPad(" in lay
      and "trailingPad(" in lay,
  "bar_mutation_red":
      not bar_ok(dt.replace(
          "VStack(spacing: 0)",
          ".safeAreaInset(edge: .bottom) {"))
      and not bar_ok(dt.replace(
          "LandscapeContentEdge",
          "SubpageTier.sheetPadH //")),
  # matrix 形态景消费面含详情/骨架文件，
  # diff 触及即跑 matrix 三形态。
  "matrix_surfaces":
      tsv.count("MomentBridgePluginDetail") >= 3
      and tsv.count(
          "MomentBridgePluginSkeleton") >= 3,
  "size": all(
      len(open(f).read().split("\n")) <= 1001
      for f in ("MomentBridgePluginDetail.swift",
                "MomentBridgePluginSkeleton.swift")),
}
bad = [k for k, v in checks.items() if not v]
print("CC416 FAIL " + ",".join(bad) if bad
      else "CC416 OK")
PYEOF
)
if [ "$ord416" = "CC416 OK" ]; then
  ok "CC416 插件详情横屏双列根治在位"
else
  bad "CC416 缺项：$ord416"
fi
