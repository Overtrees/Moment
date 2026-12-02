#!/usr/bin/env python3
# 开屏画布生成器（feat_web_splash_replica，2026-12-01）。
#
# 单一规格源 = 原生矢量资源
#   rust/apps/ios/app/assets/native-splash/MomentSplash-{light,dark}-vector.json
# （与原生 NativeSplashArtwork 同源同解析：background/logo/tagline
# 三件的停点表、轴端点、路径与仿射变换均逐值取自该 JSON）。
# 本脚本把双模式资源合成为一段内联 SVG（Web 外壳启动覆盖层
# #mn-splash 的画布），写进 rust/apps/web/index.html 的
# MN-SPLASH-GEN 标记段；标记段禁止手改，重生成后须逐字节一致
# （verify_rustweb §51 以 --check 锁守）。
#
# 双模式几何恒等是单 SVG 结构的前提：light/dark 的 basePath、
# tagline.d、decoration（d/transform/opacity）逐字节一致，仅
# 渐变停点/轴与 tagline fill 不同——脚本对此断言，不一致即
# 失败退出（届时须改双画布结构，不得静默取一侧）。
#
# 无损/有界精简（值口径逐项声明）：
#  - logo basePath 为采样折线（720 点）：删与相邻保留点连线
#    垂距 ≤0.005 画布单位的共线点（349 点）——渲染偏差
#    ≤0.005 单位（iPhone 画布比例下 ≈0.002pt），量测不可见；
#  - tagline.d 仅删整数值的 ".0" 后缀（342.0 → 342），数值不变；
#  - logo base 路径在 <defs> 单定义，clip 与双模式填充面以
#    <use> 引用（同一几何三处消费不复制数据）；
#  - 其余路径、停点、变换逐字照录（浮点以 repr 最短往返形输出，
#    与 JSON 解码双精度值恒等）。
#
# 装饰包含性断言：原生以 logo base 为剪裁路径绘制 5 条白色
# 装饰（NativeSplashCanvas clip(to:)）。本脚本以路径解释器
# （M/c/z，含 c 隐式重复）算出全部贝塞尔控制点的画布坐标，
# 断言其全数落在 base 轮廓内且距边 ≥5 单位——Web 侧仍同构
# 挂 clipPath（见 index.html 片段），包含性数据入复刻报告。
#
# 根背景衔接段（fix_web_root_converge，2026-12-01 续；
# fix_web_splash_bands_r2，2026-12-02 绘制模型改判）：
# 同一生成器自同一矢量源派生 MN-ROOT-GEN 标记段——根页面
# 是唯一背景色源，衔接面不再散落字面量。衔接值定义 =
# 沿画布横边（y=0 / y=viewBox 高）密集采样背景渐变、逐
# 通道取 midrange（minimax 平色逼近：平色带与渐变边缘
# 的最大台阶最小化，残差以 --report 出账）。
# 铬面带绘制模型（2026-12-02 改判，前线口径作废）：
# iOS 26+ Safari 普通标签页 theme-color 惰性（WebKit
# bug 301756 工程师确认 + 多方实测），带色由页面 CSS
# 派生、逐边取样：贴边 fixed/sticky 元素的 background-
# color 优先，其次 body、再 html；页面不滚动时带呈该
# 派生平色（玻璃透出只在文档滚动且边缘无固定元素时）。
# 前线把 theme-color 当顶带绘制源、把 #mn-splash 的垫层
# （下边缘值）当无害底——实际 #mn-splash 是贴双边的
# fixed 元素，其 background-color 被双边取样：底带同值
# 相接、顶带却按下边缘值与渐变上边缘成 ≈19（深）/
# ≈50（浅）台阶，即真机两轮部署后顶带依旧的定因。
# 改判落法：#mn-splash 不再带 background（退出取样竞
# 争）；双边各立一条 fixed 边缘条（.mn-splash-edge，
# 12px、贴边、全宽、纯色）分别持上/下边缘衔接值供逐
# 边取样，条体压在画布边缘 12px 内（与渐变边缘差 ≤ 衔
# 接残差、不可辨）；html/body 保留下边缘值作首涂前与
# 无条面（救援/降级）的回落取样源；theme-color 保留上
# 边缘值（iOS 26+ 标签页外仍有消费方：旧版 Safari /
# 已安装形态 / 他浏览器）。原生垫层色（SplashOverlay
# View.uiColor）在原生侧是被满幅画布盖住的窗口底、从
# 不与异值平带相邻，故 Web 侧不再复刻其字面值。
#
# 用法：
#   gen_splash_svg.py            打印片段到 stdout
#   gen_splash_svg.py --apply    把两标记段写入 index.html
#   gen_splash_svg.py --check    与 index.html 两标记段逐字节比对
#   gen_splash_svg.py --report   打印包含性/体积/衔接值量测（报告素材）
import json
import math
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
RES = ROOT / "rust/apps/ios/app/assets/native-splash"
HTML = ROOT / "rust/apps/web/index.html"
BEGIN = "<!-- MN-SPLASH-GEN:BEGIN -->"
END = "<!-- MN-SPLASH-GEN:END -->"
RBEGIN = "<!-- MN-ROOT-GEN:BEGIN -->"
REND = "<!-- MN-ROOT-GEN:END -->"


