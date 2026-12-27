# verify_ios 分段 74：组 [339]（CI 收尾定性
# 2026-12-27，dispatch 轮 51975563043 假红根治）。
# 机制：recycle 两态 L1 景 ready 无内容锚可截到
# 纯页底空页，底栏扫描旧 exit 1 绕过 l1_gate
# 致 L1-GATE PASS 后整步仍红。负对照：内容落定
# 重截删除、扫描失败回 exit 1 绕账本、耗尽不记
# 景失败，任一回潮即红。
echo "[339] recycle两态内容落定重截/扫描失败入账本认l1_gate（负对照：纯底图冒充PASS、exit绕判定门回潮即红）"
ord339=$(python3 - <<'PYEOF'
wf = open("../../../../.github/workflows/ios-simulator.yml",
          encoding="utf-8", errors="ignore").read()
sc = open("MomentSimScenes.swift",
          encoding="utf-8", errors="ignore").read()
checks = {
  "content_retry": "CORE-CONTENT-RETRY" in wf
      and "recycle-select|recycle-confirm" in wf
      and 'launch_content_scan.py "sim-iphone-${scene}.png"'
          in wf,
  "content_relaunch": "CORE-CONTENT-RELAUNCH" in wf
      and 'launch_app "$UDID" "$scene"' in wf,
  "exhaust_recorded":
      'scene_fail_record "$scene" core-content-empty' in wf,
  "scan_routed":
      "scene_fail_record recycle-select recycle-actions-fail"
          in wf,
  "no_exit_bypass":
      'echo "RECYCLE-ACTIONS FAIL"; exit 1' not in wf,
  "selftest_kept": "RECYCLE-ACTIONS SELFTEST PASS" in wf,
  # 种子幂等（run 52143559438：每拉再软删 6 篇
  # 耗尽 memos，relaunch 落定门恒等超时）：
  # 补齐谓词在位、恒删 6 旧形零残留、落定门
  # 认待删非空、偏移绝对不累加。
  "seed_topup": "prefix(need)" in sc
      and "prefix(6)" not in sc,
  "ready_gate_pending":
      "pendingDeletions.isEmpty" in sc,
  "offset_absolute": "e.atMs + offsets" not in sc,
}
bad = [k for k, v in checks.items() if not v]
print("CC339 FAIL " + ",".join(bad) if bad
      else "CC339 OK")
PYEOF
)
if [ "$ord339" = "CC339 OK" ]; then
  ok "CC339 recycle内容落定重截+扫描失败入账本（判定门单点分流）"
else
  bad "CC339 recycle判定路由漂移：$ord339"
fi
