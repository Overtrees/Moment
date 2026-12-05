// 专用探针：行内派生涂装（web-editor-text-run S1）。
// 病史：Web 正文面 hashtag 恒字面无胶囊（卡面有、正文
// 无，两路从未同源）；高亮靠 JS input 事件就地包元素
// 成形（realtimeHighlight），成形依赖事件时机、与渲染
// 派生双路并存。S1 根治：core tag_spans 文法单点 +
// inlines_to_editor_html_painted 涂装派生（段落初始
// HTML 与 inputSync 后 __mnPaint 重涂共用），事件路
// 退役。本探针锁：键入成胶囊/成高亮、分段存量初始涂
// 装、负对照不成形、涂装不入模型（往返字面恒等）、
// 重进再派生。
// 断言处置（2026-12-05 胶囊去 # 改判，双端同步）：
// 既有 tags 断言读 textContent——锁的是 DOM 文本 =
// 模型字面（#标签 恒在，去 # 只动呈现不动文本），
// 全部保留不改判；呈现形新锁由下方视觉断言承担
// （.mn-tag-hash 消墨子段字号 0/宽 0 + 首字无空缺）。
// 用法：node probe_inline_paint.mjs [base]
import { chromium } from 'playwright-core';

const base = process.argv[2] || 'http://localhost:8096/';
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
const para = (id, children) => ({ id, type: 'paragraph', children });
const memoOf = (id, title, doc) => ({ id, title, pinned: false, createdAt: TS, updatedAt: TS, doc });
const FIXTURE = [
  memoOf('ip-type', '涂装键入篇', [para('ip-type-p1', [{ text: '记：' }])]),
  memoOf('ip-seg', '涂装分段篇', [
    para('ip-seg-p1', [{ text: '#' }, { text: '露营' }, { text: ' 存量' }]),
    para('ip-seg-p2', [{ text: '价 # 格' }]),
  ]),
];
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

const readDoc = (page, title) => page.evaluate(async (t) => {
  const db = await new Promise((res, rej) => { const r = indexedDB.open('moment-web'); r.onsuccess = () => res(r.result); r.onerror = () => rej(r.error); });
  const getKv = (k) => new Promise((res) => { const rq = db.transaction('kv', 'readonly').objectStore('kv').get(k); rq.onsuccess = () => res(rq.result); rq.onerror = () => res(undefined); });
  const legacy = await getKv('memos_json');
  let raw = legacy;
  if (raw === undefined) {
    const meta = await getKv('backup_meta');
    if (!meta) return null;
    const order = JSON.parse((await getKv('memos_order')) || '[]');
    const [vals, ks] = await Promise.all([
      new Promise((res) => { const rq = db.transaction('memos', 'readonly').objectStore('memos').getAll(); rq.onsuccess = () => res(rq.result || []); rq.onerror = () => res([]); }),
      new Promise((res) => { const rq = db.transaction('memos', 'readonly').objectStore('memos').getAllKeys(); rq.onsuccess = () => res(rq.result || []); rq.onerror = () => res([]); }),
    ]);
    const byId = new Map(ks.map((k, i) => [String(k), vals[i]]));
    const root = JSON.parse(meta);
    root.memos = order.map((id) => byId.get(String(id))).filter((v) => v !== undefined).map((v) => JSON.parse(v));
    raw = JSON.stringify(root);
  }
  const data = JSON.parse(raw);
  const memos = Array.isArray(data) ? data : data.memos;
  const m = (memos || []).find((x) => x.title === t);
  if (!m) return null;
  const textOf = (n) => (n.children || []).map((c) => c.text || '').join('');
  return m.doc.map((b) => ({ type: b.type, text: textOf(b) }));
}, title);

const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 160)));
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', { name: 'inline_paint_fixture.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
ok('夹具导入成功', true);

async function openMemo(id) {
  await page.goto(base + '?open=' + id, { waitUntil: 'load' });
  await page.waitForSelector('.editor-body [data-bid]', { timeout: 15000 });
  await page.waitForTimeout(700);
}
const paintState = (bid) => page.evaluate((b) => {
  const el = document.querySelector('[data-bid="' + b + '"]');
  if (!el) return null;
  // 胶囊视觉实读（去 # 呈现锁）：hash 子段计算字号/
  // 宽度 + 可见首字距胶囊左缘（边框 1 + 内距 7 ≈ 8、
  // >10 即 # 占位留空缺或消墨失效）。
  const pillVisual = (e) => {
    const h = e.querySelector('.mn-tag-hash');
    let firstGlyphLeft = null;
    const walker = document.createTreeWalker(e, NodeFilter.SHOW_TEXT);
    let n;
    while ((n = walker.nextNode())) {
      if (h && h.contains(n)) continue;
      if (!n.textContent) continue;
      const r = document.createRange(); r.selectNodeContents(n);
      const rects = r.getClientRects();
      if (rects.length) { firstGlyphLeft = rects[0].left; break; }
    }
    const er = e.getBoundingClientRect();
    return {
      hashFontSize: h ? getComputedStyle(h).fontSize : null,
      hashWidth: h ? h.getBoundingClientRect().width : null,
      gap: firstGlyphLeft === null ? null : Math.round((firstGlyphLeft - er.left) * 10) / 10,
    };
  };
  return {
    tags: [...el.querySelectorAll('span.mn-tag')].map((e) => e.textContent),
    pills: [...el.querySelectorAll('span.mn-tag')].map(pillVisual),
    marks: [...el.querySelectorAll('mark.moment-highlight')].map((e) => e.textContent),
    text: el.textContent,
  };
}, bid);
const pillNoHash = (st) => !!st && st.pills.length > 0 && st.pills.every((p) =>
  p.hashFontSize === '0px' && p.hashWidth === 0 && p.gap !== null && p.gap >= 6 && p.gap <= 10.5);

