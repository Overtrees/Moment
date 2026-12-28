# verify_ios 分段 108：组 [390] 指南内容块
# 骨架化（2026-12-28 分期四：contentBlocks
# 声明表双端同组序、块型 entry/gesture/faq、
# 色调入表、未知块跳过留痕 src=skeleton）。
# 负对照：色调/副题/FAQ switch 回潮、Web
# guide_icon_color 回潮、双端组序漂移、
# FAQ 锚点悬空、块 id 重复即红。
echo "[390] 指南内容块骨架（负对照：switch回潮/组序漂移即红）"
ord390=$(python3 - <<'PYEOF'
import re
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
ios = code("MomentUserGuide.swift")
web = open("../../web/src/guide.rs").read()
def groups(text, pat):
    return re.findall(pat, text)
ios_groups = groups(ios, r'titleKey: "(guide\.g\d_title)"')
web_groups = groups(web, r'title_key: "(guide\.g\d_title)"')
ios_ids = re.findall(r'kind: "(?:entry|gesture)",\s*\n?\s*id: "([^"]+)"', ios)
faq_ids = re.findall(r'kind: "faq", id: "([^"]+)"', ios)
web_anchors = re.findall(r'entry\("([^"]+)"', web)
checks = {
  "ios_table": "static let contentBlocks" in ios
      and "static let faqBlocks" in ios
      and "skeletonVersion = 1" in ios,
  "ios_dispatch": 'case "entry", "gesture":' in ios
      and "noteUnknownBlock" in ios
      and "src=skeleton" in ios,
  "ios_no_switch": "entryColor" not in ios
      and "guideSubText" not in ios
      and "faqText" not in ios
      and "GuideCatalog" not in ios,
  "ios_tone_in_table": ios.count("tone: .") >= 20
      and "entry.tone.color" in ios,
  "web_table": "const CONTENT_BLOCKS" in web
      and "gesture_blocks()" in web
      and "GESTURE_ROWS" in web,
  "web_no_switch": "guide_icon_color" not in web
      and "block.tone" in web
      and "unknown_block" in web
      and "src=skeleton" in web,
  "group_order": ios_groups == web_groups
      and len(ios_groups) == 4,
  "ids_unique": len(ios_ids) == len(set(ios_ids))
      and len(web_anchors) == len(set(web_anchors)),
  "faq_anchored": bool(faq_ids)
      and all(i in ios_ids for i in faq_ids),
  # Web 平台锚 uidrive-diag 对 iOS ui-drive
  # （既有平台差入表保留），余锚须同集。
  "anchors_shared":
      set(web_anchors) - {"uidrive-diag"}
      <= set(ios_ids),
}
for k, v in checks.items():
    print(k + "=" + ("1" if v else "0"))
PYEOF
)
if printf '%s\n' "$ord390" | grep -qv '=1$'; then
  bad "390 指南内容块骨架锁未过：$ord390"
else
  ok "390 指南contentBlocks双端同组序/块型分发/色调入表"
fi
