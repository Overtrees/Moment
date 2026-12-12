// 专用探针：生产域端到端双横幅 + 斜杠点按（2026-12-12
// 实报，fix_web_e2e_banner_slash_click）。锁行为：
//  A 慢启健康（wasm 延迟 11s）全程不出救援条、搜索可用
//    （看门狗进度锚定：init 段到即延后判死截止）；
//  B 真死（wasm 404）救援条仍在加载 +12s 量级出现
//    （负对照：误报修复不掩盖真挂死）；
//  C 首装不出「新版本可用」（claim/installed 竞态负对照）；
//  D 斜杠行鼠标点按 pointerup 激活恰插入一次、面板内
//    拖移释放不激活、键盘方向+回车不变。
// 用法：node probe_e2e_banner_slash.mjs [distDir]
import { chromium } from 'playwright-core';
import { makeChecker } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.dirname(fileURLToPath(import.meta.url));
let distDir = path.join(root, '..', 'rust', 'apps', 'web', 'dist');
if (process.argv[2] && !process.argv[2].startsWith('http')) {
  distDir = path.resolve(process.argv[2]);
}
const chk = makeChecker();
const ok = chk.ok;
const L = chk.L;

let wasmDelayMs = 0;
let killWasm = false;
const MIME = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json', '.png': 'image/png', '.css': 'text/css', '.svg': 'image/svg+xml' };
const server = http.createServer((req, res) => {
  let p = decodeURIComponent(new URL(req.url, 'http://x').pathname);
  res.setHeader('Cross-Origin-Opener-Policy', 'same-origin');
  res.setHeader('Cross-Origin-Embedder-Policy', 'require-corp');
  res.setHeader('Cross-Origin-Resource-Policy', 'same-origin');
  res.setHeader('Cache-Control', 'no-store');
  if (p === '/') p = '/index.html';
  const fp = path.join(distDir, p);
  const send = () => {
    if (!fp.startsWith(distDir) || !fs.existsSync(fp) || fs.statSync(fp).isDirectory()) {
      res.writeHead(404); res.end('nf'); return;
    }
    res.writeHead(200, { 'Content-Type': MIME[path.extname(fp)] || 'application/octet-stream' });
    fs.createReadStream(fp).pipe(res);
  };
  if (p.endsWith('.wasm')) {
    if (killWasm) { res.writeHead(404); res.end('killed'); return; }
    if (wasmDelayMs) { setTimeout(send, wasmDelayMs); return; }
  }
  send();
});
await new Promise((r) => server.listen(0, r));
const BASE = `http://localhost:${server.address().port}/`;
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });

const bannerWatch = async (page) => {
  await page.addInitScript(() => {
    window.__bannerLog = [];
    const obs = new MutationObserver(() => {
      for (const id of ['mn-swupd', 'mn-rescue-bar']) {
        if (document.getElementById(id) && !window.__bannerLog.find((b) => b.id === id)) {
          window.__bannerLog.push({ id, t: Math.round(performance.now()) });
        }
      }
    });
    document.addEventListener('DOMContentLoaded', () => obs.observe(document.body, { childList: true, subtree: true }));
  });
};
const banners = (page) => page.evaluate(() => window.__bannerLog || []);
const waitSplashGone = (page) => page.waitForFunction(() => !document.getElementById('mn-splash'), null, { timeout: 30000 });

// ── A 慢启健康 ──────────────────────────────────────
wasmDelayMs = 11000;
{
  const ctx = await browser.newContext({ viewport: { width: 1440, height: 900 } });
  const page = await ctx.newPage();
  await bannerWatch(page);
  await page.goto(BASE, { waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 40000 });
  await waitSplashGone(page);
  await page.click('.glass-search-trigger');
  await page.waitForTimeout(500);
  await page.click('.glass-search-input');
  await page.keyboard.type('阳台', { delay: 60 });
  await page.waitForTimeout(1500);
  const titles = await page.evaluate(() => [...document.querySelectorAll('.list-item .item-title-text')].map((e) => e.textContent));
  ok('A 慢启搜索可用命中阳台篇', titles.includes('阳台小花园手记'), titles.join(','));
  // 越过旧固定截止（加载 +12s）再等 ready 段落定
  await page.waitForTimeout(4000);
  const log = await banners(page);
  ok('A 慢启健康全程不出救援条', !log.find((b) => b.id === 'mn-rescue-bar'), JSON.stringify(log));
  const stage = await page.evaluate(() => {
    try { return JSON.parse(localStorage.getItem('moment_boot_ok') || '{}').s || ''; } catch { return ''; }
  });
  ok('A boot 标记 ready 段落定', stage === 'ready', stage);
  await ctx.close();
}
wasmDelayMs = 0;

