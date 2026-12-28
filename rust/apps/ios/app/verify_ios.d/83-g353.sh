# verify_ios 分段 83：组 [353] 扩展主页段序
# （2026-12-28 改判：极简重构后旧副标题/
# 天气已安装行/商店件数行退役，旧锁锚点
# 失效曾假绿；现锁段序 + 天气行/路由零
# 残留 + 插件/后台任务入口在位）。
echo "[353] 扩展主页段序（负对照：段序错位/天气行回潮/入口缺席即红）"
ord353=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
bridge = code("MomentBridgeSettings.swift")
cg = bridge[bridge.index("private var controlGroup"):]
cg = cg[:cg.index("private var pageContainerW")]
order = [cg.index(x) for x in (
    "heroCard", "securityCard",
    "permissionGrid", "pluginSection",
    "advancedSection")]
checks = {
  "section_order": order == sorted(order),
  "no_weather_row": all(x not in bridge for x in (
      '"settings.weather"', "openSub(.weather)",
      "WeatherView()", "case weather")),
  "entry_rows": bridge.count("SetRow(") >= 3
      and "openSub(.plugins)" in bridge
      and "openSub(.status)" in bridge
      and "openSub(.diag)" in bridge,
  "size": len(open("MomentBridgeSettings.swift")
              .read().split("\n")) <= 1001,
}
bad = [k for k, v in checks.items() if not v]
print(",".join(bad))
PYEOF
)
[ -z "$ord353" ] && ok "CC353 扩展主页段序在位（无天气行）" \
  || bad "CC353 缺项：$ord353"
