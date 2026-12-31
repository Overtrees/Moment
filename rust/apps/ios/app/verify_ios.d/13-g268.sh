# verify_ios 分段 13：组 [268]（CI 红根治静态门，线 AB）。
echo "[268] CI 景门禁静态锁（等待窗令牌单点/实测帧通道/环境单点/景注册表完整；负对照：任一硬编码短窗、估式坐标、pillow 散写、注册表缺景回潮即红）"
WF266="../../../../.github/workflows/ios-simulator.yml"
LIB266="../../../../scripts/sim_ci_lib.sh"
REG266="../../../../scripts/sim_scenes.tsv"
ALLOW266="../../../../scripts/sim_coord_allowlist.txt"
# 腿一：等待窗令牌单点——workflow env 定义四令牌、lib 消费、
# workflow 内无 wait_done/wait_ready 硬编码数值窗。
tok268=$(python3 - "$WF266" "$LIB266" <<'PYEOF'
import sys
wf = open(sys.argv[1]).read(); lib = open(sys.argv[2]).read()
bad = [t for t in ("SIM_DISPATCH_BUDGET", "SIM_READY_BUDGET",
       "SIM_SETTLE_BUDGET", "SIM_INSTALL_BUDGET")
       if wf.count("\n  " + t + ":") != 1 or lib.count(t) < 1]
print(",".join(bad))
PYEOF
)
[ -z "$tok268" ] && ok "四令牌单点在位（workflow env 恰一定义 + lib 消费）" \
  || bad "令牌缺失/重复：$tok268"
hard266=$(grep -E 'wait_done "[^"]+" [0-9]+|wait_ready [^|]* [0-9]+( |\|)' "$WF266" || true)
[ -z "$hard266" ] && ok "workflow 无硬编码等待窗（全走令牌/注册表）" \
  || bad "workflow 硬编码等待窗回潮：$(echo "$hard266" | head -2 | tr '\n' ' ')"
sb268=$(python3 - "$WF266" <<'PYEOF'
import re, sys
# 行为锁：每处 wait_done 调用同行必带 $(scene_budget 预算；
# scene_budget 另可作自定义截止（next-caret NC_END）不计恒等。
lines = open(sys.argv[1]).read().splitlines()
waits = [ln for ln in lines if re.search(r"\bwait_done\s", ln)]
unbudgeted = [ln for ln in waits if "$(scene_budget" not in ln]
print(f"{len(waits)-len(unbudgeted)}/{len(waits)}")
PYEOF
)
[ "${sb268%/*}" = "${sb268#*/}" ] && [ "${sb268%/*}" -gt 0 ] \
  && ok "wait_done 预算全认注册表 scene_budget（带预算/调用 $sb268）" \
  || bad "wait_done 预算未全认注册表（带预算/调用 $sb268）"
# 腿二：实测帧通道——Sim 景文件禁 bounds 比例估算点按点；
# workflow idb 点按禁字面数值坐标。白名单条须带 owner:deadline。
est266=$(grep -nE 'bounds\.(width|height) \* 0\.' MomentSim*.swift || true)
if [ -n "$est266" ]; then
  bad "估式坐标回潮（bounds 比例点按）：$(echo "$est266" | head -2 | tr '\n' ' ')"
else
  ok "Sim 景无 bounds 比例估算点按点"
fi
lit266=$(python3 - "$WF266" <<'PYEOF'
import re, sys
bad = []
for i, ln in enumerate(open(sys.argv[1], encoding="utf-8"), 1):
    if not re.search(r"idb ui (tap|swipe|longpress)\b", ln):
        continue
    if "--help" in ln:
        continue
    seg = re.split(r"\|\||&&|;", ln[ln.index("idb ui"):])[0]
    toks = seg.split()
    j = 0
    while j < len(toks):
        t = toks[j]
        if t == "--duration":
            j += 2
            continue
        if t == "--udid":
            j += 2
            continue
        if re.fullmatch(r"-?[0-9]+(\.[0-9]+)?", t):
            bad.append(f"{i}:{t}")
        j += 1
print(" ".join(bad))
PYEOF
)
[ -z "$lit266" ] && ok "workflow idb 派发无字面数值坐标（全认实测帧变量）" \
  || bad "workflow idb 字面坐标回潮：$(echo "$lit266" | head -2 | tr '\n' ' ')"
if [ -f "$ALLOW266" ]; then
  badallow266=$(grep -v '^#' "$ALLOW266" | grep -v '^$' | grep -v 'owner:' || true)
  [ -z "$badallow266" ] && ok "坐标白名单条均带 owner:deadline" \
    || bad "坐标白名单缺 owner:deadline：$badallow266"
fi
# 腿三：环境单点——pillow 安装全 workflow 恰一处（venv 步）。
pil266=$(grep -E 'pip[0-9]* install.*pillow' "$WF266" | grep -vc '/tmp/simvenv/bin/pip' || true)
[ "$pil266" = "0" ] && ok "pillow 安装单点（venv 步，job 间同式）" \
  || bad "pillow 安装散写回潮（非 venv 式 $pil266 处）"
sv268=$(python3 - "$WF266" "../../../../.github/actions/sim-build/action.yml" <<'PYEOF'
import sys
wf = open(sys.argv[1]).read() + open(sys.argv[2]).read()
writes = wf.count("tee sim-versions.txt")
checks = wf.count("xcode_version=Xcode") + wf.count("sdk_version=27")
print(f"{writes}/{checks}")
PYEOF
)
[ "${sv268%/*}" -gt 0 ] && [ "$(( ${sv268%/*} * 2 ))" = "${sv268#*/}" ] \
  && ok "环境版本清单入 sim-versions.txt（每 job 写清单/双版本核恒等 $sv268）" \
  || bad "环境版本清单写/核不恒等（$sv268）"
