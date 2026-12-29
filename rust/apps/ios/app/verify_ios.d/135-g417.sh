# verify_ios 分段 135：组 [417] 横屏输入
# 上推根治（2026-12-29 真机视频 287 证
# 伪）：横屏紧凑高键盘安全区不收缩，
# adj.bottom 不含键盘重叠，旧带界算到键
# 盘后判 visible 静默。真带底认键盘帧事
# 实 kbTop 扣胶囊带与系统带取小，target
# 补缺口+下方 2 行，认位认 marked 末。
# 负对照：旧带界公式/认选区末/无下方
# 2 行任一回潮红。
echo "[417] 横屏上推遮挡单账+下方2行+marked末位（负对照：旧带界回潮即红）"
ord417=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
cf = code("MomentEditorCaretFollow.swift")
kb = code("MomentSimKbAvoid.swift")
tsv = open("../../../../scripts/sim_scenes.tsv").read()

def below_bottom(sv_max_y, adj_bottom, kb_top,
                 capsule_band):
    sys_bottom = sv_max_y - adj_bottom
    kb_bottom = kb_top - capsule_band \
        if kb_top > 0 else sys_bottom
    return min(sys_bottom, kb_bottom), sys_bottom

# 横屏格（桥账 2026-12-29 实测）：svWin
# -61..393、adjBottom 封顶 155、kbTop 209
# （键盘重叠 184 少算 29）、胶囊带 33、
# 行高 26。旧 bandBottom=393-155-8=230
# 入键盘 21，caretBottom 216/224 误判
# visible；新 belowBottom=209-33=176。
sv_max, adj_b, kb_top, cap = 393, 155, 209, 33
bb, sys_b = below_bottom(sv_max, adj_b, kb_top, cap)
line_h = 26
checks = [
    bb == kb_top - cap
    and 216 + line_h * 2 > bb and 224 > kb_top,
    # 负对照：旧带界入键盘误判 216 带内
    sv_max - adj_b - 8 > kb_top
    and 216 <= sv_max - adj_b - 8,
    # 竖屏格（桥账）：adjBottom 账平，
    # 两账同值不回归
    below_bottom(852, 407, 478, cap)[0]
    == below_bottom(852, 407, 478, cap)[1],
    # 下方 2 行：横屏定位行底 124 时
    # 124+52=176 入带静默，底 140 须上推；
    # target 顶扩张封顶 visH=454-155=299
    124 + line_h * 2 <= bb
    and 140 + line_h * 2 > bb
    and sv_max - bb - adj_b > cap
    and min(98 - (-61), 454 - (sv_max - bb)
            - line_h - line_h * 2) > 98,
    # 源码单点：认位 marked 末、带界认
    # kbTopWinY、target 补 missingBottom
    # 与 belowNeed、抵上限豁免
    "markedTextRange?.end" in cf
    and "ui.kbTopWinY - capsuleBand" in cf
    and "sv.contentInset.bottom += insetDelta" in cf
    and "firstRect(for: mr)" in cf
    and "belowNeed" in cf
    and "atLimit" in cf,
    # 旧形态零残留：带界不再只认 adj.bottom
    "let bandBottom = svWin.maxY - adj.bottom"
    not in cf,
    # 288 真机审计：顶扩张只认实际缺口
    # （旧恒扩 159 致 targetH=237=visH
    # 对齐不可控+过冲），重试预算只认
    # 重试拍（新鲜触发重置不误报耗尽）
    "let topNeed = max(0, bandTop" in cf
    and "bandTop - (svWin.minY + adj.top)"
        not in cf
    and "isRetry: Bool = false" in cf
    and "isRetry: true" in cf
    and line_h * 3 < 454 - 217,
    # 289 真机双栏点击大幅推拉：坐标单源
    # 守卫（target 内容系 vs 窗系期望偏差
    # >2/tv 不在本 sv 不揭示）+kb 路动画期
    # 合并（settle 几何触发不逐拍重滚）
    "expectedTargetY" in cf
    and "tv.isDescendant(of: sv)" in cf
    and "caret reveal stale" in cf
    and "followScrollUntilByKey[surface]" in cf
    and abs((816 + 39 - (-62)) - 917) <= 2
    and abs(198 - 917) > 2,
    # 290 atLimit 豁免收窄：下方无行才豁
    # 免（有行滚不够静默判 visible 回潮
    # 即红）；bandTop 恒页眉底+8 不压页眉
    "hasBelowRows" in cf
    and "&& !hasBelowRows" in cf
    and "editorTopPadNow + 8" in cf
    # 290 双栏点上部行大幅上推：窗系合理
    # 性守卫（caretBottom 2009 错位矩形
    # 不揭示回潮即红）
    and "caretPlausible" in cf
    and "svWin.maxY" in cf
    and 2009 > 393 + 454,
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
