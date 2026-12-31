# verify_ios 分段 99：组 [479]（SCROLLPERF
# 来源分账锁，2026-12-31 用户质问 p95 混
# 打字上推）。负对照：来源窗删/静默尾入
# finger/组字拍不打标/跟随窗不认 reveal
# 即红。行为模拟：来源裁决真值表（finger
# 接管、compose 窗内 reveal 不夺源、窗外
# idle）同构复算。
echo "[479] SCROLLPERF分源finger/reveal/compose/idle（负对照：混账回潮即红）"
ord479=$(python3 - <<'PYEOF'
perf = open("MomentHomePerf.swift").read()
hot = open("MomentEditorHotZone.swift").read()
tv = open("MomentEditorTextView.swift").read()

def decide(cur, cur_until, incoming, now):
    # 同构复算 noteActivity 来源裁决
    if incoming == "finger" or cur != "compose" \
            or now > cur_until:
        return incoming
    return cur

def frame_origin(origin, until, now):
    return origin if now <= until else "idle"

cases = {
  "finger_takeover":
      decide("compose", 10, "finger", 5) == "finger",
  "compose_holds_vs_reveal":
      decide("compose", 10, "reveal", 5) == "compose",
  "compose_expired_yields":
      decide("compose", 10, "reveal", 11) == "reveal",
  "tail_is_idle":
      frame_origin("finger", 10, 11.2) == "idle",
  "in_window_keeps":
      frame_origin("reveal", 10, 9.9) == "reveal",
}
checks = {
  **cases,
  "origin_stats_fields":
      all(f'"{n}"' in perf for n in
          ("finger", "reveal", "compose",
           "other", "idle"))
      and "originFields(s)" in perf
      and "fingerFrames=" not in perf
      and "\\(name)P95=" in perf
      and "\\(name)Gt33=" in perf,
  "frame_line_origin":
      '"origin=\\(frameOrigin) "' in perf,
  "compose_beat_single_point":
      perf.count("func noteComposeBeat()") == 1
      and tv.count("noteComposeBeat()") == 1
      and "private func noteMarkedEnd()" in tv,
  "hotzone_classifies":
      hot.count("func scrollOrigin(") == 1
      and 'return ("reveal", followUntil)' in hot
      and hot.count('return ("finger"') == 2
      and hot.count("origin: org.0") == 2,
  "idle_not_finger":
      '? origin : "idle"' in perf,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord479" ] && ok "CC478 SCROLLPERF分源在位" \
  || bad "CC478 缺项：$ord479"
