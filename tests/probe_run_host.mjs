// 专用探针：游程宿主化（web-editor-text-run S2）。
// 病史：逐块 contenteditable 宿主下原生选区被钳在块内、
// 跨段选择只能靠桥内 xsel 虚拟选区 + CSS 高亮 + 触摸交
// 接模拟（与原生线同病）。S2 根治第一步：连续文本块
// （paragraph/heading/quote/todo/callout）合一 .run-host
// 宿主、列表 .list-wrap 自成宿主、codeBlock/mdsrc/md 预
// 览恒断游程。本探针锁：宿主结构与段落序、宿主聚焦口径
// （陷阱 2：__mnFocus 先聚焦宿主）、光标段跟踪发
// focusBlock（陷阱 3）、跨段原生选区转 xsel 后经
// replaceRange 落模型（K5 契约不变、驱动源换原生选
// 点）、组字段落全量同步延后（陷阱 1）、S1 两件浏览器
// 边界行为在宿主下复核（块尾元素尾零宽锚不吸字、元素
// 后首空格模型侧恒普通空格无 NBSP）。
// 用法：node probe_run_host.mjs [base]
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
    ch.setUint32(16, crc, true); ch.setUint32(20, size, true); ch.setUint32(24, size, true); ch.setUint16(28, name.length, true);
    ch.setUint32(42, offset, true);
    central.push(Buffer.from(ch.buffer), Buffer.from(name)); offset += 30 + name.length + size;
  }
  const cdSize = central.reduce((a, c) => a + c.length, 0);
  const end = new DataView(new ArrayBuffer(22));
  end.setUint32(0, 0x06054b50, true); end.setUint16(8, files.length, true); end.setUint16(10, files.length, true);
  end.setUint32(12, cdSize, true); end.setUint32(16, offset, true);
  return Buffer.concat([...chunks, ...central, Buffer.from(end.buffer)]);
}

const TS = '2026-01-01T00:00:00.000Z';
const T = (text) => ({ text });
const FIXTURE = [{
  id: 'run-host', title: '游程宿主篇', pinned: false, createdAt: TS, updatedAt: TS,
  doc: [
    { id: 'rh-p1', type: 'paragraph', children: [T('第一段文字')] },
    { id: 'rh-h', type: 'heading', attrs: { level: 1 }, children: [T('标题一')] },
    { id: 'rh-p2', type: 'paragraph', children: [T('第二段 #标签 存量')] },
    { id: 'rh-q', type: 'quote', children: [T('引用文字')] },
    { id: 'rh-todo', type: 'todo', attrs: { checked: false }, children: [T('待办事项')] },
    { id: 'rh-callout', type: 'callout', calloutType: 'note', children: [T('提示文字')] },
    { id: 'rh-list', type: 'bulleted-list', children: [
      { id: 'rh-li1', type: 'list-item', children: [T('列表一')] },
      { id: 'rh-li2', type: 'list-item', children: [T('列表二')] },
    ] },
    { id: 'rh-code', type: 'codeBlock', children: [T('code line')] },
    { id: 'rh-p3', type: 'paragraph', children: [T('尾段 #结尾')] },
    { id: 'rh-p4', type: 'paragraph', children: [T('末段文字')] },
  ],
}];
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
  return m.doc.map((b) => ({
    id: b.id, type: b.type, text: textOf(b),
    items: b.type && b.type.includes('list') ? (b.children || []).map(textOf) : undefined,
  }));
}, title);

