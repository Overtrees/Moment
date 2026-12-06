// 探针：长按手感——真实触摸事件串 + 页内时间线采样断言。
// 覆盖：列表行长按进多选（450ms）、编辑器块触摸长按拾起
// （480ms）、桌面文本块 hold 拾起（280ms）。触摸经 CDP
// Input.dispatchTouchEvent 真实派发（pointer→touch→兼容
// mousedown/mouseup/click 整串由浏览器生成）；页内采样
// 器以 25ms 间隔记录被按元素的呈现时间线，Node 侧判读：
//  · 按下即时反馈：pointerdown 后 ≤120ms 按压呈现出现
//  · 渐进指示：武装期 --press-p 计算值单调推进
//  · 触发确认：触发时点合规格 + 震动调用/确认呈现 在场
//  · 负对照：短按不触发、纵滑不误触、移动取消武装、
//    触发后兼容 click 不误开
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
        (e.target && e.target.className && String(e.target.className).slice(0, 30)) || '']);
    }, true);
  }
  try {
    const orig = navigator.vibrate ? navigator.vibrate.bind(navigator) : null;
    Object.defineProperty(navigator, 'vibrate', {
      configurable: true,
      value: (p) => { window.__vib.push([Math.round(performance.now()), JSON.stringify(p)]); return orig ? orig(p) : false; },
    });
  } catch (_) { /* 无 vibrate 环境：__vib 恒空即读数 */ }
  // 页内时间线采样器：el 为被按元素；每 25ms 记一行
  // [t, pressing, prog, lifted, multi, filter]。
  window.__sampleStart = (el) => {
    window.__tl = [];
    const t0 = performance.now();
    const snap = () => {
      const cs = el ? getComputedStyle(el) : null;
      window.__tl.push([
        Math.round(performance.now() - t0),
        el ? (el.classList.contains('pressing') || el.classList.contains('mn-pressing')) : false,
        cs ? parseFloat(cs.getPropertyValue('--press-p')) || 0 : 0,
        el ? el.classList.contains('mn-lifted') : false,
        !!document.querySelector('.multi-check'),
        cs ? cs.filter : '',
      ]);
    };
    snap();
    window.__tlTimer = setInterval(snap, 25);
  };
  window.__sampleStop = () => { clearInterval(window.__tlTimer); return window.__tl; };
};

async function touch(cdp, type, x, y, id = 1) {
  const pts = type === 'touchEnd' || type === 'touchCancel' ? [] : [{ x, y, id }];
  await cdp.send('Input.dispatchTouchEvent', { type, touchPoints: pts });
}
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
async function splashGone(page) {
  await page.waitForSelector('#mn-splash', { state: 'detached', timeout: 20000 }).catch(() => {});
}

// ================= 移动端 =================
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true, isMobile: true });
const page = await ctx.newPage();
page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 200)));
await page.addInitScript(INIT);
await page.goto(url, { waitUntil: 'load' });
await page.waitForSelector('.swipe-wrapper:has(.swipe-actions)', { timeout: 20000 });
await splashGone(page);
await page.waitForTimeout(500);
const cdp = await ctx.newCDPSession(page);
const rowSel = '.swipe-wrapper:has(.swipe-actions) .list-item, .swipe-wrapper:has(.swipe-actions) .img-card';

// ---- A1：列表行长按 → 进多选 ----
const a1 = await page.evaluate((sel) => {
  const el = document.querySelector(sel);
  el.scrollIntoView({ block: 'center' });
  const r = el.getBoundingClientRect();
  window.__sampleStart(el);
  return { x: r.left + r.width / 2, y: r.top + r.height / 2 };
}, rowSel);
await page.evaluate(() => { window.__ev.length = 0; window.__vib.length = 0; });
await touch(cdp, 'touchStart', a1.x, a1.y);
await sleep(750);
const tlA = await page.evaluate(() => window.__sampleStop());
await touch(cdp, 'touchEnd', a1.x, a1.y);
await page.waitForTimeout(300);
const evA = await page.evaluate(() => ({ ev: window.__ev, vib: window.__vib }));
L('A1 timeline:', JSON.stringify(tlA.filter((_, i) => i % 4 === 0 || tlA[i][4])));
L('A1 events:', JSON.stringify(evA.ev.slice(0, 12)));
L('A1 vibrate:', JSON.stringify(evA.vib));
const aPress = tlA.find((r) => r[1]);
const aMulti = tlA.find((r) => r[4]);
ok('A1 按下 ≤120ms 出现按压呈现', !!aPress && aPress[0] <= 120, aPress ? `t=${aPress[0]}` : '从未出现');
ok('A1 触发进多选', !!aMulti, aMulti ? `t=${aMulti[0]}ms` : '未触发');
ok('A1 触发时点 ≈450ms(±90)', !!aMulti && Math.abs(aMulti[0] - 450) <= 90, aMulti ? `t=${aMulti[0]}` : '');
const aProg = tlA.map((r) => r[2]);
// 单调判读只取武装段（首个 multi=true 样本之前）：
// 触发瞬间摘类归零是设计形态、不入单调判读。
const aArmEnd = tlA.findIndex((r) => r[4]);
const aArm = aArmEnd > 0 ? aProg.slice(0, aArmEnd) : aProg;
const aProgMono = aArm.some((v) => v > 0) && aArm.every((v, i) => i === 0 || v >= aArm[i - 1] - 0.001);
L('A1 progress:', JSON.stringify(aProg));
ok('A1 武装期渐进指示单调推进', aProgMono && aArm[aArm.length - 1] > 0.5);
ok('A1 触发瞬间震动调用', evA.vib.length > 0, JSON.stringify(evA.vib));
ok('A1 触发后仍在列表页（兼容 click 未误开）', await page.evaluate(() => !document.querySelector('.editor-body')));
await page.evaluate(() => {
  const b = [...document.querySelectorAll('.multi-bar button')].find((e) => e.textContent.trim() === '取消');
  b && b.click();
});
await page.waitForTimeout(400);

