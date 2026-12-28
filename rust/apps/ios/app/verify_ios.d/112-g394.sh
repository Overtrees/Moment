# verify_ios 分段 112：组 [394] 出包隔离
# 2026-12-28 281 链接红：落码树构建中途 main
# 推进致新旧 .o 混编；快照守卫硬停使整轮重跑。
# 根治：入口封存独立快照源树隔离构建，落码不扰，
# 产物回拷；链接前复核快照树未被改。
echo "[394] build-app2 出包隔离（负对照：撤隔离回落码树构建/封存不含 dirty 即红）"
ord394=$(python3 - <<'PYEOF'
s = open("build-app2.sh", encoding="utf-8").read()
checks = {
  "isolation_at_entry": 'MOMENT_BUILD_ISOLATED:-0}" != "1"' in s
      and s.index('MOMENT_BUILD_ISOLATED:-0}" != "1"')
          < s.index("01-core.sh"),
  "seal_covers_dirty": "git read-tree HEAD" in s
      and "git add -A" in s and "git write-tree" in s
      and "git archive \"$SNAP_TREE\"" in s,
  "seal_recheck_bounded": "for attempt in 1 2 3" in s
      and 'before" = "$after"' in s,
  "builds_snapshot_only": 'MOMENT_BUILD_ISOLATED=1 bash "$SNAP_DIR/src/' in s,
  "artifact_copyback": 'cp -a "$SNAP_DIR/src/rust/apps/ios/app/build/." "$OUT/"' in s
      and "SNAPSHOT.txt" in s,
  "recheck_before_link": s.index("09-home-status.sh")
      < s.index('!= "$SRC_SNAPSHOT"')
      < s.index("10-tail.sh"),
  "mutation_red": "git add -A" not in s.replace("git add -A", "git add"),
}
for k, v in checks.items():
    print(k + "=" + ("1" if v else "0"))
PYEOF
)
if printf '%s\n' "$ord394" | grep -qv '=1$'; then
  bad "394 出包隔离锁未过：$ord394"
else
  ok "394 build-app2 快照源树隔离构建+产物回拷+链接前复核"
fi
