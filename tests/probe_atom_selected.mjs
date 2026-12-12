// 原子整选输入探针（2026-12-12 云浏览器实测根治）：
// 点引用原子整选后打字/组字/粘贴须进子编辑（型保真、
// 不替换销毁），退格整删保邻文；第二次斜杠插入触发
// 字符 / 须被消费不残留。真按键 chromium。
// 用法：node tests/probe_atom_selected.mjs [base]
import { chromium } from 'playwright-core';
import { makeChecker, zipStore } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
import { mkdirSync } from 'node:fs';
import { homedir } from 'node:os';

const base = process.argv[2] || 'http://localhost:8096/';
const SHOTDIR = process.env.SHOTDIR || `${homedir()}/workspace/your_files/atom-web-shots`;
mkdirSync(SHOTDIR, { recursive: true });
const chk = makeChecker();
const TS = '2026-01-01T00:00:00.000Z';
const para = (id, children) => ({ id, type: 'paragraph', children });
const atomPara = (id) => para(id + '-p', [
  { text: '前文甲' },
  { id: id + '-atom', type: 'quote', children: [{ text: '引用文字' }] },
  { text: '后文乙' },
]);
const CASES = ['typing', 'paste', 'composition', 'backspace', 'second-slash'];
const FIXTURE = CASES.map((c) => ({
  id: 'as-' + c, title: 'as-' + c, pinned: false, createdAt: TS, updatedAt: TS,
  doc: [atomPara('as-' + c), para('as-' + c + '-tail', [{ text: '' }])],
}));
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
page.setDefaultTimeout(10000);
let pageErrors = 0;
page.on('pageerror', (e) => { if (!String(e).includes('ipapi.co')) { pageErrors++; console.log('PAGEERROR', String(e).slice(0, 140)); } });
const wait = (ms) => page.waitForTimeout(ms);
const bodyText = () => page.evaluate(() => (document.querySelector('.editor-body')?.innerText || '').replace(/\n+/g, '|'));
const atomInfo = () => page.evaluate(() => {
  const sp = document.querySelector('.editor-body span.mn-atom-quote');
  const ta = document.querySelector('.mn-atom-editor');
  return {
    atom: sp ? sp.textContent : null,
    editor: ta ? ta.value : null,
    sel: String(window.getSelection()),
  };
});
async function finish(id) {
  const tail = await page.locator(`[data-bid="${id}-tail"]`).boundingBox().catch(() => null);
  if (tail) await page.mouse.click(tail.x + 30, tail.y + Math.max(4, tail.height / 2));
  await wait(500);
}
async function openCase(c) {
  const id = 'as-' + c;
  await page.goto(base + '?open=' + id, { waitUntil: 'domcontentloaded' });
  await page.waitForSelector(`[data-bid="${id}-p"] span.mn-atom-quote`, { timeout: 20000 });
  await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 20000 });
  await wait(300);
  return id;
}
async function selectAtom() {
  // 跨用例焦点守卫可能预选原子：此时再点按协议进子编
  // 辑（产品语义），探针须先关编辑/认既有整选，不盲点。
  let st = await atomInfo();
  if (st.editor !== null) {
    await page.keyboard.press('Escape');
    await wait(300);
    st = await atomInfo();
  }
  if (st.sel === '引用文字' && st.editor === null) return st;
  const box = await page.locator('.editor-body span.mn-atom-quote').boundingBox();
  await page.mouse.click(box.x + box.width / 2, box.y + box.height / 2);
  await wait(350);
  const st2 = await atomInfo();
  console.log('selectAtom', JSON.stringify(st2));
  return st2;
}

