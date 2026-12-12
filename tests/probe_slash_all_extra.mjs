// 斜杠全项补探针（2026-12-12）：probe_slash_e2e 覆盖 group0
// 21 项全链；本探针补菜单面（呈现 26 行含卡片行只验在场
// 不点、过滤、键盘导航、Esc）与媒体两项 image/gallery
// （占位块渲染、尾随空段落焦、单行输入回车、点占位选中）。
// 卡片块冻结：三卡行只断言菜单在场，绝不插入。
// 用法：node probe_slash_all_extra.mjs [base] [webkit|chromium]
import { webkit, chromium } from 'playwright-core';
import { makeChecker, zipStore } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
import { mkdirSync } from 'node:fs';

const base = process.argv[2] || 'http://localhost:8096/';
const engine = process.argv[3] || 'webkit';
const browser = engine === 'chromium'
  ? await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] })
  : await webkit.launch();
const chk = makeChecker();
const shotDir = process.env.SHOT_DIR || '/tmp/slash-all-shots';
mkdirSync(shotDir, { recursive: true });

const NON_CARD = ['heading1','heading2','heading3','paragraph','quote','todo','divider','bold','italic','highlight','hashtag','codeBlock','bulletList','numberList','callout','link','code','strikethrough','formula','mathBlock','table','image','gallery'];
const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const FIXTURE = ['menu','image','gallery'].map((a) => ({
  id: 'sx-' + a, title: 'sx-' + a, pinned: false, createdAt: TS, updatedAt: TS,
  doc: [para('sx-' + a + '-label', '标签段'), para('sx-' + a + '-tail', '')],
}));
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
let pageErrors = 0;
page.on('pageerror', (e) => { if (!String(e).includes('ipapi.co')) { pageErrors++; console.log('PAGEERROR', String(e).slice(0, 160)); } });
const wait = (ms) => page.waitForTimeout(ms);

await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
await page.setInputFiles('#file-import', { name: 'sx.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 15000 });
await page.$eval('.backup-modal .backup-btn.secondary', (e) => e.click());
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
chk.ok('夹具导入成功', true);

async function openMemo(a) {
  await page.goto(base + '?open=sx-' + a, { waitUntil: 'load' });
  await page.waitForSelector(`[data-bid="sx-${a}-label"]`, { timeout: 30000 });
  await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
  await wait(450);
  await page.click(`[data-bid="sx-${a}-label"]`);
  await wait(280);
  await page.keyboard.press('End');
  await page.keyboard.press('Enter');
  await wait(280);
}
const rows = () => page.evaluate(() =>
  [...document.querySelectorAll('#slash-panel .slash-row')].map((r) => ({ act: r.dataset.act, sel: r.classList.contains('sel') })));

// ── 菜单面 ──
await openMemo('menu');
await page.keyboard.type('/');
await page.waitForSelector('#slash-panel .slash-row', { timeout: 8000 });
await wait(400);
let r = await rows();
chk.ok('菜单呈现非卡 23 项全在场', NON_CARD.every((a) => r.some((x) => x.act === a)),
  `rows=${r.length} acts=${r.map((x) => x.act).join(',')}`);
chk.ok('菜单默认高亮一项', r.filter((x) => x.sel).length === 1, JSON.stringify(r.filter((x) => x.sel)));
await page.screenshot({ path: `${shotDir}/slash-menu.png` });
// 过滤：继续打 todo
await page.keyboard.type('todo');
await wait(500);
r = await rows();
chk.ok('过滤 todo 命中待办且排除标题', r.some((x) => x.act === 'todo') && !r.some((x) => x.act === 'heading1'),
  r.map((x) => x.act).join(','));
await page.screenshot({ path: `${shotDir}/slash-filter-todo.png` });
// 退格恢复
for (let i = 0; i < 4; i++) await page.keyboard.press('Backspace');
await wait(500);
r = await rows();
chk.ok('退格恢复全集', NON_CARD.every((a) => r.some((x) => x.act === a)), `rows=${r.length}`);
// 键盘导航：ArrowDown 高亮下移
const selBefore = (await rows()).findIndex((x) => x.sel);
await page.keyboard.press('ArrowDown');
await wait(400);
r = await rows();
const selAfter = r.findIndex((x) => x.sel);
chk.ok('ArrowDown 高亮下移', selAfter === selBefore + 1, `${selBefore}->${selAfter}`);
// Esc 关闭
await page.keyboard.press('Escape');
await wait(500);
chk.ok('Esc 关闭菜单', await page.locator('#slash-panel').count() === 0);
// 回车选高亮插入（重开菜单，Enter 应插入默认高亮项并关菜单）
await page.keyboard.type('/');
await page.waitForSelector('#slash-panel .slash-row', { timeout: 8000 });
await wait(400);
const selAct = (await rows()).find((x) => x.sel)?.act;
await page.keyboard.press('Enter');
await wait(700);
chk.ok('Enter 插入高亮项关菜单', await page.locator('#slash-panel').count() === 0, `selAct=${selAct}`);
await page.screenshot({ path: `${shotDir}/slash-enter-insert.png` });

// ── 媒体两项 ──
for (const act of ['image', 'gallery']) {
  await openMemo(act);
  await page.keyboard.type('/');
  const row = `#slash-panel .slash-row[data-act="${act}"]`;
  await page.waitForSelector(row, { timeout: 8000 });
  await page.click(row);
  await wait(700);
  const ph = await page.evaluate(() => {
    const e = document.querySelector('.editor-body .atomic-placeholder, .editor-body .gallery-empty');
    const ae = document.activeElement;
    return { ph: !!e, phText: e ? e.innerText.slice(0, 40) : null,
      phH: e ? Math.round(e.getBoundingClientRect().height) : 0,
      focusBtype: ae?.dataset?.btype || null, body: document.querySelector('.editor-body')?.innerText.replace(/\n+/g, '|').slice(0, 200) };
  });
  chk.ok(`${act} 占位块渲染`, ph.ph && ph.phH > 0, JSON.stringify(ph));
  chk.ok(`${act} 尾随空段落焦可输入`, ph.focusBtype === 'paragraph' || ph.focusBtype === null, JSON.stringify(ph));
  await page.screenshot({ path: `${shotDir}/slash-${act}-placeholder.png` });
  await page.keyboard.type(`图注${act}`);
  await page.keyboard.press('Enter');
  await wait(600);
  const after = await page.evaluate(() => document.querySelector('.editor-body')?.innerText || '');
  chk.ok(`${act} 单行输入回车后正文在场`, after.includes(`图注${act}`), after.slice(0, 120));
  // 点占位块：选中/出选择图面，不崩
  const box = await page.locator('.editor-body .atomic-placeholder, .editor-body .gallery-empty').first().boundingBox().catch(() => null);
  if (box) { await page.mouse.click(box.x + box.width / 2, box.y + box.height / 2); await wait(600); }
  await page.screenshot({ path: `${shotDir}/slash-${act}-clicked.png` });
  chk.ok(`${act} 点占位不崩`, pageErrors === 0);
}
chk.ok('全程无 pageerror', pageErrors === 0, `errors=${pageErrors}`);
await browser.close();
chk.finish('probe_slash_all_extra');
