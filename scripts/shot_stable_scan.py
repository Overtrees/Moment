#!/usr/bin/env python3
"""截图落定稳定性量测（线 CS-①，SUBPAGE-CENTER 175.3；
线 B 尾巴清理整替：认窗尺寸+内容锚，稳定性单独不算落定）。

用法：
  shot_stable_scan.py <pngA> <pngB> [--win WxH]
  shot_stable_scan.py --win-check <png> <W>x<H>

双图判据：页头带（55–300pt，避状态栏时钟区）内通道
差 >12 的像素占比 <0.05% 即像素稳定。决策行稳定只证明
onAppear 已记行（push 动画起点），慢 runner 上动画可拉
长至行稳定窗外（diag 钮顶 175.3 vs 落定 189.7）。
--win 给定时两图 pt 尺寸须与决策行 win= 逐值对账
（整数倍率 2/3，容差 2pt）：错 display 的截图（Duo
折叠 display=1 / 展开 display=3，默认截图无 display
参数时拍到异面或直接失败）尺寸对不上即判未落定，
不认异面冻结帧的像素稳定。--win-check 单图同判，
供落定门逐 display 试拍选面。
"""
import sys

from PIL import Image

PT_W = (402, 466, 669, 874, 951, 1032, 1376)


def scale_of(w):
    return min((2, 3), key=lambda s: min(abs(w / s - pt) for pt in PT_W))


def win_match(path, win):
    """图 pt 尺寸与期望窗对账。返回 (ok, 描述)。"""
    try:
        ww, wh = (float(v) for v in win.lower().split("x"))
        im = Image.open(path)
        w, h = im.size
    except Exception as e:  # 文件缺失/损坏/参数坏：未落定
        return False, f"unreadable {e}"
    for s in (2, 3):
        if abs(w / s - ww) <= 2 and abs(h / s - wh) <= 2:
            return True, f"px={w}x{h} scale={s} pt={w/s:.0f}x{h/s:.0f}"
    return False, f"px={w}x{h} win={win} no-integer-scale-match"


def main():
    args = sys.argv[1:]
    if args[:1] == ["--win-check"]:
        ok, desc = win_match(args[1], args[2])
        print(f"SHOT-WIN {'PASS' if ok else 'FAIL'} {desc}")
        return 0 if ok else 1
    win = None
    if "--win" in args:
        i = args.index("--win")
        win = args[i + 1]
        del args[i:i + 2]
    if win:
        for p in args[:2]:
            ok, desc = win_match(p, win)
            if not ok:
                print(f"SHOT-STABLE FAIL win-mismatch {p} {desc}")
                return 1
    a = Image.open(args[0]).convert("RGB")
    b = Image.open(args[1]).convert("RGB")
    if a.size != b.size:
        print(f"SHOT-STABLE FAIL size {a.size} != {b.size}")
        return 1
    w, h = a.size
    s = scale_of(w)
    y0, y1 = int(55 * s), min(h, int(300 * s))
    pa, pb = a.load(), b.load()
    changed = 0
    total = 0
    for y in range(y0, y1, 2):
        for x in range(0, w, 2):
            total += 1
            ca, cb = pa[x, y], pb[x, y]
            if max(abs(ca[0] - cb[0]), abs(ca[1] - cb[1]),
                   abs(ca[2] - cb[2])) > 12:
                changed += 1
    frac = changed / max(total, 1)
    if frac < 0.0005:
        print(f"SHOT-STABLE PASS changed={changed}/{total} frac={frac:.5f}")
        return 0
    print(f"SHOT-STABLE FAIL changed={changed}/{total} frac={frac:.5f}")
    return 1


if __name__ == "__main__":
    sys.exit(main())
