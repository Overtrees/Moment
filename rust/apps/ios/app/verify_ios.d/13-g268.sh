# verify_ios 分段 13：组 [268]（GRIDSWIPE 网格卡
# 左滑/长按口径锁，线 V）。
echo "[GRIDSWIPE] 网格卡左滑揭示/长按多选锁（线 V：网格卡与 List 同口径左滑揭示置顶/删除、长按 0.45s 进多选；contextMenu 长按呈现退役零残留；横向捕获/纵向放行轴向锁定、吸附阈值与全滑不触发、单揭示协调、辅助功能等价入口、L1 决策行 src=grid、景与 CI 门禁登记）"
GRIDSWIPEOUT=$(python3 - <<'PYEOF'
import glob, json
src = {}
for f in glob.glob("*.swift"):
    src[f] = open(f, encoding="utf-8", errors="ignore").read()
problems = []
def need(name, cond):
    if not cond: problems.append(name)
ms = src.get("MomentHomeMultiSelect.swift", "") + src.get("MomentHomeGridSwipe.swift", "")
grid = src.get("MomentHomeGrid.swift", "")
scenes = src.get("MomentSimScenes.swift", "")
sim = src.get("MomentSimHomeGrid.swift", "")
wf = open("../../../../.github/workflows/ios-simulator.yml", encoding="utf-8", errors="ignore").read()
# 1 contextMenu 退役：网格尾修饰器无菜单呈现、旧仲裁注记零残留
need("GRIDSWIPE-1 menu-retired", ".contextMenu" not in ms and "菜单仅在非多选态" not in ms and "长按菜单补" not in grid)
# 2 左滑揭示机制：拖拽/轴向锁定/钳位/吸附阈值/决策行
need("GRIDSWIPE-2 swipe-mechanism", all(k in ms for k in ["DragGesture(minimumDistance: 10)", "btnW: CGFloat { 74 }", "func rubber", "* 0.35", "predictedEndTranslation", "-revealW / 2", "HOME grid swipe open", "HOME grid swipe settled", "src=grid", "response: 0.32"]))
# 3 单揭示协调单点：store 承载 + 修饰器读写
need("GRIDSWIPE-3 single-reveal", "@Published var gridRevealId" in ms and ms.count("gridRevealId") >= 4)
# 4 长按多选与 List 左滑回归面保留
need("GRIDSWIPE-4 longpress-and-list", "minimumDuration: 0.45" in ms and "enterFromRow(id: memo.id)" in ms and ".swipeActions" in ms and "allowsFullSwipe: false" in ms)
# 5 辅助功能等价入口 + 五语键
need("GRIDSWIPE-5 a11y-actions", ".accessibilityActions" in ms and 'Lang.t(\n                        "list.multi_select")' in ms or '"list.multi_select"' in ms)
langs = {}
for f in glob.glob("../../web/lang/*.json"):
    langs[f] = json.load(open(f, encoding="utf-8"))
need("GRIDSWIPE-6 lang-key", len(langs) == 5 and all("list.multi_select" in v for v in langs.values()))
# 6 景登记 + CI 门禁 + Diag 锚
need("GRIDSWIPE-7 scene-gate", all(k in scenes for k in ['"home-grid-swipe"', '"home-grid-swipe-portrait"', '"home-list-swipe"']) and "openHomeGridSwipeScene" in sim and "gridswipe scrollclose" in sim and "GRIDSWIPE GATE PASS" in wf and "HOME grid swipe" in src.get("MomentDiagCoverage.swift", ""))
# 7 负对照：揭示钮动作走既有单点闭包（onPin/onDelete），不新开删除/置顶路径
build = ""
for f in sorted(glob.glob("build-app2.d/*.sh")):
    build += open(f, encoding="utf-8", errors="ignore").read()
need("GRIDSWIPE-8 build-register", build.count("MomentHomeGridSwipe.swift") == 252 and '-primary-file "$HERE/MomentHomeGridSwipe.swift"' in build and '"$OUT/gridswipe.o"' in build)
need("GRIDSWIPE-9 action-singlepoint", "closeReveal()\n                    onPin()" in ms and "closeReveal()\n                    onDelete()" in ms and "softRemove" not in src.get("MomentHomeGridSwipe.swift", ""))
# 10 轴向取消残留复位单点 + 定轴 L1 决策行（线 V 判别账 P1/P2）
need("GRIDSWIPE-10 axis-reset-diag", "mag < swipe.prevMag - 40" in ms and "HOME grid swipe axis=" in ms and ms.count("swipe.axis = 0") >= 3)
print("GRIDSWIPE FAIL: " + "; ".join(problems) if problems else "GRIDSWIPE OK")
PYEOF
)
if [ "$GRIDSWIPEOUT" = "GRIDSWIPE OK" ]; then
  ok "GRIDSWIPE-1..9 菜单退役/左滑机制/单揭示/长按与List回归/辅助入口/五语键/景门禁/build登记/动作单点"
else
  bad "GRIDSWIPE 网格左滑口径漂移：$GRIDSWIPEOUT"
fi
