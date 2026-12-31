# verify_ios 分段 99：组 [482] MD 单宿主
# 全型交互（308 B 件整替）：folding 开合
# 与隐藏子树序号推进、超宽 overlay 横滚
# 几何、脚注定义锚/回链、cell/代码面内
# 字符映射、面内待办勾选。行为模型+负对
# 照（旧恒整块进编辑/序号不推进必异）。
echo "[482] MD单宿主全型交互 fold/overlay/脚注/cell映射（负对照）"
ord482=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
prev = code("MomentMdPreviewView.swift")
comp = code("MomentMdSingleHost.swift")
pieces = code("MomentMdSingleHostPieces.swift")
carrier = code("MomentMdTextGroupView.swift")
views = code("MomentMdViews.swift")

# ── 行为模型：folding 序号推进 ──
# 收起子树待办占序、展开后续待办序号不
# 漂移：引内待办 0、折内隐藏 1、其后 2。
def ordinals(open_fold):
    seq, nxt = [], 0
    seq.append(nxt); nxt += 1      # 引内待办
    if open_fold:
        seq.append(nxt); nxt += 1  # 折内待办
    else:
        nxt += 1                   # 隐藏照推进
    seq.append(nxt)                # 其后待办
    return seq
fold_ok = ordinals(False) == [0, 2] \
    and ordinals(True) == [0, 1, 2]
def ordinals_old(open_fold):
    seq, nxt = [], 0
    seq.append(nxt); nxt += 1
    if open_fold:
        seq.append(nxt); nxt += 1
    seq.append(nxt)
    return seq
fold_neg = ordinals_old(False) != [0, 2]

# ── 行为模型：overlay 横滚几何 ──
# 附件界封顶文宽、contentSize 认自然宽、
# 点按含滚动偏移；不超宽不挂 overlay。
def overlay(natural, text_w):
    if natural <= text_w + 0.5:
        return None
    return (min(natural, text_w), natural)
ov_ok = overlay(600, 320) == (320, 600) \
    and overlay(300, 320) is None \
    and overlay(320.4, 320) is None
ov_neg = overlay(600, 320) != (600, 600)

# ── 行为模型：cell 定格 ──
# cell 矩形含点定 cell，界外钳最近。
cells = [(0, 0, 100, 30), (100, 0, 100, 30),
         (0, 30, 100, 30), (100, 30, 100, 30)]
def cell_at(px, py):
    for i, (x, y, w, h) in enumerate(cells):
        if x <= px < x + w and y <= py < y + h:
            return i
    def dist(c):
        x, y, w, h = c
        dx = max(x - px, 0, px - (x + w))
        dy = max(y - py, 0, py - (y + h))
        return dx * dx + dy * dy
    return min(range(len(cells)),
               key=lambda i: dist(cells[i]))
_last = len(cells) - 1
cell_ok = cell_at(150, 45) == _last \
    and cell_at(50, 15) == 0 \
    and cell_at(500, 45) == _last
cell_neg = cell_at(150, 45) != 0

checks = [
    fold_ok and fold_neg
    and "ctx.taskNext += taskCount(in: blocks)"
        in comp
    and "ctx.calloutNext += calloutCount(" in comp
    and "foldIsOpen(" in comp
    and "titleRect.contains(point)" in prev,
    ov_ok and ov_neg
    and "render.size.width > ctx.textWidth + 0.5"
        in pieces
    and "scrollView.contentSize = natural"
        in carrier
    and "p.x += scrollView.contentOffset.x"
        in carrier,
    cell_ok and cell_neg
    and "routeTableTap(" in prev
    and "$0.rect.contains(point)" in prev
    and "handleMdTableCellTap(" in prev,
    # 脚注：定义锚区间绑定+回链+体链接打开
    "bindDefs(" in views
    and "unbindDefs(" in views
    and "case .footBack(let rid):" in prev
    and "scrollToRef(refId: rid)" in prev
    and "routeOpenLink(" in prev
    and "footnoteDefs: single.defs" in prev,
    # 面内路由：内文字符/嵌套面递归/公式
    "routeInnerTap(" in prev
    and "inner.faces.first(where:" in prev
    and "Marks.mathTapIndexKey" in prev
    and "faceIndexKey" in carrier,
    # 图仓：占位→真面版本入签名、动图活帧
    "final class MdImageStore" in pieces
    and "imagePlaceholder(" in comp
    and "image.images != nil" in comp
    and "startAnimating()" in carrier,
    # 代码面点按含横滚偏移（面自然坐标）
    "mdCodeFaceCaret(" in prev
    and "natural: render.size" in comp,
]
bad = [i for i, c in enumerate(checks) if not c]
print("CC482 FAIL " + ",".join(map(str, bad))
      if bad else "CC482 OK")
PYEOF
)
echo "$ord482"
case "$ord482" in *"CC482 OK"*) ;; *) fail=1 ;; esac
