#!/usr/bin/env python3
"""settings_twocol_scan 合成对照自检（线 CS-①，TWOCOL 复证）。

三例锁量测行为（修复 31c97472：卡右缘认卡跨实测缘 rx1+2）：
A 负对照：右竖栏钮在卡跨外、钮缘墨迹贴钮缘——旧搜索上限
  rx0+420 误认钮缘为卡右缘会 TRUNC 假红，新口径须 PASS。
B 正对照：右卡墨迹真贴卡右缘（margin 3pt）——须 TRUNC-FAIL。
C 单列对照：expect=1 须 PASS。
D 产品门对照：双卡各 220pt（解析 minColumnWidth
  与旧硬编 250 之间）——产品已双列，须 PASS
  （旧跨宽门假红面）。
任一例不符退出 1。合成图几何按脚本剖面口径构造
（951pt @2x、行墨迹在卡跨内）。
"""
import subprocess
import sys
import tempfile
import os

from PIL import Image, ImageDraw

S = 2
W, H = 951 * S, 700 * S
BG = (120, 120, 120)
CARD = (225, 225, 225)
INK = (40, 40, 40)


def base():
    im = Image.new("RGB", (W, H), BG)
    return im, ImageDraw.Draw(im)


def card(d, x0, x1, ink_right):
    d.rectangle([x0 * S, 120 * S, x1 * S, 600 * S], fill=CARD)
    # 行墨迹：多行横线，右缘到 ink_right
    for y in range(160, 580, 40):
        d.rectangle([(x0 + 16) * S, y * S, ink_right * S, (y + 10) * S], fill=INK)


def run(im, expect):
    with tempfile.NamedTemporaryFile(suffix=".png", delete=False) as f:
        im.save(f.name)
        path = f.name
    try:
        r = subprocess.run(
            [sys.executable, os.path.join(os.path.dirname(__file__),
                                          "settings_twocol_scan.py"),
             path, str(expect)],
            capture_output=True, text=True)
        return r.returncode, (r.stdout + r.stderr).strip()
    finally:
        os.unlink(path)


def main():
    fails = 0
    # A：右卡 480..880，墨迹右缘 861（margin 19）；竖栏钮
    # 885..940，钮内墨迹右缘 895（旧口径 margin≈5 假红面）
    im, d = base()
    card(d, 24, 440, 420)
    card(d, 480, 880, 861)
    d.rectangle([885 * S, 140 * S, 940 * S, 200 * S], fill=CARD)
    d.rectangle([890 * S, 160 * S, 895 * S, 180 * S], fill=INK)
    rc, out = run(im, 2)
    ok = rc == 0 and "TWOCOL PASS" in out
    print(f"A rail-button negative-control: {'PASS' if ok else 'FAIL'} rc={rc} {out}")
    fails += 0 if ok else 1
    # B：右卡墨迹右缘 877（margin 3，真截断）
    im, d = base()
    card(d, 24, 440, 420)
    card(d, 480, 880, 877)
    rc, out = run(im, 2)
    ok = rc == 1 and "TRUNC-FAIL" in out
    print(f"B true-truncation positive-control: {'PASS' if ok else 'FAIL'} rc={rc} {out}")
    fails += 0 if ok else 1
    # C：单列
    im, d = base()
    card(d, 24, 880, 861)
    rc, out = run(im, 1)
    ok = rc == 0 and "cols=1" in out
    print(f"C single-column: {'PASS' if ok else 'FAIL'} rc={rc} {out}")
    fails += 0 if ok else 1
    # D：双卡各 220pt（24..244 / 272..492），墨迹 margin 19
    im, d = base()
    card(d, 24, 244, 225)
    card(d, 272, 492, 473)
    rc, out = run(im, 2)
    ok = rc == 0 and "TWOCOL PASS" in out
    print(f"D product-gate-width: {'PASS' if ok else 'FAIL'} rc={rc} {out}")
    fails += 0 if ok else 1
    # E：空图 expect=1——零剖面无卡面证据须 FAIL
    # （旧口径 profiles=0 报 cols=1 假绿，线 B 负对照）
    im, d = base()
    rc, out = run(im, 1)
    ok = rc == 1 and "measure-missing" in out
    print(f"E blank-single negative-control: {'PASS' if ok else 'FAIL'} rc={rc} {out}")
    fails += 0 if ok else 1
    # F：双卡无墨 expect=2——inkMargin 哨兵 999 须 FAIL
    im, d = base()
    d.rectangle([24 * S, 120 * S, 440 * S, 600 * S], fill=CARD)
    d.rectangle([480 * S, 120 * S, 880 * S, 600 * S], fill=CARD)
    rc, out = run(im, 2)
    ok = rc == 1 and "ink-missing" in out
    print(f"F inkless-two negative-control: {'PASS' if ok else 'FAIL'} rc={rc} {out}")
    fails += 0 if ok else 1
    # G：错面图宽（无整数倍率匹配）须显式 FAIL 不猜倍率
    im = Image.new("RGB", (1000, 1400), BG)
    rc, out = run(im, 1)
    ok = rc == 1 and "scale-unresolved" in out
    print(f"G wrong-face-width negative-control: {'PASS' if ok else 'FAIL'} rc={rc} {out}")
    fails += 0 if ok else 1
    if fails:
        print(f"TWOCOL-TEST FAIL {fails}/7")
        return 1
    print("TWOCOL-TEST PASS 7/7")
    return 0


if __name__ == "__main__":
    sys.exit(main())
