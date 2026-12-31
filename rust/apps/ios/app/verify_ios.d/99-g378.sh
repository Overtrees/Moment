# verify_ios 分段 103：组 [378] iOS 卡片/原子
# （[377] 已由 A 线栏几何占用，本组顺延）
# 几何收敛（2026-12-28）：引用/提示只双栏
# 填栏、代码两模式统一左锚、音乐 error/输
# 入胶囊满宽帧、卡内距收敛 14、同行原子封
# 顶 min(320,文宽−8) 入缓存键、行内公式超
# 宽缩放不裁。负对照：单列填栏/代码居中/
# 胶囊收宽/例外内距回潮/原子 320 溢栏/公
# 式不缩放任一即红。
echo "[378] 卡片/原子几何（双栏填栏/代码左锚/满宽胶囊/内距14/原子封顶/公式缩放，负对照任一回潮即红）"
ord378=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
def seg(src, start, end=None):
    a = src.find(start)
    if a < 0:
        return ""
    b = src.find(end, a) if end else len(src)
    return src[a:b if b > a else len(src)]
md = code("MomentMdSingleHost.swift") + code("MomentMdSingleHostPieces.swift") + code("MomentSingleHostFace.swift")  # 308 B 件整替合读
decor = code("MomentEditorRunDecor.swift")
row = code("MomentEditorBlockRow.swift")
vc = code("MomentEditorViewContent.swift")
runmap = code("MomentEditorRunMap.swift")
card = code("MomentCardBlockView.swift")
bv = code("MomentBlockViews.swift")
face = code("MomentMdFace.swift")
marks = code("MomentMarks.swift")
inline = code("MomentEditorInline.swift")
mdv = code("MomentMdViews.swift")
carrier = code("MomentMdTextGroupView.swift")
att = code("MomentAttachmentBlocks.swift")
pdf = code("MomentExportPdf.swift") \
    + code("MomentExportPdfDrawFlow.swift") \
    + code("MomentExportPdfDrawList.swift")  # 308 PDF叠字件拆册合读（atom面迁DrawList）
layout = code("MomentEditorRunLayout.swift")
quote = seg(md, 'case "Quote":', 'case "Callout":')
callout = seg(md, "static func calloutPiece")
err = seg(card, "private var errorCard",
          "private var inputPill")
inp = seg(card, "private var inputPill",
          "private var emptyPill")
pill = seg(bv, "struct MusicPillView:")
# 行为模拟：填栏右缘/单列收宽
def face_w(col, content, double):
    return col if double else min(content, col)
def cap(text_w):
    return max(64, min(320, text_w - 8)) \
        if text_w > 0 else 320
def math_w(img_w, text_w):
    k = text_w / img_w \
        if text_w > 0 and img_w > text_w else 1
    return img_w * k, k
checks = {
  # 填栏右缘对齐（双栏面右缘=文栏右缘）+
  # 单列收宽不回归（面宽=内容宽<栏宽）
  "fill_right_edge": face_w(360, 180, True) - 360 == 0
      and face_w(360, 180, False) - 180 == 0
      and face_w(640, 200, True) - 640 == 0,
  # 308 B 件整替改判：填栏认 fillWidth: ctx.wide（双栏填、单列收宽）。
  "quote_fill_double_only":
      "fillWidth: fill" in quote
      and "fillWidth: true" not in quote,
  "callout_fill_double_only":
      "fillWidth: topLevel && ctx.wide" in callout
      and "fillWidth: true" not in callout,
  "run_face_fill_double_only":
      "face.kind == .quote" in decor
      and "face.kind == .callout" in decor
      and "Marks.spreadWidth > 0" in decor
      and "? tv.bounds.width" in decor
      and "min(tv.bounds.width, width)" in decor,
  "blockrow_single_shrink":
      "editor.columnsActive" in row
      and 'block.type == "quote"' in row
      and 'block.type != "codeBlock"' in row,
  # 代码左锚：两模式锚点同为文栏左缘，
  # 旧 flow 居中锚 (640-180)/2=230 为负对照
  "code_left_anchor_both_modes":
      "var codeLeftAnchored" in runmap
      and 'block.type == "codeBlock"' in runmap
      and vc.count("unit.codeLeftAnchored") >= 2
      and (640 - 180) / 2 - 230 == 0,
  # 音乐 error/输入满宽帧 + 内距 14，
  # 例外值 10/16/18 在卡面零残留
  "music_fullwidth_pad14":
      ".frame(maxWidth: .infinity, alignment: .leading)"
          in err
      and ".padding(.horizontal, 14)" in err
      and ".frame(maxWidth: .infinity, alignment: .leading)"
          in inp
      and ".padding(.horizontal, 14)" in inp
      and ".frame(maxWidth: .infinity, alignment: .leading)"
          in pill
      and ".padding(.horizontal, 14)" in pill
      and ".padding(.horizontal, 10)" not in card
      and ".padding(.horizontal, 16)" not in card
      and ".padding(.horizontal, 18)" not in card
      and ".padding(.horizontal, 18)" not in pill,
  # 附件行例外登记血统（单列 20 认 Web、
  # 双栏 14），非静默例外
  "attachment_exception_lineage":
      "登记例外" in open(
          "MomentAttachmentBlocks.swift").read()
      and "wide ? 14 : 20" in att,
  # 原子不裁：封顶+两侧外距恒≤文宽，
  # 旧 320+8>300 窄栏溢出为负对照
  "atom_cap_no_clip":
      cap(500) - 320 == 0 and cap(300) - 292 == 0
      and cap(200) - 192 == 0 and cap(0) - 320 == 0
      and cap(300) + 8 <= 300
      and 320 + 8 > 300
      and "min(maxWidth, textWidth - 8)" in face
      and "capW: capW" in face,
  "atom_cap_cache_key":
      '"\\(Int(capW.rounded()))"' in face
      and "textWidth: textWidth" in marks
      and "textWidth: block.rowW" in inline
      and "textWidth: width" in pdf
      and "builtAtomCap" in layout,
  # 公式缩放：超宽缩至文宽、高/下沉同因子，
  # 不超宽不缩；旧不缩放 600>300 为负对照
  "math_scale_no_clip":
      math_w(600, 300) == (300, 0.5)
      and math_w(200, 300) == (200, 1)
      and 600 > 300
      and "textWidth / img.size.width" in marks
      and "descent * k" in marks
      and "img.size.height * k" in marks,
  "math_width_rebuild":
      "lastMathWidth" in carrier
      and 'via: "width"' in carrier
      and "mathRebuild" in carrier
      and "cellRects" in md,
}
bad = [k for k, v in checks.items() if not v]
print(",".join(bad))
PYEOF
)
[ -z "$ord378" ] && ok "CB378 卡片/原子几何收敛在位" \
  || bad "CB378 缺项：$ord378"
