# verify_ios 分段 51：组 [316]（iOS 26 持续
# 处理+实况呈现锁）。负对照：取消后翻成功、
# 过期重复断、呈现终态与执行终态分叉、后台
# 冒充登记、通配 identifier 未登记、五语缺键
# 即红。
echo "[316] 持续处理取消即断/过期恰一次/呈现同源（负对照：取消翻成功、后台冒充登记即红）"
ord316=$(python3 - <<'PYEOF'
import json
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
<<<<<<< HEAD
cont = strip("MomentContinuedProcessing.swift")
host = strip("MomentBridgePluginHost.swift")
disp = strip("MomentBridgeTools.swift")
attrs = strip("MomentLiveOpsAttributes.swift")
widget = strip("MomentLiveOpsWidget.swift")
tail = open("build-app2.d/10-tail.sh").read()
core = open("build-app2.d/01-core.sh").read()
=======
card = strip("MomentExportSharePreview.swift")
panel = strip("MomentExportPanel.swift")
view = strip("MomentEditorView.swift")
app = strip("MomentApp.swift")
model = strip("MomentEditorModelDragExport.swift")
ui = strip("MomentEditorUI.swift")
>>>>>>> feat/share-card-image
langs = {}
for code in ("zh-CN", "zh-TW", "en-US",
             "ja-JP", "ko-KR"):
    langs[code] = json.load(open(
        "../../web/lang/%s.json" % code))
checks = {
<<<<<<< HEAD
  # 纯核心：取消恰一次、取消后 finish 恒失败、
  # 心跳 90% 封顶、进度单调钳制
  "core_cancel_once":
      "mutating func cancel() -> Bool" in cont
      and "case .cancelled:" in cont
      and "state = .finished(false)" in cont
      and "total * 9 / 10" in cont,
  # 登记面：iOS26 门+前台门+动态 register+
  # strategy fail+拒降级记行
  "register_gates":
      "#available(iOS 26.0" in cont
      and "reason=not-foreground" in cont
      and "reason=unsupported-os" in cont
      and "BGContinuedProcessingTaskRequest" in cont
      and "request.strategy = .fail" in cont
      and "reason=submit-failed" in cont,
  # 过期单点断：expirationHandler->expire->
  # onCancel+实况收口
  "expire_cuts":
      "task.expirationHandler" in cont
      and "onCancel?()" in cont
      and "CONTINUED expired" in cont,
  # 插件面：begin/finish/progress 三挂点+
  # 取消后 call/ui 全拒 plugin_cancelled
  "plugin_hooks":
      "MomentContinuedProcessing" in host
      and "session.cancel()" in host
      and host.count('"plugin_cancelled"') >= 2
      and "kind: .plugin" in host,
  # MCP 长操作面：begin/finish 同挂点
  "mcp_hooks":
      "MomentContinuedProcessing" in disp
      and "kind: .bridgeOp" in disp,
  # 呈现同源：finish 入参即实况 result+后台
  # 通知尊重偏好
  "presentation_same_source":
      "result: ok ? .ok : .failed" in cont
      and "MomentLiveOps.notifyEnabled" in cont
      and 'case plugin = "plugin"' in attrs
      and "case .plugin:" in widget,
  # plist 通配+构建清单+五语键
  "plist_build_lang":
      "com.canopies.moment.continued.*" in tail
      and "MomentContinuedProcessing.swift" in core
      and all("liveops.continued_plugin" in d
              and "liveops.cancelled" in d
              for d in langs.values()),
=======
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
>>>>>>> feat/share-card-image
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
<<<<<<< HEAD
[ -z "$ord316" ] && ok "CC316 持续处理+实况呈现在位" \
=======
[ -z "$ord316" ] && ok "CC316 分享内容卡双通道在位" \
>>>>>>> feat/share-card-image
  || bad "CC316 缺项：$ord316"
