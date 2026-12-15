// 专用探针：新建未编辑不保存（用户 2026-12-15）。
// 判据 = 创建指纹 vs 退出指纹全字段等值（doc/title/bg/
// avatar，单源 rust/apps/web/src/new_note.rs）；新建延迟
// 落盘，首笔偏离才写库。
//  ① 新建→直接返回：列表无新条 + Diag discard via=back
//     + 刷新后仍无（未落盘实证）
//  ② 新建→只改标题→返回：保存，刷新仍在
//  ③ 新建→只改正文→返回：保存
//  ④ 新建→只改头像→返回：保存（信封笔无 upsert，守望
//     补首落盘），重开头像在
//  ⑤ 新建→只改背景→返回：保存
//  ⑥ 存量空篇打开→直接返回：不删
//  ⑦ 新建→打字→撤销回初始→返回：不保存
//  ⑧ 新建→打字删空→返回：不保存（指纹等值登记口径）
//  ⑨ 新建未编辑→编辑页内刷新：列表无新条（延迟落盘）
// 用法：node probe_new_note_discard.mjs [base]
import { chromium } from 'playwright-core';
import { makeChecker, zipStore } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
import { enableTruth, settleTruth } from './lib/truth.mjs';
const base = process.argv[2] || 'http://localhost:8096/';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const chk = makeChecker();
const ok = chk.ok;
const L = chk.L;

const ts = new Date().toISOString();
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: ts, memos: [
    { id: 'nn-stock', title: '存量甲', pinned: false, createdAt: ts, updatedAt: ts, doc: [{ id: 'nn1-1', type: 'paragraph', children: [{ text: '存量正文' }] }] },
    { id: 'nn-empty', title: '存量空篇乙', pinned: false, createdAt: ts, updatedAt: ts, doc: [{ id: 'nn2-1', type: 'paragraph', children: [{ text: '' }] }] },
  ], avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await enableTruth(ctx);
const page = await ctx.newPage();
page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 200)));

const waitSplash = () => page.waitForFunction(
  () => !document.getElementById('mn-splash') && !document.getElementById('mn-splash-static'),
  null, { timeout: 15000, polling: 100 }).catch(() => {});
// 列表虚拟化只渲染可见窗：滚动收集全量标题集后回顶。
const titles = async () => {
  // 时间流同组折叠（展开 N 条）先全展开，否则组内旧篇
  // 不在 DOM、误判丢失。
  for (let i = 0; i < 6; i++) {
    const btns = page.locator('.expand-btn', { hasText: '展开' });
    if ((await btns.count()) === 0) break;
    await btns.first().click().catch(() => {});
    await page.waitForTimeout(350);
  }
  const seen = new Set();
  for (let i = 0; i < 12; i++) {
    const batch = await page.evaluate(() =>
      [...document.querySelectorAll('.list-item .item-title-text')]
        .map((e) => e.textContent.trim()).filter((t) => t && t !== '新建笔记'));
    batch.forEach((t) => seen.add(t));
    const moved = await page.evaluate(() => {
      const before = window.scrollY;
      window.scrollBy(0, 600);
      return window.scrollY !== before;
    });
    await page.waitForTimeout(250);
    if (!moved) break;
  }
  await page.evaluate(() => window.scrollTo(0, 0));
  await page.waitForTimeout(400);
  return [...seen];
};
// 落盘真值篇数（标题集对多篇无标题去重误计，真值计数
// 才是保存/丢弃的硬判据；轮询等异步落盘收敛）。
const memoCount = async (expect) => {
  const truth = await settleTruth(page, (tr) => tr.memos && tr.memos.length === expect, 6000);
  return truth && truth.memos ? truth.memos.length : -1;
};
const diagHas = async (substr, tries = 16) => {
  for (let i = 0; i < tries; i++) {
    const lines = await page.evaluate(() => {
      try { return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]'); } catch (e) { return []; }
    });
    if (lines.some((l) => String(l).includes(substr))) return true;
    await page.waitForTimeout(500);
  }
  return false;
};
const newNote = async () => {
  await page.click('.list-item[aria-label="新建笔记，按回车或空格打开"]');
  await page.waitForSelector('#editor-root', { timeout: 10000 });
  await page.waitForTimeout(700);
};
const back = async () => {
  await page.locator('.editor-fab.left').dispatchEvent('pointerdown');
  await page.waitForSelector('.list-item', { timeout: 10000 });
  await page.waitForTimeout(900);
};
const reloadList = async () => {
  await page.reload({ waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 20000 });
  await waitSplash();
  await page.waitForTimeout(800);
};

// 夹具导入（替换）
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
await waitSplash();
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', { name: 'new_note.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
await reloadList();
let t = await titles();
ok('前置 夹具两篇在列表', (await memoCount(2)) === 2, JSON.stringify(t));

