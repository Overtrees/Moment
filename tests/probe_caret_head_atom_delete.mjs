// 线 C 真序列：空行行首 /引用→面板保存→同行逐字续打→逐字删空→再打，
// 逐拍量选区锚节点/偏移/折叠矩形。save 路 argv[3]: enter|button。
// 用法: node tests/probe_caret_head_atom_delete.mjs [base] [enter|button]
import { webkit } from 'playwright-core';
import { zipStore } from './lib/harness.mjs';
import { mkdirSync } from 'node:fs';
import { homedir } from 'node:os';
const base = process.argv[2] || 'http://localhost:8097/';
const saveMode = process.argv[3] || 'enter';
const SHOTDIR = process.env.SHOTDIR || `${homedir()}/workspace/your_files/web-caret-head-atom`;
mkdirSync(SHOTDIR, { recursive: true });
const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const FIXTURE = [{ id: 'ch-quote', title: 'ch-quote', pinned: false, createdAt: TS, updatedAt: TS,
  doc: [para('ch-p', ''), para('ch-tail', '')] }];
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);
const browser = await webkit.launch();
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true, isMobile: true, ignoreHTTPSErrors: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
page.setDefaultTimeout(20000);
const wait = (ms) => page.waitForTimeout(ms);
const results = [];
const selInfo = async (label) => {
  const s = await page.evaluate((label) => {
    const sel = getSelection();
    const blk = document.querySelector('[data-bid="ch-p"]');
    const atom = blk?.querySelector('span.mn-atom');
    let rect = null, nRects = 0;
    if (sel.rangeCount) {
      const r = sel.getRangeAt(0);
      nRects = r.getClientRects().length;
      const b = r.getBoundingClientRect();
      rect = { h: Math.round(b.height * 10) / 10, top: Math.round(b.top), left: Math.round(b.left) };
    }
    const an = sel.anchorNode;
    const kids = blk ? [...blk.childNodes].map((n) => n.nodeType === 3
      ? 'T:' + JSON.stringify(n.textContent) : 'E:' + n.tagName + '.' + n.className) : [];
    return { label, anchorType: an?.nodeType, anchorName: an?.nodeName,
      anchorText: an?.nodeType === 3 ? JSON.stringify(an.textContent) : null,
      anchorOff: sel.anchorOffset, collapsed: sel.isCollapsed, nRects, rect,
      atomRight: atom ? Math.round(atom.getBoundingClientRect().right) : null,
      blkRight: blk ? Math.round(blk.getBoundingClientRect().right) : null,
      active: document.activeElement?.tagName + '.' + (document.activeElement?.className || ''),
      kids };
  }, label);
  results.push(s);
  console.log(JSON.stringify(s));
  return s;
};
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
await page.setInputFiles('#file-import', { name: 'ch.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 15000 });
await page.$eval('.backup-modal .backup-btn.secondary', (e) => e.click());
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
await page.goto(base + '?open=ch-quote', { waitUntil: 'domcontentloaded' });
await page.waitForSelector('[data-bid="ch-p"]', { timeout: 20000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 20000 });
await wait(300);
await page.tap('[data-bid="ch-p"]');
await wait(300);
await page.keyboard.type('/');
await wait(500);
await page.tap('#slash-panel .slash-row[data-act="quote"]');
await wait(900);
await selInfo('panel-open');
// 面板内改文为 The（复刻用户图原子文），全选后打字
await page.keyboard.type('The');
await wait(300);
if (saveMode === 'button') {
  await page.tap('.mn-atom-editor-wrap .slash-link-submit');
} else {
  await page.keyboard.press('Enter');
}
await wait(800);
await selInfo('after-save');
await page.screenshot({ path: `${SHOTDIR}/${saveMode}-after-save.png` });
if (saveMode === 'tap' || saveMode === 'tapnear') {
  const box = await page.evaluate(() => {
    const a = document.querySelector('[data-bid="ch-p"] span.mn-atom').getBoundingClientRect();
    return { right: a.right, cy: (a.top + a.bottom) / 2 };
  });
  await page.touchscreen.tap(saveMode === 'tap' ? 340 : box.right + 12, box.cy);
  await wait(600);
  await selInfo('after-tap');
}
for (const ch of 'abcd') {
  await page.keyboard.type(ch);
  await wait(450);
  await selInfo('type-' + ch);
}
await page.screenshot({ path: `${SHOTDIR}/${saveMode}-typed.png` });
for (let i = 0; i < 5; i++) {
  await page.keyboard.press('Backspace');
  await wait(450);
  await selInfo('del-' + (i + 1));
}
await page.screenshot({ path: `${SHOTDIR}/${saveMode}-deleted.png` });
await page.keyboard.type('z');
await wait(500);
await selInfo('retype-z');
await browser.close();
// 锁行为：保存后/逐字打/删空/再打，光标恒锚文本节点、有几何、
// 高<=26、left 不跳行末（< blkRight-40 且贴原子右缘附近推进）。
const bad = results.filter((s) => s.label !== 'panel-open' && (
  s.anchorType !== 3 || s.nRects < 1 || !(s.rect.h > 0 && s.rect.h <= 26)
  || s.rect.left > s.blkRight - 40
  // 线 C：点按落锚后须规范化回锚前（anchorOff=0），续打落锚前、
  // 删空后退格整删原子不先删隐形锚坠元素边界（del-5 锚文本）。
  || (s.label === 'after-tap' && s.anchorOff !== 0)));
if (bad.length) { console.error('FAIL', JSON.stringify(bad.map((b) => b.label))); process.exitCode = 1; }
else console.log('PASS head-atom caret type/delete anchored, no line-end jump');
