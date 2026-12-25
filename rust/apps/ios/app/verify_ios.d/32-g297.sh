# verify_ios 分段 32：组 [297]（点按映射单布局锁）。
echo "[297] 点按落点单布局：识别器按下ensureLayout（263移位，负对照：ensure回视图touchesBegan/layoutViewport回潮即红）"
ord297=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
tv = strip("MomentEditorTextView.swift")
rec = strip("MomentEditorText.swift")
lift = strip("MomentDragLift.swift")
checks = {
  "no_layout_viewport": "layoutViewport()" not in tv,
  "ensure_on_down": "lm.ensureLayout(for: lm.documentRange)" in tv
      and "ensureLayoutForTap" in tv,
  "ensure_in_recognizer": "onDown" in rec
      and "onDown?()" in rec and "g.onDown" in tv,
  "diag_discriminate": "coY=" in tv and "vpH=" in tv
      and "charAt=" in tv and "vpOriginY=" in tv
      and "vpRange=" in tv and "msEnsureLag=" in tv
      and "word=" in tv,
  "haptic_rows": lift.count("DRAG haptic=") >= 5,
  "no_self_writer": "writer=system" in tv,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord297" ] && ok "CC297 点按单布局在位" \
  || bad "CC297 点按单布局缺项：$ord297"
