#!/usr/bin/env python3
"""线上验证工具（波次 2 线 C 入仓，审计 §3.2.1）。

此前 verify_live 只存在于仓外临时脚本与历史报告，文档却写成
部署固定环节（审计 §3.1）。本脚本为仓内单源，部署链两步：
① 部署器出归档（dist 原样落 ~/workspace/moment-releases/<戳>）
② 本脚本核对线上 == 归档 + 跑 L1 子集 + 已知红对账。

核对口径（纯 HTTP，不受浏览器代理限；出网经环境代理）：
- index.html：线上剥 __APP_CONFIG__ 注入块后与归档逐字节全等；
  config 块在位断言，天气 key 只与仓外文件核值、只报
  matches 真假，值不打印不入仓。
- sw.js：VERSION == 戳，且 md5 全等。
- 其余归档文件逐个 md5 全等（_headers 为平台头文件、不以
  文件形态上线，跳过并明示）。
- 边缘缓存有界重试（--retries/--retry-delay，重试带 cache-bust）。

L1 子集（字节全等后）：默认对归档 dist 本地起服（生产同款
COOP/COEP/CORP 头）跑探针；--probe-base live 改打生产域
（探针经 scripts/launch.mjs 同款 env：MOMENT_PROXY/MOMENT_CDP_URL
由探针迁移后消费，未迁移探针仍硬编码 exe——见 WORKFLOW 口径）。
探针名单来源优先级：--probes > --l1-manifest（默认
tests/l1_manifest.json；接受 ["probe_x.mjs",...]、
{"probes":[...]}、{"slices":[{"web":"probe_x.mjs","level":"L1"}]}
三形）。manifest 缺失显式失败（旧内置 L1 死名单
与 manifest 双轨漂移退役，不回落硬编名单）。
已知红基线 --known-red FILE（JSON 数组或逐行名单，# 注释）：
预期红的探针红了记 KNOWN-RED 不算失败；预期红转绿记
BASELINE-DRIFT 并失败（基线须更新），--allow-known-green 降为警告。

退出码：0 全过；1 字节/版本不一致；2 用法或本地 IO 错误；
3 L1 意外红或基线漂移。末行固定 `LIVE == ARCHIVE <戳>`
（成功）或 `LIVE != ARCHIVE <戳> (<因>)`（失败）。
"""
import argparse
import functools
import hashlib
import http.server
import json
import os
import re
import subprocess
import sys
import threading
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

UA = {"User-Agent": "Mozilla/5.0 (X11; Linux x86_64) "
      "AppleWebKit/537.36 Chrome/131 Safari/537.36"}
PLACEHOLDER = b"<!-- MN-APP-CONFIG:INJECT -->"
CONFIG_RE = re.compile(rb"<script>[^<]*__APP_CONFIG__.*?</script>", re.S)
REPO = Path(__file__).resolve().parent.parent


def fetch(base, path, timeout, bust=False):
    url = base.rstrip("/") + path
    if bust:
        url += ("&" if "?" in url else "?") + f"vl={int(time.time() * 1000)}"
    try:
        req = urllib.request.Request(url, headers=UA)
        with urllib.request.urlopen(req, timeout=timeout) as r:
            return r.status, r.read()
    except urllib.error.HTTPError as e:
        return e.code, e.read()
    except Exception as e:  # 网络层失败计为状态 0，重试耗尽后报因
        return 0, str(e).encode()


def fetch_expect(base, path, want_md5, args):
    """有界重试拉取直至 md5 全等；返回 (ok, status, data)。"""
    status, data = 0, b""
    for attempt in range(args.retries + 1):
        status, data = fetch(base, path, args.timeout, bust=attempt > 0)
        if status == 200 and hashlib.md5(data).hexdigest() == want_md5:
            return True, status, data
        if attempt < args.retries:
            time.sleep(args.retry_delay)
    return False, status, data


