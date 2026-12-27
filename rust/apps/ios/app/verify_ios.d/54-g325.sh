# verify_ios 分段 54：组 [325]（分享内容卡
# 双通道锁）。负对照：摘要截取越界/恰界误加
# 省略号、来源标识缺失、图标 emoji 化或符号
# 字面散落、文件通道被内容卡顶替、行描述漏
# 标题/摘要/排版图/来源任一或回内部话、图
# 片双载缺失、图片失败阻断文本、卡图回 HTML
# 缩略带编辑铬面/居中裁切/标题重复、徽章回
# CARD 长字截断、卡面色值散写即红。
echo "[325] 分享内容卡摘要边界/来源在位/干净渲染无铬面/标题一次/徽章图标/图片双载回落/文件通道回归（负对照：越界、缺来源、铬面、裁切、标题重复、徽章截断、顶替文件、双载缺失即红）"
ord325=$(python3 - <<'PYEOF'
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
_share = model[model.index("func shareCardImage("):]
share_fn = _share[:_share.index("func exportPDF")]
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
      and len(langs[c]["export.card_detail"]) <= 48
      and not any(w in langs[c]["export.card_detail"]
          for w in ("已填好", "直接分享", "ready to share", "そのまま共有", "바로 공유", "预填", "預填", "拉起", "通道",
                    "LPLinkMetadata", "CARD",
                    "prefill", "channel"))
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
      "editor.shareCardImage(" in panel
      and "ui.shareCardText = text" in panel
      and "if let image" not in panel
      and "completion(image)" in share_fn,
  # 干净渲染：内容卡路绝不引导出 HTML 文档/
  # 预览缩略（编辑页眉 chrome 零入卡）、无
  # aspect-fill 居中裁切（scale 认 min 全图
  # 入框）、深浅认导出模式、Diag 记真值；
  # HTML 文件通道预览渲染器仍在位不误伤
  "clean_render_no_chrome":
      "ExportHtml" not in share_fn
      and "ExportSharePreviewRenderer" not in share_fn
      and "thumbnail" not in share_fn
      and "thumbnail" not in card
      and "ExportChrome" not in card
      and "let scale = min(" in card
      and "let scale = max(" not in card
      and "dark: ctx.dark" in share_fn
      and '"EXPORT share card image="' in share_fn
      and "src=export" in share_fn
      and "ExportSharePreviewRenderer.render("
          in model,
  # 标题一次：卡面标题单绘点、正文复述标题
  # 段在 cardSections 摘除、摘要/正文两段不
  # 重复（正文认首段之后段落）
  "title_once":
      card.count("drawText(\n                title,")
          == 1
      and "collapsed(first) == normTitle" in card
      and "paras.removeFirst()" in card
      and "paras.dropFirst()" in card
      and "summary: sections.summary" in panel
      and "body: sections.body" in panel,
  # 截断优雅：字素簇上限+界回退+省略号、
  # 绘制框高认行高整倍+尾截断（不切行中间）
  "graceful_truncation":
      "cardBodyLimit = 900" in card
      and "cardSummaryLimit = 110" in card
      and "prefix(cardBodyLimit)" in card
      and ".byTruncatingTail" in card
      and ".truncatesLastVisibleLine" in card
      and "font.lineHeight" in card,
  # 字形不截断：内容卡行认 ExportGlyph.card
  # 自绘字形（2026-12-27 格式字形重设计，
  # Web 同行 export-card 同口径）、无 CARD
  # 长字徽章、行档槽同宽、五语标签键齐
  # （字形无字长面，五语同形）
  "badge_icon_no_truncate":
      "glyph: .card" in panel
      and 'badge: "CARD"' not in panel
      and "ExportFormatIcon(glyph: glyph)" in panel
      and "IconToken.row.slotSize(" in panel
      and all("export.card" in d
              for d in langs.values()),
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
[ -z "$ord325" ] && ok "CC325 分享内容卡双通道在位" \
  || bad "CC325 缺项：$ord325"
