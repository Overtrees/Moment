#!/usr/bin/env python3
"""派线前资源预检：按任务类别给出本地机 / 远程验证机落点建议。

机制全文见 docs/reports/v0.9.md。
本脚本只读探测、零副作用：读本地 /proc 与 df；远程经 --remote-helper
（工作区连接器 helper 的 exec 子命令）发一条只读探测命令。
远程不可达时只给本地侧结论并标注 remote=unknown，不臆造远程状态。

用法：
  python3 scripts/dispatch_preflight.py --class static
  python3 scripts/dispatch_preflight.py --class smoke \
      --remote-helper <helper.py> --remote-id <machine-id>

类别（class）：
  static      门禁静态段 / 文档门禁 / i18n 深检 / 清单离线对账（纯文本面）
  rust-small  纯 Rust 小 crate 单测（core 级，排除大夹具）
  rust-full   cargo 全量 test / verify_rustweb（含 wasm 构建面）
  swift-type  Swift 逐文件真类型检（primary 单文件）
  build       FFI 重建 / Swift 全量构建组版（重活令牌类）
  smoke       smoke_ios 四步 / 全量回归（重活令牌类，最重）
  web-probe   Web 构建 + Playwright 探针（浏览器面）
  bridge      桥实测（依赖真机 App 在线，与两机资源无关）
  sim-typecheck 判定派发前双 -D typecheck 预检（重活令牌类；
              scripts/sim_typecheck_preflight.sh，红即不派判定轮，
              决策行落构建机日志并写进派单；口径见 GATES 4.6）
  x86sim-prejudge x86Sim ubuntu 并行预判（云机类，不占本地/远程
              机位；派发方手动 dispatch x86sim-prejudge.yml 并带
              对应头 BUILD-CACHE-KEY，绿不替代 L1；口径见
              WORKFLOW 3.3 预判段与 GATES 4.6）
"""

import argparse
import json
import shutil
import subprocess
import sys

# ---- 阈值（2026-12-03 实测标定，推导见机制文档 §二/§三） ----
LOCAL_MEM_FLOOR_MB = 900        # 本地 MemAvailable 低于此值：一切编译类禁入本地
LOCAL_MEM_CARGO_MB = 1200       # 本地跑 -j2 小 crate 单测所需（实测峰值 701MiB + 余量）
LOCAL_LOAD_CEIL = 6.0           # 本地 1 分钟负载高于此值：编译类排队
LOCAL_DISK_FLOOR_GB = 10        # 本地磁盘余量低于此值：禁新建 target
REMOTE_DISK_TOKEN_GB = 2.5      # 远程重活（smoke/组版）开工盘位线
REMOTE_DISK_WARN_GB = 4.0       # 低于此值：远程只许轻活并触发清理盘点
REMOTE_LOAD_TOKEN = 8.0         # 远程 1 分钟负载高于此值：重活令牌不发放


def local_probe():
    mem_avail_mb = None
    load1 = None
    try:
        with open("/proc/meminfo") as f:
            for line in f:
                if line.startswith("MemAvailable:"):
                    mem_avail_mb = int(line.split()[1]) // 1024
        with open("/proc/loadavg") as f:
            load1 = float(f.read().split()[0])
    except OSError:
        pass
    disk_free_gb = None
    try:
        du = shutil.disk_usage(".")
        disk_free_gb = du.free / (1024 ** 3)
    except OSError:
        pass
    return {"mem_avail_mb": mem_avail_mb, "load1": load1,
            "disk_free_gb": disk_free_gb}


def remote_probe(helper, machine_id):
    """经连接器 helper 发只读探测；失败返回 None（不臆造）。"""
    if not helper or not machine_id:
        return None
    cmd = ("cat /proc/loadavg; grep MemAvailable /proc/meminfo; "
           "df -k /data | tail -1; "
           "pgrep -fc 'build-app2|smoke_ios|sim_typecheck_preflight|cargo (test|build)' || true")
    try:
        out = subprocess.run(
            ["python3", helper, "machines", "exec", "--id", machine_id,
             "--", cmd],
            capture_output=True, text=True, timeout=60)
        body = json.loads(out.stdout)
        text = body.get("body", {}).get("stdout", "")
    except Exception:
        return None
    res = {}
    try:
        lines = [ln for ln in text.splitlines() if ln.strip()]
        res["load1"] = float(lines[0].split()[0])
        for ln in lines:
            if ln.startswith("MemAvailable:"):
                res["mem_avail_mb"] = int(ln.split()[1]) // 1024
            if "/data" in ln and ln.split()[-1] == "/data":
                res["disk_free_gb"] = int(ln.split()[3]) / (1024 ** 2)
            if ln.strip().isdigit():
                res["heavy_procs"] = int(ln.strip())
    except Exception:
        return None
    return res or None


