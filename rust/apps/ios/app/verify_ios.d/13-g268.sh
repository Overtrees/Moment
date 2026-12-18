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
sb268=$(python3 -c "import sys; print(open(sys.argv[1]).read().count('scene_budget'))" "$WF266")
[ "$sb268" -ge 5 ] && ok "wait_done 预算认注册表 scene_budget（$sb268 处）" \
  || bad "wait_done 未认注册表预算（scene_budget $sb268 处）"
# 腿二：实测帧通道——Sim 景文件禁 bounds 比例估算点按点；
# workflow idb 点按禁字面数值坐标。白名单条须带 owner:deadline。
est266=$(grep -nE 'bounds\.(width|height) \* 0\.' MomentSim*.swift || true)
if [ -n "$est266" ]; then
  bad "估式坐标回潮（bounds 比例点按）：$(echo "$est266" | head -2 | tr '\n' ' ')"
else
  ok "Sim 景无 bounds 比例估算点按点"
fi
lit266=$(grep -E 'idb ui (tap|swipe|longpress)[^"]* [0-9]{2,} [0-9]{2,}' "$WF266" || true)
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
sv268=$(python3 -c "import sys; print(open(sys.argv[1]).read().count('sim-versions.txt'))" "$WF266")
[ "$sv268" -ge 3 ] && ok "环境版本清单入 sim-versions.txt（$sv268 处）" \
  || bad "环境版本清单缺失（$sv268 处）"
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
for m in re.finditer(r'^\s+([a-z0-9][a-z0-9*|-]*)\s*\)', wf, re.M):
    for n in m.group(1).split('|'):
        names.add(n)
core = {'home','editor-mix','home-search-hit','home-search-empty','recycle','scroll-short','scroll-long','statusbar-flip'}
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
for scene, f in reg.items():
    if len(f) < 7:
        bad.append(f"注册表 {scene} 列数不足")
        continue
    if f[6].strip() not in ('done', 'screenshot'):
        bad.append(f"注册表 {scene} verdict 列错 {f[6]}")
    if not f[4].strip():
        bad.append(f"注册表 {scene} surfaces 空")
    try:
        if int(f[3]) < 120:
            bad.append(f"注册表 {scene} 预算 {f[3]} < 派发令牌 120")
    except ValueError:
        bad.append(f"注册表 {scene} 预算非数值 {f[3]}")
    q = f[5].strip()
    if q != '-' and not re.match(r'^[a-z0-9-]+:\d{4}-\d{2}-\d{2}$', q):
        bad.append(f"注册表 {scene} quarantine 格式错 {q}（须 owner:YYYY-MM-DD）")
print('；'.join(bad[:6]))
PYEOF
)
[ -z "$reg266" ] && ok "景注册表完整（景名/预算/quarantine/surfaces）" \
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
print("；".join(bad))
PYEOF
)
[ -z "$leg5268" ] && ok "消费方景计算 + INCONCLUSIVE 判读分流在位" \
  || bad "腿五缺失：$leg5268"
