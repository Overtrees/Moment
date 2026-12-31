# verify_ios 分段 22：组 [287]（系统单写者锁）。
# 改判血统（259）：旧形态自研写者+系统单点递归中和
# require+短窗拒写守卫双写同一选区，16-49 日志证
# 系统写恒后至回词块末、影子光标；整替系统单写者，
# 本锁改守退役零残留+观测拍记账。
echo "[287] 系统单写者：自研选区写/中和/守卫零残留+观测拍 tap-place writer=system（负对照：任一双写面回潮即红，258影子光标实证）"
ord287=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
tv = strip("MomentEditorTextView.swift")
checks = {
  "no_neutralize": "neutralizeSystemSingleTap" not in tv
      and "neutralizedTaps" not in tv
      and "require(toFail:" not in tv,
  "no_writer_guard": "tapGuard" not in tv
      and "verdict=sel-rewrite-reject" not in tv
      and "verdict=sel-range-write" not in tv
      and "verdict=sel-textrange-write" not in tv,
  "no_own_writer": "handleEditTap" not in tv
      and "writer=system" in tv,
  "sel_write_kept": "verdict=sel-write" in tv
      and "override var selectedTextRange" in tv,
  "census_diag": "func tapCensus" in tv
      and "CursorAccessory" in tv
      and "sysTaps=" in tv,
  # 改判血统（2026-12-31 整替）：commit 决策行整删，改守零回写。
  "zero_writeback": "fixMarkedCaretEnd" not in tv
      and "growthLagTarget" not in tv,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord287" ] && ok "CC287 系统单写者在位" \
  || bad "CC287 系统单写者缺项：$ord287"
