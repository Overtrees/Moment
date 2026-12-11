// 探针（体检线7 裁定5）：Web 落盘窗丢失面与即时化代价。
// 现行窗 = inputSync 80ms 防抖（连打恒重置、无最大等待）
// + flush 后异步落盘在途（保险丝在发送时即摘除）；
// pagehide/hidden 同步保险丝只覆盖关页/切后台，渲染进程
// 崩溃（Page.crash，无 pagehide）不在覆盖内。本支锁行为：
// ① 连打不间断 1.5s 后崩溃，尾巴完整恢复（逐键保险丝）；
// ② 停笔 flush 后立即崩溃，尾巴完整恢复（在途保留）；
// ③ 失焦即时 flush：blur 后落盘真值含新字延迟量测；
// ④ 负对照：已落盘后删字再落盘，关页重开删字不复活
//    （保留保险丝的陈旧条目不得覆盖更新落盘）；
// ⑤ 大块（约 50KB 单段）连打帧间隔 p95 量测（代价面，
//    只打印 + 宽松上限防灾难性回归）；
// ⑥ localStorage 同步写单价量测（100B/10KB/50KB，只打印）。
// 用法：node probe_flush_window.mjs [baseURL|distDir]
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { L, makeChecker, launchBrowser, mobilePage, serveArg, waitSplash, zipStore } from './lib/harness.mjs';
import { enableTruth, readTruth, settleTruth } from './lib/truth.mjs';

const root = path.dirname(fileURLToPath(import.meta.url));
const { base: BASE, server } = await serveArg({ host: '127.0.0.1', cacheControl: false, defaultDist: path.join(root, '..', 'rust', 'apps', 'web', 'dist') });

const browser = await launchBrowser();
const { ok, done } = makeChecker();
const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const memoOf = (id, title, doc) => ({ id, title, pinned: false, createdAt: TS, updatedAt: TS, doc });
const BIG = '大'.repeat(17000); // 约 51KB UTF-8
const FIXTURE = [
  memoOf('fw-crash', '崩溃连打篇', [para('fw-c1', '崩溃段'), para('fw-ct', '')]),
  memoOf('fw-inflight', '在途崩溃篇', [para('fw-i1', '在途段'), para('fw-it', '')]),
  memoOf('fw-blur', '失焦篇', [para('fw-b1', '失焦段'), para('fw-b2', '另一段'), para('fw-bt', '')]),
  memoOf('fw-stale', '陈旧负对照篇', [para('fw-s1', '陈旧段'), para('fw-st', '')]),
  memoOf('fw-big', '大块篇', [para('fw-g1', BIG), para('fw-gt', '')]),
];
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

let { ctx, page } = await mobilePage(browser, { init: ['hint'] });
await enableTruth(ctx);
const pageErrors = [];
const watch = (p) => p.on('pageerror', (e) => pageErrors.push(String(e).slice(0, 160)));
watch(page);

