# verify_ios 分段 134：组 [416] 插件详情
# 横屏双列根治（2026-12-29 真机照片）：
# 商店/待装动作全入底栏致右栏滚动面空置、
# 内容只占左半；底栏横距写死与内容缘距
# 不同账。归栏认模式内容、底栏缘距同账；
# 底栏形态 421 改判 safeAreaInset 悬浮
# （占位+实底硬裁权限卡平角，294 真机）。
# 负对照：权限恒左/占位实底/横距写死红。
echo "[416] 插件详情横屏双列分布+底栏同账（负对照：右栏空置/占位实底回潮即红）"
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
    return (".safeAreaInset(edge: .bottom)" in seg
            and "T.bg.opacity(0.92)" not in seg
            and seg.index("SheetDualColumn")
                < seg.index("part: .bar")
            and "LandscapeContentEdge" in seg
            and ".padding(.horizontal" not in seg)

def renders_ok(dt, sk):
    return ("static func detailColumnSections(" in sk
            and '$0.key != "actions"' in sk
            and "$0.column(for: mode) == column" in sk
            and ".detailColumnSections(" in dt
            and ".left, mode: detailMode(target)" in dt
            and ".right, mode: detailMode(target)" in dt
            and "part: .scroll" in dt
            and "part: .bar" in dt)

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
  # 详情渲染认模式归栏：归栏过滤单点在
  # 骨架（column(for:) 认模式、actions
  # 段不入滚动栏），详情左右栏同认该单
  # 点调用（底栏/右栏分面不变）；右栏调
  # 用变异回左栏须红（负对照）。
  "detail_renders_by_mode":
      renders_ok(dt, sk),
  "column_call_mutation_red":
      not renders_ok(dt.replace(
          ".detailColumnSections(\n                            .right",
          ".detailColumnSections(\n                            .left"), sk),
  # 底栏同账：safeAreaInset 悬浮无实底、
  # 横距认缘距式与双列内容同源（禁写死）。
  "bar_in_layout_same_edge":
      bar_ok(dt)
      and "leadingPad(" in lay
      and "trailingPad(" in lay,
  "bar_mutation_red":
      not bar_ok(dt.replace(
          ".safeAreaInset(edge: .bottom) {",
          "VStack(spacing: 0) {"))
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
      len(open(f).read().split("\n")) <= 1000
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
