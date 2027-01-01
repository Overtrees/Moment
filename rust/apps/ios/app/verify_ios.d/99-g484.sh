# verify_ios 分段 99：组 [484] caret 字形
# 中心锚 + 面内文尾随空白裁剪（308 真机
# 两红：引用面光标靠下、警告 callout 下
# 距虚胖）。负对照：底锚钳高回潮/裁剪
# 退役/census 景删项任一即红。
echo "[484] caret中心锚+面高收紧（负对照）"
ord484=$(python3 - <<'PYEOF'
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
    "glyphCenterY(" in caret
    and "center - r.height / 2" in caret
    and "fs * 1.625" in caret
    and "textStorage.attribute" not in caret
    and "func glyphCenterY(" in follow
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
print("CC484 FAIL " + ",".join(map(str, bad))
      if bad else "CC484 OK")
PYEOF
)
echo "$ord484"
case "$ord484" in *"CC484 OK"*) ;; *) fail=1 ;; esac
