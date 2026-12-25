# verify_ios 分段 21：组 [286]（充能识别对象锁）。
echo "[286] 充能命中认最小帧、未武装不穿透重叠武装行（负对照：回字典序首武装认领即红）"
ord286=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
dg = strip("MomentDrag.swift")
tv = strip("MomentEditorTextView.swift")
checks = {
  "smallest_frame_hit": "hits.sort" in dg
      and "hits.first" in dg,
  "disarmed_blocks": "disarmedId = id" in dg,
  "arm_diag_info": "verdict=arm" in dg
      and ".log(.info," in dg,
  "sys_single_tap_veto": "verdict=sys-tap-veto" in tv
      and "numberOfTapsRequired == 1" in tv
      and "!(tap is EditorTapRecognizer)" in tv,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord286" ] && ok "CC286 充能识别对象单点在位" \
  || bad "CC286 充能识别缺项：$ord286"
