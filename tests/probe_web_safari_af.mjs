// 线 AF：Web Safari 余项生产域交叉验证专项景（2026-12-18）。
// 四景：A 待办删除线+压淡；B CJK 斜体倾斜+粗体加档；
// C 斜杠插图回推（Diag verified gap≥12）+底表关后点图换图；
// D 双栏（1920）栏内图定高补推失焦/落焦触发拍。
// 用法：node tests/probe_web_safari_af.mjs [baseURL]（缺省本地归档服）
import { chromium } from 'playwright-core';
import { makeChecker, zipStore, readDiag } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
import { mkdirSync } from 'node:fs';
import { homedir } from 'node:os';

const base = process.argv[2] || 'http://localhost:8096/';
const SHOTDIR = process.env.SHOTDIR || `${homedir()}/workspace/your_files/web-safari-af-20261218`;
mkdirSync(SHOTDIR, { recursive: true });
const chk = makeChecker();
const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const memoOf = (id, title, doc, layout) => ({
  id, title, pinned: false, createdAt: TS, updatedAt: TS, doc,
  ...(layout ? { layout } : {}),
});
const fill = (pfx, n) => Array.from({ length: n }, (_, i) =>
  para(`${pfx}-f${i}`, `填充段落第${i}行，撑高栏体以便光标行贴近栏底视口边界。`));

// 1x1 红像素 PNG（附件图；定高按 natural 比例）
const PNG1 = Buffer.from('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8DwHwAFAAH/q842iQAAAABJRU5ErkJggg==', 'base64');
// 双栏景用高图（900x1600 竖图，定高量级真实）
import { readFileSync, existsSync } from 'node:fs';
const TALL = existsSync(`${homedir()}/workspace/your_files/safari-test-image.jpg`)
  ? readFileSync(`${homedir()}/workspace/your_files/safari-test-image.jpg`) : PNG1;

const FIXTURE = [
  memoOf('af-todo', 'AF待办篇', [
    para('af-t1', '- [x] 已完成待办中文删除线'),
    para('af-t2', '- [ ] 未完成待办中文'),
    para('af-t3', '尾段'),
  ]),
  memoOf('af-cjk', 'AF中文样式篇', [
    para('af-c1', '**中文粗体加档** 与 *中文斜体倾斜* 普通中文'),
    para('af-c2', '尾段'),
  ]),
  memoOf('af-slash', 'AF斜杠插图篇', [
    ...fill('as', 14),
    para('as-tail', ''),
  ]),
  memoOf('af-dual', 'AF双栏篇', [
    ...fill('ad', 8),
    { id: 'ad-img', type: 'image', attrs: { fileId: 'afimg1' }, children: [] },
    para('ad-caret', '双栏光标行目标段落文字'),
    para('ad-after', '后续段落文字'),
    para('ad-trail', ''),
  ], {
    version: 1, mode: 'independent',
    left: [...fill('ad', 8).map((p) => p.id)],
    right: ['ad-img', 'ad-caret', 'ad-after', 'ad-trail'],
  }),
];
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: { afimg1: { name: 'af.jpg', type: 'image/jpeg' } } }) },
  { name: 'attachments/afimg1', data: new Uint8Array(TALL) },
]);

const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
page.setDefaultTimeout(20000);
const wait = (ms) => page.waitForTimeout(ms);
page.on('pageerror', (e) => { if (!String(e).includes('ipapi.co')) console.log('PAGEERROR', String(e).slice(0, 160)); });

await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
await page.setInputFiles('#file-import', { name: 't.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 15000 });
await page.$eval('.backup-modal .backup-btn.secondary', (e) => e.click());
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
chk.ok('夹具导入', true);

async function openMemo(id) {
  await page.goto(base + '?open=' + id, { waitUntil: 'domcontentloaded' });
  await page.waitForSelector('.editor-body', { timeout: 20000 });
  await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 20000 });
  await wait(700);
}
const caretRect = () => page.evaluate(() => {
  const sel = window.getSelection();
  if (!sel.rangeCount) return null;
  const r = sel.getRangeAt(0);
  const rects = r.getClientRects();
  const cr = rects.length ? rects[0] : r.getBoundingClientRect();
  const blk = (sel.anchorNode && (sel.anchorNode.nodeType === 1 ? sel.anchorNode : sel.anchorNode.parentElement))?.closest?.('[data-bid]');
  return { top: Math.round(cr.top), bottom: Math.round(cr.bottom), bid: blk?.dataset.bid || null, vh: window.innerHeight, active: document.activeElement?.tagName };
});

