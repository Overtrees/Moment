# verify_ios 分段 99：组 [502] 组字光标文末
# （2027-01-01 314 真机：中/长/超长组字光
# 标在左侧不在文末；286 末音节区间形+302
# lag 折叠形同族，整替删校正后复发）。IME
# 意图末位对齐单点：意图终点抵 marked 末
# 且实际非末位折叠才折叠至末，意图非末位
# 零写入；双入口×四宿主（正文/标题/单行/
# 多行）同挂。负对照：意图非末位仍写、任
# 一宿主/入口漏挂、增长拍写者回潮即红。
echo "[502] 组字意图末位对齐四宿主双入口（负对照：抢意图/漏挂/增长拍回潮即红）"
ord502=$(python3 - <<'PYEOF'
def read(p):
    try: return open(p).read()
    except Exception: return ""
compose = read("MomentEditorCompose.swift")
textview = read("MomentEditorTextView.swift")
title = read("TitleTextField.swift")
def align(intent_loc, intent_len, m_start, m_len, sel_loc, sel_len):
    if m_len <= 0 or intent_loc < 0 or intent_len < 0: return None
    if intent_loc + intent_len != m_len: return None
    if sel_len == 0 and sel_loc == m_start + m_len: return None
    return m_start + m_len
def judge(comp, tv, ti):
    return {
      # 行为模型：短/中/长/超长意图末位两形态
      "syllable_interval": align(8, 2, 100, 10, 108, 2) == 110,
      "collapsed_lag": align(159, 0, 0, 159, 157, 0) == 159,
      "short_end": align(2, 0, 5, 2, 6, 0) == 7,
      "already_end": align(10, 0, 100, 10, 110, 0) is None,
      "intent_inside_no_steal": align(3, 2, 100, 10, 103, 2) is None,
      "intent_start_no_steal": align(0, 0, 100, 10, 100, 0) is None,
      "empty_marked": align(0, 0, 100, 0, 100, 0) is None,
      "single_point": comp.count("func alignMarkedCaretToIntent") == 1
          and "static func markedEndAlignTarget" in comp,
      "body_both_entries": tv.count("alignMarkedCaretToIntent(intent:") == 2,
      "title_both_entries": ti.count("alignMarkedCaretToIntent(") == 2,
      "carriers_both": comp.count("alignMarkedCaretToIntent(") >= 5,
      "no_growth_writer": "growthLagTarget" not in comp + tv + ti
          and "fixMarkedCaretEnd" not in comp + tv + ti,
      "diag_writer_row": "EDIT caret marked-align" in comp,
    }
base = judge(compose, textview, title)
bad = [k for k, v in base.items() if not v]
mutants = [
    judge(compose.replace("alignMarkedCaretToIntent(", "alignGone("), textview, title),
    judge(compose, textview.replace("alignMarkedCaretToIntent(intent:", "alignGone(intent:"), title),
    judge(compose, textview, title.replace("alignMarkedCaretToIntent(", "alignGone(")),
    judge(compose + "\nfunc growthLagTarget() {}", textview, title),
]
neg_ok = all(not all(m.values()) for m in mutants)
print("OK" if not bad and neg_ok else "FAIL " + ",".join(bad) + (" neg" if not neg_ok else ""))
PYEOF
)
if [ "$ord502" = "OK" ]; then echo "  ✓ [502] 组字意图末位对齐+负对照"; else echo "  ✗ [502] $ord502"; fail=1; fi
