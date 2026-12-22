// 探针：长按手感——真实触摸事件串 + 页内时间线采样断言。
// 覆盖：列表行长按进多选（450ms）、编辑器块触摸长按拾起
// （480ms）、桌面文本块 hold 拾起（280ms）。触摸经 CDP
// Input.dispatchTouchEvent 真实派发（pointer→touch→兼容
//  · 负对照：短按不触发、纵滑不误触、移动取消武装、
// 用法：node tests/probe_longpress_feel.mjs [baseURL]
import { chromium } from 'playwright-core';
import { makeChecker } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
const url = process.argv[2] || 'http://localhost:8096/';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });

const chk = makeChecker();
const ok = chk.ok;
const L = chk.L;


const INIT = () => {
  // Diag trace 档默认关（波次 2 分级）：长按决策行在
  // trace 档，探针须显式开（probe_click_dead 同法）。
  try { localStorage.setItem('moment_diag_trace_v1', '1'); } catch (_) {}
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
    window.__tlT0 = t0;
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
    window.__tlTimer = setInterval(snap, 10);
  };
  window.__sampleStop = () => { clearInterval(window.__tlTimer); return { tl: window.__tl, t0: window.__tlT0 }; };
};

async function touch(cdp, type, x, y, id = 1) {
  const pts = type === 'touchEnd' || type === 'touchCancel' ? [] : [{ x, y, id }];
  await cdp.send('Input.dispatchTouchEvent', { type, touchPoints: pts });
}
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

// 夹具导入（线 B 夹具漂移根治，与 probe_selection_
// longpress 同法）：种子篇为双态预览无 data-bid，编辑器
// 段纯文本块须走夹具篇「双栏混排」（tc02/tc03 段落）。
async function importFixture(page) {
  await page.goto(url, { waitUntil: 'load' });
  await page.waitForSelector('.list-item, .img-card', { timeout: 20000 });
  await splashGone(page);
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 8000 });
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
  await page.setInputFiles('#file-import', new URL('./fixtures/twocol-mix.zip', import.meta.url).pathname);
  await page.waitForSelector('.backup-modal', { timeout: 8000 });
  await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
  await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
  await page.click('.editor-fab.left');
  await page.waitForSelector('.seg-row', { timeout: 8000 });
  await page.click('.editor-fab.left');
  await page.waitForSelector('.glass-search-trigger', { state: 'attached', timeout: 10000 });
  await page.waitForTimeout(400);
  await page.evaluate(() => {
    const card = [...document.querySelectorAll('.list-item, .img-card')]
      .find((e) => (e.querySelector('.item-title-text, .img-card-title-text')?.textContent || '').trim() === '双栏混排');
    card && card.click();
  });
  await page.waitForSelector('.editor-body', { timeout: 10000 });
  await page.waitForSelector('.editor-body [data-bid]', { timeout: 10000 });
  await page.waitForTimeout(1500);
}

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
const tlARaw = await page.evaluate(() => window.__sampleStop());
const tlA = tlARaw.tl;
await touch(cdp, 'touchEnd', a1.x, a1.y);
await page.waitForTimeout(300);
const evA = await page.evaluate(() => ({ ev: window.__ev, vib: window.__vib }));
L('A1 timeline:', JSON.stringify(tlA.filter((_, i) => i % 4 === 0 || tlA[i][4])));
L('A1 events:', JSON.stringify(evA.ev.slice(0, 12)));
L('A1 vibrate:', JSON.stringify(evA.vib));
const aDown = (evA.ev.find((e) => e[1] === 'pointerdown') || [tlARaw.t0])[0] - tlARaw.t0;
const aPress = tlA.find((r) => r[1]);
const aMulti = tlA.find((r) => r[4]);
if (aPress) aPress[0] -= aDown;
if (aMulti) aMulti[0] -= aDown;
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

// ---- Diag 列表段决策行（导入夹具前查，导入替换数据面） ----
const diagRow = await page.evaluate(() => localStorage.getItem('moment_diag_v1') || '');
ok('Diag 含列表触发行 row longpress multi', diagRow.includes('row longpress multi'));
ok('Diag 含震动能力行 row longpress haptic vibrate（Chromium 有 vibrate）', diagRow.includes('row longpress haptic vibrate'));
L('Diag 列表取消行（参考）:', diagRow.includes('row longpress cancel scroll') ? 'cancel scroll 在场' : '未见（触摸滚动由浏览器接管时 pointercancel 先行、属已知形态）');

