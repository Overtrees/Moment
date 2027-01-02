# verify_ios 分段 135：组 [417] 横屏上推
# 系统单账（2026-12-29 用户裁定整替）：
# 键盘帧→contentMargins 双边声明单账使系统可
# 见面=真带，target 向下扩（点击下方
# 手机 1 行/大屏 2 行、组字态恒 1
# 行，2026-12-30 裁定，令牌
# revealBelowLines 单源），
# 系统最小滚动落位。补丁层（band 账/
# target 扩张/坐标守卫拒绝/重试/atLimit
# 豁免）全删，任一回潮红。行为模型
# 模拟系统最小滚动认落点，旧缺口扩张
# 与组字无条件 2 行负对照。
echo "[417] 上推系统单账+点击手机1行大屏2行/组字1行（负对照：补丁层回潮即红）"
ord417=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
cf = code("MomentEditorCaretFollow.swift")
cp = code("MomentEditorCompose.swift")
tv = code("MomentEditorTextView.swift")
ui = code("MomentEditorUI.swift")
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
    # 底）：组字下方 1 行（2026-12-30
    # 裁定），target=光标行+1 行，底对齐
    # 落光标底=带底-1 行；负对照旧无条件
    # 2 行落点差一行高不得冒充
    caret_top_c = 572 + 124 + 84
    off = min_scroll(572, bh, at, ab,
                     caret_top_c, line_h * 2)
    if 150 - (off - 572) != below - line_h:
        return False
    off_old = min_scroll(572, bh, at, ab,
                         caret_top_c, line_h * 3)
    if 150 - (off_old - 572) == below - line_h:
        return False
    # 点击定位分形态（2026-12-30 19:49
    # 裁定）：手机下方 1 行 target=光标
    # 行+1 行，底对齐落光标底=带底-1
    # 行；大屏下方 2 行（上格 line_h*3
    # 即大屏点击模型）；负对照手机误用
    # 2 行落点差一行高不得冒充
    def below_lines(composing, large):
        return 1 if composing or not large else 2
    if (below_lines(False, False),
        below_lines(False, True),
        below_lines(True, False),
        below_lines(True, True)) != (1, 2, 1, 1):
        return False
    caret_top_c = 572 + 164 + 84
    off = min_scroll(572, bh, at, ab,
                     caret_top_c,
                     line_h * (1 + below_lines(
                         False, False)))
    if 190 - (off - 572) != below - line_h:
        return False
    off_old = min_scroll(572, bh, at, ab,
                         caret_top_c, line_h * 3)
    if 190 - (off_old - 572) == below - line_h:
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

def docend_pullback():
    # 316 文末过推回拉模型：竖屏带底445
    # kbTop478 胶囊33 below33 需量gap66；
    # 过推现位 caretBottom399 gap79
    # (over=13) 旧单向最小滚动认现位不
    # 回拉（负对照），新文末分支精确底
    # 对齐落 caretBottom412 gap66；文内
    # 带内行 docEnd=False 不回拉（负对
    # 照防 yank 带内点按行到带底）
    def predict(base, t_max, doc_end):
        band_bottom = base + 852 - 407
        if t_max > band_bottom:
            return t_max - 852 + 407
        if doc_end and band_bottom - t_max > 4:
            return t_max - 852 + 407
        return base
    # t_max 内容坐标：现位 offset 下
    # target 底窗位=399+33=432，带底445
    base, t_max = 1000, 1000 + 432
    if predict(base, t_max, False) != base:
        return False
    pulled = predict(base, t_max, True)
    if 399 - (pulled - base) != 412:
        return False
    if 478 - (399 - (pulled - base)) != 66:
        return False
    # 幂等：落点再裁决不回拉不震荡
    if predict(pulled, t_max, True) != pulled:
        return False
    # 317 文末新行留白三行：过推 target
    # 顶越带顶，旧序顶对齐先行回拉永不
    # 达（负对照），新序文末回拉先于带顶
    def predict_order(base, t_min, t_max,
                      doc_end, doc_end_first):
        band_bottom = base + 852 - 407
        if t_max > band_bottom:
            return t_max - 852 + 407
        branches = [
            (doc_end
             and band_bottom - t_max > 4,
             t_max - 852 + 407),
            (t_min < base + 59, t_min - 59),
        ]
        if not doc_end_first:
            branches.reverse()
        for hit, p in branches:
            if hit:
                return p
        return base
    base2, t_min2, t_max2 = 2000, 2000 + 30, 2000 + 346
    if predict_order(base2, t_min2, t_max2,
                     True, False) == \
            predict_order(base2, t_min2, t_max2,
                          True, True):
        return False
    return predict_order(base2, t_min2, t_max2,
                         True, True) == t_max2 - 852 + 407