def check_bytes(args):
    archive = Path(args.archive).expanduser()
    if not archive.is_dir():
        print(f"archive not found: {archive}")
        return 2
    stamp = args.stamp or archive.name
    failures = []

    # index.html：剥 config 逐字节 + config 在位 + 天气 key 核值。
    idx_local = (archive / "index.html").read_bytes()
    if PLACEHOLDER not in idx_local:
        failures.append("archive index.html 缺 MN-APP-CONFIG 占位符")
    status, live = 0, b""
    for attempt in range(args.retries + 1):
        status, live = fetch(args.base, "/", args.timeout, bust=attempt > 0)
        if status == 200 and CONFIG_RE.search(live):
            stripped = CONFIG_RE.sub(PLACEHOLDER, live)
            if stripped == idx_local:
                break
        if attempt < args.retries:
            time.sleep(args.retry_delay)
    if status != 200:
        failures.append(f"GET / status={status}")
    else:
        m = CONFIG_RE.search(live)
        if not m:
            failures.append("live index 缺 __APP_CONFIG__ 注入块")
        else:
            block = m.group(0)
            for field in (b"QWEATHER_API_KEY", b"CAIYUN_API_KEY"):
                if not re.search(field + rb'\s*:\s*"[^"]+"', block):
                    failures.append(f"live config {field.decode()} 缺失或为空")
            check_weather_keys(args, block, failures)
            if CONFIG_RE.sub(PLACEHOLDER, live) != idx_local:
                failures.append("index 剥 config 后与归档不逐字节全等")
            else:
                print("index live==archive (config stripped, byte-exact)")

    # sw.js VERSION == 戳。
    sw_local = (archive / "sw.js").read_bytes()
    m = re.search(rb"VERSION = '([^']+)'", sw_local)
    if not m or m.group(1).decode() != stamp:
        failures.append(f"archive sw VERSION != stamp {stamp}")
    ok, status, sw_live = fetch_expect(
        args.base, "/sw.js", hashlib.md5(sw_local).hexdigest(), args)
    m = re.search(rb"VERSION = '([^']+)'", sw_live)
    live_ver = m.group(1).decode() if m else "(none)"
    print(f"sw VERSION live={live_ver} stamp={stamp} md5={'ok' if ok else 'MISMATCH'}")
    if live_ver != stamp:
        failures.append(f"live sw VERSION {live_ver} != stamp {stamp}")
    if not ok:
        failures.append(f"sw.js md5 mismatch status={status}")

    # 其余文件逐个 md5。
    ok_n = bad_n = skip_n = 0
    for root, _dirs, names in os.walk(archive):
        for name in sorted(names):
            rel = "/" + os.path.relpath(os.path.join(root, name), archive)
            if rel in ("/index.html", "/sw.js"):
                continue
            if rel == "/_headers":
                skip_n += 1
                print("skip /_headers (platform headers, not served as file)")
                continue
            local = Path(root, name).read_bytes()
            ok, status, _ = fetch_expect(
                args.base, urllib.parse.quote(rel),
                hashlib.md5(local).hexdigest(), args)
            if ok:
                ok_n += 1
            else:
                bad_n += 1
                failures.append(f"MISMATCH {rel} status={status}")
                print(f"MISMATCH {rel} status={status}")
    print(f"files ok={ok_n} bad={bad_n} skipped={skip_n} "
          f"(+index/sw checked separately)")
    for f in failures:
        print(f"FAIL {f}")
    return 1 if failures else 0


def check_weather_keys(args, block, failures):
    """天气 key 只经仓外文件核值：只报 matches 真假，绝不打印值。"""
    path = Path(args.weather_keys).expanduser()
    if not path.is_file():
        msg = f"weather keys file absent ({path}), value check skipped"
        if args.require_weather_keys:
            failures.append(msg)
        else:
            print(msg)
        return
    try:
        keys = json.loads(path.read_text())
    except Exception as e:
        failures.append(f"weather keys file unreadable: {type(e).__name__}")
        return
    for name, field in (("qweather", "QWEATHER_API_KEY"),
                        ("caiyun", "CAIYUN_API_KEY")):
        m = re.search(field.encode() + rb'\s*:\s*"([^"]*)"', block)
        match = bool(m) and m.group(1).decode() == keys.get(name)
        print(f"{field} matches: {match}")
        if not match:
            failures.append(f"{field} 与仓外核值文件不一致")


def _norm(name):
    return name if name.endswith(".mjs") else name + ".mjs"