async function openMemo(id) {
  await page.goto(BASE + '?open=' + id, { waitUntil: 'load' });
  await page.waitForSelector('.editor-body [data-bid]', { timeout: 90000 }).catch(async (e) => {
    const dump = await page.evaluate(() => ({
      url: location.href,
      text: document.body?.innerText?.slice(0, 400),
      diag: (() => { try { return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]').slice(-15); } catch { return []; } })(),
      pending: localStorage.getItem('moment_pending_input_v1')?.slice(0, 200),
    })).catch(() => null);
    L('  openMemo timeout dump', JSON.stringify(dump));
    throw e;
  });
  await waitSplash(page, { timeout: 60000, polling: null, swallow: false });
  await page.waitForTimeout(700);
}
const blockText = (bid) => page.evaluate((b) =>
  document.querySelector(`[data-bid="${b}"]`)?.textContent ?? null, bid);
async function crashAndReopen(id) {
  L('  …crash', id, new Date().toISOString());
  const cdp = await ctx.newCDPSession(page);
  await Promise.race([cdp.send('Page.crash').catch(() => {}),
    new Promise(r => setTimeout(r, 5000))]);
  await new Promise(r=>setTimeout(r,800));
  await page.close().catch(() => {});
  page = await ctx.newPage();
  watch(page);
  L('  …reopen', id, new Date().toISOString());
  await openMemo(id);
  L('  …reopened', id, new Date().toISOString());
}
async function clickEnd(bid) {
  await page.click(`[data-bid="${bid}"]`);
  await page.waitForTimeout(400);
  await page.keyboard.press('End');
}
const truthHas = async (id, sub) => {
  const t = await readTruth(page);
  const m = t?.memos?.find((x) => x.id === id);
  return JSON.stringify(m?.doc || []).includes(sub);
};

try {
  await page.goto(BASE, { waitUntil: 'load' });
  await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 15000 });
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
  await page.setInputFiles('#file-import', { name: 'flush_window.zip', mimeType: 'application/zip', buffer: fixtureZip });
  await page.waitForSelector('.backup-modal', { timeout: 15000 });
  await page.click('.backup-modal .backup-btn.secondary');
  await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
  ok('夹具导入成功', true);

  // ⑥ localStorage 同步写单价（量测打印）
  const lsCost = await page.evaluate(() => {
    const out = {};
    for (const [name, size] of [['100B', 100], ['10KB', 10240], ['50KB', 51200]]) {
      const v = JSON.stringify({ b: 'x'.repeat(size) });
      const n = 200; const t0 = performance.now();
      for (let i = 0; i < n; i++) localStorage.setItem('__fw_cost', v);
      out[name] = +(((performance.now() - t0) / n)).toFixed(3);
    }
    localStorage.removeItem('__fw_cost');
    return out;
  });
  L('  ⑥ localStorage setItem ms/次 =', JSON.stringify(lsCost));

  // ① 连打不间断（间隔 30ms < 80ms 防抖，flush 永不发火）
  // 后渲染进程崩溃：无 pagehide/hidden，尾巴须完整恢复。
  await openMemo('fw-crash');
  await clickEnd('fw-c1');
  const tail1 = '连打尾巴ABCDEFGHIJ';
  for (const ch of tail1) { await page.keyboard.type(ch); await page.waitForTimeout(30); }
  await crashAndReopen('fw-crash');
  {
    const t = await blockText('fw-c1');
    L('  ① 崩溃后段文本 =', JSON.stringify(t));
    ok('① 连打后崩溃尾巴完整恢复', t === '崩溃段' + tail1, JSON.stringify(t));
    const tr = await settleTruth(page, (x) => JSON.stringify(x.memos?.find((m) => m.id === 'fw-crash')?.doc || []).includes(tail1), 10000);
    ok('① 恢复尾巴回写落盘真值', JSON.stringify(tr?.memos?.find((m) => m.id === 'fw-crash')?.doc || []).includes(tail1));
  }

  // ② 停笔 150ms（flush 已发、落盘可能在途）后崩溃。
  await openMemo('fw-inflight');
  await clickEnd('fw-i1');
  await page.keyboard.type('在途尾巴KLMN');
  await page.waitForTimeout(150);
  await crashAndReopen('fw-inflight');
  {
    const t = await blockText('fw-i1');
    L('  ② 崩溃后段文本 =', JSON.stringify(t));
    ok('② flush 后崩溃尾巴完整恢复', t === '在途段在途尾巴KLMN', JSON.stringify(t));
  }

  // ③ 失焦即时 flush 延迟：打字后立即 blur，量落盘真值
  // 含新字耗时（轮询粒度 25ms）。
  await openMemo('fw-blur');
  await clickEnd('fw-b1');
  await page.keyboard.type('失焦新字');
  const tBlur = Date.now();
  await page.evaluate(() => document.activeElement?.blur());
  let blurMs = -1;
  while (Date.now() - tBlur < 10000) {
    if (await truthHas('fw-blur', '失焦新字')) { blurMs = Date.now() - tBlur; break; }
    await page.waitForTimeout(25);
  }
  L('  ③ blur→落盘真值 ms =', blurMs);
  ok('③ 失焦后落盘真值含新字（<2s）', blurMs >= 0 && blurMs < 2000, String(blurMs));

  // ④ 负对照：打字落盘→删字落盘→关页重开，删字不复活。
  await openMemo('fw-stale');
  await clickEnd('fw-s1');
  await page.keyboard.type('将删字');
  await settleTruth(page, (x) => JSON.stringify(x.memos?.find((m) => m.id === 'fw-stale')?.doc || []).includes('将删字'), 10000);
  for (let i = 0; i < 3; i++) await page.keyboard.press('Backspace');
  await settleTruth(page, (x) => !JSON.stringify(x.memos?.find((m) => m.id === 'fw-stale')?.doc || []).includes('将删字'), 10000);
  await page.close().catch(() => {});
  page = await ctx.newPage(); watch(page);
  await openMemo('fw-stale');
  {
    const t = await blockText('fw-s1');
    L('  ④ 重开段文本 =', JSON.stringify(t));
    ok('④ 已删字不复活（陈旧保险丝不覆盖）', t === '陈旧段', JSON.stringify(t));
  }

  // ⑤ 大块连打帧间隔：rAF 记录 + 60 键间隔 16ms。
  await openMemo('fw-big');
  await clickEnd('fw-g1');
  await page.evaluate(() => {
    window.__fwFrames = [];
    let last = performance.now();
    const loop = (t) => { window.__fwFrames.push(t - last); last = t; if (window.__fwFrames.length < 600) requestAnimationFrame(loop); };
    requestAnimationFrame(loop);
  });
  for (let i = 0; i < 60; i++) { await page.keyboard.type('键'); await page.waitForTimeout(16); }
  await page.waitForTimeout(300);
  const frames = await page.evaluate(() => window.__fwFrames.slice(2));
  frames.sort((a, b) => a - b);
  const p50 = frames[Math.floor(frames.length * 0.5)] || 0;
  const p95 = frames[Math.floor(frames.length * 0.95)] || 0;
  const mx = frames[frames.length - 1] || 0;
  L(`  ⑤ 大块连打帧间隔 ms p50=${p50.toFixed(1)} p95=${p95.toFixed(1)} max=${mx.toFixed(1)} n=${frames.length}`);
  ok('⑤ 大块连打 p95 帧间隔 <600ms（防灾难性回归，基线对照看打印）', p95 < 600, p95.toFixed(1));
  // 大块尾巴同样崩溃恢复（保险丝大条目面）
  await crashAndReopen('fw-big');
  {
    const t = await blockText('fw-g1');
    const keys = (t || '').split('键').length - 1;
    L('  ⑤ 崩溃后大块键字数 =', keys, '段长 =', (t || '').length);
    ok('⑤ 大块连打尾巴崩溃完整恢复（60 键）', keys === 60, String(keys));
  }

  ok('无 pageerror', pageErrors.length === 0, pageErrors.join(' | '));
} finally {
  await browser.close().catch(() => {});
  if (server) server.close();
}
done(() => 'ALL PASS', (f) => `FAILURES: ${f}`);
