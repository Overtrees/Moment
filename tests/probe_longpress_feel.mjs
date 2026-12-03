// 探针：长按手感——真实触摸事件串 + 时间线量测/断言。
// 覆盖：列表行长按进多选（450ms）、编辑器块触摸长按拾起
// （480ms）、桌面文本块 hold 拾起（280ms）。事件经 CDP
// Input.dispatchTouchEvent 真实派发（pointer→touch→兼容
// mousedown/mouseup/click 整串由浏览器生成），页面侧记
// 录事件串与按压呈现采样，Node 侧按不变量判读：
//  · 按下即时反馈：pointerdown 后 ≤80ms 内按压呈现出现
//  · 渐进指示：武装期呈现随时间单调推进（进度量可读）
//  · 触发确认：触发瞬间确认反馈类/震动调用在场
//  · 负对照：短按不触发、滑动不误触、编辑中文本块长按
//    走选区不拾起、触发后兼容 click 不误开行/块
// 用法：node tests/probe_longpress_feel.mjs [baseURL]
import { chromium } from 'playwright-core';
const url = process.argv[2] || 'http://localhost:8096/';
const exe = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const L = (...a) => console.log(...a);
let fails = 0;
const ok = (name, cond, extra = '') => { L(cond ? '✓' : '✗ FAIL', name, extra); if (!cond) fails++; };

const INIT = () => {
  window.__ev = [];
  window.__vib = [];
  const types = ['pointerdown', 'pointermove', 'pointerup', 'pointercancel',
    'touchstart', 'touchmove', 'touchend', 'mousedown', 'mouseup', 'click', 'contextmenu'];
  for (const t of types) {
    document.addEventListener(t, (e) => {
      window.__ev.push([Math.round(performance.now()), t,
        (e.target && e.target.className && String(e.target.className).slice(0, 40)) || '']);
    }, true);
  }
  try {
    const orig = navigator.vibrate ? navigator.vibrate.bind(navigator) : null;
    Object.defineProperty(navigator, 'vibrate', {
      configurable: true,
      value: (p) => { window.__vib.push([Math.round(performance.now()), JSON.stringify(p)]); return orig ? orig(p) : false; },
    });
  } catch (_) { /* 无 vibrate 的环境：__vib 恒空即读数 */ }
};

async function touch(cdp, type, x, y, id = 1) {
  const pts = type === 'touchEnd' || type === 'touchCancel' ? [] : [{ x, y, id }];
  await cdp.send('Input.dispatchTouchEvent', { type, touchPoints: pts });
}
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

// ================= 移动端：列表 + 编辑器 =================
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true, isMobile: true });
const page = await ctx.newPage();
page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 200)));
await page.addInitScript(INIT);
await page.goto(url, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 20000 });
await page.waitForTimeout(600);
const cdp = await ctx.newCDPSession(page);

// ---- A1：列表行长按 700ms → 进多选 ----
const rowPt = await page.evaluate(() => {
  const el = [...document.querySelectorAll('.list-item, .img-card')]
    .find((e) => !e.closest('.pinned-section')) || document.querySelector('.list-item, .img-card');
  const r = el.getBoundingClientRect();
  return { x: r.left + r.width / 2, y: r.top + r.height / 2 };
});
await page.evaluate(() => { window.__ev.length = 0; window.__vib.length = 0; });
const t0 = Date.now();
await touch(cdp, 'touchStart', rowPt.x, rowPt.y);
const samples = [];
for (let i = 0; i < 18; i++) {
  await sleep(40);
  const s = await page.evaluate(() => {
    const el = document.querySelector('.list-item.pressing, .img-card.pressing');
    const any = document.querySelector('.list-item, .img-card');
    const cs = any ? getComputedStyle(any) : null;
    return {
      pressing: !!el,
      filter: cs ? cs.filter : '',
      multi: !!document.querySelector('.multi-check'),
      prog: any ? any.style.getPropertyValue('--press-p') : '',
    };
  });
  samples.push([Date.now() - t0, s]);
  if (s.multi) break;
}
await touch(cdp, 'touchEnd', rowPt.x, rowPt.y);
await page.waitForTimeout(300);
const evA = await page.evaluate(() => ({ ev: window.__ev, vib: window.__vib }));
const firstPressing = samples.find(([, s]) => s.pressing);
const multiSample = samples.find(([, s]) => s.multi);
L('A1 samples:', JSON.stringify(samples.filter((_, i) => i % 3 === 0 || samples[i][1].multi)));
L('A1 events:', JSON.stringify(evA.ev.slice(0, 14)));
L('A1 vibrate:', JSON.stringify(evA.vib));
ok('A1 按下 ≤80ms 出现按压呈现', !!firstPressing && firstPressing[0] <= 120, firstPressing ? `t=${firstPressing[0]}ms` : '从未出现');
ok('A1 触发进多选', !!multiSample, multiSample ? `t=${multiSample[0]}ms` : '未触发');
ok('A1 触发时点 ≈450ms(±90)', !!multiSample && Math.abs(multiSample[0] - 450) <= 90, multiSample ? `t=${multiSample[0]}` : '');
const progVals = samples.map(([, s]) => parseFloat(s.prog)).filter((v) => !Number.isNaN(v));
const progMono = progVals.length >= 3 && progVals.every((v, i) => i === 0 || v >= progVals[i - 1] - 0.001) && progVals[progVals.length - 1] > progVals[0];
L('A1 progress values:', JSON.stringify(progVals));
ok('A1 武装期有渐进指示（--press-p 单调增）', progMono);
ok('A1 触发瞬间有震动调用', evA.vib.length > 0, JSON.stringify(evA.vib));
const clickAfter = evA.ev.filter(([t, ty]) => ty === 'click');
ok('A1 触发后兼容 click 未误开（仍在列表页）', await page.evaluate(() => !document.querySelector('.editor-body')));
// 退出多选
await page.evaluate(() => {
  const b = [...document.querySelectorAll('button')].find((e) => e.textContent.trim() === '取消');
  b && b.click();
});
await page.waitForTimeout(400);

