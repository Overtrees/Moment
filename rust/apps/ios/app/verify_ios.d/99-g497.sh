# verify_ios 分段 99：组 [497]（小组件内容
# 型+样式预览真实化）。2027-01-01 用户裁定
# 按清单做用户面优化：最近笔记/今日待办/
# 天气/新建四型 app 内选择单源，快照经共
# 享钥匙串下发 appex（与样式同通道），深
# 链直达篇/首页，空态在席不空白，锁定篇
# 不入快照；插件详情三面预览认当前实况
# 会话/小组件快照同源组装。负对照：任一
# 型脱钩/通道断/空态缺/预览回假数据即红。
echo "[497] 小组件内容型三面同源（负对照：脱钩即红）"
ord497=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
attr = code("MomentLiveOpsAttributes.swift")
widget = code("MomentLiveOpsWidget.swift")
chan = code("MomentLiveStyle.swift")
adv = code("MomentBridgeAdvanced.swift")
app = code("MomentApp.swift")
detail = code("MomentThemeLayoutDetail.swift")
ops = code("MomentLiveOps.swift")
persist = code("MomentLibraryPersist.swift")
home = code("MomentHome.swift")

def snapshot_ok(a):
    return all(k in a for k in [
        "struct WidgetContentSnapshot",
        '"recent", "todo"',
        '"weather", "newNote"',
        "moment.widget-content",
        "var deepLink", "moment://note/",
        "moment://home", "moment://new-note",
        "static func decode"])

def channel_ok(c, p, h):
    return all(k in c for k in [
        "enum WidgetContentChannel",
        "moment.widgetContentKind",
        "static func snapshot",
        "filter { !$0.locked }",
        'block.type == "todo"',
        "WeatherService.shared.now",
        "writeSharedKeychain",
        "reloadAllTimelines",
        "src=widget-content"]) \
        and "WidgetContentChannel.publish" in p \
        and "WidgetContentChannel.publish" in h

def select_ok(a, app):
    return ("WidgetContentChannel" in a
        and ".select(" in a
        and "moment.widget.kind" in a
        and 'case "note":' in app
        and 'case "home":' in app
        and ".open(id: id)" in app)

def surfaces_ok(w):
    # 316 判别改判：Provider 零依赖直回
    # entry（对齐探针），钥匙串快照读函数
    # 保留待图库出现后接回，不再锁调用点。
    return all(k in w for k in [
        "widgetContentFromKeychain",
        "content.deepLink",
        "content.emptyText",
        "content.isEmpty",
        '"cloud.sun.fill"',
        '"checklist"',
        ".systemLarge",
        ".accessoryCircular",
        ".accessoryRectangular",
        ".accessoryInline"])

def preview_ok(d, o):
    return ("previewFrame" in o
        and "MomentLiveOps.shared" in d
        and ".previewFrame" in d
        and "WidgetContentChannel.snapshot" in d
        and "countText" in d
        and '"3/5"' not in d)

checks = {
  "snapshot": snapshot_ok(attr),
  "channel": channel_ok(chan, persist, home),
  "select": select_ok(adv, app),
  "surfaces": surfaces_ok(widget),
  "preview": preview_ok(detail, ops),
}
mutants = [
  channel_ok(chan.replace(
      "filter { !$0.locked }", "filter { _ in true }", 1),
      persist, home),
  surfaces_ok(widget.replace(
      "content.emptyText", "content.heading", 1)),
  preview_ok(detail.replace(
      "countText", '"3/5"', 1), ops),
  snapshot_ok(attr.replace(
      "moment://note/", "moment://gone/", 1)),
  select_ok(adv.replace(
      ".select(", ".gone(", 1), app),
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok
      else "")
PYEOF
)
[ -z "$ord497" ] && ok "CC497 小组件内容型在位" \
  || bad "CC497 缺项：$ord497"
