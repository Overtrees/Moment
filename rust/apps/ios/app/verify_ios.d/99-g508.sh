# verify_ios 分段 99：组 [508]（316 真机
# 红页眉黑带根治锁）。旧遮罩自安全区顶
# 起绘，0.94 不透明度在安全区边界成实心
# 黑带硬边吞首行、状态栏区内容漏出。
# 行为模型：渐变自物理屏顶起绘（顶=
# -safeTop、总高=safeTop+页眉区高），安
# 全区顶处不透明度已线性降至透出档、页
# 眉底全透；子页/详情同认单源、不拦截触
# 摸。负对照：延展删/副本回潮/拦截触摸
# 任一即红。
echo "[508] 页眉渐隐自物理顶起绘无黑带硬边（负对照：延展删/副本回潮即红）"
ord508=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().splitlines()
        if not ln.strip().startswith("//"))
set_ = code("MomentSettings.swift")
det = code("MomentBridgePluginDetail.swift")
scrim = set_.split("struct HeaderFadeScrim")[1] \
    .split("\nstruct ")[0] \
    if "struct HeaderFadeScrim" in set_ else ""

def opacity_at(y, safe_top, header_h,
               extended=True):
    # y 认物理屏顶坐标；旧形渐变自 safe_top
    # 起绘，y<safe_top 无遮罩（漏出），边界
    # 处跳变 0.94（硬边）。
    top = 0 if extended else safe_top
    total = (safe_top + header_h) if extended \
        else header_h
    if y < top or y >= top + total:
        return 0.0
    return 0.94 * (1 - (y - top) / total)

cases = {
  # iPhone 竖屏：safeTop=59、页眉区 71
  "no_hard_edge_at_safe_top":
      abs(opacity_at(58, 59, 71)
          - opacity_at(60, 59, 71)) < 0.05,
  "safe_top_translucent":
      opacity_at(59, 59, 71) < 0.6,
  "header_bottom_clear":
      opacity_at(59 + 71, 59, 71) == 0.0,
  "status_area_faded":
      opacity_at(20, 59, 71) > 0.5,
  # 负对照模型：旧形边界跳变即硬边
  "old_form_hard_edge":
      opacity_at(60, 59, 71, extended=False)
      - opacity_at(58, 59, 71,
                   extended=False) > 0.8,
}

def scrim_ok(s):
    return "geo.safeAreaInsets.top" in s \
        and "-geo.safeAreaInsets.top" in s \
        and "allowsHitTesting(false)" in s \
        and "T.bg.opacity(0.94)" in s \
        and "T.bg.opacity(0)" in s

checks = {
  **cases,
  "scrim_single_source": scrim_ok(scrim),
  "subpage_consumes":
      "HeaderFadeScrim(" in set_
      and "duo.chromeTopPad + 64" in set_,
  "detail_consumes":
      "HeaderFadeScrim(height: 88)" in det,
  # 副本退役：详情不再自绘渐变遮罩
  "no_detail_copy":
      "LinearGradient" not in det,
}
mutants = [
  scrim_ok(scrim.replace(
      "-geo.safeAreaInsets.top", "0")),
  scrim_ok(scrim.replace(
      "allowsHitTesting(false)",
      "allowsHitTesting(true)")),
  "HeaderFadeScrim(height: 88)" in det.replace(
      "HeaderFadeScrim(height: 88)",
      "LinearGradient()"),
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok else "")
PYEOF
)
[ -z "$ord508" ] && ok "CC508 页眉渐隐无黑带硬边" \
  || bad "CC508 缺项：$ord508"
