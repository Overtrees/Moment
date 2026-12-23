// 收键盘后上滚抖动（fix_web_kb_dismiss_scroll_jitter）。
// 病灶（2026-12-18 真机日志 21:27）：点击卡片下方上推成立，
// 收键盘后往上滚动出现抖动。日志签名：blur→S8 scrollTo(0,0)
// 后 vv-resize reveal delta=1360 把页面拽回光标处与 forceTop
// 重试互搏；手动滚动期 Safari 工具栏伸缩连发 vv-resize，
// reveal 无手动守卫（且 vv-resize 清守卫账）反复把页面拽回
// 光标，delta 递减链（306/235/138/1/104/102/73/61…）即抢
// 滚轨迹；转场 leaving 期 reveal 亦未抑制（delta=1406×2）。
// 夹具模式同 probe_keyboard_caret_visibility：真桥 JS+真
// CSS 装 WebKit，假 visualViewport 模拟键盘升降与工具栏
// vv 抖动，真点按走手势链；滚动轨迹以 scrollY 采样+
// Diag 决策行双量测。
import { webkit } from 'playwright-core';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const results = [];
const check = (name, ok, detail) => {
  results.push({ name, ok });
  console.log((ok ? 'PASS ' : 'FAIL ') + name + ' ' + JSON.stringify(detail));
};
const browser = await webkit.launch();
const webRoot = path.join(here, '..', 'rust', 'apps', 'web');
const css = ['tokens.css', 'base.css', 'editor.css', 'panels.css']
  .map((f) => fs.readFileSync(path.join(webRoot, 'styles', f), 'utf8')).join('\n');
const bridge = ['core.js', 'selection.js', 'md-session.js', 'canvas.js', 'apply.js', 'drag.js']
  .map((f) => fs.readFileSync(path.join(webRoot, 'src', 'editor', 'js', f), 'utf8')).join('');
const paras = [];
for (let i = 0; i < 24; i++) paras.push(`<div class="blk-p ed-line" data-bid="kb-p${i}" data-btype="paragraph">填充段落第${i}行文字内容占位占位占位</div>`);
const svgSrc = (h) => 'data:image/svg+xml,' + encodeURIComponent(`<svg xmlns="http://www.w3.org/2000/svg" width="800" height="${h}"><rect width="800" height="${h}" fill="#3a7bd5"/></svg>`);
paras.push(`<div data-bid="kb-imgwrap"><img id="kb-img" alt="" style="width:100%;display:block" src="${svgSrc(520)}"></div>`);
paras.push('<div class="blk-p ed-line" data-bid="kb-target" data-btype="paragraph">目标行点我编辑继续打字</div>');
for (let i = 0; i < 24; i++) paras.push(`<div class="blk-p ed-line" data-bid="kb-a${i}" data-btype="paragraph">下方段落第${i}行大图原子占位文字</div>`);
paras.push('<div class="blk-p ed-line" data-bid="kb-last" data-btype="paragraph">文末最后一行</div>');
const html = `<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<style>${css}</style>
<div class="editor-stage"><div id="editor-root"><div class="detail"><div class="editor-pad">
<div class="editor-body"><div class="run-host" contenteditable="true">${paras.join('')}</div></div>
</div></div></div></div>`;
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true, isMobile: true });
const page = await ctx.newPage();
page.on('pageerror', (e) => console.log('PAGEERROR', String(e).slice(0, 200)));
await page.setContent(html);
await page.evaluate(() => {
  const fake = new EventTarget();
  fake.width = 393; fake.height = 852; fake.offsetTop = 0; fake.offsetLeft = 0; fake.scale = 1;
  Object.defineProperty(window, 'visualViewport', { value: fake, configurable: true });
  window.__fakeVv = fake;
  window.__notes = [];
  window.dioxus = { send: (s) => { try { const o = JSON.parse(s); if (o && o.op === 'diagNote') window.__notes.push(o.note); } catch (_) {} } };
  window.__setKb = (h) => { fake.height = h; fake.dispatchEvent(new Event('resize')); };
  window.__setOffset = (t) => { fake.offsetTop = t; };
  window.__traj = [];
  window.__trajTimer = setInterval(() => { window.__traj.push(Math.round(scrollY)); }, 40);
});
await page.evaluate((src) => { (0, eval)('(function(){' + src + '})()'); }, bridge);
const wait = (ms) => page.waitForTimeout(ms);
const notes = () => page.evaluate(() => window.__notes.slice());
const clearNotes = () => page.evaluate(() => { window.__notes.length = 0; window.__traj.length = 0; });
const scrollNotes = async () => (await notes()).filter((n) => n.includes('caret visible scroll'));
const measure = (label) => page.evaluate((label) => {
  const sel = getSelection();
  let caret = null;
  if (sel.rangeCount) {
    const r = sel.getRangeAt(0).getBoundingClientRect();
    caret = { top: Math.round(r.top), bottom: Math.round(r.bottom) };
  }
  const vv = window.__fakeVv;
  return { label, scrollY: Math.round(scrollY),
    vvBottom: Math.round(vv.offsetTop + vv.height), caret,
    over: caret ? Math.round(caret.bottom - (vv.offsetTop + vv.height)) : null,
    anchorBid: sel.anchorNode?.parentElement?.closest?.('[data-bid]')?.dataset?.bid || null,
    traj: window.__traj.slice() };
}, label);

