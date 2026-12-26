# verify_ios 分段 35：组 [300]（焦点认领噪声/tagscan 跃迁/长帧归因锁）。
echo "[300] 认领静默留账/tagscan跃迁记行/长帧残差归因（负对照：游程面no-window warn回潮/tagscan逐版本刷行/会话行缺longResidMs即红）"
ord300=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
rv = strip("MomentEditorRunView.swift")
hp = strip("MomentHomePerf.swift")
checks = {
  # 游程面未入窗静默留账与块面同口径，non-member 真异常 warn 保留
  "claim_silent_nowindow": "why=no-window" not in rv
      and "why=non-member" in rv
      and "attemptPendingFocusClaim" in rv,
  # tagscan 同篇同结论跃迁记行、跃迁清账
  "tagscan_transition": "tagscanLogged" in hp
      and "self.tagscanLogged.insert" in hp
      and "self.tagscanLogged.remove" in hp,
  # 长帧归因三数入会话行（info 导出可见）
  "long_resid": "longResidMs=" in hp
      and "longWorkTotal" in hp
      and "longCount" in hp,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord300" ] && ok "CC300 认领/tagscan/长帧归因在位" \
  || bad "CC300 缺项：$ord300"
