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
      para('s3', '行内公式 $h = 12cm$ 记一下，分数 $\\frac{a}{b}+1$ 同行'),
      para('s4', '长式 $' + 'x+'.repeat(40) + '1$ 记'),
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
ok('行内公式加面四枚', r.formula === 4, JSON.stringify(r));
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
// 基线对齐（2026-12-12 真机实报 pill 上抬）：inline-block+overflow
// 基线退化为底边，面底恰落正文基线（差≈0）为病签名；修复后
// 面底应在基线下光学底距（5–10px，面高保 25.7 账），分数式同口径，
// 长式横滚保留且页面不横溢。strut 零高 inline-block 顶=正文基线。
const align = () => page.evaluate(() => {
  document.querySelectorAll('.probe-strut').forEach((e) => e.remove());
  return [...document.querySelectorAll('.math-inline.mn-formula-face')].map((f) => {
    const s = document.createElement('span');
    s.className = 'probe-strut';
    s.style.cssText = 'display:inline-block;width:0;height:0;vertical-align:baseline';
    f.parentNode.insertBefore(s, f);
    const base = s.getBoundingClientRect().top;
    const fb = f.getBoundingClientRect();
    return { bottomGap: fb.bottom - base, topGap: base - fb.top, h: fb.height,
             scrollW: f.scrollWidth, clientW: f.clientWidth };
  });
});
const al = await align();
// [1]=h=12cm 普通式面底=基线+pad1+边框+降部；[2]=分数式分母在基线下，
// 面底更深（实测 7.1）且面顶高出基线——病签名两者面底均≈0。
ok('行内公式面底落基线下不整面抬升', al[1].bottomGap > 5 && al[1].bottomGap < 10 && al[1].h > 24 && al[1].h < 28
  && al[2].bottomGap > 5 && al[2].bottomGap < 10 && al[2].topGap > 10, JSON.stringify(al));
ok('长行内公式横滚保留', al[3].scrollW > al[3].clientW, JSON.stringify(al[3]));
const noHover = await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth + 1);
ok('长公式不撑页面横溢', noHover);
await page.emulateMedia({ colorScheme: 'dark' });
await page.waitForTimeout(300);
const alDark = await align();
ok('深色行内公式基线同口径', alDark[1].bottomGap > 5 && alDark[1].bottomGap < 10
  && alDark[2].bottomGap > 5 && alDark[2].bottomGap < 10, JSON.stringify(alDark));
if (process.env.MOMENT_SHOT_DIR) {
  const fs = await import('node:fs');
  fs.mkdirSync(process.env.MOMENT_SHOT_DIR, { recursive: true });
  await page.screenshot({ path: `${process.env.MOMENT_SHOT_DIR}/formula-align-dark.png` });
  await page.emulateMedia({ colorScheme: 'light' });
  await page.waitForTimeout(300);
  await page.screenshot({ path: `${process.env.MOMENT_SHOT_DIR}/formula-align-light.png` });
}
await browser.close();
server?.close();
done();
