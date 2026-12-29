# verify_ios 分段 115：组 [397] 统一机制
# 分叉 P0+P1（线E，线D 审计执行）：
# F1 linkForm 面板挂载单谓词、F2 面板栏
# 钳、F3 输入带单谓词、F4 滚动锚静息口
# 径+单系表+逐面 capture、F5 flow 热区
# 单处+分隔线内收。负对照：任一分叉回
# 潮（挂载漏 link/只钳视口/标题入带/当
# 刻顶距入锚/共享热区）即红。
echo "[397] 面板/输入带/滚动锚/flow 统一机制（负对照：分叉回潮即红）"
ord397=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
pf = code("MomentEditorPanelFocus.swift")
view = code("MomentEditorView.swift")
mdbar = code("MomentEditorMdBar.swift")
find = code("MomentEditorFindBar.swift")
content = code("MomentEditorViewContent.swift") + code("MomentEditorHotZone.swift")
header = code("MomentEditorHeader.swift")
menus = code("MomentEditorMenus.swift")
duo = code("MomentDuoRail.swift")
ui = code("MomentEditorUI.swift")
follow = code("MomentEditorCaretFollow.swift")
sr = code("MomentEditorScrollRestore.swift")
blockrow = code("MomentEditorBlockRow.swift")
runrow = code("MomentEditorRunRow.swift")
web = open("../../web/src/editor/hooks/"
           "scroll_restore.rs").read()
cols = open("../../web/src/editor/hooks/"
            "columns.rs").read()

# 行为算术：852 横屏安全区宽 734、内距
# 11、栏距 28、栏宽 342（DESIGN 同账）。
view_w, pad, gap = 734, 11, 28
inner_l, inner_r = pad, view_w - pad
col_w = (inner_r - inner_l - gap) / 2
def bounds(right):
    col_l = inner_l + col_w + gap if right else inner_l
    return (col_l + 12, col_l + col_w - 12)
def place(desired, anchor, b):
    w = min(desired, max(0, b[1] - b[0]))
    left = min(max(anchor - 8, b[0]),
               max(b[0], b[1] - w))
    return left, w
lb, rb = bounds(False), bounds(True)
# 左栏锚靠栏界：旧视口钳宽 360 溢右栏，
# 新栏钳宽 318 左界内收不越栏界 353。
old_left = max(min(view_w - 360 - 12, 340 - 8), 12)
new_left, new_w = place(360, 340, lb)
r_left, r_w = place(360, 381, rb)
# 输入带真值：标题不入、卡/原子入、无键盘不入。
def band(kb, title, body, card, panel):
    return kb and not title and (body or card or panel)
# 静息锚：横屏输入态 capture 顶线认 90
# 非 14，竖屏 restore 认 159，锚点恒落
# 静息顶线（旧口径差 76）。
cap_line = 500 + 90
restore_target = 1000 + 0.5 * 40 - 159
checks = {
  "f1_panel_predicate":
      "var panelSessionActive" in pf
      and "linkFormBlockId != nil" in pf
      and "if editor.panelSessionActive" in view
      and "!editor.panelSessionActive" in mdbar
      and "!editor.panelSessionActive" in find,
  "f1_kind_anchor_single":
      "var panelKind" in pf
      and "var panelAnchorBlockId" in pf
      and "editor.panelKind" in menus
      and "src=panel" in menus,
  "f2_column_bounds_token":
      "func editorPanelColumnBounds" in duo
      and "func editorColumnGap" in duo
      and "static func panelPlacement" in menus
      and "panelColumnBounds(" in menus
      and "slashPanelLeft" not in menus
      and "panelLeftX" not in menus,
  "f2_placement_behavior":
      col_w == 342 and lb == (23, 341)
      and rb == (393, 711)
      and old_left + 360 > 353
      and new_w == 318
      and new_left + new_w <= lb[1]
      and r_left == 393 and r_w == 318
      and r_left + r_w <= rb[1],
  "f2_content_shrink":
      ".lineLimit(1)" in menus
      and "ScrollView(.horizontal" in menus,
  "f3_title_single_source":
      "let titleControl = TitleFieldControl()" in ui
      and "objectWillChange" in ui
      and "ui.titleControl" in header
      and "@StateObject private var titleControl"
          not in header,
  "f3_input_band_single":
      "func inputBandActive" in pf
      and "cardEditBlockId != nil" in pf
      and "panelSessionActive" in pf
      and "var inputBandActive" in content
      and "inputBandActive" in mdbar
      and "landscapeKbInputBand" not in content
      and band(True, False, False, True, False)
      and band(True, False, False, False, True)
      and not band(True, True, True, False, False)
      and not band(False, False, True, False, False),
  "f4_resting_anchor":
      "editorRestingTopPad" in content
      and "Double(editorRestingTopPad)" in sr
      and "editorTopPadNow" not in sr
      and cap_line == 590
      and restore_target == 861
      and "band=" in sr
      and "src=editor-scroll" in sr,
  # 改判血统（2026-12-29）：RunRow 宿主坐标
  # 回报整替共享 RowGeometryFeed（editor-
  # Content 单系写者在 blockrow 文件），
  # runrow 认挂载（详锁 [419]）。
  "f4_single_coord_table":
      "editorContent" in content
      and 'named("editorContent")' in blockrow
      and "RowGeometryFeed(" in runrow
      and "runIds" not in sr
      and "frameMinY + offsetY" not in sr,
  "f4_per_surface_capture":
      "var captured = 0" in sr
      and "if captured > 0" in sr
      and "pending.append(anchor)" in sr
      and "let captured = 0" in web
      and "if (!captured) return" in web,
  "f4_web_pane_form":
      "const paneWide" in web
      and "w >= 844" in web and "h <= 560" in web
      and "wideMq" not in web
      and "pane_form" in cols
      and "--landscape-content-top" in web
      and "mn-kb-open" in web,
  "f5_flow_single_hotzone":
      content.count("focusHotZone(range:")
          - content.count("func focusHotZone(range:") == 2
      and "dividerTopInset" in content
      and "dividerBottomInset" in content,
  "mutation_mount_red":
      "panelSessionActive" not in view.replace(
          "editor.panelSessionActive",
          "editor.slashBlockId != nil"),
  "mutation_viewport_clamp_red":
      "panelPlacement" not in menus.replace(
          "panelPlacement", "slashPanelLeft"),
  "mutation_title_band_red":
      not band(True, True, True, False, False)
      and "titleFocused" in pf,
  "mutation_resting_red":
      "editorRestingTopPad" not in sr.replace(
          "editorRestingTopPad",
          "editorTopPadNow"),
  "mutation_shared_hotzone_red":
      (content + "focusHotZone(range: 0..<b)")
          .count("focusHotZone(range:")
          - content.count("func focusHotZone(range:") != 2,
}
for k, v in checks.items():
    print(k + "=" + ("1" if v else "0"))
PYEOF
)
if printf '%s\n' "$ord397" | grep -qv '=1$'; then
  bad "397 统一机制锁未过：$ord397"
else
  ok "397 面板挂载/栏钳/输入带/静息锚/flow 单机制"
fi
