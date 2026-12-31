#!/usr/bin/env python3
"""扫描脚本共享产品令牌解析（硬编根治 A 路）。

判据须锁行为不锁硬编值：凡期望值源于产品令牌
（竖栏几何/铬面缩放/子页列 cap/双列门/T 色/多选
让位），启动时正则解析产品源码单源，解析失败抛
TokenParseError，调用方显式 FAIL，绝不回落硬编副本
（副本与产品漂移即假绿/假红，审计实证多处）。

MOMENT_SCAN_ROOT 环境变量可改仓根（负对照：指向空
目录须解析失败转红；生产调用不设）。
"""
import os
import re
from pathlib import Path

ROOT = Path(os.environ.get(
    "MOMENT_SCAN_ROOT",
    Path(__file__).resolve().parent.parent))
APP = ROOT / "rust" / "apps" / "ios" / "app"

# 已知设备窗宽 pt（截图倍率推断标尺，非产品令牌：
# 系统设备几何，新增设备在此登记）。
DEVICE_PT_WIDTHS = (402, 466, 669, 874, 951, 1032, 1376)


class TokenParseError(Exception):
    pass


def _read(name):
    p = APP / name
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        raise TokenParseError(f"{name} unreadable: {e}")


def _one(pattern, text, what, flags=0):
    m = re.search(pattern, text, flags)
    if not m:
        raise TokenParseError(f"{what} not found in product source")
    return m


def static_let(file, name):
    """static let <name>[: CGFloat] = <num> 单源值。"""
    m = _one(r"static let " + re.escape(name)
             + r"(?:\s*:\s*CGFloat)?\s*=\s*([0-9]+(?:\.[0-9]+)?)",
             _read(file), f"{file}:{name}")
    return float(m.group(1))


def duo_rail_tokens():
    return {
        "railTop": static_let("MomentDuoRail.swift", "railTop"),
        "railSpacing": static_let(
            "MomentDuoRail.swift", "railSpacing"),
        "railCenterFromTrailing": static_let(
            "MomentDuoRail.swift", "railCenterFromTrailing"),
        "landscapeRailTopPad": static_let(
            "MomentDuoRail.swift", "landscapeRailTopPad"),
    }


def _banded_var(file, var):
    """分档计算属性解析：var <name>: CGFloat { if ... return }
    返回 [(kind, threshold, value), ..., (None, None, fallback)]，
    kind 为 height< / width>=，按源码序求值（与产品同序）。"""
    text = _read(file)
    m = _one(r"var " + re.escape(var)
             + r": CGFloat \{(.*?)\n    \}",
             text, f"{file}:{var}", re.S)
    body = m.group(1)
    bands = []
    for bm in re.finditer(
            r"winSize\.(height|width)\s*(<|>=)\s*([0-9.]+)"
            r"[^}]*?return\s+([0-9.]+)", body, re.S):
        bands.append((bm.group(1) + bm.group(2),
                      float(bm.group(3)), float(bm.group(4))))
    tail = re.findall(r"return\s+([0-9.]+)", body)
    if not bands or not tail:
        raise TokenParseError(f"{file}:{var} band shape unrecognized")
    bands.append((None, None, float(tail[-1])))
    return bands


def _eval_bands(bands, width_pt, height_pt):
    for kind, thr, val in bands:
        if kind is None:
            return val
        if kind == "height<" and height_pt is not None \
                and 0 < height_pt < thr:
            return val
        if kind == "width>=" and width_pt >= thr:
            return val
    raise TokenParseError("banded token: no band matched")


def chrome_scale(width_pt, height_pt=None):
    return _eval_bands(
        _banded_var("MomentDuoRail.swift", "chromeScale"),
        width_pt, height_pt)


def chrome_top_pad(width_pt, height_pt=None):
    return _eval_bands(
        _banded_var("MomentDuoRail.swift", "chromeTopPad"),
        width_pt, height_pt)


def subpage_tier(width_pt):
    """SubpageTier.init 阈值解析（winWidth>=N -> .tier，else 档）。"""
    text = _read("MomentSubpageLayout.swift")
    m = _one(r"init\(winWidth: CGFloat\) \{(.*?)\n    \}",
             text, "SubpageTier.init", re.S)
    body = m.group(1)
    for tm in re.finditer(
            r"winWidth >= ([0-9.]+) \{\s*self = \.(\w+)", body):
        if width_pt >= float(tm.group(1)):
            return tm.group(2)
    em = _one(r"else \{\s*self = \.(\w+)", body,
              "SubpageTier.init else")
    return em.group(1)


