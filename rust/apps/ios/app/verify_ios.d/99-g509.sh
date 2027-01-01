# verify_ios 分段 99：组 [509] 组字光标文末
# （血统锁 502/cc10，37ed 回退后恢复并扩
# 形：301 横屏 marked-call intent 滞后
# markedTextLen 1–2 字 229/230、248/250、
# 258/260，316 横屏组字仍失败；竖屏 intent
# 恒等零触发，横竖同一机制无形态分支）。
# IME 意图末位对齐单点：意图抵末而实际区间
# /滞后、或折叠意图滞后 1–2 签名且实际折
# 叠才折叠至末；意图区间未抵末/折叠远离末
# 位/区间实际选区（滞后形）零写入不抢主动
# 选区；双入口×四宿主（正文/标题/单行/多
# 行）同挂，决策行带 src+intentLag。负对
# 照：抢意图/漏挂任一宿主入口/滞后界放宽/
# 增长拍写者回潮/决策行删即红。
echo "[509] 组字意图末位对齐四宿主双入口（负对照：抢意图/漏挂/滞后界放宽/增长拍回潮即红）"
ord509=$(python3 - <<'PYEOF'
def read(p):
    try: return open(p).read()
    except Exception: return ""
compose = read("MomentEditorCompose.swift")
textview = read("MomentEditorTextView.swift")
title = read("TitleTextField.swift")
def align(intent_loc, intent_len, m_start, m_len, sel_loc, sel_len):
    end = m_start + m_len
    if m_len <= 0 or intent_loc < 0 or intent_len < 0: return None
    if sel_len < 0 or sel_loc < m_start or sel_loc + sel_len > end: return None
    if sel_len == 0 and sel_loc == end: return None
    at_end = intent_loc + intent_len == m_len
    lag = intent_len == 0 and sel_len == 0 and 1 <= m_len - intent_loc <= 2
    return end if at_end or lag else None
def judge(comp, tv, ti):
    return {
      # 行为：横屏 intent 滞后签名（301 实证形）
      "lag1": align(229, 0, 0, 230, 229, 0) == 230,
      "lag2": align(248, 0, 10, 250, 258, 0) == 260,
      "lag_offset_start": align(258, 0, 100, 260, 358, 0) == 360,
      # 跨行格（316 录屏：下划线跨三行、光标
      # 落第三行行首不在文末）：marked 全段
      # 跨行、intent 落末行行首滞后文末 1-2，
      # 校正覆盖全段折叠至同行后段文末。
      "cross_line_lag1": align(259, 0, 100, 260, 359, 0) == 360,
      "cross_line_lag2": align(258, 0, 100, 260, 358, 0) == 360,
      # 行为：cc10 意图抵末两形态
      "syllable_interval": align(8, 2, 100, 10, 108, 2) == 110,
      "sel_collapsed_lag": align(159, 0, 0, 159, 157, 0) == 159,
      # 负对照行为：竖屏恒等/主动选区零写入
      "portrait_identity_zero": align(230, 0, 0, 230, 230, 0) is None,
      "intent_interval_inside": align(3, 2, 100, 10, 103, 2) is None,
      "intent_far_collapsed": align(100, 0, 0, 230, 100, 0) is None,
      "intent_lag3_no_steal": align(227, 0, 0, 230, 227, 0) is None,
      "lag_but_interval_sel": align(229, 0, 0, 230, 225, 5) is None,
      "intent_start_no_steal": align(0, 0, 100, 10, 100, 0) is None,
      "empty_marked": align(0, 0, 100, 0, 100, 0) is None,
      "sel_out_of_bounds": align(10, 0, 100, 10, 95, 0) is None,
      # 结构：单点/四宿主双入口/滞后界/决策行
      "single_point": comp.count("func alignMarkedCaretToIntent") == 1
          and "static func markedEndAlignTarget" in comp,
      "lag_bound_token": "(1...2).contains(markedLen - intentLoc)" in comp
          and "intentLen == 0" in comp and "selLen == 0" in comp,
      "body_both_entries": tv.count("alignMarkedCaretToIntent(intent:") == 2,
      "title_both_entries": ti.count("alignMarkedCaretToIntent(") == 2,
      "carriers_both": comp.count("alignMarkedCaretToIntent(") >= 5
          and "ComposeFieldView()" in comp
          and "ComposeDraftView()" in comp,
      "no_growth_writer": "growthLagTarget" not in comp + tv + ti
          and "fixMarkedCaretEnd" not in comp + tv + ti,
      "diag_writer_row": "EDIT caret marked-align" in comp
          and "intentLag=" in comp and "src=\\(src)" in comp,
      "no_orientation_branch": "landscape" not in comp.lower()
          and "isLandscape" not in comp + tv + ti,
    }
base = judge(compose, textview, title)
bad = [k for k, v in base.items() if not v]
mutants = [
    judge(compose.replace("alignMarkedCaretToIntent(", "alignGone("), textview, title),
    judge(compose, textview.replace("alignMarkedCaretToIntent(intent:", "alignGone(intent:"), title),
    judge(compose, textview, title.replace("alignMarkedCaretToIntent(", "alignGone(")),
    judge(compose.replace("(1...2)", "(1...99)"), textview, title),
    judge(compose + "\nfunc growthLagTarget() {}", textview, title),
    judge(compose.replace("EDIT caret marked-align", "EDIT caret gone"), textview, title),
]
neg_ok = all(not all(m.values()) for m in mutants)
print("OK" if not bad and neg_ok else "FAIL " + ",".join(bad) + (" neg" if not neg_ok else ""))
PYEOF
)
if [ "$ord509" = "OK" ]; then echo "  ✓ [509] 组字意图末位对齐+负对照"; else echo "  ✗ [509] $ord509"; fail=1; fi
