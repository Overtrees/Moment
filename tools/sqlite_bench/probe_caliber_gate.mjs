// 口径恢复门（caliber gate）专项探针（tree Chromium 口径，
// 2026-11-28 定案，见 docs/reports/fix_sqlite_caliber_restore.md）：
//   同一 profile 同一端口、四段换构建接力，构造「旧戳
//   SQLite 库（无 library_epoch）+ 其后 IDB 续写更新」的
//   真实分叉，再验恢复构建首启的判旧重迁：
//   P0 默认构建（现行生产 09b75a3d2d，纯 IDB）全新开，
//      导入标记篇 S 落 IDB 存量（种子只在内存不落盘，
//      须经真实写路径让存量进 IDB——P1 的池判定与迁移
//      都以 IDB 存量为据）。
//   P1 旧 sqlite 构建（9b2efd68ee，纪元前）开 → IDB 存量
//      迁入 SQLite（migration_stamp 落、无 library_epoch），
//      导入标记篇 A（双写：SQLite 与 IDB 镜像同为 {A}）。
//   P2 默认构建再开（纯 IDB 单写）→ 导入 {A改题, B} 整库
//      替换：IDB = {A', B}，SQLite 冻结在 {A}（分叉成立）。
//   P3 新构建（本批）开 → 断言组：
//      · Diag 有 caliber gate 触发行 + migrate ok + 恢复行
//      · load source=sqlite memos=2、列表见 A' 与 B（B 不
//        丢、A 是 IDB 侧新题——读自 IDB 重迁而非旧库直读）
//      · 二启新构建：无新 gate 行、reconcile ok memos=2
//   P4 默认构建再开 → IDB 仍为 {A', B}（未被对账向下收
//      敛——坏世界里 B 会在此被旧库口径删掉）。
//   坏世界判别（负对照语义）：门失效时 P3 列表只有 {A}
//   （旧题）、无 gate 行、B 在 P4 消失——三处同时可辨。
// 用法：node probe_caliber_gate.mjs [newDist] [oldSqliteDist] [defaultDist]
import { chromium } from 'playwright-core';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import { execSync } from 'node:child_process';
import { createHash } from 'node:crypto';