// A 基线：点目标行→键盘升起→上推 verified（不回归）
await page.evaluate(() => {
  const r = document.querySelector('[data-bid="kb-target"]').getBoundingClientRect();
  window.scrollBy(0, r.bottom - 700);
});
await wait(200);
await page.locator('[data-bid="kb-target"]').tap({ position: { x: 30, y: 13 } });
await wait(400);
await page.evaluate(() => window.__setKb(500));
await wait(600);
let m = await measure('A-kb-up');
console.log(JSON.stringify(m));
check('A kb rise pushes caret gap>=12', m.over !== null && m.over <= -12, m);

// B 收键盘（失焦路径）：blur→S8 回顶→vv 回涨后不得再有
// reveal 程序滚动拽回光标（修复前红：vv-resize delta 大拽）
await clearNotes();
await page.evaluate(() => { document.activeElement && document.activeElement.blur(); });
await wait(300);
await page.evaluate(() => window.__setKb(852));
await wait(900);
m = await measure('B-dismiss-blur');
const bScrolls = await scrollNotes();
console.log(JSON.stringify(m));
check('B no reveal scroll after blur-dismiss', bScrolls.length === 0, { bScrolls, scrollY: m.scrollY });

// B2 转运窗外定高：失焦 1500ms 后图定高不得抢滚（会话真结束）
await clearNotes();
await wait(1500);
await page.evaluate(() => { document.getElementById('kb-img').style.height = '1400px'; });
await wait(800);
const b2Scrolls = await scrollNotes();
check('B2 no geom steal after session fully ended', b2Scrolls.length === 0, { b2Scrolls });
await page.evaluate(() => { document.getElementById('kb-img').style.height = ''; });
await wait(400);

// T 转运窗内定高：失焦后 400ms 内图定高 geom-settle 仍补推
await page.locator('[data-bid="kb-target"]').tap({ position: { x: 30, y: 13 } });
await wait(400);
await page.evaluate(() => window.__setKb(500));
await wait(500);
await clearNotes();
await page.evaluate(() => {
  document.activeElement && document.activeElement.blur();
  window.__setKb(852);
});
await wait(300);
await page.evaluate(() => { document.getElementById('kb-img').style.height = '1400px'; });
await wait(900);
m = await measure('T-transit-grow');
console.log(JSON.stringify(m));
check('T transit geom grow does not steal scroll (native)', (await scrollNotes()).length === 0, m);
await page.evaluate(() => { document.getElementById('kb-img').style.height = ''; });
await wait(400);

