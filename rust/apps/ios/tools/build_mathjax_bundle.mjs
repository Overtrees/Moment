// MathJax SVG 资产打包（refactor_math_jsc_svg §3.5）：
// mathjax-full 锁定版本经 esbuild 单文件 IIFE 打包为
// app 资产 assets/mathjax/mathjax-svg.js，产物连同
// VERSION（版本号 + sha256）入仓为真源资产；构建时
// build-app2.sh 只拷不打（iOS 构建链不引入 Node 依
// 赖）。生产配置与 §0.4/§3.0 验证配置逐项同值：
// mathjax-full 3.2.2 + TeX 输入定制包表 + SVG 输
// 出 fontCache=local + liteAdaptor 文档面；偏离任一
// 项须先以 tests/mathcorpus 语料复跑对照不劣化。
//
// 用法（依赖装在仓外 scratch，不入仓）：
//   mkdir -p /tmp/mjbuild && cd /tmp/mjbuild \
//     && npm init -y \
//     && npm i mathjax-full@3.2.2 esbuild@0.24.2
//   node rust/apps/ios/tools/build_mathjax_bundle.mjs
// 依赖目录可用 MJ_DEPS 环境变量改指（默认
// /tmp/mjbuild）。产物确定性：esbuild 同版本同输入
// 字节恒等，sha256 记 VERSION 对账（verify 资产锁）。
import { createRequire } from "node:module";
import { createHash } from "node:crypto";
import { writeFileSync, mkdirSync, readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";

const EXPECTED_VERSION = "3.2.2";
const here = dirname(fileURLToPath(import.meta.url));
const assetsDir = join(here, "..", "app", "assets", "mathjax");
const depsDir = process.env.MJ_DEPS || "/tmp/mjbuild";
const req = createRequire(join(depsDir, "package.json"));

const mjPkg = req("mathjax-full/package.json");
if (mjPkg.version !== EXPECTED_VERSION) {
  console.error(
    `mathjax-full version drift: want ${EXPECTED_VERSION}, got ${mjPkg.version}`);
  process.exit(1);
}
const esbuild = req("esbuild");

// JSC 引导胶水（产品 JS 面，与 MomentMathEngine 的
// 调用契约同源）：无 DOM（liteAdaptor）、无 node 全
// 局；convert 同步回 JSON 串 {svg,wEx,hEx,vaEx}；
// TeX 错误经 formatError 抛错（Swift 侧映射
// .failed reason=mjx），同时保留 data-mjx-error
// 后检（双检出，E4）。SVG 字节规范化：MJX-<n>-
// 计数前缀随文档实例递增、同 tex 两转字节不等
// ——剥计数后字节确定（语料探针实证），use/defs
// 引用同串内同步剥、解析不受影响。
const entry = `
import { mathjax } from "mathjax-full/js/mathjax.js";
import { TeX } from "mathjax-full/js/input/tex.js";
import { SVG } from "mathjax-full/js/output/svg.js";
import { liteAdaptor } from "mathjax-full/js/adaptors/liteAdaptor.js";
import { RegisterHTMLHandler } from "mathjax-full/js/handlers/html.js";
// 包体积线（2026-12-19）定制包表：逐包判别后保留
// 现行可渲且在原生栅格子集内的全部包；去除
// configmacros（无用户 TeX 面）；action 保留：
// 其宏现行抛错走失败面，去除会改走 noundefined
// 红色字面渲染、非一比一（判别实证）。显式导入配置
// 替代 AllPackages.js，连带去掉其 require 拖入但
// 从未激活的 physics/setoptions/colorv2 死重
// （三者宏现行走 noundefined 未定义路径，去除后
// 路径不变）。判别账与门禁见
// docs/reports/impl_ipa_size_slim_20261219.md。
import "mathjax-full/js/input/tex/base/BaseConfiguration.js";
import "mathjax-full/js/input/tex/action/ActionConfiguration.js";
import "mathjax-full/js/input/tex/ams/AmsConfiguration.js";
import "mathjax-full/js/input/tex/amscd/AmsCdConfiguration.js";
import "mathjax-full/js/input/tex/bbox/BboxConfiguration.js";
import "mathjax-full/js/input/tex/boldsymbol/BoldsymbolConfiguration.js";
import "mathjax-full/js/input/tex/braket/BraketConfiguration.js";
import "mathjax-full/js/input/tex/bussproofs/BussproofsConfiguration.js";
import "mathjax-full/js/input/tex/cancel/CancelConfiguration.js";
import "mathjax-full/js/input/tex/cases/CasesConfiguration.js";
import "mathjax-full/js/input/tex/centernot/CenternotConfiguration.js";
import "mathjax-full/js/input/tex/color/ColorConfiguration.js";
import "mathjax-full/js/input/tex/colortbl/ColortblConfiguration.js";
import "mathjax-full/js/input/tex/empheq/EmpheqConfiguration.js";
import "mathjax-full/js/input/tex/enclose/EncloseConfiguration.js";
import "mathjax-full/js/input/tex/extpfeil/ExtpfeilConfiguration.js";
import "mathjax-full/js/input/tex/gensymb/GensymbConfiguration.js";
import "mathjax-full/js/input/tex/html/HtmlConfiguration.js";
import "mathjax-full/js/input/tex/mathtools/MathtoolsConfiguration.js";
import "mathjax-full/js/input/tex/mhchem/MhchemConfiguration.js";
import "mathjax-full/js/input/tex/newcommand/NewcommandConfiguration.js";
import "mathjax-full/js/input/tex/noerrors/NoErrorsConfiguration.js";
import "mathjax-full/js/input/tex/noundefined/NoUndefinedConfiguration.js";
import "mathjax-full/js/input/tex/tagformat/TagFormatConfiguration.js";
import "mathjax-full/js/input/tex/textcomp/TextcompConfiguration.js";
import "mathjax-full/js/input/tex/textmacros/TextMacrosConfiguration.js";
import "mathjax-full/js/input/tex/upgreek/UpgreekConfiguration.js";
import "mathjax-full/js/input/tex/unicode/UnicodeConfiguration.js";
import "mathjax-full/js/input/tex/verb/VerbConfiguration.js";
const Packages = [
  'base', 'action', 'ams', 'amscd', 'bbox',
  'boldsymbol',
  'braket', 'bussproofs', 'cancel', 'cases',
  'centernot', 'color', 'colortbl', 'empheq',
  'enclose', 'extpfeil', 'gensymb', 'html',
  'mathtools', 'mhchem', 'newcommand', 'noerrors',
  'noundefined', 'tagformat', 'textcomp',
  'textmacros', 'upgreek', 'unicode', 'verb',
];

const adaptor = liteAdaptor();
RegisterHTMLHandler(adaptor);
const texJax = new TeX({
  packages: Packages,
  formatError: (jax, err) => { throw err; },
});
const svgJax = new SVG({ fontCache: "local" });
const doc = mathjax.document("", {
  InputJax: texJax, OutputJax: svgJax });

globalThis.__momentMathVersion = "${EXPECTED_VERSION}";
globalThis.momentMathConvert = function (tex, display, em, ex) {
  const node = doc.convert(String(tex), {
    display: !!display, em: em, ex: ex });
  const html = adaptor.outerHTML(node);
  const s0 = html.indexOf("<svg");
  const s1 = html.lastIndexOf("</svg>");
  if (s0 < 0 || s1 < 0) {
    throw new Error("momentMath: no svg in output");
  }
  const svg = html.slice(s0, s1 + 6).replace(/MJX-\\d+-/g, "MJX-");
  const tag = svg.slice(0, svg.indexOf(">") + 1);
  const attr = (n) => {
    const mm = tag.match(new RegExp(n + '="([^"]*)"'));
    return mm ? mm[1] : "";
  };
  const va = (attr("style").match(
    /vertical-align:\\s*([-\\d.]+)ex/) || [])[1];
  return JSON.stringify({
    svg: svg,
    wEx: parseFloat(attr("width")),
    hEx: parseFloat(attr("height")),
    vaEx: va === undefined ? null : parseFloat(va),
    mjxError: /data-mjx-error|mjx-merror/.test(svg),
  });
};
`;

const entryPath = join(depsDir, "moment_math_entry.mjs");
writeFileSync(entryPath, entry);
mkdirSync(assetsDir, { recursive: true });
const outPath = join(assetsDir, "mathjax-svg.js");
await esbuild.build({
  entryPoints: [entryPath],
  bundle: true,
  format: "iife",
  platform: "neutral",
  target: "es2019",
  minify: true,
  logLevel: "warning",
  outfile: outPath,
});
const bytes = readFileSync(outPath);
const sha = createHash("sha256").update(bytes).digest("hex");
writeFileSync(join(assetsDir, "VERSION"),
              `${EXPECTED_VERSION}\n${sha}\n`);
console.log(
  `mathjax-svg.js ${bytes.length} bytes sha256=${sha}`);
console.log(`VERSION written (mathjax-full ${mjPkg.version})`);
void pathToFileURL;