const readDiag = (page) => page.evaluate(() => {
  try { return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]'); } catch { return []; }
});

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
await page.setInputFiles('#file-import', { name: 'run_host_fixture.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
ok('夹具导入成功', true);

await page.goto(base + '?open=run-host', { waitUntil: 'load' });
await page.waitForSelector('.editor-body [data-bid]', { timeout: 15000 });
await page.waitForTimeout(700);

// ── 1. 宿主结构 ──
const struct = await page.evaluate(() => {
  const hosts = [...document.querySelectorAll('.editor-body > .run-host')];
  const bidsOf = (h) => [...h.querySelectorAll('[data-bid]')].map((e) => e.dataset.bid);
  const p2 = document.querySelector('[data-bid="rh-p2"]');
  const code = document.querySelector('[data-bid="rh-code"]');
  const wrap = document.querySelector('.list-wrap');
  return {
    hostCount: hosts.length,
    hostCe: hosts.map((h) => h.getAttribute('contenteditable')),
    run1: hosts.length ? bidsOf(hosts[0]) : [],
    run2: hosts.length > 1 ? bidsOf(hosts[1]) : [],
    p2OwnCe: p2 ? p2.getAttribute('contenteditable') : 'missing',
    p2IsCe: p2 ? p2.isContentEditable : false,
    p2Tags: p2 ? [...p2.querySelectorAll('span.mn-tag')].map((e) => e.textContent) : [],
    codeInHost: code ? !!code.closest('.run-host') : 'missing',
    codeOwnCe: code ? code.getAttribute('contenteditable') : 'missing',
    wrapCe: wrap ? wrap.getAttribute('contenteditable') : 'missing',
    wrapInHost: wrap ? !!wrap.closest('.run-host') : 'missing',
    li2InWrap: !!document.querySelector('.list-wrap [data-bid="rh-li2"]'),
  };
});
ok('文本游程宿主恰 2 个（列表/代码断游程）', struct.hostCount === 2, JSON.stringify(struct.hostCount));
ok('宿主 contenteditable=true', struct.hostCe.every((v) => v === 'true'), JSON.stringify(struct.hostCe));
ok('游程一成员序 = p1/h/p2/q/todo/callout', JSON.stringify(struct.run1) === JSON.stringify(['rh-p1', 'rh-h', 'rh-p2', 'rh-q', 'rh-todo', 'rh-callout']), JSON.stringify(struct.run1));
ok('游程二成员序 = p3/p4（代码块后重成游程）', JSON.stringify(struct.run2) === JSON.stringify(['rh-p3', 'rh-p4']), JSON.stringify(struct.run2));
ok('段落不自带 contenteditable 属性', struct.p2OwnCe === null, JSON.stringify(struct.p2OwnCe));
ok('段落 isContentEditable 继承宿主为 true', struct.p2IsCe === true);
ok('宿主内段落涂装在位（p2 胶囊）', struct.p2Tags.some((t) => t.includes('标签')), JSON.stringify(struct.p2Tags));
ok('codeBlock 不入游程、自带宿主', struct.codeInHost === false && struct.codeOwnCe === 'true', JSON.stringify([struct.codeInHost, struct.codeOwnCe]));
ok('列表自成宿主（wrap ce=true、不入 run-host、项在内）', struct.wrapCe === 'true' && struct.wrapInHost === false && struct.li2InWrap === true, JSON.stringify([struct.wrapCe, struct.wrapInHost, struct.li2InWrap]));

// ── 2. 陷阱 2：__mnFocus 先聚焦宿主 ──
const focusState = await page.evaluate(() => {
  window.__mnFocus('rh-p2', 3);
  const p2 = document.querySelector('[data-bid="rh-p2"]');
  const host = p2.closest('.run-host');
  const sel = window.getSelection();
  return {
    activeIsHost: document.activeElement === host,
    anchorInP2: sel.anchorNode && p2.contains(sel.anchorNode),
    anchorOff: sel.anchorOffset,
  };
});
ok('__mnFocus 后焦点落在宿主（非段落自身）', focusState.activeIsHost === true, JSON.stringify(focusState));
ok('__mnFocus 后选区锚点在目标段落内', focusState.anchorInP2 === true);

// ── 3. 陷阱 3：光标段跟踪发 focusBlock ──
await page.waitForTimeout(400);
const diag1 = await readDiag(page);
ok('Diag 有 focus block rh-p2（跟踪器→focusBlock 落 Rust）', diag1.some((l) => String(l).includes('focus block rh-p2')), '');

// ── 4. 跨段原生选区 → xsel 转换 → replaceRange 落模型 ──
await page.evaluate(() => {
  const p1 = document.querySelector('[data-bid="rh-p1"]');
  const p2 = document.querySelector('[data-bid="rh-p2"]');
  const r = document.createRange();
  r.setStart(p1.firstChild, 2);
  r.setEnd(p2.firstChild, 3);
  const sel = window.getSelection();
  sel.removeAllRanges();
  sel.addRange(r);
});
await page.waitForTimeout(350);
const xsel = await page.evaluate(() => window.__mnXSel ? window.__mnXSel() : null);
ok('跨段原生选区被转 xsel', !!xsel, JSON.stringify(xsel));
ok('xsel 端点 = rh-p1@2 → rh-p2@3', !!xsel && xsel.aBid === 'rh-p1' && xsel.aOff === 2 && xsel.fBid === 'rh-p2' && xsel.fOff === 3, JSON.stringify(xsel));
await page.keyboard.type('X');
await page.waitForTimeout(500);
const docAfterReplace = await readDoc(page, '游程宿主篇');
const first = docAfterReplace && docAfterReplace[0];
ok('replaceRange 落模型：首块 = 第一X + p2 余段', !!first && first.text === '第一X #标签 存量', JSON.stringify(docAfterReplace && docAfterReplace.map((b) => b.text)));
ok('replaceRange 后块数 10 → 8（标题与 p2 并入首块）', !!docAfterReplace && docAfterReplace.length === 8, String(docAfterReplace && docAfterReplace.length));

// ── 5. S1 边界复核一：块尾元素尾零宽锚（宿主内非尾段） ──
// 落点取段落真末尾（选区折叠到内容末尾 = 零宽锚之后，
// 与用户点按段尾/End 键的浏览器落点同位）。
await page.evaluate(() => {
  const el = document.querySelector('[data-bid="rh-p3"]');
  el.closest('[contenteditable]').focus();
  const r = document.createRange();
  r.selectNodeContents(el);
  r.collapse(false);
  const sel = window.getSelection();
  sel.removeAllRanges();
  sel.addRange(r);
});
await page.waitForTimeout(200);
await page.keyboard.type(' 补');
await page.waitForTimeout(500);
const docAfterTail = await readDoc(page, '游程宿主篇');
const p3 = docAfterTail && docAfterTail.find((b) => b.id === 'rh-p3');
const p4a = docAfterTail && docAfterTail.find((b) => b.id === 'rh-p4');
ok('块尾标签后续打入模型：p3 = 尾段 #结尾 补', !!p3 && p3.text === '尾段 #结尾 补', JSON.stringify(p3));
ok('续打不串段：p4 仍为 末段文字', !!p4a && p4a.text === '末段文字', JSON.stringify(p4a));
const p3Span = await page.evaluate(() => {
  const el = document.querySelector('[data-bid="rh-p3"]');
  const span = el && el.querySelector('span.mn-tag');
  return span ? span.textContent : null;
});
ok('DOM 侧胶囊文本未被续打吸入（span 恒 #结尾）', p3Span === '#结尾', JSON.stringify(p3Span));

// ── 6. S1 边界复核二：元素后首空格模型侧恒普通空格 ──
await page.evaluate(() => { window.__mnFocus('rh-p4', 4); });
await page.waitForTimeout(200);
await page.keyboard.type('#新签 后续');
await page.waitForTimeout(600);
const docAfterNbsp = await readDoc(page, '游程宿主篇');
const p4b = docAfterNbsp && docAfterNbsp.find((b) => b.id === 'rh-p4');
ok('宿主内键入成胶囊：p4 = 末段文字#新签 后续', !!p4b && p4b.text === '末段文字#新签 后续', JSON.stringify(p4b));
ok('全篇模型文本无 NBSP（U+00A0）', !!docAfterNbsp && docAfterNbsp.every((b) => !b.text.includes('\u00A0')), '');

// ── 7. 列表宿主内打字同步 ──
await page.evaluate(() => { window.__mnFocus('rh-li2', 3); });
await page.waitForTimeout(200);
await page.keyboard.type('改');
await page.waitForTimeout(500);
const docAfterList = await readDoc(page, '游程宿主篇');
const list = docAfterList && docAfterList.find((b) => b.id === 'rh-list');
ok('列表项打字落模型：列表二 → 列表二改', !!list && !!list.items && list.items[1] === '列表二改', JSON.stringify(list));

// ── 8. 陷阱 1：组字段落全量同步延后 ──
await page.evaluate(() => { window.__mnFocus('rh-p4', 2); });
await page.waitForTimeout(200);
const syncMap = await page.evaluate(() => {
  const p4 = document.querySelector('[data-bid="rh-p4"]');
  const host = p4.closest('[contenteditable]');
  host.dispatchEvent(new CompositionEvent('compositionstart', { bubbles: true }));
  p4.innerHTML = '组字中间态ZZZ';
  return window.__mnSyncAll();
});
ok('组字中全量同步延后组字段（map 无 rh-p4）', !!syncMap && !('rh-p4' in syncMap), JSON.stringify(syncMap && Object.keys(syncMap)));
ok('组字中非组字段照常同步（map 有 rh-p3）', !!syncMap && 'rh-p3' in syncMap, '');
await page.evaluate(() => {
  const p4 = document.querySelector('[data-bid="rh-p4"]');
  const host = p4.closest('[contenteditable]');
  host.dispatchEvent(new CompositionEvent('compositionend', { bubbles: true }));
});
await page.waitForTimeout(500);
const docAfterIme = await readDoc(page, '游程宿主篇');
const p4c = docAfterIme && docAfterIme.find((b) => b.id === 'rh-p4');
ok('组字结束重放后中间态落模型（延后≠丢弃）', !!p4c && p4c.text === '组字中间态ZZZ', JSON.stringify(p4c));
const diag2 = await readDiag(page);
ok('Diag 有 sync defer composing 记行（陷阱 1 决策点）', diag2.some((l) => String(l).includes('sync defer composing')), '');

await browser.close();
L(fails === 0 ? 'PROBE PASS' : 'PROBE FAIL (' + fails + ')');
process.exit(fails === 0 ? 0 : 1);
