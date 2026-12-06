// 探针：列表多选与系统文本选择的冲突（fix_multiselect_text_
// selection_conflict，§66）。用户真机实报：Web 首页多选态下长按
// 卡片标题，iOS Safari 系统文本选区（蓝手柄+高亮）压在已选中卡
// 上——根因 = 卡面只写标准 user-select，WebKit 选区机理只认
// -webkit-user-select（分开计算、实测卡面 prefixed 仍为 text），
// 且卡面无 -webkit-touch-callout 抑制。
// 双引擎分工（口径如实）：
//  · WebKit（本探针主场）：计算样式逐值（卡面/标题的 prefixed
//    必须 none）+ 按压保持与多选内拖动下 DOM 选区恒空——iOS 长
//    按选区是 WKWebView UI 层手势、无头 WebKit 无此面，真机终
//    判归装机手验；此处锁选区机理的 CSS 前提与按压行为。
//    注：卡面双击的第一击即打开备忘（点按语义），故选区行为
//    不用双击测——改用按压保持（与真实长按同路径）。
//  · Chromium（CDP 真实触摸整串）：长按标题→充能呈现→450ms 进
//    多选全程选区恒空；多选内点按切换、短按打开、纵滑滚动不回
//    归（§64 协同面）。
//  · 负对照（双引擎共用）：编辑页正文双击选词必须仍能选出——
//    禁选只许落在列表卡面这一非编辑表面。
// 用法：node tests/probe_multiselect_selection.mjs [baseURL] [webkit|chromium|both]
import { chromium, webkit } from 'playwright-core';
const url = process.argv[2] || 'http://localhost:8096/';
const engine = process.argv[3] || 'both';
const L = (...a) => console.log(...a);
let fails = 0;
const ok = (name, cond, extra = '') => { L(cond ? '✓' : '✗ FAIL', name, extra); if (!cond) fails++; };
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

const ROW = '.swipe-wrapper:has(.swipe-actions)';
const TITLE = ROW + ' .list-item .item-title-text, ' + ROW + ' .img-card .img-card-title-text';
const SEL = () => { const s = window.getSelection(); return s ? s.toString() : ''; };

async function splashGone(page) {
  await page.waitForSelector('#mn-splash', { state: 'detached', timeout: 20000 }).catch(() => {});
}
async function openList(page) {
  await page.goto(url, { waitUntil: 'load' });
  await page.waitForSelector(ROW, { timeout: 30000 });
  await splashGone(page);
  await page.waitForTimeout(600);
}
async function titlePoint(page) {
  return page.evaluate((s) => {
    const el = document.querySelector(s);
    if (!el) return null;
    const r = el.getBoundingClientRect();
    return { x: r.x + Math.min(r.width / 2, 40), y: r.y + r.height / 2 };
  }, TITLE);
}
// 编辑页负对照：正文必须仍可选中。选词法按引擎分：WebKit 双击
// 选词成立；Chromium 下编辑器自有指针机吞鼠标双击/拖选（其拾起
// 手势面），改走单击置光标 + Shift+方向键——两路都是各自引擎的
// 真实选择路径（隔离实验定版，见修复报告）。
async function editorSelectText(page, mode) {
  const pt = await page.evaluate(() => {
    const body = document.querySelector('.editor-body');
    if (!body) return null;
    const walker = document.createTreeWalker(body, NodeFilter.SHOW_TEXT, {
      acceptNode: (n) => (n.textContent.trim().length >= 10 ? NodeFilter.FILTER_ACCEPT : NodeFilter.FILTER_SKIP),
    });
    const node = walker.nextNode();
    if (!node) return null;
    const range = document.createRange();
    range.setStart(node, 2);
    range.setEnd(node, Math.min(node.textContent.length, 6));
    const r = range.getBoundingClientRect();
    return { x: r.x + r.width / 2, y: r.y + r.height / 2, x0: r.x + 1 };
  });
  if (!pt) return null;
  if (mode === 'webkit') {
    await page.mouse.click(pt.x, pt.y, { clickCount: 2 });
    await sleep(200);
  } else {
    await page.mouse.click(pt.x0, pt.y);
    await sleep(200);
    await page.keyboard.down('Shift');
    await page.keyboard.press('ArrowRight');
    await page.keyboard.press('ArrowRight');
    await page.keyboard.press('ArrowRight');
    await page.keyboard.up('Shift');
    await sleep(120);
  }
  return page.evaluate(SEL);
}
async function exitMulti(page) {
  // 与 probe_multiselect 同口径：取消钮 = 栏内首颗 .multi-bar-btn
  await page.locator('.multi-bar-btn').first().click({ timeout: 5000 }).catch(() => {});
  await sleep(400);
  return page.evaluate(() => !document.querySelector('.multi-check'));
}

