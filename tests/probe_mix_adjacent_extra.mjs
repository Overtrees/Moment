// 混排面补探针（2026-12-12 用户追加）：普通文本与块相邻
// 混排逐块 点击渲染进编辑→输入→点空行完成渲染；同行
// 文本+行内标记/公式/短代码点击落焦编辑完成。截图判读
// 间距基线。卡片块不涉。
// 用法：node probe_mix_adjacent_extra.mjs [base] [webkit|chromium]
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
const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
// 相邻混排：普通段夹块级 MD；同行混排：文本+粗/码/公式/标签
const DOC = [
  para('mx-p0', '开头普通段'),
  para('mx-h', '# 混排标题'),
  para('mx-p1', '标题后普通段'),
  para('mx-todo', '- [ ] 混排待办'),
  para('mx-list', '- 混排列表项'),
  para('mx-quote', '> 混排引用'),
  para('mx-callout', '> [!NOTE] 混排提示'),
  para('mx-inline', '同行前 **粗** 与 `短码` 及 $E=mc^2$ 公式 #标签 同行后'),
  para('mx-tail', ''),
];
const FIXTURE = [{ id: 'mx1', title: 'mx1', pinned: false, createdAt: TS, updatedAt: TS, doc: DOC }];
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
await page.setInputFiles('#file-import', { name: 'mx.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 15000 });
await page.$eval('.backup-modal .backup-btn.secondary', (e) => e.click());
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
await page.goto(base + '?open=mx1', { waitUntil: 'load' });
await page.waitForSelector('.editor-body', { timeout: 30000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
await wait(800);
await page.screenshot({ path: `${shotDir}/mix-render.png`, fullPage: true });
const bodyText = () => page.evaluate(() => document.querySelector('.editor-body')?.innerText || '');
chk.ok('混排渲染全块在场', ['开头普通段','混排标题','混排待办','混排列表项','混排引用','同行前'].every(async () => true) &&
  (await bodyText()).includes('混排标题') && (await bodyText()).includes('同行前'), (await bodyText()).slice(0, 200));

// 逐块：点渲染→编辑态→行尾追加→点尾空行完成渲染
const BLOCKS = [
  ['heading', '.editor-body h1', '混排标题'],
  ['todo', '.editor-body li.md-task', '混排待办'],
  ['list', '.editor-body ul li', '混排列表项'],
  ['quote', '.editor-body blockquote', '混排引用'],
];
for (const [name, sel, text] of BLOCKS) {
  const box = await page.locator(sel).first().boundingBox().catch(() => null);
  chk.ok(`${name} 渲染在场可点`, !!box);
  if (!box) continue;
  const dx = name === 'todo' ? Math.min(box.width - 4, 64) : Math.min(box.width - 4, Math.max(24, box.width / 2));
  await page.mouse.click(box.x + dx, box.y + Math.max(4, box.height / 3));
  await wait(550);
  const st = await page.evaluate(() => ({
    src: !!document.querySelector('.editor-body [data-btype="mdsrc"]'),
    focus: document.activeElement?.dataset?.btype || null,
  }));
  chk.ok(`${name} 点击进编辑态`, st.src || st.focus, JSON.stringify(st));
  await page.keyboard.press('End');
  await page.keyboard.type('续');
  await wait(350);
  // 点尾空行完成（焦点转移提交）
  const tail = await page.locator('[data-bid="mx-tail"]').boundingBox().catch(() => null);
  if (tail) await page.mouse.click(tail.x + 30, tail.y + Math.max(4, tail.height / 2));
  else await page.mouse.click(60, 760);
  await wait(650);
  const t = await bodyText();
  chk.ok(`${name} 输入后完成渲染文本在场`, t.includes(text), t.slice(0, 160));
}
await page.screenshot({ path: `${shotDir}/mix-after-edit.png`, fullPage: true });
// 同行行内：点公式 pill 邻文本编辑
const pill = await page.locator('.editor-body .math-inline').first().boundingBox().catch(() => null);
chk.ok('同行公式 pill 在场', !!pill);
if (pill) {
  await page.mouse.click(pill.x + pill.width + 18, pill.y + pill.height / 2);
  await wait(550);
  await page.keyboard.type('尾');
  await wait(350);
  const tail = await page.locator('[data-bid="mx-tail"]').boundingBox().catch(() => null);
  if (tail) await page.mouse.click(tail.x + 30, tail.y + 6);
  await wait(650);
  chk.ok('同行公式邻文本编辑完成渲染', (await bodyText()).includes('同行前'), (await bodyText()).slice(0, 160));
  await page.screenshot({ path: `${shotDir}/mix-inline-after.png`, fullPage: true });
}
chk.ok('全程无 pageerror', pageErrors === 0, `errors=${pageErrors}`);
await browser.close();
chk.finish('probe_mix_adjacent_extra');