def subpage_cap(column, tier):
    text = _read("MomentSubpageLayout.swift")
    m = _one(r"case \(\." + re.escape(column) + r", \."
             + re.escape(tier) + r"\): return ([0-9.]+)",
             text, f"SubpageColumn.cap({column},{tier})")
    return float(m.group(1))


def min_column_width():
    return static_let("MomentSubpageLayout.swift",
                      "minColumnWidth")


def header_button():
    """子页页头 inline 几何：钮径（MomentSettings ChromeView
    leadingButton frame N*chromeScale）与横距（inline 分支
    padding(.horizontal, N)）。"""
    text = _read("MomentSettings.swift")
    m = _one(r"width: ([0-9.]+) \* tier\.chromeScale",
             text, "ChromeView button diameter")
    diam = float(m.group(1))
    seg = _one(r"HStack \{\s*leadingButton(.*?)CompactTitle",
               text, "ChromeView inline branch", re.S)
    pm = _one(r"\.padding\(\.horizontal, ([0-9.]+)\)",
              seg.group(1), "ChromeView header horizontal pad")
    return diam, float(pm.group(1))


def _rgb(h):
    v = int(h, 16)
    return (v >> 16 & 255, v >> 8 & 255, v & 255)


def root_background_pairs():
    """ThemePalette.rootBackground 四档明暗对（源码序）。

    T.bg 已整替为委托 ThemePalette.rootBackground(
    effective)（themeLayout 令牌包），扫描器跟随委托
    解析全部档位，禁硬编回落。返回
    [((lr,lg,lb),(dr,dg,db)), ...]，末档为 default。"""
    tokens = _read("MomentTokens.swift")
    _one(r"static var bg: Color \{\s*let pair = "
         r"ThemePalette\.rootBackground\(",
         tokens, "T.bg delegation")
    text = _read("MomentThemeLayout.swift")
    m = _one(r"static func rootBackground\("
             r".*?switch tokens\.rootBackground \{(.*?)"
             r"\n        \}\n    \}",
             text, "ThemePalette.rootBackground", re.S)
    pairs = [(_rgb(a), _rgb(b)) for a, b in re.findall(
        r"return \(0x([0-9A-Fa-f]{6}),\s*"
        r"0x([0-9A-Fa-f]{6})\)", m.group(1))]
    if len(pairs) < 2:
        raise TokenParseError(
            "ThemePalette.rootBackground pairs unrecognized")
    return pairs


def t_color(name):
    """T.<name> 明暗双色：static var <name>: Color { dyn(0xL, 0xD) }
    返回 ((lr,lg,lb), (dr,dg,db))。bg 认委托的
    default 档（mistBlue），四档全集见
    root_background_pairs。"""
    if name == "bg":
        return root_background_pairs()[-1]
    text = _read("MomentTokens.swift")
    m = _one(r"static var " + re.escape(name)
             + r": Color \{\s*dyn\(0x([0-9A-Fa-f]{6}),"
             r"\s*0x([0-9A-Fa-f]{6})\)",
             text, f"T.{name}")
    return _rgb(m.group(1)), _rgb(m.group(2))


def multiselect_inset():
    """多选让位带宽：网格/列表两消费面
    .padding(.leading, store.active ? N : 0) 须同值。"""
    vals = {}
    for file in ("MomentHomeGridSwipe.swift",
                 "MomentHomeMultiSelect.swift"):
        m = _one(r"\.padding\(\.leading, store\.active"
                 r" \? ([0-9.]+) : 0\)",
                 _read(file), f"{file} multiselect inset")
        vals[file] = float(m.group(1))
    uniq = set(vals.values())
    if len(uniq) != 1:
        raise TokenParseError(
            f"multiselect inset disagrees across surfaces: {vals}")
    return uniq.pop()


def infer_scale(px_width, win_pt=None):
    """图宽/窗宽换算：给定窗宽直接除；否则按已知设备
    窗宽匹配整数倍率（@1/@2/@3），无匹配显式失败，
    不回落写死窗高/窗宽。返回 (scale, win_pt)。"""
    if win_pt:
        return px_width / float(win_pt), float(win_pt)
    best = None
    for pt in DEVICE_PT_WIDTHS:
        s = px_width / pt
        err = abs(s - round(s))
        if round(s) in (1, 2, 3) and err <= 0.02:
            if best is None or err < best[0]:
                best = (err, s, float(pt))
    if best is None:
        raise TokenParseError(
            f"cannot infer scale from px width {px_width} "
            f"(known pt widths {DEVICE_PT_WIDTHS}); "
            "pass --win-w")
    return best[1], best[2]


def tokens_line(**kv):
    return "TOKENS " + " ".join(
        f"{k}={v}" for k, v in kv.items())
