# verify_ios 分段 27：组 [292]（长按系统单写者锁）。
# 改判血统（259）：旧让行形态（自研单点自行失败+
# 系统单点 require）长按期 pending 压系统状态机、
# sel-write 零行；整替纯观测识别器零失败零门控。
echo "[292] 长按纯观测：识别器零失败让行/零定时+系统选词观测拍记账（负对照：yield/require 回潮即红，258 sel-write零行实证）"
ord292=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
et = strip("MomentEditorText.swift")
tv = strip("MomentEditorTextView.swift")
checks = {
  "observer_only": "yieldWork" not in et
      and "state = .failed" not in et
      and "longpress-yield" not in et
      and "downAt = t.timestamp" in et
      and "downTapCount = t.tapCount" in et,
  "no_gate_sys_tap": "tap.isEnabled = false" not in tv
      and "require(toFail:" not in tv
      and "neutralizeShape" not in tv,
  "sel_write_diag": "verdict=sel-write" in tv
      and "prevLen" in tv,
  "tap_place_observe": "selObs=" in tv
      and "storage=" in tv
      and "accessory=" in tv,
  "longpress_observe": "verdict=longpress-release" in tv
      and "verdict=system-select" in tv
      and "hold >= DragLift.pressDuration" in tv,
  "hotzone_219": "minHeight: 220, maxHeight: .infinity"
      in strip("MomentEditorViewContent.swift") + strip("MomentEditorHotZone.swift"),
  "split_caret_diag": "caretIntent=0 src=editor-split"
      in strip("MomentEditorModelBlocks.swift"),
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord292" ] && ok "CC292 长按纯观测在位" \
  || bad "CC292 长按纯观测缺项：$ord292"
