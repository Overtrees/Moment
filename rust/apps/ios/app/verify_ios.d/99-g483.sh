# verify_ios 分段 99：组 [483] MD 单宿主
# 全型景与形态账（308 B 件整替）：L1 全
# 型景入册（tsv/workflow 谓词/checkPrefix
# 三面同账）、深浅编译签名、双栏 wide
# 填栏/min 宽/内距、墨迹帧点按判据。负
# 对照：景谓词漂移/双栏不填栏必异。
echo "[483] MD单宿主全型景+深浅双栏账（负对照）"
ord483=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
prev = code("MomentMdPreviewView.swift")
comp = code("MomentMdSingleHost.swift")
pieces = code("MomentMdSingleHostPieces.swift")
face = code("MomentSingleHostFace.swift")
scene = code("MomentSimMdFull.swift")
audit = code("MomentSimAuditMd.swift")
tsv = open("../../../../scripts/sim_scenes.tsv",
           encoding="utf-8").read()
wf = open("../../../../.github/workflows/"
          "ios-simulator.yml",
          encoding="utf-8").read()

# ── 行为模型：双栏 wide 几何 ──
# quote/callout 填栏满文宽、单列收宽；
# table 双栏 min 宽归零、单列 160 下限。
def face_w(natural, text_w, fill):
    return text_w if fill else min(text_w, natural)
def table_w(natural, wide):
    return max(0 if wide else 160, natural)
_col, _content = 400, 200
wide_ok = face_w(_content, _col, True) == _col \
    and face_w(_content, _col, False) == _content \
    and table_w(100, True) - 100 == 0 \
    and table_w(100, False) > table_w(100, True)
wide_neg = face_w(200, 400, False) != 400

checks = [
    wide_ok and wide_neg
    and "fillWidth: topLevel && ctx.wide" in comp
    and "wide: topLevel && ctx.wide" in pieces
    and "Marks.spreadWidth > 0" in prev,
    # 深浅入编译签名 + 面认 dark
    "|\\(dark ? 1 : 0)" in comp
    and "dark: colorScheme == .dark" in prev
    and "userInterfaceStyle: dark ? .dark : .light"
        in face,
    # 全型景三面同账
    "md-full-types" in tsv
    and "\tdone\tL1" in [
        ln for ln in tsv.split("\n")
        if ln.startswith("md-full-types")][0]
    and 'case "md-full-types": planMdFullTypes()'
        in audit
    and 'case "md-full-types": return "mdfull"'
        in audit
    and "mdfull .* PASS" in wf
    and "planMdFullTypes()" in scene,
    # 景检查覆盖全型面
    all(f'"{n}"' in scene for n in [
        "basic-native", "quote-face",
        "callout-folding-closed",
        "callout-folding-open",
        "code-wide-overlay",
        "table-wide-overlay", "math-face",
        "footnotes", "image-face",
        "divider-face",
        "negctrl-empty-unknown-narrow",
        "live-carriers"]),
    # 墨迹帧点按判据 + 墨迹账入账
    "single.inkWidth" in prev
    and "mdPreviewTapVerdict(" in prev
    and "noteInk(inkWidth:" in prev
    and "result.inkWidth = inkWidth(" in comp,
    # 窄宽不回退（clamp 编译宽）
    "let w = max(textWidth, 80)" in comp,
]
bad = [i for i, c in enumerate(checks) if not c]
print("CC483 FAIL " + ",".join(map(str, bad))
      if bad else "CC483 OK")
PYEOF
)
echo "$ord483"
case "$ord483" in *"CC483 OK"*) ;; *) fail=1 ;; esac
