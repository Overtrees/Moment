#!/usr/bin/env python3
"""门禁卫生门（行为锁 W-a，2026-12-07）。

两件此前缺位/过宽的事收口单点：
1. 密钥通用扫描：git 已跟踪文件扫已知密钥前缀形态
   （GitHub/OpenAI/AWS/私钥块/通用赋值高熵串），命中
   即红；只报文件:行与形态名，永不打印命中值。
   天气 key 注入走 staging、不入仓（既有口径），本门
   守「新密钥不得入仓」。
2. 退役残留段内扫：退役符号登记表（符号→作用域目录），
   只在登记作用域内按词边界扫，禁全域裸词 sweep
   （MG167 全域误伤教训）。新增退役符号登记一行；
   复审期满一个大版本且有行为覆盖后可删行。
3. iOS 模拟器冷 daemon 不变量（2026-12-13）：
   launch 必须 launch_app（60s+重试），禁 30s alarm
   直调整步 142 回潮；bootstatus 恒 142 不作硬门。
4. CI 去重不变量（Phase2/W-d）：i18n 深检开关
   MOMENT_I18N_DEEP_DONE 必须在 verify_rustweb 步之后、
   verify_ios_static 步之前置位（顺序反了即深检双跑或
   两门都跳）；桥清单对账 CI 只跑 ios_static [16]
   （B16-15/B16-24 超集），workflow 不得再调
   check_manifest_sync.py 独立步（双跑回潮即红）。
5. 判定未获机位守望不变量（2026-12-24）：
   ios-simulator-watchdog 认 workflow_run 终态、
   未获机位形态（cancelled+steps=0+runner_id=0）
   才 rerun-failed-jobs、attempt 上限封顶、真红
   不重跑、权限不超 actions:write+contents:read；
   形态判别或上限被删改即红（口径 GATES §4.6）。
"""
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

SECRET_PATTERNS = [
    ("github-token", re.compile(r"gh[pousr]_[A-Za-z0-9]{30,}")),
    ("github-pat", re.compile(r"github_pat_[A-Za-z0-9_]{30,}")),
    ("openai-key", re.compile(r"sk-(?:proj-)?[A-Za-z0-9_-]{32,}")),
    ("aws-access-key", re.compile(r"AKIA[0-9A-Z]{16}")),
    ("private-key-block",
     re.compile(r"-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----")),
    ("slack-token", re.compile(r"xox[baprs]-[A-Za-z0-9-]{20,}")),
    ("generic-assignment", re.compile(
        r"(?i)(?:api[_-]?key|secret|access[_-]?token|password)"
        r"\s*[:=]\s*[\"'][A-Za-z0-9+/=_-]{32,}[\"']")),
]

# 退役符号登记：(符号, 作用域目录列表)。作用域 = 该符号
# 退役前消费面；作用域外同名合法用法不误伤。
RESIDUE_REGISTRY = [
    ("gallery-add-tile", ["rust/apps/web/src", "rust/apps/web/styles"]),
    ("mn-splash-edge", ["rust/apps/web/src", "rust/apps/web/styles",
                        "rust/apps/web/index.html"]),
    ("install_error_kind", ["rust/apps/web/src"]),
    # 诊断浮点去除（2026-12-08）：错误徽章通道改失败 toast，
    # errbadge/eb-badge 在 Web 源码/样式/语言包零残留。
    ("errbadge", ["rust/apps/web/src", "rust/apps/web/styles",
                  "rust/apps/web/lang"]),
    ("eb-badge", ["rust/apps/web/src", "rust/apps/web/styles"]),
]


def tracked_files():
    out = subprocess.run(
        ["git", "ls-files"], cwd=ROOT, capture_output=True,
        text=True, check=True).stdout
    return [ln for ln in out.splitlines() if ln]


def scan_secrets(files):
    bad = []
    for rel in files:
        if rel == "scripts/verify_gate_hygiene.py":
            continue  # 本文件含形态正则字面
        p = ROOT / rel
        try:
            text = p.read_text(encoding="utf-8", errors="strict")
        except (UnicodeDecodeError, OSError):
            continue  # 二进制/不可读跳过
        for i, line in enumerate(text.splitlines(), 1):
            for name, pat in SECRET_PATTERNS:
                if pat.search(line):
                    bad.append(f"{rel}:{i} [{name}]")
    return bad