await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
await page.setInputFiles('#file-import', { name: 'as.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 15000 });
await page.$eval('.backup-modal .backup-btn.secondary', (e) => e.click());
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
chk.ok('夹具导入', true);

// typing：整选后打 Q9 进子编辑，提交后胶囊在、内文 Q9
{
  const id = await openCase('typing');
  const sel = await selectAtom();
  chk.ok('typing 整选在场', sel.sel === '引用文字', JSON.stringify(sel));
  await page.keyboard.type('Q9');
  await wait(400);
  const st = await atomInfo();
  chk.ok('typing 进子编辑初值保原内容', st.editor === '引用文字Q9', JSON.stringify(st));
  await page.screenshot({ path: `${SHOTDIR}/selected-typing.png` });
  await finish(id);
  const after = await atomInfo();
  const body = await bodyText();
  chk.ok('typing 提交胶囊保真内文追加', after.atom === '引用文字Q9' && body.includes('前文甲') && body.includes('后文乙'),
    JSON.stringify({ after, body }));
}
// paste：整选后粘贴进子编辑
{
  const id = await openCase('paste');
  await selectAtom();
  await page.evaluate(() => {
    const dt = new DataTransfer();
    dt.setData('text/plain', '粘贴文');
    document.activeElement.dispatchEvent(new ClipboardEvent('paste', { clipboardData: dt, bubbles: true, cancelable: true }));
  });
  await wait(400);
  const st = await atomInfo();
  chk.ok('paste 进子编辑初值保原内容', st.editor === '引用文字粘贴文', JSON.stringify(st));
  await finish(id);
  const after = await atomInfo();
  chk.ok('paste 提交胶囊保真', after.atom === '引用文字粘贴文', JSON.stringify(after));
}
// composition：整选后组字进子编辑（CDP IME）
{
  const id = await openCase('composition');
  await selectAtom();
  const cdp = await ctx.newCDPSession(page);
  await cdp.send('Input.imeSetComposition', { text: '组', selectionStart: 1, selectionEnd: 1 });
  await wait(400);
  const st = await atomInfo();
  chk.ok('composition 进子编辑', st.editor !== null, JSON.stringify(st));
  await cdp.send('Input.insertText', { text: '组字文' });
  await wait(300);
  await page.screenshot({ path: `${SHOTDIR}/selected-composition.png` });
  await finish(id);
  const after = await atomInfo();
  const body = await bodyText();
  chk.ok('composition 提交胶囊保真', !!after.atom && after.atom.includes('引用文字') && after.atom.includes('组字文')
    && body.includes('前文甲') && body.includes('后文乙'), JSON.stringify({ after, body }));
}
// backspace：整选退格整删、邻文保真
{
  const id = await openCase('backspace');
  await selectAtom();
  await page.keyboard.press('Backspace');
  await wait(500);
  const after = await atomInfo();
  const body = await bodyText();
  chk.ok('backspace 整删邻文保真', after.atom === null && body.includes('前文甲后文乙'),
    JSON.stringify({ after, body }));
  await finish(id);
  const body2 = await bodyText();
  chk.ok('backspace 完成不复活', !body2.includes('引用文字') && body2.includes('前文甲后文乙'), body2);
}
// second-slash：原子后第二次斜杠插入 callout，/ 不残留
{
  const id = await openCase('second-slash');
  await page.click(`[data-bid="${id}-p"]`);
  await wait(200);
  await page.keyboard.press('End');
  await page.keyboard.type('/');
  const row = '#slash-panel .slash-row[data-act="callout"]';
  await page.waitForSelector(row, { timeout: 5000 });
  await page.click(row);
  await wait(500);
  await page.keyboard.type('B文');
  await finish(id);
  const body = await bodyText();
  const atoms = await page.evaluate(() => [...document.querySelectorAll('.editor-body span.mn-atom')]
    .map((e) => e.className + ':' + e.textContent));
  chk.ok('second-slash 双原子在场', atoms.length === 2, JSON.stringify(atoms));
  chk.ok('second-slash 触发字符不残留', !body.includes('/'), body);
  chk.ok('second-slash 前后文保真', body.includes('前文甲') && body.includes('后文乙') && body.includes('B文'), body);
  await page.screenshot({ path: `${SHOTDIR}/second-slash.png` });
}
chk.ok('全程零 pageerror', pageErrors === 0, `errors=${pageErrors}`);
await browser.close();
chk.finish('probe_atom_selected');
