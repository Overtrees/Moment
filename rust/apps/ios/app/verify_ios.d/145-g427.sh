# verify_ios 分段 145：组 [427] wave0-proto
# 波0 原型开态冒烟景配套（L2 登记）：景代码
# 入既有 MomentSimWatchdog（不新建文件）、
# 注册表 iphone/core=0/budget600/done/L2、
# switch dispatch、workflow wait+wave0 tally
# 判读四腿恒等；逐项检查名齐全（单宿主/
# scrollPosition/内容玻璃默认/组字两档/三指识别器
# +route/transform/callout/驱动），真三指
# SKIP 明标不入 tally。逐段落盘（2026-12-30
# 两轮 INCONCLUSIVE 修复）：每子项 begin/
# endPhase note 带 t= 逐段 flush、wait 超时
# 记 wait-timeout 继续、后台看门狗 480s
# 收尾 DONE-FAIL（主线程挂死不烧满量测窗）、
# workflow 就绪（起账 note/SIM_READY_BUDGET）
# 与量测（DONE/scene_budget）分账。负对照：
# tally 谓词模型拒 FAIL 入 passes、SKIP/note
# 不计数、watchdog FAIL 入 fails、任一注册
# 腿/逐段腿缺失即红（模型逐腿抽除验红）。
echo "[427] wave0-proto冒烟景配套（负对照：注册腿缺失/SKIP入tally即红）"
ord427=$(python3 - <<'PYEOF'
import re
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
sim = code("MomentSimWatchdog.swift")
scenes = code("MomentSimScenes.swift")
wf = open("../../../../.github/workflows/"
          "ios-simulator.yml").read()
reg = {}
for ln in open("../../../../scripts/"
               "sim_scenes.tsv"):
    if ln.strip() and not ln.startswith("#"):
        f = ln.rstrip("\n").split("\t")
        reg[f[0]] = f
items = ("scrollpos", "glass",
         "singlehost-nonseed", "callout-tail",
         "compose-\\(mode)", "undo-recognizers",
         "undo-route-manager", "transform",
         "singlehost", "driver")
# tally 谓词行为模型：与 workflow grep
# "wave0 .* PASS|FAIL" 及 SimCheckTally
# 同式（前缀+空格、其后空格+判词）。
def tally(lines):
    p = f = 0
    for ln in lines:
        if re.search(r"wave0 .* PASS", ln):
            p += 1
        if re.search(r"wave0 .* FAIL", ln):
            f += 1
    return p, f
sample = ["wave0 a PASS x=1",
          "wave0 b FAIL x=0",
          "wave0 c SKIP reason=none",
          "wave0-note d PASS x=1",
          "wave0-note entry start t=3",
          "wave0-note entry wait-timeout "
          "budget=20 t=23",
          "wave0 watchdog FAIL phase=entry "
          "elapsed=480"]
neg_tally = tally(sample) == (1, 2)
# 注册四腿模型：逐腿抽除须判缺。
def legs(sim_s, scenes_s, wf_s, reg_d):
    row = reg_d.get("wave0-proto", [])
    return [
        "openWave0ProtoScene" in sim_s
        and "audit-md-wave0-proto.txt" in sim_s,
        'case "wave0-proto": '
        "openWave0ProtoScene()" in scenes_s,
        len(row) > 7 and row[1] == "iphone"
        and row[2] == "0" and row[3] == "600"
        and row[6] == "done" and row[7] == "L2",
        "wave0-proto)" in wf_s
        and '"wave0 .* PASS"' in wf_s
        and '"wave0 .* FAIL"' in wf_s
        and "done_tally_ok" in wf_s,
    ]
full = legs(sim, scenes, wf, reg)
neg_legs = (
    not all(legs(sim.replace(
        "openWave0ProtoScene", "x"),
        scenes, wf, reg))
    and not all(legs(sim, scenes.replace(
        "wave0-proto", "x"), wf, reg))
    and not all(legs(sim, scenes, wf,
                     {k: v for k, v in
                      reg.items()
                      if k != "wave0-proto"}))
    and not all(legs(sim, scenes,
                     wf.replace("wave0-proto",
                                "x"), reg)))
# 逐段腿模型：子项 start/done note、wait
# 超时记行、后台看门狗 DONE-FAIL、workflow
# 就绪/量测分账，逐腿抽除须判缺。
phases = ("setup", "entry", "callout",
          "compose-\\(mode)", "undo",
          "transform", "singlehost", "driver")
def seg_legs(sim_s, wf_s):
    return [
        all(('begin("' + p + '")') in sim_s
            and ('endPhase("' + p + '")')
            in sim_s for p in phases)
        and "wave0-note \\(s) t=\\(elapsed)"
            in sim_s
        and "heartbeat phase=" in sim_s,
        "wait-timeout" in sim_s
        and "budget=\\(Int(budget" in sim_s,
        "DispatchQueue.global" in sim_s
        and "wave0 watchdog FAIL" in sim_s
        and "no-finish-in-480s" in sim_s
        and "finishedFlag" in sim_s,
        "WAVE0-READY" in wf_s
        and "WAVE0-MEASURE" in wf_s
        and "SIM_READY_BUDGET" in wf_s
        and "wave0-note start" in wf_s
        and "launch-underlay-top|wave0-proto"
            not in wf_s,
    ]
seg_full = seg_legs(sim, wf)
neg_seg = (
    not all(seg_legs(sim.replace(
        'begin("entry")', "x"), wf))
    and not all(seg_legs(sim.replace(
        "wait-timeout", "x"), wf))
    and not all(seg_legs(sim.replace(
        "wave0 watchdog FAIL", "x"), wf))
    and not all(seg_legs(sim, wf.replace(
        "WAVE0-READY", "x"))))
checks = [
    all(full),
    neg_tally and neg_legs,
    all(seg_full) and neg_seg,
    # 逐项检查名齐全 + SKIP 明标
    all(('"' + i + '"') in sim
        for i in items),
    'skip(\n                    "undo-gesture"'
        in sim
    and "no-real-three-finger" in sim,
    # 开态置键单点齐全（八原型入口）
    all(k in sim for k in (
        "ScrollPositionProtoGate.set(true)",
        "contentGlass=",  # 2026-12-30 加回改判：景认无开关字段
        "SystemUndoGestureGate.set(true)",
        "SingleHostGate.setProto(true)",
        "ComposeZeroWriteGate.set(mode)",
        "ScrollArmGate.measureKey",
        "geoTransformN",
        "SINGLEHOST active ",
        "SCROLLARM session-done",
        "overflow <= -1")),
    # DONE tally 同式 + 收口关键
    'SimCheckTally.suffix(\n                lines: lines, prefix: "wave0")'
        in sim
    and "ScrollPositionProtoGate.set(false)"
        in sim
    and "SingleHostGate.setProto(false)"
        in sim,
    # 单文件 ≤1000
    len(open("MomentSimWatchdog.swift")
        .read().split("\n")) <= 1001,
]
bad = [i for i, c in enumerate(checks) if not c]
print("CC427 FAIL " + ",".join(map(str, bad))
      if bad else "CC427 OK")
PYEOF
)
echo "$ord427"
case "$ord427" in *"CC427 OK"*) ;; *) fail=1 ;; esac
