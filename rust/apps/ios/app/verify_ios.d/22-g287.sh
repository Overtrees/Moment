# verify_ios 分段 22：组 [287]（点按单写者守卫锁）。
echo "[287] 系统单点递归中和+选区写者短窗守卫（负对照：只靠shouldBegin否决即红，254零行实证）"
ord287=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
tg = strip("MomentEditorTextView.swift")
tv = strip("MomentEditorTextView.swift")
checks = {
  "recursive_neutralize": "verdict=sys-tap-neutralize" in tg
      and "v.subviews" in tg
      and "require(toFail:" in tg
      and "tap.isEnabled = false" not in tg,
  "only_single_tap": "numberOfTapsRequired == 1" in tg
      and "!(tap is EditorTapRecognizer)" in tg,
  "writer_guard": "verdict=sel-rewrite-reject" in tv
      and "override var selectedTextRange" in tv
      and "r.isEmpty" in tv,
  "guard_armed_on_tap": "tapGuardCaret = caretOff" in tv,
  "neutralize_hooks": tv.count("neutralizeSystemSingleTap(") >= 4,
  "commit_skip_diag": "commit-skip" in open("MomentEditorRunSig.swift").read(),
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord287" ] && ok "CC287 点按单写者守卫在位" \
  || bad "CC287 点按单写者守卫缺项：$ord287"
