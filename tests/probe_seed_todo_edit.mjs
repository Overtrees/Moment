// 种子待办点击进 Md 编辑态（2026-12-10 真机报：
// 《装修踩坑清单》真型 todo 点击只打勾、进不了
// 编辑；种子改 /待办同构 MD 段后锁此行为）。
// 三篇含待办种子逐篇：点待办文字须进编辑态见
// "- [ ] " 源码，打字落文、回车提交回预览。
import { chromium } from 'playwright-core';
import { makeChecker, serveArg } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';

const { base } = await serveArg();
const browser = await chromium.launch({
  executablePath: exe, args: ['--no-sandbox'],
});
const chk = makeChecker();
let pageErrors = 0;

const cases = [
  ['demo_home', '装修踩坑清单', '地板和瓷砖之间用极窄收边条'],
  ['demo_mix', '周末小旅行计划', '相机电池充满'],
  ['demo_guide', '使用指南', '长按这行'],
];
for (const [id, title, text] of cases) {
  const ctx = await browser.newContext({
    viewport: { width: 393, height: 852 }, hasTouch: true,
  });
  await ctx.addInitScript(
    () => localStorage.setItem('moment_hint_editor_v1', '1'));
  const page = await ctx.newPage();
  page.on('pageerror', (e) => {
    if (String(e).includes('ipapi.co')) return;
    pageErrors++; console.log('PAGEERROR', String(e).slice(0, 160));
  });
  await page.goto(`${base}?open=${id}`, { waitUntil: 'load' });
  await page.waitForSelector('.editor-body [data-bid], .editor-body .md-hit', { timeout: 60000 });
  await page.waitForTimeout(1200);
  // 点待办文字（非勾选圆）：须进 Md 编辑态见源码。
  const pt = await page.evaluate((text) => {
    const hit = [...document.querySelectorAll('.md-hit')]
      .find((h) => (h.textContent || '').includes(text));
    const tx = hit && (hit.querySelector('.todo-text') || hit);
    if (!tx) return null;
    const r = tx.getBoundingClientRect();
    return { x: r.left + 30, y: r.top + r.height / 2 };
  }, text);
  chk.ok(`${title} 待办行在册`, !!pt);
  await page.evaluate((text) => {
    const hit = [...document.querySelectorAll('.md-hit')]
      .find((h) => (h.textContent || '').includes(text));
    if (!hit) return;
    const textEl = hit.querySelector('.todo-text') || hit;
    const r = textEl.getBoundingClientRect();
    const x = Math.min(r.left + Math.max(r.width - 8, 40), r.right - 2);
    const y = r.top + r.height / 2;
    hit.dispatchEvent(new MouseEvent('click',
      { bubbles: true, clientX: x, clientY: y, view: window }));
  }, text);
  const editing = await page.waitForFunction((text) => {
    const src = [...document.querySelectorAll('[data-btype="mdsrc"]')]
      .find((e) => (e.textContent || '').includes(text));
    return !!src;
  }, text, { timeout: 8000 }).then(() => true).catch(() => false);
  chk.ok(`${title} 点待办进 Md 编辑态见源码`, editing);
  await page.keyboard.press('End');
  await page.keyboard.type('·探');
  await page.keyboard.press('Enter');
  await page.keyboard.press('Enter');
  const back = await page.waitForFunction((text) => {
    const hit = [...document.querySelectorAll('.md-hit')]
      .find((h) => (h.textContent || '').includes(text));
    return !!(hit && hit.querySelector('input[type="checkbox"]'));
  }, text, { timeout: 8000 }).then(() => true).catch(() => false);
  chk.ok(`${title} 编辑提交回待办预览`, back);
  await ctx.close();
}
chk.ok('零 pageerror', pageErrors === 0);
await browser.close();
chk.finish();
