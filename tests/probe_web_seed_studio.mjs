// 探针：同行混排种子篇《阳台小花园手记》
// （feat_seed_studio_note，用户 2026-12-11 新增）。
// 行为锁：首灌种子集含该篇；打开后同页块与块
// （标题/待办/引用/callout/表格/公式/代码/列
// 表/分隔线）渲染、块与块同行（callout+短代码
// 原子同段同行）、普通文本与块混排（文本与引用
// 原子同段同行）；负对照：原子源码骨架不裸露。
import fs from 'node:fs';
import { serveArg, makeChecker, launchBrowser, mobilePage, waitSplash } from './lib/harness.mjs';

const { base, server } = await serveArg();
const browser = await launchBrowser();
const chk = makeChecker();
const ok = chk.ok;

const { page } = await mobilePage(browser, {
  init: ['hint'],
  ctx: { viewport: { width: 393, height: 852 }, hasTouch: true },
});
page.on('pageerror', (e) => console.log('PAGEERROR', String(e).slice(0, 200)));
await page.goto(base + '?open=demo_studio', { waitUntil: 'load' });
await page.waitForSelector('.editor-body [data-bid], .editor-body .md-hit', { timeout: 30000 });
await waitSplash(page, { timeout: 60000, swallow: false });
await page.waitForTimeout(1500);

const facts = await page.evaluate(() => {
  const body = document.body.innerText;
  const atom = (sel) => document.querySelector(sel);
  const lineOf = (el) => {
    if (!el) return null;
    const r = el.getBoundingClientRect();
    return { top: r.top, bottom: r.bottom, text: el.textContent };
  };
  const quote = atom('.mn-atom-quote');
  const callout = atom('.mn-atom-callout');
  const code = atom('.mn-atom-code');
  // 原子宿主段文本（普通文本与块同段判据）
  const hostText = (el) => el?.closest('p,div')?.textContent ?? '';
  return {
    body,
    quote: lineOf(quote),
    callout: lineOf(callout),
    code: lineOf(code),
    quoteHost: hostText(quote),
    calloutHost: hostText(callout),
    tables: document.querySelectorAll('table').length,
  };
});
ok('引用原子渲染', !!facts.quote && facts.quote.text.includes('见干见湿'),
  JSON.stringify(facts.quote));
ok('普通文本与引用原子同段', facts.quoteHost.includes('早上先摸土')
  && facts.quoteHost.includes('别一高兴就浇透'), facts.quoteHost);
ok('callout 原子渲染', !!facts.callout
  && facts.callout.text.includes('新芽怕晒'), JSON.stringify(facts.callout));
ok('短代码原子渲染', !!facts.code
  && facts.code.text.includes('dry?water'), JSON.stringify(facts.code));
ok('块与块同行（callout/短代码纵向重叠）',
  !!facts.callout && !!facts.code
  && facts.callout.top < facts.code.bottom
  && facts.code.top < facts.callout.bottom,
  JSON.stringify({ c: facts.callout, k: facts.code }));
for (const [name, needle] of [
  ['标题块', '本周照料'],
  ['待办块', '薄荷掐了顶'],
  ['引用块', '植物不会说话'],
  ['callout 块', '连着阴雨就停肥'],
  ['表格块', '浇水记录'],
  ['代码块', '周一 浇水'],
  ['列表块', '工具：小铲'],
  ['有序列表', '先看土'],
  ['行内标记', '控水'],
  ['标签', '阳台'],
]) {
  ok(`同页${name}渲染`, facts.body.includes(needle), needle);
}
ok('表格元素在位', facts.tables >= 1, String(facts.tables));
ok('原子骨架不裸露', !facts.body.includes('moment-quote')
  && !facts.body.includes('moment-callout')
  && !facts.body.includes('[[moment-'));

if (process.env.MOMENT_SHOT_DIR) {
  fs.mkdirSync(process.env.MOMENT_SHOT_DIR, { recursive: true });
  await page.screenshot({ path: `${process.env.MOMENT_SHOT_DIR}/seed-studio.png` });
}
await browser.close();
server?.close();
console.log(chk.fails === 0 ? `ALL PASS (${chk.pass})` : `FAIL ${chk.fails}/${chk.total}`);
process.exit(chk.fails === 0 ? 0 : 1);
