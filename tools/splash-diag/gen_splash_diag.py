#!/usr/bin/env python3
"""生成开屏根背景诊断页 splash-diag.html（独立测试页、不进生产开屏链）。

用途（fix_web_splash_chrome_zones 取证）：同一页内切换三个根背景
变体，屏显变体名与关键量测（innerHeight / visualViewport /
body 盒高 / fixed 层高 / html·body 计算背景），用户在真机 Safari
逐变体各截一张，一轮定「哪种根形态能把场送进上下 chrome 区」。

变体（根配置逐项对生产形态）：
  A = html 无 background 指定 + body 渐变（996 背板根段形态：
      body background-color 上端点 + background-image 端点渐变，
      html 只 height:100%）——传播门开、body 为唯一根背景源。
  B = 现行生产（ada502f846）：html/body 背景清零
      （transparent/none，apply_root_splash 内联清零的计算等值）
      + 场与 fg 同在 fixed SVG 单件。
  C = 根配置同 A（body 渐变）+ fixed SVG 只承载 fg（场矩形隐藏）。

SVG 单件自 rust/apps/web/src/splash.rs 的 SPLASH_SVG_HTML 常量
逐字节提取（与生产同源同值，不另存第二份）。场色码同常量
SPLASH_GRADIENT_LIGHT/DARK 端点（浅 #1462C4→#3898F8 / 深
#131315→#29292B），本脚本读常量校验后才生成。

用法：python3 gen_splash_diag.py [输出路径]
"""
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
SPLASH_RS = HERE.parents[1] / "rust/apps/web/src/splash.rs"


def extract_const(src: str, name: str) -> str:
    m = re.search(
        r"pub const " + name + r': &str = r####"(.*?)"####;', src, re.S
    )
    if not m:
        raise SystemExit(f"✗ 未在 splash.rs 找到常量 {name}")
    return m.group(1)


def extract_plain_const(src: str, name: str) -> str:
    m = re.search(r"pub const " + name + r': &str = "([^"]*)";', src)
    if not m:
        raise SystemExit(f"✗ 未在 splash.rs 找到常量 {name}")
    return m.group(1)