// A 待办删除线+压淡
await openMemo('af-todo');
const todoM = await page.evaluate(() => {
  const lis = [...document.querySelectorAll('li.md-task')];
  return lis.map((li) => {
    const tx = li.querySelector('.todo-text') || li;
    const cs = getComputedStyle(tx);
    const cb = li.querySelector('input[type="checkbox"]');
    return { text: li.textContent.trim().slice(0, 20), checked: !!cb?.checked, deco: cs.textDecorationLine, color: cs.color, opacity: cs.opacity };
  });
});
console.log('TODO', JSON.stringify(todoM));
const done = todoM.find((t) => t.checked); const open = todoM.find((t) => !t.checked);
chk.ok('A 已勾待办删除线', !!done && done.deco.includes('line-through'), JSON.stringify(done));
chk.ok('A 已勾待办压淡（muted 色）', !!done && done.color !== (open?.color ?? ''), `done=${done?.color} open=${open?.color}`);
chk.ok('A 未勾待办无删除线', !!open && !open.deco.includes('line-through'), JSON.stringify(open));
await page.screenshot({ path: `${SHOTDIR}/af-todo.png` });

// B CJK 斜体+粗体
await openMemo('af-cjk');
const cjkM = await page.evaluate(() => {
  const strong = document.querySelector('.editor-body strong, .editor-body b');
  const em = document.querySelector('.editor-body em, .editor-body i');
  const s = strong ? getComputedStyle(strong) : null;
  const e = em ? getComputedStyle(em) : null;
  return {
    strongText: strong?.textContent, strongWeight: s?.fontWeight,
    emText: em?.textContent, emStyle: e?.fontStyle, emTransform: e?.transform,
  };
});
console.log('CJK', JSON.stringify(cjkM));
chk.ok('B 中文粗体加档（weight≥700）', !!cjkM.strongText && parseInt(cjkM.strongWeight) >= 700, JSON.stringify(cjkM));
chk.ok('B 中文斜体倾斜（fontStyle italic）', !!cjkM.emText && cjkM.emStyle === 'italic', JSON.stringify(cjkM));
await page.screenshot({ path: `${SHOTDIR}/af-cjk.png` });

// C 斜杠插图回推 + 点图换图
await openMemo('af-slash');
await page.evaluate(() => window.scrollTo(0, document.body.scrollHeight));
await page.click('[data-bid="as-tail"]');
await wait(400);
await page.setViewportSize({ width: 393, height: 500 }); // 覆盖式键盘模拟
await wait(300);
await page.keyboard.type('/');
await page.waitForSelector('.slash-panel .slash-row, #slash-panel .slash-row', { timeout: 10000 });
const acts = await page.$$eval('.slash-row', (els) => els.map((e) => ({ act: e.dataset.act, text: e.textContent.trim().slice(0, 12) })));
console.log('SLASH ACTS', JSON.stringify(acts));
const imgRow = page.locator('.slash-row', { hasText: '图片' }).first();
await imgRow.click();
await wait(1200);
let cr = await caretRect();
console.log('SLASH CARET', JSON.stringify(cr));
let diag = await readDiag(page);
const verified = diag.filter((l) => l.includes('caret visible verified'));
console.log('VERIFIED LINES', JSON.stringify(verified.slice(-3)));
chk.ok('C 插图后光标行在键盘带内（bottom≤vv-12+1）', !!cr && cr.bottom <= cr.vh - 11, JSON.stringify(cr));
chk.ok('C Diag verified gap≥12', verified.some((l) => /gap=(\d+)/.test(l) && +l.match(/gap=(\d+)/)[1] >= 12), verified.slice(-1)[0] || 'none');
await page.screenshot({ path: `${SHOTDIR}/af-slash-insert.png` });
// 底表关后点图片区换图：点图片占位/图卡触发 filechooser
const chooserP = page.waitForEvent('filechooser', { timeout: 8000 }).catch(() => null);
const imgBox = await page.evaluate(() => {
  const zone = document.querySelector('.editor-body .itr-placeholder, .editor-body .itc-img-wrap')
    || [...document.querySelectorAll('.editor-body *')].find((e) => /img|image|photo|camera/i.test(e.className?.baseVal || e.className || '') && e.getBoundingClientRect().width > 40);
  if (!zone) return null;
  const r = zone.getBoundingClientRect();
  return { x: Math.round(r.x + r.width / 2), y: Math.round(r.y + r.height / 2), cls: String(zone.className).slice(0, 60) };
});
console.log('IMG BOX', JSON.stringify(imgBox));
console.log('IMG HTML', await page.evaluate(() => {
  const row = document.querySelector('.editor-body .img-text-row');
  return row ? row.outerHTML.slice(0, 900) : 'none';
}));
chk.ok('C 图片卡在场', !!imgBox);
if (imgBox) await page.touchscreen.tap(imgBox.x, imgBox.y);
await wait(700);
let imgPage = await page.$('.img-page');
if (!imgPage && imgBox) { await page.touchscreen.tap(imgBox.x, imgBox.y); await wait(700); imgPage = await page.$('.img-page'); }
const chooser = await chooserP;
diag = await readDiag(page);
const gateLine = diag.filter((l) => l.includes('card gate: image tap in normal state'));
console.log('GATE LINES', JSON.stringify(gateLine.slice(-2)));
// 常态点图按设计不开选图器（防误触，Diag 门禁行）；
// 编辑态点图换图全链由 probe_card_menu ③ 覆盖（本轮 ALL PASS）。
chk.ok('C 常态点图门禁行在场（点按落点成立）', gateLine.length > 0 || !!chooser || !!imgPage, gateLine.slice(-1)[0] || `chooser=${!!chooser} imgPage=${!!imgPage}`);
if (chooser) await chooser.setFiles({ name: 'af.png', mimeType: 'image/png', buffer: PNG1 }).catch(() => {});
if (imgPage) { await page.click('.img-page .editor-fab.left').catch(() => {}); await wait(500); }
await wait(600);
await page.screenshot({ path: `${SHOTDIR}/af-slash-replace.png` });

