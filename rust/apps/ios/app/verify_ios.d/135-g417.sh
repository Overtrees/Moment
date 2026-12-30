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

def sys_lands():
    # D 线系统档（血统改判）：target=光标行
    # 零下扩，底对齐落光标底=带底（below=0），
    # 下方2行认系统行为+below2 量测判读；
    # 负对照下扩回潮落点必异（below=2行）。
    # 相对判据（272 棘轮）：落点认带底变量
    # below（同 lands 格真带 98..below），不抄
    # 带底数值字面。
    band_top, below = 98, 176
    at, ab = inset_account(-84, 393, band_top, 209, 33)
    caret_top_c = 572 + 164 + 84
    off = min_scroll(572, 477, at, ab,
                     caret_top_c, line_h)
    if 190 - (off - 572) != below:
        return False
    off2 = min_scroll(572, 477, at, ab,
                      caret_top_c, line_h * 3)
    return 190 - (off2 - 572) == below - line_h * 2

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
            852, 167, 407, caret_top_c, line_h * 3))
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
    and sys_lands()
    # D 线系统档 belowNeed 恒0 分支在位，
    # 删分支（下扩回潮）即红
    and "SystemBehaviorGate.on" in cf
    and "? 0 : min(lineH * 2" in cf
    and "sys=" in cf,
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
    # 292 抖动根治：触发合并+自有动画
    # 单写者+手滚守卫，animated:true
    # 逐拍重启回潮即红；offset 单调模型。
    # 293 闪退根治：animator 状态机必须
    # 收口——stop(false) 进 stopped 态，
    # 释放前必 finish(.current) 回
    # inactive；只 stop 不 finish 即旧
    # 必崩调用序（负对照模型），任一
    # stopAnimation(false) 无配对
    # finishAnimation 即红。
    fold_offsets_monotonic()
    and animator_lifecycle_safe()
    and "revealPendingByKey" in cf
    and "revealAnimatorByKey" in cf
    and "UIViewPropertyAnimator" in cf
    and "retireRevealAnimator" in cf
    and "retireRevealAnimator" in ui
    and "stopAnimation(false)" in ui
    and "finishAnimation(at: .current)" in ui
    and ui.count("stopAnimation(false)")
        <= ui.count("finishAnimation(at:")
    and "stopAnimation" not in cf
    and "addCompletion" in cf
    and "revealAnimatorDestByKey" in cf
    and "anim-interrupt" in cf
    and "animated: false" in cf
    and "animated: true" not in cf
    and "isDragging" in cf
    and "revealAnimatorByKey" in ui,
    # 292 光标文末：组字校正零通知对/零
    # 全文档 ensure（提交拍面保留）、
    # 写者点入口行在位、景音节 intent+
    # compose-end 量测在位
    "marked-call" in tv
    and "compose-end" in kb
    and cp.count("selectionWillChange") == 1,
    # 景登记：L1 横屏景+下方2行量测在位
    "kb-reveal-landscape" in tsv
    and "planKbRevealLandscape" in kb
    and "below2" in kb,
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
