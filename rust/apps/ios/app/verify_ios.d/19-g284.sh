# verify_ios 分段 19：组 [284]（长按松手不跳行锁）。
echo "[284] 长按松手单点不折叠选区（识别器自记按下、达 pressDuration 让行+决策行；负对照：删守卫/回视图 touchesBegan 计时/时限另造常数任一即红）"
ord284=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
tv = strip("MomentEditorTextView.swift")
tx = strip("MomentEditorText.swift")
checks = {
  "recognizer_records_down":
      "class EditorTapRecognizer" in tx
      and "downAt = t.timestamp" in tx
      and "EditorTapRecognizer(" in tv,
  "hold_guard_single_source":
      "hold >= DragLift.pressDuration" in tv
      and "verdict=longpress-release" in tv,
  "own_longpress_menu":
      "installCaretLongPress" in tx
      and "handleCaretLongPress" in tx
      and "verdict=system-select" in tx,
  "rapid_tap_distance":
      "lastTapPoint" in tv and "<= 44" in tv,
  "guard_before_place":
      tv.find("verdict=longpress-release")
      < tv.find("verdict=tap-place"),
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord284" ] && ok "CC284 长按松手让行+识别器自记按下在位" \
  || bad "CC284 长按跳行缺项：$ord284"
