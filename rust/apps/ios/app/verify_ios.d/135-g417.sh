# verify_ios 分段 135：组 [417] 横屏上推
# 系统单账（2026-12-29 用户裁定整替）：
# 键盘帧→contentInset 双边单账使系统可
# 见面=真带，target 只向下扩 2 行，系统
# 最小滚动落位。补丁层（band 账/target
# 扩张/坐标守卫拒绝/重试/atLimit 豁免）
# 全删，任一回潮红。行为模型模拟系统
# 最小滚动认落点，旧缺口扩张负对照。
echo "[417] 上推系统单账+下方2行（负对照：补丁层回潮即红）"
ord417=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
cf = code("MomentEditorCaretFollow.swift")
kb = code("MomentSimKbSlashInsert.swift")
tsv = open("../../../../scripts/sim_scenes.tsv").read()
line_h = 26

def min_scroll(offset, bounds_h, adj_top,
               adj_bottom, t_top, t_h):
    vis_top = offset + adj_top
    vis_bottom = offset + bounds_h - adj_bottom
    if t_top >= vis_top \
            and t_top + t_h <= vis_bottom:
        return offset
    if t_top < vis_top:
        return t_top - adj_top
    return t_top + t_h - bounds_h + adj_bottom

def inset_account(sv_min, sv_max, band_top,
                  kb_top, capsule):
    # 期望 adjusted：系统可见面=真带
    return (max(0, band_top - sv_min),
            max(0, sv_max - (kb_top - capsule)))

def lands():
    # 横屏双栏格（290 日志）：svWin
    # -84..393 bounds477 bandTop98
    # kbTop209 胶囊33 真带98..176
    band_top, below = 98, 176
    at, ab = inset_account(-84, 393, band_top, 209, 33)
    if (-84 + at, 393 - ab) != (band_top, below):
        return False
    bh = 477
    # 点上部行 caretBottom57 offset639：
    # target 只向下扩，顶对齐落顶=带顶
    caret_top_c = 639 + 31 + 84
    off = min_scroll(639, bh, at, ab,
                     caret_top_c, line_h * 3)
    if 31 - (off - 639) != band_top:
        return False
    # 点下部行 caretBottom190 offset572：
    # 底对齐落光标底=带底-2行
    caret_top_c = 572 + 164 + 84
    off = min_scroll(572, bh, at, ab,
                     caret_top_c, line_h * 3)
    if 190 - (off - 572) != below - line_h * 2:
        return False
    # 带内行 caretBottom124：系统不滚
    caret_top_c = 572 + 98 + 84
    if min_scroll(572, bh, at, ab,
                  caret_top_c, line_h * 3) - 572 != 0:
        return False
    # 组字折行 caretBottom150（下扩越带
    # 底）：上推一行高量级落124
    caret_top_c = 572 + 124 + 84
    off = min_scroll(572, bh, at, ab,
                     caret_top_c, line_h * 3)
    if 150 - (off - 572) != below - line_h * 2:
        return False
    # 竖屏格：svWin0..852 bandTop167
    # kbTop478 胶囊33 真带167..445
    band_top, below = 167, 445
    at, ab = inset_account(0, 852, band_top, 478, 33)
    if (at, 852 - ab) != (band_top, below):
        return False
    caret_top_c = 1000 + 74
    off = min_scroll(1000, 852, at, ab,
                     caret_top_c, line_h * 3)
    return 74 - (off - 1000) == band_top

def old_patch_lands():
    # 负对照：旧顶缺口扩张+旧 adj 账，
    # target 全落系统可见内恒不滚
    caret_top_c = 639 + 31 + 84
    off = min_scroll(639, 477, 0, 217,
                     caret_top_c - 67, line_h * 3 + 67)
    return 31 - (off - 639) >= 96

checks = [
    lands() and not old_patch_lands(),
    # 系统单账单点：双边差额入 contentInset
    "contentInset.top +=" in cf
    and "contentInset.bottom +=" in cf
    and "revealInsetByKey" in cf
    and "scrollRectToVisible" in cf,
    # target 分源单账：光标行+belowNeed，
    # marked 全域矩形回潮即红（291 超长
    # 组字留行过大/offset 震荡）
    "markedTextRange?.end" in cf
    and "belowNeed" in cf
    and "firstRect" not in cf
    and ".union(" not in cf,
    # 文末钳内容界+幂等门+settle 合并
    # （291 文末多轮点按卡死面）
    "contentSize.height" in cf
    and "settlePendingByKey" in cf
    and "DispatchQueue.main.async" in cf,
    # 补丁层零残留（任一回潮红）
    all(x not in cf for x in (
        "anchorTop", "gapTop", "topNeed",
        "missingTop", "missingBottom",
        "caretPlausible", "expectedTargetY",
        "scheduleRevealRetry", "exhausted",
        "atLimit", "hasBelowRows", "bandBottom",
        "caretRevealMargin", "isRetry")),
    # offset 外部写者分责决策行保留（L1）
    "offsetjump" in cf
    and "followScrollUntilByKey[surface]" in cf
    and "editorTopPadNow + 8" in cf,
    # 景登记：L1 横屏景+下方2行量测在位
    "kb-reveal-landscape" in tsv
    and "planKbRevealLandscape" in kb
    and "below2" in kb,
]
bad = [i for i, c in enumerate(checks) if not c]
print("CC417 FAIL " + ",".join(map(str, bad))
      if bad else "CC417 OK")
PYEOF
)
echo "$ord417"
case "$ord417" in *"CC417 OK"*) ;; *) fail=1 ;; esac
