// 探针：Web 首页/编辑页快速滚动松手后整页抖动（线 K，
// 用户 2026-12-11 15:05 实报约 1 秒）。CDP 触摸甩动（真
// 惯性滚动路径），rAF 采 scrollY 曲线+帧间隔+DOM 变异数：
// 抖动判据=松手后位移方向反转次数、帧间隔 p95/max、
// 滚动期 DOM 变异（整页重渲染见证）。headless 软件栅格
// 绝对值不冒充真机 Safari，只认同机相对与变异账。
// 用法：node probe_web_scroll_fling.mjs [dist|base]
import { chromium, webkit } from 'playwright-core';
import { makeChecker, zipStore, serveArg, mobilePage } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';

const chk = makeChecker();
const ok = chk.ok;
const L = chk.L;
const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const body = '山川湖海与城市灯火交替出现，记录每一次出发和抵达时的心情变化，把沿途的风、雨和晚霞都收进这一页里，慢慢写。';

const memos = [];
for (let i = 0; i < 120; i++) {
  memos.push({
    id: `fling-${i}`, title: `fling 笔记 ${i}`, pinned: false,
    createdAt: new Date(Date.now() - i * 32 * 86400000).toISOString(),
    updatedAt: TS,
    doc: [para(`f${i}-0`, body), para(`f${i}-1`, body)],
  });
}
memos.push({
  id: 'fling-long', title: 'fling-long', pinned: true, createdAt: TS, updatedAt: TS,
  doc: Array.from({ length: 200 }, (_, i) => para(`lg-${i}`, `长篇段 ${i}：${body}`)),
});
const zip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

const { base, server } = await serveArg();
const engineName = process.env.FLING_ENGINE || 'chromium';
const browser = engineName === 'webkit'
  ? await webkit.launch()
  : await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const { page, errors } = await mobilePage(browser, { init: ['hint'], pageerror: 'collect' });

await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
await page.setInputFiles('#file-import', { name: 'fling.zip', mimeType: 'application/zip', buffer: zip });
await page.waitForSelector('.backup-modal', { timeout: 15000 });
await page.$eval('.backup-modal .backup-btn.secondary', (e) => e.click());
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
await page.waitForTimeout(800);
ok('夹具导入成功', true);

// 采样器：rAF 记 (t, scrollY)，MutationObserver 记变异数，
// longtask 记长任务。fling 前装、静止后读。
async function armSampler() {
  await page.evaluate(() => {
    window.__fling = { frames: [], mut: 0, long: [], t0: performance.now() };
    const F = window.__fling;
    const loop = (t) => { F.frames.push([t, window.scrollY]); if (t - F.t0 < 6000) requestAnimationFrame(loop); };
    requestAnimationFrame(loop);
    F.mo = new MutationObserver((rs) => { F.mut += rs.length; });
    F.mo.observe(document.body, { subtree: true, childList: true, attributes: true, characterData: true });
    try {
      F.po = new PerformanceObserver((l) => { for (const e of l.getEntries()) F.long.push(Math.round(e.duration)); });
      F.po.observe({ entryTypes: ['longtask'] });
    } catch { /* webkit 无 longtask */ }
  });
}
async function readSampler() {
  return page.evaluate(() => {
    const F = window.__fling;
    F.mo.disconnect(); if (F.po) F.po.disconnect();
    const fr = F.frames;
    const gaps = [];
    let reversals = 0; let prevDir = 0; let maxBack = 0;
    for (let i = 1; i < fr.length; i++) {
      gaps.push(fr[i][0] - fr[i - 1][0]);
      const d = fr[i][1] - fr[i - 1][1];
      const dir = Math.abs(d) < 0.5 ? 0 : Math.sign(d);
      if (dir && prevDir && dir !== prevDir) { reversals++; maxBack = Math.max(maxBack, Math.abs(d)); }
      if (dir) prevDir = dir;
    }
    gaps.sort((a, b) => a - b);
    const q = (p) => gaps.length ? Math.round(gaps[Math.min(gaps.length - 1, Math.floor(gaps.length * p))]) : 0;
    // 静止时刻：末次位移 >0.5px 的帧时刻（相对 t0）
    let settle = 0;
    for (let i = 1; i < fr.length; i++) if (Math.abs(fr[i][1] - fr[i - 1][1]) > 0.5) settle = fr[i][0] - F.t0;
    return {
      frames: fr.length, p50: q(0.5), p95: q(0.95), max: q(1),
      reversals, maxBack: Math.round(maxBack * 10) / 10,
      mut: F.mut, long: F.long, settleMs: Math.round(settle),
      yEnd: Math.round(window.scrollY), yMax: Math.round(Math.max(...fr.map((f) => f[1]))),
      docH: document.documentElement.scrollHeight,
    };
  });
}

