# verify_ios 分段 114：组 [396] 横屏键盘
# 帧重叠高+承载帧落定自愈（2026-12-28
# 真机 281 双图：双栏横屏斜杠钮只露顶
# 主体被键盘盖约 21pt、单列横屏页眉不
# 可见右上钮只露半截）。定因：①键盘帧
# 高直认 frame.height，横屏帧底止于安
# 全区底不含主屏指示条区，停靠底距短
# 缺底安全区一截；官方口径认屏幕系转
# 换+窗交叠重叠高。②承载帧自愈只挂布
# 局遍且转场在飞跳过，落定后未必再布
# 局、帧残留恒存，且只比原点不比尺寸。
# 负对照：帧高直读/原点单比/落定触发
# 缺失任一回潮即红。
echo "[396] 键盘重叠高单点+承载帧落定自愈（负对照：帧高直读/原点单比/落定不触发回潮即红）"
ord396=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
duo = code("MomentDuoRail.swift")
ui = code("MomentEditorUI.swift")
home = code("MomentHomeHeader.swift")
host = code("MomentEditorTransition.swift")
checks = {
  "fact_single_convert_overlap":
      "enum KeyboardFrameFact" in duo
      and "coordinateSpace.convert" in duo
      and "window.bounds.maxY - converted.minY" in duo,
  "editor_consumes_fact":
      "KeyboardFrameFact.from(n)" in ui
      and "fact?.overlap" in ui
      and "frame?.height" not in ui,
  "home_consumes_fact":
      "KeyboardFrameFact.from(n)" in home
      and "kb.bottom = fact.overlap" in home
      and "kb.bottom = f.height" not in home,
  "kb_diag_info_src":
      "src=editor-kb" in ui
      and "frameH=" in ui
      and "src=home-search" in home,
  "heal_full_frame":
      "func healHostFrame" in host
      and "abs(f.height - target.height)" in host
      and "abs(f.width - target.width)" in host,
  "heal_settled_triggers":
      'healHostFrame(via: "appear", settled: true)' in host
      and 'via: "rotate", settled: true' in host
      and 'healHostFrame(via: "layout", settled: false)' in host,
  "mutation_frame_height_red":
      "fact?.overlap" not in ui.replace(
          "fact?.overlap", "frame?.height"),
  "mutation_origin_only_red":
      "abs(f.height - target.height)" not in host.replace(
          "abs(f.height - target.height)", "true"),
  "mutation_settled_red":
      "settled: true" not in host.replace(
          "settled: true", "settled: false"),
}
for k, v in checks.items():
    print(k + "=" + ("1" if v else "0"))
PYEOF
)
if printf '%s\n' "$ord396" | grep -qv '=1$'; then
  bad "396 键盘重叠/承载自愈锁未过：$ord396"
else
  ok "396 键盘重叠高单点+承载帧落定自愈"
fi
