// Web 上推与拖动选区冲突（fix_web_selection_reveal_conflict）。
// 病灶（2026-12-19 真机日志 19:37）：拖选期间 reveal 以大
// 位移滚动页面与拖选冲突——19:36:09 selection delta=-1687
// （caretBottom=-1136、gapAfter=-157 光标落键盘下）、紧接
// geom-settle delta=-1612；kb 在拖选期振荡 276→102→341。
// 定因三项：①拖选期 selectionchange 焦点位移被认光标意图、
// 清手动账，vv/geom 触发随之在手指下滚页（仲裁无拖选抑制）；
// ②caretFocusRect 无矩形时回落父元素矩形（整块高），delta
// 按元素顶算出过冲大位移；③非折叠选区变化亦清手动账。
// 夹具模式同 probe_kb_dismiss_scroll_jitter：真桥 JS+真
// CSS 装 WebKit，假 visualViewport，真指针拖选走手势链。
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
for (let i = 0; i < 30; i++) paras.push(`<div class="blk-p ed-line" data-bid="sd-p${i}" data-btype="paragraph">拖选填充段落第${i}行文字内容占位占位</div>`);
paras.push('<div class="blk-p ed-line" data-bid="sd-a" data-btype="paragraph">甲段拖选起点文字甲乙丙丁戊己庚辛</div>');
paras.push('<div class="blk-p ed-line" data-bid="sd-b" data-btype="paragraph">乙段拖选中段文字子丑寅卯辰巳午未</div>');
paras.push('<div class="blk-p ed-line" data-bid="sd-c" data-btype="paragraph">丙段拖选终点文字申酉戌亥甲乙丙丁</div>');
for (let i = 0; i < 30; i++) paras.push(`<div class="blk-p ed-line" data-bid="sd-z${i}" data-btype="paragraph">下方填充段落第${i}行文字内容占位</div>`);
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
});
await page.evaluate((src) => { (0, eval)('(function(){' + src + '})()'); }, bridge);
const wait = (ms) => page.waitForTimeout(ms);
const notes = () => page.evaluate(() => window.__notes.slice());
const clearNotes = () => page.evaluate(() => { window.__notes.length = 0; });
const scrollNotes = async () => (await notes()).filter((n) => n.includes('caret visible scroll'));
const measure = (label) => page.evaluate((label) => {
  const sel = getSelection();
  let focus = null;
  if (sel.rangeCount && sel.focusNode) {
    const r = document.createRange();
    r.setStart(sel.focusNode, sel.focusOffset); r.collapse(true);
    const cr = r.getClientRects();
    const b = cr && cr.length ? cr[cr.length - 1] : r.getBoundingClientRect();
    focus = { top: Math.round(b.top), bottom: Math.round(b.bottom) };
  }
  const vv = window.__fakeVv;
  const bidOf = (n) => n?.parentElement?.closest?.('[data-bid]')?.dataset?.bid
    || (n?.nodeType === 1 ? n.closest?.('[data-bid]')?.dataset?.bid : null) || null;
  return { label, scrollY: Math.round(scrollY),
    vvBottom: Math.round(vv.offsetTop + vv.height), focus,
    gap: focus ? Math.round(vv.offsetTop + vv.height - focus.bottom) : null,
    collapsed: sel.isCollapsed, selText: sel.toString(),
    anchorBid: bidOf(sel.anchorNode), focusBid: bidOf(sel.focusNode) };
}, label);

// A 基线：点甲段→键盘升起→上推（不回归）
await page.evaluate(() => {
  const r = document.querySelector('[data-bid="sd-a"]').getBoundingClientRect();
  window.scrollBy(0, r.bottom - 700);
});
await wait(200);
await page.locator('[data-bid="sd-a"]').tap({ position: { x: 30, y: 13 } });
await wait(400);
await page.evaluate(() => window.__setKb(500));
await wait(600);
let m = await measure('A-kb-up');
console.log(JSON.stringify(m));
check('A kb rise pushes caret gap>=12', m.gap !== null && m.gap >= 12, m);

// B 拖选期零程序滚动：指针在带外文本按下（折叠光标落带
// 外）→ 按住期间键盘升起 + 拖选扩展 + 几何定高，reveal
// 不得在手指下滚动（修复前红：按下折叠 selectionchange
// 认意图即滚、扩展期意图清手动账后 vv 触发再滚）
await page.evaluate(() => {
  const r = document.querySelector('[data-bid="sd-c"]').getBoundingClientRect();
  window.scrollBy(0, r.bottom - 620);
});
await wait(300);
const cBox = await page.locator('[data-bid="sd-c"]').boundingBox();
const aBox = await page.locator('[data-bid="sd-a"]').boundingBox();
await page.mouse.move(cBox.x + 40, cBox.y + 13);
await clearNotes();
await page.mouse.down();
await wait(200);
await page.mouse.move(aBox.x + 120, aBox.y + 13, { steps: 6 });
await page.mouse.move(200, 300, { steps: 6 });
await wait(300);
const yDown = await page.evaluate(() => Math.round(scrollY));
await page.evaluate(() => window.__setKb(500));
await wait(400);
await page.evaluate(() => window.__setKb(380));
await page.evaluate(() => {
  const el = document.querySelector('[data-bid="sd-p0"]');
  el.style.height = '80px';
});
await wait(500);
m = await measure('B-during-drag');
const bScrolls = await scrollNotes();
console.log(JSON.stringify(m));
check('B no prog scroll during selection drag',
  bScrolls.length === 0 && !m.collapsed
    && m.focus && Math.abs(m.focus.top - 300) <= 40,
  { bScrolls, yDown, scrollY: m.scrollY, collapsed: m.collapsed, focus: m.focus });

