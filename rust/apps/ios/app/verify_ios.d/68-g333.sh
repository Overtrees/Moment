# verify_ios 分段 68：组 [333]（首页/编辑/
# 页内查找，2026-12-26）。负对照：取消置顶
# 回「取消」、归组回 createdAt、pinnedAt
# 消失、撤销菜单自动关、查找入口/Cmd+F/
# 匹配折叠/跳转消失即红。
echo "[333] 首页编辑查找（负对照：旧词/旧归组/查找退役即红）"
ord333=$(python3 - <<'PYEOF'
import json
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
derive = strip("MomentHomeDerive.swift")
persist = strip("MomentLibraryPersist.swift")
panels = strip("MomentEditorViewPanels.swift") + strip("MomentEditorFindBar.swift")  # SZ216 拆分合读
content = strip("MomentEditorViewContent.swift")
view = strip("MomentEditorView.swift")
zh = json.load(open("../../web/lang/zh-CN.json"))
checks = {
  "unpin_word": zh.get("action.unpin") == "取消置顶",
  "bucket_updated": "bucketDate: Date { updatedDate }"
      in derive,
  "pinned_at": 'raw["pinnedAt"]' in persist,
  "undo_keep_open": "editor.undo()" in panels
      and "editor.redo()" in panels,
  "find_entry": "editor.find" in panels
      and "showFind" in panels,
  "find_cmd_f": 'keyboardShortcut("f"' in view,
  "find_match": "widthInsensitive" in panels
      and "findMatches" in panels
      and "findUnitKey" in panels,
  "find_jump": "findTargetKey" in content
      and "scrollTo(unitKey" in content,
  "guide_find": "Cmd+F" in zh.get(
      "guide.s1_body", ""),
}
bad = [k for k, v in checks.items() if not v]
print("CC333 FAIL " + ",".join(bad) if bad
      else "CC333 OK")
PYEOF
)
if [ "$ord333" = "CC333 OK" ]; then
  ok "CC333 取消置顶/更新归组/pinnedAt/查找匹配跳转"
else
  bad "CC333 首页编辑查找漂移：$ord333"
fi
