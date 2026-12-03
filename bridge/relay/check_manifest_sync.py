#!/usr/bin/env python3
"""桥工具清单三方对账（防 export_probe 型缺失再犯）。

比对三处工具名集合，任一不一致即非零退出：
  A. App 侧 MomentBridgeProtocol.toolNames（真源：App 分发器受理面）
  B. 中继 worker.js 的 TOOLS 描述符表（真源：tools/list 与受理门）
  C. （可选 --live）经连接器 client.py list-tools 拉到的线上清单

背景：manifestHash 只由工具名集合决定——名字表/哈希锚对齐
不能证明描述符表在位（0.9.105 export_probe：App 44 件、哈希
310daa68 三方一致，中继描述符表却只有 43 件、实测 unknown_tool）。
本检查把「集合相等」钉成可执行门：加工具必须三处同改。

用法：
  python3 check_manifest_sync.py [--app-file <MomentBridgeProtocol.swift>]
                                 [--live]
默认 --app-file 取本仓 rust/apps/ios/app/MomentBridgeProtocol.swift。
--live 需连接器凭据已配置（走 custom.moment-bridge/bin/client.py）。
"""
import argparse
import json
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", ".."))
WORKER = os.path.join(HERE, "worker.js")
CLIENT = os.path.expanduser(
    "~/workspace/custom-connectors/custom.moment-bridge/bin/client.py")


def app_names(path):
    src = open(path).read()
    m = re.search(r"toolNames[^=]*=\s*\[(.*?)\]", src, re.S)
    if not m:
        raise SystemExit(f"toolNames not found in {path}")
    return set(re.findall(r'"([a-z0-9_]+)"', m.group(1)))


def relay_names(path):
    src = open(path).read()
    body = src.split("const TOOLS")[1].split("];")[0]
    return set(re.findall(r'name: "([a-z0-9_]+)"', body))


def live_names():
    out = subprocess.run(
        [sys.executable, CLIENT, "list-tools"],
        capture_output=True, text=True, timeout=60)
    d = json.loads(out.stdout)
    tools = d.get("tools") or d.get("result", {}).get("tools") or []
    return {t["name"] for t in tools}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--app-file", default=os.path.join(
        REPO, "rust/apps/ios/app/MomentBridgeProtocol.swift"))
    ap.add_argument("--live", action="store_true")
    args = ap.parse_args()

    sets = {"app": app_names(args.app_file), "relay": relay_names(WORKER)}
    if args.live:
        sets["live"] = live_names()
    base = sets["app"]
    ok = True
    for label, s in sets.items():
        print(f"{label}: {len(s)} tools")
        if s != base:
            ok = False
            print(f"  MISSING vs app: {sorted(base - s)}")
            print(f"  EXTRA   vs app: {sorted(s - base)}")
    print("MANIFEST SYNC OK" if ok else "MANIFEST SYNC MISMATCH")
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