// ---------- 分段存量：初始 HTML 即派生涂装 ----------
await openMemo('ip-seg');
let st = await paintState('ip-seg-p1');
ok('分段存量段初始涂装 → 胶囊 [#露营]', JSON.stringify(st?.tags) === JSON.stringify(['#露营']), JSON.stringify(st));
ok('存量胶囊去 # 呈现（# 消墨零宽 + 首字无空缺）', pillNoHash(st), JSON.stringify(st?.pills));
st = await paintState('ip-seg-p2');
ok('负对照段（价 # 格）无胶囊', Array.isArray(st?.tags) && st.tags.length === 0, JSON.stringify(st));

// ---------- 键入成形：#标签 + 空格 → 胶囊（派生重涂） ----------
await openMemo('ip-type');
await page.evaluate(() => {
  const el = document.querySelector('[data-bid="ip-type-p1"]');
  el.focus();
  const r = document.createRange(); r.selectNodeContents(el); r.collapse(false);
  const s = window.getSelection(); s.removeAllRanges(); s.addRange(r);
});
await page.keyboard.type('#旅行 ', { delay: 40 });
await page.waitForFunction(() => {
  const el = document.querySelector('[data-bid="ip-type-p1"]');
  return el && [...el.querySelectorAll('span.mn-tag')].some((e) => e.textContent === '#旅行');
}, null, { timeout: 8000 }).catch(() => {});
st = await paintState('ip-type-p1');
ok('键入 #旅行+空格 → 胶囊成形', JSON.stringify(st?.tags) === JSON.stringify(['#旅行']), JSON.stringify(st));
ok('键入胶囊去 # 呈现（# 消墨零宽 + 首字无空缺）', pillNoHash(st), JSON.stringify(st?.pills));

// ---------- 键入成形：==重点== → 高亮（事件路退役后派生） ----------
await page.keyboard.type('再 ==重点== 好', { delay: 40 });
await page.waitForFunction(() => {
  const el = document.querySelector('[data-bid="ip-type-p1"]');
  return el && [...el.querySelectorAll('mark.moment-highlight')].some((e) => e.textContent === '重点');
}, null, { timeout: 8000 }).catch(() => {});
st = await paintState('ip-type-p1');
ok('键入 ==重点== → 高亮成形', JSON.stringify(st?.marks) === JSON.stringify(['重点']), JSON.stringify(st));
ok('成形后胶囊不丢', JSON.stringify(st?.tags) === JSON.stringify(['#旅行']), JSON.stringify(st));

// ---------- 往返：模型恒字面、涂装不入模型 ----------
await page.waitForTimeout(600);
const doc = await readDoc(page, '涂装键入篇');
ok('模型字面恒等（#旅行 与 ==重点== 字面在）',
  !!doc && doc[0].text === '记：#旅行 再 ==重点== 好', JSON.stringify(doc));

// ---------- 重进再派生（经列表 UI 往返，用户真实路径） ----------
await page.click('.editor-fab.left');
await page.waitForSelector('.list-item', { timeout: 10000 });
await page.click('.list-item:has-text("涂装键入篇")');
// 该段含 == 字面 → 按 MD 分型呈现为预览面（.md-hit，
// 既有分型行为）：重进断言对预览面——高亮渲染在、
// 文本字面不变。普通段的编辑面再派生由分段存量段
// 的初始涂装断言覆盖。
await page.waitForSelector('.md-hit[data-bids="ip-type-p1"]', { timeout: 15000 });
await page.waitForTimeout(700);
st = await page.evaluate(() => {
  const el = document.querySelector('.md-hit[data-bids="ip-type-p1"]');
  if (!el) return null;
  return {
    marks: [...el.querySelectorAll('.moment-highlight')].map((e) => e.textContent),
    text: el.textContent,
  };
});
ok('重进高亮再派生（MD 预览面）', JSON.stringify(st?.marks) === JSON.stringify(['重点']), JSON.stringify(st));
ok('重进文本字面不变', st?.text === '记：#旅行 再 重点 好', JSON.stringify(st));

await browser.close();
L(fails === 0 ? 'INLINE-PAINT ALL PASS' : `INLINE-PAINT FAILURES: ${fails}`);
process.exit(fails === 0 ? 0 : 1);
