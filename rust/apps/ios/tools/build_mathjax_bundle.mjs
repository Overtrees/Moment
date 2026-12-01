// MathJax SVG 资产打包（refactor_math_jsc_svg §3.5）：
// mathjax-full 锁定版本经 esbuild 单文件 IIFE 打包为
// app 资产 assets/mathjax/mathjax-svg.js，产物连同
// VERSION（版本号 + sha256）入仓为真源资产；构建时
// build-app2.sh 只拷不打（iOS 构建链不引入 Node 依
// 赖）。生产配置与 §0.4/§3.0 验证配置逐项同值：
// mathjax-full 3.2.2 + TeX 输入 AllPackages + SVG 输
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
import { AllPackages } from "mathjax-full/js/input/tex/AllPackages.js";

const adaptor = liteAdaptor();
RegisterHTMLHandler(adaptor);
const texJax = new TeX({
  packages: AllPackages,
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
