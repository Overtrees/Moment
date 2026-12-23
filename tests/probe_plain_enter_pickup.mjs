// 探针：纯文本回车整序 + 短行长按不拾起
// （fix_plain_text_enter_sync，2026-12-10）。
// 锁行为：①新建空段首行打字→回车→二行打字→
// 回车→三行中文+直打，两次回车文本不丢不串、
// 光标恒落新段；②短行长按不拾起（文本族拾起全删）
// 墨迹恒约 PREVIEW_PAD_H（12px），不留 177px
// 级右空白椭圆长条（frameInsets 内收钳 -48
// 旧形态负对照：右间隙 >60 即红）。自服务 dist。
import { makeChecker, launchBrowser, mobilePage, serveDist, distArg, zipStore } from './lib/harness.mjs';

const { base, server } = await serveDist({ dist: distArg() });
const browser = await launchBrowser();
const chk = makeChecker();
const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const memoOf = (id, doc) => ({ id, title: id, pinned: false, createdAt: TS, updatedAt: TS, doc });
const FIXTURE = [
  memoOf('pe-enter', [para('pe-enter-first', '')]),
  memoOf('pe-short', [para('pe-short-line', '短行'), para('pe-short-next', '下一行原文')]),
];
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);
const { ctx, page } = await mobilePage(browser, { init: ['hint'], pageerror: 'log160' });
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', { name: 'pe.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
chk.ok('夹具导入成功', true);

const wait = (ms) => page.waitForTimeout(ms);
async function openMemo(id) {
  await page.goto(base + '?open=' + id, { waitUntil: 'load' });
  await page.waitForSelector('.editor-body', { timeout: 15000 });
  await wait(700);
}
const bodyState = () => page.evaluate(() => {
  const body = document.querySelector('.editor-body');
  const s = window.getSelection();
  let bid = null;
  if (s.rangeCount) {
    const n = s.anchorNode;
    const el = n.nodeType === 1 ? n : n.parentElement;
    bid = el?.closest('[data-bid]')?.dataset.bid || null;
  }
  return { text: (body?.innerText || '').replace(/\n+/g, '|'), bid };
});

// A 回车整序：首行→回车→二行→回车→中文+直打
await openMemo('pe-enter');
await page.click('[data-bid="pe-enter-first"]');
await page.keyboard.type('第一行');
await wait(300);
await page.keyboard.press('Enter');
await wait(500);
let st = await bodyState();
chk.ok('A 首行回车文本保留且光标落新段',
  st.text.includes('第一行') && !!st.bid && st.bid !== 'pe-enter-first',
  JSON.stringify(st));
await page.keyboard.type('第二行');
await wait(300);
await page.keyboard.press('Enter');
await wait(500);
st = await bodyState();
chk.ok('A 二行回车二行不消失',
  st.text.includes('第一行') && st.text.includes('第二行'),
  JSON.stringify(st));
await page.keyboard.type('中文组字abc123');
await wait(500);
st = await bodyState();
chk.ok('A 三行中文+直打整序不丢不串',
  st.text.indexOf('第一行') >= 0
    && st.text.indexOf('第一行') < st.text.indexOf('第二行')
    && st.text.indexOf('第二行') < st.text.indexOf('中文组字abc123'),
  JSON.stringify(st));

// B 短行长按不拾起（2026-12-23 文本族拾起全删、与 iOS 对齐）
await openMemo('pe-short');
const pt = await page.evaluate(() => {
  const el = document.querySelector('[data-bid="pe-short-line"]');
  if (!el) return null;
  el.scrollIntoView({ block: 'center' });
  const r = el.getBoundingClientRect();
  return { x: r.left + 24, y: r.top + r.height / 2 };
});
chk.ok('B 短行单元在位', !!pt, JSON.stringify(pt));
const cdp = await ctx.newCDPSession(page);
const touch = (type, x, y) => cdp.send('Input.dispatchTouchEvent', {
  type, touchPoints: type === 'touchEnd' || type === 'touchCancel' ? [] : [{ x, y, id: 1 }],
});
await touch('touchStart', pt.x, pt.y);
await wait(750);
const lifted = await page.evaluate(() => !!document.querySelector('.mn-lifted'));
chk.ok('B 短行长按不拾起', !lifted);
await touch('touchEnd');
await wait(400);

await browser.close();
server.close();
console.log(chk.fails === 0 ? 'ALL PASS' : chk.fails + ' FAILURES');
process.exit(chk.fails === 0 ? 0 : 1);