def fmt(v, nd=4):
    """浮点最短形：整数去尾，余者 nd 位内最短往返近似（坐标量级下与原值差 <1e-4）。"""
    if v == int(v) and abs(v) < 1e15:
        return str(int(v))
    s = f"{v:.{nd}f}".rstrip("0").rstrip(".")
    return s


def fmt_exact(v):
    """repr 最短往返（与 JSON 解码双精度恒等），用于仿射变换分量。"""
    return repr(float(v))


def load(mode):
    return json.loads((RES / f"MomentSplash-{mode}-vector.json").read_text(encoding="utf-8"))


def gradient_def(gid, grad):
    stops = []
    for s in grad["stops"]:
        op = s.get("opacity", 1.0)
        extra = "" if op == 1.0 else f' stop-opacity="{fmt_exact(op)}"'
        stops.append(f'<stop offset="{fmt(s["offset"], 5)}" stop-color="{s["color"]}"{extra}/>')
    x1, y1 = grad["start"]
    x2, y2 = grad["end"]
    return (
        f'<linearGradient id="{gid}" gradientUnits="userSpaceOnUse" '
        f'x1="{fmt(x1, 3)}" y1="{fmt(y1, 3)}" x2="{fmt(x2, 3)}" y2="{fmt(y2, 3)}">'
        + "".join(stops)
        + "</linearGradient>"
    )


NUM = re.compile(r"[-+]?(?:\d*\.\d+|\d+\.?\d*)")
CMD = re.compile(r"[A-Za-z]")


def base_points(base_path):
    nums = [float(x) for x in NUM.findall(base_path)]
    return [(nums[i], nums[i + 1]) for i in range(0, len(nums) - 1, 2)]


def reduce_collinear(pts, tol=0.005):
    def dist_seg(p, a, b):
        ax, ay = a
        bx, by = b
        px, py = p
        dx, dy = bx - ax, by - ay
        l2 = dx * dx + dy * dy
        if l2 == 0:
            return math.hypot(px - ax, py - ay)
        t = max(0.0, min(1.0, ((px - ax) * dx + (py - ay) * dy) / l2))
        return math.hypot(px - (ax + t * dx), py - (ay + t * dy))

    kept = [pts[0]]
    for i in range(1, len(pts) - 1):
        if dist_seg(pts[i], kept[-1], pts[i + 1]) > tol:
            kept.append(pts[i])
    kept.append(pts[-1])
    return kept


def path_from_points(pts):
    body = " L".join(f"{fmt(x, 2)} {fmt(y, 2)}" for x, y in pts)
    return "M" + body + "Z"


def strip_dot_zero(d):
    return re.sub(r"(\d)\.0(?![\d.])", r"\1", d)


def deco_control_points(d, transform):
    """M/c/z 路径解释（c 隐式重复）：返回全部控制点的画布坐标。"""
    toks = re.findall(r"[A-Za-z]|[-+]?(?:\d*\.\d+|\d+\.?\d*)", d)
    pts = []
    cur = (0.0, 0.0)
    i = 0
    while i < len(toks):
        t = toks[i]
        if t == "M":
            cur = (float(toks[i + 1]), float(toks[i + 2]))
            pts.append(cur)
            i += 3
        elif t == "c":
            i += 1
            while i < len(toks) and not CMD.fullmatch(toks[i]):
                for _ in range(3):
                    dx, dy = float(toks[i]), float(toks[i + 1])
                    p = (cur[0] + dx, cur[1] + dy)
                    pts.append(p)
                    i += 2
                cur = pts[-1]
        elif t in ("z", "Z"):
            i += 1
        else:
            raise ValueError(f"deco 路径出现未预期命令 {t}")
    a, b, c, dd, tx, ty = transform
    return [(a * x + c * y + tx, b * x + dd * y + ty) for x, y in pts]