// C 松手复检：松手前收窄带宽使焦点端落带外，松手复检
// 须补推至 gap>=12，选区范围与拖动终点一致（锚丙段、
// 选文含甲乙段、焦端不漂移）
await page.evaluate(() => window.__setKb(260));
await wait(300);
await clearNotes();
await page.mouse.up();
await wait(700);
m = await measure('C-release');
console.log(JSON.stringify(m));
check('C release recheck keeps focus end in band gap>=12',
  m.gap !== null && m.gap >= 12 && m.anchorBid === 'sd-c'
    && m.selText.includes('甲段') && m.selText.includes('乙段'),
  m);
await page.evaluate(() => { document.querySelector('[data-bid="sd-p0"]').style.height = ''; });
await wait(300);

// D 无矩形光标不过冲：光标置空文本节点（高块内），reveal
// 不得按整块顶算大位移把光标推到带外（修复前红：元素矩
// 形回落 delta 过冲 gapAfter<12）
await page.evaluate(() => {
  const host = document.querySelector('.run-host');
  const tall = document.createElement('div');
  tall.className = 'blk-p ed-line';
  tall.dataset.bid = 'sd-tall';
  tall.dataset.btype = 'paragraph';
  const img = document.createElement('img');
  img.alt = '';
  img.style.cssText = 'width:100%;display:block;height:520px';
  img.src = 'data:image/svg+xml,' + encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" width="800" height="520"><rect width="800" height="520" fill="#3a7bd5"/></svg>');
  tall.appendChild(img);
  const empty = document.createTextNode('');
  tall.appendChild(empty);
  host.insertBefore(tall, document.querySelector('[data-bid="sd-a"]'));
  window.__emptyNode = empty;
  const r = tall.getBoundingClientRect();
  window.scrollBy(0, r.bottom - 300);
});
await wait(300);
await page.evaluate(() => {
  document.querySelector('.run-host').focus({ preventScroll: true });
  const sel = getSelection();
  const r = document.createRange();
  r.setStart(window.__emptyNode, 0); r.collapse(true);
  sel.removeAllRanges(); sel.addRange(r);
});
await clearNotes();
await page.evaluate(() => window.__setKb(500));
await wait(700);
m = await measure('D-empty-node-caret');
const dScrolls = await scrollNotes();
console.log(JSON.stringify(m));
check('D empty-node caret no overshoot scroll',
  dScrolls.every((n) => { const g = /gapAfter=(-?\d+)/.exec(n); return !g || Number(g[1]) >= 12; }),
  { dScrolls, gap: m.gap });

// E 拖选后打字跟随不回归：折叠选区打字换行仍上推
await page.locator('[data-bid="sd-c"]').tap({ position: { x: 30, y: 13 } });
await wait(400);
await clearNotes();
await page.keyboard.type('续打文字');
await wait(600);
m = await measure('E-typing-follow');
console.log(JSON.stringify(m));
check('E typing follow still pushes caret in band', m.gap !== null && m.gap >= 12, m);

// F 系统菜单吞松手后粘贴跟随（fix_web_caret_follow_
// stuck_drag，真机 18:25:27）：指针按下不松（模拟
// touchend 被系统粘贴菜单吞掉）→ 粘贴事件终止指针
// 会话 → 光标落带外时 reveal 须补推 gap>=12（修复前
// 红：selPtrDown 滞留，selection/vv 全 skip
// selection-drag 不跟随）
await page.evaluate(() => {
  const r = document.querySelector('[data-bid="sd-c"]').getBoundingClientRect();
  window.scrollBy(0, r.bottom - 620);
});
await wait(300);
const fBox = await page.locator('[data-bid="sd-c"]').boundingBox();
await page.mouse.move(fBox.x + 40, fBox.y + 13);
await page.mouse.down();
await wait(200);
await page.evaluate(() => window.__setKb(500));
await wait(300);
await clearNotes();
await page.evaluate(() => {
  const host = document.querySelector('.run-host');
  host.dispatchEvent(new Event('paste', { bubbles: true }));
  const el = document.querySelector('[data-bid="sd-z5"]');
  const sel = getSelection();
  const r = document.createRange();
  r.setStart(el.firstChild, 4); r.collapse(true);
  sel.removeAllRanges(); sel.addRange(r);
});
await wait(800);
m = await measure('F-paste-after-stuck-drag');
const fNotes = await notes();
console.log(JSON.stringify(m));
check('F paste ends stuck drag session caret follows gap>=12',
  m.gap !== null && m.gap >= 12
    && fNotes.some((n) => n.includes('caret drag session end reason=paste')),
  { gap: m.gap, fNotes: fNotes.filter((n) => n.includes('caret')) });
await page.mouse.up();
await wait(300);

const failed = results.filter((r) => !r.ok);
console.log(failed.length ? 'FAILURES ' + failed.map((r) => r.name).join('; ') : 'ALL PASS');
await browser.close();
process.exit(failed.length ? 1 : 0);
