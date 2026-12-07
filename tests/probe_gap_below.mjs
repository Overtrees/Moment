// 块间空白落点回归探针（fix_gap_below_unit_20261207）。
//
// 背景：AL-7「点块下方空白 → 下一单元行首」旧实现只认
// .md-hit；普通段落（run-host）下缘点击落空，
// canvasFocusRoute 末尾 return false，浏览器把焦点清到
// body（实测 act=BODY、无 data-bid 祖先、off=9）。
// 本探针锁住四类单元 × 三个点位，防再退。
//
// 前置：build.sh 出 dist 并起静态服务
//   python3 -m http.server 8096 -d rust/apps/web/dist
// 跑：node tests/probe_gap_below.mjs http://localhost:8096/
//
// 判定：落点 bid == 下一单元首 bid 且 off == 0（末单元则
// 允许新建段，bid 非空且 off == 0）。

import { chromium } from 'playwright-core';

const base = process.argv[2] || 'http://localhost:8096/';
const CHROME = process.env.CHROME || (process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell');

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
const FIXTURE = [{
  id: 'gapx', title: '块间落点', pinned: false, createdAt: TS, updatedAt: TS,
  doc: [
    para('gx-p1', '第一段普通文字'),
    para('gx-todo', '- [ ] 待办一'),
    para('gx-p2', '第二段普通文字'),
    para('gx-h3', '### 标题三'),
    para('gx-code', '```js\nlet a = 1;\n```'),
    para('gx-p3', '收尾段落'),
  ],
}];
const zip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

const browser = await chromium.launch({ executablePath: CHROME, args: ['--no-sandbox'] });
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true, deviceScaleFactor: 2 });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
page.on('pageerror', (e) => console.log('PAGEERROR', String(e).slice(0, 120)));

await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', { name: 'gx.zip', mimeType: 'application/zip', buffer: zip });
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.secondary');
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 15000 });
await page.goto(base + '?open=gapx', { waitUntil: 'load' });
await page.waitForSelector('.editor-body .md-hit', { timeout: 15000 });
// 开屏层 #mn-splash 是 fixed 全屏覆盖（z-index 5900）且
// pointer-events 未置 none：未消失前 elementFromPoint 命中的
// 是它的 svg，点按全被吃掉（2026-12-07 实测：末块下缘点击
// 命中 svg.mn-splash-art-tag、焦点落 BODY、无 EDIT 日志）。
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 10000 });
await page.waitForTimeout(600);

let fails = 0;
const ok = (name, cond, extra = '') => {
  console.log((cond ? '✓ ' : '✗ FAIL ') + name + (extra ? '  ' + extra : ''));
  if (!cond) fails++;
};

// —— 坐标口径（2026-12-07 修正）——
// 本 fixture 只有 4 段（不足一屏，实测 maxScroll=0）。旧版用
// 「绝对坐标(b.top + scrollY) − 滚动量」换算点击点，在不可滚
// 动时把整段偏移吃掉：第 5 条算出的 y 落在代码块区内，误判为
// 「末块下缘不新建段」（实测手动点同一位置块数 4→5 正常）。
// 现改为：先把目标单元 scrollIntoView 居中，再重测视口 rect，
// 按 rect 直接点。
const measure = (i) => page.evaluate((idx) => {
  const e = document.querySelectorAll('.editor-body > *')[idx];
  if (!e) return null;
  const r = e.getBoundingClientRect();
  const bid = e.getAttribute('data-bids') || e.getAttribute('data-bid')
    || (e.querySelector('[data-bid]') || {}).getAttribute?.('data-bid') || '';
  return {
    i: idx, cls: String(e.className).slice(0, 24), bid,
    top: r.top, bottom: r.bottom, h: r.height,
    txt: (e.innerText || '').replace(/\n/g, '/').slice(0, 14),
  };
}, i);

// 顶层单元数 != 段落数：insertPara after 会把新段追加进同一
// run-host（实测顶层 7 不变、[data-bid] 由 6→7），故以 bid 数计。
const bidCount = () => page.evaluate(() => document.querySelectorAll('.editor-body [data-bid]').length);

const findIdx = async (needle) => {
  const list = await page.evaluate(() => [...document.querySelectorAll('.editor-body > *')]
    .map((e, i) => ({ i, txt: (e.innerText || '').replace(/\n/g, '/').slice(0, 24) })));
  const hit = list.find((x) => x.txt.includes(needle));
  if (!hit) throw new Error('单元未找到: ' + needle);
  return hit.i;
};

