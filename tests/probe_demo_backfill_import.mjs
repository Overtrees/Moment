// 探针（fix_demo_backfill_after_import 立项；2026-12-03
import { makeChecker, zipStore } from './lib/harness.mjs';
// 种子改判后口径，fix_seed_replant_gate）：播种门 = 记
// 录为零 且 收口标记缺失——非空绝不播种、已收口空库
// 零重播、真首启整集播种，六例：
//   B 非空零播种（旧补入负对照）：旧存量库（信封无收
// 用法：node probe_demo_backfill_import.mjs [base]
import { chromium } from 'playwright-core';
import { exe } from './lib/launch.mjs';
import { enableTruth, readTruth } from './lib/truth.mjs';

const base = process.argv[2] || 'http://localhost:8096/';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });

const chk = makeChecker();
const ok = chk.ok;
const L = chk.L;



const TS = '2026-01-01T00:00:00.000Z';
const memoOf = (id, title, text) => ({
  id, title, pinned: false, createdAt: TS, updatedAt: TS,
  doc: [{ id: id + '-p1', type: 'paragraph', children: [{ text }] }],
});
const FIXTURE = [memoOf('fx-alpha', '回填探针甲', '甲篇正文'), memoOf('fx-beta', '回填探针乙', '乙篇正文')];
const FIXTURE_IDS = FIXTURE.map((m) => m.id).sort();
const SEED_IDS = ['demo_book', 'demo_exhibit', 'demo_guide', 'demo_home', 'demo_mix', 'demo_music', 'demo_studio', 'demo_tools'];
// 混搭篇存量追加后篇集（feat_seed_mix_note）：旧存量/旧备份非空库冷启恰追加 demo_mix 一篇。
const FIXTURE_PLUS_MIX = [...FIXTURE_IDS, 'demo_mix', 'demo_studio'].sort();
// 夹具包刻意不带 seedDemoBackfilled 键（最旧形态备份）。
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

// 真值通道 __mnTruth 读：回 { ids（排序）, stamped（信封收口戳） }。
// 纯 SQLite 后 IDB 镜像停更，原组装读改判至此；bootLegacyStock
// 钉 backend=idb 段同走此通道（idb 臂组装读），种子 IDB 直写保留。
const readLibrary = async (page) => {
  const truth = await readTruth(page);
  if (!truth || !truth.backup) return { ids: [], stamped: false, mixStamped: false, ready: false };
  return {
    ids: (truth.memos || []).map((m) => m.id).sort(),
    stamped: truth.backup.seedDemoBackfilled === true,
    mixStamped: truth.backup.seedMixAppended === true,
    ready: true,
  };
};

// 等落盘态稳定：连续四读（间隔 900ms）全态相同才收
// （空备份早期真值面同形空集，短窗会在落盘前误收）。
async function readSettled(page, timeoutMs = 30000) {
  const t0 = Date.now();
  let prev = null;
  let stable = 0;
  while (Date.now() - t0 < timeoutMs) {
    const cur = await readLibrary(page);
    if (cur.ready && (cur.ids.length > 0 || cur.stamped) && prev && prev.ready && JSON.stringify(cur) === JSON.stringify(prev)) {
      stable += 1;
      if (stable >= 3) return cur;
    } else {
      stable = 0;
    }
    prev = cur;
    await page.waitForTimeout(900);
  }
  return prev;
}

const sameSet = (a, b) => JSON.stringify(a) === JSON.stringify(b);

// ---------- A：导入 → 冷启零回填 ----------
{
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
  await enableTruth(ctx);
  await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
  const page = await ctx.newPage();
  page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 160)));
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 20000 });
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 8000 });
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
  await page.setInputFiles('#file-import', { name: 'demo_backfill_fixture.zip', mimeType: 'application/zip', buffer: fixtureZip });
  await page.waitForSelector('.backup-modal', { timeout: 8000 });
  await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
  await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
  // 冷启（整页重载 = 导入后首次冷启动的等价面）。
  await page.reload({ waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 20000 });
  const lib = await readSettled(page);
  ok('A 导入后冷启篇集恰为夹具集+混搭追加一篇（演示零回填）', sameSet(lib.ids, FIXTURE_PLUS_MIX), JSON.stringify(lib.ids));
  ok('A 混搭追加标记落信封', lib.mixStamped === true);
  ok('A 导入库信封带收口戳', lib.stamped === true);
  await ctx.close();
}