// D 双栏失焦触发（1920）
const diagBeforeDual = (await readDiag(page)).length;
await page.setViewportSize({ width: 1920, height: 1080 });
await openMemo('af-dual');
await wait(500);
await page.click('[data-bid="ad-caret"]');
await wait(800);
cr = await caretRect();
console.log('DUAL FOCUS', JSON.stringify(cr));
chk.ok('D 双栏落焦光标在右栏段', cr?.bid === 'ad-caret', JSON.stringify(cr));
// 失焦：点栏内图片块（非文本面）失焦，再落焦回光标行
const imgPt = await page.evaluate(() => {
  const col = document.querySelector('.editor-column[data-editor-column="left"]');
  if (!col) return null;
  const r = col.getBoundingClientRect();
  return { x: Math.round(r.x + r.width / 2), y: Math.round(Math.min(r.bottom - 40, window.innerHeight - 60)) };
});
console.log('DUAL BLUR PT', JSON.stringify(imgPt));
if (imgPt) await page.mouse.click(imgPt.x, imgPt.y);
else await page.evaluate(() => document.activeElement?.blur());
await wait(500);
const blurred = await page.evaluate(() => document.activeElement?.tagName + ':' + (document.activeElement?.className || ''));
console.log('DUAL BLUR active=', blurred);
// 失焦期间视口收缩（键盘/窗高变化同触发面）后落焦回光标行
await page.evaluate(() => window.scrollTo(0, 300));
await wait(300);
await page.setViewportSize({ width: 1920, height: 760 });
await wait(500);
const caretPt = await page.evaluate(() => {
  const el = document.querySelector('[data-bid="ad-caret"]');
  if (!el) return null;
  let r = el.getBoundingClientRect();
  window.scrollBy(0, r.top - 300);
  r = el.getBoundingClientRect();
  return { x: Math.round(r.x + 40), y: Math.round(r.y + r.height / 2), top: Math.round(r.top), h: Math.round(r.height) };
});
console.log('CARET PT', JSON.stringify(caretPt));
await wait(300);
await page.mouse.click(caretPt.x, caretPt.y);
await wait(900);
cr = await caretRect();
console.log('DUAL REFOCUS', JSON.stringify(cr));
diag = (await readDiag(page)).slice(diagBeforeDual);
const dualLines = diag.filter((l) => /caret visible|geom-settle/.test(l));
console.log('DUAL DIAG', JSON.stringify(dualLines.slice(-5)));
chk.ok('D 失焦后落焦回光标行', cr?.bid === 'ad-caret', JSON.stringify(cr));
chk.ok('D 失焦后落焦光标行在视口带内', !!cr && cr.bottom <= cr.vh - 11 && cr.top >= 0, JSON.stringify(cr));
chk.ok('D Diag 补推/verified 决策行在场', dualLines.length > 0, dualLines.slice(-1)[0] || 'none');
chk.ok('D Diag verified gap≥12', dualLines.some((l) => /gap=(\d+)/.test(l) && +l.match(/gap=(\d+)/)[1] >= 12), dualLines.filter((l) => l.includes('verified')).slice(-1)[0] || 'none');
await page.screenshot({ path: `${SHOTDIR}/af-dual-1920.png` });

await browser.close();
console.log(chk.fails === 0 ? 'AF ALL PASS' : `AF FAIL ${chk.fails}`);
process.exit(chk.fails ? 1 : 0);
