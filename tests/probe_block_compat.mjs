// 探针（真块型兼容批 W4，plan_web_native_block_compat §3.6）：
// 夹具 ZIP（与 core 契约测试 block_compat.rs 同一样本：真
// codeBlock/callout 五变体/start=3 嵌套列表 + 存量 MD 源
// 段落篇）导入 → 逐篇打开核三类块呈现（§1.2/1.3 三臂形态）
// tree Chromium 口径。用法：node probe_block_compat.mjs [base]
import { chromium } from 'playwright-core';
import { makeChecker } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
const base = process.argv[2] || 'http://localhost:8096/';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });

const chk = makeChecker();
const ok = chk.ok;
const L = chk.L;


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
  const end = new DataView(new ArrayBuffer(22)); end.setUint32(0, 0x06054b50, true); end.setUint16(8, files.length, true); end.setUint16(10, files.length, true);
  end.setUint32(12, cdSize, true); end.setUint32(16, offset, true);
  return Buffer.concat([...chunks, ...central, Buffer.from(end.buffer)]);
}

const ts = new Date().toISOString();
const memo = (id, title, doc) => ({ id, title, pinned: false, createdAt: ts, updatedAt: ts, doc });
const trueDoc = [
  { type: 'paragraph', id: 'p-intro', children: [{ text: '开头' }, { text: '加粗', bold: true }, { text: '段落' }] },
  { type: 'codeBlock', id: 'b-code', children: [{ text: 'fn main() {\n' }, { text: 'let s = "``";', code: true }, { text: '\n}' }] },
  { type: 'callout', id: 'b-note', calloutType: 'note', children: [{ text: '提示一' }] },
  { type: 'callout', id: 'b-warning', calloutType: 'warning', children: [{ text: '提示二' }] },
  { type: 'callout', id: 'b-tip', calloutType: 'tip', children: [{ text: '提示三' }] },
  { type: 'callout', id: 'b-important', calloutType: 'important', children: [{ text: '提示四' }] },
  { type: 'callout', id: 'b-caution', calloutType: 'caution', children: [{ text: '提示五' }] },
  { type: 'numbered-list', id: 'b-num', attrs: { start: 3 }, children: [
    { type: 'list-item', id: 'b-num-1', children: [{ text: '第三项' }] },
    { type: 'list-item', id: 'b-num-2', children: [
      { text: '第四项' },
      { type: 'bulleted-list', id: 'b-num-2-sub', children: [
        { type: 'list-item', id: 'b-num-2-sub-1', children: [{ text: '嵌套子项' }] },
      ] },
    ] },
  ] },
  { type: 'bulleted-list', id: 'b-bul', children: [
    { type: 'list-item', id: 'b-bul-1', children: [
      { text: '父项' }, { text: '粗体', bold: true },
      { type: 'link', url: 'https://example.com', children: [{ text: '链接' }] },
    ] },
    { type: 'list-item', id: 'b-bul-2', children: [{ text: '次项' }] },
  ] },
  { type: 'paragraph', id: 'p-editable', children: [{ text: '可编辑段落' }] },
];
const stockDoc = [
  { type: 'paragraph', id: 's-code', children: [{ text: '```\nlet x = 1;\n```' }] },
  { type: 'paragraph', id: 's-callout', children: [{ text: '> [!WARNING]\n> 小心' }] },
  { type: 'paragraph', id: 's-bul', children: [{ text: '- 甲\n- 乙' }] },
  { type: 'paragraph', id: 's-num', children: [{ text: '1. 甲\n2. 乙' }] },
];
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: ts, memos: [
    memo('bc-true', '真块型夹具', trueDoc),
    memo('bc-stock', '存量源段落', stockDoc),
  ], avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true, acceptDownloads: true });
const page = await ctx.newPage();
const errors = [];
page.on('pageerror', (e) => errors.push(String(e)));
await page.addInitScript(() => {
  window.__blobs = [];
  const oc = URL.createObjectURL.bind(URL);
  URL.createObjectURL = (b) => { try { window.__blobs.push(b); } catch (e) {} return oc(b); };
});

