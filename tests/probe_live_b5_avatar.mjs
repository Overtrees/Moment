// 批五线上复验：首页头像全链（默认恐龙 → google 账号级 → 长按进编辑态选图编辑级 → 恢复默认回落 → 清账号回恐龙）
// 用法：node probe_live_b5_avatar.mjs [base]
import { chromium } from 'playwright-core';

const base = process.argv[2] || 'https://canopies-moment.pages.dev/';
const exe = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const L = (...a) => console.log(...a);
let fails = 0;
const ok = (name, cond, extra = '') => { L(cond ? '✓' : '✗ FAIL', name, extra); if (!cond) fails++; };

const RED = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';
const BLUE = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';
const blueBuf = Buffer.from(BLUE.split(',')[1], 'base64');

const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
page.setDefaultTimeout(25000);
page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 160)));
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.home-avatar-wrap', { timeout: 20000 });

const wrapInfo = () => page.evaluate(() => {
  const w = document.querySelector('.home-avatar-wrap');
  const img = w?.querySelector('img');
  return { cls: w?.className ?? '', imgSrc: img?.getAttribute('src') ?? null, hasSvg: !!w?.querySelector('svg'), html: (w?.innerHTML ?? '').slice(0, 100) };
});

// ---------- 三级：默认恐龙 ----------
const s0 = await wrapInfo();
L('初始态', JSON.stringify(s0));
ok('默认级：无 data 图（恐龙呈现）', s0.imgSrc === null || !String(s0.imgSrc).startsWith('data:image'), s0.html);

// ---------- 二级：google 账号 ----------
await page.evaluate((u) => localStorage.setItem('google_avatar', u), RED);
await page.reload({ waitUntil: 'load' });
await page.waitForSelector('.home-avatar-wrap', { timeout: 20000 });
await page.waitForFunction((u) => document.querySelector('.home-avatar-wrap img')?.getAttribute('src') === u, RED, { timeout: 8000 }).catch(() => {});
const s1 = await wrapInfo();
L('账号级', JSON.stringify(s1));
ok('账号级：google_avatar 呈现', s1.imgSrc === RED);

// ---------- 一级：长按进编辑态 → 选图 ----------
async function longPress() {
  // 就绪门（2026-12-06 普查补全，定因见
  // docs/reports/probe_drift_rootfix_20261206.md）：原固定
  // 1800ms 等开屏层退场是手写固定值，而覆盖接管时点实测
  // 可漂到约 1.9s——贴身相撞即指针被开屏层截获。整替为
  // 等 #mn-splash 退场（条件轮询、上限 15s；首页无
  // #editor-root、该条为空安全）。
  await page.waitForFunction(
    () => {
      const r = document.querySelector('#editor-root');
      return !document.getElementById('mn-splash') && (!r || r.getAnimations().length === 0);
    },
    null,
    { timeout: 15000, polling: 100 }
  ).catch(() => {});
  const box = await page.locator('.home-avatar-wrap').boundingBox();
  // 按住 650ms：480ms 触发进编辑态，释放 click 落在进入后 300ms 吞噬窗内（≈170ms），不误触选图/菜单
  await page.mouse.move(box.x + box.width / 2, box.y + box.height / 2);
  await page.mouse.down();
  await page.waitForTimeout(650);
  await page.mouse.up();
  await page.waitForTimeout(500);
  if (!(await wrapInfo()).cls.includes('editing')) {
    await page.mouse.move(box.x + box.width / 2, box.y + box.height / 2);
    await page.mouse.down();
    await page.waitForTimeout(650);
    await page.mouse.up();
    await page.waitForTimeout(500);
  }
}
await longPress();
const e1 = await wrapInfo();
L('长按后', JSON.stringify(e1));
ok('长按 480ms 进编辑态（.editing）', e1.cls.includes('editing'), e1.cls);
// 编辑态点按本应触发隐藏 input 的 click 开选择器；探针面以 setInputFiles 直设 files 触发同一 onchange 处理链
//（Playwright 的 locator.click 会被 filechooser 拦截挂起，故不走 click 段；产品 click→chooser 路径由真机手验面覆盖）
await page.waitForSelector('#file-profile-avatar', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-profile-avatar', { name: 'avatar-blue.png', mimeType: 'image/png', buffer: blueBuf, timeout: 15000 });
await page.waitForFunction(() => !!localStorage.getItem('profile_avatar'), null, { timeout: 10000 }).catch(() => {});
const s2 = await wrapInfo();
const stored = await page.evaluate(() => localStorage.getItem('profile_avatar'));
L('编辑级', JSON.stringify(s2), 'stored?', !!stored);
ok('编辑级：profile_avatar 已存且呈现编辑图', !!stored && s2.imgSrc === stored && s2.imgSrc !== RED);
await page.reload({ waitUntil: 'load' });
await page.waitForSelector('.home-avatar-wrap', { timeout: 20000 });
const s2b = await wrapInfo();
ok('编辑级重载保持（盖过账号级）', s2b.imgSrc === stored);

// ---------- 恢复默认 → 回落账号级 ----------
await longPress();
const e2 = await wrapInfo();
ok('再长按进编辑态', e2.cls.includes('editing'), e2.cls);
if (!(await page.locator('.home-avatar-menu').isVisible().catch(() => false))) {
  await page.locator('.home-avatar-wrap').click();
}
await page.waitForSelector('.home-avatar-menu', { timeout: 8000 });
await page.click('.home-avatar-menu :text("恢复默认")');
await page.waitForFunction(() => !localStorage.getItem('profile_avatar'), null, { timeout: 10000 }).catch(() => {});
await page.waitForTimeout(600);
const s3 = await wrapInfo();
L('恢复默认后', JSON.stringify(s3));
ok('恢复默认：编辑键摘除、回落账号级', s3.imgSrc === RED);

// ---------- 清账号 → 回落恐龙 ----------
await page.evaluate(() => localStorage.removeItem('google_avatar'));
await page.reload({ waitUntil: 'load' });
await page.waitForSelector('.home-avatar-wrap', { timeout: 20000 });
await page.waitForTimeout(600);
const s4 = await wrapInfo();
L('清账号后', JSON.stringify(s4));
ok('清账号：回落默认恐龙（与初始态同形）', s4.imgSrc === s0.imgSrc && s4.hasSvg === s0.hasSvg);

await browser.close();
L(fails === 0 ? 'AVATAR-CHAIN ALL PASS' : `AVATAR-CHAIN FAILURES: ${fails}`);
process.exit(fails === 0 ? 0 : 1);
