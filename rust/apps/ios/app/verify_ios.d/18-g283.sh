# verify_ios 分段 18：组 [283]（组字提交拍 caret 锁）。
# 改判血统（2026-12-31 组字整替）：提交校正三写者整删，改守零回写+诊断零量测+selectAll 守卫。
echo "[283] 组字零回写（选区恒系统单写者、geo 诊断零 caretRect 量测、selectAll 组字守卫；负对照：校正写者回潮、诊断回量测、删守卫任一即红）"
ord283=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
sig = strip("MomentEditorRunSig.swift") + strip("MomentEditorCompose.swift") # 线N合读随组字拆分
coord = strip("MomentEditorRunCoordinator.swift")
tv = strip("MomentEditorTextView.swift")
checks = {
  # 整替后零回写：三写者与会话账零残留，
  # marked-call 判别行保留。
  "zero_writeback": "fixComposeCommitCaret" not in coord + sig
      and "ComposeSession" not in sig
      and "EDIT caret marked-call" in tv,
  # geo 诊断零量测：noteComposeGeo 体内无
  # caretRect 调用。
  "geo_no_measure": "caretRect" not in tv.split(
      "func noteComposeGeo")[1].split(
      "override func setMarkedText")[0],
  # selectAll 组字守卫在位。
  "selectall_guard": "override func selectAll" in tv
      and "if markedTextRange != nil" in tv.split(
          "override func selectAll")[1].split(
          "override func deleteBackward")[0],
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord283" ] && ok "CC283 组字零回写+诊断零量测+selectAll 守卫在位" \
  || bad "CC283 组字零回写缺项：$ord283"
