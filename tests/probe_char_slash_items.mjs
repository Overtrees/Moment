// 特征探针（Phase 0 线 B）：斜杠 25 项逐项产出形态。
// 既有覆盖：probe_slash_anchor 只锁面板锚定 + 键盘删块；
// smoke w2 只点 todo 一项；probe_md_bistate MB 面点过
// quote/paragraph/todo/formula。本探针按 render.rs
// SLASH_CMDS 全表逐项走真实用户路径（点段末 → 回车新段 →
// 用法：node probe_char_slash_items.mjs [base]
import { chromium } from 'playwright-core';
import { makeChecker, zipStore } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';

const base = process.argv[2] || 'http://localhost:8096/';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });

const chk = makeChecker();
const ok = chk.ok;
const L = chk.L;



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
    selText: String(s),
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
  ['bulletList', '- 列表项', 2, 'X', '- X'], // 种子选中打字替换（2026-12-08 裁定，旧期望 - X列表项 随改判更新）
  ['numberList', '1. 列表项', 3, 'X', '1. X'],
  ['callout', '> [!NOTE] 提示内容', 10, 'X', '> [!NOTE] X'],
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

// ---------- divider：选即渲染 hr + 尾随空段（斜杠混合批改判，
// 旧期望 --- 源码编辑态回车提交随改判更新） ----------
{
  const hrBefore = await page.evaluate(() => document.querySelectorAll('.editor-body hr').length);
  const { c } = await slashAct('divider');
  const hrAfter = await page.evaluate(() => document.querySelectorAll('.editor-body hr').length);
  ok('斜杠 divider 选即渲染 hr 且光标落尾随段',
    hrAfter === hrBefore + 1 && c?.btype === 'paragraph',
    JSON.stringify({ hrBefore, hrAfter, btype: c?.btype }));
  await page.keyboard.type('文');
  await page.waitForTimeout(600);
  const c2 = await caret();
  ok('斜杠 divider 尾随段可打字', c2?.text === '文', JSON.stringify(c2?.text));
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
  // 种子选中改判（2026-12-08）：光标锚在 # 后、种子「文字」选中待替换
  ok('斜杠 hashtag 产出 #文字且种子选中',
    (c?.text || '').replace(/\u200b/g, '') === '#文字' && c.off === 1 && c.selText === '文字',
    JSON.stringify(c && { text: c.text, off: c.off, selText: c.selText }));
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
L(chk.fails === 0 ? 'ALL PASS' : `PROBE FAILURES: ${chk.fails}`);
process.exit(chk.fails === 0 ? 0 : 1);
