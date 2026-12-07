// MD 交互链 P0 两件回归探针（fix_md_p0_fence_hr_20261207）。
//
// P0-1：/code 点选后光标须落在围栏之间空行，首字输入不
//   破坏围栏；空行回车提交后渲染面含代码正文。
// P0-2：空段输入 --- 后须出现可见分割线（hr 节点），
//   段落内容不被静默清空；其后仍有可编辑段承接输入。
// 负对照：-- 不触发分割线（保持文本）；/heading 落点在
//   骨架前缀之后、输入不腐蚀骨架。
//
// 前置：build.sh 出 dist 并起静态服务
//   python3 -m http.server 8096 -d rust/apps/web/dist
// 跑：node tests/probe_char_p0_fence_hr.mjs http://localhost:8096/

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
const memoOf = (id, title, doc) => ({ id, title, pinned: false, createdAt: TS, updatedAt: TS, doc });
const FIXTURE = [
  memoOf('p0-code', 'P0 代码围栏', [para('pc-a', '起始段落'), para('pc-empty', ''), para('pc-tail', '收尾段落')]),
  memoOf('p0-hr', 'P0 分割线', [para('ph-a', '分割线前段'), para('ph-empty', ''), para('ph-tail', '分割线后段')]),
  memoOf('p0-neg', 'P0 负对照', [para('pn-a', '负对照前段'), para('pn-empty', ''), para('pn-tail', '负对照后段')]),
];
const zip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

const browser = await chromium.launch({ executablePath: CHROME, args: ['--no-sandbox'] });
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true, deviceScaleFactor: 2 });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
page.on('pageerror', (e) => console.log('PAGEERROR', String(e).slice(0, 160)));

await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', { name: 'p0.zip', mimeType: 'application/zip', buffer: zip });
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.secondary');
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 15000 });

let fails = 0;
const ok = (name, cond, extra = '') => {
  console.log((cond ? '✓ ' : '✗ FAIL ') + name + (extra ? '  ' + extra : ''));
  if (!cond) fails++;
};

const openMemo = async (id) => {
  await page.goto(base + '?open=' + id, { waitUntil: 'load' });
  await page.waitForSelector('.editor-body [data-bid]', { timeout: 15000 });
  await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 10000 });
  await page.waitForTimeout(600);
};

const clickBid = async (bid) => {
  const r = await page.evaluate((b) => {
    const e = document.querySelector(`[data-bid="${b}"]`);
    if (!e) return null;
    e.scrollIntoView({ block: 'center' });
    const rect = e.getBoundingClientRect();
    return { x: rect.left + 24, y: rect.top + rect.height / 2 };
  }, bid);
  if (!r) throw new Error('块未找到: ' + bid);
  for (let attempt = 0; attempt < 3; attempt++) {
    await page.waitForTimeout(200);
    await page.mouse.click(r.x, r.y);
    await page.waitForTimeout(350);
    const focused = await page.evaluate((b) => {
      const s = getSelection();
      const el = s.anchorNode?.nodeType === 1 ? s.anchorNode : s.anchorNode?.parentElement;
      return el?.closest?.('[data-bid]')?.dataset.bid === b;
    }, bid);
    if (focused) return;
  }
  throw new Error('点击未落焦: ' + bid);
};

// 光标在 mdsrc 内的源码坐标：光标前文本（<br> 折 \n，
// 与桥 mdTextUpto 同口径）+ 所在行文本。
const caretInSrc = () => page.evaluate(() => {
  const el = document.querySelector('.editor-body [data-btype="mdsrc"]');
  const sel = getSelection();
  if (!el || !sel.rangeCount) return null;
  let upto = '';
  let done = false;
  const walk = (n) => {
    if (done) return;
    if (n === sel.anchorNode) {
      if (n.nodeType === 3) upto += n.data.slice(0, sel.anchorOffset);
      else for (let i = 0; i < sel.anchorOffset && i < n.childNodes.length; i++) walk(n.childNodes[i]);
      done = true;
      return;
    }
    if (n.nodeType === 3) { upto += n.data; return; }
    if (n.nodeName === 'BR') { upto += '\n'; return; }
    for (const ch of n.childNodes) { walk(ch); if (done) break; }
  };
  if (sel.anchorNode === el) {
    for (let i = 0; i < sel.anchorOffset && i < el.childNodes.length; i++) walk(el.childNodes[i]);
  } else {
    for (const ch of el.childNodes) { walk(ch); if (done) break; }
  }
  const text = (el.innerText || '').replace(/\n$/, '');
  const lines = text.split('\n');
  const li = upto.split('\n').length - 1;
  return { bid: el.dataset.bid, text, upto, li, line: lines[li] ?? null, html: el.innerHTML };
});

// 斜杠面板开启偶发竞态（面板重渲夺焦）：逐字输入并
// 等待行出现，失败时倾倒状态再抛（量法定罪留证）。
const slashPick = async (filter, act) => {
  await page.keyboard.type('/');
  await page.waitForSelector('#slash-panel', { timeout: 8000 }).catch(() => {});
  await page.keyboard.type(filter, { delay: 60 });
  try {
    await page.waitForSelector(`#slash-panel [data-act="${act}"]`, { timeout: 8000 });
  } catch (e) {
    console.log('SLASH FAIL STATE', JSON.stringify(await page.evaluate(() => ({
      panel: !!document.querySelector('#slash-panel'),
      acts: [...document.querySelectorAll('#slash-panel [data-act]')].map((x) => x.dataset.act),
      active: document.activeElement?.dataset?.bid || document.activeElement?.tagName,
      body: (document.querySelector('.editor-body')?.innerText || '').slice(0, 80),
    }))));
    throw e;
  }
  await page.click(`#slash-panel [data-act="${act}"]`);
  await page.waitForTimeout(700);
};