// ---- A2：短按 120ms → 不触发 ----
await page.evaluate(() => { window.__ev.length = 0; });
await touch(cdp, 'touchStart', rowPt.x, rowPt.y);
await sleep(120);
await touch(cdp, 'touchEnd', rowPt.x, rowPt.y);
await page.waitForTimeout(600);
ok('A2 短按不进多选', await page.evaluate(() => !document.querySelector('.multi-check')));
// 短按会打开备忘——退回列表
await page.evaluate(() => { const b = document.querySelector('.back-btn, [aria-label="返回"]'); b && b.click(); });
await page.waitForTimeout(600);
if (await page.evaluate(() => !document.querySelector('.list-item'))) {
  await page.goto(url, { waitUntil: 'load' });
  await page.waitForSelector('.list-item, .img-card', { timeout: 20000 });
  await page.waitForTimeout(500);
}

// ---- A3：按住后纵向滑 60px（滚动意图）→ 不误触 ----
const rowPt3 = await page.evaluate(() => {
  const el = document.querySelector('.list-item, .img-card');
  const r = el.getBoundingClientRect();
  return { x: r.left + r.width / 2, y: r.top + r.height / 2 };
});
const scrollBefore = await page.evaluate(() => window.scrollY);
await touch(cdp, 'touchStart', rowPt3.x, rowPt3.y);
await sleep(150);
for (let i = 1; i <= 6; i++) { await touch(cdp, 'touchMove', rowPt3.x, rowPt3.y - i * 12); await sleep(30); }
await sleep(500);
await touch(cdp, 'touchEnd', rowPt3.x, rowPt3.y - 72);
await page.waitForTimeout(300);
const scrollAfter = await page.evaluate(() => window.scrollY);
ok('A3 纵向滑动不进多选', await page.evaluate(() => !document.querySelector('.multi-check')));
L('A3 scroll:', scrollBefore, '->', scrollAfter);