const newDist = process.argv[2] ? path.resolve(process.argv[2]) : '/opt/work/Moment-caliber/rust/apps/web/dist';
const oldDist = process.argv[3] ? path.resolve(process.argv[3]) : '/opt/work/dist-old-sqlite';
const defDist = process.argv[4] ? path.resolve(process.argv[4]) : '/opt/work/dist-default';
for (const [tag, d] of [['new', newDist], ['oldSqlite', oldDist], ['default', defDist]]) {
  if (!fs.existsSync(path.join(d, 'index.html'))) {
    console.log(`✗ FAIL ${tag} dist 缺 index.html：${d}`);
    process.exit(1);
  }
}
if (!fs.existsSync(path.join(oldDist, 'storage-worker', 'worker.js'))) {
  console.log(`✗ FAIL oldSqlite dist 不是 sqlite 构建：${oldDist}`);
  process.exit(1);
}
if (fs.existsSync(path.join(defDist, 'storage-worker'))) {
  console.log(`✗ FAIL default dist 不应带 storage-worker：${defDist}`);
  process.exit(1);
}
if (!fs.existsSync(path.join(newDist, 'storage-worker', 'worker.js'))) {
  console.log(`✗ FAIL new dist 不是 sqlite 构建：${newDist}`);
  process.exit(1);
}
const PORT = 8249;
const BASE = `http://localhost:${PORT}/`;
const MIME = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json', '.png': 'image/png', '.css': 'text/css', '.bin': 'application/octet-stream', '.zip': 'application/zip' };
function serve(distDir) {
  const srv = http.createServer((req, res) => {
    const p = decodeURIComponent(new URL(req.url, 'http://x').pathname);
    const file = path.join(distDir, p === '/' ? 'index.html' : p);
    fs.readFile(file, (err, data) => {
      if (err) { res.writeHead(404); res.end('nf'); return; }
      res.writeHead(200, {
        'Content-Type': MIME[path.extname(file)] || 'application/octet-stream',
        'Cross-Origin-Opener-Policy': 'same-origin',
        'Cross-Origin-Embedder-Policy': 'require-corp',
        'Cross-Origin-Resource-Policy': 'same-origin',
        'Cache-Control': 'no-store',
      });
      res.end(data);
    });
  });
  return new Promise((r) => srv.listen(PORT, () => r(srv)));
}
async function servedWasmMd5() {
  const names = fs.readdirSync(currentDist).filter((n) => n.endsWith('_bg.wasm'));
  return new Promise((resolve) => {
    http.get(`${BASE}${names[0]}`, (res) => {
      const chunks = [];
      res.on('data', (c) => chunks.push(c));
      res.on('end', () => resolve(createHash('md5').update(Buffer.concat(chunks)).digest('hex')));
    });
  });
}
let currentDist = '';
const exe = process.env.PLAYWRIGHT_EXE || (process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell');
const L = (...a) => console.log(...a);
let fails = 0;
const ok = (name, cond, extra = '') => { L(cond ? '✓' : '✗ FAIL', name, extra); if (!cond) fails++; };
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const diagLines = (page, key) => page.evaluate((k) => {
  try {
    const raw = localStorage.getItem(k) || '[]';
    const v = JSON.parse(raw);
    return Array.isArray(v) ? v.map(String) : String(v).split('\n');
  } catch { return []; }
}, key);
async function listReady(page, timeout = 60000) {
  await page.waitForSelector('.list-item, .empty-state, .glass-search-trigger', { timeout }).catch(() => {});
  return page.evaluate(() => !!document.querySelector('.list-item, .empty-state, .glass-search-trigger'));
}
function makeZip(tag, memos) {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'mn-calib-'));
  const doc = { version: 2, memos };
  fs.writeFileSync(path.join(dir, 'memos.json'), JSON.stringify(doc));
  fs.writeFileSync(path.join(dir, 'manifest.json'), JSON.stringify({ version: 1, attachments: {} }));
  const zip = path.join(dir, `calib-${tag}.zip`);
  execSync(`cd ${dir} && python3 -c "import zipfile; z=zipfile.ZipFile('calib-${tag}.zip','w'); z.write('memos.json'); z.write('manifest.json'); z.close()"`);
  return zip;
}
const memoOf = (id, title) => ({
  id, title, pinned: false,
  createdAt: '2026-04-01T00:00:00.000Z', updatedAt: '2026-04-01T00:00:00.000Z',
  doc: [{ type: 'paragraph', children: [{ text: 'caliber body' }] }],
});
async function doImport(page, zipPath) {
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 10000 });
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import', { state: 'attached', timeout: 10000 });
  await page.setInputFiles('#file-import', zipPath);
  await page.waitForSelector('.backup-modal', { timeout: 10000 });
  await sleep(800);
  await page.click('.backup-modal .backup-btn.primary');
}
const bodyHas = (page, text) => page.evaluate((t) => document.body.innerText.includes(t), text);