const bodyDump = () => page.evaluate(() => ({
  units: [...document.querySelectorAll('.editor-body > *')].map((e) => ({
    cls: String(e.className).slice(0, 28),
    bid: e.getAttribute('data-bid') || e.getAttribute('data-bids') || e.getAttribute('data-wrapbid') || '',
    txt: (e.innerText || '').replace(/\n/g, '/').slice(0, 24),
  })),
  hr: document.querySelectorAll('.editor-body hr').length,
  blkHr: document.querySelectorAll('.editor-body .blk-hr').length,
  divider: document.querySelectorAll('.editor-body [data-btype="divider"], .editor-body [data-wtype="divider"]').length,
  diag: (() => { try { return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]').slice(-6); } catch { return []; } })(),
}));

// ---------- P0-1：/code 落点与首字 ----------
await openMemo('p0-code');
await clickBid('pc-empty');
await slashPick('code', 'codeBlock');
{
  const c = await caretInSrc();
  ok('P0-1 /code 后源码为 ```\\n\\n```', !!c && c.text === '```\n\n```', JSON.stringify(c));
  ok('P0-1 光标在围栏间空行（行号 1、行空）', !!c && c.li === 1 && c.line === '', JSON.stringify(c && { li: c.li, line: c.line, upto: c.upto }));
  await page.keyboard.type('let z = 9;');
  await page.waitForTimeout(500);
  const c2 = await caretInSrc();
  ok('P0-1 首字入围栏内正文行、围栏完整', !!c2 && c2.text === '```\nlet z = 9;\n```', JSON.stringify(c2 && c2.text));
  // 非空行回车换行、空行回车提交渲染
  await page.keyboard.press('Enter');
  await page.waitForTimeout(400);
  await page.keyboard.press('Enter');
  await page.waitForTimeout(700);
  const rendered = await page.evaluate(() => {
    const pre = document.querySelector('.editor-body pre');
    return { pre: pre ? pre.textContent : null, mdsrc: !!document.querySelector('.editor-body [data-btype="mdsrc"]') };
  });
  ok('P0-1 空行回车提交、渲染面含代码正文', !!rendered.pre && rendered.pre.includes('let z = 9;') && !rendered.mdsrc, JSON.stringify(rendered));
  // 同机制泛化：/mathBlock 围栏落点同规（$$ 内空行）
  await clickBid('pc-tail');
  await page.keyboard.press('End');
  await page.keyboard.press('Enter');
  await page.waitForTimeout(500);
  await slashPick('math', 'mathBlock');
  const m = await caretInSrc();
  ok('P0-1 同机制：/mathBlock 光标在 $$ 间空行', !!m && m.text === '$$\n\n$$' && m.li === 1 && m.line === '', JSON.stringify(m && { text: m.text, li: m.li, upto: m.upto }));
  await page.keyboard.type('E=mc^2');
  await page.waitForTimeout(500);
  const m2 = await caretInSrc();
  ok('P0-1 同机制：公式首字入围栏内、围栏完整', !!m2 && m2.text === '$$\nE=mc^2\n$$', JSON.stringify(m2 && m2.text));
}

// ---------- P0-2：输入 --- 出分割线 ----------
await openMemo('p0-hr');
await clickBid('ph-empty');
await page.keyboard.type('---');
await page.waitForTimeout(900);
{
  const d = await bodyDump();
  ok('P0-2 输入 --- 后有可见分割线节点（hr）', d.hr >= 1, JSON.stringify(d.units));
  const texts = d.units.map((u) => u.txt).join('|');
  ok('P0-2 前后段内容不丢', texts.includes('分割线前段') && texts.includes('分割线后段'), texts);
  // 焦点须落在分割线后的可编辑段（非前段、非 BODY）：
  // 续打不得串入前段、不得丢字。
  const selBid = await page.evaluate(() => {
    const s = getSelection();
    const el = s.anchorNode?.nodeType === 1 ? s.anchorNode : s.anchorNode?.parentElement;
    return el?.closest?.('[data-bid]')?.dataset.bid || null;
  });
  ok('P0-2 焦点落在分割线后可编辑段', !!selBid && selBid !== 'ph-a' && selBid !== 'ph-empty', JSON.stringify(selBid));
  await page.keyboard.type('续打');
  await page.waitForTimeout(600);
  const after = await page.evaluate(() => ({
    a: document.querySelector('[data-bid="ph-a"]')?.innerText || '',
    tail: document.querySelector('[data-bid="ph-tail"]')?.innerText || '',
    body: document.querySelector('.editor-body')?.innerText || '',
  }));
  ok('P0-2 续打不串入前段、不丢字', after.a === '分割线前段' && after.body.includes('续打'), JSON.stringify(after));
}

// ---------- 负对照 ----------
await openMemo('p0-neg');
await clickBid('pn-empty');
await page.keyboard.type('--');
await page.waitForTimeout(700);
{
  const d = await bodyDump();
  const txt = await page.evaluate(() => document.querySelector('[data-bid="pn-empty"]')?.innerText || '');
  ok('负对照：-- 不触发分割线、文本保留', d.hr === 0 && txt.includes('--'), JSON.stringify({ hr: d.hr, txt }));
  // 补第三个 - 后应成线（与 P0-2 同路，防「永不触发」式假绿）
  await page.keyboard.type('-');
  await page.waitForTimeout(900);
  const d2 = await bodyDump();
  ok('负对照续：补齐 --- 后成线', d2.hr >= 1, JSON.stringify(d2.units));
}

console.log(fails === 0 ? 'ALL PASS' : `FAILURES: ${fails}`);
await browser.close();
process.exit(fails === 0 ? 0 : 1);
