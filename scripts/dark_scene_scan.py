#!/usr/bin/env python3
"""深色三项像素扫描门（自验批 2026-12-17）。

判据（设备尺度坐标由景内几何靶发布，pt→px
按图宽/窗宽换算）：
- 恐龙：头像圆内近描边色像素覆盖率在预期带，
  且深色覆盖率 < 浅色覆盖率（线宽 12 vs 22）。
- 玻璃：标题胶囊内面与页底可分（中位亮度差
  ≥8 或边缘环对比 ≥6），副标题近 T.glassSubtitle
  深色（解析令牌）像素占比在位。
- 白图标：返回/更多钮内框亮像素占比在带内且
  最亮 5% 均值 >180；黑图标合成图负对照必红。
- 横屏形态（--landscape）：返回钮玻璃像素在
  顶栏左框、竖栏区（解析 railTop 起）无钮像素簇。
描边色认 T.iconMuted 深色解析值；geom win 缺失
显式 FAIL（不默认写死窗宽）。

用法：
  dark_scene_scan.py dark.png geom.txt [light.png]
  dark_scene_scan.py --landscape land.png geom.txt
  dark_scene_scan.py --selftest
退出码 0 全过，1 有红。
"""
import sys

try:
    from PIL import Image
except ImportError:
    print("FAIL pillow missing")
    sys.exit(1)

import scan_tokens as tok


def lum(px):
    return 0.2126 * px[0] + 0.7152 * px[1] + 0.0722 * px[2]


def dist(a, b):
    return sum((x - y) ** 2 for x, y in zip(a, b)) ** 0.5


def parse_geom(path):
    g = {}
    for line in open(path, encoding="utf-8", errors="ignore"):
        if line.startswith("geom "):
            for tok in line.split()[1:]:
                if "=" in tok:
                    k, v = tok.split("=", 1)
                    g[k] = v
        elif " win=" in line:
            # win 令牌在 form 行（景写 form=... win=WxH）：
            # scale 认窗宽，漏解析即 scale 错位、采样框落空
            for tok in line.split():
                if tok.startswith("win="):
                    g["win"] = tok.split("=", 1)[1]
    return g


def rect(s):
    xy, wh = s.split(",")[:2], s.split(",")[2:]
    x, y = int(xy[0]), int(xy[1])
    w, h = wh[0].split("x")
    return x, y, int(w), int(h)


def pt(s):
    x, y = s.split(",")
    return int(x), int(y)


def region_stats(img, box):
    px = img.load()
    vals = []
    for y in range(box[1], box[3]):
        for x in range(box[0], box[2]):
            vals.append(px[x, y][:3])
    return vals


