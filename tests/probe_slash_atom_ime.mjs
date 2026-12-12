// 斜杠插入同行原子真序列探针（fix/slash-insert-atom-mix）：
// 已有文本段逐次 /+组字查询（拼音未上屏）选标题/引用/
// 待办，三原子同行并存、前后文保真、查询不落正文、不
// 落 MD 源码整行接管。负对照：空段同路仍块级本体。
// 用法：node tests/probe_slash_atom_ime.mjs [base]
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
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const FIXTURE = [
  { id: 'sa-mix', title: 'sa-mix', pinned: false, createdAt: TS, updatedAt: TS,
    doc: [para('sa-mix-p', '测试文本'), para('sa-mix-tail', '')] },
  { id: 'sa-empty', title: 'sa-empty', pinned: false, createdAt: TS, updatedAt: TS,
    doc: [para('sa-empty-p', ''), para('sa-empty-tail', '')] },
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
const state = (bid) => page.evaluate((b) => {
  const el = document.querySelector(`[data-bid="${b}"]`);
  return {
    text: (document.querySelector('.editor-body')?.innerText || '').replace(/\n+/g, '|'),
    atoms: [...document.querySelectorAll('.editor-body span.mn-atom')]
      .map((e) => e.className.replace('mn-atom ', '') + ':' + e.textContent),
    mdsrc: !!document.querySelector('.editor-body [data-btype="mdsrc"]'),
    btype: el?.dataset.btype || null,
  };
}, bid);

await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
await page.setInputFiles('#file-import', { name: 'sa.zip', mimeType: 'application/zip', buffer: fixtureZip });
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
  await page.keyboard.press('End');
}
async function slashIme(act, query) {
  await page.keyboard.type('/');
  const cdp = await ctx.newCDPSession(page);
  await cdp.send('Input.imeSetComposition',
    { text: query, selectionStart: query.length, selectionEnd: query.length });
  await wait(350);
  const row = `#slash-panel .slash-row[data-act="${act}"]`;
  await page.waitForSelector(row, { timeout: 6000 });
  await page.click(row);
  await wait(550);
}

// 混排真序列：文本→/标题→甲→/引用→乙→/待办→丙
{
  await openCase('sa-mix');
  for (const [act, q, after] of [['heading1', 'biaoti', '甲'],
                                 ['quote', 'yinyong', '乙'],
                                 ['todo', 'daiban', '丙']]) {
    await slashIme(act, q);
    const st = await state('sa-mix-p');
    console.log('after', act, JSON.stringify(st));
    chk.ok(`${act} 原子插入不整行接管`, !st.mdsrc && st.atoms.length >= 1, JSON.stringify(st));
    await page.keyboard.type(after);
    await wait(300);
  }
  await page.mouse.click(60, 760);
  await wait(600);
  const st = await state('sa-mix-p');
  console.log('final', JSON.stringify(st));
  chk.ok('三原子同行并存', st.atoms.length === 3
    && st.atoms[0].includes('heading') && st.atoms[1].includes('quote')
    && st.atoms[2].includes('todo'), JSON.stringify(st.atoms));
  chk.ok('前后文保真', ['测试文本', '甲', '乙', '丙'].every((t) => st.text.includes(t)), st.text);
  chk.ok('组字查询不落正文', !/biaoti|yinyong|daiban/.test(st.text), st.text);
  chk.ok('无斜杠残留/无源码态', !st.text.includes('/') && !st.mdsrc, st.text);
  await page.screenshot({ path: `${SHOTDIR}/slash-atom-ime-mix.png` });
}
// 负对照：空段组字查询选标题仍块级本体（骨架编辑态）
{
  await openCase('sa-empty');
  await slashIme('heading1', 'ti');
  const st = await state('sa-empty-p');
  console.log('empty', JSON.stringify(st));
  chk.ok('空段维持块级本体', st.mdsrc || st.atoms.length === 0, JSON.stringify(st));
}
chk.ok('全程零 pageerror', pageErrors === 0, `errors=${pageErrors}`);
await browser.close();
chk.finish('probe_slash_atom_ime');