// ① 新建→直接返回
await newNote();
await back();
t = await titles();
ok('① 新建直接退出列表无新条', (await memoCount(2)) === 2, JSON.stringify(t));
ok('① Diag discard via=back', await diagHas('new note discard via=back'));
await reloadList();
t = await titles();
ok('① 刷新后仍无新条（未落盘）', (await memoCount(2)) === 2, JSON.stringify(t));

// ② 只改标题
await newNote();
await page.locator('#editor-title-text').click();
await page.waitForTimeout(400);
await page.keyboard.type('只改标题篇');
await page.waitForTimeout(600);
await back();
t = await titles();
ok('② 只改标题保存', (await memoCount(3)) === 3 && t.includes('只改标题篇'), JSON.stringify(t));
ok('② Diag keep diff=title', await diagHas('new note keep via=back') && await diagHas('diff=title'));
await reloadList();
t = await titles();
ok('② 刷新后仍在', t.includes('只改标题篇'), JSON.stringify(t));

// ③ 只改正文
await newNote();
await page.keyboard.type('只改正文内容');
await page.waitForTimeout(700);
await back();
t = await titles();
ok('③ 只改正文保存', (await memoCount(4)) === 4, JSON.stringify(t));

// ④ 只改头像
await newNote();
const chooserPromise = page.waitForEvent('filechooser', { timeout: 8000 }).catch(() => null);
await page.click('.editor-avatar-button');
const chooser = await chooserPromise;
ok('④ 头像 filechooser 唤起', !!chooser);
if (chooser) {
  const png = Buffer.from('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==', 'base64');
  await chooser.setFiles({ name: 'avatar.png', mimeType: 'image/png', buffer: png });
  await page.waitForSelector('.editor-avatar-button img', { timeout: 8000 });
  await page.waitForTimeout(800);
}
await back();
t = await titles();
ok('④ 只改头像保存', (await memoCount(5)) === 5, JSON.stringify(t));
await reloadList();
t = await titles();
ok('④ 刷新后仍在（本体已落盘非孤儿头像）', (await memoCount(5)) === 5, JSON.stringify(t));
// 重开最新篇（头像篇 updated 最新、居首）核头像
await page.locator('.swipe-wrapper:not(:has(.new-card-title)) .item-title-text').first().click();
await page.waitForSelector('#editor-root', { timeout: 10000 });
await page.waitForTimeout(700);
ok('④ 重开头像 img 在', (await page.locator('.editor-avatar-button img').count()) === 1);
await back();

// ⑤ 只改背景
await newNote();
await page.locator('.editor-fab.right').dispatchEvent('pointerdown');
await page.waitForTimeout(800);
await page.locator('text=更换背景色').first().click();
await page.waitForSelector('.bg-dot', { timeout: 8000 });
await page.locator('.bg-dot').first().click();
await page.waitForTimeout(1000);
await back();
t = await titles();
ok('⑤ 只改背景保存', (await memoCount(6)) === 6, JSON.stringify(t));

// ⑥ 存量空篇打开退出不删
await page.locator('.list-item:has-text("存量空篇乙")').first().click();
await page.waitForSelector('#editor-root', { timeout: 10000 });
await page.waitForTimeout(700);
await back();
t = await titles();
ok('⑥ 存量空篇退出不删', (await memoCount(6)) === 6 && t.includes('存量空篇乙'), JSON.stringify(t));

// ⑦ 打字→撤销回初始→退出
await newNote();
await page.keyboard.type('撤销回初始');
await page.waitForTimeout(800);
await page.keyboard.press('Control+z');
await page.waitForTimeout(800);
const bodyAfterUndo = await page.evaluate(() => document.querySelector('.detail')?.innerText || '');
ok('⑦ 撤销后正文已空', !bodyAfterUndo.includes('撤销回初始'), bodyAfterUndo.slice(0, 120));
await back();
t = await titles();
ok('⑦ 撤销回初始不保存', (await memoCount(6)) === 6, JSON.stringify(t));

// ⑧ 打字删空→退出
await newNote();
await page.keyboard.type('删空我');
await page.waitForTimeout(800);
for (let i = 0; i < 6; i++) await page.keyboard.press('Backspace');
await page.waitForTimeout(800);
await back();
t = await titles();
ok('⑧ 删空回等值不保存', (await memoCount(6)) === 6, JSON.stringify(t));

// ⑨ 新建未编辑→编辑页内刷新
await newNote();
await reloadList();
t = await titles();
ok('⑨ 未编辑刷新无新条', (await memoCount(6)) === 6, JSON.stringify(t));

await browser.close();
L(chk.fails === 0 ? 'ALL PASS' : `${chk.fails} FAIL`);
process.exit(chk.fails === 0 ? 0 : 1);