// CDP 触摸甩动：快速上滑后松手（真惯性）。webkit 无 CDP
// 时退回程序化动量滚动（rAF 递减 scrollBy），口径注明。
async function fling() {
  if (engineName === 'chromium') {
    const cdp = await page.context().newCDPSession(page);
    const x = 196; let y = 700;
    await cdp.send('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [{ x, y, id: 1 }] });
    for (let i = 0; i < 8; i++) {
      y -= 55;
      await cdp.send('Input.dispatchTouchEvent', { type: 'touchMove', touchPoints: [{ x, y, id: 1 }] });
      await page.waitForTimeout(16);
    }
    await cdp.send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
  } else {
    await page.evaluate(async () => {
      let v = 90;
      await new Promise((res) => {
        const step = () => { window.scrollBy(0, v); v *= 0.94; if (v > 0.5) requestAnimationFrame(step); else res(); };
        requestAnimationFrame(step);
      });
    });
  }
}

async function measure(label) {
  if (process.env.INJECT_CSS) await page.addStyleTag({ content: process.env.INJECT_CSS });
  await page.evaluate(() => window.scrollTo(0, 0));
  await page.waitForTimeout(600);
  await armSampler();
  await fling();
  await page.waitForTimeout(3500);
  const m = await readSampler();
  L(`[${label}]`, JSON.stringify(m));
  return m;
}

if (process.env.INJECT_CSS) await page.addStyleTag({ content: process.env.INJECT_CSS });
const home = await measure('home-fling');
ok('首页 fling 位移成立', home.yMax > 400, `yMax=${home.yMax}`);
ok('首页松手后无位移反转抖动', home.reversals <= 1, `reversals=${home.reversals} maxBack=${home.maxBack}`);
ok('首页滚动期 DOM 变异有界（非逐帧整页重渲）', home.mut < 120, `mut=${home.mut}`);

await page.goto(base + '?open=fling-long', { waitUntil: 'load' });
await page.waitForSelector('.editor-body [data-bid], .editor-body .md-hit', { timeout: 30000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
await page.waitForTimeout(800);
const ed = await measure('editor-fling');
ok('编辑页 fling 位移成立', ed.yMax > 400, `yMax=${ed.yMax}`);
ok('编辑页松手后无位移反转抖动', ed.reversals <= 1, `reversals=${ed.reversals} maxBack=${ed.maxBack}`);
ok('编辑页滚动期 DOM 变异有界（非逐帧整页重渲）', ed.mut < 120, `mut=${ed.mut}`);

// 子页：设置页（标题点击进入）与回收页 fling 登记
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
if (process.env.INJECT_CSS) await page.addStyleTag({ content: process.env.INJECT_CSS });
const set = await measure('settings-fling');
L('[settings] docH=' + set.docH + ' reversals=' + set.reversals + ' p95=' + set.p95);
L('pageerrors', JSON.stringify(errors));
await browser.close();
if (server) server.close();
process.exit(chk.fails ? 1 : 0);
