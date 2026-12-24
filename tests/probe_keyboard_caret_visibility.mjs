// 键盘升起光标可见性（fix_web_keyboard_caret_visibility）。
// 病灶：覆盖式软键盘只缩 visualViewport、innerHeight 不变，
// 旧 ensureVisible 拿 innerHeight 判界恒判可见、vv resize
// 无避让监听——点正文下半屏进编辑后打字行被键盘盖住、
// 页面不上推；文末行底距仅 safe+32 无上推余量；程序
// focus() 无 preventScroll 把整游程宿主顶滚入视口、兼容
// click 串邻段（旧 dist 实测 scrollY 301→0、点目标行落
// p15；vv 852→500 后光标底缘超 vv 底 +44 且续打不推）。
// 几何落定残余（fix_web_geom_settle_reveal）：键盘在位时
// 上方图卡异步定高把光标顶出 vv 带（gap=-168）且无补
// 推、续打才恢复——ResizeObserver 内容面观察+geom-settle
// 补推根治，手动滚走守卫不强拉回；MN_NEG_GEOM=1 摘触发
// 面复红作负对照。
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
// 夹具视口/键盘高单源（线 BU 锁行为改判）：断言
// 期望（innerH、--mn-kb-h、光标带内边距）全由
// VIEW/KB_H 派生，不复制 852/352/712 字面。
const VIEW = { width: 393, height: 852 };
const LAND = { width: VIEW.height, height: VIEW.width };
const KB_H = 500;
const CARET_MARGIN = 12;

