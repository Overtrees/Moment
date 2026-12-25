# verify_ios 分段 27：组 [292]（长按让行锁）。
echo "[292] 长按自研单点自行失败让行系统选词+系统单点只require不禁用（负对照：禁用系统单点或长按识别成功即红，255震动折叠实证）"
ord292=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
et = strip("MomentEditorText.swift")
tv = strip("MomentEditorTextView.swift")
checks = {
  "longpress_yield": "verdict=longpress-yield" in et
      and "state = .failed" in et
      and "DragLift.pressDuration" in et,
  "no_disable_sys_tap": "tap.isEnabled = false" not in tv
      and "require(toFail:" in tv,
  "neutralize_shape_gate": "neutralizeShape" in tv
      and "force: Bool" in tv,
  "sel_write_diag": "verdict=sel-write" in tv
      and "prevLen" in tv,
  "tap_place_sel_after": "selAfter=" in tv
      and "storage=" in tv,
  "hotzone_219": "minHeight: 220, maxHeight: .infinity"
      in strip("MomentEditorViewContent.swift"),
  "split_caret_diag": "caretIntent=0 src=editor-split"
      in strip("MomentEditorModelBlocks.swift"),
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord292" ] && ok "CC292 长按让行在位" \
  || bad "CC292 长按让行缺项：$ord292"
