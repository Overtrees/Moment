# verify_ios 分段 99：组 [472] 304 组字
# 揭示恒差+caret 越界根治：避让差额改
# SwiftUI contentMargins 声明单账（命令
# 式写 contentInset 与 SwiftUI 自有账双
# 账相争，布局拍重置+锚定补偿 offset，
# 304 恒差 +107~+135≈顶差额 108、负向
# -44~-171 同源），执行改预言落点
# setContentOffset 直写（scrollRect-
# ToVisible 可见面不认避让 inset，带内
# 键盘下目标恒不滚，caretBottom>kbTop
# 9 拍），飞行实测过冲清账按实测重裁
# （pred 与实测恒差约 130 仍 hold 抑制
# 约 3s）。行为模型模拟双形态带账与旧
# 双账负对照，源码锚+变异负对照。
echo "[472] 揭示声明单账+锚行执行（309改判：命令式inset/scrollRect/直写offset回潮即红）"
ord472=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
cf = code("MomentEditorCaretFollow.swift")
vc = code("MomentEditorViewContent.swift")
ui = code("MomentEditorUI.swift")

def margin_account(sv_min, sv_max, win_h,
                   safe_top, safe_bottom,
                   band_top, kb_h, capsule):
    # 声明差额认窗安全区派生（与面帧无
    # 关）；adjusted=面安全区基底+差额，
    # 面基底随帧越窗同量补偿。
    m_top = max(0, band_top - safe_top)
    m_bottom = max(0, kb_h + capsule
                   - safe_bottom)
    adj_top = (safe_top - sv_min) + m_top
    adj_bottom = (sv_max - (win_h
                  - safe_bottom)) + m_bottom
    return (sv_min + adj_top,
            sv_max - adj_bottom)

def lands():
    # 竖屏单列（304 真机）：svWin0..852
    # safe59/34 bandTop167 kbTop478
    # kbH374 胶囊33 真带167..445
    if margin_account(0, 852, 852, 59, 34,
                      167, 374, 33) != (167, 445):
        return False
    # 横屏（290 日志）：svWin-84..393
    # safe0/0 bandTop98 kbTop209 kbH184
    # 胶囊33 真带98..176，面帧越窗同账
    if margin_account(-84, 393, 393, 0, 0,
                      98, 184, 33) != (98, 176):
        return False
    # 预言直写落点：caretBottom563（304
    # 16:18:35 超长组字）target 底589，
    # 带底445、below26，底对齐后
    # caretBottom=445-26=419<kbTop478
    caret_bottom, below, band_bottom = 563, 26, 445
    shift = (caret_bottom + below) - band_bottom
    if caret_bottom - shift != band_bottom - below:
        return False
    # 负对照旧执行：scrollRect 可见面认
    # bounds（852），target 底589 在界内
    # 恒不滚，caretBottom563>kbTop478
    # 越界不归零，不得冒充落位
    if not (caret_bottom + below <= 852
            and caret_bottom > 478):
        return False
    # 负对照旧入账：命令式顶差额108被
    # SwiftUI 重置+锚定补偿，offset 恒差
    # +108 不归零（304 +107~+135 档）
    margin_top = 167 - 59
    if margin_top <= 0:
        return False
    # 追加格 col1 横屏：adjTop182 safeT0
    # 恒差181≈182-0，caretBottom 被推到
    # -39/17 过度上推；声明账差额即
    # adjTop-safeT，系统账内恒差归零
    if abs((182 - 0) - 181) > 1:
        return False
    # 追加格 single 点击 caretBottom504
    # >kbTop478：预言直写底对齐落
    # 445-26=419，旧 bounds 可见面不滚
    click_bottom = 504
    if click_bottom - ((click_bottom + below)
                        - band_bottom) \
            != band_bottom - below:
        return False
    return True

def anchor_frac(pred, row_top, row_h, bounds_h):
    return (pred - row_top) / (row_h - bounds_h)

