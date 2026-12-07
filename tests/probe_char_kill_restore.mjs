// 特征探针（Phase 0 线 B）：保存后杀页恢复。
// 既有覆盖：smoke w2 reload 保编辑 + 待办态、
// probe_drag_sort 落盘重开序一致、probe_bridge_kill 杀
// Worker 后保存有界失败。缺口：编辑页会话面——普通段改字
// 落盘后刷新恢复、MD 提交后刷新呈渲染态、AL-5 未提交源码
// 刷新后内容与状态（会话旗不落盘、源码逐键同步模型但落
// 盘点为提交/离页/后续 op，plan_web_md_bistate_core
// §2.2 登记暴露面）、标题改字刷新恢复。本探针以 Diag
// save_memo 成功行作落盘判据（轮询等行落盘，非固定睡眠
// 猜时序），刷新走 page.reload 真杀页。
// 用法：node probe_char_kill_restore.mjs [base]
import { chromium } from 'playwright-core';

const base = process.argv[2] || 'http://localhost:8096/';
const exe = process.env.CHROME || (process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell');
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const L = (...a) => console.log(...a);
let fails = 0;
const ok = (name, cond, extra = '') => { L(cond ? '✓' : '✗ FAIL', name, extra); if (!cond) fails++; };

const crcTable = (() => { const t = []; for (let n = 0; n < 256; n++) { let c = n; for (let k = 0; k < 8; k++) c = c & 1 ? 0xEDB88320 ^ (c >>> 1) : c >>> 1; t[n] = c >>> 0; } return t; })();
function crc32(buf) { let c = 0xFFFFFFFF; for (const b of buf) c = crcTable[(c ^ b) & 0xFF] ^ (c >>> 8); return (c ^ 0xFFFFFFFF) >>> 0; }
function zipStore(files) {
  const enc = new TextEncoder(); const chunks = []; const central = []; let offset = 0;
  for (const f of files) {
    const name = enc.encode(f.name); const data = typeof f.data === 'string' ? enc.encode(f.data) : f.data;
    const crc = crc32(data); const size = data.length;
    const lh = new DataView(new ArrayBuffer(30));
    lh.setUint32(0, 0x04034b50, true); lh.setUint16(4, 20, true); lh.setUint16(6, 0x0800, true);
    lh.setUint32(14, crc, true); lh.setUint32(18, size, true); lh.setUint32(22, size, true); lh.setUint16(26, name.length, true);
    chunks.push(Buffer.from(lh.buffer), Buffer.from(name), Buffer.from(data));
    const ch = new DataView(new ArrayBuffer(46));
    ch.setUint32(0, 0x02014b50, true); ch.setUint16(4, 20, true); ch.setUint16(6, 20, true); ch.setUint16(8, 0x0800, true);
    ch.setUint32(16, crc, true); ch.setUint32(20, size, true); ch.setUint32(24, size, true); ch.setUint16(28, name.length, true); ch.setUint32(42, offset, true);
    central.push(Buffer.from(ch.buffer), Buffer.from(name)); offset += 30 + name.length + size;
  }
  const cdSize = central.reduce((a, c) => a + c.length, 0);
  const end = new DataView(new ArrayBuffer(22));
  end.setUint32(0, 0x06054b50, true); end.setUint16(8, files.length, true); end.setUint16(10, files.length, true);
  end.setUint32(12, cdSize, true); end.setUint32(16, offset, true);
  return Buffer.concat([...chunks, ...central, Buffer.from(end.buffer)]);
}

const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const memoOf = (id, title, doc) => ({ id, title, pinned: false, createdAt: TS, updatedAt: TS, doc });
const FIXTURE = [
  memoOf('kr-plain', '普通恢复篇', [para('kr-p1', '恢复段落甲'), para('kr-p2', '恢复段落乙'), para('kr-t1', '')]),
  memoOf('kr-md', '双态恢复篇', [para('kr-h', '# 恢复标题'), para('kr-p3', '恢复段落丙'), para('kr-t2', '')]),
  memoOf('kr-uncommit', '未提交篇', [para('kr-h2', '# 未提交标题'), para('kr-p4', '恢复段落丁'), para('kr-t3', '')]),
];
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 160)));
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
await page.setInputFiles('#file-import', { name: 'char_kill_restore.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 15000 });
await page.click('.backup-modal .backup-btn.secondary');
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
ok('夹具导入成功', true);

const openMemo = async (id) => {
  await page.goto(base + '?open=' + id, { waitUntil: 'load' });
  await page.waitForSelector('.editor-body [data-bid], .editor-body .md-hit', { timeout: 30000 });
  await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
  await page.waitForTimeout(700);
};
const reloadEditor = async () => {
  await page.reload({ waitUntil: 'load' });
  await page.waitForSelector('.editor-body [data-bid], .editor-body .md-hit', { timeout: 30000 });
  await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
  await page.waitForTimeout(800);
};
const diagSaveCount = () => page.evaluate(() => {
  try {
    return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]')
      .filter((l) => l.includes('save_memo ok') || l.includes('save_memo upserted')).length;
  } catch { return -1; }
});
// 等下一次落盘成功行出现（Diag 1s 节流合并写，轮询上限 15s）。
const waitNextSave = async (before) => {
  const t0 = Date.now();
  while (Date.now() - t0 < 15000) {
    if ((await diagSaveCount()) > before) return true;
    await page.waitForTimeout(300);
  }
  return false;
};
const blockText = (bid) => page.evaluate((b) =>
  document.querySelector(`[data-bid="${b}"]`)?.textContent ?? null, bid);
const hitText = (bid) => page.evaluate((b) => {
  const h = [...document.querySelectorAll('.editor-body .md-hit')]
    .find((e) => (e.dataset.bids || '').split(',').includes(b));
  return h ? h.textContent : null;
}, bid);

// ---------- 普通段改字落盘 → 杀页 → 内容恢复 ----------
await openMemo('kr-plain');
{
  const saves = await diagSaveCount();
  await page.click('[data-bid="kr-p1"]');
  await page.waitForTimeout(500);
  await page.keyboard.press('End');
  await page.keyboard.type('改');
  const saved = await waitNextSave(saves);
  ok('普通段改字触发落盘（Diag save_memo 成功行）', saved);
  await reloadEditor();
  const t = await blockText('kr-p1');
  ok('杀页恢复：普通段改字内容在位', t === '恢复段落甲改', JSON.stringify(t));
}

// ---------- 标题改字落盘 → 杀页 → 标题恢复 ----------
{
  const saves = await diagSaveCount();
  const titleInput = page.locator('.editor-title-input');
  await titleInput.click();
  await page.waitForTimeout(500);
  await page.keyboard.press('End');
  await page.keyboard.type('改');
  await page.waitForTimeout(600);
  const valBefore = await page.evaluate(() => document.querySelector('.editor-title-input')?.value);
  ok('标题改字先落输入框', valBefore === '普通恢复篇改', JSON.stringify(valBefore));
  await page.click('[data-bid="kr-p2"]'); // 失焦触发标题落盘路径
  await page.waitForTimeout(600);
  const saved = await waitNextSave(saves);
  ok('标题改字触发落盘', saved);
  await reloadEditor();
  const val = await page.evaluate(() => document.querySelector('.editor-title-input')?.value);
  ok('杀页恢复：标题改字在位', val === '普通恢复篇改', JSON.stringify(val));
}

// ---------- MD 提交落盘 → 杀页 → 渲染态恢复 ----------
await openMemo('kr-md');
{
  const saves = await diagSaveCount();
  const box = await page.evaluate(() => {
    const h = document.querySelector('.md-hit[data-bids="kr-h"]');
    const r = h.getBoundingClientRect();
    return { x: r.left + 60, y: r.top + r.height * 0.3 };
  });
  await page.mouse.click(box.x, box.y);
  await page.waitForFunction(() => document.querySelector('[data-btype="mdsrc"]')?.dataset.bid === 'kr-h',
    null, { timeout: 10000 }).catch(() => {});
  await page.waitForTimeout(500);
  await page.keyboard.type('改');
  await page.waitForTimeout(500);
  await page.keyboard.press('Enter');
  await page.waitForTimeout(700);
  const saved = await waitNextSave(saves);
  ok('MD 回车提交触发落盘', saved);
  await reloadEditor();
  const t = await hitText('kr-h');
  const mdsrc = await page.evaluate(() => !!document.querySelector('[data-btype="mdsrc"]'));
  ok('杀页恢复：MD 提交内容呈渲染态（会话旗不落盘）',
    t === '恢复标题改' && !mdsrc, JSON.stringify({ t, mdsrc }));
}

// ---------- AL-5 未提交源码 → 杀页 → 内容与状态 ----------
await openMemo('kr-uncommit');
{
  const box = await page.evaluate(() => {
    const h = document.querySelector('.md-hit[data-bids="kr-h2"]');
    const r = h.getBoundingClientRect();
    return { x: r.left + 60, y: r.top + r.height * 0.3 };
  });
  await page.mouse.click(box.x, box.y);
  await page.waitForFunction(() => document.querySelector('[data-btype="mdsrc"]')?.dataset.bid === 'kr-h2',
    null, { timeout: 10000 }).catch(() => {});
  await page.waitForTimeout(500);
  await page.keyboard.type('未提交');
  await page.waitForTimeout(2500); // 给任何自动落盘留窗；不回车、不离页
  await reloadEditor();
  const t = await hitText('kr-h2');
  const mdsrc = await page.evaluate(() => {
    const el = document.querySelector('[data-btype="mdsrc"]');
    return el ? el.innerText : null;
  });
  ok('AL-5 未提交源码杀页后内容不丢（呈渲染态）',
    t === '未提交标题未提交' && mdsrc === null, JSON.stringify({ t, mdsrc }));
}

await browser.close();
L(fails === 0 ? 'ALL PASS' : `PROBE FAILURES: ${fails}`);
process.exit(fails === 0 ? 0 : 1);
