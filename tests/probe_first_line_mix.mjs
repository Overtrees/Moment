// 首行/触发路径混排矩阵探针（fix/first-line-mix）：
// 开头型（空段骨架/文本）× 插入位置（段首/中/尾）×
// 触发路径（直点/组字过滤长短/回车后/点空行渲染后/
// 整选后/退格后/粘贴后）真序列逐项实测。断言行为：
// 原子同行并存、文本保真、无 MD 源码整行接管、无斜杠
// 查询残留。用法：node tests/probe_first_line_mix.mjs [base]
import { chromium } from 'playwright-core';
import { makeChecker, zipStore } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
import { mkdirSync } from 'node:fs';
import { homedir } from 'node:os';

const base = process.argv[2] || 'http://localhost:8097/';
const SHOTDIR = process.env.SHOTDIR || `${homedir()}/workspace/your_files/atom-web-shots`;
mkdirSync(SHOTDIR, { recursive: true });
const chk = makeChecker();
const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const mk = (id, text) => ({
  id, title: id, pinned: false, createdAt: TS, updatedAt: TS,
  doc: [para(`${id}-p`, text), para(`${id}-tail`, '')],
});
const FIXTURE = [
  mk('fl-empty', ''), mk('fl-head', '甲乙丙'), mk('fl-mid', '甲乙丙'),
  mk('fl-tail', '甲乙丙'), mk('fl-enter', '甲'), mk('fl-render', ''),
  mk('fl-select', '甲乙丙'), mk('fl-back', '甲乙'), mk('fl-paste', ''),
  mk('fl-hskel', ''), mk('fl-tskel', ''), mk('fl-long', '甲'),
  mk('fl-short', '甲'),
];
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
page.setDefaultTimeout(12000);
let pageErrors = 0;
page.on('pageerror', (e) => { if (!String(e).includes('ipapi.co')) { pageErrors++; console.log('PAGEERROR', String(e).slice(0, 140)); } });
const wait = (ms) => page.waitForTimeout(ms);
const state = () => page.evaluate(() => ({
  text: (document.querySelector('.editor-body')?.innerText || '').replace(/\n+/g, '|'),
  atoms: [...document.querySelectorAll('.editor-body span.mn-atom')]
    .map((e) => e.className.replace('mn-atom ', '') + ':' + e.textContent),
  mdsrc: !!document.querySelector('.editor-body [data-btype="mdsrc"]'),
}));

await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
await page.setInputFiles('#file-import', { name: 'fl.zip', mimeType: 'application/zip', buffer: fixtureZip });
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
// 直点：/ 后直接点行（无过滤词）
async function slashDirect(act) {
  await page.keyboard.type('/');
  await wait(350);
  await page.click(`#slash-panel .slash-row[data-act="${act}"]`);
  await wait(550);
}
// 组字过滤：/ 后拼音组字未上屏再点行
async function slashIme(act, query) {
  await page.keyboard.type('/');
  const cdp = await ctx.newCDPSession(page);
  await cdp.send('Input.imeSetComposition',
    { text: query, selectionStart: query.length, selectionEnd: query.length });
  await wait(350);
  await page.click(`#slash-panel .slash-row[data-act="${act}"]`);
  await wait(550);
}
async function expectMix(name, types, texts) {
  const st = await state();
  console.log(name, JSON.stringify(st));
  chk.ok(`${name} 原子并存`, types.every((t) => st.atoms.some((a) => a.includes(t))),
    JSON.stringify(st.atoms));
  chk.ok(`${name} 文本保真`, texts.every((t) => st.text.includes(t)), st.text);
  chk.ok(`${name} 无源码接管/无斜杠残留`, !st.mdsrc && !st.text.includes('/'), st.text);
  return st;
}