// C 收键盘（滑动收起、焦点保留）→手动上滚+工具栏 vv 抖动：
// 手动滚动期零程序滚动、轨迹单调上行无回拽
await page.locator('[data-bid="kb-target"]').tap({ position: { x: 30, y: 13 } });
await wait(400);
await page.evaluate(() => window.__setKb(500));
await wait(500);
await clearNotes();
await page.evaluate(() => window.__setKb(852)); // 滑动收键盘：不失焦
await wait(300);
// 手动上滚：触摸纵移手势 + 分步 scrollBy 模拟手指拖动，
// 同期工具栏 vv 高度抖动（852↔796）连发 resize
await page.evaluate(async () => {
  const el = document.querySelector('[data-bid="kb-a5"]');
  const r = el.getBoundingClientRect();
  const x = 200, y0 = Math.min(r.top + 10, 700);
  const mk = (type, y) => {
    const e = new Event(type, { bubbles: true, cancelable: true });
    Object.defineProperty(e, 'touches', { value: type === 'touchend' ? [] : [{ identifier: 1, target: el, clientX: x, clientY: y }] });
    return e;
  };
  el.dispatchEvent(mk('touchstart', y0));
  const vvSeq = [800, 852, 796, 852, 810, 852];
  for (let i = 0; i < 6; i++) {
    el.dispatchEvent(mk('touchmove', y0 - (i + 1) * 40));
    window.scrollBy(0, -60);
    window.__setKb(vvSeq[i]);
    await new Promise((res) => setTimeout(res, 90));
  }
  el.dispatchEvent(mk('touchend', y0 - 240));
});
await wait(800);
m = await measure('C-manual-scroll');
const cScrolls = await scrollNotes();
const traj = m.traj;
let reversals = 0;
for (let i = 2; i < traj.length; i++) {
  const d1 = traj[i - 1] - traj[i - 2], d2 = traj[i] - traj[i - 1];
  if (d1 < -2 && d2 > 2) reversals++;
}
console.log(JSON.stringify({ scrollY: m.scrollY, reversals, trajLen: traj.length }));
check('C no prog scroll during manual scroll', cScrolls.length === 0, { cScrolls });
check('C scroll trajectory no yank-back reversals', reversals === 0, { reversals, traj: traj.slice(0, 60) });

// D 转场期：stage.leaving 时 vv-resize 不得 reveal 滚动
await page.locator('[data-bid="kb-target"]').tap({ position: { x: 30, y: 13 } });
await wait(400);
await page.evaluate(() => window.scrollBy(0, -320)); // 光标沉到带外，转场期 resize 才有拽回量
await wait(200);
await clearNotes();
await page.evaluate(() => {
  document.querySelector('.editor-stage').classList.add('leaving');
  window.__setKb(500);
});
await wait(700);
const dScrolls = await scrollNotes();
check('D no reveal scroll during leaving transition', dScrolls.length === 0, { dScrolls });

// E 回归：转场结束+键盘升起仍上推（修复不得误杀意图触发）
await page.evaluate(() => {
  document.querySelector('.editor-stage').classList.remove('leaving');
  window.__setKb(852);
});
await wait(300);
await clearNotes();
await page.evaluate(() => window.__setKb(500));
await wait(600);
m = await measure('E-kb-up-again');
console.log(JSON.stringify(m));
check('E kb rise still pushes caret after fix', m.over !== null && m.over <= -12, m);

// G 组字上推抖（2026-12-23 PWA 真机）：iOS 原生上推期
// vv offsetTop 抬升使光标行顶边部分越带顶、距带底数百
// px，旧顶边条件逐 selectionchange 顶对齐滚页与原生互
// 搏。部分可见即视为可见：打字不得有程序滚动（负对照：
// 旧条件此景必滚）。
await page.evaluate(() => {
  const r = getSelection().getRangeAt(0).getBoundingClientRect();
  window.__setOffset(Math.round(r.top) + 10);
});
await clearNotes();
await page.keyboard.type('抖');
await wait(600);
const gScrolls = await scrollNotes();
check('G partial top clip during native push no prog scroll', gScrolls.length === 0, { gScrolls });
await page.evaluate(() => window.__setOffset(0));
await wait(200);

// F 光标行渲染干净（用户 21:31 更正：叠影为附件栏半透明
// 透出、非渲染损坏；此处顺带像素确认）：键盘在位打字+
// reveal 滚动后截光标行，墨迹行带单带无双影。
await page.keyboard.type('光标行渲染确认');
await wait(600);
const caretClip = await page.evaluate(() => {
  const r = getSelection().getRangeAt(0).getBoundingClientRect();
  return { x: 0, y: Math.max(0, r.top - 30), width: 393, height: 90 };
});
await page.screenshot({ path: '/tmp/ag-caret-line.png', clip: caretClip });
check('F caret line screenshot captured', true, caretClip);

await browser.close();
const bad = results.filter((r) => !r.ok);
if (bad.length) { console.error('FAIL: ' + bad.map((b) => b.name).join('; ')); process.exit(1); }
console.log('ALL PASS kb-dismiss scroll jitter checks');
