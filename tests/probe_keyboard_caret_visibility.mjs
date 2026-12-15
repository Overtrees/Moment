// 键盘升起光标可见性（fix_web_keyboard_caret_visibility）。
// 病灶：覆盖式软键盘只缩 visualViewport、innerHeight 不变，
// 旧 ensureVisible 拿 innerHeight 判界恒判可见、vv resize
// 无避让监听——点正文下半屏进编辑后打字行被键盘盖住、
// 页面不上推；文末行底距仅 safe+32 无上推余量；程序
// focus() 无 preventScroll 把整游程宿主顶滚入视口、兼容
// click 串邻段（旧 dist 实测 scrollY 301→0、点目标行落
// p15；vv 852→500 后光标底缘超 vv 底 +44 且续打不推）。
// 默认夹具模式：真桥 JS（六文件 concat 同生产拼接）+ 真
// CSS 装进 WebKit，visualViewport 以假对象模拟覆盖式键盘
// （height 缩、innerHeight 不变、派发 resize），真点按
// （locator.tap）走完整手势链量测。dist 模式：
// node tests/probe_keyboard_caret_visibility.mjs <dist|http>
// 对真应用同序列（键盘以 viewport 收缩模拟，vv+inner 同
// 缩，口径弱于覆盖式、只作合流后整档复验）。
import { webkit } from 'playwright-core';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { zipStore, serveDist } from './lib/harness.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const arg = process.argv[2] || '';
const results = [];
const check = (name, ok, detail) => {
  results.push({ name, ok });
  console.log((ok ? 'PASS ' : 'FAIL ') + name + ' ' + JSON.stringify(detail));
};
const browser = await webkit.launch();