def scan_residue():
    bad = []
    for symbol, scopes in RESIDUE_REGISTRY:
        pat = re.compile(r"(?<![A-Za-z0-9_-])" + re.escape(symbol)
                         + r"(?![A-Za-z0-9_-])")
        for scope in scopes:
            base = ROOT / scope
            targets = [base] if base.is_file() else sorted(
                q for q in base.rglob("*") if q.is_file())
            for q in targets:
                try:
                    text = q.read_text(encoding="utf-8",
                                       errors="strict")
                except (UnicodeDecodeError, OSError):
                    continue
                for i, line in enumerate(text.splitlines(), 1):
                    if pat.search(line):
                        bad.append(
                            f"{q.relative_to(ROOT)}:{i} [{symbol}]")
    return bad


def scan_workflow_dedup(text):
    """CI 去重不变量：返回违规描述列表（空 = 合规）。

    只看执行行（run: 及其续行），注释提及不计。判据：
    - verify_rustweb.sh 执行行恰在 MOMENT_I18N_DEEP_DONE
      置位行之前，置位行恰在 verify_ios_static.sh 之前；
    - 无执行行调用 check_manifest_sync.py。
    """
    bad = []
    lines = text.splitlines()

    def first_exec(needle):
        for i, ln in enumerate(lines):
            if ln.lstrip().startswith("#"):
                continue
            if needle in ln:
                return i
        return None

    rustweb = first_exec("bash scripts/verify_rustweb.sh")
    switch = first_exec("MOMENT_I18N_DEEP_DONE=1")
    ios_static = first_exec("verify_ios_static.sh")
    if rustweb is None or switch is None or ios_static is None:
        bad.append("i18n 单跑三锚缺失（rustweb/开关/ios_static）")
    elif not (rustweb < switch < ios_static):
        bad.append("i18n 单跑顺序错（须 rustweb < 开关 < ios_static）")
    for i, ln in enumerate(lines):
        if ln.lstrip().startswith("#"):
            continue
        if "check_manifest_sync.py" in ln and "--live" not in ln:
            bad.append(f"桥清单独立步回潮（workflow:{i + 1}）")
    return bad


def scan_concurrency(text):
    """并发分组不变量（2026-12-15 立、2026-12-23 与单点
    派发兼得改判）：group 认 ref + 全部工作入参
    （targets/audit/core/full_matrix/device），不认
    event。原意防不同拆分组合同组互取消/串行（audit
    queued 72 分钟前科）；单点派发要同请求去重——push
    与默认 dispatch 入参同为空/假，同组只留最新一轮，
    带 event_name 反使同请求拆两组重复抢机位。故键含
    工作入参、不含 event，两不变量同守。"""
    bad = []
    grp = [ln for ln in text.splitlines()
           if ln.strip().startswith("group: ios-simulator-")]
    keys = ("github.ref", "inputs.targets", "inputs.audit",
            "inputs.core", "inputs.full_matrix",
            "inputs.device")
    if not grp or any(any(k not in ln for k in keys)
                      for ln in grp):
        bad.append("concurrency 分组未按 ref+工作入参拆"
                   "（不同 targets/audit 会互取消串扰）")
    if any("github.event_name" in ln for ln in grp):
        bad.append("concurrency 分组带 event_name"
                   "（同请求 push/dispatch 拆组重复派发）")
    return bad