# 腿四：景注册表完整——workflow audit case 景名均在注册表
# （模式景 kb-search-* 等以族登记）、预算 ≥ 派发令牌、
# quarantine 条带 owner:deadline、surfaces 非空。
reg266=$(python3 - "$WF266" "$REG266" <<'PYEOF'
import re, sys
wf = open(sys.argv[1]).read()
reg = {}
for ln in open(sys.argv[2]):
    if ln.startswith('#') or not ln.strip():
        continue
    f = ln.rstrip('\n').split('\t')
    reg[f[0]] = f
bad = []
# workflow case 景名（audit 分发 case 标签）
names = set()
subj = None
for ln in wf.splitlines():
    cm = re.match(r'\s*case\s+"?\$(scene|AUDIT)"?\s+in\s*(.*)$', ln)
    if cm:
        subj = cm.group(1)
        rest = cm.group(2)
        if 'esac' in rest:
            subj = None
        continue
    if subj:
        if re.match(r'\s*esac\b', ln):
            subj = None
            continue
        m = re.match(r'\s+([a-z0-9][a-z0-9*|-]*)\s*\)', ln)
        if m:
            for n in m.group(1).split('|'):
                names.add(n)
core = {k for k, f in reg.items() if len(f) > 2 and f[2].strip() == '1'}  # core 集认注册表 core 列，不写死景名
for n in sorted(names):
    if n in ('*',) or n.startswith('measure-'):
        continue
    if n.endswith('*'):
        fam = n[:-1]
        if not any(k.startswith(fam) for k in reg):
            bad.append(f"模式景族 {n} 注册表无成员")
        continue
    if n not in reg and n not in core:
        bad.append(f"景 {n} 未入注册表")
mtok = re.search(r"^  SIM_DISPATCH_BUDGET: '(\d+)'", wf, re.M)
dispatch = int(mtok.group(1)) if mtok else None
if dispatch is None:
    bad.append("workflow SIM_DISPATCH_BUDGET 令牌缺失")
for scene, f in reg.items():
    if len(f) < 7:
        bad.append(f"注册表 {scene} 列数不足")
        continue
    if f[6].strip() not in ('done', 'screenshot'):
        bad.append(f"注册表 {scene} verdict 列错 {f[6]}")
    if not f[4].strip():
        bad.append(f"注册表 {scene} surfaces 空")
    try:
        if dispatch is not None and int(f[3]) < dispatch:
            bad.append(f"注册表 {scene} 预算 {f[3]} < 派发令牌 {dispatch}")
    except ValueError:
        bad.append(f"注册表 {scene} 预算非数值 {f[3]}")
    q = f[5].strip()
    if q != '-' and not re.match(r'^[a-z0-9-]+:\d{4}-\d{2}-\d{2}$', q):
        bad.append(f"注册表 {scene} quarantine 格式错 {q}（须 owner:YYYY-MM-DD）")
    # 线 BU 等级列（R52）：level 必填合法；L1 景须行为
    # 断言（verdict=done）；截图景不得标 L1。
    if len(f) < 8 or f[7].strip() not in ('L1', 'L2', 'L3', 'NL'):
        bad.append(f"注册表 {scene} level 列缺失或非法")
    elif f[7].strip() == 'L1' and f[6].strip() != 'done':
        bad.append(f"注册表 {scene} L1 景 verdict 非 done")
print('；'.join(bad[:6]))
PYEOF
)
[ -z "$reg266" ] && ok "景注册表完整（景名/预算/quarantine/surfaces/level）" \
  || bad "景注册表不完整：$reg266"
# 腿五：消费方映射与分叉处置机器在位。
for f266 in ../../../../scripts/sim_consumer_scenes.sh ../../../../scripts/ci_divergence.sh ../../../../scripts/regen_counts.sh; do
  [ -f "$f266" ] && ok "机器在位 $f266" || bad "机器缺失 $f266"
