// 探针：Web 引用回车提交后光标落点（2026-12-10 用户实报：
// 引用样式输入文本后回车渲染，光标跑到样式内文本首；
// 应落下一段续写）。锁行为：斜杠插入引用打字回车、
// 点渲染引用再编辑回车，两路提交后选区锚点恒在引用
// 之后段落段首、续打字落该段不回引用；标题同路负对照
// （防引用特判式修复）。自服务 dist。
import { makeChecker, launchBrowser, mobilePage, serveDist, distArg, zipStore } from './lib/harness.mjs';

const { base, server } = await serveDist({ dist: distArg() });
const browser = await launchBrowser();
const chk = makeChecker();
const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const memoOf = (id, doc) => ({ id, title: id, pinned: false, createdAt: TS, updatedAt: TS, doc });
const FIXTURE = [
  memoOf('qe-slash', [para('qe-slash-label', '标签段'), para('qe-slash-tail', '')]),
  memoOf('qe-render', [para('qe-render-q', '> 引用原文'), para('qe-render-next', '下一段原文')]),
  memoOf('qe-head', [para('qe-head-label', '标签段'), para('qe-head-tail', '')]),
  memoOf('qe-true', [{ id: 'qe-true-q', type: 'quote', children: [{ text: '真型引用文' }] }, para('qe-true-next', '下一段原文')]),
  memoOf('qe-manual', [para('qe-manual-label', '标签段'), para('qe-manual-tail', '')]),
];
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);
const { page } = await mobilePage(browser, { init: ['hint'], pageerror: 'log160' });
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', { name: 'qe.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
chk.ok('夹具导入成功', true);

const caret = () => page.evaluate(() => {
  const s = window.getSelection();
  const body = document.querySelector('.editor-body');
  if (!s.rangeCount) return { bid: null, off: -1, bodyText: body?.innerText };
  const n = s.anchorNode;
  const el = n.nodeType === 1 ? n : n.parentElement;
  const host = el?.closest('[data-bid]');
  let off = -1;
  if (host) {
    const r = document.createRange();
    r.selectNodeContents(host);
    r.setEnd(n, s.anchorOffset);
    off = r.toString().length;
  }
  return {
    bid: host?.dataset.bid || null,
    btype: host?.dataset.btype || null,
    off,
    inHit: !!el?.closest('.md-hit'),
    bodyText: body?.innerText.replace(/\n+/g, '|'),
    quoteText: document.querySelector('.editor-body blockquote')?.innerText || null,
    quoteCount: document.querySelectorAll('.editor-body blockquote').length,
  };
});
const wait = (ms) => page.waitForTimeout(ms);
async function openMemo(id) {
  await page.goto(base + '?open=' + id, { waitUntil: 'load' });
  await page.waitForSelector('.editor-body', { timeout: 15000 });
  await wait(700);
}

// A 斜杠插入引用 → 打字 → 回车
await openMemo('qe-slash');
await page.click('[data-bid="qe-slash-tail"]');
await page.keyboard.type('/');
await page.waitForSelector('#slash-panel', { timeout: 8000 });
await page.click('#slash-panel [data-act="quote"]');
await page.waitForFunction(() => document.querySelector('[data-btype="mdsrc"]'), null, { timeout: 8000 });
await page.keyboard.type('引用甲文');
await wait(350);
await page.keyboard.press('Enter');
await page.waitForFunction(() => !document.querySelector('[data-btype="mdsrc"]')
  && document.querySelector('.editor-body blockquote'), null, { timeout: 8000 }).catch(() => {});
await wait(600);
let c = await caret();
chk.ok('A 引用回车渲染在位', (c.quoteText || '').includes('引用甲文'), JSON.stringify(c));
chk.ok('A 光标落引用后段落段首（不在引用内）',
  !!c.bid && c.bid !== 'qe-slash-tail' && c.off === 0 && !c.inHit, JSON.stringify(c));
await page.keyboard.type('续写乙');
await wait(450);
c = await caret();
chk.ok('A 续打字落下一段不回引用',
  (c.bodyText || '').includes('续写乙') && !(c.quoteText || '').includes('续写乙'), JSON.stringify(c));

// B 点渲染引用 → 追加 → 回车
await openMemo('qe-render');
await page.click('.editor-body blockquote');
await page.waitForFunction(() => document.querySelector('[data-btype="mdsrc"]')?.dataset.bid === 'qe-render-q',
  null, { timeout: 8000 }).catch(() => {});
await page.keyboard.press('End');
await page.keyboard.type('尾');
await wait(350);
await page.keyboard.press('Enter');
await page.waitForFunction(() => !document.querySelector('[data-btype="mdsrc"]'), null, { timeout: 8000 }).catch(() => {});
await wait(600);
c = await caret();
chk.ok('B 再编辑回车光标落下一段段首',
  c.bid === 'qe-render-next' && c.off === 0 && !c.inHit, JSON.stringify(c));

// C 负对照：标题同路回车落下一段
await openMemo('qe-head');
await page.click('[data-bid="qe-head-tail"]');
await page.keyboard.type('/');
await page.waitForSelector('#slash-panel', { timeout: 8000 });
await page.click('#slash-panel [data-act="heading1"]');
await page.waitForFunction(() => document.querySelector('[data-btype="mdsrc"]'), null, { timeout: 8000 });
await page.keyboard.type('标题甲文');
await wait(350);
await page.keyboard.press('Enter');
await page.waitForFunction(() => !document.querySelector('[data-btype="mdsrc"]')
  && document.querySelector('.editor-body h1'), null, { timeout: 8000 }).catch(() => {});
await wait(600);
c = await caret();
chk.ok('C 标题回车光标落下一段段首（负对照）',
  !!c.bid && c.bid !== 'qe-head-tail' && c.off === 0 && !c.inHit, JSON.stringify(c));

// D 真型引用块：输入后回车应落下一段（不续新引用块）
await openMemo('qe-true');
await page.click('[data-bid="qe-true-q"]');
await wait(400);
await page.keyboard.press('End');
await page.keyboard.type('尾');
await wait(350);
await page.keyboard.press('Enter');
await wait(700);
c = await caret();
chk.ok('D 真型引用回车光标落段落段首（不续引用样式）',
  c.btype === 'paragraph' && c.off === 0 && c.quoteCount === 1 && (c.quoteText || '').includes('真型引用文尾'), JSON.stringify(c));
await page.keyboard.type('续写丙');
await wait(450);
c = await caret();
chk.ok('D 续打字落段落不回引用',
  (c.bodyText || '').includes('续写丙') && !(c.quoteText || '').includes('续写丙'), JSON.stringify(c));

// E 手打 > 前缀转真型引用后回车同口径
await openMemo('qe-manual');
await page.click('[data-bid="qe-manual-tail"]');
await wait(300);
await page.keyboard.type('> 手打引用文');
await wait(900);
await page.keyboard.press('Enter');
await wait(700);
c = await caret();
chk.ok('E 手打引用回车光标落段落段首',
  c.btype === 'paragraph' && c.off === 0 && c.quoteCount === 1 && (c.quoteText || '').includes('手打引用文'), JSON.stringify(c));

await browser.close();
server.close();
console.log(chk.fails === 0 ? 'ALL PASS' : chk.fails + ' FAILURES');
process.exit(chk.fails === 0 ? 0 : 1);