// ── B 真死负对照 ────────────────────────────────────
killWasm = true;
{
  const ctx = await browser.newContext({ viewport: { width: 1440, height: 900 } });
  const page = await ctx.newPage();
  const t0 = Date.now();
  await page.goto(BASE, { waitUntil: 'load' });
  await page.waitForSelector('#mn-rescue-bar', { timeout: 25000 });
  const dt = Date.now() - t0;
  ok('B 真死救援条出现（12s 量级）', dt >= 10000 && dt <= 20000, dt + 'ms');
  await ctx.close();
}
killWasm = false;

// ── C 首装无新版本提示 + D 斜杠点按 ─────────────────
{
  const ctx = await browser.newContext({ viewport: { width: 1440, height: 900 } });
  const page = await ctx.newPage();
  await bannerWatch(page);
  await page.goto(BASE, { waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 30000 });
  await waitSplashGone(page);
  await page.waitForFunction(() => !!navigator.serviceWorker.controller, null, { timeout: 30000 });
  await page.waitForTimeout(3000);
  const log = await banners(page);
  ok('C 首装不出新版本可用', !log.find((b) => b.id === 'mn-swupd'), JSON.stringify(log));
  ok('C 健康启动不出救援条', !log.find((b) => b.id === 'mn-rescue-bar'), JSON.stringify(log));

  // D1 鼠标点按待办恰插入一次
  await page.click('.list-item[aria-label="新建笔记，按回车或空格打开"]');
  await page.waitForSelector('.detail .ed-line', { timeout: 10000 });
  await page.waitForTimeout(700);
  await page.keyboard.type('探针普通文本');
  await page.keyboard.press('Enter');
  await page.waitForTimeout(400);
  await page.keyboard.type('/');
  await page.waitForSelector('#slash-panel .slash-row[data-act="todo"]', { timeout: 8000 });
  const box = await page.locator('#slash-panel .slash-row[data-act="todo"]').boundingBox();
  await page.mouse.move(box.x + box.width / 2, box.y + box.height / 2);
  await page.mouse.down();
  await page.waitForTimeout(150);
  await page.mouse.up();
  await page.waitForTimeout(900);
  const text1 = await page.evaluate(() => document.querySelector('.detail')?.innerText || '');
  ok('D1 点按待办插入且恰一次', (text1.match(/- \[ \]/g) || []).length === 1, text1.slice(0, 200));
  ok('D1 插入后面板关闭', (await page.locator('#slash-panel').count()) === 0);

  // D2 面板内拖移释放不激活（负对照）
  await page.keyboard.type('/');
  await page.waitForSelector('#slash-panel .slash-row[data-act="quote"]', { timeout: 8000 }).catch(() => null);
  const panelOpen = (await page.locator('#slash-panel').count()) > 0;
  if (panelOpen) {
    const qbox = await page.locator('#slash-panel .slash-row[data-act="quote"]').boundingBox();
    await page.mouse.move(qbox.x + 40, qbox.y + qbox.height / 2);
    await page.mouse.down();
    await page.mouse.move(qbox.x + 40, qbox.y + qbox.height / 2 - 60, { steps: 6 });
    await page.mouse.up();
    await page.waitForTimeout(600);
    const text2 = await page.evaluate(() => document.querySelector('.detail')?.innerText || '');
    ok('D2 拖移释放不插入引用', !text2.includes('> '), text2.slice(0, 200));
    // D3 键盘方向+回车不变（拖移释放点在面板外已关面板，
    // 删 / 重打重开）
    await page.click('.detail .ed-line >> nth=1').catch(() => page.click('.detail .ed-line'));
    await page.waitForTimeout(400);
    await page.keyboard.press('End');
    await page.keyboard.press('Backspace');
    await page.waitForTimeout(300);
    await page.keyboard.type('/');
    await page.waitForSelector('#slash-panel .slash-row', { timeout: 8000 });
    await page.keyboard.press('ArrowDown');
    await page.waitForTimeout(200);
    const selAct = await page.evaluate(() => document.querySelector('#slash-panel .slash-row.sel')?.dataset.act || '');
    ok('D3 方向键选中行在场', !!selAct, 'sel=' + selAct);
    await page.keyboard.press('Enter');
    await page.waitForTimeout(900);
    const text3 = await page.evaluate(() => document.querySelector('.detail')?.innerText || '');
    ok('D3 键盘回车套用选中项', (await page.locator('#slash-panel').count()) === 0 && !text3.includes('/​'), 'sel=' + selAct + ' ' + text3.slice(0, 120));
  } else {
    ok('D2 拖移释放不插入引用', false, '面板未开');
    ok('D3 键盘回车套用选中项', false, '面板未开');
  }
  await ctx.close();
}

await browser.close();
server.close();
L(chk.fails === 0 ? 'ALL PASS' : `FAILURES: ${chk.fails}`);
process.exit(chk.fails === 0 ? 0 : 1);
