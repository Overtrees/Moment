#!/usr/bin/env python3
# 开屏画布生成器（feat_web_splash_replica，2026-12-01）。
#
# 单一规格源 = 原生矢量资源
#   rust/apps/ios/app/assets/native-splash/MomentSplash-{light,dark}-vector.json
# （与原生 NativeSplashArtwork 同源同解析：background/logo/tagline
# 三件的停点表、轴端点、路径与仿射变换均逐值取自该 JSON）。
# 本脚本把双模式资源合成两段：内容层内联 SVG（logo/标语，
# Web 外壳启动覆盖层 #mn-splash 的画布——背景自
# fix_web_splash_fullbleed 起不在画布内、归根背景，见下
# 根背景段注）写进 rust/apps/web/index.html 的
# MN-SPLASH-GEN 标记段，根背景 CSS 渐变写进 MN-ROOT-GEN
# 标记段；标记段禁止手改，重生成后须逐字节一致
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
# 根背景段（fix_web_root_converge 2026-12-01 续；
# fix_web_splash_bands_r2 2026-12-02；fix_web_splash_
# fullbleed 2026-12-02 全面铺满改判）：同一生成器自同
# 一矢量源派生 MN-ROOT-GEN 标记段。模型 = 开屏是一个
# 普通页面：背景就是根背景——html 的 background 本身
# 即开屏渐变（与纯色根背景只是取值不同），经根背景传
# 播绘满整幅画布（含视口外带区与 overscroll）；开屏层
# （#mn-splash + 内联 SVG）只是骑在背景之上的内容层
# （logo/标语/呼吸动效），不再自带一幅与根并行的背景
# （SVG 的 bg 双 rect 与 bg 双渐变 def 已退役）。
# CSS 渐变派生 = 把 SVG 的 userSpaceOnUse 轴仿射重映
# 射到 CSS 渐变线（方向 = 轴向、停点位置按盒心投影与
# 线长比换算，见 css_gradient），--check 含数值验证：
# 在 1179×2556 参考盒网格上回代已发射的舍入值，与
# SVG 斜坡逐点比对、最大通道差 ≤1 才算同源。
# 衔接值（edge_join，沿横边 minimax）仍派生两处：
# theme-color 初值（iOS 26+ 标签页外仍有消费方：旧版
# Safari / 已安装形态 / 他浏览器）与 html 的
# background-color（渐变 image 之下的底：仅在 image
# 被撤下前不可见、作 tint 取色链若达 html 时的顶带保
# 底——取上边缘值）。body 不再带背景（单画者：根背景
# 只由 html 一处持有）。
# 根元素满高（height: 100%）是本段的结构件、非装饰：
# 根背景的定位盒取根元素盒——开屏期文档无 in-flow
# 内容（body 高 0）时根盒高塌为 0、渐变被压成只随 x
# 变的列场（Chromium/WebKit 双引擎实证、探针 S1/
# S11/S12b 首跑实测）；满高声明使定位盒恒 = 视口
# 盒、渐变按视口几何绘（普通全屏页面的标准根形）。
# 边缘条退役（r2 机制件）：iOS 26+ 带色是浏览器按 CSS
# 派生的纯色 tint（取色链 = 贴边 fixed 元素 background-
# color → body → html；命中元素透明时改像素采样并缓
# 存）——平色 tint 与渐变场之间必有台阶，条把台阶压到
# minimax 残差已是该机制上限，真机三轮实报仍见带；
# 根传播（image 本身绘入画布区）与像素采样（取渐变边
# 中点真值）是仅有的两条渐变真值路径，都要求边缘无
# 纯色件——条无实测缺口可守，整套退役（div/CSS/退出
# 条色过渡/卸载清理四处，grep 零残留由 verify §51 锁）。
# 应用期交接：apply_root_bg 落地同拍 claim() 给 html
# 置 data-mn-chrome="app"，根生成段内的状态规则同拍
# 撤下 background-image、根色由应用内联/base.css 接
# 管——背景的「换值」与普通页面换根色同一种动作，
# 不再有外壳补写者。未 claim 的降级路径仍由管理器
# finishChrome 以根令牌字面量兜底（内联 background
# 简写同拍覆盖 image）。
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
        + gradient_def("mn-splash-logo-l", light["logo"]["gradient"])
        + gradient_def("mn-splash-logo-d", dark["logo"]["gradient"])
        + f'<path id="mn-splash-logo-base" d="{base}"/>'
        + '<clipPath id="mn-splash-logo-clip"><use href="#mn-splash-logo-base"/></clipPath>'
        + "</defs>"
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