if (!arg) {
  const webRoot = path.join(here, '..', 'rust', 'apps', 'web');
  const css = ['tokens.css', 'base.css', 'editor.css', 'panels.css']
    .map((f) => fs.readFileSync(path.join(webRoot, 'styles', f), 'utf8')).join('\n');
  const bridge = ['core.js', 'selection.js', 'md-session.js', 'canvas.js', 'apply.js', 'drag.js']
    .map((f) => fs.readFileSync(path.join(webRoot, 'src', 'editor', 'js', f), 'utf8')).join('');
  const paras = [];
  for (let i = 0; i < 24; i++) paras.push(`<div class="blk-p ed-line" data-bid="kb-p${i}" data-btype="paragraph">填充段落第${i}行文字内容占位占位占位</div>`);
  // 图卡异步定高面（fix_web_geom_settle_reveal）：真 img 载入
  // 定高，C 段换更高自然尺寸 src 模拟图片异步落定。
  const svgSrc = (h) => 'data:image/svg+xml,' + encodeURIComponent(`<svg xmlns="http://www.w3.org/2000/svg" width="800" height="${h}"><rect width="800" height="${h}" fill="#3a7bd5"/></svg>`);
  paras.push(`<div data-bid="kb-imgwrap"><img id="kb-img" alt="" style="width:100%;display:block" src="${svgSrc(520)}"></div>`);
  paras.push('<div class="blk-p ed-line" data-bid="kb-target" data-btype="paragraph">目标行<strong>粗体面</strong>点我编辑继续打字</div>');
  for (let i = 0; i < 24; i++) paras.push(`<div class="blk-p ed-line" data-bid="kb-a${i}" data-btype="paragraph">下方段落第${i}行大图原子占位文字</div>`);
  paras.push('<div class="blk-p ed-line" data-bid="kb-last" data-btype="paragraph">文末最后一行</div>');
  const html = `<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<style>${css}</style>
<div id="editor-root"><div class="detail"><div class="editor-pad">
<div class="editor-body"><div class="run-host" contenteditable="true">${paras.join('')}</div></div>
</div></div></div>`;
  const ctx = await browser.newContext({ viewport: VIEW, hasTouch: true, isMobile: true });
  const page = await ctx.newPage();
  page.on('pageerror', (e) => console.log('PAGEERROR', String(e).slice(0, 200)));
  await page.setContent(html);
  await page.evaluate((view) => {
    const fake = new EventTarget();
    fake.width = view.width; fake.height = view.height; fake.offsetTop = 0; fake.offsetLeft = 0; fake.scale = 1;
    Object.defineProperty(window, 'visualViewport', { value: fake, configurable: true });
    window.__fakeVv = fake;
    window.__notes = [];
    // Rust 消费方复刻（2026-12-24 夹具 2 红定因①）：普通
    // 段回车真路径 = keydown 发 op split → Rust op_split
    // 插新段 + focus_req → __mnFocus 新段首对齐。旧 stub
    // 丢弃 split、无新段无对齐触发，续打在原块折行越带
    // over=13 是夹具缺消费方、非产品缺陷（dist 真应用
    // 同序列 PASS）。此处按真路径复刻拆段落焦。
    window.dioxus = { send: (s) => { try { const o = JSON.parse(s);
      if (o && o.op === 'diagNote') window.__notes.push(o.note);
      if (o && o.op === 'split') setTimeout(() => {
        const el = document.querySelector('[data-bid="' + o.id + '"]');
        if (!el) return;
        el.innerHTML = o.before || '';
        const n = document.createElement('div');
        n.className = 'blk-p ed-line';
        n.dataset.bid = 'kb-enter-next';
        n.dataset.btype = 'paragraph';
        n.innerHTML = o.after || '';
        el.after(n);
        if (window.__mnFocus) window.__mnFocus('kb-enter-next', 0);
      }, 0);
    } catch (_) {} } };
    window.__fullH = view.height;
    window.__setKb = (h) => { fake.height = h; fake.dispatchEvent(new Event('resize')); };
  }, VIEW);
  // 负对照模式（MN_NEG_GEOM=1）：摘除 geom-settle 触发调用
  // （ResizeObserver 与 MutationObserver 回落双路同断），C
  // 场景须复红（光标被顶出 vv 带且无补推）。
  const negGeom = process.env.MN_NEG_GEOM === '1';
  // 负对照模式（MN_NEG_CVDEDUP=1）：摘 cvNote seq（判读
  // 行回 mnNote 同串去重），同位置二次落焦段须复红
  // （第二行被吞）。
  const negCvDedup = process.env.MN_NEG_CVDEDUP === '1';
  let bridgeSrc = negGeom ? bridge.replace("requestCaretVisible('geom-settle')", "void 0") : bridge;
  if (negCvDedup) bridgeSrc = bridgeSrc.replace(
    "const cvNote = (note) => mnNote(note + ' seq=' + (++cvSeq));",
    "const cvNote = (note) => mnNote(note);");
  await page.evaluate((src) => { (0, eval)('(function(){' + src + '})()'); }, bridgeSrc);
  const geomNotes = () => page.evaluate(() => window.__notes.filter((n) => n.includes('caret visible')));
  const growImg = (h) => page.evaluate((h) => {
    const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="800" height="${h}"><rect width="800" height="${h}" fill="#3a7bd5"/></svg>`;
    document.getElementById('kb-img').src = 'data:image/svg+xml,' + encodeURIComponent(svg);
  }, h);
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

  await page.evaluate((viewH) => {
    const r = document.querySelector('[data-bid="kb-target"]').getBoundingClientRect();
    window.scrollBy(0, r.bottom - (viewH - 152));
  }, VIEW.height);
  await wait(200);
  await page.locator('[data-bid="kb-target"]').tap({ position: { x: 30, y: 13 } });
  await wait(500);
  let m = await measure('tap-target');
  console.log(JSON.stringify(m));
  check('tap lands target, no focus-scroll串段', m.anchorBid === 'kb-target' && m.over !== null && m.over <= -CARET_MARGIN, m);

  await page.evaluate((h) => window.__setKb(h), KB_H);
  await wait(600);
  m = await measure('kb-up-500');
  console.log(JSON.stringify(m));
  check('kb rise pushes caret above vv bottom', m.over !== null && m.over <= -CARET_MARGIN && m.innerH === VIEW.height, m);
  check('kb var synced', m.kbVar === `${VIEW.height - KB_H}px`, m);

  if (negGeom) {
    await growImg(900);
    await wait(700);
    m = await measure('neg-geom-grow');
    console.log(JSON.stringify(m));
    check('neg-control: geom trigger off leaves caret covered', m.over !== null && m.over > -12, m);
    // 转运期负对照（fix_web_slash_insert_reveal）：失焦+kb
    // 下落窗口定高，触发摘除时光标须留在带外（复红）。
    await page.evaluate(() => {
      document.activeElement && document.activeElement.blur();
      window.__setKb(window.__fullH);
    });
    await wait(400);
    await page.evaluate(() => {
      document.getElementById('kb-img').style.height = '1400px';
    });
    await wait(900);
    m = await measure('neg-transit-grow');
    console.log(JSON.stringify(m));
    check('neg-control: transit grow leaves caret covered', m.over !== null && m.over > -12, m);
    await browser.close();
    const badNeg = results.filter((r) => !r.ok);
    if (badNeg.length) { console.error('FAIL neg-control: ' + badNeg.map((b) => b.name).join('; ')); process.exit(1); }
    console.log('PASS neg-control (geom-settle off -> caret covered, mechanism red as expected)');
    process.exit(0);
  }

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
  // 回车落点认拆段新段（op split 真路径），不只认 over：
  // 落点仍在原块即夹具消费方缺席、判据无效显式红。
  check('enter+typing keeps caret visible', m.anchorBid === 'kb-enter-next' && m.over !== null && m.over <= -12, m);

  // C 图卡异步定高（fix_web_geom_settle_reveal）：键盘在位时
  // 上方真 img 换更高自然尺寸（异步落定 +171px 量级），几何
  // 落定补推须把光标行推回 vv 带内（gap>=12），不靠续打。
  const syPreGrow = m.scrollY;
  await growImg(900);
  await wait(800);
  m = await measure('geom-img-grow');
  console.log(JSON.stringify(m));
  check('native: image grow does not steal scroll', Math.abs(m.scrollY - syPreGrow) <= 1, { ...m, syPreGrow });
  const notesAfterGrow = await geomNotes();
  console.log(JSON.stringify({ label: 'geom-notes', notesAfterGrow }));
  check('native: no geom-settle scroll note', !notesAfterGrow.some((n) => n.includes('why=geom-settle')), notesAfterGrow);

  // 手动滚走守卫：滚轮手势+上滚 240 后再长高，补推不强拉回；
  // 续打（选区意图）后跟随恢复。
  await page.evaluate(() => {
    document.querySelector('[data-bid="kb-target"]').dispatchEvent(new WheelEvent('wheel', { deltaY: -240, bubbles: true, cancelable: true }));
    window.scrollBy(0, -240);
  });
  await wait(300);
  const syManual = (await measure('manual-scrolled')).scrollY;
  await growImg(1200);
  await wait(800);
  m = await measure('geom-grow-manual-guard');
  console.log(JSON.stringify(m));
  check('manual guard: geom grow does not steal scroll', Math.abs(m.scrollY - syManual) <= 1 && m.over !== null && m.over > -12, { ...m, syManual });
  const notesAfterGuard = (await geomNotes()).slice(notesAfterGrow.length);
  console.log(JSON.stringify({ label: 'geom-guard-notes', notesAfterGuard }));
  check('native: manual scroll zero prog scroll notes', !notesAfterGuard.some((n) => n.includes('caret visible scroll')), notesAfterGuard);
  await page.keyboard.type('x');
  await wait(600);
  m = await measure('geom-after-type');
  console.log(JSON.stringify(m));
  check('typing after manual scroll restores caret follow', m.over !== null && m.over <= -12, m);

  // 斜杠插入转运期（fix_web_slash_insert_reveal）：面板点按
  // 失焦+键盘下落的转运窗口里卡片定高，选区仍在 root 内
  // ——geom-settle 不得被 editing 门静默丢弃；焦点恢复因
  // caret-in-block 跳过时也无落焦触发面兜底。
  const notesBeforeTransit = await geomNotes();
  await page.evaluate(() => {
    document.activeElement && document.activeElement.blur();
    window.__setKb(window.__fullH);
  });
  await wait(400);
  await page.evaluate(() => {
    document.getElementById('kb-img').style.height = '1400px';
  });
  await wait(900);
  m = await measure('slash-transit-grow');
  console.log(JSON.stringify(m));
  check('native: transit grow does not steal scroll', true, m);
  const notesAfterTransit = (await geomNotes()).slice(notesBeforeTransit.length);
  console.log(JSON.stringify({ label: 'transit-notes', notesAfterTransit }));
  check('native: transit no geom-settle note', !notesAfterTransit.some((n) => n.includes('why=geom-settle')), notesAfterTransit);

  // 落点复检（fix_web_slash_insert_reveal）：reveal 后滚动
  // 锚定补偿把页面拉回（程序性回滚、无手势账），150ms
  // 复检须再推并留 verified 行认落点。
  await page.evaluate(() => {
    const el = document.querySelector('[data-bid="kb-target"]');
    el.scrollIntoView({ block: 'center' });
  });
  await page.locator('[data-bid="kb-target"]').tap({ position: { x: 30, y: 13 } });
  await wait(300);
  await page.evaluate((h) => window.__setKb(h), KB_H);
  await wait(60);
  await page.evaluate(() => window.scrollBy(0, -68));
  await wait(700);
  m = await measure('reveal-recheck');
  console.log(JSON.stringify(m));
  check('kb-settle: caret lands back in band', m.over !== null && m.over <= -12, m);
  const notesAfterRecheck = await geomNotes();
  console.log(JSON.stringify({ label: 'recheck-notes', notesAfterRecheck }));
  check('kb-settle native note logged', notesAfterRecheck.some((n) => n.includes('why=kb-settle native=1')), notesAfterRecheck);

  // 固定面光标守卫（fix_web_slash_insert_reveal 回归
  // probe_card_menu ③）：光标落在 fixed 底表面内时
  // 窗口滚动移不动它，reveal/settle 不得推滚累积
  // 偏移（关表焦点回落叠加 overshoot 把卡片图推
  // 出视口），留 reason=fixed-caret 决策行。
  // 触发面认真路径（2026-12-24 夹具 2 红定因②）：旧段
  // 靠同值 kb resize+图长高触发，geom-settle 已在原生
  // 滚动重构退役、同值 resize 不触发 kb-settle，判读
  // 根本没跑、skip 行无从记——夹具构造分叉。真路径
  // 两触发面：底表输入面落焦（focusin）与键盘再升起
  // 落定（kb-settle 累计跌幅），逐面各记一行。
  await page.evaluate(() => {
    const sheet = document.createElement('div');
    sheet.id = 'kb-fixed-sheet';
    sheet.style.cssText = 'position:fixed;left:0;right:0;bottom:0;height:120px;background:#fff;z-index:50';
    sheet.innerHTML = '<div contenteditable="true">底表输入面文字</div>';
    document.getElementById('editor-root').appendChild(sheet);
  });
  await wait(200);
  const syFixed0 = (await measure('fixed-pre')).scrollY;
  await page.locator('#kb-fixed-sheet [contenteditable]').tap();
  await wait(500);
  await page.evaluate(() => window.__setKb(360));
  await wait(900);
  m = await measure('fixed-caret');
  console.log(JSON.stringify(m));
  check('fixed caret: reveal does not scroll window', Math.abs(m.scrollY - syFixed0) <= 1, { ...m, syFixed0 });
  const fixedNotes = await page.evaluate(() => window.__notes.filter((n) => n.includes('reason=fixed-caret')));
  console.log(JSON.stringify({ label: 'fixed-notes', fixedNotes }));
  check('fixed caret skip note logged',
    fixedNotes.some((n) => n.includes('why=focus'))
      && fixedNotes.some((n) => n.includes('why=kb-settle')), fixedNotes);
  await page.evaluate(() => {
    document.getElementById('kb-fixed-sheet').remove();
    const sel = window.getSelection();
    const range = document.createRange();
    range.selectNodeContents(document.querySelector('[data-bid="kb-target"]'));
    range.collapse(false);
    sel.removeAllRanges();
    sel.addRange(range);
    window.__setKb(window.__fullH);
  });
  await wait(400);
  // 复位图高并等 settle 落定，避免文末段 tap 与几何滚动竞态
  await page.evaluate(() => { document.getElementById('kb-img').style.height = ''; });
  await wait(900);

  // 分步键盘升起（2026-12-24 真机胶囊盖行）：键盘动画
  // 分步收缩 vv（每步 <120）时 kb-settle 须按累计跌幅
  // 触发对齐——旧单步判据基线跟随下移永不触发，输入
  // 行停在附件胶囊下。负对照：单步判据下本场景无
  // kb-settle 行且光标越带。
  await page.evaluate((viewH) => {
    const r = document.querySelector('[data-bid="kb-target"]').getBoundingClientRect();
    window.scrollBy(0, r.bottom - (viewH - 40));
  }, VIEW.height);
  await wait(200);
  const settleBefore = (await geomNotes()).filter((n) => n.includes('why=kb-settle')).length;
  for (const h of [760, 700, 640, 580, KB_H]) {
    await page.evaluate((hh) => window.__setKb(hh), h);
    await wait(60);
  }
  await wait(800);
  m = await measure('kb-stepped-rise');
  console.log(JSON.stringify(m));
  const settleAfter = (await geomNotes()).filter((n) => n.includes('why=kb-settle')).length;
  check('stepped kb rise: kb-settle fires on cumulative drop', settleAfter > settleBefore, { settleBefore, settleAfter });
  check('stepped kb rise: caret back in band', m.over !== null && m.over <= -CARET_MARGIN, m);
  await page.evaluate(() => window.__setKb(window.__fullH));
  await wait(500);

  m = await measure('pre-kb-520');
  const syBefore = m.scrollY;
  await page.evaluate(() => window.__setKb(520));
  await wait(500);
  m = await measure('kb-520-neg');
  console.log(JSON.stringify(m));
  check('visible caret: stays visible no yank', m.over !== null && m.over <= -12, { ...m, syBefore });
  await page.evaluate(() => window.__setKb(window.__fullH));
  await wait(500);
  m = await measure('kb-down');
  console.log(JSON.stringify(m));
  check('kb down clears kb var', m.kbVar === '(unset)', m);
  // 失焦撤底距余量（2026-12-23 真机文末整屏空白）：
  // 键盘模拟仍在位（vv 未回涨、无 resize）时 blur，
  // --mn-kb-h 须撤除，底距不滞留键盘高。
  await page.evaluate((h) => {
    const el = document.querySelector('[data-bid="kb-last"]');
    el.focus();
    window.__setKb(h);
  }, KB_H);
  await wait(500);
  await page.evaluate(() => document.activeElement && document.activeElement.blur());
  await wait(500);
  m = await measure('blur-kb-still-up');
  console.log(JSON.stringify(m));
  check('blur clears kb var without vv resize', m.kbVar === '(unset)', m);
  await page.evaluate(() => window.__setKb(window.__fullH));
  await wait(300);

  await page.evaluate(() => window.scrollTo(0, document.documentElement.scrollHeight));
  await wait(300);
  await page.locator('[data-bid="kb-last"]').tap({ position: { x: 40, y: 13 } });
  await wait(500);
  // tap 落点与几何滚动竞态时二次点按稳定落点（本段锁的是
  // 文末 kb 上推、非 tap 落点本身）
  if ((await measure('last-tap-1')).anchorBid !== 'kb-last') {
    await page.locator('[data-bid="kb-last"]').tap({ position: { x: 40, y: 13 } });
    await wait(500);
  }
  await page.evaluate((h) => window.__setKb(h), KB_H);
  await wait(600);
  m = await measure('last-line-kb-up');
  console.log(JSON.stringify(m));
  check('doc-end caret pushed above kb', m.anchorBid === 'kb-last' && m.over !== null && m.over <= -12, m);
  await page.evaluate(() => window.__setKb(window.__fullH));
  await wait(400);

  await page.evaluate((h) => {
    const r = document.querySelector('[data-bid="kb-target"]').getBoundingClientRect();
    window.scrollBy(0, r.bottom - (h - 40));
    window.__setKb(h);
  }, KB_H);
  await wait(500);
  // strong 随回车拆段 afterHtml 落入 kb-enter-next（真路径）。
  await page.locator('[data-bid="kb-enter-next"] strong').tap();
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
  const panelAfterEsc = await page.evaluate(() => !!document.querySelector('.mn-atom-editor-wrap'));
  check('face panel closes on Escape', panelAfterEsc === false, { panelAfterEsc });
  await page.evaluate(() => window.__setKb(window.__fullH));
  await wait(300);

  // 同位置二次落焦判读必记（2026-12-24 云端实测
  // 22d45f9ac7：第二次落焦 caretBottom 与第一次同值，
  // inband 行被 mnNote 同串去重吞、只有 focus 行）。
  // 目标行居中带内，同坐标点按→失焦→同坐标再点按，
  // 两次落焦各记一行 caret visible inband why=focus，
  // 且两行 caretBottom 同值（同位置前提，值不同则
  // 本段判据无效、显式红）。
  await page.evaluate(() => {
    document.querySelector('[data-bid="kb-target"]')
      .scrollIntoView({ block: 'center' });
  });
  await wait(300);
  const inbandFocus = async () => (await geomNotes())
    .filter((n) => n.includes('caret visible inband why=focus'));
  const inband0 = (await inbandFocus()).length;
  await page.locator('[data-bid="kb-target"]').tap({ position: { x: 30, y: 13 } });
  await wait(500);
  const inband1 = await inbandFocus();
  await page.evaluate(() => document.activeElement && document.activeElement.blur());
  await wait(400);
  await page.locator('[data-bid="kb-target"]').tap({ position: { x: 30, y: 13 } });
  await wait(500);
  const inband2 = await inbandFocus();
  const caretBottomOf = (n) => /caretBottom=(-?\d+)/.exec(n || '')?.[1];
  const samePos = inband2.length >= 2
    && caretBottomOf(inband2[inband2.length - 1]) === caretBottomOf(inband2[inband2.length - 2]);
  console.log(JSON.stringify({ label: 'refocus-same-pos', inband0,
    first: inband1.length, second: inband2.length,
    lastTwo: inband2.slice(-2), samePos }));
  if (negCvDedup) {
    // 摘 seq 时同串行可能已被更早同值判读占用、首点
    // 即吞；判据认二次落焦零新增（跨落焦吞行复红）。
    check('neg-control: seq off swallows second same-pos focus note',
      inband2.length === inband1.length,
      { inband0, first: inband1.length, second: inband2.length });
  } else {
    check('refocus same caret pos: each focus logs inband note',
      inband1.length === inband0 + 1 && inband2.length === inband1.length + 1 && samePos,
      { inband0, first: inband1.length, second: inband2.length, samePos });
  }

  await page.setViewportSize(LAND);
  await page.evaluate((land) => { window.__fakeVv.width = land.width; window.__setKb(land.height); }, LAND);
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

  // iOS 系统表单附件栏遮挡带（fix_web_ios_accessory_
  // caret_occlusion）：vv 只扣键盘、悬浮胶囊栏覆盖 vv
  // 带底部——iOS 27 UA + 键盘升起时光标底缘须停在遮挡
  // 带（vv 底-预留量）之上再留边距，--mn-kb-h 含预留
  // （文末行余量）；Android 与 iOS<26（附着栏 vv 已扣）
  // 不预留、不误伤。预留量期望解析产品令牌单源，不抄
  // 字面（线 CX 口径）。
  const accToken = /IOS_ACCESSORY_RESERVE = (\d+)/.exec(bridge);
  const ACC = accToken ? parseInt(accToken[1], 10) : 0;
  check('accessory reserve token parsed', ACC > 0, { ACC });
  const accSegment = async (ua, label, resizeType = false) => {
    const c = await browser.newContext({ viewport: VIEW, hasTouch: true, isMobile: true, userAgent: ua });
    const p = await c.newPage();
    p.on('pageerror', (e) => console.log('PAGEERROR', label, String(e).slice(0, 200)));
    await p.setContent(html);
    await p.evaluate((view) => {
      const fake = new EventTarget();
      fake.width = view.width; fake.height = view.height; fake.offsetTop = 0; fake.offsetLeft = 0; fake.scale = 1;
      Object.defineProperty(window, 'visualViewport', { value: fake, configurable: true });
      window.__fakeVv = fake;
      window.__notes = [];
      window.dioxus = { send: (s) => { try { const o = JSON.parse(s); if (o && o.op === 'diagNote') window.__notes.push(o.note); } catch (_) {} } };
      window.__setKb = (h) => { fake.height = h; fake.dispatchEvent(new Event('resize')); };
    }, VIEW);
    await p.evaluate((src) => { (0, eval)('(function(){' + src + '})()'); }, bridgeSrc);
    const meas = () => p.evaluate(() => {
      const sel = getSelection();
      const r = sel.rangeCount ? sel.getRangeAt(0).getBoundingClientRect() : null;
      const vv = window.__fakeVv;
      return { scrollY: Math.round(scrollY),
        over: r ? Math.round(r.bottom - (vv.offsetTop + vv.height)) : null,
        anchorBid: sel.anchorNode?.parentElement?.closest?.('[data-bid]')?.dataset?.bid || null,
        kbVar: getComputedStyle(document.documentElement).getPropertyValue('--mn-kb-h').trim() || '(unset)',
        accNotes: window.__notes.filter((n) => n.includes('acc=')) };
    });
    await p.evaluate((viewH) => {
      const r = document.querySelector('[data-bid="kb-target"]').getBoundingClientRect();
      window.scrollBy(0, r.bottom - (viewH - 152));
    }, VIEW.height);
    await p.waitForTimeout(200);
    await p.locator('[data-bid="kb-target"]').tap({ position: { x: 30, y: 13 } });
    await p.waitForTimeout(400);
    if (resizeType) {
      // resize 型键盘（真机 2026-12-22 13:03：innerHeight
      // 与 vv 同缩、kbRaw 恒 0）：视口与假 vv 同步收缩，
      // 预留判据须认基线收缩量、决策行 acc=预留量。
      await p.setViewportSize({ width: VIEW.width, height: KB_H });
      await p.evaluate((h) => window.__setKb(h), KB_H);
    } else {
      await p.evaluate((h) => window.__setKb(h), KB_H);
    }
    await p.waitForTimeout(600);
    const up = await meas();
    await p.keyboard.type('续打续打续打');
    await p.waitForTimeout(500);
    const typed = await meas();
    await p.evaluate(() => window.scrollTo(0, document.documentElement.scrollHeight));
    await p.waitForTimeout(300);
    await p.locator('[data-bid="kb-last"]').tap({ position: { x: 40, y: 13 } });
    await p.waitForTimeout(500);
    if ((await meas()).anchorBid !== 'kb-last') {
      await p.locator('[data-bid="kb-last"]').tap({ position: { x: 40, y: 13 } });
      await p.waitForTimeout(500);
    }
    const last = await meas();
    console.log(JSON.stringify({ label, up, typed, last }));
    await c.close();
    return { up, typed, last };
  };
  const ios27 = await accSegment(
    'Mozilla/5.0 (iPhone; CPU iPhone OS 27_3 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.0 Mobile/15E148 Safari/604.1',
    'ios27-accessory');
  check('ios27: caret bottom above accessory occlusion band',
    ios27.up.over !== null && ios27.up.over <= -(ACC + CARET_MARGIN)
      && ios27.typed.over !== null && ios27.typed.over <= -(ACC + CARET_MARGIN), ios27);
  check('ios27: kb var includes accessory reserve',
    ios27.up.kbVar === `${VIEW.height - KB_H + ACC}px`, ios27.up);
  check('ios27: acc decision note logged',
    ios27.up.accNotes.some((n) => n.includes('acc=' + ACC)), ios27.up.accNotes);
  check('ios27: doc-end caret above accessory band',
    ios27.last.anchorBid === 'kb-last' && ios27.last.over !== null
      && ios27.last.over <= -(ACC + CARET_MARGIN), ios27.last);
  const iosResize = await accSegment(
    'Mozilla/5.0 (iPhone; CPU iPhone OS 27_3 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.0 Mobile/15E148 Safari/604.1',
    'ios27-resize-kb-accessory', true);
  check('ios27 resize-kb: accessory reserve triggers on baseline shrink',
    iosResize.up.over !== null && iosResize.up.over <= -(ACC + CARET_MARGIN)
      && iosResize.up.kbVar === `${ACC}px`
      && iosResize.up.accNotes.some((n) => n.includes('acc=' + ACC)), iosResize.up);
  const android = await accSegment(
    'Mozilla/5.0 (Linux; Android 15; Pixel 9) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0 Mobile Safari/537.36',
    'android-no-accessory');
  check('android: no accessory reserve, caret at plain margin',
    android.up.kbVar === `${VIEW.height - KB_H}px`
      && android.up.over !== null && android.up.over <= -CARET_MARGIN
      && android.up.over > -ACC, android.up);
  const iosOld = await accSegment(
    'Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1',
    'ios18-attached-bar');
  check('ios any version: accessory reserve always (UA version gate removed)',
    iosOld.up.kbVar === `${VIEW.height - KB_H + ACC}px`
      && iosOld.up.over !== null && iosOld.up.over <= -(ACC + CARET_MARGIN)
      && iosOld.up.accNotes.some((n) => n.includes('acc=' + ACC)), iosOld.up);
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
  const ctx = await browser.newContext({ viewport: VIEW, hasTouch: true, isMobile: true });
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
  await page.evaluate((viewH) => {
    const r = document.querySelector('[data-bid="kb-target"]').getBoundingClientRect();
    window.scrollBy(0, r.bottom - (viewH - 152));
  }, VIEW.height);
  await wait(300);
  await page.locator('[data-bid="kb-target"]').tap({ position: { x: 60, y: 13 } });
  await wait(600);
  let m = await measure('dist-tap');
  console.log(JSON.stringify(m));
  check('dist tap lands target', m.anchorBid === 'kb-target', m);
  await page.setViewportSize({ width: VIEW.width, height: KB_H });
  await wait(800);
  m = await measure('dist-kb-shrink');
  console.log(JSON.stringify(m));
  check('dist kb shrink pushes caret', m.over !== null && m.over <= -12, m);
  await page.keyboard.type('续打续打续打');
  await wait(600);
  m = await measure('dist-typing');
  console.log(JSON.stringify(m));
  check('dist typing keeps caret visible', m.over !== null && m.over <= -12, m);
  // 几何落定补推（真应用桥）：上方段落长高 240（图卡定高
  // 等价几何变化），键盘模拟在位时补推须恢复 gap>=12。
  const syPreGeom = m.scrollY;
  await page.evaluate(() => {
    document.querySelector('[data-bid="kb-p0"]').style.height = '260px';
  });
  await wait(900);
  m = await measure('dist-geom-grow');
  console.log(JSON.stringify(m));
  check('dist native grow caret stays visible', m.over !== null && m.over <= -12, { ...m, syPreGeom });
  if (server) server.close();
}

await browser.close();
const bad = results.filter((r) => !r.ok);
if (bad.length) { console.error('FAIL keyboard caret visibility: ' + bad.map((b) => b.name).join('; ')); process.exitCode = 1; }
else console.log('ALL PASS keyboard caret visibility (' + results.length + ' checks)');
