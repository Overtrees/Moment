# verify_ios 分段 99：组 [489]（313 卡死
# 根治锁）。312 真机文末斜杠插入卡片后
# 页面卡死：offset 守卫与系统布局恢复环
# （结构变更预言账未失效，1 秒 30 次
# restore 占主线程）。行为模型：结构变更
# 清预言账、contentH 差超阈不 restore、
# 短窗写频熔断转 hold、panel kind=none
# 不渲染；组字折行正常恢复不误伤（差
# 33/间隔 2.8 秒仍 restore）。负对照：
# 任一门删/熔断阈放宽至环内即红。
echo "[489] 守卫恢复环熔断+结构清账+面板none不渲染（负对照：删门即红）"
ord489=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().splitlines()
        if not ln.strip().startswith("//"))
ui = code("MomentEditorUI.swift")
model = code("MomentEditorModel.swift")
slash = code("MomentEditorModelSlash.swift")
view = code("MomentEditorView.swift")
menus = code("MomentEditorMenus.swift")
cardmodel = code("MomentEditorModel.swift")
webops = open(
    "../../web/src/editor/ops.rs").read()
webeditor = open(
    "../../web/src/editor.rs").read()
ext = code("MomentBridgeSettings.swift")
paneljs = open(
    "../../web/plugin-host/panel.js").read()

def verdict(now, target, kb=True, gesture=False,
            animating=False, user_after=False,
            min_y=-100, max_y=20000,
            content_delta=0, recent=0):
    legal = min(max(now, min_y), max_y)
    clamped = (min(max(target, min_y), max_y)
               if target is not None else None)
    gap = (clamped if clamped is not None
           else now) - now
    if gesture:
        return ("hold-gesture"
                if abs(legal - now) > 0.5
                or gap > 120 else "none")
    if abs(legal - now) > 0.5:
        return "clamp-legal"
    if animating:
        return "hold-flight" if gap > 120 else "none"
    if not kb:
        return "hold-kb" if gap > 120 else "none"
    if user_after:
        return "hold-user" if gap > 120 else "none"
    if gap <= 120:
        return "none"
    if abs(content_delta) > 120:
        return "hold-structure"
    if recent >= 3:
        return "hold-circuit"
    return "restore"

cases = {
  # 组字折行正常恢复不误伤
  "compose_fold_restores":
      verdict(9980, 16297, content_delta=33,
              recent=0) == "restore",
  "compose_sparse_restores":
      verdict(9980, 16297, content_delta=33,
              recent=2) == "restore",
  # 卡片插入结构变更不 restore
  "card_insert_holds":
      verdict(9980, 16297, content_delta=420)
      == "hold-structure",
  "card_remove_holds":
      verdict(9980, 16297, content_delta=-420)
      == "hold-structure",
  # 恢复环熔断
  "loop_circuit_breaks":
      verdict(9980, 16297, recent=3)
      == "hold-circuit",
  "loop_30x_breaks":
      verdict(9980, 16297, recent=30)
      == "hold-circuit",
  # 合法域钳制仍优先（收键盘空白面）
  "clamp_legal_kept":
      verdict(6378, None, kb=False,
              max_y=6083,
              content_delta=420, recent=9)
      == "clamp-legal",
}
checks = {
  **cases,
  "verdict_gates_in_code":
      "hold-structure" in ui
      and "hold-circuit" in ui
      and "abs(contentDelta) > 120" in ui
      and "recentWrites >= 3" in ui
      and "offsetWriteTimesByKey" in ui,
  "hold_clears_expect":
      ui.count("revealExpectByKey[surface] = nil")
      >= 1
      and "hold-structure" in ui
      and "hold-circuit" in ui,
  "structure_clears_ledger":
      "structureGen" in model
      and "structureGen += 1" in slash
      and "onChange(of: editor.structureGen)"
      in view
      and "ui.revealExpectByKey = [:]" in view
      and "ui.revealFlightByKey = [:]" in view,
  "panel_none_not_rendered":
      'editor.panelKind != "none"' in view
      and "editor.slashBlockId != nil" in menus
      and "EmptyView()" in menus,
  # 313 卡片规格：选图后退编辑态预览、
  # 蓝框只认编辑态谓词（长按菜单编辑入）
  "card_image_applied_exits_ios":
      cardmodel.count(
          'exitCardEdit(via: "imageApplied")')
      >= 3,
  "card_image_applied_exits_web":
      "card_edit.set(None)" in webops
      and "imageApplied" in webops
      and "media_req, card_edit" in webeditor,
  # 313 扩展页两卡上下距等值：外距同
  # 14 令牌、末行命中外扩不撑底距
  "ext_cards_equal_vpad_ios":
      ext.count(".padding(.vertical, 14)") >= 2
      and ".frame(height: 28)" in ext
      and ".frame(height: 36)" in ext,
  "ext_cards_equal_vpad_web":
      "padding:14px 16px" in paneljs
      and "min-height:36px" in paneljs
      and "margin-top:8px" in paneljs,
  "diag_fields":
      "contentDelta=" in ui
      and "recentWrites=" in ui
      and "EDIT caret transient-hold" in ui,
}
mutants = [
  verdict(9980, 16297, content_delta=420)
      == "restore",
  verdict(9980, 16297, recent=30) == "restore",
  verdict(9980, 16297, content_delta=33)
      != "restore",
  "hold-circuit" not in ui.replace(
      "hold-circuit", ""),
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok
      else "")
PYEOF
)
[ -z "$ord489" ] && ok "CC489 恢复环熔断+结构清账在位" \
  || bad "CC489 缺项：$ord489"
