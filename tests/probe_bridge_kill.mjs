// 专用探针：存储桥杀 Worker 夹具（fix_b3_rpc_reliability，
// B-3 根治验收）。2026-12-03 Web 合流批随迁：编辑保存
// RPC 已由 B-7 改 save_memo（单篇增量），本探针判据的
// cmd 名与成功行口径同步改判（机制不变：超时/拆除/
//      判据置于二启）、行为零变化基线；
//   K3 有界失败：再次键入触发的 save_memo 必须在写面
// 全程不得有 wasm trap（pageerror 含 unreachable /
// 用法：node probe_bridge_kill.mjs [baseURL|distDir]
import { chromium } from 'playwright-core';
import { makeChecker } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.dirname(fileURLToPath(import.meta.url));
const arg = process.argv[2] || '';
let BASE = arg.startsWith('http') ? arg : null;
let server = null;
if (!BASE) {
  const distDir = arg ? path.resolve(arg) : path.join(root, '..', 'rust', 'apps', 'web', 'dist');
  const MIME = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json', '.png': 'image/png', '.css': 'text/css', '.svg': 'image/svg+xml' };
  server = http.createServer((req, res) => {
    let p = decodeURIComponent(new URL(req.url, 'http://x').pathname);
    if (p === '/') p = '/index.html';
    const file = path.join(distDir, p);
    fs.readFile(file, (err, data) => {
      res.setHeader('Cross-Origin-Opener-Policy', 'same-origin');
      res.setHeader('Cross-Origin-Embedder-Policy', 'require-corp');
      res.setHeader('Cross-Origin-Resource-Policy', 'same-origin');
      if (err) { res.statusCode = 404; res.end('nf'); return; }
      res.setHeader('Content-Type', MIME[path.extname(file)] || 'application/octet-stream');
      res.end(data);
    });
  });
  await new Promise((r) => server.listen(8179, '127.0.0.1', r));
  BASE = 'http://127.0.0.1:8179/';
}
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });

const chk = makeChecker();
const ok = chk.ok;
const L = chk.L;

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

const readDiag = (page) => page.evaluate(() => {
  try { return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]'); } catch (e) { return []; }
});
async function waitDiag(page, pred, timeoutMs, label) {
  const t0 = Date.now();
  for (;;) {
    const lines = await readDiag(page);
    if (pred(lines)) return lines;
    if (Date.now() - t0 > timeoutMs) { L('… waitDiag timeout:', label); return lines; }
    await sleep(1000);
  }
}

const ctx = await browser.newContext();
const page = await ctx.newPage();
const pageErrors = [];
page.on('pageerror', (e) => pageErrors.push(String(e && e.message || e)));