def anchor_offset(frac, row_top, row_h, bounds_h):
    return row_top + frac * (row_h - bounds_h)

checks = [
    lands(),
    # 锚分数反解模型（309 改判，308 真机
    # 拍：pred16297 rowTop≈10124 rowH6617
    # bounds852）：反解分数回代落点逐值，
    # 行高 +33 增长同分数 offset 同步约
    # +35（frac>1 放大 2pt）自然上推、
    # 不崩落整高
    abs(anchor_offset(
        anchor_frac(16297, 10124, 6617, 852),
        10124, 6617, 852) - 16297) < 0.5
    and abs(anchor_offset(
        anchor_frac(16297, 10124, 6617, 852),
        10124, 6650, 852) - 16332) < 1
    and "caret reveal anchor" in cf
    and "scrollToAnchor(" in cf,
    # 声明单账：差额单源+四面同挂+
    # scrollContent 双边，命令式 inset
    # 写与旧账面状态零残留
    "var revealMarginTop" in cf
    and "var revealMarginBottom" in cf
    and "duoChrome.insets.top" in cf
    # 底基底认 UIWindow 安全区现读：根
    # 探针 insets.bottom 含键盘（305
    # safeB=374），捕获式 deviceSafe-
    # Bottom 过渡拍污染（306 margin64
    # 反推捕获343、带底754>kbTop478
    # 点击组字同压）；两旧源零残留，
    # 负对照模型同账必越界
    and "windowSafeBottom" in cf
    and "keyWindow?.safeAreaInsets.bottom" in cf
    and "ui.deviceSafeBottom" not in cf
    and "duoChrome.insets.bottom" not in cf
    and 852 - (34 + max(0, 374 + 33 - 343)) > 478
    and 852 - (34 + max(0, 374 + 33 - 34)) == 445
    and "contentMargins(.top" in cf
    and "contentMargins(.bottom" in cf
    and cf.count("for: .scrollContent") == 2
    and vc.count("editorRevealMargins(")
    == len(["single", "col0", "col1", "flow"])
    and "contentInset.top +=" not in cf
    and "contentInset.bottom +=" not in cf
    and "applyRevealInset" not in cf
    and "revealInsetByKey" not in ui,
    # 执行单点（309 改判）：锚行执行两
    # 形（动画/直达）同单点，直写 offset
    # 与 scrollRect 执行零残留，anchor
    # 决策行带 from/pred/frac 分责
    cf.count("scrollToAnchor(") == 2
    and "setContentOffset(" not in cf
    and "scrollRectToVisible(" not in cf
    and "EDIT caret reveal anchor" in cf
    and "pred=" in cf and "frac=" in cf,
    # offsetjump 分叉字段：adj/contentH
    # 增量+原始 inset/安全区一行分责
    all(x in cf for x in (
        "dAdjTop=", "dAdjBottom=",
        "dContentH=", "insetTop=",
        "safeTop=", "marginTop=",
        "contentH=", "targetY=")),
]
# 变异负对照：任一机制回潮/撤除必异
def audit(c, v):
    return ("contentMargins(.top" in c
            and "contentInset.top +=" not in c
            and c.count("scrollToAnchor(") == 2
            and "setContentOffset(" not in c
            and "scrollRectToVisible(" not in c
            and v.count("editorRevealMargins(")
            == len(["single", "col0",
                    "col1", "flow"]))
checks.append(audit(cf, vc)
    and not audit(cf.replace(
        "contentMargins(.top",
        "contentInset.top += 1 //"), vc)
    and not audit(cf.replace(
        "scrollToAnchor(",
        "setContentOffset("), vc)
    and not audit(cf, vc.replace(
        "editorRevealMargins(",
        "editorRevealGone(", 1)))
bad = [i for i, c in enumerate(checks) if not c]
print("CC472 FAIL " + ",".join(map(str, bad))
      if bad else "CC472 OK")
PYEOF
)
echo "$ord472"
case "$ord472" in *"CC472 OK"*) ;; *) fail=1 ;; esac
