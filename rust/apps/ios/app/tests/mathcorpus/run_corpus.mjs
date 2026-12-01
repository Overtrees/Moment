// 公式语料复跑判定器（run_corpus.sh 调用）：
// 生产 bundle 在 vm 无头环境载入（模拟 JSC），
// 111 条 × 行内/块级两态逐条 convert，对账
// expected.json；兼判确定性（全量双转字节恒
// 等，MJX-N id 规范化后）与方言普查（元素/
// 路径命令/变换/fill 不出原生栅格子集）。
import fs from 'node:fs';
import vm from 'node:vm';
import { execFileSync } from 'node:child_process';

const [bundlePath, corpusPath, expectedPath,
  normtool] = process.argv.slice(2);
const corpus = JSON.parse(
  fs.readFileSync(corpusPath, 'utf8'));
const expected = JSON.parse(
  fs.readFileSync(expectedPath, 'utf8'));
if (corpus.length !== expected.length) {
  console.error('corpus/expected length mismatch');
  process.exit(1);
}

// 归一化（生产 Swift 实现经 normtool 批量跑）。
const normIn = corpus.map((it, i) =>
  `${i}\t${Buffer.from(it.tex, 'utf8')
    .toString('base64')}`).join('\n') + '\n';
const normOut = execFileSync(normtool, [], {
  input: normIn, encoding: 'utf8' });
const normalized = new Array(corpus.length);
for (const line of normOut.trim().split('\n')) {
  const [i, b64] = line.split('\t');
  normalized[Number(i)] = Buffer.from(b64,
    'base64').toString('utf8');
}
if (normalized.some((x) => x === undefined)) {
  console.error('normtool output incomplete');
  process.exit(1);
}

// 生产 bundle 载入（与引擎胶水同口径：
// 全局 momentMathConvert(tex, display, em,
// ex) 回 JSON 串 {svg,wEx,hEx,vaEx,mjxError}；
// em/ex 与生产调用同值 16/8）。
const ctx = { console, URL,
  setTimeout, clearTimeout };
vm.createContext(ctx);
vm.runInContext(
  fs.readFileSync(bundlePath, 'utf8'), ctx);
if (ctx.__momentMathVersion !== '3.2.2'
  || typeof ctx.momentMathConvert
    !== 'function') {
  console.error('bundle version mismatch');
  process.exit(1);
}
function convertRaw(tex, display) {
  const json = ctx.momentMathConvert(
    tex, display, 16, 8);
  return JSON.parse(json);
}

const SUBSET_ELEMENTS = new Set(['svg', 'g',
  'defs', 'path', 'use', 'rect', 'line', 'text']);
const SUBSET_CMDS = new Set(['M', 'L', 'H', 'V',
  'Q', 'T', 'Z', 'm', 'l', 'h', 'v', 'q', 't',
  'z']);
const SUBSET_TRANSFORMS = new Set(['matrix',
  'translate', 'scale', 'rotate']);

function census(svg) {
  const els = new Set(); const cmds = new Set();
  const trs = new Set(); const fills = new Set();
  let inkProxy = 0;
  for (const m of svg.matchAll(/<([a-zA-Z]+)/g))
    els.add(m[1]);
  for (const m of svg.matchAll(/<path [^>]*d="([^"]*)"/g)) {
    inkProxy += m[1].length;
    for (const c of m[1].matchAll(/[A-Za-z]/g))
      cmds.add(c[0]);
  }
  inkProxy += (svg.match(/<use /g) || []).length
    * 10;
  inkProxy += (svg.match(/<text[ >]/g) || [])
    .length * 10;
  inkProxy += (svg.match(/<rect /g) || []).length
    * 10;
  for (const m of svg.matchAll(/transform="([^"]*)"/g))
    for (const t of m[1]
      .matchAll(/([a-z]+)\(/g)) trs.add(t[1]);
  for (const m of svg.matchAll(/fill="([^"]*)"/g))
    fills.add(m[1]);
  for (const m of svg.matchAll(/stroke="([^"]*)"/g))
    fills.add(m[1]);
  return { els, cmds, trs, fills, inkProxy };
}

