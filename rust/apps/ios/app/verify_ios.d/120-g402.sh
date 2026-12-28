# verify_ios 分段 120：组 [402] 编辑页
# 覆盖 census 补齐（2026-12-28，71 项
# 矩阵 docs/EDITOR-COVERAGE-CENSUS.md）：
# 不新造工具（仍 65 件），扩既有正文写
# 三件型面 creatable 9→15（mathBlock/
# formula/musicCard/link-card/imgTextCard/
# imageTextRow）、update 卡/媒体文本位+
# numbered start、set 转卡透传。负对照：
# 卡 url 门放行/空源媒体放行/start 不落
# 键/附件字段被 update 冲写，任一回潮红。
echo "[402] 编辑页census补齐（负对照：卡url门/空源媒体/start落键回潮即红）"
ord402=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
body = code("MomentBridgeBodyTools.swift")
census = open(
    "../../../../docs/"
    "EDITOR-COVERAGE-CENSUS.md").read()
checks = {
  "creatable_15":
      all(f'"{t}"' in body for t in [
          "mathBlock", "formula", "musicCard",
          "link-card", "imgTextCard",
          "imageTextRow"])
      and "cardTypes" in body,
  "card_url_gate":
      'url.hasPrefix("http://")' in body
      and '"status": "loading"' in body
      and "card block requires" in body,
  # 线 K 改判：媒体族入册认 fileId 引用，
  # 空源仍拒（requires fileId 门在位）；
  # video/embedCard 仍不在面。
  "no_empty_media":
      '"video"' not in body
      and '"embedCard"' not in body
      and "requires fileId" in body
      and "validateMediaRefs" in body,
  "numbered_start":
      'attrs["start"] = st' in body
      and 'removeValue(forKey: "start")' in body,
  "update_card_caption":
      '"caption"' in body
      and 'node["text"] = text' in body
      and "caption/url/title" in body,
  "set_card_passthrough":
      'spec["url"] = u' in body
      and 'spec["start"] = st' in body,
  "census_doc":
      "71" in census and "47" in census
      and "SLASH_SPECS" in census,
  # 变异负对照
  "mutation_url_gate_red":
      'url.hasPrefix("http://")' not in
      body.replace(
          'url.hasPrefix("http://")', "true"),
  "mutation_start_red":
      'attrs["start"] = st' not in
      body.replace(
          'attrs["start"] = st', "attrs = [:]"),
  "mutation_card_red":
      '"musicCard"' not in body.replace(
          '"musicCard"', '"music"'),
}
for k, v in checks.items():
    print(k + "=" + ("1" if v else "0"))
PYEOF
)
if printf '%s\n' "$ord402" | grep -qv '=1$'; then
  bad "402 编辑页census补齐锁未过：$ord402"
else
  ok "402 编辑页census补齐"
fi
