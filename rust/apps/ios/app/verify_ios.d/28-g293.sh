# verify_ios 分段 28：组 [293]（组字提交 caret 锁）。
# 改判血统（259）：longpress-yield-early 与 tap 双面
# 写者诊断随系统单写者整替退役，改守零残留+census。
echo "[293] 组字提交 caret 真值单点：marked 区间内 lag 全校正+lag/折行轮 sel 精确 defer 同值重断言+caretRect 纯化（负对照：1-2 窗/区间外校正/storage 属性读/只认 lag 回潮即红，256 lag2~4、280 零 lag 折行 13 实证）"
ord293=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
sig = strip("MomentEditorRunSig.swift") + strip("MomentEditorCompose.swift") # 线N合读随组字拆分
tv = strip("MomentEditorTextView.swift")
checks = {
  "lag_interval": "selLoc >= markedStart" in sig
      and "selLoc < commitEnd" in sig
      and "commitEnd - selLoc <= 2" not in sig,
  "commit_reassert": "commit-reassert" in sig
      and "ComposeSession.reassertDue(" in sig
      and "maxLag > 0 || folds > 0" not in sig
      and "DispatchQueue.main.async" in sig.split("func fixComposeCommitCaret", 1)[1],
  "maxlag_track": "maxLag = max(maxLag, lag)" in sig,
  "yield_retired": "longpress-yield" not in open("MomentEditorText.swift").read(),
  "tap_writer_diag": "verdict=sel-range-write" not in tv
      and "verdict=sel-textrange-write" not in tv
      and "accessory=" in tv and "sysTaps=" in tv,
  "caret_rect_pure": "textStorage.attribute" not in tv.split("override func caretRect")[1].split("onDidMoveToWindow")[0],
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord293" ] && ok "CC293 组字提交 caret 在位" \
  || bad "CC293 组字提交 caret 缺项：$ord293"