// ---- B：编辑器块触摸长按拾起（夹具篇） ----
await importFixture(page);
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
  const tlBRaw = await page.evaluate(() => window.__sampleStop());
  const tlB = tlBRaw.tl;
  await touch(cdp, 'touchEnd', b1.x, b1.y);
  await page.waitForTimeout(500);
  const evB = await page.evaluate(() => ({ ev: window.__ev, vib: window.__vib }));
  L('B timeline:', JSON.stringify(tlB.filter((_, i) => i % 4 === 0 || tlB[i][3])));
  L('B vibrate:', JSON.stringify(evB.vib));
  const bDown = (evB.ev.find((e) => e[1] === 'pointerdown') || [tlBRaw.t0])[0] - tlBRaw.t0;
  const bPress = tlB.find((r) => r[1]);
  const bLift = tlB.find((r) => r[3]);
  if (bPress) bPress[0] -= bDown;
  if (bLift) bLift[0] -= bDown;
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
  // B 拾起放下后卡菜单遮罩可能在场，先关再测 B3。
  await page.keyboard.press('Escape');
  await page.waitForSelector('.card-menu-scrim', { state: 'detached', timeout: 5000 }).catch(() => {});
  await page.evaluate(() => {
    const u = document.querySelector('.editor-body [data-bid="tc03"]');
    u && u.scrollIntoView({ block: 'center' });
  });
  await page.waitForTimeout(500);
  const b3 = await page.evaluate(() => {
    const u = document.querySelector('.editor-body [data-bid="tc03"]')
      || [...document.querySelectorAll('.editor-body [data-bid]')].find((e) => e.isContentEditable);
    if (!u) return null;
    const walker = document.createTreeWalker(u, NodeFilter.SHOW_TEXT);
    let node = walker.nextNode();
    while (node && !node.textContent.length) node = walker.nextNode();
    if (!node) return null;
    const rng = document.createRange();
    rng.setStart(node, 0); rng.setEnd(node, Math.min(5, node.textContent.length));
    const rr = rng.getBoundingClientRect();
    // 点位认 elementFromPoint 实测命中本块（双栏/卡片
    // 叠压下 range 坐标可被邻卡覆盖，旧点落 lkc-title
    // 实证）；逐 y 扫描找真命中点，无命中显式 null。
    const ur = u.getBoundingClientRect();
    for (let y = Math.max(rr.y + 4, ur.top + 6); y < ur.bottom - 4; y += 8) {
      const x = rr.x + 20;
      const hit = document.elementFromPoint(x, y);
      const hb = hit && hit.closest ? hit.closest('[data-bid]') : null;
      if (hb && hb.getAttribute('data-bid') === u.getAttribute('data-bid')) {
        return { x, y, bid: u.getAttribute('data-bid') };
      }
    }
    return null;
  });
  if (b3) {
    await touch(cdp, 'touchStart', b3.x, b3.y);
    await touch(cdp, 'touchEnd', b3.x, b3.y);
    await sleep(450);
    const caretInfo = await page.evaluate((bid) => {
      const s = window.getSelection();
      const n = s && s.anchorNode;
      const el = n ? (n.nodeType === 1 ? n : n.parentElement) : null;
      const host = el && el.closest('[data-bid]');
      return { in: !!el && !!el.closest('[data-bid="' + bid + '"]'),
        anchorBid: host ? host.getAttribute('data-bid') : null,
        anchorCls: el ? String(el.className).slice(0, 40) : null };
    }, b3.bid);
    L('B3 caret:', JSON.stringify(caretInfo), 'targetBid:', b3.bid);
    const caretIn = caretInfo.in;
    ok('B3 前置：点入后光标在该文本块内', caretIn);
    await touch(cdp, 'touchStart', b3.x, b3.y);
    await sleep(750);
    const b3lift = await page.evaluate(() => !!document.querySelector('.mn-lifted'));
    await touch(cdp, 'touchEnd', b3.x, b3.y);
    await page.waitForTimeout(300);
    ok('B3 编辑中文本块长按不拾起', !b3lift);
  } else { ok('B3 找到可编辑文本块', false, 'tc03 点位无真命中'); }
} else {
  ok('B 找到可拾起块', false, '无第三块');
}
// ---- Diag 决策行（红线第 9 条检测路径） ----
const diagAll = await page.evaluate(() => localStorage.getItem('moment_diag_v1') || '');
ok('Diag 含编辑器武装行 drag press arm touch', diagAll.includes('drag press arm touch'));
ok('Diag 含拾起行 drag pickup', diagAll.includes('drag pickup'));
await ctx.close();