// ---- A2：短按 120ms → 不触发（点按打开属正常路径，验后回退） ----
await touch(cdp, 'touchStart', a1.x, a1.y);
await sleep(120);
await touch(cdp, 'touchEnd', a1.x, a1.y);
await page.waitForTimeout(700);
ok('A2 短按不进多选', await page.evaluate(() => !document.querySelector('.multi-check')));
await page.goBack().catch(() => {});
await page.waitForTimeout(800);
if (await page.evaluate(() => !document.querySelector('.swipe-wrapper'))) {
  await page.goto(url, { waitUntil: 'load' });
  await page.waitForSelector('.swipe-wrapper:has(.swipe-actions)', { timeout: 20000 });
  await splashGone(page);
  await page.waitForTimeout(400);
}

// ---- A3：按住纵滑（滚动意图）→ 不误触且页面滚动 ----
const a3 = await page.evaluate((sel) => {
  const el = document.querySelector(sel);
  el.scrollIntoView({ block: 'center' });
  const r = el.getBoundingClientRect();
  return { x: r.left + r.width / 2, y: r.top + r.height / 2 };
}, rowSel);
const sc0 = await page.evaluate(() => window.scrollY);
await touch(cdp, 'touchStart', a3.x, a3.y);
await sleep(150);
for (let i = 1; i <= 6; i++) { await touch(cdp, 'touchMove', a3.x, a3.y - i * 12); await sleep(30); }
await sleep(500);
await touch(cdp, 'touchEnd', a3.x, a3.y - 72);
await page.waitForTimeout(300);
ok('A3 纵滑不进多选', await page.evaluate(() => !document.querySelector('.multi-check')));
const sc1 = await page.evaluate(() => window.scrollY);
L('A3 scroll:', sc0, '->', sc1);
ok('A3 页面已滚动（滚动仲裁未被长按吞掉）', sc1 !== sc0);

// ---- B：编辑器块触摸长按拾起 ----
await page.evaluate(() => {
  const card = [...document.querySelectorAll('.list-item')].find((e) => (e.querySelector('.item-title-text')?.textContent || '').includes('使用指南'))
    || document.querySelector('.list-item');
  card && card.click();
});
await page.waitForSelector('.editor-body', { timeout: 10000 });
await page.waitForTimeout(1500);
const units = await page.evaluate(() => [...document.querySelectorAll('.editor-body [data-bid]')]
  .map((e) => e.getAttribute('data-bid')));