done
leg5268=$(python3 - "$WF266" <<'PYEOF'
import sys
wf = open(sys.argv[1]).read()
bad = []
if wf.count("sim_consumer_scenes") < 1:
    bad.append("消费方景计算缺失")
if wf.count("scene_inconclusive") + wf.count("SCENE-INCONCLUSIVE") < 2:
    bad.append("INCONCLUSIVE 判读分流缺失")
# 线 CD 定向判定锁行为：选景认 MODE/CORE/MATRIX 输出契约、
# 核心段认 CORE_LIST、matrix 认定向门；负对照：main 自动
# 全量（refs/heads/main 触发 FULL_MATRIX）回潮即红。
consumer = open("../../../../scripts/sim_consumer_scenes.sh", encoding="utf-8", errors="ignore").read()
for k in ("MODE=", "CORE=", "MATRIX=", "fallback-full-l1"):
    if k not in consumer:
        bad.append(f"定向选景契约缺失 {k}")
for k in ("CORE_LIST", "steps.gate.outputs.run", "DIRECTED mode="):
    if k not in wf:
        bad.append(f"定向判定接线缺失 {k}")
if "refs/heads/main) FULL_MATRIX=1" in wf:
    bad.append("main 自动全量回潮（定向口径违例）")
print("；".join(bad))
PYEOF
)
[ -z "$leg5268" ] && ok "消费方景计算 + INCONCLUSIVE 判读分流在位" \
  || bad "腿五缺失：$leg5268"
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
# 改判（2026-12-27 B族清账）：SZ216 拆分后 gridRevealId 承载迁
# MomentMultiSelectStore、网格 ForEach(memos) 迁 MomentHomeGridView，
# 取材面随迁，单揭示/不折叠判据不变。
ms = src.get("MomentHomeMultiSelect.swift", "") + src.get("MomentHomeGridSwipe.swift", "") + src.get("MomentMultiSelectStore.swift", "")
grid = src.get("MomentHomeGrid.swift", "") + src.get("MomentHomeGridView.swift", "")
scenes = src.get("MomentSimScenes.swift", "")
sim = src.get("MomentSimHomeGrid.swift", "") + src.get("MomentSimHomeGridSwipe.swift", "")
wf = open("../../../../.github/workflows/ios-simulator.yml", encoding="utf-8", errors="ignore").read()
# 1 contextMenu 退役：网格尾修饰器无菜单呈现、旧仲裁注记零残留
need("GRIDSWIPE-1 menu-retired", ".contextMenu" not in ms and "菜单仅在非多选态" not in ms and "长按菜单补" not in grid)
# 2 左滑揭示机制：拖拽/轴向锁定/钳位/吸附阈值/决策行
need("GRIDSWIPE-2 swipe-mechanism", all(k in ms for k in ["UIPanGestureRecognizer(", "func rubber", "* 0.35", "predictedDx: tx + vx * 0.25", "-revealW / 2", "HOME grid swipe open", "HOME grid swipe settled", "src=grid", "response: 0.32"]))
# 2b 动态圆钮（线 AJ；2026-12-28 线 I 改判：三钮缩小去文字、钳 [44,52]×0.23、图标 0.42 居中实心族，锁 [400] 细账）：钮径按卡宽派生、揭示=钮径+18、圆钮面、决策行带 d/ratio；固定 74×2 矩形口径退役零残留
need("GRIDSWIPE-11 dynamic-circle", all(k in ms for k in ["struct GridSwipeMetrics", "cardW * 0.23", "min(52, max(44", "diameter * 0.42", "Circle().fill(color)", "trailingInset: 10, leadGap: 8", "d=\\(Int(metrics.diameter))", "ratio=", "setMetrics(cardW:"]) and "74×2" not in ms and "static let revealW" not in ms and "labelSize" not in ms)
# 2c 网格不折叠（2026-12-22 用户裁定对齐 Web）：叠卡层/折叠药丸/展开点按整套退役
# 零残留，网格子列全显；景 11/12 认注册表全显（nofold）+ 多选/左滑 + 卡面对齐像素门
need("GRIDSWIPE-12 grid-nofold", all(k not in grid for k in ["if stacked {", "squareFoldPill", "DynFace", "shownInSublist"]) and "ForEach(memos)" in grid and all(k in sim for k in ["gridswipe nofold ", "gridswipe nofoldmulti", "gridswipe nofoldswipe"]) and "grid_swipe_pixel_scan.py facealign" in wf and "gridswipe nofold PASS" in wf)
# 3 单揭示协调单点：store 承载 + 修饰器读写
need("GRIDSWIPE-3 single-reveal", "@Published var gridRevealId" in ms and ms.count("gridRevealId") >= 4)
# 4 长按多选与 List 左滑回归面保留
need("GRIDSWIPE-4 longpress-and-list", "minimumDuration: 0.45" in ms and "enterFromRow(id: memo.id)" in ms and ".swipeActions" in ms and "allowsFullSwipe: false" in ms)
# 5 辅助功能等价入口 + 五语键
need("GRIDSWIPE-5 a11y-actions", ".accessibilityActions" in ms and 'Lang.t(\n                        "list.multi_select")' in ms or '"list.multi_select"' in ms)
langs = {}
for f in glob.glob("../../web/lang/*.json"):
    langs[f] = json.load(open(f, encoding="utf-8"))
need("GRIDSWIPE-6 lang-key", len(langs) > 0 and all("list.multi_select" in v for v in langs.values()) and len({frozenset(v) for v in langs.values()}) == 1)  # 认语言目录集：键集恒等，不锁语种数
# 6 景登记 + CI 门禁 + Diag 锚
need("GRIDSWIPE-7 scene-gate", all(k in scenes for k in ['"home-grid-swipe"', '"home-grid-swipe-portrait"', '"home-list-swipe"']) and "openHomeGridSwipeScene" in sim and "gridswipe scrollclose" in sim and "GRIDSWIPE GATE PASS" in wf and "HOME grid swipe" in src.get("MomentDiagCoverage.swift", ""))
# 7 负对照：揭示钮动作走既有单点闭包（onPin/onDelete），不新开删除/置顶路径
build = ""
for f in sorted(glob.glob("build-app2.d/*.sh")):
    build += open(f, encoding="utf-8", errors="ignore").read()
need("GRIDSWIPE-8 build-register", build.count("MomentHomeGridSwipe.swift") == build.count("MomentApp.swift") > 0 and '-primary-file "$HERE/MomentHomeGridSwipe.swift"' in build and '"$OUT/gridswipe.o"' in build)
need("GRIDSWIPE-9 action-singlepoint", "closeReveal()\n                    onPin()" in ms and "closeReveal()\n                    onDelete()" in ms and "softRemove" not in src.get("MomentHomeGridSwipe.swift", ""))
# 10 轴向取消残留复位单点 + 定轴 L1 决策行（线 V 判别账 P1/P2）
need("GRIDSWIPE-10 axis-reset-diag", "HOME grid swipe axis=1" in ms and "HOME grid swipe axis=2" in ms and ms.count("axisLogged = false") >= 2 and "axis2Logged = false" in ms)
print("GRIDSWIPE FAIL: " + "; ".join(problems) if problems else "GRIDSWIPE OK")
PYEOF
)
if [ "$GRIDSWIPEOUT" = "GRIDSWIPE OK" ]; then
  ok "GRIDSWIPE-1..9 菜单退役/左滑机制/单揭示/长按与List回归/辅助入口/五语键/景门禁/build登记/动作单点"
else
  bad "GRIDSWIPE 网格左滑口径漂移：$GRIDSWIPEOUT"
fi

