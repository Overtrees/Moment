#!/usr/bin/env python3
"""键盘角区采样面判别扫描（fix_ios_launch_underlay_spin）。

判别景在候选面满幅红底：角区像素红=该面在远程键盘
backdrop 采样面内；角区白/页底=不在采样面。
扫描左右边缘列下半部（键盘区）红像素计数并报段账。

用法: kb_red_scan.py <png> [--gate]
--gate 时红像素为 0 退出码 1（winred 门禁）；
不带 --gate 只报数（rootred 对照）。
"""
import sys

from PIL import Image


def is_red(p):
    return p[0] > 180 and p[1] < 100 and p[2] < 100


def main() -> int:
    if len(sys.argv) < 2:
        print("usage: kb_red_scan.py <png> [--gate]")
        return 2
    path = sys.argv[1]
    gate = "--gate" in sys.argv
    im = Image.open(path).convert("RGB")
    w, h = im.size
    print(f"REDSCAN img={w}x{h}")
    total_red = 0
    for x in (2, 6, w - 3, w - 7):
        segs = []
        start = None
        lo, hi = int(h * 0.45), h
        for y in range(lo, hi):
            if is_red(im.getpixel((x, y))):
                total_red += 1
                if start is None:
                    start = y
            else:
                if start is not None:
                    segs.append((start, y - 1))
                    start = None
        if start is not None:
            segs.append((start, hi - 1))
        print(f"REDSCAN x={x} window={lo}-{hi} redsegs={segs}")
    print(f"REDSCAN total_red={total_red}")
    if gate and total_red == 0:
        print("REDSCAN FAIL no-red-in-corners")
        return 1
    print("REDSCAN PASS" if total_red else "REDSCAN REPORT no-red")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
