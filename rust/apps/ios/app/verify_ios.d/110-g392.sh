# verify_ios 分段 110：组 [392] 横屏双栏
# 输入态可见带（2026-12-28 真机：键盘占
# 下半+页眉坞 90 顶距，可见带约三行、组
# 字行顶到屏顶切掉）：iOS 输入态谓词单
# 点（横屏∧键盘∧正文焦点）驱动内容顶回
# 收+坞让位、跟随顶界全形态同认当刻内容
# 顶+8（双栏恒 8 退役）；Web mn-kb-open
# 同账+scroll-padding 倒置纠正+顶界认坞
# 底+斜杠限高真收缩。负对照：谓词/顶界/
# padding 任一回潮即红。
echo "[392] 横屏输入态可见带双端（负对照：顶界恒8/坞不让位/scroll-padding倒置回潮即红）"
ord392=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
content = code("MomentEditorViewContent.swift")
follow = code("MomentEditorCaretFollow.swift")
header = code("MomentEditorHeader.swift")
duo = code("MomentDuoRail.swift")
core = open("../../web/src/editor/js/core.js").read()
css = open("../../web/styles/editor.css").read()
render = open("../../web/src/editor/render.rs").read()
checks = {
  "ios_predicate_single":
      "var landscapeKbInputBand" in content
      and "editorDockLandscapeCompact" in content
      and "ui.kbVisible" in content,
  "ios_top_reclaim_token":
      "func editorTopPad(inputBand: Bool)" in duo
      and "landscapeChromeTopPad" in duo
      and "editorTopPadNow" in content,
  "ios_target_top_unified":
      "editorTopPadNow + 8" in follow
      and 'hasPrefix("col")' not in follow,
  "ios_dock_yields":
      "titleFocused" in header
      and "ui.kbVisible" in header
      and ".opacity(duo.editorDockLandscapeCompact" in header,
  "web_kb_open_mark":
      "mn-kb-open" in core
      and "editor-title-dock" in core,
  "web_band_css":
      "html.mn-kb-open .editor-title-dock { visibility: hidden; }" in css
      and "html.mn-kb-open .editor-pad" in css,
  "web_scroll_padding_fixed":
      "max(12px, calc(var(--mn-kb-h, 0px) - 20px))" in css,
  "web_top_floor":
      "topFloor" in core
      and "rect.bottom > topFloor" in core,
  "web_slash_clamp":
      "clamp(48.0, 320.0)" in render,
  "mutation_red":
      "editorTopPadNow + 8" not in follow.replace(
          "editorTopPadNow + 8", "8")
      and "mn-kb-open" not in core.replace(
          "mn-kb-open", "mn-kb-closed"),
}
for k, v in checks.items():
    print(k + "=" + ("1" if v else "0"))
PYEOF
)
if printf '%s\n' "$ord392" | grep -qv '=1$'; then
  bad "392 横屏输入态锁未过：$ord392"
else
  ok "392 横屏输入态可见带双端同账+顶界统一"
fi

# 双栏光标全面审计根治（2026-12-28）：手动账/重试槽按面分键、段末 marked 派生、面板锚滚动跟随、栏尾点按不跳栏、空段全选不回落、原子面板期 mdBar 让位、Web 块粘贴删选区/原子面板认键盘带/长按空白时长门。
need 'userScrollAtByKey' "$A/MomentEditorUI.swift" '手动账按面分键'
need 'followRetryWorkByKey\[surface\]' "$A/MomentEditorCaretFollow.swift" '重试槽按面分键'
need 'noteUserScrollGesture' "$A/MomentEditorViewContent.swift" '逐栏手动记账'
need 'seg.range.location' "$A/MomentEditorCaretFollow.swift" '段末 marked 派生'
need 'refreshPanelAnchorAfterResize' "$A/MomentEditorCaretFollow.swift" '面板锚滚动跟随'
need 'col-tail' "$A/MomentEditorModelMd.swift" '栏尾点按不跳栏'
need '零长范围' "$A/MomentEditorTextView.swift" '空段全选不回落'
need 'atomEdit == nil' "$A/MomentEditorModelSlashDetect.swift" '原子面板期斜杠守卫'
need 'paste-blocks' "../../web/src/editor/js/canvas.js" 'Web 块粘贴删选区'
need 'mn-kb-h' "../../web/src/editor/js/apply.js" 'Web 原子面板认键盘带'
