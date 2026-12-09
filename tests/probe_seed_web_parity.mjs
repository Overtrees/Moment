// 专用探针：种子混搭 Web/iOS 呈现同构（fix_seed_web_parity）。
// 病史：demo_mix Web 截图 #旅行恒黑、callout TIP 星图标，
// iOS 蓝字标签+灯泡。定因：打开归一折字面 **…#旅行**
// 转 MD Rich 预览，InlineSegs 文本段不涂标签；callout
// 图标旧原版形与 iOS SF Symbol 分叉。
// 用法：node probe_seed_web_parity.mjs [base]
import { chromium } from 'playwright-core';
import { mkdirSync } from 'node:fs';
import { makeChecker } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';

const base = process.argv[2] || 'http://localhost:8096/';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const chk = makeChecker();
const ok = chk.ok;
const L = chk.L;

const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 160)));
await page.goto(base + '?open=demo_mix', { waitUntil: 'load' });
await page.waitForSelector('.editor-body [data-bid], .editor-body .md-hit', { timeout: 20000 });
await page.waitForTimeout(1500);

const st = await page.evaluate(() => {
  const body = document.querySelector('.editor-body');
  const tags = [...body.querySelectorAll('span.mn-tag-text')].map((e) => e.textContent);
  const tagEl = [...body.querySelectorAll('span.mn-tag-text')].find((e) => e.textContent === '#旅行');
  const callout = body.querySelector('.callout-tip, .callout');
  const iconSvg = callout?.querySelector('.callout-icon svg')?.innerHTML || '';
  return {
    tags,
    tagColor: tagEl ? getComputedStyle(tagEl).color : null,
    bodyColor: getComputedStyle(body).color,
    iconSvg,
    text: body.innerText.slice(0, 400),
  };
});
ok('种子 mx1 #旅行 蓝字标签成形', st.tags.includes('#旅行'), JSON.stringify(st.tags));
ok('标签字色异于正文', !!st.tagColor && st.tagColor !== st.bodyColor, JSON.stringify(st));
ok('callout TIP 灯泡图标（与 iOS lightbulb 同语义）',
  st.iconSvg.includes('M9 18h6') && !st.iconSvg.includes('15.09'),
  st.iconSvg.slice(0, 160));
ok('正文无 ** 骨架泄漏（段落面）', !st.text.includes('**把想去'), st.text.slice(0, 120));

mkdirSync(new URL('../../your_files/seed-web-parity/', import.meta.url), { recursive: true });
await page.screenshot({ path: new URL('../../your_files/seed-web-parity/web-mix-parity.png', import.meta.url).pathname });

await browser.close();
L(chk.fails === 0 ? 'SEED-WEB-PARITY ALL PASS' : `SEED-WEB-PARITY FAILURES: ${chk.fails}`);
process.exit(chk.fails === 0 ? 0 : 1);
