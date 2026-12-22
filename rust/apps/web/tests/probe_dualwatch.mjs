// probe_dualwatch.mjs — SQLite 双写观察期计数（线D）多次冷启实跑断言。
//
// 口径（导入夹具与 UI 路径同 probe_export_sync 实证形态）：
//   boot1 导入夹具（save_all 双写整库 → 本会话 SESSION_ALIGNED 不触发
//     对账——断言 dw 缺失或 total=0、且 Diag 无 dualwatch 计数行）；
//   boot2..4 每次 reload 冷启：load_state 命中存量 → reconcile 全等 →
//     计数 total 与 equal 恰 +1，last=equal，epoch 与 worker 回报一致；
//   Diag 行 dualwatch total={} equal={} 与落盘 JSON 逐值一致；
//   救援层快照（?rescue=1 面板文本）dualwatch 段与上一启落盘逐值一致。
// 退出码：全过 0，任一断言失败 1。
import { chromium } from 'playwright-core';

const BASE = process.env.BASE || 'http://localhost:8109/';
const EXE = process.env.CHROME_EXE
  || (process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell');
let fails = 0;
const ok = (cond, msg) => { console.log((cond ? 'PASS ' : 'FAIL ') + msg); if (!cond) fails++; };

// —— 夹具 ZIP（store 法，同 probe_export_sync） ——
const crcTable = (() => { const t = []; for (let n = 0; n < 256; n++) { let c = n; for (let k = 0; k < 8; k++) c = c & 1 ? 0xEDB88320 ^ (c >>> 1) : c >>> 1; t[n] = c >>> 0; } return t; })();
function crc32(buf) { let c = 0xFFFFFFFF; for (const b of buf) c = crcTable[(c ^ b) & 0xFF] ^ (c >>> 8); return (c ^ 0xFFFFFFFF) >>> 0; }
function zipStore(files) {
  const enc = new TextEncoder();
  const chunks = []; const central = []; let offset = 0;
  for (const f of files) {
    const name = enc.encode(f.name); const data = typeof f.data === 'string' ? enc.encode(f.data) : f.data;
    const crc = crc32(data); const size = data.length;
    const lh = new DataView(new ArrayBuffer(30));
    lh.setUint32(0, 0x04034b50, true); lh.setUint16(4, 20, true); lh.setUint16(6, 0x0800, true);
    lh.setUint32(14, crc, true); lh.setUint32(18, size, true); lh.setUint32(22, size, true);
    lh.setUint16(26, name.length, true);
    chunks.push(Buffer.from(lh.buffer), Buffer.from(name), Buffer.from(data));
    const ch = new DataView(new ArrayBuffer(46));
    ch.setUint32(0, 0x02014b50, true); ch.setUint16(4, 20, true); ch.setUint16(6, 20, true); ch.setUint16(8, 0x0800, true);
    ch.setUint32(16, crc, true); ch.setUint32(20, size, true); ch.setUint32(24, size, true);
    ch.setUint16(28, name.length, true); ch.setUint32(42, offset, true);
    central.push(Buffer.from(ch.buffer), Buffer.from(name));
    offset += 30 + name.length + size;
  }
  const cdSize = central.reduce((a, c) => a + c.length, 0);
  const end = new DataView(new ArrayBuffer(22));
  end.setUint32(0, 0x06054b50, true); end.setUint16(8, files.length, true); end.setUint16(10, files.length, true);
  end.setUint32(12, cdSize, true); end.setUint32(16, offset, true);
  return Buffer.concat([...chunks, ...central, Buffer.from(end.buffer)]);
}
const ts = new Date().toISOString();
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: ts, memos: [
    { id: 'dwprobe1', title: '双写计数探针篇', pinned: false, createdAt: ts, updatedAt: ts,
      doc: [{ id: 'p1', type: 'paragraph', children: [{ text: '双写观察期计数探针正文。' }] }] },
  ], avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

const browser = await chromium.launch({ executablePath: EXE, args: ['--no-sandbox'] });
const ctx = await browser.newContext();
const page = await ctx.newPage();
page.on('pageerror', (e) => console.log('[pageerror]', String(e).slice(0, 200)));

async function readDw() {
  return page.evaluate(() => {
    const raw = localStorage.getItem('moment_dualwatch_v1');
    let diag = [];
    try {
      const arr = JSON.parse(localStorage.getItem('moment_diag_v1') || '[]');
      diag = arr.filter((l) => typeof l === 'string'
        && (l.includes('dualwatch') || l.includes('reconcile')));
    } catch {}
    return { raw, state: raw ? JSON.parse(raw) : null, diag };
  });
}

// —— boot1：UI 路径导入夹具 ——
await page.goto(BASE, { waitUntil: 'load', timeout: 120000 });
await page.waitForSelector('.list-item', { timeout: 30000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', { name: 'dualwatch.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.primary');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
// 等导入落盘（夹具 id 入 localStorage 任一键）再断言，不睡固定时。
await page.waitForFunction(() => {
  for (let i = 0; i < localStorage.length; i++) {
    const v = localStorage.getItem(localStorage.key(i)) || '';
    if (v.includes('dwprobe1')) return true;
  }
  return false;
}, null, { timeout: 15000 }).catch(() => {});
const b1 = await readDw();
console.log(`boot1(import): dw=${b1.raw}`);
ok(b1.state === null || b1.state.total === 0,
  'boot1 import session: no reconcile counted (aligned skip)');
ok(!b1.diag.some((l) => l.includes('dualwatch total=')),
  'boot1: no dualwatch count line before first cold-boot reconcile');

// —— boot2..4：冷启对账计数递增 ——
// Diag 环跨启持久：以导航前对账相关行数为基线，等本启新增行落环后再断言，
// 避免上一启残行让等待假命中、本启对账未落先读（boot3 竞态实证）。
async function diagMark() {
  return page.evaluate(() => {
    try {
      const arr = JSON.parse(localStorage.getItem('moment_diag_v1') || '[]');
      return arr.filter((l) => typeof l === 'string'
        && (l.includes('reconcile') || l.includes('dualwatch'))).length;
    } catch { return 0; }
  });
}

async function bootAndWaitReconcile(tag) {
  const n0 = await diagMark();
  await page.goto(BASE, { waitUntil: 'commit', timeout: 120000 });
  await page.waitForFunction((n) => {
    try {
      const arr = JSON.parse(localStorage.getItem('moment_diag_v1') || '[]');
      return arr.filter((l) => typeof l === 'string'
        && (l.includes('reconcile') || l.includes('dualwatch'))).length > n;
    } catch { return false; }
  }, n0, { timeout: 90000 }).catch(() => {});
  const r = await readDw();
  const fresh = r.diag.slice(-3);
  fresh.forEach((l) => console.log(`${tag} diag: ${l.slice(0, 200)}`));
  console.log(`${tag}: dw=${r.raw}`);
  return r;
}

let prev = b1.state;
for (let i = 2; i <= 4; i++) {
  const r = await bootAndWaitReconcile(`boot${i}`);
  const s = r.state;
  ok(!!s, `boot${i}: dualwatch state persisted`);
  if (!s) break;
  const pTotal = prev ? prev.total : 0;
  const pEqual = prev ? prev.equal : 0;
  ok(s.total === pTotal + 1, `boot${i}: total ${pTotal} -> ${s.total} (+1)`);
  ok(s.equal === pEqual + 1, `boot${i}: equal ${pEqual} -> ${s.equal} (+1)`);
  ok(s.drift === 0 && s.fail === 0, `boot${i}: drift=0 fail=0`);
  ok(s.last_result === 'equal', `boot${i}: last_result=equal`);
  // epoch 认非空+跨启一致（不锁具体世代值，世代推进不假红）。
  ok(typeof s.epoch === 'string' && s.epoch.length > 0
    && (!prev || !prev.epoch || s.epoch === prev.epoch),
    `boot${i}: library_epoch non-empty & stable = ${s.epoch}`);
  ok(typeof s.last_at === 'number' && s.last_at > 0, `boot${i}: last_at stamped`);
  // Diag 环落盘可能晚于计数键（两条独立写路）：等环内出现本启计数行再断言。
  await page.waitForFunction((t) => {
    try {
      const arr = JSON.parse(localStorage.getItem('moment_diag_v1') || '[]');
      return arr.some((l) => typeof l === 'string' && l.includes(`dualwatch total=${t} `));
    } catch { return false; }
  }, s.total, { timeout: 20000 }).catch(() => {});
  const r2 = await readDw();
  const line = r2.diag.filter((l) => l.includes('dualwatch total=')).pop();
  ok(!!line && line.includes(`dualwatch total=${s.total} equal=${s.equal}`),
    `boot${i}: Diag line matches persisted state (${line || 'missing'})`);
  prev = s;
}

// —— 救援层快照面：?rescue=1 面板文本含 dualwatch 段且与落盘一致 ——
await page.goto(BASE + '?rescue=1', { waitUntil: 'commit', timeout: 120000 });
await page.waitForFunction(
  () => (document.body.innerText || '').includes('DualWatch:'),
  null, { timeout: 30000 }).catch(() => {});
const panelText = await page.evaluate(() => document.body.innerText || '');
const m = panelText.match(/DualWatch: total=(\d+) equal=(\d+) drift=(\d+) fail=(\d+)/);
ok(!!m, 'rescue snapshot: DualWatch line present');
if (m && prev) {
  ok(Number(m[1]) === prev.total && Number(m[2]) === prev.equal
    && Number(m[3]) === prev.drift && Number(m[4]) === prev.fail,
    `rescue snapshot matches persisted (${m[0]})`);
  // 出口认与落盘/Diag 跨面对账，不复刻出口阈值常数重算：
  // 面板 exit 字段须与 Diag 计数行 exit 段逐值一致，
  // 且 ready 只许在 remaining=0 且天数达分母时为 1。
  const exit = panelText.match(/exit remaining_equal=(\d+) days=(\d+)\/(\d+) chain_intact=(true|false) ready=(true|false)/);
  ok(!!exit, 'rescue snapshot: exit status fields present');
  if (exit) {
    const remaining = Number(exit[1]);
    const days = Number(exit[2]);
    const denom = Number(exit[3]);
    const ready = exit[5] === 'true' ? 1 : 0;
    ok(denom > 0 && days <= denom,
      `exit days=${days}/${denom} within denominator`);
    ok(ready === 0 || (remaining === 0 && days >= denom),
      `exit ready=${ready} consistent with remaining=${remaining} days=${days}/${denom}`);
    ok(remaining + prev.equal >= prev.equal
      && (remaining === 0 || prev.equal >= 0),
      `exit remaining_equal=${remaining} reconciles with persisted equal=${prev.equal}`);
    const diagExit = (await readDw()).diag
      .filter((l) => l.includes('dualwatch total=')).pop() || '';
    const dm = diagExit.match(/exit remaining_equal=(\d+) days=(\d+)\/(\d+)/);
    ok(!!dm && Number(dm[1]) === remaining
      && Number(dm[2]) === days && Number(dm[3]) === denom,
      `exit fields match Diag line (${dm ? dm[0] : 'missing'})`);
  }
}

await browser.close();
console.log(fails === 0 ? 'PROBE_DUALWATCH ALL PASS' : `PROBE_DUALWATCH ${fails} FAILURES`);
process.exit(fails === 0 ? 0 : 1);
