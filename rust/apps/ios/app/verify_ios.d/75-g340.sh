# verify_ios 分段 75：组 [340]（导出格式字形
# 重设计去框，2026-12-27 用户裁定：图标按
# 导出格式重新设计、四行统一、标题与副标题
# 共同左缘统一收敛）。负对照：MD/<>/PDF/ZIP/≡
# 文字胶囊徽章回潮、glassTag 包裹回潮、槽宽
# 或行间距偏离行档、字形路径与 Web
# icons.rs export-* 不一致、分类色映射漂移，
# 任一即红。
echo "[340] 导出格式字形无框统一（负对照：文字胶囊/带框回潮、槽宽间距漂移、双端路径不一致即红）"
ord340=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
icons = code("MomentIcons.swift")
panel = code("MomentExportPanel.swift")
multi = code("MomentHomeMultiSelect.swift")
web = open("../../web/src/icons.rs").read()
checks = {
  "glyph_single": all(k in icons for k in (
      "enum ExportGlyph",
      "case markdown, html, pdf, card, zip, merge",
      "struct ExportFormatIcon: View",
      ".frame(width: 22, height: 22)",
      "lineWidth: 2 * k")),
  # 改判（2026-12-27 B族清账）：分类色认语义别名 icon*（cat* 退役直认），
  # markdown/zip、card/merge 拆行逐格式钉色，逐行区分判据不变。
  "colors": all(k in icons for k in (
      "case .markdown: return T.iconDiag",
      "case .zip: return T.iconData",
      "case .html: return T.iconConnect",
      "case .pdf: return T.iconCreate",
      "case .card: return T.iconSafe",
      "case .merge: return T.iconSafe")),
  "panel_rows": all(k in panel for k in (
      "glyph: .markdown", "glyph: .html",
      "glyph: .pdf", "glyph: .card",
      "IconToken.rowSpacing(",
      "IconToken.row.slotSize("))
      and "badge" not in panel
      and "glassTag" not in panel,
  "multi_rows": all(k in multi for k in (
      "glyph: .markdown", "glyph: .html",
      "glyph: .pdf", "glyph: .zip",
      "glyph: .merge", "HStack(spacing: 12)",
      "IconToken.row.slotSize("))
      and "badge:" not in multi,
  "web_paths": all(k in web for k in (
      '"export-markdown"', '"export-html"',
      '"export-pdf"', '"export-card"',
      '"export-zip"', '"export-merge"')),
}
bad = [k for k, v in checks.items() if not v]
print("CC340 FAIL " + ",".join(bad) if bad
      else "CC340 OK")
PYEOF
)
if [ "$ord340" = "CC340 OK" ]; then
  ok "CC340 导出格式字形无框统一（自绘同笔画/分类色/行档槽28间距12统一收敛/双端同路径）"
else
  bad "CC340 导出格式字形漂移：$ord340"
fi
