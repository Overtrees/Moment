#!/usr/bin/env python3
"""图标渐变去色带（deband）：区间约束回收平滑场 + 蓝噪声抖动量化。

背景：background-dark 图层为纯垂直渐变（19→42 共 24 级、每带
约 43px），background-light 为斜向蓝渐变；8-bit 台阶在显示面
形成可见色带（波浪纹）。中值去噪去掉渲染器 ±1 噪声后色带更
显。根治法：先以区间约束多尺度平滑回收浮点平滑场 S（S 恒
在观测 obs±0.5 内，台阶带内回收斜坡、锐边与曲率保真），再
以蓝噪声阈值抖动量化回 8-bit——台阶轮廓被 ±1 细颗粒打散，
180 档显示面颗粒不可见、渐变平滑。抖动只在低斜率区全开
（斜率门羽化），锐边区保持原值。输出与观测逐像素差 ≤1。

消费方：deband_layers.py（图层源）、gen_legacy_icon.py
（legacy 母版中值去噪后）。账见
docs/reports/fix_icon_banding_20261219.md。
"""
import numpy as np

_TILE = None


def blue_noise_tile(n=128, seed=20261219):
    """Void-and-cluster 蓝噪声阈值瓦片，值域 [0,1)，确定性种子。"""
    rng = np.random.default_rng(seed)
    pts = np.zeros((n, n), bool)
    idx = rng.choice(n * n, size=n * n // 10, replace=False)
    pts.flat[idx] = True
    ax = np.arange(n)
    ax = np.minimum(ax, n - ax)
    yy, xx = np.meshgrid(ax, ax, indexing="ij")
    kern = np.exp(-(xx**2 + yy**2) / (2 * 1.5**2))
    K = np.fft.fft2(kern)

    def blur(p):
        return np.real(np.fft.ifft2(np.fft.fft2(p.astype(float)) * K))

    rank = np.zeros((n, n), int)
    p = pts.copy()
    r = int(p.sum())
    while r > 0:
        b = blur(p)
        b[~p] = -1
        i = int(np.argmax(b))
        p.flat[i] = False
        r -= 1
        rank.flat[i] = r
    p = pts.copy()
    r = int(p.sum())
    while r < n * n:
        b = blur(p)
        b[p] = 1e9
        i = int(np.argmin(b))
        p.flat[i] = True
        rank.flat[i] = r
        r += 1
    return (rank + 0.5) / (n * n)


def gaussian_f(img_f, sigma):
    """FFT 浮点高斯模糊（反射边界），不经 8-bit 量化。"""
    pad = int(sigma * 3) + 1
    x = np.pad(img_f, ((pad, pad), (pad, pad), (0, 0)), mode="reflect")
    h, w = x.shape[:2]
    fy = np.fft.fftfreq(h)[:, None]
    fx = np.fft.fftfreq(w)[None, :]
    g = np.exp(-2 * (np.pi * sigma) ** 2 * (fx**2 + fy**2))
    out = np.stack(
        [np.real(np.fft.ifft2(np.fft.fft2(x[..., c]) * g))
         for c in range(x.shape[2])], axis=2)
    return out[pad:-pad, pad:-pad]


def reconstruct_smooth(obs):
    """区间约束多尺度平滑：S 恒在 obs±0.5 内回收斜坡。"""
    S = obs.copy()
    for sigma, iters in ((16.0, 12), (8.0, 12), (4.0, 12), (2.0, 8)):
        for _ in range(iters):
            S = np.clip(gaussian_f(S, sigma), obs - 0.5, obs + 0.5)
    return S


def deband(img_rgb, slope_max=0.12, block=2, ref=None, ref_maxdiff=7,
           method="blue"):
    """去色带：回收平滑场后斜率门抖动量化。

    img_rgb: HxWx3 uint8。返回 uint8，与输入逐像素差 ≤1。
    method="blue"：蓝噪声阈值（block=2 为 2x2 同阈值颗粒，
    180 档显示面不可见）；method="bayer"：Bayer 4x4 有序
    阈值（周期图案压缩友好，垂直渐变面用）。ref 给定时输出
    钳至 ref±ref_maxdiff（母版对预渲染基线的 maxdiff 门由
    构造保证，钳位只触极少数噪声极值像素）。
    """
    obs = img_rgb.astype(float)
    S = reconstruct_smooth(obs)
    gx = np.abs(np.diff(S, axis=1)).max(axis=2)
    gy = np.abs(np.diff(S, axis=0)).max(axis=2)
    g = np.zeros(S.shape[:2])
    g[:, :-1] = np.maximum(g[:, :-1], gx)
    g[:-1, :] = np.maximum(g[:-1, :], gy)
    m = np.clip((2 * slope_max - g) / slope_max, 0, 1)
    m = np.clip(gaussian_f(m[..., None], 3.0)[..., 0], 0, 1)
    h, w = S.shape[:2]
    if method == "bayer":
        bayer = (np.array([[0, 8, 2, 10], [12, 4, 14, 6],
                           [3, 11, 1, 9], [15, 7, 13, 5]], float)
                 / 16 + 1 / 32)
        t = np.tile(bayer, (h // 4 + 1, w // 4 + 1))[:h, :w]
    else:
        global _TILE
        if _TILE is None:
            _TILE = blue_noise_tile()
        t = np.tile(_TILE, (h // 128 + 1, w // 128 + 1))[:h, :w]
        if block > 1:
            tb = t[::block, ::block]
            t = np.repeat(np.repeat(tb, block, axis=0), block, axis=1)[:h, :w]
    tt = 0.5 + (t - 0.5) * m
    out = np.clip(np.floor(S + tt[..., None]), 0, 255)
    if ref is not None:
        r = ref.astype(float)
        out = np.clip(out, r - ref_maxdiff, r + ref_maxdiff)
    return out.astype(np.uint8)


def banding_metrics(img_rgb, x0=40, x1=220, y0=0, y1=400, cols=(100, 900)):
    """色带量测（背景带 x0..x1、y0..y1）：

    step_bands/max_step_band：行亮度众数占比 ≥0.9 且众数值恒定
    的连续段（长 ≥6）中、两端邻段众数值不同的段数与最大段高
    （水平色带；整带平坦不计）。col_long_runs：背景列像素三元
    组长恒定段（≥6px）总数。flat3：3x3 全等像素占比（台阶带
    内部大面积平坦斑块占比，斜向色带亦敏感；平坦底色外观
    不适用）。
    """
    lum = img_rgb[y0:y1, x0:x1].astype(float).mean(axis=2).round().astype(int)
    modal = []
    for y in range(lum.shape[0]):
        vals, counts = np.unique(lum[y], return_counts=True)
        i = int(np.argmax(counts))
        share = counts[i] / lum.shape[1]
        modal.append(int(vals[i]) if share >= 0.9 else None)
    runs = []
    cur_val, cur_len = None, 0
    for v in modal:
        if v is not None and v == cur_val:
            cur_len += 1
        else:
            if cur_val is not None:
                runs.append((cur_val, cur_len))
            cur_val, cur_len = v, (1 if v is not None else 0)
    if cur_val is not None:
        runs.append((cur_val, cur_len))
    step = [ln for i, (v, ln) in enumerate(runs)
            if ln >= 6 and 0 < i < len(runs) - 1]
    long_runs = 0
    for c in cols:
        col = img_rgb[y0:y1, c]
        cur = 1
        for i in range(1, len(col)):
            if (col[i] == col[i - 1]).all():
                cur += 1
            else:
                if cur >= 6:
                    long_runs += 1
                cur = 1
        if cur >= 6:
            long_runs += 1
    patch = img_rgb[y0:y1, x0:x1].astype(int)
    center = patch[1:-1, 1:-1]
    eq = np.ones(center.shape[:2], bool)
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            eq &= (patch[1 + dy:patch.shape[0] - 1 + dy,
                         1 + dx:patch.shape[1] - 1 + dx] == center).all(axis=2)
    return {
        "step_bands": len(step),
        "max_step_band": max(step) if step else 0,
        "col_long_runs": long_runs,
        "flat3": round(float(eq.mean()), 4),
    }
