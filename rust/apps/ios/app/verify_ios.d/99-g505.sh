# verify_ios 分段 99：组 [505] 末折行混排
# caret 行归属（2027-01-01 315 真机录屏+
# 日志：长文折行末行 gm+标题原子下邻图片
# 卡，选区落点对、光标视觉恒绘上一行行
# 尾）。行为：caret 行归属认字符区间含
# loc 的行片段（nearest 只作折行界亲和
# tiebreak），super 中心不在所在行帧内时
# x 认同行分片；景 atom-all 长折行夹具+
# 混排段多行/纯文本段 caret 视觉落点断
# 言。负对照：nearest 选行回潮/分片 x 缺
# 失/景夹具回短行任一即红。
echo "[505] 末折行混排caret行归属（负对照：nearest选行/分片x缺失/短行夹具回潮即红）"
ord505=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
tv = code("MomentEditorTextView.swift")
follow = code("MomentEditorCaretFollow.swift")
sim = code("MomentSimNext.swift") \
    + code("MomentSimExistingBlock.swift")

def line_owned(s):
    i = s.find("func caretLineGeometry")
    seg = s[i:]
    return ("line.characterRange" in seg
        and "local >= cr.location" in seg
        and "if let best" in seg)

checks = {
  "line_owned": line_owned(follow),
  "caret_x": ("caretLineX(" in tv
      and "func caretLineX(" in follow
      and "selectionRects(for: tr)" in follow
      and "caret line-fix" in tv),
  # 317 标题原子左侧组字：选区在 marked 末
  # 而 caret 绘行首——组字末位行归属锚前
  # 字、x 前字同行认右界（下字原子折下行
  # 左界即下行行首）。
  "marked_end_anchor": (
      "atMarkedEnd" in tv
      and "offset: -1" in tv
      and "nearestRect(off - 1)" in follow
      and "prev.rect.maxX" in follow
      and "prev.dist <= next!.dist" in follow),
  # 318 行内组字换行跳闪：折行界严格包含
  # 优先于尾界命中，不认 super 距离选行。
  "wrap_strict": (
      "let strict = local" in follow
      and "strict && !best!.strict" in follow),
  "scene_wrap": all(k in sim for k in [
      'String(repeating: "wgm", count: 96)',
      "caret-before-atom", "caret-end",
      "caret-mix-line", "caret-plain-line",
      "sim-plain-wrap"]),
}
mutants = [
  line_owned(follow.replace(
      "local >= cr.location", "true")),
  line_owned(follow.replace(
      "if let best", "fallback")),
  "atMarkedEnd" in tv.replace(
      "atMarkedEnd", "atEnd"),
  "prev.rect.maxX" in follow.replace(
      "prev.rect.maxX", "prev.rect.minX"),
  "strict && !best!.strict" in follow.replace(
      "strict && !best!.strict", "dist < 0"),
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok
      else "")
PYEOF
)
[ -z "$ord505" ] && ok "CC505 末折行混排caret行归属在位" \
  || bad "CC505 缺项：$ord505"