def load_probe_list(args):
    """返回 (探针文件名列表, 来源说明, live 表, 等级表)。"""
    if args.probes:
        names = [_norm(p.strip()) for p in args.probes.split(",") if p.strip()]
        return names, "--probes", {}, {}
    manifest = Path(args.l1_manifest)
    if not manifest.is_absolute():
        manifest = REPO / manifest
    if manifest.is_file():
        data = json.loads(manifest.read_text())
        live_map = {}
        level_map = {}
        if isinstance(data, dict) and isinstance(data.get("probes"), list):
            for p in data["probes"]:
                if isinstance(p, dict) and p.get("name"):
                    live_map[_norm(p["name"])] = bool(p.get("live", True))
                    level_map[_norm(p["name"])] = p.get("level", "L1")
        if isinstance(data, list):
            return [_norm(x) for x in data], str(manifest), live_map, level_map
        if isinstance(data, dict) and isinstance(data.get("tiers"), dict):
            tiers = data["tiers"]
            if args.tier == "all":
                names = [n for t in tiers.values() for n in t]
            elif args.tier in tiers:
                names = tiers[args.tier]
            else:
                raise ValueError(f"tier {args.tier} not in manifest {list(tiers)}")
            return [_norm(n) for n in names], \
                f"{manifest} tier={args.tier}", live_map, level_map
        if isinstance(data, dict) and isinstance(data.get("slices"), list):
            return [_norm(s["web"]) for s in data["slices"]
                    if s.get("web") and s.get("level", "L1") == "L1"], \
                str(manifest), live_map, level_map
        raise ValueError(f"unrecognized l1 manifest shape: {manifest}")
    raise ValueError(
        f"l1 manifest missing: {manifest} "
        "(no builtin fallback list; pass --probes or "
        "--l1-manifest)")


def load_known_red(args):
    if not args.known_red or not Path(args.known_red).expanduser().is_file():
        return set()
    text = Path(args.known_red).expanduser().read_text()
    try:
        data = json.loads(text)
        if isinstance(data, list):
            return {str(x) for x in data}
    except json.JSONDecodeError:
        pass
    return {ln.strip() for ln in text.splitlines()
            if ln.strip() and not ln.strip().startswith("#")}


