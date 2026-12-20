// 探针：Web 引用提交后光标落点（2026-12-10 用户实报：
// 引用样式输入文本后回车渲染，光标跑到样式内文本首；
// 应落引用之后续写）。锁行为（R51）：引用内容提交后
// 选区锚点恒在引用内容之外（不在引用文本内、不在引用
// 文本首），续打字落引用之后不回引用；回车建新段后
// 落新段段首。入口按现行机制分路驱动：斜杠引用落行
// 内原子+子编辑面板（2026-12-14 空段首插原子裁定），
// 块级 MD 引用面走源码双态，真型引用块直编；判据只
// 认落点不变量、不认形态。标题同路负对照（防引用特
// 判式修复）。自服务 dist。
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

// 落点量测：锚点宿主/段内可见偏移 + 引用面相对位置。
// atomEnd = 宿主内引用原子面结束处的可见偏移（无原子
// 时 -1）；inAtom = 锚点落在引用原子面内。
const caret = () => page.evaluate(() => {
  const s = window.getSelection();
  const body = document.querySelector('.editor-body');
  if (!s.rangeCount) return { bid: null, off: -1, bodyText: body?.innerText };
  const n = s.anchorNode;
  const el = n.nodeType === 1 ? n : n.parentElement;
  const host = el?.closest('[data-bid]');
  let off = -1;
  let atomEnd = -1;
  if (host) {
    const r = document.createRange();
    r.selectNodeContents(host);
    r.setEnd(n, s.anchorOffset);
    off = r.toString().length;
    const atom = host.querySelector('.mn-atom-quote');
    if (atom) {
      const ar = document.createRange();
      ar.selectNodeContents(host);
      ar.setEndAfter(atom);
      atomEnd = ar.toString().length;
    }
  }
  const atomText = document.querySelector('.editor-body .mn-atom-quote')?.innerText || null;
  return {
    bid: host?.dataset.bid || null,
    btype: host?.dataset.btype || null,
    off,
    atomEnd,
    inAtom: !!el?.closest('.mn-atom-quote'),
    inHit: !!el?.closest('.md-hit'),
    panelOpen: !!document.querySelector('.mn-atom-editor'),
    bodyText: body?.innerText.replace(/\n+/g, '|'),
    quoteText: atomText ?? (document.querySelector('.editor-body blockquote')?.innerText || null),
    quoteCount: document.querySelectorAll('.editor-body blockquote, .editor-body .mn-atom-quote').length,
  };
});
// 行为判据：提交后锚点在引用内容之外——不在引用面
// 内、且段内偏移不小于引用面结束位（落在引用之后）。
const caretAfterQuote = (c) => !!c.bid && !c.inAtom && !c.inHit
  && c.atomEnd >= 0 && c.off >= c.atomEnd;
// 行为判据：锚点在引用后新段段首（换段 + 偏移 0）。
const caretAtNextParaHead = (c, fromBid) => !!c.bid && c.bid !== fromBid
  && c.btype === 'paragraph' && c.off === 0 && !c.inAtom && !c.inHit;
const wait = (ms) => page.waitForTimeout(ms);
async function openMemo(id) {
  await page.goto(base + '?open=' + id, { waitUntil: 'load' });
  await page.waitForSelector('.editor-body', { timeout: 15000 });
  await wait(700);
}

// A 斜杠插入引用（原子+子编辑面板）→ 打字 → 回车提交
await openMemo('qe-slash');
await page.click('[data-bid="qe-slash-tail"]');
await page.keyboard.type('/');
await page.waitForSelector('#slash-panel', { timeout: 8000 });
await page.click('#slash-panel [data-act="quote"]');
await page.waitForSelector('.mn-atom-editor', { timeout: 8000 });
await page.keyboard.type('引用甲文');
await wait(350);
await page.keyboard.press('Enter');
await page.waitForFunction(() => !document.querySelector('.mn-atom-editor')
  && document.querySelector('.editor-body .mn-atom-quote'), null, { timeout: 8000 });