// 导入夹具
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', { name: 'block_compat.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
ok('fixture imported', true);

// 打开真块型篇 → 三臂呈现
await page.goto(base + '?open=bc-true', { waitUntil: 'load' });
await page.waitForSelector('.editor-body [data-bid]', { timeout: 15000 });
await page.waitForTimeout(900);
const callouts = await page.$$eval('.editor-body .callout', (els) => els.map((e) => e.className));
ok('five callouts rendered', callouts.length === 5, callouts.join(','));
ok('warning variant class', callouts.some((c) => c.includes('callout-warning')));
const calloutTitle = await page.$eval('.editor-body .callout-warning .callout-title', (e) => e.innerText).catch(() => '');
ok('callout header title present', calloutTitle.length > 0, calloutTitle);
const codeInEditor = await page.$eval('.editor-body .blk-code', (e) => e.innerText).catch(() => '');
ok('code block rendered with runs text', codeInEditor.includes('fn main()') && codeInEditor.includes('let s = "``";'), JSON.stringify(codeInEditor.slice(0, 40)));
const markers = await page.$$eval('.editor-body .list-marker', (els) => els.map((e) => e.innerText.trim()));
ok('numbered list starts at 3', markers.includes('3.') && markers.includes('4.'), markers.join(','));
const bodyText = await page.evaluate(() => document.querySelector('.editor-body')?.innerText || '');
ok('nested item rendered', bodyText.includes('嵌套子项'));
// 内联 runs 无损保留：编辑面以标记面呈现（粗体面/链接
// 面），文本与链接目标逐字在位；字面往返由下方 MD
// 导出断言锁（**粗体**/[链接](url)）。
const itemRuns = await page.evaluate(() => {
  const el = [...document.querySelectorAll('.editor-body .ed-line')].find((e) => e.innerText.includes('父项'));
  if (!el) return {};
  return {
    text: el.innerText,
    strong: el.querySelector('strong')?.innerText || '',
    href: el.querySelector('a')?.getAttribute('href') || '',
    linkText: el.querySelector('a')?.innerText || '',
  };
});
ok('inline runs preserved as mark faces',
  itemRuns.text?.includes('父项粗体链接') && itemRuns.strong === '粗体'
  && itemRuns.href === 'https://example.com' && itemRuns.linkText === '链接',
  JSON.stringify(itemRuns));

// 斜杠插入 callout（原子化裁定：段内有文落行内原子
// 同行混排，原段文本保真不被吞、真型 callout 不增）
await page.click('.editor-body .ed-line:has-text("可编辑段落")');
await page.keyboard.press('End');
await page.keyboard.type('/');
await page.waitForSelector('.slash-panel .slash-row', { timeout: 8000 });
await page.click('.slash-panel .slash-row[data-act="callout"]');
await page.waitForTimeout(500);
const calloutAtom = await page.evaluate(() => {
  const host = document.querySelector('[data-bid="p-editable"]');
  return {
    trueCallouts: document.querySelectorAll('.editor-body .callout').length,
    atomText: host?.querySelector('.mn-atom-callout')?.innerText || '',
    hostText: host?.innerText || '',
  };
});
ok('slash callout inserts atom, true callouts unchanged',
  calloutAtom.trueCallouts === 5 && calloutAtom.atomText.length > 0, JSON.stringify(calloutAtom));
ok('slash callout keeps paragraph text',
  calloutAtom.hostText.includes('可编辑段落'), calloutAtom.hostText.slice(0, 60));

