# verify_ios 分段 51：组 [316]（分享内容卡
# 双通道锁）。负对照：摘要截取越界/恰界误加
# 省略号、来源标识缺失、图标 emoji 化或符号
# 字面散落、文件通道被内容卡顶替、行描述漏
# 标题/摘要/排版图/来源任一或回内部话、图
# 片双载缺失、图片失败阻断文本、排版图非
# HTML 同源、卡面色值散写即红。
echo "[316] 分享内容卡摘要边界/来源在位/图片双载回落/文件通道回归（负对照：越界、缺来源、顶替文件、描述漏项、双载缺失即红）"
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
model = strip("MomentEditorModelDragExport.swift")
ui = strip("MomentEditorUI.swift")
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
  # 行描述用户向：五语均明说标题+摘要+排版
  # 图+来源已备好可直接分享，无内部话（预
  # 填/拉起/通道/LPLinkMetadata/CARD），一句
  "card_detail_user_facing": all(
      all(w in langs[c]["export.card_detail"]
          for w in words)
      and len(langs[c]["export.card_detail"]) <= 64
      and not any(w in langs[c]["export.card_detail"]
          for w in ("预填", "預填", "拉起", "通道",
                    "LPLinkMetadata", "CARD",
                    "prefill", "channel"))
      for c, words in {
          "zh-CN": ("标题", "摘要", "排版图", "来源"),
          "zh-TW": ("標題", "摘要", "排版圖", "來源"),
          "en-US": ("Title", "excerpt",
                    "layout image", "source"),
          "ja-JP": ("タイトル", "要約",
                    "レイアウト画像", "出典"),
          "ko-KR": ("제목", "요약",
                    "레이아웃 이미지", "출처"),
      }.items()),
  # 图标令牌非 emoji：认 Icons.noteText 单源、
  # 无符号名字面散落、无 emoji 字面
  "icon_token":
      "Icons.noteText" in card
      and '"note.text"' not in card
      and not re.search(
          r"[\U0001F300-\U0001FAFF☀-➿]", card),
  # 预览元数据：标题+卡图/图标 provider、
  # subject 认标题（社交预填面）
  "link_metadata":
      "LPLinkMetadata" in card
      and "meta.imageProvider" in card
      and "meta.iconProvider" in card
      and "subjectForActivityType" in card,
  # 文件通道回归：ShareSheet 裸 URL 与三格式
  # 行不变、内容卡独立 sheet 并列
  "file_channel_intact":
      "activityItems: [item]" in app
      and "ui.shareURL = url" in panel
      and "ShareCardSheet(" in view
      and "image: ui.shareCardImage" in view
      and "ui.shareCardTitle = resolved" in panel,
  # 摘要认块纯文本单源，不自研文本抽取
  "excerpt_source":
      "EditorModel.plainText(of: $0)" in panel
      and "ShareCardCore.excerpt(" in panel,
  # 图片双载：文本项与卡图并列入分享面、
  # 卡图先置位标题后触发、关闭清零
  "image_dual_load":
      "if let image { items.append(image) }" in card
      and "activityItems: items" in card
      and panel.index("ui.shareCardImage = image")
          < panel.index("ui.shareCardTitle = resolved")
      and "var shareCardImage: UIImage?" in ui
      and "ui.shareCardImage = nil" in view,
  # 失败回落：缩略缺失合成回 nil、面板完成
  # 回调不以 image 非空为呈面条件（文本恒呈）
  "image_fallback":
      "guard let thumbnail else { return nil }"
          in card
      and "editor.shareCardImage(" in panel
      and "ui.shareCardText = text" in panel
      and "if let image" not in panel,
  # 排版同源：HTML 导出文档+既有预览渲染器、
  # 深浅认导出模式、Diag 记 image/dark 真值
  "layout_source":
      "ExportHtml.document(" in model
      and "ExportSharePreviewRenderer.render("
          in model
      and "dark: ctx.dark" in model
      and '"EXPORT share card image="' in model
      and "src=export" in model,
  # 卡面令牌：深浅解析认 T 单源、无色值字面
  "card_tokens":
      all(t in card for t in (
          "T.bgUI", "T.contentBgUI",
          "T.textMainUI", "T.textSecondaryUI",
          "T.glassBorderUI", "Icons.noteText"))
      and "0x" not in card,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord316" ] && ok "CC316 分享内容卡双通道在位" \
  || bad "CC316 缺项：$ord316"