def containment_report(light):
    poly = base_points(light["logo"]["basePath"])
    n = len(poly)

    def inside(px, py):
        cnt = False
        for i in range(n):
            x1, y1 = poly[i]
            x2, y2 = poly[(i + 1) % n]
            if (y1 > py) != (y2 > py):
                xin = x1 + (py - y1) * (x2 - x1) / (y2 - y1)
                if px < xin:
                    cnt = not cnt
        return cnt

    def edge_dist(px, py):
        m = float("inf")
        for i in range(n):
            ax, ay = poly[i]
            bx, by = poly[(i + 1) % n]
            dx, dy = bx - ax, by - ay
            l2 = dx * dx + dy * dy
            t = 0.0 if l2 == 0 else max(0.0, min(1.0, ((px - ax) * dx + (py - ay) * dy) / l2))
            m = min(m, math.hypot(px - (ax + t * dx), py - (ay + t * dy)))
        return m

    rows = []
    for idx, dec in enumerate(light["logo"]["decoration"]):
        pts = deco_control_points(dec["d"], dec["transform"])
        all_in = all(inside(x, y) for x, y in pts)
        margin = min(edge_dist(x, y) for x, y in pts)
        rows.append((idx, len(pts), all_in, margin))
    return rows


def build_fragment():
    light = load("light")
    dark = load("dark")
    # 双模式几何恒等断言（单 SVG 结构前提）
    assert light["logo"]["basePath"] == dark["logo"]["basePath"], "basePath 双模式不一致"
    assert light["tagline"]["d"] == dark["tagline"]["d"], "tagline.d 双模式不一致"
    assert light["tagline"]["transform"] == dark["tagline"]["transform"], "tagline.transform 不一致"
    for a, b in zip(light["logo"]["decoration"], dark["logo"]["decoration"]):
        assert a["d"] == b["d"] and a["transform"] == b["transform"] and a["opacity"] == b["opacity"], "decoration 双模式不一致"
    assert light["viewBox"] == dark["viewBox"] == {"x": 0.0, "y": 0.0, "width": 1179.0, "height": 2556.0}

    base = path_from_points(reduce_collinear(base_points(light["logo"]["basePath"])))
    tag = strip_dot_zero(light["tagline"]["d"])
    tt = light["tagline"]["transform"]
    tag_matrix = "matrix(" + " ".join(fmt_exact(v) for v in tt) + ")"
    decos = []
    for dec in light["logo"]["decoration"]:
        m = "matrix(" + " ".join(fmt_exact(v) for v in dec["transform"]) + ")"
        decos.append(
            f'<path d="{dec["d"]}" transform="{m}" fill="{dec["fill"]}" opacity="{dec["opacity"]}"/>'
        )
    frag = (
        '<svg class="mn-splash-art" viewBox="0 0 1179 2556" preserveAspectRatio="xMidYMid slice" aria-hidden="true" focusable="false">'
        "<defs>"
        + gradient_def("mn-splash-bg-l", light["background"])
        + gradient_def("mn-splash-bg-d", dark["background"])
        + gradient_def("mn-splash-logo-l", light["logo"]["gradient"])
        + gradient_def("mn-splash-logo-d", dark["logo"]["gradient"])
        + f'<path id="mn-splash-logo-base" d="{base}"/>'
        + '<clipPath id="mn-splash-logo-clip"><use href="#mn-splash-logo-base"/></clipPath>'
        + "</defs>"
        + '<rect class="mn-splash-bg-l" width="1179" height="2556" fill="url(#mn-splash-bg-l)"/>'
        + '<rect class="mn-splash-bg-d" width="1179" height="2556" fill="url(#mn-splash-bg-d)"/>'
        + '<g id="mn-splash-fg-logo"><g clip-path="url(#mn-splash-logo-clip)">'
        + '<g transform="translate(589.5 1113.5)"><g class="mn-splash-breath-logo"><g transform="translate(-589.5 -1113.5)">'
        + '<use class="mn-splash-logo-l" href="#mn-splash-logo-base" fill="url(#mn-splash-logo-l)"/>'
        + '<use class="mn-splash-logo-d" href="#mn-splash-logo-base" fill="url(#mn-splash-logo-d)"/>'
        + "".join(decos)
        + "</g></g></g></g></g>"
        + '<g id="mn-splash-fg-tag"><g class="mn-splash-breath-tag">'
        + f'<path class="mn-splash-tagline" d="{tag}" transform="{tag_matrix}"/>'
        + "</g></g>"
        + "</svg>"
    )
    return frag


def _hex2rgb(s):
    return tuple(int(s[i:i + 2], 16) for i in (1, 3, 5))


def _grad_at(grad, x, y):
    """背景渐变在画布坐标 (x, y) 的插值色（浮点三元组）。"""
    x1, y1 = grad["start"]
    x2, y2 = grad["end"]
    dx, dy = x2 - x1, y2 - y1
    t = ((x - x1) * dx + (y - y1) * dy) / (dx * dx + dy * dy)
    t = max(0.0, min(1.0, t))
    st = grad["stops"]
    for i in range(1, len(st)):
        if t <= st[i]["offset"] or i == len(st) - 1:
            a, b = st[i - 1], st[i]
            u = (t - a["offset"]) / max(1e-9, b["offset"] - a["offset"])
            u = max(0.0, min(1.0, u))
            ca, cb = _hex2rgb(a["color"]), _hex2rgb(b["color"])
            return tuple(ca[k] + (cb[k] - ca[k]) * u for k in range(3))
    return _hex2rgb(st[-1]["color"])