// ---------- B/C/D/E 共用：IDB 直写存量 ----------
// stamped=true 时信封带 seedDemoBackfilled 收口戳
// （E 例：已收口空库）；emptyAfter=true 时冷启后库仍
// 为空、无 .list-item 可等，改等页标题 + 落定窗。
async function bootLegacyStock(withMarker, fixture = FIXTURE, stamped = false, emptyAfter = false) {
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
  await enableTruth(ctx);
  await ctx.addInitScript(() => {
    localStorage.setItem('moment_backend_v1', 'idb');
    localStorage.setItem('moment_hint_editor_v1', '1');
  });
  const page = await ctx.newPage();
  page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 160)));
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 20000 });
  await page.evaluate(async ({ fixture, stamped }) => {
    const db = await new Promise((res, rej) => { const r = indexedDB.open('moment-web'); r.onsuccess = () => res(r.result); r.onerror = () => rej(r.error); });
    await new Promise((res, rej) => {
      const tx = db.transaction(['kv', 'memos'], 'readwrite');
      const kv = tx.objectStore('kv'); const memos = tx.objectStore('memos');
      // 存量信封：stamped 时带收口戳，否则无
      // seedDemoBackfilled 键（旧存量形态）。
      const meta = stamped ? { version: 2, seedDemoBackfilled: true } : { version: 2 };
      kv.put(JSON.stringify(meta), 'backup_meta');
      kv.put(JSON.stringify(fixture.map((m) => m.id)), 'memos_order');
      kv.put(JSON.stringify({ version: 1, attachments: {} }), 'manifest_raw');
      kv.delete('memos_json');
      memos.clear();
      for (const m of fixture) memos.put(JSON.stringify(m), m.id);
      tx.oncomplete = res; tx.onerror = () => rej(tx.error);
    });
  }, { fixture, stamped });
  if (withMarker) {
    await page.evaluate(() => localStorage.setItem('moment_seed_demo_backfill_v1', '1'));
  }
  await page.reload({ waitUntil: 'load' });
  if (emptyAfter) {
    await page.waitForSelector('h1.page-title', { timeout: 20000 });
    await page.waitForTimeout(1500);
  } else {
    await page.waitForSelector('.list-item', { timeout: 20000 });
  }
  return { ctx, page };
}

// ---------- B：旧存量无标记 → 非空零播种 ----------
{
  const { ctx, page } = await bootLegacyStock(false);
  const lib = await readSettled(page);
  ok('B 非空零播种：冷启篇集恰为存量集+混搭追加一篇（旧补入在此恰红）', sameSet(lib.ids, FIXTURE_PLUS_MIX), JSON.stringify(lib.ids));
  await page.reload({ waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 20000 });
  const lib2 = await readSettled(page);
  ok('B 再冷启篇集不变（追加幂等、不重复）', sameSet(lib2.ids, FIXTURE_PLUS_MIX), JSON.stringify(lib2.ids));
  await ctx.close();
}

// ---------- C：旧存量 + 设备标记 → 标记脱钩零回填 ----------
{
  const { ctx, page } = await bootLegacyStock(true);
  const lib = await readSettled(page);
  ok('C 标记脱钩：冷启零回填、篇集恰为存量集+混搭追加一篇', sameSet(lib.ids, FIXTURE_PLUS_MIX), JSON.stringify(lib.ids));
  const marker = await page.evaluate(() => localStorage.getItem('moment_seed_demo_backfill_v1'));
  ok('C 设备旧标记已退役', marker === null, String(marker));
  await ctx.close();
}

// ---------- D：空存量 + 标记缺失 → 整集播种 7 篇 ----------
{
  const { ctx, page } = await bootLegacyStock(false, []);
  const lib = await readSettled(page);
  ok('D 空库播种：冷启篇集恰为种子 8 篇', sameSet(lib.ids, SEED_IDS), JSON.stringify(lib.ids));
  ok('D 播种后信封带收口记账', lib.stamped === true);
  await page.reload({ waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 20000 });
  const lib2 = await readSettled(page);
  ok('D 再冷启篇集不变（播后非空、零重播）', sameSet(lib2.ids, SEED_IDS), JSON.stringify(lib2.ids));
  await ctx.close();
}

// ---------- E：已收口空库 → 零播种（删光重播负对照） ----------
{
  const { ctx, page } = await bootLegacyStock(false, [], true, true);
  const lib = await readSettled(page);
  ok('E 已收口空库零播种：冷启篇集仍为空（旧空库即播在此恰红）', sameSet(lib.ids, []), JSON.stringify(lib.ids));
  ok('E 收口戳仍在位', lib.stamped === true);
  await page.reload({ waitUntil: 'load' });
  await page.waitForSelector('h1.page-title', { timeout: 20000 });
  await page.waitForTimeout(1500);
  const lib2 = await readSettled(page);
  ok('E 再冷启仍为空（幂等）', sameSet(lib2.ids, []), JSON.stringify(lib2.ids));
  await ctx.close();
}

// ---------- F：导入空备份 → 冷启零重播 ----------
{
  const emptyZip = zipStore([
    { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: [], avatars: {} }) },
    { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
  ]);
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
  await enableTruth(ctx);
  await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
  const page = await ctx.newPage();
  page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 160)));
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 20000 });
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 8000 });
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
  await page.setInputFiles('#file-import', { name: 'empty_backup_fixture.zip', mimeType: 'application/zip', buffer: emptyZip });
  await page.waitForSelector('.backup-modal', { timeout: 8000 });
  await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
  await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
  await page.reload({ waitUntil: 'load' });
  await page.waitForSelector('h1.page-title', { timeout: 20000 });
  await page.waitForTimeout(1500);
  const lib = await readSettled(page);
  ok('F 导入空备份零重播：冷启篇集仍为空', sameSet(lib.ids, []), JSON.stringify(lib.ids));
  ok('F 导入库信封带收口戳', lib.stamped === true);
  ok('F 导入空库混搭标记盖戳不单独追加', lib.mixStamped === true);
  await ctx.close();
}

await browser.close();
L(chk.fails === 0 ? 'ALL PASS' : ('FAILURES: ' + chk.fails));
process.exit(chk.fails === 0 ? 0 : 1);
