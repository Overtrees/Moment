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
// 夹具模式：真 CSS 装进 WebKit 量 computed；控制器 meta 重定宽为
// Rust 侧逻辑，由 verify §117 静态锁 + 合流部署后生产 e2e 真序列验。
import { webkit } from 'playwright-core';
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
const fail = results.filter((r) => !r.ok).length;
console.log(fail === 0 ? 'ALL PASS' : `FAIL ${fail}/${results.length}`);
process.exit(fail === 0 ? 0 : 1);
