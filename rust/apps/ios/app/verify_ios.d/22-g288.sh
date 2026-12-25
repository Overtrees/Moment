# verify_ios 分段 22：组 [288]（编辑页滚动判别起臂锁）。
echo "[288] 编辑页滚动起臂 editor-scroll、汇总 info 带 sb 判读字段（负对照：首页会话升 info 或长帧行无上限即红）"
ord288=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
vc = strip("MomentEditorViewContent.swift")
hp = strip("MomentHomePerf.swift")
checks = {
  "arm_at_scroll_point": 'noteActivity(' in vc
      and '"editor-scroll"' in vc
      and "inputChanged()" in vc,
  "context_once": "contextProvider" in hp
      and "chars=" in vc and "blocks=" in vc,
  "summary_info_src": 'source == "editor-scroll"' in hp
      and ".log(.info," in hp
      and "SCROLLPERF session src=" in hp,
  "sb_fields": "sbEvalPerFrame=" in hp
      and "sbSampleN=" in hp
      and "sbEvalMs=" in hp
      and "sbSampleMs=" in hp
      and "frames=" in hp and "p95=" in hp
      and "gt33=" in hp,
  # 负对照：非编辑页会话维持 trace 流水，
  # 长帧构成行有每会话上限。
  "home_stays_trace": ".log(.trace," in hp,
  "long_line_cap": "longLines < 20" in hp,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord288" ] && ok "CC288 编辑页滚动判别起臂在位" \
  || bad "CC288 滚动判别缺项：$ord288"
