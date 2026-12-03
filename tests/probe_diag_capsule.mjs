// 专用探针：诊断页历史归档胶囊横向留白量测
// （fix_diag_archive_capsule）。种 4 份归档（冻结时刻
// 的数字构成各异：宽数字 08:00 / 窄数字 11:36 /
// 全窄 11:11 / 混合 20:58），进诊断页逐枚量：
//  胶囊 rect、文字 Range rect、computed padding、
//  容器宽。L = 文字左缘 − 胶囊左缘、R = 胶囊右缘
//  − 文字右缘；hug 判定 = 胶囊宽 ≈ 文字宽 + L + R。
// 用法：node probe_diag_capsule.mjs [base] [--assert]
//  --assert：每枚 |L−R| ≤ 0.5px 不过判红退出。
import { chromium } from 'playwright-core';
const args = process.argv.slice(2);
const assertMode = args.includes('--assert');
const base = args.find((a) => a.startsWith('http')) || 'http://localhost:8097/';
const exe = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const L = (...a) => console.log(...a);

const pad = (n) => String(n).padStart(2, '0');
const stampStr = (ms) => { const d = new Date(ms); return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())} ${pad(d.getHours())}:${pad(d.getMinutes())}`; };
const atLocal = (daysAgo, h, m) => { const d = new Date(); d.setDate(d.getDate() - daysAgo); d.setHours(h, m, 0, 0); return d.getTime(); };
const seeds = [
  { at: atLocal(1, 8, 0), day: 'd1', lines: ['[08:00:00] APP capsule probe a'] },
  { at: atLocal(2, 11, 36), day: 'd2', lines: ['[11:36:00] APP capsule probe b'] },
  { at: atLocal(3, 11, 11), day: 'd3', lines: ['[11:11:00] APP capsule probe c'] },
  { at: atLocal(4, 20, 58), day: 'd4', lines: ['[20:58:00] APP capsule probe d'] },
];

const ctx = await browser.newContext({ viewport: { width: 393, height: 852 } });
await ctx.addInitScript((archs) => {
  if (sessionStorage.getItem('__capSeeded')) return;
  sessionStorage.setItem('__capSeeded', '1');
  localStorage.setItem('moment_diag_archives_v1', JSON.stringify(archs));
}, seeds);
const page = await ctx.newPage();
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 30000 });
await page.waitForTimeout(800);
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.waitForTimeout(900);
await page.locator('.set-row', { hasText: '高级' }).first().click();
await page.waitForTimeout(600);
await page.locator('.set-row', { hasText: '诊断日志' }).first().click();
await page.waitForSelector('.diag-page', { timeout: 15000 });
await page.waitForTimeout(600);

const data = await page.evaluate(() => {
  const wrap = document.querySelector('.diag-archives');
  const wrapR = wrap ? wrap.getBoundingClientRect() : null;
  const caps = [...document.querySelectorAll('.diag-capsule')].map((el) => {
    const r = el.getBoundingClientRect();
    const node = [...el.childNodes].find((n) => n.nodeType === 3);
    const range = document.createRange();
    range.selectNodeContents(node);
    const tr = range.getBoundingClientRect();
    const cs = getComputedStyle(el);
    return {
      text: el.innerText.trim(),
      capL: r.left, capR: r.right, capW: r.width, capH: r.height, capTop: r.top,
      txtL: tr.left, txtR: tr.right, txtW: tr.width,
      padL: parseFloat(cs.paddingLeft), padR: parseFloat(cs.paddingRight),
      padT: parseFloat(cs.paddingTop), padB: parseFloat(cs.paddingBottom),
      fontSize: cs.fontSize, lineHeight: cs.lineHeight,
      flexGrow: cs.flexGrow, flexShrink: cs.flexShrink, flexBasis: cs.flexBasis,
    };
  });
  return { wrapW: wrapR ? wrapR.width : null, caps };
});

let fails = 0;
L(`container .diag-archives width = ${data.wrapW}`);
for (const c of data.caps) {
  const Lm = c.txtL - c.capL;
  const Rm = c.capR - c.txtR;
  const diff = Math.abs(Lm - Rm);
  L(`capsule "${c.text}" capW=${c.capW.toFixed(2)} capH=${c.capH.toFixed(2)} txtW=${c.txtW.toFixed(2)}`
    + ` L=${Lm.toFixed(2)} R=${Rm.toFixed(2)} |L-R|=${diff.toFixed(2)}`
    + ` pad=${c.padL}/${c.padR} padV=${c.padT}/${c.padB} font=${c.fontSize}/${c.lineHeight}`
    + ` flex=${c.flexGrow}/${c.flexShrink}/${c.flexBasis} top=${c.capTop.toFixed(1)}`);
  if (assertMode && diff > 0.5) { L(`✗ FAIL |L-R| > 0.5 for "${c.text}"`); fails++; }
}
const want = seeds.map((s) => stampStr(s.at)).sort();
const got = data.caps.map((c) => c.text).sort();
if (JSON.stringify(want) !== JSON.stringify(got)) { L(`✗ FAIL capsule set mismatch want=${JSON.stringify(want)} got=${JSON.stringify(got)}`); fails++; }
await browser.close();
L(fails === 0 ? 'MEASURE DONE' : `${fails} FAILURES`);
process.exit(fails === 0 ? 0 : 1);
