# verify_ios 分段 99：组 [477] 组字系统行为
# 整替（2026-12-31 用户放行）：删选区三写者
# （marked 末位校正/增长拍校正/提交真往返）、
# 冻结高/折行账、组字心跳；选区恒系统单写
# 者，组字高认系统 sizeThatFits 逐拍自然增
# 高、超长换行认系统 TextKit 折行，揭示只
# 认系统事件回调。留结构性保留项：空段钳制
# 样式净化、点击定位与 reveal 单账
# （contentMargins+setContentOffset）不动。
# 血统：旧锁 283/293/395/399/405/407/408/
# 412/421/425/449/457/471 等同批改判。
# 2027-01-01 改判：零回写前提被横屏 intent
# 滞后 1–2（301+316 真机）证伪，IME 意图
# 末位对齐单点恢复（锁 509）；增长拍/提交
# 往返两写者维持整删、本锁零回潮判据不变。
# 负对照：任一写者/冻结消费/心跳回潮、钳制
# 净化被删、reveal 单账被拆即红。
echo "[477] 组字系统行为整替零回写/零冻结/零心跳（负对照：三写者/冻结/心跳回潮即红）"
ord477=$(python3 - <<'PYEOF'
import glob
def read(p):
    try: return open(p).read()
    except Exception: return ""
swift = {p: read(p) for p in glob.glob("*.swift")}
allswift = "\n".join(swift.values())
compose = swift.get("MomentEditorCompose.swift", "")
runsig = swift.get("MomentEditorRunSig.swift", "")
runview = swift.get("MomentEditorRunView.swift", "")
text = swift.get("MomentEditorText.swift", "")
follow = swift.get("MomentEditorCaretFollow.swift", "")
sim = swift.get("MomentSimCaretAnchor.swift", "")
WRITERS = ("fixMarkedCaretEnd", "growthLagTarget",
           "reassertComposeCaret", "markedCaretTarget",
           "lagFix", "reassertDue", "reassertPrev",
           "fixComposeCommitCaret", "noteComposeState")
FROZEN = ("frozenH", "frozenW", "foldPending",
          "baseH", "baseCaretTop", "foldNeeded",
          "foldWatchdog", "worstCaseLines",
          "caretCheckDue", "frozenHeight",
          "composeFrozenSize", "resetMeasure")
HEART = ("noteComposeHeartbeat", "composeHeartbeatAt",
         "heartbeatDue")
def judge(src, comp, rs, rv, tx, fol, sm):
    return {
      "zero_writers": all(w not in src for w in WRITERS),
      "zero_frozen": all(w not in src for w in FROZEN),
      "zero_heartbeat": all(w not in src for w in HEART),
      "zero_session": "ComposeSession" not in src,
      "clamp_retained": "func stripMarkedClampStyle" in comp
          and "stripMarkedClampStyle(markedText" in src,
      "system_size_run": "tv.sizeThatFits(CGSize(" in rv,
      "system_size_block": "tv.sizeThatFits(CGSize(" in tx,
      # 310 诊断瘦身改判：compose measure
      # 重复拍删行，量测入口认 gen/invalidate
      "flush_system_measure":
          "composeMeasureGen += 1" in rs
          and "EDIT compose measure" not in rs
          and "invalidateIntrinsicContentSize()" in rs,
      "reveal_single_ledger": "contentMargins(.top, top," in fol
          and "setContentOffset(" in fol
          and "caretEventAt" in fol,
      "scene_locks": "compose-zero-write" in sm
          and "compose-system-size" in sm,
    }
base = judge(allswift, compose, runsig, runview,
             text, follow, sim)
bad = [k for k, v in base.items() if not v]
mutants = [
    judge(allswift + "\nfunc fixMarkedCaretEnd() {}",
          compose, runsig, runview, text, follow, sim),
    judge(allswift + "\nvar frozenH = 0",
          compose, runsig, runview, text, follow, sim),
    judge(allswift + "\nfunc noteComposeHeartbeat() {}",
          compose, runsig, runview, text, follow, sim),
    judge(allswift.replace("stripMarkedClampStyle",
                           "stripGone"),
          compose.replace("stripMarkedClampStyle",
                          "stripGone"),
          runsig, runview, text, follow, sim),
    judge(allswift, compose, runsig, runview, text,
          follow.replace("setContentOffset(",
                         "scrollRectToVisible("), sim),
]
neg_ok = all(not all(m.values()) for m in mutants)
print("OK" if not bad and neg_ok else
      "FAIL " + ",".join(bad)
      + (" neg" if not neg_ok else ""))
PYEOF
)
if [ "$ord477" = "OK" ]; then echo "  ✓ [477] 组字整替零回写/零冻结/零心跳+负对照"; else echo "  ✗ [477] $ord477"; fail=1; fi
