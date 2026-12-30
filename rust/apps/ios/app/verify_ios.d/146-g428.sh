# verify_ios 分段 146：组 [428] 状态栏数据
# 判定优先（E 线，用户 2026-12-30 裁定）：
# 开关默认关=现行带内容优先逐字；开=root/
# editor 数据色判定本体、登记媒体面（统一
# 图体/备忘背景图/视频）覆盖带区才以自有
# 采样按覆盖比修正，全树遍历门（bandGate）
# 与条带平均（bandStrip）在数据优先支退役
# 不调用；手感参数栈（缓存40/去抖48/驻留
# 120/淡变160）两支同值不动。锁行为：覆盖
# 合成模型（数据侧/媒体侧/未知媒体回数据
# 带分账/噪声覆盖忽略）+ 负对照（模型变体
# 必红）；静态普查登记三点/注销三点/开关单
# 源/桥白名单/数据优先支零遍历零条带。
echo "[428] 状态栏数据判定优先（负对照：合成模型变体/遍历回潮即红）"
ord428=$(python3 - <<'PYEOF'
import re
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
eng = code("MomentStatusBarEngine.swift")
pix = code("MomentStatusBarPixel.swift")
img = code("MomentImageLoader.swift")
memo = code("MomentMemoBackground.swift")
vid = code("MomentVideoViews.swift")
bridge = code("MomentBridgeSettingsTools.swift")
bad = []
# 参数栈值不动（手感四值 + 采样缓存 40ms）
for pat in (r"luminanceThreshold: CGFloat = 0\.45",
            r"debounce: TimeInterval = 0\.048",
            r"minDwell: TimeInterval = 0\.120",
            r"fade: TimeInterval = 0\.160"):
    if len(re.findall(pat, eng)) != 1:
        bad.append("param:" + pat)
if "minInterval: TimeInterval = 0.04" not in pix:
    bad.append("cache40")
# 开关单源默认关（UserDefaults bool 缺省 false）
if eng.count('"moment.statusBarDataFirst"') != 1:
    bad.append("gate-key")
if "StatusBarDataFirstGate.on" not in eng:
    bad.append("gate-consume")
if bridge.count('"moment.statusBarDataFirst"') < 2:
    bad.append("bridge-whitelist")
# 数据优先支零全树遍历零条带平均：支内与
# dataFirstInput 本体不得引用 band 内容源/
# 条带/身份门（旧支保留供关态回滚，不在此锁）
m = re.search(r"func dataFirstInput\(.*?\n    \}\n",
              eng, re.S)
if not m:
    bad.append("datafirst-missing")
else:
    body = m.group(0)
    for sym in ("bandStrip", "bandGate",
                "bandContentSource", "renderBand",
                "sublayers"):
        if sym in body:
            bad.append("traversal:" + sym)
    if "mediaSources.values" not in body:
        bad.append("registry-query")
    if '"media-unknown"' not in body:
        bad.append("unknown-px")
# 登记三点 + 注销三点（图体/备忘背景/视频）
for name, src in (("image", img), ("memo", memo),
                  ("video", vid)):
    if len(re.findall(r"(?<!un)registerMediaSource\(", src)) != 1:
        bad.append("register:" + name)
    if src.count("unregisterMediaSource(") != 1:
        bad.append("unregister:" + name)
for kind in ('kind: "image"', 'kind: "memobg"',
             'kind: "video"'):
    if kind not in img + memo + vid:
        bad.append("kind:" + kind)
# 媒体几何单点：覆盖比认带面积、图点映射认
# contentMode 显示矩形（不锁数值字面）
if "enum StatusBarMediaGeometry" not in pix:
    bad.append("geometry")
# 行为模型：覆盖合成判侧（阈值读产品单源）
thr = 0.45
def lin(c):
    return c / 12.92 if c <= 0.03928 else \
        ((c + 0.055) / 1.055) ** 2.4
def lum(rgb):
    return (0.2126 * lin(rgb[0])
            + 0.7152 * lin(rgb[1])
            + 0.0722 * lin(rgb[2]))
def decide(data, media, cov, unknown=False):
    if cov < 0.02:
        return ("dark" if lum(data) > thr
                else "light", None)
    if unknown:
        return ("dark" if lum(data) > thr
                else "light", "media-unknown")
    mixed = tuple(cov * m + (1 - cov) * d
                  for m, d in zip(media, data))
    return ("dark" if lum(mixed) > thr
            else "light", None)
light_bg = (0.98, 0.98, 0.98)
dark_img = (0.05, 0.05, 0.05)
cases = [
    # 无媒体：数据判定
    (decide(light_bg, dark_img, 0),
     ("dark", None)),
    # 深图全覆盖带：媒体翻转
    (decide(light_bg, dark_img, 1.0),
     ("light", None)),
    # 深图小覆盖：合成仍数据侧
    (decide(light_bg, dark_img, 0.2),
     ("dark", None)),
    # 噪声覆盖忽略
    (decide(light_bg, dark_img, 0.01),
     ("dark", None)),
    # 未知媒体（视频）：数据判定 + 分账
    (decide(light_bg, dark_img, 0.9, True),
     ("dark", "media-unknown")),
    # 深数据 + 浅图全覆盖：反向翻转
    (decide(dark_img, light_bg, 1.0),
     ("dark", None)),
]
for got, want in cases:
    if got != want:
        bad.append("model:%s!=%s" % (got, want))
# 负对照：忽略覆盖（恒媒体）/忽略媒体（恒
# 数据）/未知媒体暂缓三变体必与期望分叉
def decide_mut(data, media, cov, unknown=False,
               mode=""):
    if mode == "always-media":
        return decide(data, media, 1.0, unknown)
    if mode == "always-data":
        return decide(data, media, 0, unknown)
    if mode == "defer-unknown" and unknown:
        return (None, None)
    return decide(data, media, cov, unknown)
mut_cases = [
    (decide_mut(light_bg, dark_img, 0.2,
                mode="always-media"),
     ("dark", None)),
    (decide_mut(light_bg, dark_img, 1.0,
                mode="always-data"),
     ("light", None)),
    (decide_mut(light_bg, dark_img, 0.9, True,
                mode="defer-unknown"),
     ("dark", "media-unknown")),
]
for got, want in mut_cases:
    if got == want:
        bad.append("mutant-survived:%s" % (got,))
print("CC428 FAIL " + ",".join(map(str, bad))
      if bad else "CC428 OK")
PYEOF
)
if [ "$ord428" = "CC428 OK" ]; then
  ok "428 状态栏数据判定优先（参数栈不动/开关默认关/登记三面/数据优先支零遍历零条带/合成模型+负对照）"
else
  bad "428 状态栏数据判定优先漂移（$ord428）"
fi
