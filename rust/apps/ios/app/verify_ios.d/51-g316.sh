# verify_ios 分段 51：组 [316]（分享内容卡
# 双通道锁）。负对照：摘要截取越界/恰界误加
# 省略号、来源标识缺失、图标 emoji 化或符号
# 字面散落、文件通道被内容卡顶替、行描述回
# 旧文案/内部话或丢品牌调性即红。
echo "[316] 分享内容卡摘要边界/来源在位/文件通道回归（负对照：越界、缺来源、顶替文件、描述回旧即红）"
ord316=$(python3 - <<'PYEOF'
import json, re
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
card = strip("MomentExportSharePreview.swift")
panel = strip("MomentExportPanel.swift")
view = strip("MomentEditorView.swift")
app = strip("MomentApp.swift")
langs = {}
for code in ("zh-CN", "zh-TW", "en-US",
             "ja-JP", "ko-KR"):
    langs[code] = json.load(open(
        "../../web/lang/%s.json" % code))
checks = {
  # 摘要边界：上限单源、越界截断加省略号、
  # 恰界不加（guard > 上限才截）
  "excerpt_bound":
      "excerptLimit = 140" in card
      and "collapsed.count > excerptLimit" in card
      and "prefix(excerptLimit)" in card
      and '+ "…"' in card,
  # 来源在位：prefill 恒拼来源段、面板传
  # share.source、五语键齐
  "source_present":
      '"— " + source' in card
      and 'Lang.t(\n                                "share.source")' in panel.replace(" ", " ")
      or ('"share.source"' in panel
          and '"— " + source' in card),
  "lang_keys": all(
      "export.card" in d
      and "export.card_detail" in d
      and "share.source" in d
      and "Moment" in d["share.source"]
      for d in langs.values()),
  # 行描述品牌调性：「让这一刻被看见」五语
  # 同调性，旧文案（标题摘要来源已填好类）与
  # 内部话回潮即红，一句短注
  "card_detail_user_facing": all(
      all(w in langs[c]["export.card_detail"]
          for w in words)
      and len(langs[c]["export.card_detail"]) <= 48
      and not any(w in langs[c]["export.card_detail"]
          for w in ("已填好", "直接分享",
                    "ready to share", "そのまま共有",
                    "바로 공유", "预填", "預填",
                    "拉起", "通道", "LPLinkMetadata",
                    "CARD", "prefill", "channel"))
      for c, words in {
          "zh-CN": ("这一刻", "被看见"),
          "zh-TW": ("這一刻", "被看見"),
          "en-US": ("moment", "be seen"),
          "ja-JP": ("瞬間", "目に"),
          "ko-KR": ("순간", "닿도록"),
      }.items()),
  # 图标令牌非 emoji：认 Icons.noteText 单源、
  # 无符号名字面散落、无 emoji 字面
  "icon_token":
      "Icons.noteText" in card
      and '"note.text"' not in card
      and not re.search(
          r"[\U0001F300-\U0001FAFF☀-➿]", card),
  # 预览元数据：标题+图标 provider、subject
  # 认标题（社交预填面）
  "link_metadata":
      "LPLinkMetadata" in card
      and "meta.iconProvider" in card
      and "subjectForActivityType" in card,
  # 文件通道回归：ShareSheet 裸 URL 与三格式
  # 行不变、内容卡独立 sheet 并列
  "file_channel_intact":
      "activityItems: [item]" in app
      and "ui.shareURL = url" in panel
      and "ShareCardSheet(title: title" in view
      and "ui.shareCardTitle = resolved" in panel,
  # 摘要认块纯文本单源，不自研文本抽取
  "excerpt_source":
      "EditorModel.plainText(of: $0)" in panel
      and "ShareCardCore.excerpt(" in panel,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord316" ] && ok "CC316 分享内容卡双通道在位" \
  || bad "CC316 缺项：$ord316"