// ================= 桌面：文本块 hold 280ms =================
const ctx2 = await browser.newContext({ viewport: { width: 1280, height: 800 } });
const p2 = await ctx2.newPage();
p2.on('pageerror', (e) => L('PAGEERROR(d)', String(e).slice(0, 200)));
await p2.addInitScript(INIT);
await importFixture(p2);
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
  const tlCRaw = await p2.evaluate(() => window.__sampleStop());
  const tlC = tlCRaw.tl;
  await p2.mouse.up();
  await p2.waitForTimeout(400);
  L('C timeline:', JSON.stringify(tlC.filter((_, i) => i % 3 === 0 || tlC[i][3])));
  const evC = await p2.evaluate(() => window.__ev);
  const cDown = ([...evC].reverse().find((e) => e[1] === 'mousedown') || [tlCRaw.t0])[0] - tlCRaw.t0;
  const cPress = tlC.find((r) => r[1]);
  const cLift = tlC.find((r) => r[3]);
  if (cPress) cPress[0] -= cDown;
  if (cLift) cLift[0] -= cDown;
  ok('C 按下 ≤120ms 出现按压呈现', !!cPress && cPress[0] <= 120, cPress ? `t=${cPress[0]}` : '从未出现');
  ok('C 桌面文本块 hold 拾起', !!cLift, cLift ? `t=${cLift[0]}ms` : '未拾起');
  ok('C 拾起时点 ≈280ms(±90)', !!cLift && Math.abs(cLift[0] - 280) <= 90, cLift ? `t=${cLift[0]}` : '');

  // C2：另一文本块武装后移动 30px → 取消不拾起，
  // 且 Diag 落 press cancel move（移动取消决策的
  // 确定性驱动面：桌面 pointermove 不被浏览器接管）。
  // C 拾起放下后卡菜单遮罩在场：先关菜单再测 C2
  // （遮罩盖住目标块，elementFromPoint 实证）。
  await p2.keyboard.press('Escape');
  await p2.waitForSelector('.card-menu-scrim', { state: 'detached', timeout: 5000 }).catch(() => {});
  await p2.evaluate(() => {
    const u = document.querySelector('.editor-body [data-bid="tc04"]');
    u && u.scrollIntoView({ block: 'center' });
  });
  await p2.waitForTimeout(500);
  const c2 = await p2.evaluate(() => {
    // 认夹具文本块（末块为尾随空段/原子，移动语义非
    // 文本 hold 取消面，线 B 夹具漂移同因）；点位认
    // elementFromPoint 实测命中（滚动后坐标陈旧点落
    // 邻块 tc02 实证）。
    const u = document.querySelector('.editor-body [data-bid="tc04"]')
      || document.querySelector('.editor-body [data-bid="tc03"]');
    if (!u) return null;
    const r = u.getBoundingClientRect();
    for (let y = r.top + 6; y < r.bottom - 4; y += 8) {
      const x = r.left + 24;
      const hit = document.elementFromPoint(x, y);
      const hb = hit && hit.closest ? hit.closest('[data-bid]') : null;
      if (hb && hb.getAttribute('data-bid') === u.getAttribute('data-bid')) {
        return { x, y };
      }
    }
    const seen = [];
    for (let y = r.top + 6; y < r.bottom - 4; y += 24) {
      const hit = document.elementFromPoint(r.left + 24, y);
      const hb = hit && hit.closest ? hit.closest('[data-bid]') : null;
      seen.push([Math.round(y), hit ? String(hit.className).slice(0, 24) : null,
        hb ? hb.getAttribute('data-bid') : null]);
    }
    return { debug: seen, rect: [r.left, r.top, r.width, r.height] };
  });
  if (c2 && c2.debug) L('C2 target miss:', JSON.stringify(c2));
  if (c2 && c2.x !== undefined) {
    // 清 C 段残留选区：选区与单元相交时按压归选区模式
    // 不武装（连续仲裁），C2 测移动取消须无选区前置。
    await p2.evaluate(() => { const s = window.getSelection(); s && s.removeAllRanges(); });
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
L(chk.fails === 0 ? 'LONGPRESS-FEEL ALL PASS' : `LONGPRESS-FEEL ${chk.fails} FAILURES`);
process.exit(chk.fails === 0 ? 0 : 1);
