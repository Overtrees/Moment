# verify_ios 分段 23：组 [289]（滚动优化 A 锁）。
echo "[289] 滚动逐帧工作删层：布尔边沿发布、字数签名缓存、行几何门（负对照：旧逐帧形态回潮即红）"
ord289=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
md = strip("MomentEditorModel.swift") + strip("MomentEditorScrollState.swift")
hd = strip("MomentEditorHeader.swift")
hi = strip("MomentEditorModelHistory.swift")
br = strip("MomentEditorBlockRow.swift")
rr = strip("MomentEditorRunRow.swift")
de = strip("MomentEditorModelDragExport.swift")
mn = strip("MomentEditorMenus.swift")
checks = {
  # 布尔边沿：连续量非发布、仅翻转发布、页眉不认连续量
  "scrollY_unpublished":
      "@Published var scrollY" not in md
      and "var scrollY: CGFloat = 0" in md,
  "dock_edge_only":
      "@Published var dockCompact" in md
      and "if c != dockCompact" in md,
  "header_bool_only":
      "scroll.dockCompact" in hd
      and "onChange(of: scroll.scrollY)" not in hd
      and "scroll.scrollY > 30" not in hd,
  # 字数缓存：签名含文本、实例面走缓存、静态口径不变
  "wordcount_cache":
      "final class WordCountCache" in hi
      and "h.combine(b.text)" in hi
      and "wordCountCache.value" in hi
      and "replacingOccurrences" in hi,
  # 几何门：谓词消费方齐、行面位置写全入门、开门刷新
  "geometry_gate_predicate":
      "var rowGeometryLive" in de
      and "pressingId != nil" in de
      and "cardMenuBlockId != nil" in de
      and "panelSessionActive" in de,
  # 改判血统（2026-12-29 滚动低风险批）：
  # 行面 GeometryReader 整替两路
  # onGeometryChange（尺寸/位置快照），
  # 门控在位置路变换（门关非首帧 winMin
  # nil 不查 global）+ 开门拍 geoWinLive
  # 判据替代 onChange(rowGeometryLive)；
  # GR 节点/onChange(geo 回潮即红（详锁
  # [419]）。旧 A 案门关变换恒 0 形态退役。
  "blockrow_gated":
      "struct RowGeometryFeed" in br
      and "GeometryReader {" not in br
      and "onChange(of: geo" not in br
      and "editor.rowGeometryLive" in br
      and "block.geoWinLive" in br
      and "block.winMinY = y" not in br
      and "block.frameMinY = y" not in br,
  "runrow_gated":
      "RowGeometryFeed(" in rr
      and "GeometryReader {" not in rr
      and "onChange(of: geo.frame(" not in rr
      and "refreshMemberWinFrames" in rr
      and "tv.convert(" in rr,
  "menus_epoch":
      mn.count("editor.geometryEpoch") >= 2
      and "noteGeometryRefreshed" in de,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord289" ] && ok "CC289 滚动逐帧删层三件在位" \
  || bad "CC289 滚动逐帧删层缺项：$ord289"
