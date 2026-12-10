// 标题上下留白探针（2026-12-10 用户真机判读：三档
// 标题渲染后与上下行留行过大、以表格 parity 图节奏
// 为基准）。以现行 styles 三表渲染真型/MD 多块/编辑
// 三态夹具，断言标题净顶距 ≤18/15/13、净底距 ≤9、
// 编辑↔渲染同级净距差 ≤2（零跳变），负对照旧
// 1.1em 档（净顶 28.6/23.1/19.8）不得复现。
// 自服务：node probe_heading_gap.mjs，截图 $SHOT_DIR。
import { readFileSync, mkdirSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { makeChecker } from './lib/harness.mjs';
import { launchBrowser } from './lib/launch.mjs';

const root = path.join(path.dirname(fileURLToPath(import.meta.url)), '..');
const css = ['tokens.css', 'base.css', 'editor.css']
  .map((f) => readFileSync(path.join(root, 'rust/apps/web/styles', f), 'utf8')).join('\n');
const SHOT = process.env.SHOT_DIR || '/tmp/heading-gap-shots';
mkdirSync(SHOT, { recursive: true });
const chk = makeChecker();
const seq = (id, inner) =>
  `<div class="editor-body" id="${id}" style="width:361px">${inner}</div>`;
const body = `
${seq('true', `<div class="run-host">
 <div class="blk-p ed-line">上行正文</div><div class="blk-h1 ed-line">一级标题</div><div class="blk-p ed-line">下行正文</div>
 <div class="blk-h2 ed-line">二级标题</div><div class="blk-p ed-line">下行正文</div>
 <div class="blk-h3 ed-line">三级标题</div><div class="blk-p ed-line">下行正文</div></div>`)}
${seq('mdmulti', `<div class="md-hit"><div class="md-preview block markdown-render">
 <p>上行正文</p><h1>一级标题</h1><p>下行正文</p><h2>二级标题</h2><p>下行正文</p><h3>三级标题</h3><p>下行正文</p>
 </div></div>`)}
${seq('edit', `
 <div class="blk-p ed-line">上行正文</div>
 <div class="blk-p ed-line md-src md-edit-heading md-edit-h1">一级标题</div>
 <div class="blk-p ed-line">下行正文</div>
 <div class="blk-p ed-line md-src md-edit-heading md-edit-h2">二级标题</div>
 <div class="blk-p ed-line">下行正文</div>
 <div class="blk-p ed-line md-src md-edit-heading md-edit-h3">三级标题</div>
 <div class="blk-p ed-line">下行正文</div>`)}`;

const browser = await launchBrowser();
const page = await browser.newPage({ viewport: { width: 425, height: 1200 } });
await page.setContent(`<!doctype html><html><head><meta charset="utf-8"><style>${css} body{margin:0;padding:16px;background:var(--primary-bg)}</style></head><body>${body}</body></html>`);
const out = await page.evaluate(() => {
  const res = {};
  for (const id of ['true', 'mdmulti', 'edit']) {
    const host = document.getElementById(id);
    const els = [...host.querySelectorAll(
      ':scope .blk-p,:scope .blk-h1,:scope .blk-h2,:scope .blk-h3,:scope h1,:scope h2,:scope h3,:scope .md-preview p')];
    res[id] = els.map((e) => {
      const r = e.getBoundingClientRect();
      return { text: e.textContent.trim(), top: r.top, bottom: r.bottom };
    });
    for (let i = 1; i < res[id].length; i++) {
      res[id][i].gapAbove = +(res[id][i].top - res[id][i - 1].bottom).toFixed(1);
    }
  }
  return res;
});
await page.screenshot({ path: `${SHOT}/heading-gap-web.png`, fullPage: true });
await browser.close();

const topCap = [18, 15, 13];
for (const face of ['true', 'mdmulti', 'edit']) {
  const rows = out[face];
  [1, 3, 5].forEach((idx, k) => {
    chk.ok(`top-${face}-${k}`, rows[idx].gapAbove <= topCap[k] && rows[idx].gapAbove >= 8,
      `${face} H${k + 1} 净顶距 ${rows[idx].gapAbove} ∈ [8,${topCap[k]}]`);
    chk.ok(`bottom-${face}-${k}`, rows[idx + 1].gapAbove <= 9 && rows[idx + 1].gapAbove >= 4,
      `${face} H${k + 1} 净底距 ${rows[idx + 1].gapAbove} ∈ [4,9]`);
  });
}
[1, 3, 5].forEach((idx, k) => {
  chk.ok(`parity-true-${k}`, Math.abs(out.true[idx].gapAbove - out.edit[idx].gapAbove) <= 2,
    `H${k + 1} 真型↔编辑顶距差 ≤2（${out.true[idx].gapAbove} vs ${out.edit[idx].gapAbove}）`);
  chk.ok(`parity-md-${k}`, Math.abs(out.mdmulti[idx].gapAbove - out.edit[idx].gapAbove) <= 2,
    `H${k + 1} MD↔编辑顶距差 ≤2（${out.mdmulti[idx].gapAbove} vs ${out.edit[idx].gapAbove}）`);
});
console.log(JSON.stringify(out));
chk.finish('probe_heading_gap');
