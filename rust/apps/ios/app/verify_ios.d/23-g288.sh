# verify_ios 分段 22：组 [288]（编辑页滚动判别起臂锁）。
echo "[288] 编辑页滚动起臂 editor-scroll、汇总 info 带 sb+原子分桶判读字段、形态账起臂快照（负对照：首页会话升 info、长帧行无上限、atomFace 合桶复活双计、未起臂仍计时即红）"
ord288=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
vc = strip("MomentEditorViewContent.swift") + strip("MomentEditorHotZone.swift")
hp = strip("MomentHomePerf.swift")
mf = strip("MomentMdFace.swift")
mb = strip("MomentMdBlockViews.swift")
checks = {
  "arm_at_scroll_point": 'noteActivity(' in vc
      and '"editor-scroll"' in vc
      and "inputChanged()" in vc,
  # 形态账起臂快照单点：双起臂点共用
  # scrollPerfContext、meter 存串不存闭包
  # （退出编辑页不丢账），计数与标记齐全。
  "context_snapshot_once": "contextSnapshot" in hp
      and "contextProvider" not in hp
      and vc.count("Self.scrollPerfContext(editor)") == 2
      and "chars=" in vc and "blocks=" in vc
      and "atoms=" in vc and "faceBlocks=" in vc
      and "atomBlocks=" in vc and "images=" in vc
      and "atomDense=" in vc
      and "isInlineAtom" in vc,
  "summary_info_src": 'source == "editor-scroll"' in hp
      and ".log(.info," in hp
      and "SCROLLPERF session src=" in hp,
  "sb_fields": "sbEvalPerFrame=" in hp
      and "sbSampleN=" in hp
      and "sbEvalMs=" in hp
      and "sbSampleMs=" in hp
      and "frames=" in hp and "p95=" in hp
      and "gt33=" in hp,
  # 原子面分桶（287 W9）：measure/draw 分段
  # 戳、命中纯计数、块面 body 逐 kind 分桶；
  # 汇总显式字段零值可读。
  "atom_buckets": '"atomMeasure"' in mf
      and '"atomDraw"' in mf
      and '"atomHit"' in mf
      and "addStamp(" in mf and "stamp()" in mf
      and '"mdBody-\\(k)"' in mb
      and '"mdBody-Divider"' in mb
      and "atomMeasureMs=" in hp
      and "atomDrawN=" in hp
      and "atomHitN=" in hp
      and "mdBodyMs=" in hp and "mdBodyN=" in hp,
  # 负对照：旧 atomFace 合桶退役，长帧工作
  # 不双计。
  "no_atomface_double_count": '"atomFace"' not in mf,
  # 未起臂零计时税：measure 直通、stamp 回
  # nil（热路不增负）。
  "unarmed_zero_tax": "guard isArmed else { return body() }" in hp
      and "isArmed ? CFAbsoluteTimeGetCurrent() : nil" in hp,
  # 长帧构成行分面：带 src、编辑面 info
  # 导出可见、首页维持 trace。
  "frame_line_src_level":
      '"SCROLLPERF frame ms=' in hp
      and '"src=\\(source) "' in hp
      and 'source == "editor-scroll" ? .info : .trace' in hp,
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