const caret = () => page.evaluate(() => {
  const s = getSelection();
  const n = s && s.rangeCount ? s.anchorNode : null;
  const el = n && n.nodeType === 1 ? n : n?.parentElement;
  return {
    bid: el?.closest?.('[data-bid]')?.getAttribute('data-bid') || null,
    off: s && s.rangeCount ? s.anchorOffset : null,
    active: document.activeElement?.tagName || null,
  };
});

const prelude = async (i) => {
  await page.evaluate((idx) => {
    document.querySelectorAll('.editor-body > *')[idx]?.scrollIntoView({ block: 'center' });
  }, i);
  await page.waitForTimeout(220);
  await page.evaluate(() => { document.activeElement?.blur(); getSelection()?.removeAllRanges(); });
  await page.waitForTimeout(120);
};

// 在单元 i 的顶部下方 dy 处点击
const tapUnit = async (i, dy, label, expectBid) => {
  await prelude(i);
  const m = await measure(i);
  const y = Math.round(m.top + (typeof dy === 'function' ? dy(m) : dy));
  await page.mouse.click(200, y);
  await page.waitForTimeout(420);
  const got = await caret();
  const pass = got.bid !== null && got.off === 0 && (expectBid === '*' || got.bid === expectBid);
  ok(label, pass, JSON.stringify({ expect: expectBid, y, unit: m.cls, got }));
};

// 在单元 a 底缘与单元 b 顶缘的中点点击
const tapGap = async (ai, bi, label, expectBid, frac = 0.5) => {
  await prelude(ai);
  const a = await measure(ai);
  const b = await measure(bi);
  const y = Math.round(a.bottom + (b.top - a.bottom) * frac);
  await page.mouse.click(200, y);
  await page.waitForTimeout(420);
  const got = await caret();
  const pass = got.bid !== null && got.off === 0 && (expectBid === '*' || got.bid === expectBid);
  ok(label, pass, JSON.stringify({ expect: expectBid, y, gap: Math.round(b.top - a.bottom), got }));
};

const i1 = await findIdx('第一段');
const itodo = await findIdx('待办');
const i2 = await findIdx('第二段');
const icode = await findIdx('let a');
const i3 = await findIdx('收尾段落');
const todoBid = (await measure(itodo)).bid;
const p2Bid = (await measure(i2)).bid;
const p3Bid = (await measure(i3)).bid;

// 1. 普通段落下缘空白 → 下一块（待办）行首
await tapGap(i1, itodo, '普通段落 下缘空白 → 待办行首', todoBid, 0.3);

// 2. 普通段落 块间中点 → 待办行首
await tapGap(i1, itodo, '普通段落 块间中点 → 待办行首', todoBid);

// 3. 待办（md-hit）块间中点 → 下一段行首
await tapGap(itodo, i2, '待办 块间中点 → 第二段行首', p2Bid);

// 4. 代码块 块间中点 → 下一段行首
await tapGap(icode, i3, '代码块 块间中点 → 收尾段行首', p3Bid);

// 5. 末块下缘 → 新建段行首（块数 +1、焦点在新 bid 上、off=0）
{
  const before = await bidCount();
  const units = await page.evaluate(() => document.querySelectorAll('.editor-body > *').length);
  const lastIdx = units - 1;
  const lastBid = (await measure(lastIdx)).bid;
  await prelude(lastIdx);
  const m = await measure(lastIdx);
  const y = Math.round(m.bottom + 6);
  const hitTag = await page.evaluate((yy) => {
    const el = document.elementFromPoint(200, yy);
    return el ? el.tagName + '.' + String(el.className?.baseVal ?? el.className ?? '').split(' ')[0] : 'none';
  }, y);
  await page.mouse.click(200, y);
  await page.waitForTimeout(700);
  const afterCount = await bidCount();
  const got = await caret();
  const diag = await page.evaluate(() => {
    try { return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]').slice(-4); } catch { return []; }
  });
  ok('末块 下缘空白 → 新建段行首',
    afterCount === before + 1 && got.bid !== null && got.bid !== lastBid && got.off === 0,
    JSON.stringify({ before, after: { count: afterCount, ...got }, lastBid, y, hitTag, diag }));
}

// 6. 负对照：普通段落内部下半 → 文本内定位（不外跳）
{
  await prelude(i1);
  const p1 = await measure(i1);
  await page.mouse.click(200, Math.round(p1.top + p1.h * 0.75));
  await page.waitForTimeout(420);
  const got = await caret();
  ok('负对照：段落内部下半 → 段内定位（不外跳）', got.bid === p1.bid && got.off > 0, JSON.stringify(got));
}

console.log(fails === 0 ? 'ALL PASS' : `FAILURES: ${fails}`);
await browser.close();
process.exit(fails === 0 ? 0 : 1);
