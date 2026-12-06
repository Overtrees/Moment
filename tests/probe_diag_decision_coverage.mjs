// 专用探针：Web 诊断决策覆盖（feat_web_diag_decision_coverage，
// 红线第 8 条 Web 版的检测路径之一）。驱动三条本批新增的
// 决策记行并在 Diag（localStorage moment_diag_v1）中断言：
//  A 深链未命中：?open=<不存在 id> 冷启 → APP
//    "deep link open=<id> -> miss (not found or recycled)"
//  B 开屏时间线 reason：冷启后 SPLASH
//    "phase timeline t=<n> reason=<anim|mirror|reduced|noel>"
//  C 同语言跳过：设置 → 语言页 → 连点两次 English（首点
//    可能真切换、次点必同语言）→ LANG
//    "apply en-US skipped: already current"
// 自带静态服务（COOP/COEP 同 probe_rescue 口径，SQLite
// WASM 需跨源隔离）。用法：node probe_diag_decision_coverage.mjs [distDir]
import { chromium } from 'playwright-core';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.dirname(fileURLToPath(import.meta.url));
let distDir = path.join(root, '..', 'rust', 'apps', 'web', 'dist');
if (process.argv[2] && !process.argv[2].startsWith('http')) {
  distDir = path.resolve(process.argv[2]);
}
const PORT = 8147;
const BASE = `http://localhost:${PORT}/`;
const exe = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
const L = (...a) => console.log(...a);
let fails = 0;
const ok = (name, cond, extra = '') => { L(cond ? '✓' : '✗ FAIL', name, extra); if (!cond) fails++; };

const MIME = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json', '.png': 'image/png', '.css': 'text/css' };
const server = http.createServer({ keepAliveTimeout: 30000 }, (req, res) => {
  let p = decodeURIComponent(new URL(req.url, 'http://x').pathname);
  if (p === '/') p = '/index.html';
  const file = path.join(distDir, p);
  fs.readFile(file, (err, data) => {
    if (err) { res.writeHead(404); res.end('nf'); return; }
    res.writeHead(200, {
      'Content-Type': MIME[path.extname(file)] || 'application/octet-stream',
      'Cache-Control': 'no-store',
      'Cross-Origin-Opener-Policy': 'same-origin',
      'Cross-Origin-Embedder-Policy': 'require-corp',
      'Cross-Origin-Resource-Policy': 'same-origin',
    });
    res.end(data);
  });
});
await new Promise((r) => server.listen(PORT, r));

const diagLines = (page) => page.evaluate(() => {
  try { return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]'); } catch (e) { return []; }
});
// 轮询等某条 Diag 行出现（启动链各段就绪时刻不定，固定
// 睡眠会误判）；超时返回已读行供断言输出。
const waitDiag = async (page, pred, timeoutMs = 30000) => {
  const t0 = Date.now();
  let lines = [];
  while (Date.now() - t0 < timeoutMs) {
    lines = await diagLines(page);
    if (lines.some(pred)) return lines;
    await page.waitForTimeout(400);
  }
  return lines;
};

const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
try {
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
  const page = await ctx.newPage();
  page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 200)));
  await page.goto(BASE + '?open=diagcov-bogus-404', { waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 30000 });
  let lines = await waitDiag(page, (l) => /SPLASH phase timeline t=\d+ reason=(anim|mirror|reduced|noel)/.test(l), 20000);
  ok('B splash timeline reason logged', lines.some((l) => /SPLASH phase timeline t=\d+ reason=(anim|mirror|reduced|noel)/.test(l)), lines.filter((l) => l.includes('SPLASH')).join(' | '));
  lines = await waitDiag(page, (l) => l.includes('deep link open=diagcov-bogus-404'), 30000);
  ok('A deep link miss logged', lines.some((l) => l.includes('deep link open=diagcov-bogus-404 -> miss (not found or recycled)')), lines.filter((l) => l.includes('deep link')).join(' | '));

  // C：设置 → 语言页 → English 连点两次
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 8000 });
  await page.waitForTimeout(400);
  await page.click('.set-row:has-text("语言"), .set-row:has-text("Language")');
  await page.waitForTimeout(600);
  await page.click('.list-item:has-text("English")');
  await page.waitForTimeout(1200);
  await page.click('.list-item:has-text("English")');
  lines = await waitDiag(page, (l) => l.includes('apply en-US skipped: already current'), 10000);
  ok('C same-language skip logged', lines.some((l) => l.includes('apply en-US skipped: already current')), lines.filter((l) => l.includes('LANG')).join(' | '));
  await ctx.close();
} finally {
  await browser.close();
  server.close();
}
L(fails === 0 ? 'ALL GREEN' : `${fails} FAILURES`);
process.exit(fails === 0 ? 0 : 1);
