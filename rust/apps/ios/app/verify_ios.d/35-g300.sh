# verify_ios 分段 35：组 [300]（滚动恢复文末尾区锁）。
echo "[300] 滚动恢复文末尾区：pick 平铺内容线（间隙/尾区锚上方最近块 frac>1 编码越界量、仅页眉回 nil）/load 去 frac 上钳/景文末腿（负对照：间隙回 nil 删锚/尾区钳 frac=1/frac 上钳 1 任一回潮即红）"
ord300=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
sr = strip("MomentEditorScrollRestore.swift")
scene = strip("MomentSimSettle.swift")
checks = {
  # pick 间隙/尾区锚上方最近块、frac 不钳 1
  "pick_tiling": "max(by: { $0.top < $1.top })" in sr
      and "frac: (topLine - prev.top) / prev.h" in sr,
  "no_frac_clamp1": "frac: 1," not in sr
      and "min(max(f, 0), 1)" not in sr
      and sr.count("frac: max(f, 0)") == 2,
  # 仅页眉区回 nil（首块之上）
  "header_only_nil": "topLine >= first.top" in sr,
  # 景文末腿真 pop 离开重进断言回内容底
  "tail_leg": "wide-tail-restore" in scene
      and "maxY + 400" in scene
      and "maxY - 40" in scene,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord300" ] && ok "CC300 滚动恢复文末尾区在位" \
  || bad "CC300 滚动恢复文末尾区缺项：$ord300"