try {
  await page.goto(BASE, { waitUntil: 'load' });
  // K1：SQLite 桥正常路径。判据口径（2026-12-03 tree 两轮实测校准）：
  // 全新档两后端皆空时 load_state 在 load_all 后提前返回 None 走种子路径、
  // 不记 load source 行——故 load 记行须在已有库的二启验证；首启只验桥可用
  // （基线 save_memo 成功）。冷启预算放宽：共享构建机整机争用下 4MB wasm
  // 冷启 + SAH 池初始化可达 ~2 分钟，等待预算按 180s 给，判据本身不变。
  let lines = await waitDiag(page, (ls) => ls.some((l) => l.includes('backend mode=sqlite')), 180000, 'backend mode=sqlite');
  ok('K1 首启 sqlite 形态入桥（纯 SQLite 默认改判）', lines.some((l) => l.includes('backend mode=sqlite')),
    lines.filter((l) => l.includes('backend mode')).join(' | '));

  // 打开首篇种子备忘进编辑器（列表卡点按）。
  await page.locator('.page-current .container .list-item, .page-current .container .img-card').first().click();
  await page.waitForSelector('.editor-body [data-bid]', { timeout: 15000 });
  const para = page.locator('.editor-body [data-bid]').first();
  await para.click();

  // K1 基线保存：键入 → save_memo 成功行。
  let off = (await readDiag(page)).length;
  await page.keyboard.type('X');
  lines = await waitDiag(page, (ls) => ls.slice(off).some((l) => /save_memo upserted=/.test(l)), 60000, 'baseline save_memo');
  ok('K1 基线保存 save_memo 成功（正常路径零变化）', lines.slice(off).some((l) => /save_memo upserted=/.test(l)),
    lines.slice(off).filter((l) => l.includes('save_memo')).join(' | '));

  // K1 二启 load 路径：reload 后库已在 SQLite，load_all 必记 load source 行。
  off = (await readDiag(page)).length;
  await page.reload({ waitUntil: 'load' });
  lines = await waitDiag(page, (ls) => ls.slice(off).some((l) => l.includes('load source=sqlite')), 180000, 'load source=sqlite (2nd boot)');
  ok('K1 二启走 SQLite 桥 load（load source=sqlite）', lines.slice(off).some((l) => l.includes('load source=sqlite')),
    lines.slice(off).filter((l) => l.includes('load source') || l.includes('load_all failed')).join(' | '));
  // 回到编辑器（供 K2 后续键入）。
  await page.locator('.page-current .container .list-item, .page-current .container .img-card').first().click();
  await page.waitForSelector('.editor-body [data-bid]', { timeout: 15000 });
  await page.locator('.editor-body [data-bid]').first().click();

  // K2：杀 Worker（Worker 内 self.close，主线程无事件）。
  const workers = page.workers();
  const sw = workers.find((w) => w.url().includes('storage-worker'));
  ok('K2 storage-worker 在册可杀', !!sw, workers.map((w) => w.url()).join(','));
  if (sw) await sw.evaluate(() => self.close()).catch(() => {});
  await sleep(1000);
  ok('K2 Worker 已终止', !page.workers().some((w) => w.url().includes('storage-worker')));

  // K3：再键入 → save_memo 在写面超时内有界失败 + 拆除记账。
  // C2 世代面：Y 笔运行中（60s 超时窗）再键 Q、R——Q 排队、
  // R 同键合并取代 Q（savegen coalesce 决策行），终态快照
  // 含 YQR 全文，作废笔不落盘也不丢字。
  off = (await readDiag(page)).length;
  const tKill = Date.now();
  await page.keyboard.type('Y');
  await sleep(1500);
  await page.keyboard.type('Q');
  await sleep(1500);
  await page.keyboard.type('R');
  lines = await waitDiag(page, (ls) => ls.slice(off).some((l) => l.includes('savegen coalesce')), 15000, 'savegen coalesce');
  ok('K3 同键排队合并（savegen coalesce 决策行）', lines.slice(off).some((l) => l.includes('savegen coalesce')),
    lines.slice(off).filter((l) => l.includes('savegen')).join(' | '));
  lines = await waitDiag(page, (ls) => ls.slice(off).some((l) => l.includes('rpc timeout cmd=save_memo')), 90000, 'rpc timeout');
  const timeoutLine = lines.slice(off).find((l) => l.includes('rpc timeout cmd=save_memo')) || '';
  ok('K3 在途保存超时有界失败（Diag rpc timeout）', !!timeoutLine, timeoutLine);
  ok('K3 超时在写面 60s + 余量内落地', !!timeoutLine && Date.now() - tKill < 80000, `elapsed=${Date.now() - tKill}ms`);
  ok('K3 整桥拆除记账（bridge teardown）', lines.slice(off).some((l) => l.includes('bridge teardown: rpc timeout cmd=save_memo')),
    lines.slice(off).filter((l) => l.includes('teardown')).join(' | '));
  // G3 保存失败用户面：失败笔投失败 toast（DOM 可见），
  // 不再只有 Diag。类名 .fail-toast 见 failtoast.rs。
  lines = await waitDiag(page, (ls) => ls.slice(off).some((l) => l.includes('save failed user-notified')), 15000, 'save failed user-notified');
  ok('K3 保存失败已通知用户（Diag user-notified 决策行）',
    lines.slice(off).some((l) => l.includes('save failed user-notified')),
    lines.slice(off).filter((l) => l.includes('save failed')).join(' | '));
  const toastVisible = await page.waitForFunction(
    () => !!document.querySelector('.fail-toast'),
    null, { timeout: 5000, polling: 150 }).then(() => true).catch(() => false);
  ok('K3 失败 toast DOM 可见（用户面）', toastVisible);
  ok('K3 无诊断浮点残留（.eb-badge 不在 DOM）',
    await page.evaluate(() => !document.querySelector('.eb-badge')));

  // K4：再键入 → 存活检查重建桥 + re-init 门 + 保存成功。
  off = (await readDiag(page)).length;
  await page.keyboard.type('Z');
  lines = await waitDiag(page, (ls) => ls.slice(off).some((l) => /save_memo upserted=/.test(l)), 45000, 'recovery save_memo');
  const tail = lines.slice(off);
  // C2 队列下 R 笔在 Y 超时后自动推进并触发 re-init，
  // re-init 行可能落在 K3 窗内——按全程序判读。
  const idxReinit = lines.findIndex((l) => l.includes('bridge re-init before save_memo'));
  const idxSave = lines.findIndex((l, i) => i > idxReinit && /save_memo upserted=/.test(l));
  ok('K4 re-init 门补跑 init（bridge re-init before save_memo）', idxReinit >= 0, tail.filter((l) => l.includes('re-init')).join(' | '));
  ok('K4 后续保存走新桥成功（save_memo 成功行在 re-init 后）', idxSave > idxReinit && idxReinit >= 0,
    tail.filter((l) => l.includes('save_memo')).join(' | '));

  // K5 存储回读（G3/G6）：reload 后重开同篇，失败窗内键入
  // 的 YQR 与恢复笔 Z 必须全在盘上（合并作废不丢字、失败
  // 笔终态由后续笔覆盖落盘），不以 Diag 行代替回读。
  await sleep(2000);
  await page.reload({ waitUntil: 'load' });
  await page.waitForSelector('.page-current .container .list-item, .page-current .container .img-card', { timeout: 60000 });
  // 按预览文本定位被编辑篇（首项可能是新建入口/空篇）。
  const target = page.locator('.page-current .container .list-item, .page-current .container .img-card')
    .filter({ hasText: 'YQR' }).first();
  await target.click({ timeout: 30000 });
  await page.waitForSelector('.editor-body [data-bid]', { timeout: 30000 });
  await page.waitForFunction(() =>
    (document.querySelector('.editor-body')?.textContent || '').length > 0,
    null, { timeout: 30000 }).catch(() => {});
  const bodyText = await page.evaluate(() =>
    document.querySelector('.editor-body')?.textContent || '');
  ok('K5 reload 回读含失败窗终态 YQRZ（存储真值）',
    bodyText.includes('YQRZ') || (bodyText.includes('Y') && bodyText.includes('Q') && bodyText.includes('R') && bodyText.includes('Z')),
    bodyText.slice(0, 120));

  const panic = await page.evaluate(() => localStorage.getItem('moment_panic_v1') || '');
  ok('全程无 wasm trap（pageerror 无 unreachable、panic 键为空）',
    !pageErrors.some((e) => e.includes('unreachable')) && !panic,
    pageErrors.join(' | ').slice(0, 200));
} finally {
  await ctx.close().catch(() => {});
  await browser.close().catch(() => {});
  if (server) server.close();
}
L(chk.fails === 0 ? 'ALL PASS' : `FAILURES: ${chk.fails}`);
process.exit(chk.fails === 0 ? 0 : 1);