await wait(600);
let c = await caret();
chk.ok('A 引用提交渲染在位', (c.quoteText || '').includes('引用甲文'), JSON.stringify(c));
chk.ok('A 光标落引用之后（不在引用内/不在引用文首）',
  c.bid === 'qe-slash-tail' && caretAfterQuote(c), JSON.stringify(c));
await page.keyboard.type('续写乙');
await wait(450);
c = await caret();
chk.ok('A 续打字落引用之后不回引用',
  (c.bodyText || '').includes('续写乙') && !(c.quoteText || '').includes('续写乙')
  && caretAfterQuote(c), JSON.stringify(c));
// A2 回车建新段落新段段首
await page.keyboard.press('Enter');
await wait(600);
c = await caret();
chk.ok('A 回车落新段段首', caretAtNextParaHead(c, 'qe-slash-tail'), JSON.stringify(c));
await page.keyboard.type('续写丙');
await wait(450);
c = await caret();
chk.ok('A 新段续打字不回引用',
  (c.bodyText || '').includes('续写丙') && !(c.quoteText || '').includes('续写丙')
  && c.quoteCount === 1, JSON.stringify(c));

// A3 原子再编辑：点引用面开面板追加 → 回车提交
await page.click('.editor-body .mn-atom-quote');
await page.waitForSelector('.mn-atom-editor', { timeout: 8000 });
await page.keyboard.press('End');
await page.keyboard.type('尾');
await wait(350);
await page.keyboard.press('Enter');
await page.waitForFunction(() => !document.querySelector('.mn-atom-editor'), null, { timeout: 8000 });
await wait(600);
c = await caret();
chk.ok('A3 再编辑提交引用文更新', (c.quoteText || '').includes('引用甲文尾'), JSON.stringify(c));
chk.ok('A3 再编辑后光标落引用之后',
  c.bid === 'qe-slash-tail' && caretAfterQuote(c), JSON.stringify(c));
await page.keyboard.type('续写丁');
await wait(450);
c = await caret();
chk.ok('A3 续打字落引用之后不回引用',
  (c.bodyText || '').includes('续写丁') && !(c.quoteText || '').includes('续写丁'), JSON.stringify(c));

// NC 负对照：锚点强制落引用面内/引用文首，判据须咬住
await page.evaluate(() => {
  const atom = document.querySelector('.editor-body .mn-atom-quote');
  const tn = [...atom.childNodes].find((x) => x.nodeType === 3) || atom.firstChild;
  const r = document.createRange();
  r.setStart(tn, Math.min(2, (tn.textContent || '').length));
  r.collapse(true);
  const s = window.getSelection();
  s.removeAllRanges();
  s.addRange(r);
});
await wait(200);
c = await caret();
chk.ok('NC 引用内落点被判据拒绝', !caretAfterQuote(c), JSON.stringify(c));
await page.evaluate(() => {
  const host = document.querySelector('[data-bid="qe-slash-tail"]');
  const r = document.createRange();
  r.selectNodeContents(host);
  r.collapse(true);
  const s = window.getSelection();
  s.removeAllRanges();
  s.addRange(r);
});
await wait(200);
c = await caret();
chk.ok('NC 引用前落点被判据拒绝', !caretAfterQuote(c), JSON.stringify(c));

// B 点块级 MD 引用面 → 源码编辑追加 → 回车提交
await openMemo('qe-render');
await page.click('.editor-body blockquote');
await page.waitForFunction(() => document.querySelector('[data-btype="mdsrc"]')?.dataset.bid === 'qe-render-q',
  null, { timeout: 8000 });
await page.keyboard.press('End');
await page.keyboard.type('尾');
await wait(350);
await page.keyboard.press('Enter');
await page.waitForFunction(() => !document.querySelector('[data-btype="mdsrc"]'), null, { timeout: 8000 });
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
  && document.querySelector('.editor-body h1'), null, { timeout: 8000 });
await wait(600);
c = await caret();
chk.ok('C 标题回车光标落下一段段首（负对照）',
  caretAtNextParaHead(c, 'qe-head-tail'), JSON.stringify(c));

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
