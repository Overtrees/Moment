# verify_ios 分段 99：组 [471] 组字量测
# 改判血统（2026-12-31 组字系统行为整替）：
# 304 锚定增量/冻结账整删，组字高恒认系统
# sizeThatFits 逐拍自然增高，flush 只失效固
# 有尺寸+光标行底发布、零折行账消费。
# 负对照：冻结/锚账回潮、系统量测被拆即红。
echo "[471] 组字系统量测单点（负对照：冻结/锚账回潮即红）"
ord471=$(python3 - <<'PYEOF'
def read(p):
    try: return open(p).read()
    except Exception: return ""
def judge(compose, runsig, coord, runview, text):
    return {
      "zero_anchor_ledger": "foldNeeded" not in compose + runsig
          and "baseH" not in compose + runsig
          and "worstCaseLines" not in compose + runsig,
      "zero_frozen": "frozenH" not in compose + runsig + coord + runview + text
          and "foldPending" not in compose + runsig + runview,
      # 310 诊断瘦身改判：compose measure
      # 决策行删，认行为锚+诊断串零残留。
      "flush_system_measure": "via=system-sizeThatFits" not in runsig
          and "invalidateIntrinsicContentSize()" in runsig
          and "noteCaretWinBottom(tv)" in runsig,
      "system_size_faces": "tv.sizeThatFits(CGSize(" in runview
          and "tv.sizeThatFits(CGSize(" in text,
    }
compose = read("MomentEditorCompose.swift")
runsig = read("MomentEditorRunSig.swift")
coord = read("MomentEditorRunCoordinator.swift")
runview = read("MomentEditorRunView.swift")
text = read("MomentEditorText.swift")
base = judge(compose, runsig, coord, runview, text)
bad = [k for k, v in base.items() if not v]
mutants = [
    judge(compose + "\nvar frozenH = 0", runsig, coord, runview, text),
    judge(compose, runsig + "\nfoldNeededDelta(", coord, runview, text),
    judge(compose, runsig.replace("invalidateIntrinsicContentSize()", "anchor()"),
          coord, runview, text),
    judge(compose, runsig, coord,
          runview.replace("tv.sizeThatFits(CGSize(", "frozenSize("), text),
]
neg_ok = all(not all(m.values()) for m in mutants)
print("OK" if not bad and neg_ok else "FAIL " + ",".join(bad) + (" neg" if not neg_ok else ""))
PYEOF
)
if [ "$ord471" = "OK" ]; then echo "  ✓ [471] 组字系统量测单点+负对照"; else echo "  ✗ [471] $ord471"; fail=1; fi
