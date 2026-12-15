// 标题胶囊副标题溢出 + 玻璃面单层定界（fix_web_title_capsule_meta_overflow /
// fix_web_glass_edge_single_layer，用户 2026-12-15 指图）。
// 病灶一：meta（时间·字数）是定宽输入，但控制器触发集漏 meta 文本变更——
// 短标题 co-note 下 meta 变宽（上午 3:15 · 11字）胶囊不跟随，副标题右缘
// 被 overflow 硬裁。根治：observer 兼听 meta 子树变更即 sync_width
// （ph=meta），CSS meta overflow/ellipsis 作可用宽钳制守卫。
// 病灶二：玻璃面 border 0.5px（control .20）叠 --glass-shadow 内描边
// 0.5px（content .16）双定界，DSF3 合成约 3 设备像素暗带（标题胶囊/
// 返回/更多钮与折叠钮线 W 同病）。根治：内描边令牌整删，定界单层
// border，shadow 只留高光/底缘暗线/外影，全玻璃面与标签/展开钮同栈。
// 夹具模式：真 CSS 装进 WebKit 量 computed。真序列模式（argv[2]=baseURL，
// verify_live 统一调用）：Chromium+上海时区+en-US（强制上午两位数时）
// 新建→无标题→改 co-note→Enter→正文输入字数变化→长标题，逐拍断言
// meta 不省略（scrollW<=clientW+1）且胶囊宽>=meta 全文宽+内距。
// 一修 settled 夹具 PASS 而云端真路径仍省略（构造路径假绿），二修锁此。
import { webkit, chromium } from 'playwright-core';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const webRoot = path.join(here, '..', 'rust', 'apps', 'web');
const css = ['tokens.css', 'base.css', 'editor.css', 'panels.css']
  .map((f) => fs.readFileSync(path.join(webRoot, 'styles', f), 'utf8')).join('\n');
const results = [];
const check = (name, ok, detail) => {
  results.push({ name, ok });
  console.log((ok ? 'PASS ' : 'FAIL ') + name + ' ' + JSON.stringify(detail));
};
const browser = await webkit.launch();
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, deviceScaleFactor: 3 });
const page = await ctx.newPage();
const surfaces = [
  'list-item', 'img-card', 'action-btn', 'glass-search-panel', 'glass-search-trigger',
  'editor-fab', 'editor-avatar-button', 'editor-title-capsule', 'export-back',
  'seg-btn', 'recycle-head-capsule', 'recycle-action-btn', 'diag-export-btn',
  'multi-bar', 'multi-sheet', 'card-menu-panel', 'expand-btn', 'glass-tag', 'backup-btn',
];
const html = `<!doctype html><meta charset="utf-8"><style>${css}
body{background:#DAE3F0} .probe{width:120px;height:44px;margin:8px}
.editor-title-capsule{width:92px}</style>
${surfaces.map((c) => `<div class="probe ${c}" data-sel="${c}">x</div>`).join('')}
<div class="editor-title-capsule" id="cap2" style="width:92px">
  <input id="editor-title-text" class="editor-title-input" value="co-note">
  <div class="editor-title-meta" id="meta">上午 3:15 · 11字</div>
</div>`;
await page.setContent(html);
await page.waitForTimeout(300);
const m = await page.evaluate((sels) => {
  const out = {};
  for (const s of sels) {
    const e = document.querySelector(`[data-sel="${s}"]`);
    const cs = getComputedStyle(e);
    out[s] = { borderW: cs.borderTopWidth, borderC: cs.borderTopColor, shadow: cs.boxShadow };
  }
  const meta = document.getElementById('meta');
  const cs = getComputedStyle(meta);
  const rg = document.createRange(); rg.selectNodeContents(meta);
  out.__meta = {
    text: meta.textContent, overflow: cs.overflow, textOverflow: cs.textOverflow,
    whiteSpace: cs.whiteSpace, clientW: meta.clientWidth, scrollW: meta.scrollWidth,
    rangeW: +rg.getBoundingClientRect().width.toFixed(1),
  };
  return out;
}, surfaces);
// 单层定界：shadow 内不得再有 inset 0 0 0 <spread> 内描边环
for (const s of surfaces) {
  const sh = m[s].shadow;
  const ring = /inset/.test(sh) && /0px 0px 0px 0\.5px inset|inset 0px 0px 0px/.test(sh.replace(/\s+/g, ' '));
  check(`glass single-layer ${s}`, !ring, m[s]);
}
check('meta ellipsis guard', m.__meta.overflow === 'hidden' && m.__meta.textOverflow === 'ellipsis'
  && m.__meta.whiteSpace === 'nowrap', m.__meta);
check('meta text wider than short-title content box (repro premise)',
  m.__meta.rangeW > m.__meta.clientW, m.__meta);
await browser.close();

// —— 真序列（baseURL 给定时）——
const base = process.argv[2];
if (base && base.startsWith('http')) {
  const b2 = await chromium.launch();
  const ctx2 = await b2.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true, timezoneId: 'Asia/Shanghai', locale: 'en-US' });
  await ctx2.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
  const pg = await ctx2.newPage(); pg.setDefaultTimeout(20000);
  const wait = (ms) => pg.waitForTimeout(ms);
  const measure = (label) => pg.evaluate((label) => {
    const cap = document.querySelector('.editor-title-capsule');
    const meta = document.querySelector('.editor-title-meta');
    const input = document.getElementById('editor-title-text');
    if (!cap || !meta) return { label, missing: true };
    const rg = document.createRange(); rg.selectNodeContents(meta);
    const cs = getComputedStyle(cap);
    const pad = parseFloat(cs.paddingLeft) + parseFloat(cs.paddingRight);
    return { label, title: input?.value, meta: meta.textContent,
      capW: +cap.getBoundingClientRect().width.toFixed(1),
      metaClientW: meta.clientWidth, metaScrollW: meta.scrollWidth,
      rangeW: +rg.getBoundingClientRect().width.toFixed(1), pad,
      ellipsized: meta.scrollWidth > meta.clientWidth + 1 };
  }, label);
  const step = async (label) => {
    await wait(700);
    const m = await measure(label);
    check(`seq ${label} meta不省略`, !m.missing && !m.ellipsized
      && m.capW + 1 >= m.rangeW + m.pad, m);
  };
  await pg.goto(base, { waitUntil: 'load', timeout: 60000 });
  await pg.waitForSelector('.list-item, .img-card', { timeout: 60000 }); await wait(2500);
  await pg.getByText('新建笔记').first().click(); await wait(1200);
  await step('new-untitled');
  await pg.locator('#editor-title-text').click(); await wait(400);
  await pg.keyboard.press('Control+a'); await pg.keyboard.type('co-note'); await wait(400);
  await step('title-typed');
  await pg.keyboard.press('Enter');
  await step('title-blur');
  const eb = await pg.locator('.editor-body').boundingBox();
  await pg.mouse.click(eb.x + 60, eb.y + 30); await wait(500);
  await pg.keyboard.type('正文内容一二三四五六七八九十'); await wait(600);
  await step('body-words');
  await pg.keyboard.press('Enter');
  await step('body-enter');
  await pg.locator('#editor-title-text').click(); await wait(400);
  await pg.keyboard.press('Control+a'); await pg.keyboard.type('TEST-131-cloud'); await wait(400);
  await pg.keyboard.press('Enter');
  await step('long-title');
  await b2.close();
}

const fail = results.filter((r) => !r.ok).length;
console.log(fail === 0 ? 'ALL PASS' : `FAIL ${fail}/${results.length}`);
process.exit(fail === 0 ? 0 : 1);
