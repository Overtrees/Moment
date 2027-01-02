# verify_ios 分段 99：组 [520] preview
# 非天气源（2027-01-02 线3）：recent/
# pinned/todo 认小组件内容快照只读（锁定
# 篇发布面排除不露标题）、字段 title/
# excerpt/detail/count/checked、版式
# list/hero/compact 与 widget 同名同义、
# 无数据空态/坏声明降级不显、勾选只呈现
# 不触发、双端解释器同式。负对照：源/字
# 段/版式回退、快照直读改库读、勾选加
# Button、锁定过滤摘除即红。
echo "[520] preview非天气源双端解释器（负对照：回潮即红）"
ord520=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
layout = code("MomentBridgePluginConfigLayout.swift")
skel = code("MomentBridgePluginSkeleton.swift")
form = code("MomentBridgePluginConfigForm.swift")
detail = code("MomentBridgePluginDetail.swift")
chan = code("MomentLiveStyle.swift")
panel = open("../../web/plugin-host/panel.js").read()
cfgjs = open("../../web/plugin-host/config.js").read()
sign = open("../../../../bridge/plugins/sign-plugin.mjs").read()

def schema_ok(c):
    return all(x in c for x in [
        '"weather", "recent", "pinned", "todo"',
        '"title", "excerpt"',
        '"count", "checked"',
        '"list", "hero", "compact"',
        'fieldsBySource[source]',
        'allowed.contains(f)',
        '"bridge.widget_\\(source)_empty"',
        'decl.source != "weather"',
        'notePreviewBody'])

def note_ok(s, ch):
    seg = s[s.find("extension PluginPreviewCard"):]
    return all(x in seg for x in [
        "WidgetSnapshotStore.read(",
        "snapshotKey(decl.source)",
        "snap.rows.isEmpty",
        "decl.emptyExplicit",
        '"checkmark.circle.fill"',
        'decl.layout == "hero"',
        'decl.layout == "compact"',
        'decl.layout == "stacked"']) \
        and "Button" not in seg \
        and "filter { !$0.locked }" in ch \
        and "filter { $0.pinned && !$0.locked }" in ch \
        and 'where !memo.locked && memo.id != "guide"' in ch

def wiring_ok(f, d):
    return "manifest.preview?.source" in f \
        and '== "weather"' in f \
        and "manifest.config.isEmpty" in f \
        and "manifest.preview != nil" in d

def web_ok(p, c, s):
    return all(x in c for x in [
        "function previewDecl",
        "function previewRows",
        "m.locked !== true",
        'm.id === "guide"']) \
        and "notePreviewHtml" in p \
        and p.count("data-preview-source") == 2 \
        and "return previewCardHtml(m);" in p \
        and "PREVIEW_SOURCES" in s \
        and "validatePreview(manifest)" in s

checks = {
  "schema": schema_ok(layout),
  "note": note_ok(skel, chan),
  "wiring": wiring_ok(form, detail),
  "web": web_ok(panel, cfgjs, sign),
  "caps": all(
      len(open(p).read().split("\n")) - 1 <= 1000
      for p in ["MomentBridgePluginConfigLayout.swift",
                "MomentBridgePluginSkeleton.swift",
                "MomentBridgePluginConfigForm.swift",
                "MomentBridgePluginDetail.swift"]),
}
mutants = [
  schema_ok(layout.replace(
      '"weather", "recent", "pinned", "todo"',
      '"weather"', 1)),
  schema_ok(layout.replace(
      '"list", "hero", "compact"',
      '"list"', 1)),
  note_ok(skel.replace(
      "WidgetSnapshotStore.read(",
      "Library.shared.read(", 1), chan),
  note_ok(skel, chan.replace(
      "filter { !$0.locked }", "filter { true }", 1)),
  wiring_ok(form, detail.replace(
      "manifest.preview != nil", "false", 1)),
  web_ok(panel, cfgjs.replace(
      "m.locked !== true", "true", 1), sign),
  web_ok(panel.replace(
      "data-preview-source", "data-x", 1),
      cfgjs, sign),
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok else "")
PYEOF
) || ord520="pyfail"
[ -z "$ord520" ] && ok "CC520 preview非天气源双端在位" \
  || bad "CC520 缺项：$ord520"