L('B units:', JSON.stringify(units.slice(0, 20)));
// 目标 = 第三块文本段（光标不在其中——开篇焦点至多
// 落首块；文本块光标不在本块时触摸长按武装拾起）。
const b1 = await page.evaluate(() => {
  const u = document.querySelectorAll('.editor-body [data-bid]')[2];
  if (!u) return null;
  u.scrollIntoView({ block: 'center' });
  const r = u.getBoundingClientRect();
  window.__sampleStart(u);
  return { x: r.left + r.width / 2, y: r.top + r.height / 2 };
});
if (b1) {
  await page.evaluate(() => { window.__ev.length = 0; window.__vib.length = 0; });
  await touch(cdp, 'touchStart', b1.x, b1.y);
  await sleep(800);
  const tlB = await page.evaluate(() => window.__sampleStop());
  await touch(cdp, 'touchEnd', b1.x, b1.y);
  await page.waitForTimeout(500);
  const evB = await page.evaluate(() => ({ ev: window.__ev, vib: window.__vib }));
  L('B timeline:', JSON.stringify(tlB.filter((_, i) => i % 4 === 0 || tlB[i][3])));
  L('B vibrate:', JSON.stringify(evB.vib));
  const bPress = tlB.find((r) => r[1]);
  const bLift = tlB.find((r) => r[3]);
  ok('B 按下 ≤120ms 出现按压呈现', !!bPress && bPress[0] <= 120, bPress ? `t=${bPress[0]}` : '从未出现');
  ok('B 长按拾起', !!bLift, bLift ? `t=${bLift[0]}ms` : '未拾起');
  ok('B 拾起时点 ≈480ms(±100)', !!bLift && Math.abs(bLift[0] - 480) <= 100, bLift ? `t=${bLift[0]}` : '');
  const bProg = tlB.map((r) => r[2]);
  const bArmEnd = tlB.findIndex((r) => r[3]);
  const bArm = bArmEnd > 0 ? bProg.slice(0, bArmEnd) : bProg;
  L('B progress:', JSON.stringify(bProg));
  ok('B 武装期渐进指示单调推进', bArm.some((v) => v > 0) && bArm.every((v, i) => i === 0 || v >= bArm[i - 1] - 0.001) && bArm[bArm.length - 1] > 0.5);

  // B2：按下 200ms 后移动 30px → 取消武装不拾起
  await touch(cdp, 'touchStart', b1.x, b1.y);
  await sleep(200);
  await touch(cdp, 'touchMove', b1.x + 30, b1.y + 4);
  await sleep(500);
  const b2lift = await page.evaluate(() => !!document.querySelector('.mn-lifted'));
  await touch(cdp, 'touchEnd', b1.x + 30, b1.y + 4);
  await page.waitForTimeout(300);
  ok('B2 移动 30px 取消武装不拾起', !b2lift);

  // B3：编辑中文本块长按 → 不拾起（选区路径不回退）
  // 量法改判（批七修复线，量法复审账）：旧法 u.focus()
  // 对 RunLine（非 contenteditable 本体、宿主才可聚焦）
  // 调用是空转——光标从未进块，按压机 caretInUnit 否决
  // 无从触发、长按照常拾起（产品否决机制本身无恙：
  // B2 窗口的 press cancel 决策行即其在岗证据）。改走
  // 真实编辑态建立：先点入该块（宿主获焦、光标落块内
  // 并断言在位），再长按验不拾起；点位取首文本行字形
  // rect（同 drag_pickup ⑥a 改判，避行间空隙落点）。
  const b3 = await page.evaluate(() => {
    const u = [...document.querySelectorAll('.editor-body [data-bid]')].find((e) => e.isContentEditable);
    if (!u) return null;
    const walker = document.createTreeWalker(u, NodeFilter.SHOW_TEXT);
    let node = walker.nextNode();
    while (node && !node.textContent.length) node = walker.nextNode();
    if (!node) return null;
    const rng = document.createRange();
    rng.setStart(node, 0); rng.setEnd(node, Math.min(5, node.textContent.length));
    const rr = rng.getBoundingClientRect();
    return { x: rr.x + 20, y: rr.y + rr.height / 2, bid: u.getAttribute('data-bid') };
  });
  if (b3) {
    await touch(cdp, 'touchStart', b3.x, b3.y);
    await touch(cdp, 'touchEnd', b3.x, b3.y);
    await sleep(450);
    const caretIn = await page.evaluate((bid) => {
      const s = window.getSelection();
      const n = s && s.anchorNode;
      const el = n ? (n.nodeType === 1 ? n : n.parentElement) : null;
      return !!el && !!el.closest('[data-bid="' + bid + '"]');
    }, b3.bid);
    ok('B3 前置：点入后光标在该文本块内', caretIn);
    await touch(cdp, 'touchStart', b3.x, b3.y);
    await sleep(750);
    const b3lift = await page.evaluate(() => !!document.querySelector('.mn-lifted'));
    await touch(cdp, 'touchEnd', b3.x, b3.y);
    await page.waitForTimeout(300);
    ok('B3 编辑中文本块长按不拾起', !b3lift);
  } else { L('B3 跳过：无可编辑文本块'); }
} else {
  ok('B 找到可拾起块', false, '无第三块');
}
// ---- Diag 决策行（红线第 9 条检测路径） ----
const diagAll = await page.evaluate(() => localStorage.getItem('moment_diag_v1') || '');
ok('Diag 含列表触发行 row longpress multi', diagAll.includes('row longpress multi'));
ok('Diag 含震动能力行 row longpress haptic vibrate（Chromium 有 vibrate）', diagAll.includes('row longpress haptic vibrate'));
ok('Diag 含编辑器武装行 drag press arm touch', diagAll.includes('drag press arm touch'));
ok('Diag 含拾起行 drag pickup', diagAll.includes('drag pickup'));
L('Diag 列表取消行（参考）:', diagAll.includes('row longpress cancel scroll') ? 'cancel scroll 在场' : '未见（触摸滚动由浏览器接管时 pointercancel 先行、属已知形态）');
await ctx.close();

