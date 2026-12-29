# verify_ios 分段 26：组 [291]（状态栏带采样根治锁）。
echo "[291] 状态栏身份门未知几何权重化、带采样剪枝渲染、MD 量测不发布（负对照：hard 硬否决/整树 render/逐帧发布回潮即红）"
ord291=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
px = strip("MomentStatusBarPixel.swift")
rt = strip("MomentStatusBarRoot.swift")
md = strip("MomentMdPreviewView.swift")
# bandStrip 段（采样入口）不得整树 render
seg = px.split("static func bandStrip")[1] \
    .split("struct StripRead")[0]
checks = {
  # 身份门：hard 硬否决整删，未知几何按权重计
  "hard_veto_gone":
      "var hard" not in px
      and "if hard" not in px,
  "transform3d_weighted":
      '"transform3d"' in px
      and "approxFrame" in px
      and "reach3d" in px,
  "sublayer_transform_weighted":
      '"sublayerTransform"' in px
      and "addW(ri.width" in px,
  "known_by_weight_only":
      "let known = dataLum > threshold" in px,
  # 门决策行 info 导出可见带 src（锁 L1 判定决策）
  "gate_diag_info_src":
      'DiagLog.shared.log(.info,' in px
      and '"STATUSBAR band gate="' in px
      and '" src=statusbar"' in px,
  # 带采样剪枝：入口认 renderBand、段内无整树 render
  "bandstrip_pruned":
      "renderBand(ctx: ctx" in seg
      and "layer.render(in: ctx)" not in seg,
  "renderband_intersect_prune":
      "static func renderBand" in rt
      and "guard reach.intersects(band)" in rt
      and "extension StatusBarPixel" in rt,
  # 翻转参数不变（48/120/160 单源在引擎，本锁
  # 只认采样面无节流打折新增：40ms 缓存原样）
  "sample_cache_unchanged":
      "minInterval: TimeInterval = 0.04" in px,
  # MD 量测通道不发布（逐帧 globalOrigin 写不
  # 触发 body 重演算）
  # 改判血统（2026-12-29 A 案）：globalOrigin
  # 逐帧回调整删，宿主弱引用点按时 convert，
  # 量测不发布口径不变且更严
  "md_measure_unpublished":
      "@Published var globalOrigin" not in md
      and "@Published var frames" not in md
      and "@Published var boxH" not in md
      and "weak var hostView: UIView?" in md
      and "frame(in: .global).origin" not in md,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord291" ] && ok "CC291 状态栏带采样根治单点在位" \
  || bad "CC291 状态栏带采样根治缺项：$ord291"
