# verify_ios 分段 28：组 [293]（组字提交 caret 锁）。
# 改判血统（259）：longpress-yield-early 与 tap 双面
# 写者诊断随系统单写者整替退役，改守零残留+census。
echo "[293] 组字选区系统单写者+caretRect 纯化（负对照：校正/重断言回潮/storage 属性读即红；改判血统 2026-12-31 整替）"
ord293=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
sig = strip("MomentEditorRunSig.swift") + strip("MomentEditorCompose.swift") # 线N合读随组字拆分
tv = strip("MomentEditorTextView.swift")
checks = {
  "zero_writeback": "commit-reassert" not in sig
      and "ComposeSession" not in sig
      and "fixMarkedCaretEnd" not in sig + tv
      and "growthLagTarget" not in sig + tv,
  "yield_retired": "longpress-yield" not in open("MomentEditorText.swift").read(),
  "tap_writer_diag": "verdict=sel-range-write" not in tv
      and "verdict=sel-textrange-write" not in tv
      and "accessory=" in tv and "sysTaps=" in tv,
  "caret_rect_pure": "textStorage.attribute" not in tv.split("override func caretRect")[1].split("onDidMoveToWindow")[0],
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord293" ] && ok "CC293 组字系统单写者在位" \
  || bad "CC293 组字系统单写者缺项：$ord293"
