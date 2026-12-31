# verify_ios 分段 66：组 [331]（设置族一致性
# + 图标令牌 + 指南内容/术语，2026-12-26）。
# 负对照：专用备份组件回潮、主页搜索消失、
# 危险无后果句、动作无 toast、图标散点封顶
# 回潮、chevron 文本形回潮、指南首条/分层
# 消失、备忘/拓展词回潮、五语关键数字不对齐
# 即红。图标裸值棘轮：设置族消费点
# min(f 封顶与文本 › 恒 0（只减不增）。
echo "[331] 设置族/图标/指南内容（负对照：专用组件/散点封顶/旧词回潮即红）"
ord331=$(python3 - <<'PYEOF'
import json, re
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
setall = "".join(strip(f) for f in (
    "MomentSettings.swift",
    "MomentSettingsAdvanced.swift",
    "MomentSettingsBackup.swift",
    "MomentSettingsLanguage.swift",
    "MomentDiagView.swift",
    "MomentRecycleBin.swift",
    "MomentUserGuide.swift"))
icons = strip("MomentIcons.swift")
tokens = strip("MomentTokens.swift")
guide = strip("MomentUserGuide.swift")
packs = {}
for c in ("zh-CN", "zh-TW", "en-US",
          "ja-JP", "ko-KR"):
    packs[c] = json.load(open(
        f"../../web/lang/{c}.json"))
# 关键数字五语对齐（指南内容锁）：26/768/1100/
# 27/30/24/50 须在对应键五语同现。
num_keys = {
    "guide.s2_body": ["26"],
    # 改判：双栏口径认 6.1 寸机型（旧
    # 768/1100 宽度档文案已整替）。
    "guide.s4_body": ["6.1"],
    "guide.s6c_body": [str(len(json.load(open("../../../../bridge/plugins/index.json"))["plugins"]))],  # 改判血统（2026-12-31 六变体补齐）：官方插件件数认 index 实算派生五语对齐，不抄字面
    "guide.recycle_body": ["30"],
    "guide.queue_body": ["24", "50"],
}
nums_ok = all(
    all(n in packs[c].get(k, "") for n in ns)
    for k, ns in num_keys.items() for c in packs)
# 结构对齐（改判 2026-12-27）：旧句末标点
# 计数锁标点不锁内容——ja/ko 分句写法使
# s4/s6b 差 4 而行/项结构与内容恒等。改锁
# guide 正文键五语行数 + 编号项数恒等
# （漏行/漏项即红；编号认行首「N.」非小
# 数，排除 6.1 行首、含 ko「1.「」形），
# 关键数字仍由 nums_ok 锁。
struct_ok = True
for k in packs["zh-CN"]:
    if not k.startswith("guide.") \
            or not k.endswith("_body"):
        continue
    lines = [packs[c].get(k, "").count("\n")
             for c in packs]
    items = [len(re.findall(r"(?m)^\d+\.(?!\d)",
             packs[c].get(k, "")))
             for c in packs]
    if len(set(lines)) > 1 \
            or len(set(items)) > 1:
        struct_ok = False
checks = {
  "components": all(k in setall for k in (
      "struct ToggleRow", "struct SettingsEmptyCard",
      "struct SettingsSearchField",
      "struct SettingsToast", "settingsToast("))
      and "struct BackupRow" not in setall
      and "struct BackupSectionTitle" not in setall,
  # 2026-12-27 改判：诊断/权限不入设置
  # 搜索，界面视觉入目录，diag.entry_sub
  # 退役清零。
  "home_search": "searchCatalog" in setall
      and "settings.search_placeholder" in setall
      and "diag.entry_sub" not in setall
      and 'id: "visual"' in setall
      and 'id: "diag"' not in setall
      # 改判（359 日志分类）：diag_summary
      # 退役，摘要认 diag.summary_detail。
      and "diag.summary_detail" in setall,
  "danger_toast": all(k in setall for k in (
      "backup.replace_consequence",
      "diag.rescue_consequence",
      "recycle.restored_toast",
      "diag.cache_cleared")),
  "icon_tokens": all(k in icons for k in (
      "enum IconToken",
      "case row, glyph, chevron, plugin, pluginDetail, empty, chrome",
      "func iconToken(", "struct RowChevron: View",
      "enum IconCategory"))
      and all(k in tokens for k in (
          "catOps", "catDiag", "catCreate",
          "catConnector")),
  "icon_ratchet": "min(f" not in setall
      and '"›"' not in setall
      and "PermGuideGlyph" not in setall
      and "chevronGlyph" not in setall,
  "guide_content": '"first"' in guide
      and "guide.level_beginner" in guide
      and "initialAnchor" in guide
      and nums_ok and struct_ok,
  "terminology": all(
      "备忘" not in v and "拓展" not in v
      for v in packs["zh-CN"].values())
      and "外掛" in "".join(
          packs["zh-TW"].values()),
}
bad = [k for k, v in checks.items() if not v]
print("CC331 FAIL " + ",".join(bad) if bad
      else "CC331 OK")
PYEOF
)
if [ "$ord331" = "CC331 OK" ]; then
  ok "CC331 设置族单源/图标令牌棘轮/指南内容数字行项结构/术语"
else
  bad "CC331 设置族/图标/指南内容漂移：$ord331"
fi
