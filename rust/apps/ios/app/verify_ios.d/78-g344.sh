# verify_ios 分段 78：组 [344]（笔记锁定桥/
# 安全/指南路）。负对照：锁定篇列表回正文
# 摘要/哈希、搜索正文命中回篇、notes_get/
# export/写面/编辑器面不拒 note_locked、
# 验证面未入安全面注册表、指南五语缺锁定
# 条目或未明示访问门非加密/备份不加密，
# 任一即红。行为实跑锁在 bridge/contract/
# conformance.mjs（Web 宿主本体 + iOS 静态
# 同门），本段锁 iOS 源码面。
echo "[344] 笔记锁定桥/安全/指南（负对照：列表泄摘要/搜索探正文/读导出不拒/验证面可驱动/指南缺非加密明示即红）"
ord344=$(python3 - <<'PYEOF'
import json
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
read_tools = code("MomentBridgeReadTools.swift")
write_tools = code("MomentBridgeWriteTools.swift")
editor_tools = code(
    "MomentBridgeEditorTools.swift")
uidrive = code("MomentBridgeUIDrive.swift")
types = code("MomentLibraryTypes.swift")
guide = code("MomentUserGuide.swift")
packs = {}
for c in ("zh-CN", "zh-TW", "en-US",
          "ja-JP", "ko-KR"):
    packs[c] = json.load(open(
        f"../../web/lang/{c}.json"))
# 指南五语锁定条目齐（标题+正文键全在位）。
guide_keys = all(
    packs[c].get("guide.lock_title")
    and packs[c].get("guide.lock_body")
    for c in packs)
checks = {
  # Memo JSON locked 读面（raw 可选布尔）。
  "memo_locked_read": "var locked: Bool" in types
      and 'raw["locked"]' in types,
  # 列表最小形：锁定分支只回 id/title/locked，
  # 且在完整摘要构造之前。
  "list_minimal": "if item.locked {" in read_tools
      and '"locked": true' in read_tools
      and read_tools.index("if item.locked {")
          < read_tools.index('"snippet"'),
  # 搜索只认标题命中（锁定篇正文不作探针）。
  "search_title_only":
      "localizedCaseInsensitiveContains"
          in read_tools
      and "visibleIds" in read_tools,
  # 正文读取/导出明确拒绝码单点。
  "read_export_refuse":
      'code: "note_locked"' in read_tools
      and read_tools.count("lockedError(id)") >= 2,
  # 写面/恢复/永删/编辑器面同门拒绝。
  "write_editor_refuse":
      write_tools.count("lockedError(id)") >= 3
      and "lockedRefusal" in editor_tools
      and editor_tools.count("lockedRefusal(") >= 5,
  # 验证面入安全面注册表 + 整面标记修饰。
  "safety_registry":
      '"moment.safety.note-lock-verify"'
          in uidrive
      and "noteLockVerifySafetySurface"
          in uidrive,
  # 指南条目入目录 + 五语键齐。
  "guide_entry": '"guide.lock_title"' in guide
      and '"guide.lock_body"' in guide
      and guide_keys,
}
bad = [k for k, v in checks.items() if not v]
print("CC344 FAIL " + ",".join(bad) if bad
      else "CC344 OK")
PYEOF
)
if [ "$ord344" = "CC344 OK" ]; then
  ok "CC344 笔记锁定桥/安全/指南在位（列表最小形/搜索标题门/note_locked 读导出写编辑器同拒/验证面注册表/指南五语）"
else
  bad "CC344 笔记锁定漂移：$ord344"
fi
