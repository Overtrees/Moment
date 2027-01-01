# verify_ios 分段 99：组 [481]（308 文末
# 组字推拉定责锁，汇合顺延）。负对照：
# 认领点身份变更决策行删/offsetjump 不带
# svId/contentH/四滚动面显式身份删任一即
# 红。行为判据：归零拍 svId 与 claim 行
# 同刻同值认身份重建、svId 不变认同面外
# 部写者，一行分责。
echo "[481] 滚动面身份四元组定责+显式身份恒定（负对照：删决策行/删 id 即红）"
ord481=$(python3 - <<'PYEOF'
hot = open("MomentEditorHotZone.swift").read()
follow = open("MomentEditorCaretFollow.swift").read()
content = open("MomentEditorViewContent.swift").read()

checks = {
  "claim_line_quadruple":
      "scroll-surface claim" in hot
      and all(f'"{n}' in hot or f"{n}=" in hot
              for n in ("svId", "oldId",
                        "oldInWin", "offset",
                        "contentH", "bounds"))
      and "src=editor-scroll" in hot,
  "claim_only_on_identity_change":
      "if old !== sv" in hot
      and hot.count("scroll-surface claim") == 1,
  "offsetjump_carries_svid":
      follow.count("svId=") >= 1
      and "offsetjump" in follow,
  "explicit_surface_ids":
      all(f'.id("editor-scroll-{n}")' in content
          for n in ("single", "col0",
                    "col1", "flow")),
  # 309 整替①改判（308 真机分责：身份
  # 恒定、同面系统写者）：scrollPosition
  # 锚行由禁转必，defaultScrollAnchor
  # 仍禁（锚认揭示裁决单源）。
  "scrollposition_anchor_present":
      content.count(".scrollPosition(") == 4
      and "defaultScrollAnchor" not in content,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord481" ] && ok "CC481 身份四元组在位" \
  || bad "CC481 缺项：$ord481"