# PDFCORNERS：导出圆角比例制（fix_pdf_card_corners_20261219）
# 块/卡面半径 cqw 单源、表格 px 族单列、行内半径字体族保留 px、
# 自绘主题半径随 k 缩放、radiusCardL 认 cqw 解析。负对照：旧 px
# 形（"\(Int(Radius.cardS))px"）复活即红。
PDFCORNERSOUT=$(
python3 - <<'PYEOF'
import glob
src = {}
for f in glob.glob("Moment*.swift"):
    src[f] = open(f, encoding="utf-8", errors="ignore").read()
problems = []
def need(name, cond):
    if not cond: problems.append(name)
sty = src.get("MomentExportStyles.swift", "")
media = src.get("MomentExportPdfDrawMedia.swift", "")
blocks = src.get("MomentExportPdfDrawBlocks.swift", "")
need("PDFCORNERS-1 vars-cqw", all(k in sty for k in [
    '"--radius-10", String(format:', 'Radius.mdImage / 393 * 100',
    '"--radius-md-face", String(format:', 'T.mdFaceRadius / 393 * 100',
    '"--radius-22", String(format:', 'Radius.cardS / 393 * 100',
    '"--radius-32", String(format:', 'Radius.cardL / 393 * 100',
    '"--radius-33", String(format:', 'Radius.titleCapsule / 393 * 100']))
need("PDFCORNERS-2 table-px-family", '"--radius-md-table",' in sty
    and sty.count("var(--radius-md-table)") >= 5
    and ".md-table-wrap{" in sty
    and "border-radius:var(--radius-md-table)" in sty)
need("PDFCORNERS-3 inline-px-kept", all(k in sty for k in [
    '"--radius-md-inline",', '"--radius-md-inline-face",',
    '"--radius-md-highlight",'])
    and 'T.mdFaceInlineRadius))px' in sty)
need("PDFCORNERS-4 draw-scaled", all(k in media for k in [
    "T.mdFaceRadius\n                * (PdfDrawEngine.pageW / 393)",
    "Radius.cardS\n                * (PdfDrawEngine.pageW / 393)",
    "min(Radius.titleCapsule"])
    and "PdfDrawTheme.parseVW($0)" in blocks
    and "Radius.cardL * scaleK" in blocks)
need("PDFCORNERS-5 no-px-revival", '"\\(Int(Radius.cardS))px"' not in sty
    and '"\\(Int(Radius.cardL))px"' not in sty
    and sty.count('Int(T.mdFaceRadius))px') == 1)
print("PDFCORNERS FAIL: " + "; ".join(problems) if problems else "PDFCORNERS OK")
PYEOF
)
if [ "$PDFCORNERSOUT" = "PDFCORNERS OK" ]; then
  ok "PDFCORNERS-1..5 圆角 cqw 单源/表格 px 族/行内保留/自绘缩放/旧形零残留"
else
  bad "PDFCORNERS 导出圆角口径漂移：$PDFCORNERSOUT"
fi

# [270] 景等级与注册表同步锁（线 BU，R51/R52；合流时与线 BP [269] 撞号改 [270]）：
# ios_scenes 清单与桥景目录集合恒等（漂移静默即红）；
# manifest 等级口径：L3 不得入 release-e2e/deploy 档、
# 桥景 lock_contract 合法值、sim 注册表无重名行。
echo "[270] 景等级/注册表同步锁（线 BU：ios_scenes 集合恒等 + 等级档位口径 + 注册表无重名）"
SCENELEVEL269=$(python3 - <<'PYEOF269'
import json, re
bad = []
man = json.load(open("../../../../tests/l1_manifest.json", encoding="utf-8"))
ios = man["ios_scenes"]
man_names = [s["name"] for s in ios]
if len(man_names) != len(set(man_names)):
    bad.append("ios_scenes 重名")
drv = open("MomentBridgeUITestDriver.swift", encoding="utf-8").read()
cat = set(re.findall(r'UITestScenarioDef\(\s*name: "([^"]+)"', drv))
scn = open("MomentBridgeScenarios.swift", encoding="utf-8").read()
desc = set(re.findall(r'BridgeScenarioDescriptor\(\s*id: "([^"]+)"', scn))
impl = cat | desc
if set(man_names) != impl:
    bad.append("ios_scenes 与目录差集 impl-only=%s manifest-only=%s" % (sorted(impl - set(man_names))[:4], sorted(set(man_names) - impl)[:4]))
for s in ios:
    if s["level"] not in ("L1", "L2", "L3"):
        bad.append("桥景 %s level 非法" % s["name"])
    if s["lock_contract"] not in ("behavior", "structure", "diag"):
        bad.append("桥景 %s lock_contract 非法" % s["name"])
    if s["level"] == "L3" and s["ios_tier"] == "release-e2e":
        bad.append("桥景 %s L3 入 release-e2e" % s["name"])
    if s["level"] == "L1" and s["ios_tier"] == "ondemand":
        bad.append("桥景 %s L1 降 ondemand" % s["name"])
for p in man["probes"]:
    if p["level"] == "L3" and p["tier"] == "deploy":
        bad.append("探针 %s L3 入 deploy" % p["name"])
reg = [ln.split("\t")[0] for ln in open("../../../../scripts/sim_scenes.tsv", encoding="utf-8") if ln.strip() and not ln.startswith("#")]
if len(reg) != len(set(reg)):
    bad.append("sim 注册表重名行")
print("; ".join(bad[:6]))
PYEOF269
)
[ -z "$SCENELEVEL269" ] && ok "[270] ios_scenes 集合恒等 + 等级档位口径 + 注册表无重名" \
  || bad "[270] 景等级/注册表漂移：$SCENELEVEL269"