def decide(cls, loc, rem):
    """返回 (落点, 理由列表)。落点 ∈ local / remote / remote-token / either / blocked。"""
    reasons = []
    lm = loc.get("mem_avail_mb")
    ll = loc.get("load1")
    ld = loc.get("disk_free_gb")
    local_ok = (lm is not None and lm >= LOCAL_MEM_CARGO_MB
                and (ll is None or ll < LOCAL_LOAD_CEIL)
                and (ld is None or ld >= LOCAL_DISK_FLOOR_GB))
    if lm is not None and lm < LOCAL_MEM_FLOOR_MB:
        reasons.append(f"本地内存红线：MemAvailable {lm}MiB < {LOCAL_MEM_FLOOR_MB}MiB，编译类禁入本地")
        local_ok = False

    if cls == "bridge":
        return "either", ["桥实测依赖真机 App 前台在线，与两机资源无关；发起机任选"]

    if cls == "x86sim-prejudge":
        return "either", ["预判跑 GitHub ubuntu-24.04 云机（每景一 job 并行），"
                          "不占本地/远程机位与重活令牌；派发须带对应头判定轮 "
                          "BUILD-CACHE-KEY 全值，缺对应头 sim 缓存供应即红、"
                          "不降级异头；绿记预判绿、不替代 L1"]

    if cls == "static":
        # 纯文本面：实测峰值 ≤54MiB，内存红线之上即可本地
        if lm is not None and lm >= 300:
            return "local", [f"静态段实测峰值约 54MiB，本地内存 {lm}MiB 足够；不占远程"]
        return "remote", ["本地内存低于 300MiB（异常态），静态段改走远程轻活面"]

    if cls in ("rust-small", "swift-type"):
        if local_ok:
            return "local", [f"本地可承接（MemAvailable {lm}MiB ≥ {LOCAL_MEM_CARGO_MB}MiB，"
                             f"负载 {ll}，盘余 {ld:.0f}G）；须 -j2 限并行"]
        reasons.append("本地不达承接线（内存/负载/磁盘任一），回落远程排队")
        return "remote", reasons

    if cls == "rust-full":
        # 全量含 storage 大夹具与 wasm 面：默认远程；远程不可用且本地宽裕时仅作兜底自检
        if rem and rem.get("disk_free_gb") is not None and rem["disk_free_gb"] < REMOTE_DISK_WARN_GB:
            reasons.append(f"远程盘余 {rem['disk_free_gb']:.1f}G < {REMOTE_DISK_WARN_GB}G，先清理盘点")
        reasons.append("全量 test 含大夹具与 wasm 构建面，默认远程；本地只作兜底自检（-j2、分 crate）")
        return "remote", reasons

    if cls == "web-probe":
        return "remote", ["浏览器面本地不可用（无头 Chromium 在本地环境起即崩），固定远程；"
                          "远程盘位/负载不足时排队，不回落本地"]

    if cls in ("build", "smoke", "sim-typecheck"):
        if rem is None:
            return "remote-token", ["重活固定远程且须持串行令牌；远程状态未探测，"
                                    "开工前须复测盘位与负载"]
        rd = rem.get("disk_free_gb")
        rl = rem.get("load1")
        hp = rem.get("heavy_procs")
        if rd is not None and rd < REMOTE_DISK_TOKEN_GB:
            return "blocked", [f"远程盘余 {rd:.2f}G < {REMOTE_DISK_TOKEN_GB}G：禁止开工，"
                               "先按清理硬规则腾盘（只清已收口线、清前核无在跑引用）"]
        if hp:
            return "blocked", [f"远程已有 {hp} 个重活进程在跑：令牌被占，排队等待，禁止并行抢盘"]
        if rl is not None and rl >= REMOTE_LOAD_TOKEN:
            return "blocked", [f"远程负载 {rl} ≥ {REMOTE_LOAD_TOKEN}：重活排队，禁止叠加"]
        return "remote-token", [f"远程盘余 {rd:.1f}G、负载 {rl}、无重活在跑：可持令牌开工"]
    return "either", ["未知类别，按 static 口径处理并人工复核"]


def main():
    ap = argparse.ArgumentParser(description="派线前资源预检（只读）")
    ap.add_argument("--class", required=True, dest="cls",
                    choices=["static", "rust-small", "rust-full", "swift-type",
                             "build", "smoke", "web-probe", "bridge",
                             "sim-typecheck", "x86sim-prejudge"])
    ap.add_argument("--remote-helper", default=None,
                    help="远程连接器 helper 路径（instabox 类 exec 工具）")
    ap.add_argument("--remote-id", default=None, help="远程机器 id")
    args = ap.parse_args()

    loc = local_probe()
    rem = remote_probe(args.remote_helper, args.remote_id)
    place, reasons = decide(args.cls, loc, rem)

    print(f"class={args.cls}")
    print(f"local:  MemAvailable={loc['mem_avail_mb']}MiB load1={loc['load1']} "
          f"disk_free={loc['disk_free_gb']:.1f}G" if loc['disk_free_gb'] is not None
          else f"local:  {loc}")
    if rem is None:
        print("remote: unknown（未探测或不可达）")
    else:
        print(f"remote: MemAvailable={rem.get('mem_avail_mb')}MiB load1={rem.get('load1')} "
              f"disk_free={rem.get('disk_free_gb')}G heavy_procs={rem.get('heavy_procs')}")
    print(f"==> 落点建议：{place}")
    for r in reasons:
        print(f"    - {r}")
    return 0 if place != "blocked" else 2


if __name__ == "__main__":
    sys.exit(main())
