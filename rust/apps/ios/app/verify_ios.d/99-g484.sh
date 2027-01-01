# verify_ios 分段 99：组 [484]（309 文末
# 组字推拉根治锁）。负对照：任一滚动面删
# scrollPosition/scrollTargetLayout、揭示
# 执行回潮 setContentOffset/飞行账、锚决
# 策行删任一即红。行为判据：308 真机身
# 份恒定（svId 不变）下 offset 每折行崩
# 落约 tv 整高，执行须认系统锚单写者，
# 预言落点只作锚分数反解不直写 offset。
echo "[484] 揭示锚行整替+手动飞行整删（负对照）"
ord484=$(python3 - <<'PYEOF'
follow = open("MomentEditorCaretFollow.swift").read()
content = open("MomentEditorViewContent.swift").read()
ui = open("MomentEditorUI.swift").read()
hot = open("MomentEditorHotZone.swift").read()
checks = {
  "four_surface_scrollposition":
      all(f'"{n}"),' in content
          for n in ("single", "col0",
                    "col1", "flow"))
      and content.count(".scrollPosition(") == 4,
  "scroll_target_layout_single_point":
      content.count(".scrollTargetLayout()") == 2
      and "func rowStack" in content,
  "no_manual_offset_writer":
      "sv.setContentOffset" not in follow
      and "revealFlightByKey" not in follow
      and "revealFlightByKey" not in ui
      and "revealFlightByKey" not in hot,
  "anchor_execution_single_point":
      follow.count("scrollToAnchor(") == 2
      and "caret reveal anchor" in follow
      and "frac=" in follow,
  "anchor_state_four_surfaces":
      all(f"scrollAnchorId{n}" in ui
          for n in ("Single", "Col0",
                    "Col1", "Flow"))
      and "scrollAnchorUnitByKey" in ui,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord484" ] && ok "CC484 锚行整替在位" \
  || bad "CC484 缺项：$ord484"