TEMPLATE = r"""<!DOCTYPE html>
<html lang="zh-CN" class="vA">
<head>
<meta charset="utf-8"/>
<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no, viewport-fit=cover"/>
<title>开屏根背景诊断</title>
<style>
  /* 结构件（与生产根段同值）：html 只 height:100%。
     本页任何规则都不给 html 写 background——变体 B 的清零
     以 html.vB 规则单独给出（计算等值），A/C 下 html 背景
     保持未指定（传播门前提）。 */
  html { height: 100%; }
  body { margin: 0; font-family: -apple-system, "PingFang SC", sans-serif; }

  /* 变体 A / C：body 持渐变（996 背板根段逐值：底色 =
     渐变上端点、image = 端点渐变串）。 */
  html.vA body, html.vC body { background-color: #3898F8; background-image: linear-gradient(-14.2262deg, #1462C4, #3898F8); }
  @media (prefers-color-scheme: dark) {
    html.vA body, html.vC body { background-color: #29292B; background-image: linear-gradient(-14.1050deg, #131315, #29292B); }
  }

  /* 变体 B：根零背景层（现行 apply_root_splash 内联
     background-image:none + background-color:transparent
     的计算等值）。 */
  html.vB { background-color: transparent; background-image: none; }
  html.vB body { background-color: transparent; background-image: none; }

  /* fixed 单件层（B 全件 / C 只 fg；几何与 styles/splash.css
     #mn-splash 同值：fixed inset:0、art 满铺）。 */
  #fix { position: fixed; inset: 0; overflow: hidden; display: none; }
  html.vB #fix, html.vC #fix { display: block; }
  #fix .mn-splash-art { position: absolute; display: block; inset: 0; width: 100%; height: 100%; }
  #fix .mn-splash-field-d { display: none; }
  #fix .mn-splash-logo-d { display: none; }
  #fix .mn-splash-tagline { fill: #FFFFFF; }
  @media (prefers-color-scheme: dark) {
    #fix .mn-splash-field-l { display: none; }
    #fix .mn-splash-field-d { display: block; }
    #fix .mn-splash-logo-l { display: none; }
    #fix .mn-splash-logo-d { display: block; }
    #fix .mn-splash-tagline { fill: #F5F5F7; }
  }
  /* 变体 C：场矩形退场、只留 fg（须压过上方深色规则，
     故置于其后且选择器更具体）。 */
  html.vC #fix .mn-splash-field-l, html.vC #fix .mn-splash-field-d { display: none; }

  /* 读数面板：居中偏上、避开上下 chrome 区，截图内可读。 */
  #panel { position: fixed; left: 50%; top: 33%; transform: translate(-50%, -50%); width: min(88vw, 440px); z-index: 9999;
           background: rgba(10, 18, 30, 0.85); color: #fff; border-radius: 16px; padding: 14px 16px 12px;
           -webkit-backdrop-filter: blur(6px); backdrop-filter: blur(6px); box-sizing: border-box; }
  #vname { font-size: 17px; font-weight: 700; margin: 0 0 2px; }
  #vdesc { font-size: 12px; opacity: 0.75; margin: 0 0 10px; line-height: 1.45; }
  #btns { display: flex; gap: 8px; margin: 0 0 10px; }
  #btns button { flex: 1; font-size: 16px; font-weight: 700; padding: 10px 0; border-radius: 10px; border: 1px solid rgba(255,255,255,0.35);
                 background: rgba(255,255,255,0.10); color: #fff; -webkit-tap-highlight-color: transparent; }
  #btns button.on { background: #fff; color: #0a1220; }
  #nums { font-family: ui-monospace, Menlo, monospace; font-size: 12px; line-height: 1.55; white-space: pre-wrap; word-break: break-all; margin: 0; }
  #hint { font-size: 12px; opacity: 0.75; margin: 10px 0 0; line-height: 1.45; }
</style>
</head>
<body>
<div id="fix" aria-hidden="true">%%SVG%%</div>
<div id="panel">
  <p id="vname"></p>
  <p id="vdesc"></p>
  <div id="btns">
    <button type="button" data-v="vA">A</button>
    <button type="button" data-v="vB">B</button>
    <button type="button" data-v="vC">C</button>
  </div>
  <pre id="nums"></pre>
  <p id="hint">逐个点 A / B / C，每个变体截一张全屏图。看点：上下两端（状态栏区与底栏区）是否与屏内同为渐变、无实心栏。</p>
</div>
<script>
  var VARIANTS = {
    vA: ["变体 A · body 渐变传播", "html 无 background 指定；body 持渐变（底色 #3898F8 + 端点渐变），无 fixed 层。996 背板形态。"],
    vB: ["变体 B · SVG fixed 单件（现行生产）", "html/body 背景清零（transparent / none）；场与 logo/标语同在 fixed SVG 一件。ada502f846 形态。"],
    vC: ["变体 C · body 渐变 + SVG 只 fg", "根配置同 A（body 持渐变）；fixed SVG 只承载 logo/标语，场矩形隐藏。"]
  };
  function fmtBg(cs) {
    var img = cs.backgroundImage;
    var kind = img === "none" ? "none" : (img.indexOf("gradient") >= 0 ? "gradient" : "image");
    return cs.backgroundColor + " / " + kind;
  }
  function measure() {
    var de = document.documentElement, bd = document.body;
    var fix = document.getElementById("fix");
    var vv = window.visualViewport;
    var fixVisible = fix && getComputedStyle(fix).display !== "none";
    var lines = [
      "innerHeight      = " + window.innerHeight,
      "visualViewport.h = " + (vv ? vv.height : "n/a"),
      "vv.offsetTop     = " + (vv ? vv.offsetTop : "n/a"),
      "docEl.clientH    = " + de.clientHeight,
      "screen           = " + screen.width + "x" + screen.height,
      "devicePixelRatio = " + window.devicePixelRatio,
      "body rect H      = " + (bd ? bd.getBoundingClientRect().height.toFixed(1) : "n/a"),
      "fixed layer H    = " + (fixVisible ? fix.getBoundingClientRect().height.toFixed(1) : "-"),
      "html bg          = " + fmtBg(getComputedStyle(de)),
      "body bg          = " + (bd ? fmtBg(getComputedStyle(bd)) : "n/a")
    ];
    document.getElementById("nums").textContent = lines.join("\n");
  }
  function setVariant(v) {
    document.documentElement.className = v;
    document.getElementById("vname").textContent = VARIANTS[v][0];
    document.getElementById("vdesc").textContent = VARIANTS[v][1];
    var btns = document.querySelectorAll("#btns button");
    for (var i = 0; i < btns.length; i++) {
      btns[i].className = btns[i].getAttribute("data-v") === v ? "on" : "";
    }
    requestAnimationFrame(function () { requestAnimationFrame(measure); });
    setTimeout(measure, 350);
  }
  var btns = document.querySelectorAll("#btns button");
  for (var i = 0; i < btns.length; i++) {
    btns[i].addEventListener("click", function () { setVariant(this.getAttribute("data-v")); });
  }
  window.addEventListener("resize", measure);
  window.addEventListener("scroll", measure, { passive: true });
  window.addEventListener("orientationchange", function () { setTimeout(measure, 300); });
  if (window.visualViewport) {
    window.visualViewport.addEventListener("resize", measure);
    window.visualViewport.addEventListener("scroll", measure);
  }
  setVariant("vA");
  setInterval(measure, 500);
</script>
</body>
</html>
"""


def main() -> None:
    src = SPLASH_RS.read_text()
    svg = extract_const(src, "SPLASH_SVG_HTML")
    grad_light = extract_plain_const(src, "SPLASH_GRADIENT_LIGHT")
    grad_dark = extract_plain_const(src, "SPLASH_GRADIENT_DARK")
    # 色码单源对账：模板内 A/C 渐变串须与常量逐字同。
    for grad in (grad_light, grad_dark):
        if grad not in TEMPLATE:
            raise SystemExit(f"✗ 模板渐变串与 splash.rs 常量不一致：{grad}")
    # SVG 场 stops 须含端点色码。
    for code in ("#1462C4", "#3898F8", "#131315", "#29292B"):
        if code not in svg:
            raise SystemExit(f"✗ SVG 场 stops 缺端点色码 {code}")
    out = TEMPLATE.replace("%%SVG%%", svg)
    dest = Path(sys.argv[1]) if len(sys.argv) > 1 else HERE / "splash-diag.html"
    dest.write_text(out)
    print(f"✓ 已生成 {dest}（{len(out)} B；SVG {len(svg)} B 自 splash.rs 逐字节提取）")


if __name__ == "__main__":
    main()