# [271] 判定门锁（线 BW，用户 2026-12-20 裁定）：判定结论
# 只认 L1 全绿。锁行为不锁文本：以合成注册表实跑
# sim_ci_lib 判定函数负对照（L2 红→门绿登记、L1 红→门
# 红、注册表缺口红→门红、core 红→门红、L2 无结论→绿、
# L1 无结论→红、matrix 红→登记绿）；workflow 须消费
# l1_gate/matrix_gate 逐项收集（景内硬 exit 回潮即红）。
echo "[271] 判定门锁（线 BW：L1 全绿判定 + 非 L1 登记 + 逐项收集 + 分支静态判定）"
GATE271=$(python3 - "$WF266" <<'PYEOF271'
import re, sys
wf = open(sys.argv[1]).read()
bad = []
if wf.count("l1_gate || exit 1") < 1:
    bad.append("workflow 未消费 l1_gate")
if wf.count("matrix_gate") < 1:
    bad.append("workflow 未消费 matrix_gate")
if wf.count("scene_fail_record") < 1 or wf.count("matrix_fail_record") < 1:
    bad.append("失败登记收集缺失")
m = re.search(r"run_one_scene\(\) \{(.*?)\n          \}\n", wf, re.S)
if not m:
    bad.append("run_one_scene 逐景收集缺失")
elif "exit 1" in m.group(1):
    bad.append("景内硬 exit 回潮（须 return 归本景）")
if "BRIDGE-SIM FAIL (collected)" in wf:
    bad.append("桥景整轮硬红回潮")
# 分支静态判定（BY 遗留）：rust-web 静态段须随分支 push
# 同跑，静态红合入前暴露（#518 实证只在 main 暴露）。
rw = open("../../../../.github/workflows/moment-rust-web.yml").read()
if '[ "$CORE_FAIL" = "1" ] &&' in wf:
    bad.append("核心段判定裸测试收尾（绿时步尾退出码 1 误红）")
if "'fix/**'" not in rw or "'feat/**'" not in rw:
    bad.append("rust-web 分支 push 触发缺失（静态段未入分支判定）")
if "verify_ios_static.sh" not in rw:
    bad.append("rust-web 静态段缺 verify ios static 步")
print("；".join(bad))
PYEOF271
)
[ -z "$GATE271" ] && ok "[271] workflow 逐项收集 + l1_gate/matrix_gate 消费在位" \
  || bad "[271] 判定门消费漂移：$GATE271"
BEH270=$(mktemp -d)
libabs270="$(cd "$(dirname "$LIB266")" && pwd)/$(basename "$LIB266")"
printf 's-l1\tiphone\t0\t180\tx\t-\tdone\tL1\ns-l2\tiphone\t0\t180\tx\t-\tdone\tL2\ns-core\tiphone\t1\t180\tx\t-\tscreenshot\tNL\n' > "$BEH270/reg.tsv"
beh271out=$(cd "$BEH270" && SIM_REGISTRY="$BEH270/reg.tsv" bash -c '
source "$1"
scene_fail_record s-l2 verdict-fail >/dev/null; l1_gate >/dev/null 2>&1; echo "l2fail=$?"
scene_fail_record s-l1 verdict-fail >/dev/null; l1_gate >/dev/null 2>&1; echo "l1fail=$?"
rm -f sim-scene-failures.txt; scene_fail_record s-ghost verdict-fail >/dev/null; l1_gate >/dev/null 2>&1; echo "gapfail=$?"
rm -f sim-scene-failures.txt; scene_fail_record s-core verdict-fail >/dev/null; l1_gate >/dev/null 2>&1; echo "corefail=$?"
scene_inconclusive s-l2 measure-missing >/dev/null; inconclusive_gate >/dev/null 2>&1; echo "l2inc=$?"
scene_inconclusive s-l1 measure-missing >/dev/null; inconclusive_gate >/dev/null 2>&1; echo "l1inc=$?"
matrix_fail_record matrix-iphone device-fail >/dev/null; matrix_gate >/dev/null 2>&1; echo "matrix=$?"
' _ "$libabs270" 2>/dev/null | tr '\n' ' ')
exp271="l2fail=0 l1fail=1 gapfail=1 corefail=1 l2inc=0 l1inc=1 matrix=0 "
[ "$beh271out" = "$exp271" ] && ok "[271] 判定函数负对照七例全对（$beh271out）" \
  || bad "[271] 判定函数行为漂移：得 $beh271out 期望 $exp271"
rm -rf "$BEH270"
# 腿（线 BX）：macOS bash 3.2 把 $var 后紧跟全角标点并入
# 变量名（set -u 下 unbound 判红，run 50638678466 实证
# l1_gate 登记行崩）——lib/workflow/sim-build action（单job
# 合并后构建步消费面）内 $var 后禁紧跟非 ASCII，须 ${var}。
FW268=$(python3 - "$LIB266" "$WF266" "../../../../.github/actions/sim-build/action.yml" <<'PYEOF'
import re, sys
bad = []
for f in sys.argv[1:]:
    for i, line in enumerate(open(f, encoding="utf-8", errors="replace"), 1):
        for m in re.finditer(r"\$([A-Za-z_][A-Za-z0-9_]*)([^\x00-\x7F])", line):
            bad.append(f"{f}:{i}:${m.group(1)}")
print(" ".join(bad))
PYEOF
)
[ -z "$FW268" ] && ok "[268] lib/workflow 无 \$var 紧跟全角标点（macOS bash 变量名并字面防回潮）" \
  || bad "[268] \$var 紧跟全角标点回潮（须 \${var}）：$FW268"

# [272] 硬编棘轮锁（硬编根治 B 路）：存量硬编判据不可能
# 一轮清零，本锁只减不增——任一类计数超基线即红，新增
# 硬编须先相对化或同批删等量存量。基线为落码时脚本现算
# 登记（2026-12-22）；regen 方式：跑本段看 ok 行实测数，
# 存量真删后把基线下调到实测数（只许下调，上调须裁定）。
# 收敛路径与期限：census 正向数值与精确计数随各组改判
# 逐批认集合恒等/相对判据；workflow PASS 下限待景 DONE
# 统一带 checks 总数后逐景改 P 与总数恒等（LINEX-C2 已
# 先行认 DONE passes）；seq/bounded 字面随等待窗令牌化
# 逐批收口。2026-12-22 用户裁定今日清零：存量已清，基线下调至协议/行为常数保留项（exact 10/css 9/PASS 7，逐项理由见 v1.4 清理账），余类为零；新增硬编恰红。
# 负对照：任一分段临时加一处 census 正向数值即红。
echo "[272] 硬编棘轮锁（census 正向数值/精确计数/CSS 数值/PASS 下限/seq/bounded 字面只减不增）"
RATCHET272=$(python3 - "$WF266" "$LIB266" <<'PYEOF'
import glob, re, sys
# 线N分类器精度根治：注释行非断言不入账（PD73同口径），
# CSS令牌定义行是单源定义非硬编消费不入css账。
def _strip(t):
    return "\n".join(
        l for l in t.splitlines()
        if not l.lstrip().startswith("#"))
segs = _strip("\n".join(
    open(f, encoding="utf-8", errors="ignore").read()
    for f in sorted(glob.glob("verify_ios.d/*.sh"))))
rw = _strip(open("../../../../scripts/verify_rustweb.sh",
          encoding="utf-8", errors="ignore").read())
rw_css = "\n".join(
    l for l in rw.splitlines()
    if not re.match(r"\s*(export )?CSS_\w+=", l))
wf = open(sys.argv[1], encoding="utf-8").read()
lib = open(sys.argv[2], encoding="utf-8").read()
now = {
    "census_pos": sum(
        1 for x in re.findall(r"(?<![\w=])=([0-9]+)[FEI]?\b", segs)
        if int(x) > 1),
    "exact_ge3": sum(
        1 for x in re.findall(r"(?:==|!=)\s*([0-9]+)", segs + rw)
        if int(x) > 2),
    "css_num": len(re.findall(
        r"[0-9]+(?:\.[0-9]+)?(?:px|rem|em|vw|vh|cqw|%)", rw_css)),
    "wf_pass_ge": len(re.findall(
        r'\[\s*"\$[A-Za-z0-9_]+"\s+-ge\s+[0-9]+\s*\]', wf)),
    "wf_seq": len(re.findall(r"seq 1 [0-9]+", wf)),
    "bounded_lit": len(re.findall(r"\bbounded [0-9]+", wf + lib)),
}
base = {
    # 线N登记血统（2026-12-28）：382-404新锁行为/几何断言入账——
    # census_pos三处双栏双落点精确计数（minH/inputChanged/if moved）；
    # exact含面板几何复算期望/工具件数/插件索引件数等行为锁精确值；
    # css含Web横屏/双栏CSS片段行为锁。分类器剔注释与令牌定义后实测
    # 登记为新基线，只减不增纪律不变，后续新增仍恰红。
    # 2026-12-30 相对化血统：D/G 新锁 exact 超基线
    # 十一处（417 sys 落点二/429 下扩一/432 带高
    # 八）改认带底变量/行高入参/产品单源解析+
    # 入参关系，基线不抬、实测回落基线内。
    # 2026-12-31 汇合登记血统：灵动岛 externalEnded 双落点精确计数 +1。
    "census_pos": 4,
    # 2026-12-31 存量登记血统：453 保存toast触发计数 +1、454 cardLayout v2
    # 几何行为向量 +23（设计规格常数，CARD-LAYOUT.md 同账、conformance 向量
    # 同类）；同批相对化 -4（398 索引件数认 examples/工具数认 relay 注册表、
    # 401 变异认合成摘名、384 可折叠认子段键数），净 +20 登记 29→49。
    # 只减不增纪律不变，后续新增仍恰红、相对化优先。
    # 2026-12-31 汇合登记血统：456 atoms 三面/457 inset 向量+四面/
    # 459 官方主题四件/460 索引61件+向量11/462 槽位30三面/464 官方
    # 五件/rustweb §167 计数，规格常数 +14（457 三路恒等式已相对化
    # -1）；css §176-178 断点767/PIN16/热区44/行高变异向量 +16。
    # 2026-12-31 真分页登记血统：473 页长16 规格常数 +1。
    "exact_ge3": 64,
    "css_num": 35,
    "wf_pass_ge": 7,
    "wf_seq": 0,
    "bounded_lit": 0,
}
over = [f"{k} {now[k]}>{base[k]}" for k in base if now[k] > base[k]]
print(("OVER " + " ".join(over)) if over else
      " ".join(f"{k}={now[k]}/{base[k]}" for k in base))
PYEOF
)
case "$RATCHET272" in
  OVER*) bad "[272] 硬编存量超基线（新增硬编须相对化或删等量存量）：$RATCHET272" ;;
  *) ok "[272] 硬编棘轮未超基线（实测/基线 $RATCHET272）" ;;