// A 首行：空段 /引用（原子+面板改种子）→ 文本 → 段尾 /标题
{
  await openCase('fl-empty');
  await slashDirect('quote');
  await page.keyboard.type('甲');
  await page.keyboard.press('Enter'); // 面板提交，光标落原子后
  await page.waitForFunction(() => !document.querySelector('.mn-atom-editor'), null, { timeout: 8000 });
  await page.keyboard.press('End');
  await slashIme('heading1', 'biaoti');
  await expectMix('A引用开头', ['quote', 'heading'], ['甲']);
  await page.screenshot({ path: `${SHOTDIR}/first-line-mix.png` });
}
// B 文本段首插入
{
  await openCase('fl-head');
  await page.keyboard.press('Home');
  await slashDirect('quote');
  await expectMix('B段首', ['quote'], ['甲乙丙']);
}
// C 文本段中插入（组字）
{
  await openCase('fl-mid');
  await page.keyboard.press('Home');
  await page.keyboard.press('ArrowRight');
  await slashIme('quote', 'yinyong');
  await expectMix('C段中', ['quote'], ['甲', '乙丙']);
}
// D 文本段尾直点
{
  await openCase('fl-tail');
  await page.keyboard.press('End');
  await slashDirect('todo');
  await expectMix('D段尾', ['todo'], ['甲乙丙']);
}
// E 回车后新段骨架再混
{
  await openCase('fl-enter');
  await page.keyboard.press('End');
  await page.keyboard.press('Enter');
  await wait(300);
  await slashDirect('quote');
  await page.keyboard.type('乙');
  await page.keyboard.press('Enter'); // 面板提交
  await page.waitForFunction(() => !document.querySelector('.mn-atom-editor'), null, { timeout: 8000 });
  await page.keyboard.press('End');
  await slashDirect('todo');
  await expectMix('E回车后', ['quote', 'todo'], ['甲', '乙']);
}
// F 点空行渲染后重进骨架段再混
{
  await openCase('fl-render');
  await slashDirect('quote');
  await page.keyboard.type('甲');
  await page.mouse.click(60, 760);
  await wait(600);
  const st = await state();
  console.log('F渲染态', JSON.stringify(st));
  await page.click('[data-bid="fl-render-p"]');
  await wait(400);
  await page.keyboard.press('End');
  await slashDirect('heading1');
  await expectMix('F渲染后', ['quote', 'heading'], ['甲']);
}
// G 整选替换后斜杠混排（整选打字不销毁段、续混成立）
{
  await openCase('fl-select');
  await page.keyboard.press('Home');
  await page.keyboard.press('Shift+End');
  await wait(250);
  await page.keyboard.type('甲');
  await wait(300);
  await page.keyboard.press('End');
  await slashDirect('quote');
  await expectMix('G整选后', ['quote'], ['甲']);
}
// H 退格删原子后继续混
{
  await openCase('fl-back');
  await page.keyboard.press('End');
  await slashDirect('quote');
  await page.keyboard.press('Backspace');
  await wait(350);
  await slashDirect('todo');
  await expectMix('H退格后', ['todo'], ['甲乙']);
}
// I 粘贴文本后斜杠
{
  await openCase('fl-paste');
  await page.evaluate(() => {
    const el = document.querySelector('[data-bid="fl-paste-p"] [contenteditable], [data-bid="fl-paste-p"]');
    const dt = new DataTransfer();
    dt.setData('text/plain', '粘贴甲乙');
    el.dispatchEvent(new ClipboardEvent('paste', { clipboardData: dt, bubbles: true, cancelable: true }));
  });
  await wait(500);
  await page.keyboard.press('End');
  await slashDirect('quote');
  await expectMix('I粘贴后', ['quote'], ['粘贴甲乙']);
}
// J 标题骨架开头再混引用
{
  await openCase('fl-hskel');
  await slashDirect('heading1');
  await page.keyboard.type('甲');
  await page.keyboard.press('End');
  await slashDirect('quote');
  await expectMix('J标题开头', ['heading', 'quote'], ['甲']);
}
// K 待办骨架开头再混引用
{
  await openCase('fl-tskel');
  await slashDirect('todo');
  await page.keyboard.type('甲');
  await page.keyboard.press('End');
  await slashDirect('quote');
  await expectMix('K待办开头', ['todo', 'quote'], ['甲']);
}
// L 过滤词长（全拼）/ M 过滤词短（首字母）
{
  await openCase('fl-long');
  await page.keyboard.press('End');
  await slashIme('quote', 'yinyong');
  await expectMix('L长过滤', ['quote'], ['甲']);
  await openCase('fl-short');
  await page.keyboard.press('End');
  await slashIme('quote', 'y');
  await expectMix('M短过滤', ['quote'], ['甲']);
}
chk.ok('全程零 pageerror', pageErrors === 0, `errors=${pageErrors}`);
await browser.close();
chk.finish('probe_first_line_mix');
