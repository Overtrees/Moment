# verify_ios 分段 99：组 [379] 导出独立渲染
# 中线对齐（2026-12-28，子线 D）：iOS HTML/
# PDF 双栏补中分隔线单一区分（栏界只认中
# 线、等宽栏 gap 对称围绕中线、栏零内距零
# 边框），PDF 自绘回落同画法（页心中线 +
# 逐页内容底高账）；Web 导出壳 independent
# 旧内距/边框整替 flow 居中线画法。文档面
# 内距基准不随横屏改（不认 852 横屏 70/11）。
# 负对照：旧单侧堆叠/线偏心/内距随横屏任
# 一变异形须被同一判据拒。
echo "[379] 导出中线单一区分/回落同步/文档内距不变（负对照：旧单侧/偏心/横屏内距即红）"
ord379=$(python3 - <<'PYEOF'
def rd(p):
    return open(p, encoding="utf-8").read()
def code(p):
    return "\n".join(
        ln for ln in rd(p).split("\n")
        if not ln.lstrip().startswith("//"))
styles = code("MomentExportStyles.swift")
draw = code("MomentExportPdfDraw.swift")
web = rd("../../web/src/editor/export.rs")

GRAD = ("linear-gradient(to right,transparent "
        "calc(50% - .5px),var(--border-color) "
        "calc(50% - .5px),var(--border-color) "
        "calc(50% + .5px),transparent "
        "calc(50% + .5px))")

def ios_html_ok(s):
    i = s.find(".export-columns{")
    if i < 0:
        return False
    rule = s[i:s.find("}", i)]
    col = s[s.find(".export-col{"):]
    col = col[:col.find("}", col.find(".export-col{"))]
    return (GRAD in rule
            and "background-repeat:no-repeat" in rule
            and "gap:7.7562%" in rule
            and "border" not in rule.replace(
                "var(--border-color)", "")
            and "padding" not in rule
            and "border" not in col
            and "padding" not in col
            and s.count(GRAD) == 1)

def web_shell_ok(s):
    i = s.find("const EXPORT_SHELL_CSS")
    j = s.find('";', i)
    shell = s[i:j]
    return (shell.count(GRAD) == 1
            and ".editor-body.export-cols{"
                "background-image:" in shell
            and "export-cols-independent>" not in shell
            and "export-cols-flow{" not in shell
            and "padding-right:16px;border-right"
                not in shell
            and "grid-template-columns:"
                "minmax(0,1fr) minmax(0,1fr);"
                "gap:clamp(28px,3.2vw,52px)" in shell)

def doc_pad_ok(s_ios, s_draw, s_web):
    i = s_web.find("const EXPORT_SHELL_CSS")
    shell = s_web[i:s_web.find('";', i)]
    return ("padding:0 4.0712% 40px" in s_ios
            and "static let margin: CGFloat = "
                "pageW * 16 / 393" in s_draw
            and "852" not in s_ios
            and "852" not in s_draw
            and "margin:0 auto;padding:24px 16px 40px"
                in shell
            and "padding:0 16px}" in shell
            and "852" not in shell)

# 自绘回落段：emitDualLane 内中线单点
di = draw.find("func emitDualLane()")
dj = draw.find("static func pdfRect", di)
dual = draw[di:dj]
# 几何账：iOS 内容宽 612-2*24.92=562.15，
# gap=7.7562% 内容宽，两栏等宽，线心 =
# 页心 306，两侧栏缘距线恒等。
margin = 612 * 16 / 393
content_w = 612 - 2 * margin
gap = content_w * 7.7562 / 100
col_w = (content_w - gap) / 2
line_x = 612 / 2
left_clear = line_x - 0.5 - (margin + col_w)
right_clear = (margin + col_w + gap) - (line_x + 0.5)
# 负对照几何：旧 Web independent 线在左栏
# 右缘（左栏含 padding-right 16 + border，
# 右栏 padding-left 16，grid gap 28）——线
# 心偏容器中线 >0，判据须拒。
old_line = (1000 - 28) / 2 - 1 + 0.5
checks = {
  "ios_html_center_line": ios_html_ok(styles),
  "web_shell_single_line": web_shell_ok(web),
  "doc_padding_baseline": doc_pad_ok(styles, draw, web),
  "gap_symmetric": abs(left_clear - right_clear) < 1e-9
      and abs(left_clear - (gap - 1) / 2) < 1e-9,
  "fallback_draw_sync": (
      "theme.border.setFill()" in dual
      and "x: PdfDrawEngine.pageW / 2 - 0.5" in dual
      and "width: 1" in dual
      and "lanePageBottoms" in dual
      and "lanePageBottoms.append(cursorY)" in draw
      and dual.count("theme.border.setFill()") == 1),
  # 负对照变异：旧单侧堆叠 / 偏心线 / 横屏内距
  "neg_old_independent": not web_shell_ok(
      web.replace(
          ".editor-body.export-cols{background-image:",
          ".editor-body.export-cols-independent>"
          ".editor-column{padding-right:16px;"
          "border-right:1px solid var(--border-color)}"
          ".editor-body.export-cols-flow{"
          "background-image:")),
  "neg_offcenter_ios": not ios_html_ok(
      styles.replace("calc(50% - .5px)",
                     "calc(40% - .5px)")),
  "neg_landscape_padding": not doc_pad_ok(
      styles.replace("padding:0 4.0712% 40px",
                     "padding:0 7px 40px"),
      draw, web)
      and abs(old_line - 500) > 1,
}
bad = [k for k, v in checks.items() if not v]
print("CC379 FAIL " + ",".join(bad) if bad
      else "CC379 OK")
PYEOF
)
if [ "$ord379" = "CC379 OK" ]; then
  ok "CC379 导出中线对齐在位（iOS HTML/PDF回落/Web壳单一居中线、gap对称、文档内距基准不变、负对照拒旧形）"
else
  bad "CC379 导出中线对齐漂移：$ord379"
fi
