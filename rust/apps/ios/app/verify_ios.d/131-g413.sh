# verify_ios 分段 131：组 [413] 287 fx原子
# 领标重叠根治：符号领标（ƒx/∑/媒体）预留
# 认图标实宽+间隙、量测与绘制同源单点，
# 面宽=内距×2+领标+文宽、附件推进=面宽+
# 外距×2，尾随文本恒在胶囊外。负对照：
# 硬编 22 预留回潮/绘制另写图标/面宽漏领
# 标/附件宽缩水任一即红。
echo "[413] fx原子领标实宽预留+面宽账（负对照：硬编预留/绘制分叉即红）"
ord413=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
def audit(face, marks):
    bad = []
    # 领标单源：名+径一处定义，ƒx 在列。
    for need in ("let leadSymbol",
                 "(Icons.function, 13 * scale)",
                 "(Icons.sum, 14 * scale)"):
        if need not in face:
            bad.append("lead-def:" + need)
    # 预留认实宽：同配置量 UIImage 宽+间隙，
    # 硬编 22 只许作图标缺失兜底。
    if "pointSize: $0.pointSize" not in face \
            or ")?.size.width" not in face \
            or "ceil($0) + 6 * scale" not in face:
        bad.append("lead-not-measured")
    if 'leadW = 22 * scale' in face \
            or 'leadW = 24 * scale\n' in face.split(
                '"imageTextRow":')[-1][:80]:
        bad.append("lead-hardcoded")
    # 绘制认同一 leadSymbol，不另写图标名/径
    # （Icons.function 全文件只出现一次）。
    if "symbol(leadSymbol.name, atX: padH" \
            not in face \
            or "leadSymbol.pointSize" not in face \
            or face.count("Icons.function") != 1 \
            or face.count("Icons.sum") != 1:
        bad.append("draw-diverged")
    # 面宽账：宽≥内距×2+领标+文宽（封顶时
    # 面内折行），正文起点=内距+领标，图标
    # 右缘≤正文起点-间隙恒不压字。
    if ": min(capW, padH * 2 + leadW + textW)" \
            not in face \
            or "x: padH + leadW, y: padV" not in face:
        bad.append("width-ledger")
    # 尾随推进：附件宽=面图宽（含两侧外距），
    # 尾随文本起点恒在胶囊右缘+外距之外。
    if "width: width + gapH * 2" not in face \
            or "width: face.size.width," not in marks:
        bad.append("trailing-advance")
    return bad
face = code("MomentMdFace.swift")
marks = code("MomentMarks.swift")
problems = audit(face, marks)
muts = [
    (face.replace("ceil($0) + 6 * scale",
                  "22 * scale", 1), marks),
    (face.replace("symbol(leadSymbol.name",
                  "symbol(Icons.function", 1), marks),
    (face.replace("padH * 2 + leadW + textW",
                  "padH * 2 + textW", 1), marks),
    (face.replace("x: padH + leadW",
                  "x: padH + 22 * scale", 1), marks),
    (face, marks.replace("width: face.size.width",
                         "width: face.size.width / 2",
                         1)),
]
for mf, mm in muts:
    if not audit(mf, mm):
        problems.append("mutant-not-red")
print("413 " + ("OK" if not problems
                else "FAIL " + ";".join(problems)))
PYEOF
)
if [ "$ord413" = "413 OK" ]; then
  ok "413 fx原子领标实宽预留+面宽账在位（负对照变异红）"
else
  bad "413 fx原子领标锁未过：$ord413"
fi