def scan_watchdog(text):
    """判定未获机位守望不变量（2026-12-24）：守望
    只在未获机位形态（cancelled+steps=0+
    runner_id=0）且无真红时 rerun-failed-jobs，
    attempt 上限封顶，权限最小化。锁机制锚点：
    形态判别三真值、真红停派、上限常数、端点
    认 rerun-failed-jobs 不认整轮 rerun。"""
    bad = []
    if "workflow_run:" not in text \
            or "workflows: [ios-simulator]" not in text:
        bad.append("守望未认 ios-simulator workflow_run 终态")
    if "conclusion == 'failure'" not in text:
        bad.append("守望未限定整轮 failure"
                   "（cancelled 旧头会被复活）")
    for tok in ('"cancelled"', "steps == 0", "rid == 0",
                '"failure"', "steps > 0"):
        if tok not in text:
            bad.append(f"守望形态判别真值缺失 {tok}"
                       "（未获机位/真红分不清）")
    if "rerun-failed-jobs" not in text:
        bad.append("守望未走 rerun-failed-jobs 端点")
    if re.search(r"runs/\$\{RUN_ID\}/rerun[\"'\s]", text):
        bad.append("守望整轮 rerun 回潮"
                   "（成功 job 重跑抢机位）")
    m = re.search(r"MAX_ATTEMPT=(\d+)", text)
    if not m or not (1 < int(m.group(1)) <= 6):
        bad.append("守望 attempt 上限缺失或超 6"
                   "（无限抽签回潮）")
    if "actions: write" not in text:
        bad.append("守望缺 actions: write（rerun 无权限）")
    if "contents: write" in text:
        bad.append("守望权限越界 contents: write")
    if "decision=attempt-cap" not in text \
            or "decision=stale-head" not in text:
        bad.append("守望决策行缺失（超限/旧头停派无账）")
    return bad


def selftest():
    """负对照：合规键过、event 拆组红、缺 targets 红。"""
    ok = ("  group: ios-simulator-${{ github.ref }}-"
          "${{ format('gate-t{0}-a{1}-c{2}-f{3}-d{4}', "
          "inputs.targets, inputs.audit, inputs.core, "
          "inputs.full_matrix, inputs.device) }}")
    cases = [
        ("合规键", ok, False),
        ("event拆组", ok.replace("github.ref",
                                 "github.event_name"), True),
        ("缺targets", ok.replace("inputs.targets, ", ""),
         True),
        ("只认ref", "  group: ios-simulator-"
         "${{ github.ref }}-gate", True),
    ]
    fail = 0
    for name, sample, want_bad in cases:
        got_bad = bool(scan_concurrency(sample))
        print(f"{'✓' if got_bad == want_bad else '✗'} "
              f"selftest {name}: bad={got_bad}")
        fail |= got_bad != want_bad
    # 守望负对照：合规过、删 runner_id 判别红、
    # 上限放大红、整轮 rerun 红、权限越界红。
    wok = ("on:\n  workflow_run:\n"
           "    workflows: [ios-simulator]\n"
           "permissions:\n  actions: write\n"
           "  contents: read\n"
           "if: github.event.workflow_run."
           "conclusion == 'failure'\n"
           "MAX_ATTEMPT=6\n"
           'form: "cancelled" steps == 0 rid == 0 '
           '"failure" steps > 0\n'
           "gh api -X POST repos/x/actions/runs/"
           "${RUN_ID}/rerun-failed-jobs\n"
           "decision=attempt-cap decision=stale-head\n")
    wcases = [
        ("守望合规", wok, False),
        ("守望删runner判别", wok.replace("rid == 0", "rid"), True),
        ("守望上限放大", wok.replace("MAX_ATTEMPT=6",
                                     "MAX_ATTEMPT=99"), True),
        ("守望整轮rerun", wok.replace("rerun-failed-jobs",
                                      "rerun"), True),
        ("守望权限越界", wok.replace("contents: read",
                                     "contents: write"), True),
    ]
    for name, sample, want_bad in wcases:
        got_bad = bool(scan_watchdog(sample))
        print(f"{'✓' if got_bad == want_bad else '✗'} "
              f"selftest {name}: bad={got_bad}")
        fail |= got_bad != want_bad
    return fail


