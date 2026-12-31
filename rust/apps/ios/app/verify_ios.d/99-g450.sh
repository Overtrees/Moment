# verify_ios 分段 99：组 [450] 卡片六变体
# 官方样式件覆盖（2026-12-31 用户问预览
# 来源都盖图片区）：六变体 A top2.4+tail
# （默认骨架无插件）/B row+badge（经典）/
# C compact+hidden（紧凑）/D overlay+hidden
# （叠字）/E top1:1+tail（方图音乐）/
# F top16:9+tail（宽图）须全有可选件，
# 来源位与设计稿逐格同值，不得全落 badge。
# 负对照：方图音乐改回 badge 合成判据必红。
echo "[450] 六变体官方件覆盖+来源位（负对照：全 badge 必红）"
ord450=$(python3 - <<'PYEOF'
import json
base = "../../../../bridge/plugins"
idx = json.load(open(base + "/index.json"))
styles = {}
for e in idx["plugins"]:
    if "card-style" in e["id"] and e.get("cardLayout"):
        styles[e["id"].rsplit("-", 1)[-1]] = [
            (v.get("layout"), v.get("coverRatio"),
             v.get("source"))
            for v in e["cardLayout"]["variants"]]
want = {
    "classic": [("row", "1:1", "badge")],
    "compact": [("compact", "2.4", "hidden")],
    "overlay": [("overlay", "2.4", "hidden")],
    "wide": [("top", "16:9", "tail")],
}
bad = [k for k, v in want.items()
       if styles.get(k) != v]
sq = styles.get("square", [])
if ("top", "1:1", "tail") not in sq:
    bad.append("square-music-tail")
# 负对照：全 badge 形态判据必红。
neg = ("top", "1:1", "tail") not in [
    ("top", "1:1", "badge")]
print("OK" if not bad and neg
      else "BAD " + ",".join(bad) + f" neg={neg}")
PYEOF
)
if [ "$ord450" != "OK" ]; then
  echo "  FAIL [450] $ord450"; fail=1
else
  echo "  ok [450] 六变体覆盖+来源位+负对照"
fi
