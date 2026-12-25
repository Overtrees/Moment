# verify_ios 分段 29：组 [294]（导出胶囊比例锁）。
echo "[294] 导出标题胶囊比例单源：pill-h/标题/meta 字号 cqw、PDF 解析与内文字体随 k（负对照：px 绝对回潮即红，612 纸面相对缩水约 64% 实证）"
ord294=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
st = strip("MomentExportStyles.swift")
md = strip("MomentExportPdfDrawMedia.swift")
dr = strip("MomentExportPdfDraw.swift")
checks = {
  "pill_h_cqw": '"--pill-h", String(format: "%.4fcqw"' in st
      and 'pxn(pillH)' not in st,
  "font_title_cqw": '"--font-title", String(format: "%.4fcqw"' in st,
  "font_meta_cqw": '"--font-meta", String(format: "%.4fcqw"' in st,
  "pill_gap_cqw": "gap:.7634cqw" in st and "gap:3px" not in st,
  "pdf_parse_vw": 'k == "--pill-h", let n = parseVW(v)' in md
      and 'k == "--pill-h", let n = parsePt(v)' not in md,
  "pdf_font_scale": "titleBase.pointSize * k" in dr
      and "metaBase.pointSize * k" in dr,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord294" ] && ok "CC294 导出胶囊比例在位" \
  || bad "CC294 导出胶囊比例缺项：$ord294"
