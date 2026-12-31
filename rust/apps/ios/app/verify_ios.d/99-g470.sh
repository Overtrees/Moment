# verify_ios 分段 99：组 [470] 导出变体
# 三面同账（2026-12-31 真机导出叠字文字
# 整幅消失+经典胶囊蓝字压深底定因根治）：
# core EXPORT_CARD_LAYOUT_CSS 变体卡锚块级
# 化、overlay 有封面门、胶囊恒白字（tone
# platform 只染尾行）、来源行 flex 构成、
# 几何认 CardLayoutGeometry（density/spacing
# /row 宽档 64/96/128/coverSize 比例缩放/
# 胶囊形态档）；Web editor.css 同账；PDF
# 自绘令牌认 [String: Any]（titleLines 数
# 字不整表回默认）+ 落位/形态/行数截断。
# 负对照：任一面回旧坏形合成变异必红。
echo "[470] 导出变体三面同账（负对照：叠字无门/tone盖胶囊/旧封面档/整表cast即红）"
ord470=$(python3 - <<'PYEOF'
def read(p):
    try: return open(p).read()
    except Exception: return ""
def judge(core_rs, css, media, blocks, flow):
    return {
      "anchor_block": '[class*=\\"lkc-layout-\\"] .lkc-card{display:block;position:relative}' in core_rs,
      # 2026-12-31 三轮改判：absolute/grid
      # 叠放均在 WK 打印分片面失效（306 真机
      # 实证），整替普通流负边距叠放（锁474），
      # absolute/grid 回潮即红。
      "overlay_gate": ".lkc-layout-overlay.lkc-has-cover .lkc-body{display:flex;flex-direction:column;justify-content:flex-end;box-sizing:border-box;aspect-ratio:var(--cl-ratio-eff,2.4);margin-top:calc(-100% / var(--cl-ratio-eff,2.4))" in core_rs
          and "display:grid" not in core_rs
          and "grid-area" not in core_rs
          and ".lkc-layout-overlay.lkc-has-cover .lkc-body{position:absolute" not in core_rs
          and ":has(.lkc-cover) .lkc-body" not in core_rs,
      "badge_white": ".lkc-tone-platform:not(.lkc-source-badge):not(.lkc-layout-overlay) .lkc-source" in core_rs
          and ".lkc-tone-platform .lkc-source{" not in core_rs
          and ".lkc-tone-platform:not(.lkc-source-badge):not(.lkc-layout-overlay) .lkc-source" in css,
      "source_flex": '[class*=\\"lkc-layout-\\"] .lkc-source{display:flex' in core_rs,
      # 2026-12-31 改判：导出几何 cqw 比例制
      # （经典 PDF 缩水根治，锁476），editor
      # 面 px 现值不变。
      "row_widths": "flex-basis:16.2850cqw" in core_rs and "flex-basis:32.5700cqw" in core_rs
          and "flex-basis:64px" not in core_rs and "flex-basis:128px" not in core_rs
          and "flex-basis: 64px" in css and "flex-basis: 128px" in css,
      "cover_scale": ".lkc-layout-overlay.lkc-ratio-2-4.lkc-cover-size-l .lkc-cover{aspect-ratio:1.92/1}" in core_rs
          and ".lkc-layout-overlay.lkc-ratio-2-4.lkc-cover-size-l .lkc-cover { aspect-ratio: 1.92/1; }" in css,
      "badge_forms": ".lkc-badge-style-compact .lkc-source{height:5.5980cqw;padding:1.0178cqw 1.7812cqw}" in core_rs
          and ".lkc-badge-style-text-only .lkc-source{height:6.1069cqw;padding:1.2723cqw 2.5445cqw}" in core_rs,
      "no_cover_badge_hidden": ".lkc-source-badge:not(.lkc-badge-pos-tail):not(.lkc-has-cover) .lkc-source{display:none}" in core_rs,
      "pdf_token_any": "as? [String: Any]" in media
          and "as? [String: String]" not in media
          and "isCoverCapsule" in media and "isTailCapsule" in media,
      "pdf_helpers": "func drawSourcePill" in blocks
          and "func clampedCardText" in flow
          and "drawSourcePill(" in media
          and "clampedCardText(" in media,
    }
core_rs = read("../../../crates/core/src/card_layout.rs").split("#[cfg(test)]")[0]
css = read("../../web/styles/editor.css")
media = read("MomentExportPdfDrawMedia.swift")
blocks = read("MomentExportPdfDrawBlocks.swift")
flow = read("MomentExportPdfDrawFlow.swift")
base = judge(core_rs, css, media, blocks, flow)
bad = [k for k, v in base.items() if not v]
# 负对照：逐面回旧坏形，判据必翻红。
mutants = [
    judge(core_rs.replace(".lkc-layout-overlay.lkc-has-cover .lkc-body", ".lkc-layout-overlay .lkc-body"), css, media, blocks, flow),
    judge(core_rs.replace("not(.lkc-source-badge):not(.lkc-layout-overlay) .lkc-source", ".lkc-source"), css, media, blocks, flow),
    judge(core_rs.replace("flex-basis:16.2850cqw", "flex-basis:64px"), css, media, blocks, flow),
    judge(core_rs, css, media.replace("as? [String: Any]", "as? [String: String]"), blocks, flow),
]
neg_ok = all(not all(m.values()) for m in mutants)
print("OK" if not bad and neg_ok else "FAIL " + ",".join(bad) + (" neg" if not neg_ok else ""))
PYEOF
)
if [ "$ord470" = "OK" ]; then echo "  ✓ [470] 导出变体三面同账+负对照"; else echo "  ✗ [470] $ord470"; fail=1; fi
