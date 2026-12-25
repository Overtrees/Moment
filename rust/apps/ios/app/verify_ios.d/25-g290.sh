# verify_ios 分段 22：组 [290]（滚动结构锁）。
echo "[290] 游程成员锚一宿主多条目、层树普查决策行在位（负对照：逐成员锚 ZStack 回潮即红）"
ord290=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
rr = strip("MomentEditorRunRow.swift")
bt = strip("MomentBridgeUITest.swift")
rd = strip("MomentEditorRunDecor.swift")
rl = strip("MomentEditorRunLayout.swift")
checks = {
  "multi_anchor_used": "UITestAnchorMulti" in rr
      and "slice.map" in rr,
  "per_member_anchor_gone": "ForEach(slice)" not in rr,
  "multi_owner_per_entry":
      "owners[k] ?? UUID()" in bt
      and "unregisterAll" in bt,
  "multi_prunes_removed":
      "where !seen.contains(k)" in bt,
  "prod_stub_single_view":
      bt.count("struct UITestAnchorMulti") == 2,
  "census_line_fields":
      "layerCensusLine" in rd
      and "maxContents=" in rd
      and "src=editor-run" in rd,
  "census_info_level":
      ".info, layerCensusLine(tv)" in rl,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord290" ] && ok "CC290 滚动结构单点在位" \
  || bad "CC290 滚动结构缺项：$ord290"
