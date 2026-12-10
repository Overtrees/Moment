// 探针：三替身面（段首 run-in / 键值 chip / 行内公式加面）
// 标准语法触发、负对照普通粗体/代码不命中。
import { serveArg, makeChecker, launchBrowser, mobilePage, waitSplash, zipStore } from './lib/harness.mjs';
const { base, server } = await serveArg();
const browser = await launchBrowser();
const { ok, done } = makeChecker();
const ts = new Date().toISOString();
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const memo = (id, title, doc) => ({ id, title, pinned: false, createdAt: ts, updatedAt: ts, doc });
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: ts, memos: [
    memo('sub-1', '三替身', [
      para('s1', '**结论** 本次量测达标，参数 `宽 466 · 高 678`，由 $E=mc^2$ 可得'),
      para('s2', '前文 **强调** 与 `let x = 1` 普通代码'),
    ]),
  ], avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);
const { page } = await mobilePage(browser, { init: [() => { try { localStorage.setItem('moment_hint_editor_v1', '1'); } catch (e) {} }] });
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', { name: 'sub.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
await page.goto(base + '?open=sub-1', { waitUntil: 'load' });
await page.waitForFunction(() => document.querySelector('.mn-runin'), null, { timeout: 20000 });
await waitSplash(page, { anim: true });
const r = await page.evaluate(() => ({
  runin: document.querySelectorAll('.mn-runin').length,
  runinText: document.querySelector('.mn-runin')?.textContent || '',
  kv: document.querySelectorAll('code.mn-kv-chip').length,
  formula: document.querySelectorAll('.math-inline.mn-formula-face').length,
  strongs: document.querySelectorAll('.editor-body strong').length,
  codes: document.querySelectorAll('.editor-body code').length,
}));
ok('run-in 段首标题一枚', r.runin === 1 && r.runinText.includes('结论'), JSON.stringify(r));
ok('键值 chip 一枚', r.kv === 1, JSON.stringify(r));
ok('行内公式加面一枚', r.formula === 1, JSON.stringify(r));
ok('负对照普通粗体/代码不命中', r.strongs >= 2 && r.codes >= 2, JSON.stringify(r));
const g = await page.evaluate(() => {
  const box = (el) => { const b = el.getBoundingClientRect(); const cs = getComputedStyle(el);
    return { h: b.height, w: b.width, lh: cs.lineHeight, pt: cs.paddingTop, pb: cs.paddingBottom,
             pl: cs.paddingLeft, pr: cs.paddingRight, ml: cs.marginLeft, mr: cs.marginRight }; };
  return { kv: box(document.querySelector('code.mn-kv-chip')),
           fm: box(document.querySelector('.math-inline.mn-formula-face')) };
});
ok('替身面上下左右内距同账', g.kv.pt === g.fm.pt && g.kv.pb === g.fm.pb && g.kv.pl === g.fm.pl && g.kv.pr === g.fm.pr, JSON.stringify(g));
ok('替身面不继承正文行高撑面', parseFloat(g.kv.lh) < 24 && g.kv.h < 30 && g.fm.h < 30, JSON.stringify(g));
// 光学居中：字形墨迹偏 em 盒上部，对称内距贴顶（旧账墨迹顶3.5/底8.9px）；
// 上内距须大于下内距，像素量测新账顶6.5/底6.7、左右约10px。
ok('替身面内距光学居中不贴顶', g.kv.pt === '6px' && g.kv.pb === '1px' && g.kv.pl === '8px' && g.kv.pr === '8px'
  && g.kv.h > 25 && g.kv.h < 28, JSON.stringify(g));
ok('替身面左右外距对称', g.kv.ml === g.kv.mr && g.fm.ml === g.fm.mr, JSON.stringify(g));
await browser.close();
server?.close();
done();
