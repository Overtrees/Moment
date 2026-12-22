#!/usr/bin/env python3
"""键盘角区白带扫描（用户 2026-12-16 11:07 像素口径）。

对落定截图边缘列 x=2 与 x=w-3 在 kbTop 窗口逐行扫描纯白段
（>=250 三通道），段账如实输出：有白带报白带段并判 FAIL
入退出码（旧恒 return 0 使 FAIL 只剩打印、门禁假绿）。
用法：kb_pixel_scan.py <png> <kbTopPoints> [期望色 R G B]
      [--win-w PT]
kbTop 认景实测优先（线 B）：png 同目录 audit-md-<scene>.txt
含 kbTop=<int>（景 keyboardLayoutGuide 实测发布）时认
实测值，argv 夹具值（workflow 546 单机竖屏字面）只作
无实测时回落，账面 kbTopSrc 标源；实测 ≤0 不认。
倍率认图宽/窗宽换算：--win-w 给定直除，否则按已知
设备窗宽匹配整数倍率，无匹配显式 FAIL（不回落写死
窗高 874）。pageRef 解析 T.bg 浅色，不硬编副本。

带期望色时另判角区采样色（线 W 编辑页纯色背景锁面）：
左右缘 kbTop 下方采样点须逐通道落在期望色 ±14 内，
输出 CORNER-COLOR PASS/FAIL 行，FAIL 同入退出码。
退出码 0=PASS（无白带且角色合），1=FAIL。
"""
import os
import re
import sys

from PIL import Image

import scan_tokens as tok


def audit_kbtop(png_path):
    """景 audit 实测 kbTop：sim-iphone-<scene>.png →
    同目录（或 cwd）audit-md-<scene>.txt 末个 kbTop=。"""
    base = os.path.basename(png_path)
    m = re.match(r"sim-(?:iphone-)?(.+)\.png$", base)
    if not m:
        return None
    scene = m.group(1)
    for d in (os.path.dirname(os.path.abspath(png_path)),
              os.getcwd()):
        try:
            text = open(os.path.join(
                d, f"audit-md-{scene}.txt"),
                encoding="utf-8", errors="ignore").read()
        except OSError:
            continue
        hits = re.findall(r"kbTop=(-?\d+)", text)
        if hits and int(hits[-1]) > 0:
            return int(hits[-1])
    return None


def main() -> int:
    args = [a for a in sys.argv[1:]]
    win_w = None
    if "--win-w" in args:
        i = args.index("--win-w")
        win_w = float(args[i + 1])
        del args[i:i + 2]
    path = args[0]
    kbtop = int(args[1]) if len(args) > 1 and args[1].isdigit() else -1
    expect = None
    if len(args) > 4:
        expect = tuple(int(args[i]) for i in (2, 3, 4))
    im = Image.open(path).convert("RGB")
    w, h = im.size
    try:
        scale, win_pt = tok.infer_scale(w, win_w)
        page_ref = tok.t_color("bg")[0]
    except tok.TokenParseError as e:
        print(f"PIXEL FAIL token-parse {e}")
        return 1
    print(tok.tokens_line(pageRef=page_ref, winPt=win_pt))
    measured = audit_kbtop(path)
    kbtop_src = "argv"
    if measured is not None:
        kbtop, kbtop_src = measured, "audit-measured"
    kbpx = int(kbtop * scale) if kbtop > 0 else h // 2
    print(f"PIXEL img={w}x{h} scale={scale:.2f} kbTopPx={kbpx} "
          f"kbTop={kbtop} kbTopSrc={kbtop_src}")

    def white(p):
        return p[0] >= 250 and p[1] >= 250 and p[2] >= 250

    # 扫描窗/采样偏移认 pt 换算（旧 px 写死随倍率漂移）
    white_total = 0
    for x in (2, w - 3):
        segs = []
        start = None
        lo = max(0, kbpx - int(67 * scale))
        hi = min(h, kbpx + int(40 * scale))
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
        white_total += len(segs)
        print(f"PIXEL x={x} window={lo}-{hi} whitesegs={segs}")
        for dy in (-10, -2, 2, 10):
            yy = kbpx + int(dy * scale)
            if 0 <= yy < h:
                print(f"PIXEL x={x} y={yy} rgb={im.getpixel((x, yy))}")
    print(f"PIXEL pageRef={page_ref} scan=done "
          f"whitesegsTotal={white_total}")
    ok = white_total == 0
    if expect is not None:
        color_ok = True
        for x in (2, w - 3):
            for dy in (3, 10):
                yy = kbpx + int(dy * scale)
                if not (0 <= yy < h):
                    color_ok = False
                    print(f"CORNER-COLOR x={x} y={yy} out-of-range")
                    continue
                p = im.getpixel((x, yy))
                near = all(abs(p[i] - expect[i]) <= 14 for i in range(3))
                color_ok = color_ok and near
                print(f"CORNER-COLOR x={x} y={yy} rgb={p} near={1 if near else 0}")
        print(f"CORNER-COLOR expect={expect} "
              f"{'PASS' if color_ok else 'FAIL'}")
        ok = ok and color_ok
    print(f"PIXEL verdict={'PASS' if ok else 'FAIL'}")
    return 0 if ok else 1


if __name__ == "__main__":
    raise SystemExit(main())