function fillOK(f) {
  return f === 'none' || f === 'currentColor'
    || f === 'red' || /^#[0-9A-Fa-f]{3,8}$/
      .test(f);
}

let failures = 0;
const fail = (msg) => {
  failures += 1;
  console.log('FAIL ' + msg);
};

const outcomes = [];
for (let pass = 0; pass < 2; pass += 1) {
  outcomes.push(corpus.map((it, i) => {
    const modes = {};
    for (const display of [false, true]) {
      try {
        const r = convertRaw(normalized[i],
          display);
        if (r.mjxError) {
          modes[display] = { out: 'fail',
            why: 'mjxError' };
        } else {
          modes[display] = { out: 'render',
            svg: r.svg, cen: census(r.svg) };
        }
      } catch (e) {
        modes[display] = { out: 'fail',
          why: 'threw: '
            + String(e && e.message || e)
              .slice(0, 60) };
      }
    }
    return modes;
  }));
}

// 确定性：两遍 SVG 逐字节恒等。
for (let i = 0; i < corpus.length; i += 1) {
  for (const display of [false, true]) {
    const a = outcomes[0][i][display];
    const b = outcomes[1][i][display];
    if (a.out !== b.out) {
      fail(`#${i + 1} determinism outcome `
        + `${display ? 'display' : 'inline'}`);
    } else if (a.out === 'render'
      && a.svg !== b.svg) {
      fail(`#${i + 1} determinism bytes `
        + `${display ? 'display' : 'inline'}`);
    }
  }
}

// 逐条对账 + 方言普查。
let sameRender = 0; let sameFail = 0;
let changed = 0;
for (let i = 0; i < corpus.length; i += 1) {
  const exp = expected[i];
  for (const display of [false, true]) {
    const r = outcomes[0][i][display];
    const mode = display ? 'display' : 'inline';
    if (r.out !== exp.mjx_new) {
      fail(`#${i + 1} ${mode} `
        + `${JSON.stringify(corpus[i].tex)
          .slice(0, 50)} want ${exp.mjx_new} `
        + `got ${r.out} (${r.why || ''})`);
      continue;
    }
    if (r.out === 'render') {
      if (r.cen.inkProxy <= 0)
        fail(`#${i + 1} ${mode} ink proxy 0`);
      for (const e of r.cen.els)
        if (!SUBSET_ELEMENTS.has(e))
          fail(`#${i + 1} ${mode} element ${e} `
            + 'outside subset');
      for (const c of r.cen.cmds)
        if (!SUBSET_CMDS.has(c))
          fail(`#${i + 1} ${mode} path cmd ${c} `
            + 'outside subset');
      for (const t of r.cen.trs)
        if (!SUBSET_TRANSFORMS.has(t))
          fail(`#${i + 1} ${mode} transform `
            + `${t} outside subset`);
      for (const f of r.cen.fills)
        if (!fillOK(f))
          fail(`#${i + 1} ${mode} fill ${f} `
            + 'outside subset');
    }
  }
  const inl = outcomes[0][i][false].out;
  if (exp.core === 'render'
    && inl === 'render' && !exp.note)
    sameRender += 1;
  else if (exp.core === 'fail'
    && inl === 'fail') sameFail += 1;
  else if (exp.note) changed += 1;
}

console.log(`corpus: ${corpus.length} items x2 `
  + `modes; same-render=${sameRender} `
  + `same-fail=${sameFail} changed=${changed} `
  + `failures=${failures}`);
if (sameRender !== 98 || sameFail !== 10
  || changed !== 3) {
  fail(`category tally want 98/10/3 got `
    + `${sameRender}/${sameFail}/${changed}`);
}
console.log(failures === 0
  ? 'CORPUS ALL PASS' : 'CORPUS FAILED');
process.exit(failures === 0 ? 0 : 1);
