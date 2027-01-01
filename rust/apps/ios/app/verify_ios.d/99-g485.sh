# verify_ios 分段 99：组 [485] caret 字形（汇合顺延，原[484]与reveal撞号）
# 中心锚 + 面内文尾随空白裁剪（308 真机
# 两红：引用面光标靠下、警告 callout 下
# 距虚胖）+ 文末空行 caret（点空白新建空
# 段行首无光标、组字才显：off==len 且末字
# 分隔符时所在行几何属前行、中心锚锚回前
# 行，认 super 新行位+字号高下限）。负对
# 照：底锚钳高回潮/裁剪退役/census 景删
# 项/空行分支删即红。
echo "[485] caret中心锚+面高收紧（负对照）"
ord485=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
tv = code("MomentEditorTextView.swift")
follow = code("MomentEditorCaretFollow.swift")
face = code("MomentSingleHostFace.swift")
scene = code("MomentSimCaretAnchor.swift")
caret = tv.split("override func caretRect")[1] \
    .split("onDidMoveToWindow")[0]
def judge(caret_src):
    return [
    # 文末空行格：分支在几何锚前、认 super
    # 位底锚、高下限字号、决策行带 src
    "caretOff == storageLen" in caret_src
    and "character(at: storageLen - 1) == 10"
        in caret_src
    and "max(r.height, fs * 1.2)" in caret_src
    and "EDIT caret empty-tail" in caret_src
    and caret_src.index("empty-tail")
        < caret_src.index("caretLineGeometry("),
    ]
checks = judge(caret) + [
    # caret 纵位认字形中心、高钳不变、纯化
    "caretLineGeometry(" in caret
    and "center - r.height / 2" in caret
    and "fs * 1.625" in caret
    and "textStorage.attribute" not in caret
    and "func caretLineGeometry(" in follow
    and "(font.ascender + font.descender) / 2"
        in follow,
    # 面高认裁剪后内文（quote/callout 两面）
    "static func trimmedInner(" in face
    and face.count("let inner = trimmedInner(inner)")
        == 2,
    # census 景逐样式 + 面对称在位
    all(n in scene for n in [
        "census-", "face-callout-blank",
        "face-trail-blank", "face-quote-blank",
        '"md-callout"', '"heading\\(lv)"']),
]
bad = [i for i, c in enumerate(checks) if not c]
mutant = judge(caret.replace("empty-tail", "gone"))
neg_ok = not all(mutant)
print("CC485 FAIL " + ",".join(map(str, bad))
      + ("" if neg_ok else " neg")
      if bad or not neg_ok else "CC485 OK")
PYEOF
)
echo "$ord485"
case "$ord485" in *"CC485 OK"*) ;; *) fail=1 ;; esac