// G2：列表项斜杠插入 codeBlock（原子同行落项内，项
// 文本保真、列表行数不变）
await page.click('.editor-body .list-wrap .ed-line:has-text("次项")');
await page.keyboard.press('End');
await page.keyboard.type('/');
await page.waitForSelector('.slash-panel .slash-row', { timeout: 8000 });
await page.click('.slash-panel .slash-row[data-act="codeBlock"]');
await page.waitForTimeout(500);
const itemCode = await page.evaluate(() => {
  const item = document.querySelector('[data-bid="b-bul-2"]');
  const wraps = [...document.querySelectorAll('.editor-body .list-wrap')];
  return {
    atomText: item?.querySelector('.mn-atom-code')?.innerText || '',
    itemText: item?.innerText || '',
    rows: wraps.map((w) => w.querySelectorAll('.list-row').length).join(','),
  };
});
ok('item slash code inserts code atom in item',
  itemCode.atomText === 'code' && itemCode.itemText.includes('次项'), JSON.stringify(itemCode));
ok('source list rows unchanged after atom insert',
  itemCode.rows.split(',').every((r) => r === '2'), itemCode.rows);

// MD 导出（G3）：围栏/变体头/start
await page.click('.editor-fab.right');
await page.waitForSelector('.editor-menu-panel', { timeout: 8000 });
await page.locator('.editor-menu-panel .menu-item', { hasText: '导出' }).first().click();
await page.waitForSelector('.editor-export-panel', { timeout: 8000 });
await page.waitForTimeout(400);
await page.click('[data-export-format="markdown"]');
// 导出子面板（形态/压缩选项）确认后才产出文件
await page.waitForSelector('.export-go', { timeout: 8000 });
await page.click('.export-go');
await page.waitForTimeout(1800);
const md = await page.evaluate(async () => {
  const b = window.__blobs[window.__blobs.length - 1];
  return b ? await b.text() : '';
});
ok('md export has fenced code block', md.includes('```\nfn main() {') && md.includes('let s = "``";'), md.slice(0, 120).replace(/\n/g, '␤'));
ok('md export has variant header', md.includes('> [!WARNING]') && md.includes('> 提示二'));
ok('md export keeps list start', md.includes('3. 第三项') && md.includes('4. 第四项'));
ok('md export round-trips inline runs', md.includes('**粗体**') && md.includes('[链接](https://example.com)'), md.slice(0, 200).replace(/\n/g, '␤'));
ok('md export keeps paragraph text with callout atom seed',
  md.includes('可编辑段落') && md.includes(calloutAtom.atomText), md.slice(0, 200).replace(/\n/g, '␤'));
ok('md export has item code atom', md.includes('次项`code`'), md.slice(0, 200).replace(/\n/g, '␤'));

// 存量源段落篇：预览不回归（仍是段落 + MD 预览，非真型块）
await page.goto(base + '?open=bc-stock', { waitUntil: 'load' });
await page.waitForSelector('.editor-body [data-bid]', { timeout: 15000 });
await page.waitForTimeout(900);
const stockText = await page.evaluate(() => document.querySelector('.editor-body')?.innerText || '');
ok('stock code source previews as code', stockText.includes('let x = 1;'));
ok('stock list source previews items', stockText.includes('甲') && stockText.includes('乙'));
// 真型块的选择器面须排除 MD 预览内部渲染（源段落的 callout
// 预览同样产 .callout 标记，属预览形态、非块类型）。
const stockTrueBlocks = await page.evaluate(() => {
  const inPreview = (e) => !!e.closest('.md-preview');
  const codes = [...document.querySelectorAll('.editor-body .blk-code')].filter((e) => !inPreview(e));
  const callouts = [...document.querySelectorAll('.editor-body .callout')].filter((e) => !inPreview(e));
  return codes.length + callouts.length;
});
ok('stock paragraphs stay source form (no true blocks)', stockTrueBlocks === 0, String(stockTrueBlocks));

ok('no pageerror', errors.length === 0, errors.slice(0, 2).join(' | '));
L(chk.fails === 0 ? 'ALL PASS' : `FAILURES: ${chk.fails}`);
await browser.close();
process.exit(chk.fails === 0 ? 0 : 1);
