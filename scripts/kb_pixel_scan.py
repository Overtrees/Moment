#!/usr/bin/env python3
"""键盘角区白带扫描（用户 2026-12-16 11:07 像素口径）。

对落定截图边缘列 x=2 与 x=w-3 在 kbTop 窗口逐行扫描纯白段
（>=250 三通道），段账如实输出：有白带报白带段，不判读为无。
白角修复归线 B，本脚本只锁扫描执行与段账输出，不以白带判红。
用法：kb_pixel_scan.py <png> <kbTopPoints> [期望色 R G B]

带期望色时另判角区采样色（线 W 编辑页纯色背景锁面）：
左右缘 kbTop 下方采样点须逐通道落在期望色 ±14 内，
输出 CORNER-COLOR PASS/FAIL 行供门禁判读。
"""
import sys

from PIL import Image


def main() -> int:
    path = sys.argv[1]
    kbtop = int(sys.argv[2]) if len(sys.argv) > 2 and sys.argv[2].isdigit() else -1
    expect = None
    if len(sys.argv) > 5:
        expect = tuple(int(sys.argv[i]) for i in (3, 4, 5))
    im = Image.open(path).convert("RGB")
    w, h = im.size
    scale = h / 874.0
    kbpx = int(kbtop * scale) if kbtop > 0 else h // 2
    print(f"PIXEL img={w}x{h} scale={scale:.2f} kbTopPx={kbpx}")

    def white(p):
        return p[0] >= 250 and p[1] >= 250 and p[2] >= 250

    for x in (2, w - 3):
        segs = []
        start = None
        lo, hi = max(0, kbpx - 200), min(h, kbpx + 120)
        for y in range(lo, hi):
            if white(im.getpixel((x, y))):
                if start is None:
                    start = y
            else:
                if start is not None:
                    segs.append((start, y - 1))
                    start = None
        if start is not None:
            segs.append((start, hi - 1))
        print(f"PIXEL x={x} window={lo}-{hi} whitesegs={segs}")
        for yy in (kbpx - 30, kbpx - 5, kbpx + 5, kbpx + 30):
            if 0 <= yy < h:
                print(f"PIXEL x={x} y={yy} rgb={im.getpixel((x, yy))}")
    print("PIXEL pageRef=(218,227,240) scan=done")
    if expect is not None:
        ok = True
        for x in (2, w - 3):
            for yy in (kbpx + 8, kbpx + 30):
                if not (0 <= yy < h):
                    ok = False
                    print(f"CORNER-COLOR x={x} y={yy} out-of-range")
                    continue
                p = im.getpixel((x, yy))
                near = all(abs(p[i] - expect[i]) <= 14 for i in range(3))
                ok = ok and near
                print(f"CORNER-COLOR x={x} y={yy} rgb={p} near={1 if near else 0}")
        print(f"CORNER-COLOR expect={expect} {'PASS' if ok else 'FAIL'}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