async function runWebKit() {
  L('--- WebKit ---');
  const browser = await webkit.launch();
  const ctx = await browser.newContext({
    viewport: { width: 393, height: 852 }, hasTouch: true, isMobile: true,
    userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1',
  });
  const page = await ctx.newPage();
  page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 160)));
  await openList(page);
  // ① 计算样式：卡面标准+prefixed、标题 prefixed 必须为 none
  const styles = await page.evaluate(() => {
    const q = (s) => { const el = document.querySelector(s); return el ? getComputedStyle(el) : null; };
    const t = q('.list-item .item-title-text') || q('.img-card .img-card-title-text');
    const card = q('.list-item') || q('.img-card');
    return {
      cardStd: card ? card.userSelect : null,
      cardWk: card ? card.webkitUserSelect : null,
      titleWk: t ? t.webkitUserSelect : null,
    };
  });
  // WebKit CSSOM 本机构建不暴露未前缀 userSelect（computed
  // 无此键、stylesheet getPropertyValue('user-select') 亦空；
  // Chromium 双键皆 none）。选区机理认的是 -webkit-user-select
  // （下方两条锁）；标准属性由 verify §66 锁 CSS 源码三件套。
  // 此处：CSSOM 若给出 userSelect 必须为 none；若引擎未暴露
  // （undefined/null/''），以 prefixed 已为 none 为充分——对齐
  // 引擎能力，不放宽产品期望。
  const cardStdOk = styles.cardStd === 'none'
    || ((styles.cardStd == null || styles.cardStd === '') && styles.cardWk === 'none');
  ok('WK 卡面 user-select = none', cardStdOk, JSON.stringify(styles));
  ok('WK 卡面 -webkit-user-select = none', styles.cardWk === 'none');
  ok('WK 标题文本 -webkit-user-select = none', styles.titleWk === 'none');
  const pt = await titlePoint(page);
  ok('WK 标题坐标取得', !!pt);
  if (pt) {
    // ② 按压保持（真实长按同路径）：充能中与进多选后选区恒空
    await page.mouse.move(pt.x, pt.y);
    await page.mouse.down();
    await sleep(300);
    ok('WK 按压 300ms 选区为空', (await page.evaluate(SEL)) === '');
    await page.waitForSelector('.multi-check', { timeout: 3000 }).catch(() => {});
    ok('WK 按压保持已进多选', await page.evaluate(() => !!document.querySelector('.multi-check')));
    ok('WK 进多选后选区为空', (await page.evaluate(SEL)) === '');
    await page.mouse.up();
    await sleep(250);
    // ③ 多选内拖过标题：选区恒空（点按只切换勾选、不选字）
    await page.mouse.move(pt.x - 20, pt.y);
    await page.mouse.down();
    await page.mouse.move(pt.x + 20, pt.y, { steps: 6 });
    await sleep(120);
    ok('WK 多选内拖过标题选区为空', (await page.evaluate(SEL)) === '');
    await page.mouse.up();
    await sleep(250);
    ok('WK 已退出多选', await exitMulti(page));
    // ④ 负对照：打开备忘进编辑页，正文双击选词必须仍可选
    await page.mouse.click(pt.x, pt.y);
    await page.waitForSelector('.editor-body', { timeout: 15000 }).catch(() => {});
    await page.waitForTimeout(800);
    ok('WK 已进编辑页', await page.evaluate(() => !!document.querySelector('.editor-body')));
    const es = await editorSelectText(page, 'webkit');
    ok('WK 编辑页正文仍可选中（负对照）', typeof es === 'string' && es.length > 0, JSON.stringify(es));
  }
  await browser.close();
}

