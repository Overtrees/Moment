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
      and "static func targetOffset" in sr
      and "static func delta" not in sr,
  "content_coords": "scrollContentTable" in sr
      and "contentOffset.y" in sr
      and "topLine=" in sr
      and "why=geom-missing" in sr
      and "why=" in sr,
  "skip_initial_focus": "wantsInitialFocus" in sr
      and "emptyNewNote" in sr,
  # 287 改判（286 整替）：跟随目标账整删，
  # 恢复优先认初始落焦守卫+本拍不触发 reveal。
  "restore_priority": "followTargetOffsetByKey" not in sr
      and "revealCaret(" not in sr
      and "wantsInitialFocus" in sr
      and "sv.contentOffset = CGPoint(" in sr,
  "hooks": "captureScrollAnchor()" in view
      and "restoreScrollAnchorIfNeeded()" in view,
  "diag_src": sr.count("src=editor-scroll") >= 3,
}
# 构建遍登记对账：凡编 EditorView 的遍必带
# ScrollRestore（261 首构建漏 02-09 分段实证）
import glob
for seg in glob.glob("build-app2.d/*.sh"):
    t = open(seg).read()
    if t.count("MomentEditorView.swift") != \
            t.count("MomentEditorScrollRestore.swift"):
        checks["build_reg_" + seg] = False
allseg = "".join(open(s).read()
    for s in glob.glob("build-app2.d/*.sh"))
checks["build_primary"] = \
    '-primary-file "$HERE/MomentEditorScrollRestore.swift"' \
    in allseg
checks["build_link"] = "editor_scrollrestore.o" in \
    open("build-app2.d/10-tail.sh").read()
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord296" ] && ok "CC296 滚动恢复在位" \
  || bad "CC296 滚动恢复缺项：$ord296"
