// 空段行首斜杠混排探针（fix/web-slash-head-mix）：
// 空段 /引用·提示·代码·公式·块公式首插产原子+开子编辑
// 面板（不落块级骨架占整行），改种子提交后光标落原子后、
// 同行续打与再斜杠混排；负对照标题空段维持骨架双态。
// 真斜杠序列+真点击面板行。用法：node tests/probe_slash_head_mix.mjs [base]
import { chromium } from 'playwright-core';
import { makeChecker, zipStore } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
import { mkdirSync } from 'node:fs';
import { homedir } from 'node:os';

const base = process.argv[2] || 'http://localhost:8097/';
const SHOTDIR = process.env.SHOTDIR || `${homedir()}/workspace/your_files/slash-head-mix`;
mkdirSync(SHOTDIR, { recursive: true });
const chk = makeChecker();
const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const mk = (id) => ({
  id, title: id, pinned: false, createdAt: TS, updatedAt: TS,
  doc: [para(`${id}-p`, ''), para(`${id}-tail`, '')],
});
const FIXTURE = ['sh-quote', 'sh-callout', 'sh-code', 'sh-formula', 'sh-math', 'sh-heading', 'sh-bullet', 'sh-number', 'sh-todo']
  .map(mk);
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
page.setDefaultTimeout(12000);
page.on('pageerror', (e) => { if (!String(e).includes('ipapi.co')) console.log('PAGEERROR', String(e).slice(0, 140)); });
const wait = (ms) => page.waitForTimeout(ms);
const state = () => page.evaluate(() => ({
  blocks: [...document.querySelectorAll('.editor-body [data-bid]')].map((e) => ({
    btype: e.dataset.btype || '',
    text: e.innerText.replace(/\n/g, '/'),
    atoms: [...e.querySelectorAll('span.mn-atom')]
      .map((a) => {
        let ty = a.className.replace('mn-atom ', '');
        try { ty = JSON.parse(a.getAttribute('data-mn-atom')).type || ty; } catch (_) {}
        return ty + ':' + a.textContent;
      }),
  })),
  panel: document.querySelector('.slash-link-title')?.textContent || null,
  editor: document.querySelector('.mn-atom-editor')?.value ?? null,
}));

await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
await page.setInputFiles('#file-import', { name: 'sh.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 15000 });
await page.$eval('.backup-modal .backup-btn.secondary', (e) => e.click());
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
chk.ok('夹具导入', true);

async function openCase(id) {
  await page.goto(base + '?open=' + id, { waitUntil: 'domcontentloaded' });
  await page.waitForSelector(`[data-bid="${id}-p"]`, { timeout: 20000 });
  await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 20000 });
  await wait(300);
  await page.click(`[data-bid="${id}-p"]`);
  await wait(250);
}
async function slash(act) {
  await page.keyboard.type('/');
  await wait(350);
  await page.click(`#slash-panel .slash-row[data-act="${act}"]`);
  await wait(700);
}

for (const [id, act, ty] of [
  ['sh-quote', 'quote', 'quote'],
  ['sh-callout', 'callout', 'callout'],
  ['sh-code', 'codeBlock', 'codeBlock'],
  ['sh-formula', 'formula', 'formula'],
  ['sh-math', 'mathBlock', 'mathBlock'],
]) {
  await openCase(id);
  await slash(act);
  let st = await state();
  console.log(id, JSON.stringify(st));
  chk.ok(`${act} 空段首插产原子无骨架`,
    st.blocks[0].atoms.some((a) => a.includes(ty)) && st.blocks[0].btype !== 'mdsrc',
    JSON.stringify(st.blocks[0]));
  chk.ok(`${act} 插入即开面板`, st.editor !== null, `panel=${st.panel}`);
  // 面板种子全选，键入内容替换，Enter 提交
  await page.keyboard.type('甲');
  await wait(200);
  await page.keyboard.press('Enter');
  await wait(600);
  // 提交后光标落原子后，同行续打
  await page.keyboard.type('乙追加');
  await wait(500);
  st = await state();
  console.log(id + '-append', JSON.stringify(st.blocks[0]));
  chk.ok(`${act} 提交后同行追加`,
    st.blocks[0].atoms.some((a) => a.includes(ty) && a.includes('甲'))
      && st.blocks[0].text.includes('乙追加'),
    JSON.stringify(st.blocks[0]));
  await page.screenshot({ path: `${SHOTDIR}/probe-${act}.png` });
}

// 再斜杠第二原子同行（引用后插提示）
{
  await openCase('sh-quote');
  await page.keyboard.press('End');
  await slash('callout');
  const st = await state();
  chk.ok('首插后第二斜杠同行', st.blocks[0].atoms.length >= 2,
    JSON.stringify(st.blocks[0]));
  await page.keyboard.press('Escape');
  await wait(300);
}

// 三型形态（2026-12-14 裁定续作）：标题/列表/待办空段
// 保留块级骨架（结构/续行/勾选），回车续行/下行，
// 第二斜杠升格逐项原子全保+同行追加（旧多项吞项）。
{
  await openCase('sh-heading');
  await slash('heading1');
  let st = await state();
  chk.ok('标题空段维持骨架', st.blocks[0].btype === 'mdsrc',
    JSON.stringify(st.blocks[0]));
  await page.keyboard.type('甲');
  await wait(300);
  await page.keyboard.press('End');
  await slash('quote');
  st = await state();
  chk.ok('标题骨架升格+引用同行',
    st.blocks[0].atoms.some((a) => a.includes('heading') && a.includes('甲'))
      && st.blocks[0].atoms.some((a) => a.includes('quote')),
    JSON.stringify(st.blocks[0]));
}
for (const [id, act, ty] of [
  ['sh-bullet', 'bulletList', 'bullet'],
  ['sh-number', 'numberList', 'number'],
  ['sh-todo', 'todo', 'todo'],
]) {
  await openCase(id);
  await slash(act);
  let st = await state();
  chk.ok(`${act} 空段维持骨架续行型`, st.blocks[0].btype === 'mdsrc',
    JSON.stringify(st.blocks[0]));
  await page.keyboard.type('甲');
  await wait(300);
  await page.keyboard.press('Enter');
  await wait(500);
  await page.keyboard.type('乙');
  await wait(400);
  st = await state();
  chk.ok(`${act} 回车续项`, st.blocks[0].text.includes('甲') && st.blocks[0].text.includes('乙'),
    JSON.stringify(st.blocks[0]));
  await page.keyboard.press('End');
  await slash('quote');
  st = await state();
  const itemAtoms = st.blocks[0].atoms.filter((a) => a.includes(ty));
  chk.ok(`${act} 第二斜杠逐项升格全保`,
    itemAtoms.some((a) => a.includes('甲')) && itemAtoms.some((a) => a.includes('乙'))
      && st.blocks[0].atoms.some((a) => a.includes('quote')),
    JSON.stringify(st.blocks[0]));
  await page.keyboard.type('丙追加');
  await wait(400);
  st = await state();
  chk.ok(`${act} 升格后同行追加`, st.blocks[0].text.includes('丙追加'),
    JSON.stringify(st.blocks[0]));
  await page.screenshot({ path: `${SHOTDIR}/probe-${act}.png` });
}

await browser.close();
chk.finish('probe_slash_head_mix');
