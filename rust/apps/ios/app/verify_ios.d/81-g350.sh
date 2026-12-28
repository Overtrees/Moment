# verify_ios 分段 81：组 [350] 横屏编辑页布局
# 根治（2026-12-27 真机三图）：菜单锚认编辑
# ZStack 同系帧（insets 跨树替代退役）、双栏
# 显隐认窗宽（安全区宽误杀退役）、承载帧原
# 点自愈、设置通用-编辑组双栏默认开关。负
# 对照：任一机制回潮即红。
echo "[350] 横屏布局根治（负对照：跨树锚/安全区宽判双栏/无自愈/设置开关缺失即红）"
ord350=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
panels = code("MomentEditorViewPanels.swift")
view = code("MomentEditorView.swift")
capsule = code("MomentEditorHeaderCapsule.swift")
duo = code("MomentDuoRail.swift")
trans = code("MomentEditorTransition.swift") + code("MomentEditorTransitionHost.swift") # 线N合读随拆分
settings = code("MomentSettings.swift")
checks = {
  # 菜单锚同系：pad 只认同系钮帧，insets 不入式。
  "anchor_same_tree": "moreBtnLocalFrame" in panels
      and "duoChrome.insets" not in panels
      and 'coordinateSpace(name: "editorChain")' in view
      and 'frame(in: .named(' in capsule,
  # 双栏显隐认窗宽单源，入参只作回落。
  "twopane_win_width": "winSize.width > 0 ? winSize : size"
      in duo and "twoPaneCapable" in duo,
  # 承载帧原点自愈 + 决策行。
  "host_heal": "hostframe heal" in trans
      and "src=editor-host" in trans
      and "view.frame = nav.view.bounds" in trans
      and "origin: .zero" in trans
      and "viewWillTransition" in trans,
  # 界面视觉编辑卡组退役（2026-12-28）：
  # 双栏开关只编辑菜单、默认键保留。
  "settings_twopane":
      "twoPaneCapable" not in code(
          "MomentTextSize.swift")
      and "editorIndependentScroll." in code(
          "MomentEditorModelDragExport.swift")
      and "twoPaneCapable" not in settings,
  # 菜单锚决策行在位。
  "menu_diag": "src=editor-menu" in view
      and "EDIT menu anchor" in view,
}
bad = [k for k, v in checks.items() if not v]
print("NL350 FAIL " + ",".join(bad) if bad
      else "NL350 OK")
PYEOF
)
if [ "$ord350" = "NL350 OK" ]; then
  ok "NL350 横屏布局根治（同系锚/窗宽双栏/承载自愈/设置编辑组/决策行）"
else
  bad "NL350 横屏布局根治漂移：$ord350"
fi