class ArchiveHandler(http.server.SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header("Cross-Origin-Opener-Policy", "same-origin")
        self.send_header("Cross-Origin-Embedder-Policy", "require-corp")
        self.send_header("Cross-Origin-Resource-Policy", "same-origin")
        super().end_headers()

    def log_message(self, *a):
        pass


def node_cmd(probe_path):
    """探针 import playwright-core：仓内无 node_modules 时生成
    临时 loader 重定向到仓外探针环境（不污染仓树）。"""
    if (REPO / "node_modules/playwright-core").is_dir():
        return ["node", str(probe_path)]
    probe_env = Path(os.environ.get(
        "MOMENT_PROBE_ENV",
        Path.home() / "workspace/tools/probe-env")).expanduser()
    pkg = probe_env / "node_modules/playwright-core"
    if not pkg.is_dir():
        return ["node", str(probe_path)]  # 让探针自身报错，账面可见
    loader = Path(f"/tmp/moment-vl-loader-{os.getpid()}.mjs")
    loader.write_text(
        "import { register } from 'node:module';\n"
        "register('data:text/javascript,' + encodeURIComponent(`\n"
        "export async function resolve(spec, ctx, next) {\n"
        f"  if (spec === 'playwright-core') return {{ url: 'file://{pkg}/index.mjs', shortCircuit: true }};\n"
        "  return next(spec, ctx);\n"
        "}`));\n")
    return ["node", "--import", str(loader), str(probe_path)]


def ensure_webkit(probes):
    """webkit 支环境自愈（2026-12-28 定因：VM 替换后
    ~/.cache/ms-playwright 只剩 chromium，9 支 webkit L1
    全红于 launch 缺浏览器、与产品无关）。名单含 webkit
    探针且缓存无 webkit-* 时，经 probe-env 的
    playwright-core cli 一次装齐；装不上明示 ENV-MISSING
    并继续（探针自身红账面可见，不静默跳过）。"""
    need = any(
        "webkit" in (REPO / "tests" / n).read_text(
            encoding="utf-8", errors="ignore")
        for n in probes if (REPO / "tests" / n).is_file())
    if not need:
        return
    cache = Path(os.environ.get(
        "PLAYWRIGHT_BROWSERS_PATH",
        Path.home() / ".cache/ms-playwright")).expanduser()
    if any(cache.glob("webkit-*")):
        return
    probe_env = Path(os.environ.get(
        "MOMENT_PROBE_ENV",
        Path.home() / "workspace/tools/probe-env")).expanduser()
    cli = probe_env / "node_modules/playwright-core/cli.js"
    if not cli.is_file():
        cli = REPO / "node_modules/playwright-core/cli.js"
    print(f"ENV-HEAL webkit browser missing in {cache}, installing")
    try:
        r = subprocess.run(["node", str(cli), "install", "webkit"],
                           capture_output=True, text=True, timeout=300)
        ok = r.returncode == 0 and any(cache.glob("webkit-*"))
    except Exception as e:
        ok, r = False, e
    print("ENV-HEAL webkit installed" if ok else
          f"ENV-MISSING webkit install failed ({r}); "
          f"manual: node {cli} install webkit")


def run_l1(args):
    probes, source, live_map, level_map = load_probe_list(args)
    known_red = load_known_red(args)
    print(f"L1 subset ({len(probes)}) from {source}; "
          f"known-red baseline: {sorted(known_red) or 'none'}")
    ensure_webkit(probes)
    server = None
    if args.probe_base == "live":
        base = args.base.rstrip("/") + "/"
        print(f"probe base: LIVE {base} (production domain)")
    else:
        handler = functools.partial(
            ArchiveHandler, directory=str(Path(args.archive).expanduser()))
        server = http.server.ThreadingHTTPServer(("127.0.0.1", args.port), handler)
        threading.Thread(target=server.serve_forever, daemon=True).start()
        base = f"http://127.0.0.1:{server.server_address[1]}/"
        print(f"probe base: archive served at {base}")
    unexpected, drift, nonl1_red = [], [], []
    try:
        for name in probes:
            if args.probe_base == "live" and live_map.get(name) is False:
                # 自服务探针忽略 BASE：明示 SKIP-LIVE，不假报线上 PASS。
                print(f"SKIP-LIVE {name} (self-serving, ignores BASE)")
                continue
            probe = REPO / "tests" / name
            if not probe.is_file():
                print(f"MISSING tests/{name}")
                if level_map.get(name, "L1") == "L1":
                    unexpected.append(name)
                else:
                    nonl1_red.append(name)
                continue
            # 自服务探针（distArg）忽略 http BASE、回落树内
            # dist：传归档目录使测的正是部署包（2026-12-13
            # 红4支定因：树内 dist 与归档同字节时假红源于
            # 并行抢 CPU，但口径本身须锁归档、防陈旧 dist）。
            self_serving = "distArg" in probe.read_text(
                encoding="utf-8", errors="ignore")
            arg = (str(Path(args.archive).expanduser())
                   if self_serving and args.probe_base != "live"
                   else base)
            passed, out = False, ""
            for attempt in range(2):
                try:
                    r = subprocess.run(
                        node_cmd(probe) + [arg], cwd=REPO,
                        capture_output=True, text=True,
                        timeout=args.probe_timeout)
                    out = r.stdout + r.stderr
                    # 成功判据与 run_all 同口径：smoke-* 退出码 0
                    # 且无 ✗ 行；probe_* 退出码 0 且 ALL PASS。
                    if name.startswith("smoke-"):
                        passed = r.returncode == 0 and "✗" not in out
                    else:
                        passed = r.returncode == 0 and "ALL PASS" in out
                except subprocess.TimeoutExpired:
                    passed, out = False, f"timeout after {args.probe_timeout}s"
                if passed:
                    if attempt:
                        print(f"FLAKY-PASS {name} (retry 1, 首跑红尾: {first_tail})")
                    break
                if attempt == 0:
                    first_tail = out.splitlines()[-1] if out.splitlines() else ""
                    print(f"RETRY {name} (首跑红，串行复跑一次定性)")
            # FLAKY-PASS 已明示，不冒充首跑绿；二跑仍红才计红。
            # 判定门新规（线 BW）：只认 L1 全绿；L2/L3 红登记不判红。
            is_l1 = level_map.get(name, "L1") == "L1"
            if passed and name in known_red and is_l1:
                drift.append(name)
                print(f"BASELINE-DRIFT {name} (known-red turned green)")
            elif passed:
                print(f"PASS {name}")
            elif name in known_red and is_l1:
                print(f"KNOWN-RED {name}")
            elif is_l1:
                unexpected.append(name)
                print(f"FAIL {name} (L1)")
                print("\n".join(out.splitlines()[-8:]))
            else:
                nonl1_red.append(name)
                print(f"NONL1-RED {name} level={level_map.get(name)}（登记不判红）")
                print("\n".join(out.splitlines()[-8:]))
    finally:
        if server:
            server.shutdown()
    if nonl1_red:
        print(f"NONL1-RED 登记清单（不判红）：{nonl1_red}")
    if unexpected:
        print(f"L1 unexpected red: {unexpected}")
    if drift and not args.allow_known_green:
        print(f"L1 baseline drift (update known-red file): {drift}")
    return 3 if unexpected or (drift and not args.allow_known_green) else 0


def main():
    sys.stdout.reconfigure(line_buffering=True)
    ap = argparse.ArgumentParser(
        description="核对线上 == 归档（字节全等）+ L1 子集 + 已知红对账")
    ap.add_argument("--stamp", help="部署戳（缺省取归档目录名）")
    ap.add_argument("--archive",
                    help="归档目录（缺省 ~/workspace/moment-releases/<戳>）")
    ap.add_argument("--base", default="https://canopies-moment.pages.dev",
                    help="生产域（缺省 %(default)s）")
    ap.add_argument("--weather-keys", default="~/ios-native/weather-keys.json",
                    help="仓外天气 key 核值文件（只核值不打印）")
    ap.add_argument("--require-weather-keys", action="store_true",
                    help="核值文件缺失也算失败")
    ap.add_argument("--timeout", type=float, default=60)
    ap.add_argument("--retries", type=int, default=3,
                    help="边缘缓存有界重试次数")
    ap.add_argument("--retry-delay", type=float, default=5)
    ap.add_argument("--no-l1", action="store_true", help="只核字节，不跑 L1")
    ap.add_argument("--probes", help="逗号分隔探针名单，覆盖 L1 清单")
    ap.add_argument("--l1-manifest", default="tests/l1_manifest.json")
    ap.add_argument("--tier", default="deploy",
                    help="manifest 档位（deploy=部署必跑默认/nightly/baseline/ondemand/all）")
    ap.add_argument("--probe-base", choices=["archive", "live"],
                    default="archive",
                    help="archive=归档本地起服（默认）；live=直打生产域")
    ap.add_argument("--known-red", default="tests/l1_known_red.txt",
                    help="已知红基线文件（JSON 数组或逐行，缺省 tests/l1_known_red.txt）")
    ap.add_argument("--allow-known-green", action="store_true")
    ap.add_argument("--port", type=int, default=0, help="归档起服端口，0=自动")
    ap.add_argument("--probe-timeout", type=float, default=240)
    args = ap.parse_args()

    if not args.archive:
        if not args.stamp:
            ap.error("--stamp 与 --archive 至少给一个")
        args.archive = str(Path.home() / "workspace/moment-releases" / args.stamp)
    stamp = args.stamp or Path(args.archive).name
    print(f"verify_live stamp={stamp} archive={args.archive} base={args.base}")

    rc = check_bytes(args)
    if rc != 0:
        print(f"LIVE != ARCHIVE {stamp} (byte check rc={rc})")
        return rc
    if not args.no_l1:
        try:
            rc = run_l1(args)
        except (ValueError, OSError) as e:
            print(f"L1 setup error: {e}")
            print(f"LIVE != ARCHIVE {stamp} (L1 setup)")
            return 2
        if rc != 0:
            print(f"LIVE != ARCHIVE {stamp} (bytes equal, L1 rc={rc})")
            return rc
    print(f"LIVE == ARCHIVE {stamp}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