esac

# 腿六（线 C 可观测性，WORKFLOW §4.6）：单步景数上限入
# 注册表预算声明校验——audit 段认全量回退轮 L1 审计集、
# core 段认回退核心集（core 集加 recycle 截图景），任一
# 超注册表头 segment_budget_scenes 上限即红（须先拆段或
# 经裁定抬上限）；workflow 须消费分段并行与逐景/逐形态
# summary 回写接线。负对照：合成注册表审计集超上限须红、
# 上限内须绿（同函数双跑，不锁现行计数数值）。
echo "OBS268 腿六 段景数预算 + 可观测性接线（scenes-gate 单 job 两段顺序/matrix 形态段另派、逐景 summary、判定产物）"
OBS268=$(python3 - "$WF266" "$REG266" <<'PYEOF'
import re, sys, tempfile, os
wf = open(sys.argv[1], encoding="utf-8").read()
def check(reg_text):
    bad = []
    m = re.search(r"segment_budget_scenes:.*audit=(\d+).*core=(\d+)", reg_text)
    if not m:
        return ["注册表头 segment_budget_scenes 声明缺失"]
    cap_audit, cap_core = int(m.group(1)), int(m.group(2))
    audit_l1 = 0; core_set = 0; has_recycle = False
    for ln in reg_text.splitlines():
        if ln.startswith("#") or not ln.strip():
            continue
        f = ln.split("\t")
        if len(f) < 8:
            continue
        if f[0] == "recycle":
            has_recycle = True
        if f[2].strip() == "1":
            core_set += 1
        elif not f[0].startswith("matrix-") and f[7].strip() == "L1":
            audit_l1 += 1
    if has_recycle:
        core_set += 1
    if audit_l1 > cap_audit:
        bad.append("audit 段 L1 审计集 %d 超上限 %d" % (audit_l1, cap_audit))
    if core_set > cap_core:
        bad.append("core 段核心集 %d 超上限 %d" % (core_set, cap_core))
    return bad
bad = check(open(sys.argv[2], encoding="utf-8").read())
# 负对照：合成注册表审计集超上限须被同函数判红，上限内须绿
row = "%s\tiphone\t%s\t180\tx\t-\tdone\t%s\n"
synth_over = "# segment_budget_scenes: audit=%d core=%d\n" % (1, 9)
synth_over += row % ("s-a", "0", "L1") + row % ("s-b", "0", "L1")
if not check(synth_over):
    bad.append("负对照失效：合成审计集超上限未判红")
synth_ok = "# segment_budget_scenes: audit=%d core=%d\n" % (9, 9)
synth_ok += row % ("s-a", "0", "L1") + row % ("s-c", "1", "NL")
if check(synth_ok):
    bad.append("负对照失效：合成上限内集误判红")
for tok in ("name: scenes-gate", "form: [duo, iphone, ipad]",
            "scene_summary", "MATRIX-PROGRESS", "GITHUB_STEP_SUMMARY",
            "ios-simulator-gate-${{ github.sha }}",
            "ios-simulator-matrix-${{ matrix.form }}",
            "segment_budget_scenes", "sim-scene-progress.txt"):
    if tok not in wf:
        bad.append("可观测性接线缺失 %s" % tok)
print("；".join(bad))
PYEOF
)
[ -z "$OBS268" ] && ok "[268] 腿六 段景数不超注册表预算 + 单job/summary/判定产物接线在位（负对照双跑）" \
  || bad "[268] 腿六 段预算或可观测性接线漂移：$OBS268"