// ================= 桌面：文本块 hold 280ms =================
const ctx2 = await browser.newContext({ viewport: { width: 1280, height: 800 } });
const p2 = await ctx2.newPage();
p2.on('pageerror', (e) => L('PAGEERROR(d)', String(e).slice(0, 200)));
await p2.addInitScript(INIT);
await p2.goto(url, { waitUntil: 'load' });
await p2.waitForSelector('.list-item', { timeout: 20000 });
await splashGone(p2);
await p2.evaluate(() => {
  const card = [...document.querySelectorAll('.list-item')].find((e) => (e.querySelector('.item-title-text')?.textContent || '').includes('使用指南')) || document.querySelector('.list-item');
  card && card.click();
});
await p2.waitForSelector('.editor-body', { timeout: 10000 });
await p2.waitForTimeout(1500);
const c1 = await p2.evaluate(() => {
  const u = [...document.querySelectorAll('.editor-body [data-bid]')].find((e) => e.isContentEditable);
  if (!u) return null;
  const r = u.getBoundingClientRect();
  window.__sampleStart(u);
  return { x: r.left + 24, y: r.top + r.height / 2 };
});
if (c1) {
  await p2.mouse.move(c1.x, c1.y);
  await p2.mouse.down();
  await sleep(500);
  const tlC = await p2.evaluate(() => window.__sampleStop());
  await p2.mouse.up();
  await p2.waitForTimeout(400);
  L('C timeline:', JSON.stringify(tlC.filter((_, i) => i % 3 === 0 || tlC[i][3])));
  const cPress = tlC.find((r) => r[1]);
  const cLift = tlC.find((r) => r[3]);
  ok('C 按下 ≤120ms 出现按压呈现', !!cPress && cPress[0] <= 120, cPress ? `t=${cPress[0]}` : '从未出现');
  ok('C 桌面文本块 hold 拾起', !!cLift, cLift ? `t=${cLift[0]}ms` : '未拾起');
  ok('C 拾起时点 ≈280ms(±90)', !!cLift && Math.abs(cLift[0] - 280) <= 90, cLift ? `t=${cLift[0]}` : '');

  // C2：另一文本块武装后移动 30px → 取消不拾起，
  // 且 Diag 落 press cancel move（移动取消决策的
  // 确定性驱动面：桌面 pointermove 不被浏览器接管）。
  const c2 = await p2.evaluate(() => {
    const us = [...document.querySelectorAll('.editor-body [data-bid]')];
    const u = us[us.length - 1];
    if (!u) return null;
    u.scrollIntoView({ block: 'center' });
    const r = u.getBoundingClientRect();
    return { x: r.left + 24, y: r.top + r.height / 2 };
  });
  if (c2) {
    await p2.mouse.move(c2.x, c2.y);
    await p2.mouse.down();
    await sleep(120);
    await p2.mouse.move(c2.x + 30, c2.y + 2);
    await sleep(400);
    const c2lift = await p2.evaluate(() => !!document.querySelector('.mn-lifted'));
    await p2.mouse.up();
    await p2.waitForTimeout(300);
    ok('C2 移动 30px 取消武装不拾起', !c2lift);
    // Diag 落盘有节流：轮询等记行落盘（≤4s），不以
    // 即时读落空判产品缺陷（调试实证记行真实产生、
    // 只是落盘滞后于事件）。
    let diagD = '';
    for (let i = 0; i < 16; i++) {
      diagD = await p2.evaluate(() => localStorage.getItem('moment_diag_v1') || '');
      if (diagD.includes('drag press cancel move')) break;
      await sleep(250);
    }
    ok('Diag 含武装行 drag press arm mouse', diagD.includes('drag press arm mouse'));
    ok('Diag 含移动取消行 drag press cancel move', diagD.includes('drag press cancel move'));
  } else { ok('C2 找到文本块', false); }
} else { ok('C 找到文本块', false); }
await ctx2.close();
await browser.close();
L(fails === 0 ? 'LONGPRESS-FEEL ALL PASS' : `LONGPRESS-FEEL ${fails} FAILURES`);
process.exit(fails === 0 ? 0 : 1);