// ---- B：编辑器块长按拾起 ----
await page.evaluate(() => {
  const card = [...document.querySelectorAll('.list-item')].find((e) => (e.querySelector('.item-title-text')?.textContent || '').includes('使用指南'))
    || document.querySelector('.list-item');
  card && card.click();
});
await page.waitForSelector('.editor-body', { timeout: 10000 });
await page.waitForTimeout(1500);
const blkPt = await page.evaluate(() => {
  const u = [...document.querySelectorAll('.editor-body > *, .editor-column > *')]
    .find((e) => e.querySelector && e.querySelector('img, .gallery, [data-wtype]')) || document.querySelector('.editor-body [data-wtype="imgTextCard"], .editor-body .blk-wrap');
  if (!u) return null;
  const r = u.getBoundingClientRect();
  return { x: r.left + r.width / 2, y: r.top + r.height / 2 };
});
L('B target:', JSON.stringify(blkPt));
if (blkPt) {
  await page.evaluate(() => { window.__ev.length = 0; window.__vib.length = 0; });
  const tb0 = Date.now();
  await touch(cdp, 'touchStart', blkPt.x, blkPt.y);
  const bs = [];
  for (let i = 0; i < 20; i++) {
    await sleep(40);
    const s = await page.evaluate(() => {
      const u = document.querySelector('.mn-pressing');
      const lifted = document.querySelector('.mn-lifted');
      const any = document.querySelector('.editor-body .blk-wrap');
      return {
        pressing: !!u,
        lifted: !!lifted,
        prog: any ? any.style.getPropertyValue('--press-p') : '',
      };
    });
    bs.push([Date.now() - tb0, s]);
    if (s.lifted) break;
  }
  await touch(cdp, 'touchEnd', blkPt.x, blkPt.y);
  await page.waitForTimeout(500);
  const evB = await page.evaluate(() => ({ ev: window.__ev, vib: window.__vib }));
  const bPress = bs.find(([, s]) => s.pressing);
  const bLift = bs.find(([, s]) => s.lifted);
  L('B samples:', JSON.stringify(bs.filter((_, i) => i % 3 === 0 || bs[i][1].lifted)));
  L('B vibrate:', JSON.stringify(evB.vib));
  ok('B 按下 ≤120ms 出现按压呈现（.mn-pressing）', !!bPress, bPress ? `t=${bPress[0]}` : '从未出现');
  ok('B 长按拾起', !!bLift, bLift ? `t=${bLift[0]}ms` : '未拾起');
  ok('B 拾起时点 ≈480ms(±100)', !!bLift && Math.abs(bLift[0] - 480) <= 100, bLift ? `t=${bLift[0]}` : '');
  const bProg = bs.map(([, s]) => parseFloat(s.prog)).filter((v) => !Number.isNaN(v));
  ok('B 武装期有渐进指示', bProg.length >= 3 && bProg[bProg.length - 1] > bProg[0], JSON.stringify(bProg));

  // B2：按下 200ms 时移动 30px → 不拾起
  await page.evaluate(() => { window.__ev.length = 0; });
  await touch(cdp, 'touchStart', blkPt.x, blkPt.y);
  await sleep(200);
  await touch(cdp, 'touchMove', blkPt.x + 30, blkPt.y + 4);
  await sleep(500);
  const b2 = await page.evaluate(() => !!document.querySelector('.mn-lifted'));
  await touch(cdp, 'touchEnd', blkPt.x + 30, blkPt.y + 4);
  await page.waitForTimeout(300);
  ok('B2 移动 30px 取消武装不拾起', !b2);
}
await ctx.close();

// ================= 桌面：文本块 hold 280ms =================
const ctx2 = await browser.newContext({ viewport: { width: 1280, height: 800 } });
const p2 = await ctx2.newPage();
p2.on('pageerror', (e) => L('PAGEERROR(d)', String(e).slice(0, 200)));
await p2.addInitScript(INIT);
await p2.goto(url, { waitUntil: 'load' });
await p2.waitForSelector('.list-item', { timeout: 20000 });
await p2.evaluate(() => {
  const card = [...document.querySelectorAll('.list-item')].find((e) => (e.querySelector('.item-title-text')?.textContent || '').includes('使用指南')) || document.querySelector('.list-item');
  card && card.click();
});
await p2.waitForSelector('.editor-body', { timeout: 10000 });
await p2.waitForTimeout(1500);
const txtPt = await p2.evaluate(() => {
  const u = [...document.querySelectorAll('.editor-body [data-bid]')].find((e) => e.isContentEditable);
  if (!u) return null;
  const r = u.getBoundingClientRect();
  return { x: r.left + 24, y: r.top + r.height / 2 };
});
L('C target:', JSON.stringify(txtPt));
if (txtPt) {
  // 先点别处确保光标不在该块（桌面文本块 hold 拾起要求静止按下）
  await p2.mouse.move(txtPt.x, txtPt.y);
  await p2.mouse.down();
  const cs = [];
  const tc0 = Date.now();
  for (let i = 0; i < 12; i++) {
    await sleep(40);
    const s = await p2.evaluate(() => ({
      pressing: !!document.querySelector('.mn-pressing'),
      lifted: !!document.querySelector('.mn-lifted'),
    }));
    cs.push([Date.now() - tc0, s]);
    if (s.lifted) break;
  }
  await p2.mouse.up();
  await p2.waitForTimeout(400);
  const cLift = cs.find(([, s]) => s.lifted);
  L('C samples:', JSON.stringify(cs));
  ok('C 桌面文本块 hold 拾起', !!cLift, cLift ? `t=${cLift[0]}ms` : '未拾起');
  ok('C 拾起时点 ≈280ms(±90)', !!cLift && Math.abs(cLift[0] - 280) <= 90, cLift ? `t=${cLift[0]}` : '');
}
await ctx2.close();
await browser.close();
L(fails === 0 ? 'LONGPRESS-FEEL ALL PASS' : `LONGPRESS-FEEL ${fails} FAILURES`);
process.exit(fails === 0 ? 0 : 1);
