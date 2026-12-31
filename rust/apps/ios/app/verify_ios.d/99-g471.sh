# verify_ios 分段 99：组 [471] 组字折行/
# 提交量测单点（304 真机 8048 字 30 块：
# compose cost msFlush=102–167、msMeasure
# =85–132 约占 70%，keys=232–404 累计、
# frozenHits=sizeFits 同行零量测）。根治：
# 折行 needed 认锚定增量（锚高+marked 末
# 位行顶位移+一行尾重排裕量、首锚认
# marked 起点行顶），退化拍认全宽最坏行
# 数，flush 全程零 tv.sizeThatFits 全文量
# 测；提交拍只失效、真量测归 sizeThatFits
# 单点；量测账归零认 resetMeasure 单点。
# 负对照：回真量测封顶/删裕量/容量认拉丁
# 宽/散写 frozenH 归零任一即红。
echo "[471] 组字量测锚定增量+提交单点（负对照：全文真量测/删裕量/拉丁容量/散写归零即红）"
ord471=$(python3 - <<'PYEOF'
def read(p):
    try: return open(p).read()
    except Exception: return ""
def judge(compose, runsig, coord):
    return {
      "delta_anchor": "static func foldNeededDelta" in compose
          and "baseH + max(0, caretTop - baseCaretTop)" in compose
          and "+ step" in compose,
      "worst_fullwidth": "static func worstCaseLines" in compose
          and "width\n            / max(1, fontSize)" in compose,
      "flush_no_full_measure": "= tv.sizeThatFits(" not in runsig
          and "let trueH" not in runsig,
      "anchor_marked_start": "for: mr.start).minY" in runsig
          and "foldNeededDelta(" in runsig
          and "worstCaseLines(" in runsig,
      "commit_invalidate_only": 'neededVia = "commit"' in runsig
          and "via=\\(neededVia)" in runsig,
      "reset_single_point": compose.count("frozenH = -1") == 1
          and "mutating func resetMeasure()" in compose
          and compose.count("resetMeasure()") >= 3
          and "resetMeasure()" in coord
          and "frozenH = -1" not in coord,
    }
compose = read("MomentEditorCompose.swift")
runsig = read("MomentEditorRunSig.swift")
coord = read("MomentEditorRunCoordinator.swift")
base = judge(compose, runsig, coord)
bad = [k for k, v in base.items() if not v]
mutants = [
    judge(compose, runsig + "\nlet trueH = tv.sizeThatFits(x)", coord),
    judge(compose.replace("+ step", "+ 0"), runsig, coord),
    judge(compose.replace("width\n            / max(1, fontSize)",
                           "width\n            / max(1, fontSize * 0.6)"),
          runsig, coord),
    judge(compose, runsig,
          coord.replace("resetMeasure()", "compose.frozenH = -1")),
    judge(compose.replace("for: mr.start", "for: mr.end")
          if "for: mr.start" in compose else compose,
          runsig.replace("for: mr.start", "for: mr.end"), coord),
]
neg_ok = all(not all(m.values()) for m in mutants)
print("OK" if not bad and neg_ok else "FAIL " + ",".join(bad) + (" neg" if not neg_ok else ""))
PYEOF
)
if [ "$ord471" = "OK" ]; then echo "  ✓ [471] 组字量测锚定增量+提交单点+负对照"; else echo "  ✗ [471] $ord471"; fail=1; fi