def scan_ios_sim_boot(text):
    """冷 daemon 不变量：launch_app 单源重试面，
    禁 launch 30s alarm 直调（run 48999938224 整步
    142）；bootstatus -b 恒 142 不得作 booted 硬门。
    线 AB 改判：launch_app 定义单源在
    scripts/sim_ci_lib.sh（workflow 三 job 同源
    source），计数认 workflow+lib 合并面。"""
    bad = []
    lib_path = ROOT / "scripts/sim_ci_lib.sh"
    lib = lib_path.read_text(encoding="utf-8") \
        if lib_path.exists() else ""
    both = text + "\n" + lib
    bad.extend(scan_concurrency(text))
    # launch_app 单源不变量：定义在 lib（>=1，关键项
    # 在位）、workflow 内零定义（防双源覆盖），不锁
    # 精确定义计数。
    if lib.count("launch_app()") < 1:
        bad.append("launch_app 定义缺失（lib 单源）")
    if "launch_app()" in text:
        bad.append("launch_app workflow 内重复定义（须 lib 单源）")
    # 行为锁（2026-12-16 改判）：audit 景循环新增
    # launch_app 调用点后写死 ==2 误杀；不变量是
    # 「一切 launch 经 launch_app 单源」——直调
    # simctl launch 只许在 lib 定义体内（首试+重试
    # 两关键项在位、体内 >=2），定义体外零直调，
    # 调用点 >=2（audit/core 两分支）。
    if text.count('launch_app "$UDID"') < 2:
        bad.append("audit/core 分支未走 launch_app")
    body_m = re.search(r"launch_app\(\) \{.*?\n\}",
                       lib, re.S)
    body = body_m.group(0) if body_m else ""
    outside = (text + "\n" + lib.replace(body, "", 1)) \
        if body else both
    if body.count("xcrun simctl launch") < 2 \
            or "launch retry" not in body:
        bad.append("launch_app 首试+重试关键项缺失")
    if "xcrun simctl launch" in outside:
        bad.append("simctl launch 直调回潮（须 launch_app 单源）")
    if "bounded 30 xcrun simctl launch" in both:
        bad.append("launch 30s alarm 直调回潮（须 launch_app）")
    if "boot_ready" in text:
        bad.append("bootstatus 硬门回潮（恒 142，误杀）")
    # 提速锁（2026-12-13）：bootstatus -b 恒 alarm 142，
    # 非注释行出现=每设备纯烧 60/240s；shutdown 在一次性
    # runner 上纯烧至多 30/60s/设备。两者禁回潮。
    for ln in text.splitlines():
        if ln.lstrip().startswith("#"):
            continue
        if "simctl bootstatus" in ln:
            bad.append("bootstatus 纯等待回潮（恒 142，install 重试面已吸收）")
        if "simctl shutdown" in ln:
            bad.append("shutdown 纯等待回潮（runner 一次性）")
    return bad


def main():
    files = tracked_files()
    secrets = scan_secrets(files)
    residue = scan_residue()
    wf = ROOT / ".github/workflows/moment-rust-web.yml"
    dedup = scan_workflow_dedup(wf.read_text(encoding="utf-8"))
    ios_wf = ROOT / ".github/workflows/ios-simulator.yml"
    sim_boot = scan_ios_sim_boot(ios_wf.read_text(encoding="utf-8"))
    wd_wf = ROOT / ".github/workflows/ios-simulator-watchdog.yml"
    watchdog = scan_watchdog(wd_wf.read_text(encoding="utf-8")) \
        if wd_wf.exists() else ["守望 workflow 缺失"]
    fail = 0
    if secrets:
        fail = 1
        print("✗ 密钥扫描命中（值不打印，须轮换并出仓）：")
        for s in secrets:
            print("  " + s)
    else:
        print(f"✓ 密钥通用扫描：{len(files)} 跟踪文件零命中"
              f"（{len(SECRET_PATTERNS)} 形态）")
    if residue:
        fail = 1
        print("✗ 退役残留（登记作用域内）：")
        for s in residue:
            print("  " + s)
    else:
        print(f"✓ 退役残留段内扫：{len(RESIDUE_REGISTRY)} 符号"
              "登记作用域零残留")
    if dedup:
        fail = 1
        print("✗ CI 去重不变量违规：")
        for s in dedup:
            print("  " + s)
    else:
        print("✓ CI 去重不变量：i18n 深检单跑顺序合规、"
              "桥清单无独立步双跑")
    if sim_boot:
        fail = 1
        print("✗ iOS 模拟器冷 daemon 不变量违规：")
        for s in sim_boot:
            print("  " + s)
    else:
        print("✓ iOS 模拟器冷 daemon 不变量：launch_app "
              "重试面在场、bootstatus 不作硬门")
    if watchdog:
        fail = 1
        print("✗ 判定未获机位守望不变量违规：")
        for s in watchdog:
            print("  " + s)
    else:
        print("✓ 判定未获机位守望不变量：形态判别、"
              "attempt 上限、真红停派、权限最小化在位")
    return fail


if __name__ == "__main__":
    sys.exit(selftest() if "--selftest" in sys.argv
             else main())
