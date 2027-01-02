# verify_ios 分段 99：组 [517] 组字长帧
# msNote 根治（2027-01-02 真机 compose
# p95=47ms gt33=14、msNote=128 占大头）。
# 行为：光标行底 note 只认行 Y 变化盖戳，
# 两协调器 note 路径走 caretNoteRect 行几
# 何单查+同行缓存，不走全量 caretRect
# （super 强制布局+组字末 x 修正双
# selectionRects）；布局拍清缓存、锚字
# 认组字末前字。负对照：note 回潮
# caretRect/缓存判据删/布局不清即红。
echo "[517] 组字 msNote 行 Y 单查（负对照：caretRect 回潮/缓存删/不清账即红）"
ord517=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
sig = code("MomentEditorRunSig.swift")
run = code("MomentEditorRunCoordinator.swift")
blk = code("MomentEditorTextCoordinator.swift")
tv = code("MomentEditorTextView.swift")

def note_fn(s):
    i = s.find("func caretNoteRect()")
    if i < 0:
        return ""
    j = s.find("\n    }", i)
    return s[i:j] if j > i else s[i:]

def note_ok(s):
    f = note_fn(s)
    return all(k in f for k in [
        "noteLineRange", "noteLineKey",
        "anchor < r.location + r.length",
        "caretLineGeometry(",
        "selEnd - 1"]) \
        and "selectionRects" not in f \
        and f.count("caretRect(for:") <= 1

def callers_ok(r, b):
    i = r.find("func noteCaretWinBottom")
    seg = r[i:i + 700] if i >= 0 else ""
    return "caretNoteRect()" in seg \
        and "caretRect(for:" not in seg \
        and b.count("caretNoteRect()") >= 1

def cache_clear_ok(t):
    i = t.find("func layoutSubviews()")
    seg = t[i:i + 200] if i >= 0 else ""
    return "noteLineRange = nil" in seg \
        and "var noteLineRange" in t

checks = {
  "note": note_ok(sig),
  "callers": callers_ok(run, blk),
  "clear": cache_clear_ok(tv),
}
mutants = [
  callers_ok(run.replace(
      "caretNoteRect()",
      "caretRect(for: end)", 1), blk),
  note_ok(sig.replace(
      "anchor < r.location + r.length",
      "true", 1)),
  cache_clear_ok(tv.replace(
      "noteLineRange = nil", "", 1)),
  note_ok(sig.replace(
      "caretLineGeometry(",
      "selectionRects(", 1)),
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok
      else "")
PYEOF
)
[ -z "$ord517" ] && ok "CC517 组字 msNote 行 Y 单查在位" \
  || bad "CC517 缺项：$ord517"