# [280] 假覆盖根治门锁（一刀口径）：verdict=done 景判读
# 不再认 DONE 在位即绿——tally 名集景与未登记豁免的
# L1 非 core 景走 done_tally_gate 恒等门（fails=0、
# checks>0、passes=checks），豁免集逐项须有 workflow
# 专属判读块；截图景为证据图不计覆盖、level 恒 NL。
# 锁行为与集合恒等，不锁景名清单文本：名集与注册表
# 差集、两集相交、豁免无判读块、截图非 NL、workflow
# 未消费通用门任一即红。静态文本锁棘轮：verify_ios.d
# 内 need 函数调用计数只减不增（基线为本段落码时实测
# 登记，本段零新增此类调用；新增锁须锁行为/恒等，
# 禁纯字面注记式锁，存量真删后基线只许下调）。
echo "[280] 假覆盖根治门锁（tally 恒等门行为负对照 + 名集/注册表恒等 + 截图证据图 NL + 静态锁棘轮）"
BEH276=$(mktemp -d)
libabs276="$(cd "$(dirname "$LIB266")" && pwd)/$(basename "$LIB266")"
beh276out=$(cd "$BEH276" && bash -c '
source "$1"
printf "PASS a\nDONE fails=0 passes=3 checks=3\n" > ok.txt
printf "DONE fails=1 passes=2 checks=3\n" > fails.txt
printf "DONE fails=0 passes=0 checks=0\n" > zero.txt
printf "DONE code=ok\n" > notally.txt
printf "DONE fails=0 passes=2 checks=3\n" > mismatch.txt
for f in ok fails zero notally mismatch; do done_tally_gate "$f.txt" > "$f.out" 2>&1; echo "$f=$?"; done
case "$(cat ok.out)" in *DONE-TALLY-GATE-OK*) echo okmark=1;; *) echo okmark=0;; esac
for f in fails zero notally mismatch; do case "$(cat $f.out)" in *DONE-TALLY-GATE-FAIL*) echo "${f}mark=1";; *) echo "${f}mark=0";; esac; done
' _ "$libabs276" 2>/dev/null | tr '\n' ' ')
exp276="ok=0 fails=1 zero=1 notally=1 mismatch=1 okmark=1 failsmark=1 zeromark=1 notallymark=1 mismatchmark=1 "
[ "$beh276out" = "$exp276" ] && ok "[280] done_tally_gate 负对照五例全对（全过绿/fails>0 红/checks=0 红/无 tally 红/不恒等红，红行带 DONE-TALLY-GATE-FAIL）" \
  || bad "[280] done_tally_gate 行为漂移：得 $beh276out 期望 $exp276"