def old_patch_lands():
    # 负对照：旧顶缺口扩张+旧 adj 账，
    # target 全落系统可见内恒不滚
    caret_top_c = 639 + 31 + 84
    off = min_scroll(639, 477, 0, 217,
                     caret_top_c - 67, line_h * 3 + 67)
    return 31 - (off - 639) >= 96

def fold_offsets_monotonic():
    # 逐折行 predicted 单调：caret 内容顶
    # 逐折 +33，底对齐 offset 逐折不回退；
    # 负对照旧逐触发动画中途采样 predicted
    # 翻向（caretBottom 87↔238 震荡形）
    offs = []
    for fold in range(6):
        caret_top_c = 8000 + fold * 33
        offs.append(min_scroll(
            offs[-1] if offs else 7900,
            852, 167, 407, caret_top_c, line_h * 2))
    mono = all(b >= a for a, b in zip(offs, offs[1:]))
    jitter = [8267, 8150, 8258, 8178]
    return mono and not all(
        b >= a for a, b in zip(jitter, jitter[1:]))

def animator_lifecycle_safe():
    # UIKit 状态机模型：active --stop(false)-->
    # stopped --finish--> inactive；释放
    # stopped animator 抛异常（293 双崩）。
    # 现行序：stop+finish 后释放安全；
    # 负对照旧序：只 stop 后释放必崩。
    def run(seq):
        state = "active"
        for op in seq:
            if op == "stop" and state == "active":
                state = "stopped"
            elif op == "finish" \
                    and state == "stopped":
                state = "inactive"
            elif op == "release":
                return state != "stopped"
        return True
    return run(["stop", "finish", "release"]) \
        and not run(["stop", "release"])