def css_gradient(grad, w, h):
    """把 userSpaceOnUse 轴渐变仿射重映射为 CSS linear-gradient。

    CSS 渐变线过盒心、方向向量 d = (sinθ, −cosθ)（y 向下）。
    令 d = SVG 轴向 u，则 θ = atan2(ux, −uy)；点 X 的两斜坡
    参数：t(X) = ((X−P1)·u)/D、s(X) = ((X−C)·u)/L + 0.5
    （D = SVG 轴长、L = CSS 线长 |W·ux| + |H·uy|、C = 盒
    心），故 s = 0.5 + (t − tC)·(D/L)，tC 为盒心在轴上的
    投影参数。停点位置可落 0–100% 外（CSS 允许、端点外
    按端点色 pad，与 SVG spreadMethod 缺省一致）。
    返回 (角度字符串, [(位置%字符串, 色)])——字符串即发
    射形态，数值验证回代同一批舍入值。"""
    x1, y1 = grad["start"]
    x2, y2 = grad["end"]
    dx, dy = x2 - x1, y2 - y1
    D = math.hypot(dx, dy)
    ux, uy = dx / D, dy / D
    theta = math.degrees(math.atan2(ux, -uy))
    L = abs(w * ux) + abs(h * uy)
    tC = ((w / 2 - x1) * ux + (h / 2 - y1) * uy) / D
    stops = []
    for s in grad["stops"]:
        pos = 50.0 + (s["offset"] - tC) * (D / L) * 100.0
        stops.append((f"{pos:.3f}", s["color"]))
    return f"{theta:.4f}", stops


def _css_ramp_at(angle_s, stops, w, h, x, y):
    """按浏览器语义回代 CSS 渐变（已发射的舍入角度/位置）
    在盒内 (x, y) 的插值色（浮点三元组）。"""
    th = math.radians(float(angle_s))
    dx, dy = math.sin(th), -math.cos(th)
    L = abs(w * math.sin(th)) + abs(h * math.cos(th))
    s = ((x - w / 2) * dx + (y - h / 2) * dy) / L + 0.5
    pts = [(float(p) / 100.0, _hex2rgb(c)) for p, c in stops]
    if s <= pts[0][0]:
        return tuple(float(v) for v in pts[0][1])
    for i in range(1, len(pts)):
        if s <= pts[i][0] or i == len(pts) - 1:
            a, b = pts[i - 1], pts[i]
            u = (s - a[0]) / max(1e-12, b[0] - a[0])
            u = max(0.0, min(1.0, u))
            return tuple(a[1][k] + (b[1][k] - a[1][k]) * u for k in range(3))
    return tuple(float(v) for v in pts[-1][1])


def root_gradient_max_delta(nx=41, ny=81):
    """双模式根 CSS 渐变 vs SVG 斜坡的网格最大通道差
    （1179×2556 参考盒、含四边与四角）。"""
    worst = 0.0
    for mode in ("light", "dark"):
        data = load(mode)
        w = data["viewBox"]["width"]
        h = data["viewBox"]["height"]
        angle, stops = css_gradient(data["background"], w, h)
        for i in range(nx):
            for j in range(ny):
                x = w * i / (nx - 1)
                y = h * j / (ny - 1)
                a = _grad_at(data["background"], x, y)
                b = _css_ramp_at(angle, stops, w, h, x, y)
                worst = max(worst, *(abs(a[k] - b[k]) for k in range(3)))
    return worst


def build_root_fragment():
    tk = root_tokens()
    light, dark = load("light"), load("dark")
    w = light["viewBox"]["width"]
    h = light["viewBox"]["height"]

    def grad_css(data):
        angle, stops = css_gradient(data["background"], w, h)
        body = ", ".join(f"{c} {p}%" for p, c in stops)
        return f"linear-gradient({angle}deg, {body})"

    return (
        f'<meta name="theme-color" content="{tk["light"]["top"][0]}" media="(prefers-color-scheme: light)"/>\n'
        f'<meta name="theme-color" content="{tk["dark"]["top"][0]}" media="(prefers-color-scheme: dark)"/>\n'
        "<style>\n"
        f'  html {{ height: 100%; background-color: {tk["light"]["top"][0]}; background-image: {grad_css(light)}; }}\n'
        '  html[data-mn-chrome="app"] { background-image: none; }\n'
        f'  @media (prefers-color-scheme: dark) {{ html {{ background-color: {tk["dark"]["top"][0]}; background-image: {grad_css(dark)}; }} }}\n'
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
        print(f"根 CSS 渐变 vs SVG 斜坡网格最大通道差: {root_gradient_max_delta():.4f}（41×81、双模式）")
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
        delta = root_gradient_max_delta()
        if delta > 1.0:
            print(f"✗ 根 CSS 渐变与 SVG 斜坡数值分叉（网格最大通道差 {delta:.3f} > 1）")
            ok = False
        if ok:
            print(f"✓ MN-SPLASH-GEN + MN-ROOT-GEN 两标记段与生成器输出逐字节一致；根 CSS 渐变数值验证 Δ={delta:.4f} ≤ 1")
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
