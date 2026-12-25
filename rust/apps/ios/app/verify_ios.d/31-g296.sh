# verify_ios 分段 31：组 [296]（滚动位置恢复锁）。
echo "[296] 每笔记滚动恢复：块ID+块内比例锚点（负对照：裸offset存储/新建恢复/恢复抢reveal回潮即红）"
ord296=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
sr = strip("MomentEditorScrollRestore.swift")
view = strip("MomentEditorView.swift")
checks = {
  "anchor_block_frac": "blockId" in sr and "frac" in sr
      and "contentOffset.y)|" not in sr,
  "pick_pure": "static func pick" in sr
      and "static func delta" in sr,
  "skip_initial_focus": "wantsInitialFocus" in sr
      and "emptyNewNote" in sr,
  "restore_priority": "followTargetOffsetByKey.removeAll()" in sr,
  "hooks": "captureScrollAnchor()" in view
      and "restoreScrollAnchorIfNeeded()" in view,
  "diag_src": sr.count("src=editor-scroll") >= 3,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord296" ] && ok "CC296 滚动恢复在位" \
  || bad "CC296 滚动恢复缺项：$ord296"
