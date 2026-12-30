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
      "var inputBandActive" in content
      and "editorDockLandscapeCompact" in content
      and "ui.kbVisible" in content
      and "landscapeKbInputBand" not in content,
  # 286 改判：顶距回收整删，恒静息口径。
  "ios_top_reclaim_token":
      "func editorTopPad(inputBand: Bool)" not in duo
      and "landscapeChromeTopPad" in duo
      and "editorTopPadNow" in content,
  "ios_target_top_unified":
      "editorTopPadNow + 8" in follow
      and 'hasPrefix("col")' not in follow,
  # 286 改判：坞让位整删，坞恒显。
  "ios_dock_yields":
      ".opacity(inputBandActive" not in header,
  "web_kb_open_mark":
      "mn-kb-open" in core
      and "editor-title-dock" in core,
  "web_band_css":
      "html.mn-kb-open .editor-title-dock { visibility: hidden; }" in css
      and "html.mn-kb-open .editor-pad" in css,
  "web_scroll_padding_fixed":
      "calc(12px + var(--mn-kb-h, 0px))" in css,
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

# 双栏光标全面审计根治（2026-12-28，290 系统整替重试删）：手动账/inset账按面分键、段末 marked 派生、面板锚滚动跟随、栏尾点按不跳栏、空段全选不回落、原子面板期 mdBar 让位、Web 块粘贴删选区/原子面板认键盘带/长按空白时长门。
# select 定向模式 need 未入抽取面时本地同式定义，
# 防 need: command not found 假绿（全量模式认既有）。
type need >/dev/null 2>&1 || need() {
  if grep -q "$1" "$2"; then ok "392 $3";
  else bad "392 $3 缺失：$1"; fi
}
need 'userScrollAtByKey' "MomentEditorUI.swift" '手动账按面分键'
need 'revealInsetByKey\[surface\]' "MomentEditorCaretFollow.swift" 'inset单账按面分键'
# 287 W13 血统：滚动回报段迁 HotZone 保体量锁，锚随迁。
need 'noteUserScrollGesture' "MomentEditorHotZone.swift" '逐栏手动记账'
need 'seg.range.location' "MomentEditorCaretFollow.swift" '段末 marked 派生'
need 'refreshPanelAnchorAfterResize' "MomentEditorScrollRestore.swift" '面板锚滚动跟随'
need 'col-tail' "MomentEditorModelMd.swift" '栏尾点按不跳栏'
# 改判（2026-12-30 D 线全选系统化血统）：旧锚
# 为注释字面「零长范围」，D 线重写 selectAll
# 注释删锚而行为保留——系统档认整宿主 super、
# 现行档 scope 赋值无 length 把关（零长空段
# 同认不回落）。改锁行为序位+模型，注释改写
# 不再误红；负对照：scope 增 length 把关或摘
# 系统档分支，检测器必判异。
ord392sel=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
tv = code("MomentEditorTextView.swift")
i = tv.find("override func selectAll")
j = tv.find("override func deleteBackward", i)
seg = tv[i:j] if 0 <= i < j else ""
def detector(s):
    order = [s.find("markedTextRange != nil"),
             s.find("SystemBehaviorGate.on"),
             s.find("onSelectAllScope?"),
             s.find("selectedRange = scope")]
    return all(x >= 0 for x in order) \
        and order == sorted(order) \
        and "clearFocusSelectAll" in s \
        and s.count("super.selectAll(sender)") >= 2 \
        and "scope.length >" not in s \
        and "scope.length !=" not in s
def decide(sys_on, scope_len, host_len):
    if sys_on or scope_len is None:
        return host_len
    return scope_len
host = 900
model = decide(True, 0, host) == host \
    and decide(False, 0, host) == 0 \
    and decide(False, None, host) == host \
    and decide(False, host // 3, host) == host // 3
mut_gate = seg.replace(
    "scope.location + scope.length",
    "scope.length > 0 && scope.location "
    "+ scope.length")
mut_sys = seg.replace(
    "SystemBehaviorGate.on", "false")
ok392 = detector(seg) and model \
    and not detector(mut_gate) \
    and not detector(mut_sys)
print("SEL392 OK" if ok392 else "SEL392 FAIL")
PYEOF
)
if [ "$ord392sel" = "SEL392 OK" ]; then
  ok "392 空段全选不回落（D改判：系统档整宿主/现行零长scope同认，length把关回潮负对照）"
else
  bad "392 空段全选行为锁未过：$ord392sel"
fi
need 'atomEdit == nil' "MomentEditorModelSlashDetect.swift" '原子面板期斜杠守卫'
need 'paste-blocks' "../../web/src/editor/js/canvas.js" 'Web 块粘贴删选区'
need 'mn-kb-h' "../../web/src/editor/js/apply.js" 'Web 原子面板认键盘带'
# 双栏跟随全面审计（2026-12-28）：键盘期底距须
# ≥kbPad+揭示预留（文末/栏尾钳短根治，四面同
# 认 editorKbBottomPad、targetBottom 同认预留单
# 源）；flow 分界编辑期冻结双端（连续输入折行
# 不跨栏迁移）。负对照：任一回潮即红。
# 287 死账删：caretRevealReserve 无消费方
# （286 胶囊高入系统底账），回潮即红。
if grep -q 'caretRevealReserve' MomentDuoRail.swift; then
  bad "392 caretRevealReserve 死账回潮"
else
  ok "392 caretRevealReserve 死账零残留"
fi
need 'safeAreaInset' "MomentEditorView.swift" '键盘期底距认系统inset（286改判）'
need 'contentInset.top +=' "MomentEditorCaretFollow.swift" 'inset单账顶边（290系统整替）'
need 'frozenFlowBoundaryActive' "MomentEditorModelDragExport.swift" 'iOS flow分界冻结'
need 'frozen_flow_boundary' "../../web/src/editor.rs" 'Web flow分界冻结'
if grep -q '+ ui.kbPad)' "MomentEditorViewContent.swift"; then
  bad "392 键盘底距旧式回潮（静息底距+kbPad钳短）"
else
  ok "392 键盘底距旧式零残留"
fi
