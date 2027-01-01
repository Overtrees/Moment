# verify_ios 分段 99：组 [493]（段尾邻卡
# 混排行原子命中锁）。2027-01-01 真机视频：
# 文本+标题原子混排行为游程存储末格（下邻
# 图片卡截断游程），点同行文本误开标题面板
# 、光标无法定位；中段原子正常。行为：原子
# 命中矩形宽高认附件 bounds 单源钳制（分片
# 只认原点/基线底），命中/未命中决策行带
# face/frag/caretOff/storageLen 分责字段；
# 景 atom-all 段尾靶三点断言。负对照：钳
# 制或字段任一回潮缺失即红。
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
        and "min(r.width, s.width)" in seg
        and "r.maxY - s.height" in seg)

checks = {
  "att_clamp": clamped(tv),
  "diag_fields": all(k in tv for k in [
      "caretOff=", "storageLen=", "face=",
      "frag=", "src=editor-atom"]),
  "scene_tail": all(k in sim for k in [
      "sim-atom-tail", "tail-right",
      "tail-text", "tail-in"]),
}
mutants = [
  clamped(tv.replace("min(r.width, s.width)",
                     "r.width")),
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