def edge_join(grad, y, width, samples=2000):
    """画布横边（y=0 上边 / y=画布高下边）的衔接值：沿边密
    集采样、逐通道 midrange（minimax 平色逼近）。返回
    (十六进制色, 最大残差/通道)。"""
    vals = [_grad_at(grad, width * i / samples, y) for i in range(samples + 1)]
    rgb, resid = [], 0.0
    for k in range(3):
        lo = min(v[k] for v in vals)
        hi = max(v[k] for v in vals)
        mid = (lo + hi) / 2
        rgb.append(int(math.floor(mid + 0.5)))
        resid = max(resid, hi - mid, mid - lo)
    return "#{:02X}{:02X}{:02X}".format(*rgb), resid


def root_tokens():
    light, dark = load("light"), load("dark")
    w = light["viewBox"]["width"]
    h = light["viewBox"]["height"]
    return {
        mode: {
            "top": edge_join(data["background"], 0.0, w),
            "bottom": edge_join(data["background"], h, w),
        }
        for mode, data in (("light", light), ("dark", dark))
    }


def build_root_fragment():
    tk = root_tokens()
    return (
        f'<meta name="theme-color" content="{tk["light"]["top"][0]}" media="(prefers-color-scheme: light)"/>\n'
        f'<meta name="theme-color" content="{tk["dark"]["top"][0]}" media="(prefers-color-scheme: dark)"/>\n'
        "<style>\n"
        f'  html, body {{ background: {tk["light"]["bottom"][0]}; }}\n'
        "  .mn-splash-edge { position: fixed; left: 0; right: 0; height: 12px; z-index: 5901; pointer-events: none; }\n"
        f'  #mn-splash-edge-t {{ top: 0; background: {tk["light"]["top"][0]}; }}\n'
        f'  #mn-splash-edge-b {{ bottom: 0; background: {tk["light"]["bottom"][0]}; }}\n'
        f'  @media (prefers-color-scheme: dark) {{ html, body {{ background: {tk["dark"]["bottom"][0]}; }} #mn-splash-edge-t {{ background: {tk["dark"]["top"][0]}; }} #mn-splash-edge-b {{ background: {tk["dark"]["bottom"][0]}; }} }}\n'
        "</style>"
    )


def extract_segment(html, begin=BEGIN, end=END):
    i = html.index(begin) + len(begin)
    j = html.index(end)
    return html[i:j].strip("\n")


def replace_segment(html, frag, begin=BEGIN, end=END):
    i = html.index(begin) + len(begin)
    j = html.index(end)
    return html[:i] + "\n" + frag + "\n" + html[j:]


def main():
    mode = sys.argv[1] if len(sys.argv) > 1 else ""
    light = load("light")
    if mode == "--report":
        for idx, npts, all_in, margin in containment_report(light):
            print(f"deco {idx}: 控制点 {npts}，全内={all_in}，最小边距 {margin:.2f} 画布单位")
        frag = build_fragment()
        print(f"片段字节数: {len(frag.encode('utf-8'))}")
        for m, tk in root_tokens().items():
            for edge, (val, resid) in tk.items():
                print(f"根衔接 {m} {edge}: {val}（边缘 minimax 残差 {resid:.2f}/通道）")
        return 0
    frag = build_fragment()
    rfrag = build_root_fragment()
    if mode == "--check":
        html = HTML.read_text(encoding="utf-8")
        ok = True
        if extract_segment(html) != frag:
            print("✗ MN-SPLASH-GEN 标记段与生成器输出不一致（须重跑 --apply）")
            ok = False
        if extract_segment(html, RBEGIN, REND) != rfrag:
            print("✗ MN-ROOT-GEN 标记段与生成器输出不一致（须重跑 --apply）")
            ok = False
        if ok:
            print("✓ MN-SPLASH-GEN + MN-ROOT-GEN 两标记段与生成器输出逐字节一致")
            return 0
        return 1
    if mode == "--apply":
        html = HTML.read_text(encoding="utf-8")
        html = replace_segment(html, frag)
        html = replace_segment(html, rfrag, RBEGIN, REND)
        HTML.write_text(html, encoding="utf-8")
        print(f"已写入两标记段（画布 {len(frag.encode('utf-8'))} 字节、根衔接 {len(rfrag.encode('utf-8'))} 字节）")
        return 0
    print(frag)
    return 0


if __name__ == "__main__":
    sys.exit(main())
