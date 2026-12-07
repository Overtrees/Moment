// 特征探针（Phase 0 线 B）：斜杠 25 项逐项产出形态。
// 既有覆盖：probe_slash_anchor 只锁面板锚定 + 键盘删块；
// smoke w2 只点 todo 一项；probe_md_bistate MB 面点过
// quote/paragraph/todo/formula。本探针按 render.rs
// SLASH_CMDS 全表逐项走真实用户路径（点段末 → 回车新段 →
// 用法：node probe_char_slash_items.mjs [base]
import { chromium } from 'playwright-core';
import { exe } from './lib/launch.mjs';

const base = process.argv[2] || 'http://localhost:8096/';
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
// 逐项独立成篇：mdsrc 打字跳焦缺陷（见 transitions 探针
// 缺陷钉）会污染同篇后续项，隔离后逐项产出形态才可判读。
const ACTS = ['heading1', 'heading2', 'heading3', 'paragraph', 'quote', 'todo', 'divider',
  'bold', 'italic', 'highlight', 'hashtag', 'codeBlock', 'bulletList', 'numberList', 'callout',
  'link', 'code', 'strikethrough', 'formula', 'mathBlock', 'imgTextCard', 'imageTextRow',
  'musicCard', 'image', 'gallery'];
const FIXTURE = ACTS.map((act) => ({
  id: 'cs-' + act, title: '斜杠' + act, pinned: false, createdAt: TS, updatedAt: TS,
  doc: [para('lb-' + act, '标签段'), para('tail-' + act, '')],
}));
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
await page.setInputFiles('#file-import', { name: 'char_slash_items.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 15000 });
await page.click('.backup-modal .backup-btn.secondary');
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
await page.goto(base + '?open=cs-heading1', { waitUntil: 'load' });
await page.waitForSelector('.editor-body [data-bid]', { timeout: 30000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
await page.waitForTimeout(700);
ok('夹具导入成功', true);

const caret = () => page.evaluate(() => {
  const s = getSelection();
  if (!s || !s.rangeCount) return null;
  const n = s.anchorNode;
  const el = n.nodeType === 1 ? n : n.parentElement;
  const blk = el?.closest?.('[data-bid]');
  let off = null;
  if (blk) {
    const r = document.createRange();
    r.selectNodeContents(blk);
    r.setEnd(s.anchorNode, s.anchorOffset);
    off = r.toString().length;
  }
  return {
    bid: blk?.dataset.bid, btype: blk?.dataset.btype, off,
    text: blk?.innerText?.replace(/\u00a0/g, ' '), raw: blk?.textContent?.replace(/\u00a0/g, ' '), html: blk?.innerHTML, // 骨架 nbsp 承载尾随空格（防首字吞），量法归一
  };
});
const wrapCount = (wtype) => page.evaluate((w) =>
  document.querySelectorAll(`[data-wrapbid][data-wtype="${w}"]`).length, wtype);

// 在标签段 lbN 末回车出新空段，打 / 开面板，返回宿段 bid。
async function openSlash(act) {
  await page.goto(base + '?open=cs-' + act, { waitUntil: 'load' });
  await page.waitForSelector('.editor-body [data-bid]', { timeout: 30000 });
  await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
  await page.waitForTimeout(600);
  const lb = 'lb-' + act;
  await page.evaluate((b) => document.querySelector(`[data-bid="${b}"]`)?.scrollIntoView({ block: 'center' }), lb);
  await page.waitForTimeout(250);
  await page.click(`[data-bid="${lb}"]`);
  await page.waitForTimeout(400);
  await page.keyboard.press('End');
  await page.keyboard.press('Enter');
  await page.waitForTimeout(600);
  const host = (await caret())?.bid;
  await page.keyboard.type('/');
  await page.waitForSelector('#slash-panel', { timeout: 15000 });
  await page.waitForTimeout(400);
  return { lb, host };
}
async function pick(act) {
  const item = page.locator(`#slash-panel [data-act="${act}"]`);
  await item.scrollIntoViewIfNeeded().catch(() => {});
  await page.waitForTimeout(200);
  await item.click({ timeout: 10000 });
  await page.waitForTimeout(900);
}
async function slashAct(act) {
  const { lb, host } = await openSlash(act);
  await pick(act);
  return { lb, host, c: await caret() };
}

// ---------- 面板全表普查（25 项，序同 SLASH_CMDS） ----------
{
  await openSlash('heading1');
  const acts = await page.evaluate(() =>
    [...document.querySelectorAll('#slash-panel [data-act]')].map((b) => b.dataset.act));
  const expect = ACTS;
  ok('斜杠面板恰 25 项且序同 SLASH_CMDS', JSON.stringify(acts) === JSON.stringify(expect),
    JSON.stringify(acts));
  await page.keyboard.press('Escape');
  await page.waitForTimeout(400);
}

// ---------- MD 双态项：骨架 + 落点 + 续打 ----------
const mdCases = [
  ['heading1', '# ', 2, '题', '# 题'],
  ['heading2', '## ', 3, '题', '## 题'],
  ['heading3', '### ', 4, '题', '### 题'],
  ['quote', '> ', 2, '引', '> 引'],
  ['todo', '- [ ] ', 6, '办', '- [ ] 办'],
  ['bulletList', '- 列表项', 2, 'X', '- X列表项'],
  ['numberList', '1. 列表项', 3, 'X', '1. X列表项'],
  ['callout', '> [!NOTE] 提示内容', 10, 'X', '> [!NOTE] X提示内容'],
];
for (const [act, skel, off, typeCh, after] of mdCases) {
  const { c } = await slashAct(act);
  ok(`斜杠 ${act} 产出源码骨架且落点在正文位`,
    c?.btype === 'mdsrc' && c.raw === skel && c.off === off,
    JSON.stringify(c && { btype: c.btype, raw: c.raw, off: c.off }));
  await page.keyboard.type(typeCh);
  await page.waitForTimeout(600);
  const c2 = await caret();
  ok(`斜杠 ${act} 续打落骨架正文位（骨架空格不被首字吞）`, c2?.raw === after, JSON.stringify(c2?.raw));
}

// ---------- paragraph：回普通段可打字 ----------
{
  const { c } = await slashAct('paragraph');
  await page.keyboard.type('文');
  await page.waitForTimeout(600);
  const c2 = await caret();
  ok('斜杠 paragraph 产出普通空段且可打字',
    c?.btype === 'paragraph' && c2?.text === '文', JSON.stringify({ c: c?.btype, t: c2?.text }));
}

// ---------- divider：源码态回车提交成 hr ----------
{
  const hrBefore = await page.evaluate(() => document.querySelectorAll('.editor-body hr').length);
  const { c } = await slashAct('divider');
  ok('斜杠 divider 产出 --- 源码编辑态', c?.btype === 'mdsrc' && c.text === '---', JSON.stringify(c?.text));
  await page.keyboard.press('Enter');
  await page.waitForTimeout(900);
  const hrAfter = await page.evaluate(() => document.querySelectorAll('.editor-body hr').length);
  ok('斜杠 divider 回车提交产出 hr 节点', hrAfter === hrBefore + 1, JSON.stringify({ hrBefore, hrAfter }));
}

// ---------- 行内项：占位文字包裹形态 ----------
const inlineCases = [
  ['bold', /<(b|strong)[ >]/],
  ['italic', /<i[ >]/],
  ['highlight', /<mark[ >]/],
  ['code', /<code[ >]/],
  ['strikethrough', /<s[ >]/],
];
for (const [act, re] of inlineCases) {
  const { c } = await slashAct(act);
  ok(`斜杠 ${act} 产出占位文字行内包裹`,
    c?.btype === 'paragraph' && c.text === '文字' && re.test(c.html || ''),
    JSON.stringify(c && { text: c.text, html: c.html }));
}
{
  const { c } = await slashAct('hashtag');
  ok('斜杠 hashtag 产出 #文字', c?.text === '#文字' && c.off === 3, JSON.stringify(c && { text: c.text, off: c.off }));
}

// ---------- formula / mathBlock：$ 骨架落点 ----------
{
  const { c } = await slashAct('formula');
  ok('斜杠 formula 产出 $$ 源码态且光标居中',
    c?.btype === 'mdsrc' && c.text === '$$' && c.off === 1, JSON.stringify(c && { text: c.text, off: c.off }));
  await page.keyboard.type('x^2');
  await page.waitForTimeout(600);
  const c2 = await caret();
  ok('斜杠 formula 续打成 $x^2$', c2?.raw === '$x^2$', JSON.stringify(c2?.raw));
}
{
  const { c } = await slashAct('mathBlock');
  ok('斜杠 mathBlock 产出 $$ 空行 $$ 源码态',
    c?.btype === 'mdsrc' && c.text === '$$\n\n$$', JSON.stringify(c?.text));
  await page.keyboard.type('x^2');
  await page.waitForTimeout(600);
  const c2 = await caret();
  ok('斜杠 mathBlock 续打落围栏内空行', c2?.text === '$$\nx^2\n$$', JSON.stringify(c2?.text));
}

// ---------- codeBlock：P0-1 钉（围栏完整） ----------
{
  const { c } = await slashAct('codeBlock');
  ok('斜杠 codeBlock 产出空围栏源码态',
    c?.btype === 'mdsrc' && c.text === '```\n\n```', JSON.stringify(c?.text));
  await page.keyboard.type('let z = 9;');
  await page.waitForTimeout(700);
  const c2 = await caret();
  ok('P0-1 钉：codeBlock 续打落围栏内空行、围栏不碎',
    c2?.text === '```\nlet z = 9;\n```', JSON.stringify(c2?.text));
}

// ---------- link：表单提交落宿段 ----------
{
  const { lb, host } = await openSlash('link');
  await pick('link');
  const form = await page.evaluate(() => !!document.querySelector('.slash-link-form #moment-slash-link-url'));
  ok('斜杠 link 产出链接表单', form);
  await page.fill('#moment-slash-link-url', 'https://example.com/y');
  await page.waitForTimeout(300);
  await page.click('.slash-link-submit');
  await page.waitForTimeout(1100);
  const landed = await page.evaluate(([h, l]) => ({
    // 链接 markdown 落宿段后该段转双态预览（.md-hit[data-bids]），
    // 宿段 data-bid 元素随之消失——两形态都算落宿段
    host: document.querySelector(`[data-bid="${h}"]`)?.textContent
      ?? document.querySelector(`.md-hit[data-bids*="${h}"]`)?.textContent,
    label: document.querySelector(`[data-bid="${l}"]`)?.textContent,
    href: document.querySelector(`.md-hit[data-bids*="${h}"] a`)?.getAttribute('href'),
  }), [host, lb]);
  ok('斜杠 link 提交把链接 markdown 落宿段（不落邻段）',
    !!landed.host && (landed.host.includes('[链接文字](https://example.com/y)')
      || (landed.host.includes('链接文字') && landed.href === 'https://example.com/y'))
      && !landed.label.includes('链接文字'),
    JSON.stringify({ host, lb, landed }));
}

// ---------- 卡片/媒体项：wrap 产出 ----------
for (const act of ['imgTextCard', 'imageTextRow', 'musicCard', 'image', 'gallery']) {
  const before = await wrapCount(act);
  const { c } = await slashAct(act);
  const after = await wrapCount(act);
  ok(`斜杠 ${act} 产出 ${act} wrap 块`, after === before + 1,
    JSON.stringify({ before, after, caretBtype: c?.btype }));
  if (act === 'musicCard') {
    const ph = await page.evaluate(() =>
      document.querySelector('[data-wtype="musicCard"]')?.textContent);
    ok('斜杠 musicCard 呈粘贴链接输入态', !!ph && ph.includes('粘贴音乐链接'), JSON.stringify(ph));
  }
}

await browser.close();
L(fails === 0 ? 'ALL PASS' : `PROBE FAILURES: ${fails}`);
process.exit(fails === 0 ? 0 : 1);
