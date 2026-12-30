# verify_ios 分段 147：组 [429] D 线系统
# 整替（2026-12-30 裁定 §2/§3/§4）：开关
# moment.systemBehaviorProto 默认关=现行；
# 开=组字零写正式档2+校正层试删（fix/
# strip/提交 reassert 全停）、reveal 删下扩
# target 认 contentInset 单账+系统最小滚
# 动、全选系统整宿主（双栏认栏/跨栏登记
# 波3）。负对照：任一面系统分支缺失/校正
# 写者回潮/下扩回潮/焦点区收窄回潮即红。
echo "[429] D线系统整替三面（负对照：校正/下扩/焦点区回潮即红）"
ord429=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
compose = code("MomentEditorCompose.swift")
runsig = code("MomentEditorRunSig.swift")
caret = code("MomentEditorCaretFollow.swift")
sel = code("MomentEditorSelectAll.swift")
tv = code("MomentEditorTextView.swift")
carrier = code("MomentMdTextGroupView.swift")
settings = code("MomentBridgeSettingsTools.swift")
eview = code("MomentEditorView.swift")
kb = code("MomentSimKbSlashInsert.swift")

# ── 行为模型：生效档 ──
def eff_mode(sys_on, stored):
    return 2 if sys_on else stored
mode_ok = all(eff_mode(True, s) == 2
              for s in (0, 1, 2)) \
    and all(eff_mode(False, s) == s
            for s in (0, 1, 2))
# ── 行为模型：校正写者 ──
def writer_allowed(sys_on, proto, kind):
    if sys_on:
        return False
    if proto > 0 and kind != "commit":
        return False
    return True
writers = ("fix", "strip", "measure",
           "publish", "commit")
writer_ok = all(not writer_allowed(True, 0, k)
                for k in writers) \
    and all(writer_allowed(False, 0, k)
            for k in writers) \
    and writer_allowed(False, 2, "commit") \
    and not writer_allowed(False, 2, "fix")
# ── 行为模型：reveal below/组字跟随 ──
def below(sys_on, line_h):
    return 0 if sys_on else line_h * 2
def marked_reveal(sys_on, proto):
    return sys_on or proto == 0
# 相对判据（272 棘轮）：下扩期望认行高入参
# 倍数，不抄乘积字面。
_lh = 26
reveal_ok = below(True, _lh) == 0 \
    and below(False, _lh) == _lh * 2 \
    and marked_reveal(True, 2) \
    and not marked_reveal(False, 2) \
    and marked_reveal(False, 0)
# ── 行为模型：全选范围/虚拟态（双栏认栏
# =宿主长、跨栏不置虚拟）──
def select_scope(sys_on, host_len, focus_len):
    return (host_len, False) if sys_on \
        else (focus_len, focus_len > host_len)
sel_ok = select_scope(True, 900, 300) == (900, False) \
    and select_scope(False, 300, 900) == (900, True) \
    and select_scope(True, 450, 900) == (450, False)

# ── 负对照检测器 ──
def commit_detector(src):
    i = src.find("reason=system-behavior")
    j = src.find("reassertComposeCaret(at: end,")
    return 0 <= i and (j < 0 or i < j) \
        and "SystemBehaviorGate.on" in src
def below_detector(src):
    return "? 0 : min(lineH * 2" in src \
        and "!SystemBehaviorGate.on" in src
def sel_detector(src, anchor):
    i = src.find("SystemBehaviorGate.on")
    j = src.find(anchor)
    return 0 <= i < j
commit_ok = commit_detector(compose) \
    and commit_detector(runsig)
commit_neg = not commit_detector(
    compose.replace("reason=system-behavior",
                    "reason=other"))
below_ok = below_detector(caret)
below_neg = not below_detector(
    caret.replace("? 0 : min(lineH * 2",
                  "? lineH * 2 : min(lineH * 2"))
sel_det_ok = sel_detector(tv, "onSelectAllScope?") \
    and sel_detector(carrier, "beginFocusSelectAll(") \
    and sel_detector(sel, "let ids = focusRunBlockIds")
sel_neg = not sel_detector(
    tv.replace("SystemBehaviorGate.on", "false"),
    "onSelectAllScope?")

checks = [
    mode_ok and writer_ok and reveal_ok and sel_ok
    and commit_ok and commit_neg
    and below_ok and below_neg
    and sel_det_ok and sel_neg,
    # 开关单源+桥白名单/显式 case/错误串
    # +整树重建观察（关即回退现行三面）
    '"moment.systemBehaviorProto"' in compose
    and '"moment.systemBehaviorProto",' in settings
    and 'case "moment.systemBehaviorProto":' in settings
    and ('moment.systemBehaviorProto)"' in settings
         or "moment.systemBehaviorProto, " in settings)
    and "SystemBehaviorGate.set(value)" in settings
    and "@AppStorage(SystemBehaviorGate.key)" in eview
    and "systemBehaviorProto ? 1 : 0" in eview,
    # 零写正式化：mode 生效档恒2/storedMode
    # 回读/汇总 sys 字段/提交三宿主试删记行
    "SystemBehaviorGate.on ? 2 : storedMode" in compose
    and "ComposeZeroWriteGate.storedMode" in settings
    and "sys=" in compose
    and compose.count("reason=system-behavior") >= 2
    and "reason=system-behavior" in runsig,
    # reveal：下扩恒0+组字期系统档放行+
    # contentInset 单账/最小滚动保留+
    # kb-reveal below2 量测保留不删
    "? 0 : min(lineH * 2" in caret
    and "!SystemBehaviorGate.on" in caret
    and "contentInset.top +=" in caret
    and "scrollRectToVisible" in caret
    and "below2" in kb,
    # 全选：模型虚拟态永不置+两宿主 super
    # 整宿主+sys 决策行（双栏认栏/跨栏登记）
    "virtual=0 sys=1" in sel
    and "clearFocusSelectAll" in tv
    and "sys=1 src=editor-selection" in tv
    and "sys=1 src=editor-selection" in carrier,
    # 单文件 ≤1000（改动面）
    all(len(open(p).read().split("\n")) <= 1001
        for p in (
            "MomentEditorCompose.swift",
            "MomentEditorRunSig.swift",
            "MomentEditorCaretFollow.swift",
            "MomentEditorSelectAll.swift",
            "MomentEditorTextView.swift",
            "MomentMdTextGroupView.swift",
            "MomentBridgeSettingsTools.swift",
            "MomentEditorView.swift")),
]
bad = [i for i, c in enumerate(checks) if not c]
print("CC429 FAIL " + ",".join(map(str, bad))
      if bad else "CC429 OK")
PYEOF
)
echo "$ord429"
case "$ord429" in *"CC429 OK"*) ;; *) fail=1 ;; esac
