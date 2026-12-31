# verify_ios 分段 99：组 [474] PDF 叠字
# 图上渐变（2026-12-31 真机 PDF 叠字落
# 图下黑带、HTML 图上渐变定因）：导出面
# overlay 定位认显式 lkc-has-cover 类不认
# :has（打印面失效）、tone-dark 深底排除
# overlay 渐变恒胜、Web editor.css 同账、
# PDF 自绘渐变高认文区 textH 同 HTML。
# 负对照：回 :has 门/tone 盖渐变/半幅渐变必红。
echo "[474] PDF叠字图上渐变（负对照：has门/tone盖/半幅渐变即红）"
ord474=$(python3 - <<'PYEOF'
def read(p):
    try: return open(p).read()
    except Exception: return ""
def judge(core_rs, html_rs, css, media):
    return {
      "has_cover_class": "lkc-has-cover" in html_rs and "!tokens.is_default()" in html_rs,
      # 2026-12-31 三轮改判：普通流负边距叠放
      # （absolute/grid 打印分片失效，306 实证）；
      # 四轮改判：渐变认 alpha PNG 载体（CSS
      # 渐变打印 alpha 丢弃盖图，307 封面纯黑），
      # grid/absolute/CSS 渐变回潮即红。
      "overlay_explicit": ".lkc-layout-overlay.lkc-has-cover .lkc-body{display:flex;flex-direction:column;justify-content:flex-end;box-sizing:border-box;aspect-ratio:var(--cl-ratio-eff,2.4);margin-top:calc(-100% / var(--cl-ratio-eff,2.4))" in core_rs
          and "background-image:url(data:image/png;base64," in core_rs
          and "background-size:100% 100%" in core_rs
          and "linear-gradient" not in core_rs
          and "display:grid" not in core_rs
          and "grid-area" not in core_rs
          and ":has(.lkc-cover) .lkc-body" not in core_rs,
      "tone_excludes_overlay": ".lkc-tone-dark:not(.lkc-layout-overlay) .lkc-body" in core_rs
          and ".lkc-tone-dark .lkc-body{" not in core_rs
          and ".lkc-tone-dark:not(.lkc-layout-overlay) .lkc-body" in css,
      "pdf_gradient_text_h": "let bandH = min(rect.height, textH)" in media
          and "rect.height / 2" not in media.split("isOverlay {")[1].split("c.restoreGState()")[0],
      "six_variants_css": all(x in core_rs for x in [
          ".lkc-layout-top", ".lkc-layout-row", ".lkc-layout-compact",
          ".lkc-layout-overlay", ".lkc-ratio-1-1", ".lkc-ratio-16-9"]),
    }
core_rs = read("../../../crates/core/src/card_layout.rs").split("#[cfg(test)]")[0]
html_rs = read("../../../crates/core/src/export_html.rs")
css = read("../../web/styles/editor.css")
media = read("MomentExportPdfDrawMedia.swift")
base = judge(core_rs, html_rs, css, media)
bad = [k for k, v in base.items() if not v]
mutants = [
    judge(core_rs.replace(".lkc-layout-overlay.lkc-has-cover", ".lkc-layout-overlay:has(.lkc-cover)"), html_rs, css, media),
    judge(core_rs.replace(".lkc-tone-dark:not(.lkc-layout-overlay)", ".lkc-tone-dark"), html_rs, css, media),
    judge(core_rs, html_rs, css, media.replace("let bandH = min(rect.height, textH)", "let bandH = rect.height / 2")),
    judge(core_rs, html_rs.replace("lkc-has-cover", "lkc-cover-x"), css, media),
    judge(core_rs.replace("background-image:url(data:image/png;base64,", "background:linear-gradient(transparent 50%,rgba(0,0,0,.65));x:url(data:image/png;base64,"), html_rs, css, media),
]
neg_ok = all(not all(m.values()) for m in mutants)
print("OK" if not bad and neg_ok else "FAIL " + ",".join(bad) + (" neg" if not neg_ok else ""))
PYEOF
)
if [ "$ord474" = "OK" ]; then echo "  ✓ [474] PDF叠字图上渐变+负对照"; else echo "  ✗ [474] $ord474"; fail=1; fi
