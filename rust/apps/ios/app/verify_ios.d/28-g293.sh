# verify_ios 分段 28：组 [293]（组字提交 caret 锁）。
echo "[293] 组字提交 caret 真值单点：marked 区间内 lag 全校正+lag 轮 sel 精确同值重断言+caretRect 纯化（负对照：1-2 窗/区间外校正/storage 属性读回潮即红，256 lag2~4 实证）"
ord293=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
sig = strip("MomentEditorRunSig.swift")
tv = strip("MomentEditorTextView.swift")
checks = {
  "lag_interval": "selLoc >= markedStart" in sig
      and "selLoc < commitEnd" in sig
      and "commitEnd - selLoc <= 2" not in sig,
  "commit_reassert": "commit-reassert" in sig
      and "composeMaxLag > 0" in sig,
  "maxlag_track": "composeMaxLag" in tv,
  "longpress_yield_early": "longpress-yield-early" in open("MomentEditorText.swift").read(),
  "tap_writer_diag": "verdict=sel-range-write" in tv
      and "verdict=sel-textrange-write" in tv,
  "caret_rect_pure": "textStorage.attribute" not in tv.split("override func caretRect")[1].split("onDidMoveToWindow")[0],
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord293" ] && ok "CC293 组字提交 caret 在位" \
  || bad "CC293 组字提交 caret 缺项：$ord293"
