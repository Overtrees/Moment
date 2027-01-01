# verify_ios 分段 99：组 [485] caret 字形（汇合顺延，原[484]与reveal撞号）
# 中心锚 + 面内文尾随空白裁剪（308 真机
# 两红：引用面光标靠下、警告 callout 下
# 距虚胖）。负对照：底锚钳高回潮/裁剪
# 退役/census 景删项任一即红。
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
checks = [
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
print("CC485 FAIL " + ",".join(map(str, bad))
      if bad else "CC485 OK")
PYEOF
)
echo "$ord485"
case "$ord485" in *"CC485 OK"*) ;; *) fail=1 ;; esac
