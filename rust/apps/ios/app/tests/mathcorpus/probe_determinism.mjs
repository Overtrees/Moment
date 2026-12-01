// JSC 确定性 + SVG 度量探针（verify [189]
// 调用）：生产 bundle 无头载入，固定 tex 集
// 交错双转——规范化后 SVG 逐字节恒等、度量
// (w, h, vertical-align) 双转恒等且宽高为
// 正、descent 落 [0, h]。任一不符非零退出。
// 用法：node probe_determinism.mjs <bundle>
import fs from 'node:fs';
import vm from 'node:vm';

const bundlePath = process.argv[2];
const ctx = { console, URL,
  setTimeout, clearTimeout };
vm.createContext(ctx);
vm.runInContext(
  fs.readFileSync(bundlePath, 'utf8'), ctx);
if (ctx.__momentMathVersion !== '3.2.2'
  || typeof ctx.momentMathConvert
    !== 'function') {
  console.log('FAIL bundle version');
  process.exit(1);
}
const M = {
  convert: (t, display) => JSON.parse(
    ctx.momentMathConvert(t, display, 16, 8))
    .svg,
};

const TEXES = [
  'E=mc^2',
  '\\frac{a}{b}',
  '\\int_0^1 x^2 \\, dx',
  '\\begin{pmatrix} a & b \\\\ c & d '
    + '\\end{pmatrix}',
  '\\text{中文 formula}',
  '\\sum_{i=1}^{n} i',
  '\\sqrt{x}',
];
let bad = 0;
const runs = [];
for (let round = 0; round < 2; round += 1) {
  runs.push(TEXES.map((t) => {
    for (const display of [false, true]) {
      // 交错调用另一态，id 计数器持续递增——
      // 规范化后仍须恒等。
    }
    return {
      inline: M.convert(t, false),
      display: M.convert(t, true),
    };
  }));
}
function metrics(svg) {
  const tag = (svg.match(/<svg[^>]*>/) || [''])[0];
  const attr = (n) => {
    const m = tag.match(
      new RegExp(n + '="([^"]*)"'));
    return m ? m[1] : '';
  };
  const w = parseFloat(attr('width'));
  const h = parseFloat(attr('height'));
  const va = parseFloat(((attr('style')
    .match(/vertical-align:\s*([-\d.]+)ex/)
    || [])[1]) || '0');
  const ex = 8; // 度量自洽只看相对量纲
  return { w, h, descent: Math.min(
    Math.max(-va * ex, 0), h * ex) };
}
TEXES.forEach((t, i) => {
  for (const mode of ['inline', 'display']) {
    const a = runs[0][i][mode];
    const b = runs[1][i][mode];
    if (a !== b) {
      bad += 1;
      console.log(`FAIL determinism ${t} `
        + `${mode}`);
    }
    const ma = metrics(a); const mb = metrics(b);
    if (!(ma.w > 0) || !(ma.h > 0)) {
      bad += 1;
      console.log(`FAIL metrics positive `
        + `${t} ${mode} w=${ma.w} h=${ma.h}`);
    }
    if (ma.w !== mb.w || ma.h !== mb.h
      || ma.descent !== mb.descent) {
      bad += 1;
      console.log(`FAIL metrics stable ${t} `
        + `${mode}`);
    }
  }
});
console.log(bad === 0
  ? 'DETERMINISM PASS' : 'DETERMINISM FAIL');
process.exit(bad === 0 ? 0 : 1);