def median(vals):
    s = sorted(vals)
    return s[len(s) // 2] if s else 0


def _win_w(g):
    if "win" not in g:
        print("FAIL geom-win-missing (no default window width)")
        return None
    return int(g["win"].split("x")[0])


def check_dark(dark_path, geom_path, light_path=None):
    img = Image.open(dark_path).convert("RGB")
    g = parse_geom(geom_path)
    win_w = _win_w(g)
    if win_w is None:
        return ["geom-win-missing"]
    try:
        stroke = tok.t_color("iconMuted")[1]
        sub = tok.t_color("glassSubtitle")[1]
    except tok.TokenParseError as e:
        print(f"FAIL token-parse {e}")
        return ["token-parse"]
    print(tok.tokens_line(strokeDark=stroke,
                          glassSubtitleDark=sub))
    scale = img.width / win_w
    fails = []

    def S(v):
        return int(round(v * scale))

    # 页底采样（左下角内缩区）
    bg_box = (S(8), img.height - S(60), S(60), img.height - S(8))
    bg_vals = region_stats(img, bg_box)
    bg_med = tuple(median([v[i] for v in bg_vals]) for i in range(3))
    exp_bg = tuple(int(x) for x in g["bg"].split(","))
    bg_ok = dist(bg_med, exp_bg) < 45
    print(f"{'PASS' if bg_ok else 'FAIL'} page-bg med={bg_med} exp={exp_bg}")
    if not bg_ok:
        fails.append("page-bg")

    # 恐龙覆盖率
    ax, ay, aw, ah = rect(g["avatar"])
    cx, cy, r = S(ax + aw / 2), S(ay + ah / 2), S(aw / 2)

    def coverage(im, cx, cy, r):
        px = im.load()
        hit = tot = 0
        for y in range(cy - r, cy + r):
            for x in range(cx - r, cx + r):
                if (x - cx) ** 2 + (y - cy) ** 2 <= r * r:
                    tot += 1
                    if dist(px[x, y][:3], stroke) < 45:
                        hit += 1
        return hit / tot if tot else 0

    cov = coverage(img, cx, cy, r)
    cov_ok = 0.015 <= cov <= 0.30
    print(f"{'PASS' if cov_ok else 'FAIL'} dino-coverage dark={cov:.3f}")
    if not cov_ok:
        fails.append("dino-coverage")
    if light_path:
        limg = Image.open(light_path).convert("RGB")
        lscale = limg.width / win_w
        lcov = coverage(limg, int((ax + aw / 2) * lscale),
                        int((ay + ah / 2) * lscale), int(aw / 2 * lscale))
        thin_ok = cov < lcov
        print(f"{'PASS' if thin_ok else 'FAIL'} dino-thinner dark={cov:.3f} light={lcov:.3f}")
        if not thin_ok:
            fails.append("dino-thinner")

    # 玻璃胶囊
    kx, ky, kw, kh = rect(g["capsule"])
    cap_box = (S(kx + 6), S(ky + 4), S(kx + kw - 6), S(ky + kh - 4))
    cap_vals = region_stats(img, cap_box)
    cap_lums = [lum(v) for v in cap_vals]
    cap_med = median(cap_lums)
    bg_lum = lum(bg_med)
    sep = abs(cap_med - bg_lum)
    # 边缘环对比：胶囊上边内/外各 3pt 带
    ring_in = region_stats(img, (S(kx + 10), S(ky + 1), S(kx + kw - 10), S(ky + 4)))
    ring_out = region_stats(img, (S(kx + 10), S(ky - 4), S(kx + kw - 10), S(ky - 1)))
    ring_diff = abs(median([lum(v) for v in ring_in]) - median([lum(v) for v in ring_out]))
    glass_ok = sep >= 8 or ring_diff >= 6
    print(f"{'PASS' if glass_ok else 'FAIL'} glass-separable sep={sep:.1f} ring={ring_diff:.1f}")
    if not glass_ok:
        fails.append("glass-separable")
    sub_hits = sum(1 for v in cap_vals if dist(v, sub) < 50)
    # 占比判据（旧 hits>=30 随倍率/胶囊尺寸漂移）：
    # 副标题字形像素须占胶囊内面 >0.03%（@3x 等价
    # 约 23px，与旧门同量级、倍率无关）。
    sub_frac = sub_hits / len(cap_vals) if cap_vals else 0
    sub_ok = sub_frac >= 0.0003
    print(f"{'PASS' if sub_ok else 'FAIL'} glass-subtitle-pixels "
          f"hits={sub_hits} frac={sub_frac:.5f}")
    if not sub_ok:
        fails.append("glass-subtitle")

    # 白图标
    for name in ("back", "more"):
        ix, iy = pt(g[name])
        box = (S(ix - 15), S(iy - 15), S(ix + 15), S(iy + 15))
        vals = region_stats(img, box)
        lums = sorted((lum(v) for v in vals), reverse=True)
        bright = sum(1 for v in lums if v > 170) / len(lums)
        top5 = sum(lums[: max(1, len(lums) // 20)]) / max(1, len(lums) // 20)
        ok = 0.02 <= bright <= 0.55 and top5 > 180
        print(f"{'PASS' if ok else 'FAIL'} icon-{name} bright={bright:.3f} top5={top5:.0f}")
        if not ok:
            fails.append(f"icon-{name}")
    return fails


def check_landscape(path, geom_path):
    img = Image.open(path).convert("RGB")
    g = parse_geom(geom_path)
    win_w = _win_w(g)
    if win_w is None:
        return ["geom-win-missing"]
    try:
        rail_top = tok.duo_rail_tokens()["railTop"]
    except tok.TokenParseError as e:
        print(f"FAIL token-parse {e}")
        return ["token-parse"]
    print(tok.tokens_line(railTop=rail_top))
    scale = img.width / win_w
    fails = []

    def S(v):
        return int(round(v * scale))

    # 页底参照：中部空白区
    bg_vals = region_stats(img, (S(300), S(200), S(360), S(260)))
    bg_med = tuple(median([v[i] for v in bg_vals]) for i in range(3))

    def non_bg_ratio(box):
        vals = region_stats(img, box)
        hit = sum(1 for v in vals if dist(v, bg_med) > 25)
        return hit / len(vals) if vals else 0

    # 返回钮认景内实测帧（geom back=，FrameMeasure
    # 通道）：帧须在顶栏左区（安全区内移后仍 <160，
    # 固定框 (16,7)-(62,53) 在横屏双侧安全区 62
    # 下整框落空、ratio 恒 0 假红）。判别认钮内
    # 墨像素（lum<120，chevron 笔画实测 0.060、
    # 空区对照 0.000）：玻璃面与页底色距 <25、
    # 非底占比实测仅 0.107，认玻璃面占比必假红。
    # 帧缺失记红不发估式几何。
    if "back" in g:
        bx, by, bw, bh = rect(g["back"])
        box = (S(bx + 4), S(by + 4),
               S(bx + bw - 4), S(by + bh - 4))
        vals = region_stats(img, box)
        back_ratio = (sum(1 for v in vals
                          if lum(v) < 120)
                      / len(vals) if vals else 0)
        back_ok = (bx < 160 and by < 80
                   and back_ratio > 0.02)
    else:
        back_ratio = 0
        back_ok = False
    print(f"{'PASS' if back_ok else 'FAIL'} landscape-back-topleft ratio={back_ratio:.3f}")
    if not back_ok:
        fails.append("landscape-back")
    # 竖栏区（右缘 60 宽、解析 railTop 起 92pt 高）
    # 不得有钮像素簇
    rail_ratio = non_bg_ratio((img.width - S(60), S(rail_top),
                               img.width - S(4),
                               S(rail_top + 92)))
    rail_ok = rail_ratio < 0.20
    print(f"{'PASS' if rail_ok else 'FAIL'} landscape-rail-empty ratio={rail_ratio:.3f}")
    if not rail_ok:
        fails.append("landscape-rail")
    return fails


def selftest():
    # 黑图标合成图：深色底 + 黑色图标 → icon 检查必红
    img = Image.new("RGB", (1206, 2622), (20, 20, 24))
    px = img.load()
    for y in range(200, 300):
        for x in range(80, 180):
            px[x, y] = (0, 0, 0)
    img.save("/tmp/dark-selftest.png")
    with open("/tmp/dark-selftest.txt", "w") as f:
        f.write("geom win=402x874 avatar=165,60,72x72 back=39,83 more=363,83 "
                "capsule=120,138,162x66 bg=20,20,24\n")
    fails = check_dark("/tmp/dark-selftest.png", "/tmp/dark-selftest.txt")
    ok = "icon-back" in fails
    print(f"{'PASS' if ok else 'FAIL'} selftest-black-icon-detected fails={fails}")
    # 负对照：geom win 缺失须显式红（旧默认 874 假绿面）
    with open("/tmp/dark-selftest-nowin.txt", "w") as f:
        f.write("geom back=16,7,46x46\n")
    land_fails = check_landscape(
        "/tmp/dark-selftest.png", "/tmp/dark-selftest-nowin.txt")
    ok2 = "geom-win-missing" in land_fails
    print(f"{'PASS' if ok2 else 'FAIL'} "
          f"selftest-win-missing-detected fails={land_fails}")
    return [] if ok and ok2 else ["selftest"]


if __name__ == "__main__":
    args = sys.argv[1:]
    if args and args[0] == "--selftest":
        sys.exit(1 if selftest() else 0)
    if args and args[0] == "--landscape":
        sys.exit(1 if check_landscape(args[1], args[2]) else 0)
    light = args[2] if len(args) > 2 else None
    sys.exit(1 if check_dark(args[0], args[1], light) else 0)
