# verify_ios 分段 99：组 [493]（段尾邻卡
# 混排行原子命中锁）。2027-01-01 真机视频：
# 文本+标题原子混排行为游程存储末格（下邻
# 图片卡截断游程），点同行文本误开标题面板
# 、光标无法定位；314 钳宽后卡上混排仍复发
# （分片原点亦非字形界）。行为：原子命中矩
# 形 x 界认 caretRect 双端字形界、高认附件
# bounds，命中/未命中决策行带 face/frag/
# caretOff/storageLen 分责字段；景 atom-all
# 卡上靶四点断言。负对照：字形界或字段任一
# 回潮缺失即红。
echo "[493] 段尾原子命中面宽（负对照：分片不钳回潮即红）"
ord493=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
tv = code("MomentEditorTextView.swift")
sim = code("MomentSimNext.swift") + code("MomentSimExistingBlock.swift")

def clamped(s):
    i = s.find("func handleAtomTap")
    seg = s[i:]
    return (".attachment" in seg
        and "bounds.size" in seg
        and "caretRect(for: p0)" in seg
        and "caretRect(for: p1)" in seg
        and "x: caretX0" in seg
        and "r.maxY - s.height" in seg)

checks = {
  "att_clamp": clamped(tv),
  "diag_fields": all(k in tv for k in [
      "caretOff=", "storageLen=", "face=",
      "frag=", "src=editor-atom"]),
  "scene_tail": all(k in sim for k in [
      "sim-atom-tail", "tail-right",
      "tail-text", "tail-left", "tail-in"]),
}
mutants = [
  clamped(tv.replace("x: caretX0",
                     "x: r.minX")),
  clamped(tv.replace("bounds.size",
                     "bounds.origin")),
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok
      else "")
PYEOF
)
[ -z "$ord493" ] && ok "CC493 段尾原子命中面宽在位" \
  || bad "CC493 缺项：$ord493"
