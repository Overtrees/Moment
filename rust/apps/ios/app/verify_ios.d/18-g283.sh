# verify_ios 分段 18：组 [283]（组字提交拍 caret 校正锁）。
echo "[283] 候选上屏光标不跳末字左侧（末态 marked 账+提交拍 lag 签名校正至上屏末位、组字期零自研选区写入、geo 诊断零 caretRect 量测、selectAll 组字守卫；负对照：删校正回 lag 落点、组字期写选区、诊断回量测、删守卫任一即红）"
ord283=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
sig = strip("MomentEditorRunSig.swift") + strip("MomentEditorCompose.swift") # 线N合读随组字拆分
coord = strip("MomentEditorRunCoordinator.swift")
tv = strip("MomentEditorTextView.swift")
checks = {
  # 末态账逐 marked 拍更新、提交拍校正单点
  # 带决策行真值。
  "commit_fix": "noteComposeMarked(tv)" in coord
      and "fixComposeCommitCaret(tv)" in coord
      and "EDIT caret commit-fix" in sig
      and "src=\\(src)" in sig,
  # 校正认 marked 区间内 lag 签名（258 整替 1-2 窗），派生认存储长差。
  "lag_signature": "ComposeSession.lagFix(" in sig
      and "takeCommitEnd(" in sig
      and "selLoc >= markedStart" in sig and "selLoc < commitEnd" in sig,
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
[ -z "$ord283" ] && ok "CC283 提交拍 caret 校正+诊断零量测+selectAll 守卫在位" \
  || bad "CC283 组字提交 caret 缺项：$ord283"
