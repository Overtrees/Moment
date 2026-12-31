# verify_ios 分段 99：组 [476] 经典 PDF
# 几何比例+卡链无下划线（2026-12-31 真机
# 经典 PDF 文区相对小/来源胶囊截断/标题
# 副题下划线、HTML 正常定因）：导出变体
# CSS 横向/chrome 几何 cqw 比例制（393
# 逐值、612 打印同构）、iOS 基础 CSS 卡
# 链选择器特异性压过正文链接下划线、Web
# 导出 shell container 供 cqw 参照、PDF
# 自绘胶囊几何 ×k 同账。六变体逐格认
# 同一 CSS 单源。负对照：px 回潮/选择器
# 降级/容器删/自绘不缩放必红。
echo "[476] 经典PDF几何比例+无下划线（负对照：px回潮/下划线/无容器/自绘不缩放即红）"
ord476=$(python3 - <<'PYEOF'
def read(p):
    try: return open(p).read()
    except Exception: return ""
def judge(core_rs, styles, web_exp, media, blocks):
    return {
      "cqw_geometry": all(x in core_rs for x in [
          "--cl-padh:3.5623cqw", "--cl-rowgap:3.0534cqw",
          "flex:0 0 24.4275cqw;width:24.4275cqw",
          "max-width:20.3562cqw",
          "height:5.5980cqw;padding:1.0178cqw 1.7812cqw"])
          and all(x not in core_rs for x in [
          "--cl-padh:14px", "flex:0 0 96px",
          "max-width:80px", "height:22px;padding:4px 7px"]),
      "six_variants": all(x in core_rs for x in [
          ".lkc-layout-top", ".lkc-layout-row",
          ".lkc-layout-compact", ".lkc-layout-overlay",
          ".lkc-ratio-1-1", ".lkc-ratio-16-9"]),
      "no_underline": ".editor-body .lkc-link{display:block;text-decoration:none" in styles
          and "\n.lkc-link{display:block" not in styles,
      "web_container": "container-type:inline-size" in web_exp,
      "pdf_pill_scaled": "? 22 : 24) * k" in media
          and "maxW: rect.width - 16 * k" in media
          and "14 * scaleK" in blocks,
    }
core_rs = read("../../../crates/core/src/card_layout.rs").split("#[cfg(test)]")[0]
styles = read("MomentExportStyles.swift")
web_exp = read("../../web/src/editor/export.rs")
media = read("MomentExportPdfDrawMedia.swift")
blocks = read("MomentExportPdfDrawBlocks.swift")
base = judge(core_rs, styles, web_exp, media, blocks)
bad = [k for k, v in base.items() if not v]
mutants = [
    judge(core_rs.replace("--cl-padh:3.5623cqw", "--cl-padh:14px"), styles, web_exp, media, blocks),
    judge(core_rs, styles.replace(".editor-body .lkc-link", ".lkc-link"), web_exp, media, blocks),
    judge(core_rs, styles, web_exp.replace("container-type:inline-size;", ""), media, blocks),
    judge(core_rs, styles, web_exp, media.replace("? 22 : 24) * k", "? 22 : 24"), blocks),
]
neg_ok = all(not all(m.values()) for m in mutants)
print("OK" if not bad and neg_ok else "FAIL " + ",".join(bad) + (" neg" if not neg_ok else ""))
PYEOF
)
if [ "$ord476" = "OK" ]; then echo "  ✓ [476] 经典PDF几何比例+无下划线+负对照"; else echo "  ✗ [476] $ord476"; fail=1; fi