async function bootPhase(profile, dist, tag, resetSW = false) {
  currentDist = dist;
  const srv = await serve(dist);
  const md5s = await servedWasmMd5();
  const local = createHash('md5').update(
    fs.readFileSync(path.join(dist, fs.readdirSync(dist).filter((n) => n.endsWith('_bg.wasm'))[0])),
  ).digest('hex');
  ok(`${tag} 服务身份 = 目标构建`, md5s === local, md5s.slice(0, 10));
  const ctx = await chromium.launchPersistentContext(profile, { executablePath: exe, args: ['--no-sandbox'] });
  const page = ctx.pages()[0] || (await ctx.newPage());
  await page.goto(BASE, { waitUntil: 'load' });
  if (resetSW) {
    // 段间换构建：上一构建的 SW（尤其现行构建的指纹缓存
    // SW）会控住首载、把旧资产喂给新构建——与救援层同
    // 动作注销 SW + 清 Cache Storage 后重进（IDB/OPFS/
    // localStorage 不动，本夹具测的是存储口径门，不是
    // SW 更新流——后者由 §22 探针与历次生产部署背书）。
    await page.evaluate(async () => {
      const rs = await navigator.serviceWorker.getRegistrations();
      await Promise.all(rs.map((r) => r.unregister()));
      const ks = await caches.keys();
      await Promise.all(ks.map((k) => caches.delete(k)));
    }).catch(() => {});
    await page.goto(BASE, { waitUntil: 'load' });
  }
  ok(`${tag} 列表就绪`, await listReady(page));
  await sleep(2500);
  return { srv, ctx, page };
}
async function endPhase({ srv, ctx }) {
  await ctx.close();
  srv.close();
  await sleep(600);
}

const profile = fs.mkdtempSync(path.join(os.tmpdir(), 'mn-calib-profile-'));

// ---------- P0 默认构建：IDB 种子存量 ----------
L('--- P0 默认构建全新开（IDB 存量） ---');
{
  const ph = await bootPhase(profile, defDist, 'P0');
  const diag = await diagLines(ph.page, 'moment_diag_v1');
  ok('P0 无 SQLITE 行（纯 IDB 构建）', !diag.some((l) => l.includes('SQLITE')), '');
  await doImport(ph.page, makeZip('s', [memoOf('cal-s', 'CALIBMARK-S')]));
  await ph.page.goto(BASE, { waitUntil: 'load' });
  await listReady(ph.page);
  await ph.page.waitForFunction(() => document.body.innerText.includes('CALIBMARK-S'), { timeout: 30000 }).catch(() => {});
  ok('P0 IDB 存量落盘（S 可见）', await bodyHas(ph.page, 'CALIBMARK-S'));
  await sleep(1500);
  await endPhase(ph);
}

// ---------- P1 旧 sqlite 构建：迁移 + 导入 A ----------
L('--- P1 旧 sqlite 构建（旧戳库落盘） ---');
let offP1 = 0;
{
  const ph = await bootPhase(profile, oldDist, 'P1', true);
  const diag = await diagLines(ph.page, 'moment_diag_v1');
  ok('P1 sqlite 构建真启动（backend mode 行在位）',
    diag.some((l) => l.includes('SQLITE backend mode')), '');
  ok('P1 池判定走默认池（IDB 存量在位）',
    diag.some((l) => l.includes('pool resolved: default')),
    diag.filter((l) => l.includes('pool resolved')).join(' | ') || 'no pool line');
  ok('P1 IDB 存量已迁入 SQLite（migrate ok）',
    diag.some((l) => /SQLITE migrate ok/.test(l)),
    diag.filter((l) => l.includes('migrate')).join(' | ') || 'no migrate lines');
  ok('P1 无 caliber gate 行（纪元前构建）',
    !diag.some((l) => l.includes('caliber gate')), '');
  await doImport(ph.page, makeZip('a', [memoOf('cal-a', 'CALIBMARK-A')]));
  await ph.page.goto(BASE, { waitUntil: 'load' });
  await listReady(ph.page);
  await ph.page.waitForFunction(() => document.body.innerText.includes('CALIBMARK-A'), { timeout: 30000 }).catch(() => {});
  ok('P1 导入 A 可见', await bodyHas(ph.page, 'CALIBMARK-A'));
  await sleep(1500);
  offP1 = (await diagLines(ph.page, 'moment_diag_v1')).length;
  await endPhase(ph);
}