rm -rf "$BEH276"
TALLY276=$(python3 - "$WF266" "$LIB266" "$REG266" <<'PYEOF'
import glob, re, sys
wf = open(sys.argv[1], encoding="utf-8").read()
lib = open(sys.argv[2], encoding="utf-8").read()
reg = {}
for ln in open(sys.argv[3], encoding="utf-8"):
    if ln.startswith("#") or not ln.strip():
        continue
    f = ln.rstrip("\n").split("\t")
    reg[f[0]] = f
bad = []
def names(var):
    m = re.search(r'^%s="([^"]*)"' % var, lib, re.M)
    return m.group(1).split() if m else None
tally = names("SIM_TALLY_GATE_SCENES")
exempt = names("SIM_TALLY_EXEMPT_L1")
if tally is None or exempt is None:
    bad.append("lib 名集定义缺失")
    tally, exempt = tally or [], exempt or []
if len(tally) != len(set(tally)) or len(exempt) != len(set(exempt)):
    bad.append("名集内重名")
tally_set, exempt_set = set(tally), set(exempt)
for s in sorted(tally_set):
    if s not in reg:
        bad.append("tally 景 %s 未入注册表" % s)
    elif reg[s][6].strip() != "done":
        bad.append("tally 景 %s verdict 非 done" % s)
l1_noncore = {s for s, f in reg.items()
              if len(f) > 7 and f[7].strip() == "L1"
              and f[2].strip() != "1"}
tally_l1 = {s for s in tally_set if s in l1_noncore}
if tally_set & exempt_set:
    bad.append("tally 与豁免集相交 %s" % sorted(tally_set & exempt_set))
if not exempt_set <= l1_noncore:
    bad.append("豁免集含非 L1 非 core 景 %s"
               % sorted(exempt_set - l1_noncore))
if tally_l1 | exempt_set != l1_noncore:
    bad.append("L1 非 core 全集恒等破：未登记 %s 多登记 %s"
               % (sorted(l1_noncore - tally_l1 - exempt_set),
                  sorted((tally_l1 | exempt_set) - l1_noncore)))
for s in sorted(exempt_set):
    pat = (r'if \[ "\$scene" = "%s" \]|^\s*%s[)|]'
           r'|[|]%s[)|]' % (re.escape(s), re.escape(s),
                             re.escape(s)))
    if wf.count(s) < 2 or not re.search(pat, wf, re.M):
        bad.append("豁免景 %s workflow 专属判读块缺失" % s)
shots = [s for s, f in reg.items() if f[6].strip() == "screenshot"]
for s in shots:
    if len(reg[s]) < 8 or reg[s][7].strip() != "NL":
        bad.append("截图景 %s level 非 NL" % s)
for tok in ('done_tally_gate "$AUDIT_TXT"', "EVIDENCE-ONLY",
            "SIM_TALLY_GATE_SCENES", "SIM_TALLY_EXEMPT_L1"):
    if tok not in wf:
        bad.append("workflow 通用门接线缺失 %s" % tok)
needle = "need" + "("
need_count = sum(
    open(f, encoding="utf-8", errors="ignore").read().count(needle)
    for f in sorted(glob.glob("verify_ios.d/*.sh")))
need_base = 997
if need_count > need_base:
    bad.append("静态文本锁计数 %d 超基线 %d（只减不增）"
               % (need_count, need_base))
if bad:
    print("BAD " + "；".join(bad[:6]))
else:
    print("OK tally=%d tallyL1=%d exempt=%d l1noncore=%d "
          "screenshot=%d needcount=%d/%d"
          % (len(tally_set), len(tally_l1), len(exempt_set),
             len(l1_noncore), len(shots), need_count, need_base))
PYEOF
)
case "$TALLY276" in
  OK*) ok "[280] 名集/注册表恒等 + 豁免判读块逐项在位 + 截图全 NL + 静态锁棘轮未超基线（$TALLY276）" ;;
  *) bad "[280] 假覆盖门恒等漂移：$TALLY276" ;;
esac

# 腿七（287）：surfaces 覆盖棘轮 + 单文件 diff
# 期望集自验。产品 Swift（Sim 景文件除外）未被
# 任一景 surfaces 子串覆盖的文件数只减不增
# （基线为 287 补登 MdFace/MediaDecode 后实测
# 登记，存量真覆盖后只许下调；2026-12-30 E 线
# 状态栏子系统 token 扩认 Engine/Pixel + 媒体源
# 三面入 statusbar-flip，未覆盖 61→57 基线下调）；单文件 diff
# 选景期望集逐项恒等（MdFace/MediaDecode 两面
# 登记集），合成删一登记面须被同判据判红
# （负对照），防 surfaces 补登静默回退。
echo "COV268 腿七 surfaces 覆盖棘轮 + 单文件期望集（负对照合成删面）"
COV268=$(python3 - "$REG266" <<'PYEOF'
import glob, os, sys
reg = []
for ln in open(sys.argv[1], encoding="utf-8"):
    if ln.startswith("#") or not ln.strip():
        continue
    reg.append(ln.rstrip("\n").split("\t"))
def uncovered(rows):
    toks = [t for f in rows for t in f[4].split(";")]
    return [p for p in sorted(glob.glob("*.swift"))
            if "MomentSim" not in p
            and not any(t in "rust/apps/ios/app/" + p
                        for t in toks)]
def selected(rows, probe):
    return {f[0] for f in rows
            if any(t in probe for t in f[4].split(";"))}
bad = []
# 汇合登记（2026-12-30）：卡面五文件入
# readme-music/subpage-bridge-plugins
# surfaces，未覆盖 61→56，基线只减下调。
base = 56
now = uncovered(reg)
if len(now) > base:
    bad.append("未覆盖 %d 超基线 %d：%s"
               % (len(now), base, ",".join(now[:4])))
expect = {
  "rust/apps/ios/app/MomentMdFace.swift":
    {"editor-mix", "callout-parity", "audit-md-a",
     "audit-md-b", "atom-all", "bridge-export-probe",
     "atom-all-b", "empty-code", "empty-code-edit",
     "table-heading", "scroll-restore-wide"},  # 2026-12-29 波0去玻璃改判：Glass/MdFaceTokens 消费面登记入 scroll-restore-wide
  "rust/apps/ios/app/MomentMediaDecode.swift":
    {"home", "bg-color-hold", "selfverify-avatar",
     "bridge-export-probe"},
}
for probe, want in expect.items():
    got = selected(reg, probe)
    if got != want:
        bad.append("单文件期望集漂移 %s 得 %s 期 %s"
                   % (probe, sorted(got), sorted(want)))
# 负对照：合成删 editor-mix 的 MdFace 登记面，
# 期望集判据须红；合成删全部 MdFace 面，
# 未覆盖数须涨（棘轮判据须红）。
synth = [list(f) for f in reg]
for f in synth:
    if f[0] == "editor-mix":
        f[4] = ";".join(
            t for t in f[4].split(";")
            if "MomentMdFace" not in t)
if selected(synth, "rust/apps/ios/app/MomentMdFace.swift") \
        == expect["rust/apps/ios/app/MomentMdFace.swift"]:
    bad.append("负对照失效：合成删面期望集未判红")
synth2 = [list(f) for f in reg]
for f in synth2:
    f[4] = ";".join(t for t in f[4].split(";")
                    if "MomentMdFace" not in t)
if len(uncovered(synth2)) <= len(now):
    bad.append("负对照失效：合成删面未覆盖未涨")
print("；".join(bad) if bad else
      "uncovered=%d/%d" % (len(now), base))
PYEOF
)
case "$COV268" in
  uncovered=*) ok "COV268 腿七 覆盖棘轮未超基线 + 单文件期望集恒等（$COV268，负对照双红）" ;;
  *) bad "COV268 腿七 覆盖/期望集漂移：$COV268" ;;
esac
