# verify_ios 分段 107：组 [387] 首页滚动条
# 隐藏（2026-12-28 用户定版：只藏样式、上下
# 滚动不变，长按指示条拖动随指示条失去——
# 系统无不可见可抓 API、不自研边缘拖拽层）。
# 负对照：任一首页形态摘隐藏、Web 规则出
# 首页作用域（去 :has(.container)）即红。
echo "[387] 首页滚动条隐藏（负对照：摘隐藏/出作用域即红）"
ord387=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
home = code("MomentHome.swift")
grid = code("MomentHomeGridView.swift")
css = open("../../web/styles/base.css").read()
hide = ".scrollIndicators(.hidden, axes: .vertical)"
checks = {
  "ios_list_hidden": home.count(hide) == 1,
  "ios_grid_hidden": grid.count(hide) == 1,
  "web_home_scope":
      "html:has(.container) { scrollbar-width: none; }" in css
      and "html:has(.container)::-webkit-scrollbar { display: none; }" in css,
  "web_global_kept":
      "::-webkit-scrollbar { width: 10px; height: 10px; }" in css,
}
for k, v in checks.items():
    print(k + "=" + ("1" if v else "0"))
PYEOF
)
if printf '%s\n' "$ord387" | grep -qv '=1$'; then
  bad "387 首页滚动条隐藏锁未过：$ord387"
else
  ok "387 首页指示条双形态+Web首页隐藏 滚动不变"
fi