// ---------- P2 默认构建：IDB 推进到 {A', B} ----------
L('--- P2 默认构建（IDB 单写推进、SQLite 冻结） ---');
{
  const ph = await bootPhase(profile, defDist, 'P2', true);
  await doImport(ph.page, makeZip('ab', [memoOf('cal-a', 'CALIBMARK-A2'), memoOf('cal-b', 'CALIBMARK-B')]));
  await ph.page.goto(BASE, { waitUntil: 'load' });
  await listReady(ph.page);
  await ph.page.waitForFunction(() => document.body.innerText.includes('CALIBMARK-B'), { timeout: 30000 }).catch(() => {});
  ok('P2 IDB 侧 A 改题可见', await bodyHas(ph.page, 'CALIBMARK-A2'));
  ok('P2 IDB 侧 B 可见', await bodyHas(ph.page, 'CALIBMARK-B'));
  await sleep(1500);
  await endPhase(ph);
}

// ---------- P3 新构建首启：口径恢复门 ----------
L('--- P3 新构建首启（判旧重迁） ---');
{
  const ph = await bootPhase(profile, newDist, 'P3', true);
  await ph.page.waitForFunction(() => document.body.innerText.includes('CALIBMARK-B'), { timeout: 30000 }).catch(() => {});
  await sleep(2000);
  const seg = (await diagLines(ph.page, 'moment_diag_v1')).slice(offP1);
  ok('P3 caliber gate 触发行在位',
    seg.some((l) => l.includes('caliber gate: pre-restore library epoch stale')),
    seg.filter((l) => l.includes('caliber')).join(' | ') || 'no caliber lines');
  ok('P3 gate 后真迁移（migrate ok）',
    seg.some((l) => /SQLITE migrate ok memos=2/.test(l)),
    seg.filter((l) => l.includes('migrate ok')).join(' | ') || 'no migrate ok');
  ok('P3 caliber gate 恢复行在位',
    seg.some((l) => l.includes('caliber gate recovered')),
    '');
  ok('P3 load source=sqlite memos=2',
    seg.some((l) => l.includes('load source=sqlite memos=2')),
    seg.filter((l) => l.includes('load source')).join(' | ') || 'no load line');
  ok('P3 列表见 B（IDB 新内容未丢）', await bodyHas(ph.page, 'CALIBMARK-B'));
  ok('P3 列表见 A 改题（读自 IDB 而非旧库）', await bodyHas(ph.page, 'CALIBMARK-A2'));
  ok('P3 列表不见旧题 A 本体（旧库未直读）',
    await ph.page.evaluate(() => !/CALIBMARK-A(?!2)/.test(document.body.innerText)));
  const offP3 = (await diagLines(ph.page, 'moment_diag_v1')).length;
  await endPhase(ph);

  // P3b 二启：纪元已盖，不得再触发；对账应 ok。
  const ph2 = await bootPhase(profile, newDist, 'P3b', true);
  await sleep(2500);
  const seg2 = (await diagLines(ph2.page, 'moment_diag_v1')).slice(offP3);
  ok('P3b 二启无新 caliber gate 行',
    !seg2.some((l) => l.includes('caliber gate')),
    seg2.filter((l) => l.includes('caliber')).join(' | ') || '');
  ok('P3b reconcile ok memos=2',
    seg2.some((l) => /SQLITE reconcile ok memos=2/.test(l)),
    seg2.filter((l) => l.includes('reconcile')).join(' | ') || 'no reconcile lines');
  ok('P3b 列表仍见 B', await bodyHas(ph2.page, 'CALIBMARK-B'));
  await endPhase(ph2);
}

// ---------- P4 默认构建：IDB 未被向下收敛 ----------
L('--- P4 默认构建（IDB 完整性终核） ---');
{
  const ph = await bootPhase(profile, defDist, 'P4', true);
  await ph.page.waitForFunction(() => document.body.innerText.includes('CALIBMARK-B'), { timeout: 30000 }).catch(() => {});
  ok('P4 IDB 中 B 仍在（未被旧库收敛删除）', await bodyHas(ph.page, 'CALIBMARK-B'));
  ok('P4 IDB 中 A 改题仍在', await bodyHas(ph.page, 'CALIBMARK-A2'));
  await endPhase(ph);
}

L(fails === 0 ? 'ALL PASS' : `FAILURES: ${fails}`);
process.exit(fails === 0 ? 0 : 1);