async function runChromium() {
  L('--- Chromium (CDP real touch) ---');
  const exe = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
  const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true, isMobile: true });
  const page = await ctx.newPage();
  page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 160)));
  await page.addInitScript(() => {
    window.__vib = [];
    try {
      const orig = navigator.vibrate ? navigator.vibrate.bind(navigator) : null;
      Object.defineProperty(navigator, 'vibrate', {
        configurable: true,
        value: (p) => { window.__vib.push(JSON.stringify(p)); return orig ? orig(p) : false; },
      });
    } catch (_) {}
  });
  await openList(page);
  const cdp = await ctx.newCDPSession(page);
  const touch = (type, pts) => cdp.send('Input.dispatchTouchEvent', { type, touchPoints: pts });
  const tap = async (x, y) => { await touch('touchStart', [{ x, y, id: 1 }]); await sleep(70); await touch('touchEnd', []); await sleep(250); };
  const pt = await titlePoint(page);
  ok('CR 标题坐标取得', !!pt);
  if (pt) {
    // ① 真实触摸长按标题：充能→进多选，全程选区恒空
    await touch('touchStart', [{ x: pt.x, y: pt.y, id: 1 }]);
    await sleep(300);
    ok('CR 长按 300ms 充能呈现在位', await page.evaluate(() => !!document.querySelector('.list-item.pressing, .img-card.pressing')));
    ok('CR 长按 300ms 选区为空', (await page.evaluate(SEL)) === '');
    await sleep(400);
    ok('CR 长按 700ms 已进多选', await page.evaluate(() => !!document.querySelector('.multi-check')));
    ok('CR 长按 700ms 选区为空', (await page.evaluate(SEL)) === '');
    await sleep(500);
    ok('CR 长按 1200ms 选区仍为空', (await page.evaluate(SEL)) === '');
    await touch('touchEnd', []);
    await sleep(250);
    // ② 多选内点按另一行切换勾选
    const rows = await page.evaluate(() => {
      const out = [];
      document.querySelectorAll('.swipe-wrapper:has(.swipe-actions) .list-item, .swipe-wrapper:has(.swipe-actions) .img-card').forEach((el) => {
        const r = el.getBoundingClientRect();
        if (r.bottom > 0 && r.top < innerHeight) out.push({ x: r.x + r.width / 2, y: r.y + r.height / 2 });
      });
      return out;
    });
    const selCount = () => page.evaluate(() => document.querySelectorAll('.swipe-wrapper.multi-selected').length);
    const before = await selCount();
    if (rows.length >= 2) {
      await tap(rows[1].x, rows[1].y);
      ok('CR 多选内点按切换勾选', (await selCount()) !== before, `before=${before} after=${await selCount()}`);
    } else {
      ok('CR 多选内点按切换勾选', false, '可见行数 < 2');
    }
    // ③ 退出多选后纵滑滚动：页面滚动、无选区、未误入多选
    ok('CR 已退出多选', await exitMulti(page));
    const y0 = await page.evaluate(() => scrollY);
    const mid = { x: 196, y: 500 };
    await touch('touchStart', [{ x: mid.x, y: mid.y, id: 1 }]);
    for (let i = 1; i <= 5; i++) { await touch('touchMove', [{ x: mid.x, y: mid.y - i * 40, id: 1 }]); await sleep(30); }
    await touch('touchEnd', []);
    await sleep(400);
    ok('CR 纵滑后页面已滚动', (await page.evaluate(() => scrollY)) > y0, `y0=${y0}`);
    ok('CR 纵滑未误入多选', await page.evaluate(() => !document.querySelector('.multi-check')));
    ok('CR 纵滑后选区为空', (await page.evaluate(SEL)) === '');
    // ④ 短按打开进编辑页 + 负对照双击选词
    await page.evaluate(() => scrollTo(0, 0));
    await sleep(300);
    const pt2 = await titlePoint(page);
    if (pt2) {
      await tap(pt2.x, pt2.y);
      await page.waitForSelector('.editor-body', { timeout: 15000 }).catch(() => {});
      await page.waitForTimeout(800);
      ok('CR 短按打开进编辑页', await page.evaluate(() => !!document.querySelector('.editor-body')));
      const es = await editorSelectText(page, 'chromium');
      ok('CR 编辑页正文仍可选中（负对照）', typeof es === 'string' && es.length > 0, JSON.stringify(es));
    }
  }
  await browser.close();
}

if (engine === 'webkit' || engine === 'both') await runWebKit();
if (engine === 'chromium' || engine === 'both') await runChromium();
L(fails === 0 ? 'MULTISELECT-SELECTION ALL PASS' : `MULTISELECT-SELECTION ${fails} FAIL`);
process.exit(fails === 0 ? 0 : 1);