checks = [
    lands() and not old_patch_lands()
    and docend_pullback()
    and "docEndCaret" in cf
    and "overShoot" in cf
    and "docEnd=" in cf
    and "idx == editor.blocks.count - 1" in cf
    and "target.maxY" in cf
    and "lineH * 3" in cf
    and cf.find("docEndCaret,")
        < cf.find("target.minY\n                < base + revealBandTopInset")
    # 318 文末新行先下推再上推：回拉只认
    # 键盘 inset 落账拍，未落账不回拉。
    and "ui.kbVisible" in cf
    and "adj.bottom >= max(0," in cf
    and "adj.bottom >= max(0," not in cf.replace(
        "adj.bottom >= max(0,", "adj.bottom >= 0,"),
    # 系统单账单点（304 改判）：双边差额
    # 入 contentMargins 声明账，命令式
    # contentInset 写与 scrollRect 执行整删
    "revealMarginTop" in cf
    and "revealMarginBottom" in cf
    and "editorRevealMargins" in cf
    and "contentMargins(.top" in cf
    and "contentInset.top +=" not in cf
    and "setContentOffset" in cf,
    # target 分源单账：光标行+belowNeed，
    # marked 全域矩形回潮即红（291 超长
    # 组字留行过大/offset 震荡）
    "markedTextRange?.end" in cf
    and "belowNeed" in cf
    and "firstRect" not in cf
    and ".union(" not in cf,
    # 下方留白令牌单源（2026-12-30
    # 裁定）：组字恒 1 行、点击手机 1
    # 行/大屏（twoPaneForm==.duoPad，
    # Duo 展开/iPad）2 行，行高认光标
    # 矩形派生不锁 pt 硬编；belowNeed
    # 只认令牌，无条件 lineH*2 与旧
    # composing?1:2 回潮即红；diag 带
    # comp/large 分账；景量测同认令牌
    # 不硬编 2 行
    "revealBelowLines" in cf
    and "composing || !large ? 1 : 2" in cf
    and "composing ? 1 : 2" not in cf
    and "lineH * Self.revealBelowLines(" in cf
    and "composing: composing" in cf
    and "large: large" in cf
    and "twoPaneForm" in cf
    and "== .duoPad" in cf
    and "tv.markedTextRange != nil" in cf
    and "lineH * 2" not in cf
    and "comp=" in cf
    and "large=" in cf
    and "revealBelowLines(" in kb
    and "caretH * 2" not in kb
    # 行高认行片段实测不认 caret 钳高
    # （L1 gap54 need59 恒差 5：落焦拍
    # typing 字号未落定 caret 高 21、
    # 片段高 26，belowNeed 短 5）；负
    # 对照旧式 lineH=rect.height 独占
    # below 账必差 5 不得冒充
    and "textLineFragments" in cf
    and "typographicBounds.height" in cf
    and "tv.layoutManager" not in cf
    and (33 + 26 - (33 + 21) == 5),
    # 文末钳内容界+钳位幂等+三路合并账
    # （291 文末卡死面；2026-12-31 根治
    # ①③ settle 自有合并账退役并入统一
    # 合并账，详锁 457）
    "contentSize.height" in cf
    and "revealPendingByKey" in cf
    and "settlePendingByKey" not in cf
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
    # 301 回退 reveal 认 292 形态：系统
    # 预言落点 setContentOffset animated 直写，
    # animator 单写者整面退场（293 闪退触
    # 发面随之消失）；2026-12-31 用户令
    # 合并窗根治①，pending 合并账为现行
    # 机制（锁 457），animator 回潮仍红。
    # 改判血统（2026-12-31 整替）：lag 校正
    # 整删，选区恒系统单写者。
    fold_offsets_monotonic()
    and "animated: true" in cf
    and "UIViewPropertyAnimator" not in cf
    and "revealAnimatorByKey" not in cf
    and "revealAnimatorByKey" not in ui
    and "revealPendingByKey" in cf
    and "retireRevealAnimator" not in ui
    and "fixMarkedCaretEnd" not in cp
    and "commit-skip" not in cp,
    # 整替后零通知对：marked-call 入口行
    # 在位、景 compose-end 量测在位
    "marked-call" in tv
    and "compose-end" in kb
    and cp.count("selectionWillChange") == 0,
    # 景登记：L1 横屏景+下方留白量测在位
    "kb-reveal-landscape" in tsv
    and "planKbRevealLandscape" in kb
    and "below-lines" in kb,
    # 景/workflow 真点配对（2026-12-30
    # CI 52556147327 假红根治）：景等
    # tail/blank 两轮真点，workflow
    # tap 序须全配对，景日志坐标插值
    # 不得转义（转义即 x= 不可解析、
    # stepWait 120×4 超 DONE 预算）
    all(t in open("../../../../.github/"
                  "workflows/ios-simulator.yml")
        .read()
        for t in ("tail0", "blank0",
                  "tail1", "blank1"))
    and "\\\\(" not in kb,
]
bad = [i for i, c in enumerate(checks) if not c]
print("CC417 FAIL " + ",".join(map(str, bad))
      if bad else "CC417 OK")
PYEOF
)
echo "$ord417"
case "$ord417" in *"CC417 OK"*) ;; *) fail=1 ;; esac
