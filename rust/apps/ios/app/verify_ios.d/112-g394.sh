# verify_ios 分段 112：组 [394] 构建快照守卫
# 2026-12-28 281 链接红：构建中途 main 推进，
# 早段 duorail.o 旧、晚段调用方新，链接报
# editorKbBottomPad 未定义。守卫：入口快照
# HEAD+工作树哈希、链接前复核不一致硬停。
echo "[394] build-app2 源码快照守卫（负对照：守卫撤除/复核移至链接后即红）"
ord394=$(python3 - <<'PYEOF'
s = open("build-app2.sh", encoding="utf-8").read()
checks = {
  "snapshot_at_entry": "SRC_SNAPSHOT=$(src_snapshot)" in s
      and s.index("SRC_SNAPSHOT=$(src_snapshot)")
          < s.index("01-core.sh"),
  "snapshot_covers_tree": "git rev-parse HEAD" in s
      and "git diff HEAD --binary" in s
      and "ls-files --others" in s,
  "recheck_before_link": s.index("09-home-status.sh")
      < s.index('!= "$SRC_SNAPSHOT"')
      < s.index("10-tail.sh"),
  "hard_stop": "新旧 .o 混编禁止链接" in s
      and "exit 1" in s[s.index('!= "$SRC_SNAPSHOT"'):],
  "mutation_red": '!= "$SRC_SNAPSHOT"' not in s.replace(
      '!= "$SRC_SNAPSHOT"', '== "$SRC_SNAPSHOT"'),
}
for k, v in checks.items():
    print(k + "=" + ("1" if v else "0"))
PYEOF
)
if printf '%s\n' "$ord394" | grep -qv '=1$'; then
  bad "394 构建快照守卫锁未过：$ord394"
else
  ok "394 build-app2 快照守卫入口记账+链接前复核硬停"
fi
