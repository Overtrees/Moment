// 批五线上复验：hashtag 全链（导入 → 胶囊去 # 呈现 → 点击臂 → Enter 臂 → 搜索双形态 + 负对照）
// 用法：node probe_live_b5_hashtag.mjs [base]
import { chromium } from 'playwright-core';

const base = process.argv[2] || 'https://canopies-moment.pages.dev/';
const exe = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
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
const memoOf = (id, title, text) => ({ id, title, pinned: false, createdAt: TS, updatedAt: TS, doc: [{ id: id + '-p1', type: 'paragraph', children: [{ text }] }] });
const FIXTURE = [memoOf('fx-tag', '链探针标签篇', '#旅行日记 正文甲'), memoOf('fx-plain', '链探针对照篇', '正文乙')];
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 160)));
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });

// ---------- 导入夹具 ----------
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', { name: 'b5_hashtag_fixture.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
ok('夹具导入成功', true);
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
await page.waitForFunction(() => document.body.innerText.includes('链探针标签篇'), null, { timeout: 10000 });

// ---------- 胶囊去 # 呈现 ----------
const tagInfo = await page.evaluate(() => {
  const cards = [...document.querySelectorAll('.list-item')];
  const find = (t) => cards.find((c) => c.innerText.includes(t));
  const tags = (c) => (c ? [...c.querySelectorAll('.item-tag')].map((e) => e.innerText.trim()) : null);
  return { tagged: tags(find('链探针标签篇')), plain: tags(find('链探针对照篇')) };
});
L('胶囊实读', JSON.stringify(tagInfo));
ok('标签篇胶囊 = [旅行日记]（无 #）', JSON.stringify(tagInfo.tagged) === JSON.stringify(['旅行日记']));
ok('对照篇无胶囊（负对照）', Array.isArray(tagInfo.plain) && tagInfo.plain.length === 0);

// ---------- 编辑器双臂 ----------
async function openMemo(title) {
  await page.evaluate((t) => {
    const c = [...document.querySelectorAll('.list-item')].find((x) => x.innerText.includes(t));
    c?.click();
  }, title);
  await page.waitForSelector('[contenteditable="true"]', { timeout: 10000 });
  await page.waitForTimeout(600);
}
async function paraText() {
  return page.evaluate(() => {
    const ed = document.querySelector('[contenteditable="true"]');
    const p = ed?.querySelector('p, [data-block-type="paragraph"], .block');
    return (p?.innerText ?? ed?.innerText ?? '').trim();
  });
}
// Enter 臂（标签篇段落）
await openMemo('链探针标签篇');
await page.click('[contenteditable="true"] p, [contenteditable="true"]');
await page.keyboard.press('End');
await page.keyboard.type('/');
await page.waitForSelector('.slash-panel .slash-row', { timeout: 8000 });
const rowCount = await page.evaluate(() => document.querySelectorAll('.slash-row').length);
ok('斜杠面板 23 行', rowCount === 23, `rows=${rowCount}`);
await page.keyboard.type('标签');
await page.waitForTimeout(500);
const firstAct = await page.evaluate(() => document.querySelector('.slash-row')?.dataset?.act ?? '');
ok('过滤后首行 = hashtag', firstAct === 'hashtag', `act=${firstAct}`);
await page.keyboard.press('Enter');
await page.waitForTimeout(700);
const t1 = await paraText();
L('Enter 臂后段落', JSON.stringify(t1));
ok('Enter 臂插入 # 且令牌消费', t1.includes('正文甲#') && !t1.includes('/') && !t1.includes('标签'), t1);
await page.keyboard.press('Escape');
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
await page.waitForFunction(() => document.body.innerText.includes('链探针对照篇'), null, { timeout: 10000 });

// 点击臂（对照篇段落）
await openMemo('链探针对照篇');
await page.click('[contenteditable="true"] p, [contenteditable="true"]');
await page.keyboard.press('End');
await page.keyboard.type('/');
await page.waitForSelector('.slash-panel .slash-row[data-act="hashtag"]', { timeout: 8000 });
await page.click('.slash-panel .slash-row[data-act="hashtag"]');
await page.waitForTimeout(700);
const t2 = await paraText();
L('点击臂后段落', JSON.stringify(t2));
ok('点击臂插入 #', t2.includes('正文乙#') && !t2.includes('/'), t2);
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });

// ---------- 搜索双形态 ----------
await page.click('.glass-search-trigger');
await page.waitForTimeout(600);
const searchInput = page.locator('input:visible').first();
await searchInput.waitFor({ timeout: 8000 });
async function searchTitles(q) {
  await searchInput.fill(q);
  await page.waitForTimeout(1200);
  return page.evaluate(() => [...document.querySelectorAll('.list-item')].map((c) => c.innerText));
}
const r1 = await searchTitles('旅行日记');
ok('裸值搜索命中标签篇', r1.some((t) => t.includes('链探针标签篇')), `n=${r1.length}`);
const r2 = await searchTitles('#旅行日记');
ok('# 值搜索命中标签篇', r2.some((t) => t.includes('链探针标签篇')), `n=${r2.length}`);
ok('# 值搜索不命中对照篇（负对照）', !r2.some((t) => t.includes('链探针对照篇')), `n=${r2.length}`);

await browser.close();
L(fails === 0 ? 'HASHTAG-CHAIN ALL PASS' : `HASHTAG-CHAIN FAILURES: ${fails}`);
process.exit(fails === 0 ? 0 : 1);