if (!arg) {
  const webRoot = path.join(here, '..', 'rust', 'apps', 'web');
  const css = ['tokens.css', 'base.css', 'editor.css', 'panels.css']
    .map((f) => fs.readFileSync(path.join(webRoot, 'styles', f), 'utf8')).join('\n');
  const bridge = ['core.js', 'selection.js', 'md-session.js', 'canvas.js', 'apply.js', 'drag.js']
    .map((f) => fs.readFileSync(path.join(webRoot, 'src', 'editor', 'js', f), 'utf8')).join('');
  const paras = [];
  for (let i = 0; i < 24; i++) paras.push(`<div class="blk-p ed-line" data-bid="kb-p${i}" data-btype="paragraph">填充段落第${i}行文字内容占位占位占位</div>`);
  paras.push('<div class="blk-p ed-line" data-bid="kb-target" data-btype="paragraph">目标行<strong>粗体面</strong>点我编辑继续打字</div>');
  for (let i = 0; i < 24; i++) paras.push(`<div class="blk-p ed-line" data-bid="kb-a${i}" data-btype="paragraph">下方段落第${i}行大图原子占位文字</div>`);
  paras.push('<div class="blk-p ed-line" data-bid="kb-last" data-btype="paragraph">文末最后一行</div>');
  const html = `<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<style>${css}</style>
<div id="editor-root"><div class="detail"><div class="editor-pad">
<div class="editor-body"><div class="run-host" contenteditable="true">${paras.join('')}</div></div>
</div></div></div>`;
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true, isMobile: true });
  const page = await ctx.newPage();
  page.on('pageerror', (e) => console.log('PAGEERROR', String(e).slice(0, 200)));
  await page.setContent(html);
  await page.evaluate(() => {
    const fake = new EventTarget();
    fake.width = 393; fake.height = 852; fake.offsetTop = 0; fake.offsetLeft = 0; fake.scale = 1;
    Object.defineProperty(window, 'visualViewport', { value: fake, configurable: true });
    window.__fakeVv = fake;
    window.dioxus = { send: () => {} };
    window.__setKb = (h) => { fake.height = h; fake.dispatchEvent(new Event('resize')); };
  });
  await page.evaluate((src) => { (0, eval)('(function(){' + src + '})()'); }, bridge);
  const wait = (ms) => page.waitForTimeout(ms);
  const measure = (label) => page.evaluate((label) => {
    const sel = getSelection();
    let caret = null;
    if (sel.rangeCount) {
      const r = sel.getRangeAt(0).getBoundingClientRect();
      caret = { top: Math.round(r.top), bottom: Math.round(r.bottom) };
    }
    const vv = window.__fakeVv;
    return { label, scrollY: Math.round(scrollY), innerH: innerHeight,
      vvBottom: Math.round(vv.offsetTop + vv.height), caret,
      over: caret ? Math.round(caret.bottom - (vv.offsetTop + vv.height)) : null,
      anchorBid: sel.anchorNode?.parentElement?.closest?.('[data-bid]')?.dataset?.bid || null,
      kbVar: getComputedStyle(document.documentElement).getPropertyValue('--mn-kb-h').trim() || '(unset)',
      docH: document.documentElement.scrollHeight };
  }, label);

  await page.evaluate(() => {
    const r = document.querySelector('[data-bid="kb-target"]').getBoundingClientRect();
    window.scrollBy(0, r.bottom - 700);
  });
  await wait(200);
  await page.locator('[data-bid="kb-target"]').tap({ position: { x: 30, y: 13 } });
  await wait(500);
  let m = await measure('tap-target');
  console.log(JSON.stringify(m));
  check('tap lands target, no focus-scroll串段', m.anchorBid === 'kb-target' && m.caret && m.caret.bottom <= 712, m);

  await page.evaluate(() => window.__setKb(500));
  await wait(600);
  m = await measure('kb-up-500');
  console.log(JSON.stringify(m));
  check('kb rise pushes caret above vv bottom', m.over !== null && m.over <= -12 && m.innerH === 852, m);
  check('kb var synced', m.kbVar === '352px', m);

  await page.keyboard.type('续打续打续打续打续打续打续打');
  await wait(500);
  m = await measure('typing');
  console.log(JSON.stringify(m));
  check('typing keeps caret visible', m.over !== null && m.over <= -12, m);
  await page.keyboard.press('Enter');
  await wait(500);
  await page.keyboard.type('新行文字继续');
  await wait(500);
  m = await measure('enter-typing');
  console.log(JSON.stringify(m));
  check('enter+typing keeps caret visible', m.over !== null && m.over <= -12, m);

  const syBefore = m.scrollY;
  await page.evaluate(() => window.__setKb(520));
  await wait(500);
  m = await measure('kb-520-neg');
  console.log(JSON.stringify(m));
  check('visible caret: no scroll steal', Math.abs(m.scrollY - syBefore) <= 1, { ...m, syBefore });
  await page.evaluate(() => window.__setKb(852));
  await wait(500);
  m = await measure('kb-down');
  console.log(JSON.stringify(m));
  check('kb down clears kb var', m.kbVar === '(unset)', m);

  await page.evaluate(() => window.scrollTo(0, document.documentElement.scrollHeight));
  await wait(200);
  await page.locator('[data-bid="kb-last"]').tap({ position: { x: 40, y: 13 } });
  await wait(500);
  await page.evaluate(() => window.__setKb(500));
  await wait(600);
  m = await measure('last-line-kb-up');
  console.log(JSON.stringify(m));
  check('doc-end caret pushed above kb', m.anchorBid === 'kb-last' && m.over !== null && m.over <= -12, m);
  await page.evaluate(() => window.__setKb(852));
  await wait(400);

  await page.evaluate(() => {
    const r = document.querySelector('[data-bid="kb-target"]').getBoundingClientRect();
    window.scrollBy(0, r.bottom - 460);
    window.__setKb(500);
  });
  await wait(500);
  await page.locator('[data-bid="kb-target"] strong').tap();
  await wait(600);
  const panel = await page.evaluate(() => {
    const w = document.querySelector('.mn-atom-editor-wrap');
    if (!w) return null;
    const r = w.getBoundingClientRect();
    return { top: Math.round(r.top), bottom: Math.round(r.bottom),
      vvBottom: Math.round(window.__fakeVv.offsetTop + window.__fakeVv.height) };
  });
  console.log(JSON.stringify({ label: 'face-panel', panel }));
  check('face panel above kb', !!panel && panel.bottom <= panel.vvBottom - 7, panel);
  await page.keyboard.press('Escape');
  await wait(300);
  await page.evaluate(() => window.__setKb(852));
  await wait(300);

  await page.setViewportSize({ width: 852, height: 393 });
  await page.evaluate(() => { window.__fakeVv.width = 852; window.__setKb(393); });
  await wait(400);
  await page.evaluate(() => {
    const r = document.querySelector('[data-bid="kb-target"]').getBoundingClientRect();
    window.scrollBy(0, r.bottom - 300);
  });
  await wait(200);
  await page.locator('[data-bid="kb-target"]').tap({ position: { x: 30, y: 13 } });
  await wait(500);
  await page.evaluate(() => window.__setKb(200));
  await wait(600);
  m = await measure('landscape-kb-200');
  console.log(JSON.stringify(m));
  check('landscape kb rise pushes caret', m.anchorBid === 'kb-target' && m.over !== null && m.over <= -12, m);
} else {
  let base = arg, server = null;
  if (!arg.startsWith('http')) ({ server, base } = await serveDist({ dist: path.resolve(arg) }));
  const TS = '2026-01-01T00:00:00.000Z';
  const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
  const doc = [];
  for (let i = 0; i < 24; i++) doc.push(para('kb-p' + i, '填充段落第' + i + '行文字内容占位占位占位'));
  doc.push(para('kb-target', '目标行点我编辑继续打字'));
  for (let i = 0; i < 24; i++) doc.push(para('kb-a' + i, '下方段落第' + i + '行大图原子占位文字'));
  doc.push(para('kb-last', '文末最后一行'));
  const zip = zipStore([
    { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: [{ id: 'kb-note', title: 'kb-note', pinned: false, createdAt: TS, updatedAt: TS, doc }], avatars: {} }) },
    { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
  ]);
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true, isMobile: true });
  await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
  const page = await ctx.newPage();
  page.setDefaultTimeout(20000);
  const wait = (ms) => page.waitForTimeout(ms);
  const measure = (label) => page.evaluate((label) => {
    const sel = getSelection();
    let caret = null;
    if (sel.rangeCount) {
      const r = sel.getRangeAt(0).getBoundingClientRect();
      caret = { top: Math.round(r.top), bottom: Math.round(r.bottom) };
    }
    const vv = window.visualViewport;
    return { label, scrollY: Math.round(scrollY), innerH: innerHeight,
      vvBottom: vv ? Math.round(vv.offsetTop + vv.height) : null, caret,
      over: caret && vv ? Math.round(caret.bottom - (vv.offsetTop + vv.height)) : null,
      anchorBid: sel.anchorNode?.parentElement?.closest?.('[data-bid]')?.dataset?.bid || null };
  }, label);
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
  await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content');
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import', { state: 'attached' });
  await page.setInputFiles('#file-import', { name: 'kb.zip', mimeType: 'application/zip', buffer: zip });
  await page.waitForSelector('.backup-modal');
  await page.$eval('.backup-modal .backup-btn.secondary', (e) => e.click());
  await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
  await page.goto(base + '?open=kb-note', { waitUntil: 'domcontentloaded' });
  await page.waitForSelector('[data-bid="kb-target"]');
  await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 20000 });
  await wait(400);
  await page.evaluate(() => {
    const r = document.querySelector('[data-bid="kb-target"]').getBoundingClientRect();
    window.scrollBy(0, r.bottom - 700);
  });
  await wait(300);
  await page.locator('[data-bid="kb-target"]').tap({ position: { x: 60, y: 13 } });
  await wait(600);
  let m = await measure('dist-tap');
  console.log(JSON.stringify(m));
  check('dist tap lands target', m.anchorBid === 'kb-target', m);
  await page.setViewportSize({ width: 393, height: 500 });
  await wait(800);
  m = await measure('dist-kb-shrink');
  console.log(JSON.stringify(m));
  check('dist kb shrink pushes caret', m.over !== null && m.over <= -12, m);
  await page.keyboard.type('续打续打续打');
  await wait(600);
  m = await measure('dist-typing');
  console.log(JSON.stringify(m));
  check('dist typing keeps caret visible', m.over !== null && m.over <= -12, m);
  if (server) server.close();
}

await browser.close();
const bad = results.filter((r) => !r.ok);
if (bad.length) { console.error('FAIL keyboard caret visibility: ' + bad.map((b) => b.name).join('; ')); process.exitCode = 1; }
else console.log('PASS keyboard caret visibility (' + results.length + ' checks)');
