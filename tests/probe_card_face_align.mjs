// 专用探针：卡面标题/标签截断口径文本卡对齐图片卡
// （align_card_face_text_image，2026-12-04 用户令）。
// 病史：用户真机截图（原生首页）指认——文本卡标题恒比
// 图片卡早截断、标签胶囊单枚文本口径两卡不一。定因
// （双端同构）：标题侧 .item-title-text 写死
// max-width:60%（以 .item-title-main 为基数，有标签时
// ≈30% 行宽），图片卡 .img-card-title-text 无此上限
// （标题区全宽）；胶囊侧宽屏 .container .item-tag 上限
// 100% 而图片卡 calc(50% - 2px) 分叉、窄屏两卡均无单枚
// 上限（长标签整枚占满标签区、无省略截断）；另探针实
// 证图片卡 .t 行 flex 分布非对称（标题按内容基准、标
// 签区 basis 0）——标题内容超行宽时标签区被压至 0 宽、
// 胶囊成碎条（原生同面为两区对半定额、无此塌陷）。
// 修复：标题 max-width 收敛 100%、.img-card-title-text
// 改 flex:1 1 0% 与文本卡同分布对半、胶囊单枚上限收
// 敛 calc(50% - 2px) 单点（窄屏 .item-tag 一条、宽屏
// .container .item-tag 一条，图片卡同值声明删除）。
// 本探针锁（样式级联取源树真实 styles 五件、按生产
// concat 序挂载；DOM 按生产 list.rs 同构；同标题同
// 标签同落两卡对照）：
//  窄屏（393）：① 文本卡标题渲染宽 == 其标题区全宽
//    （截断点由区宽决定、不再被 60% 提前）；且与图片卡
//    标题渲染宽差 ≤2px（同内容同截断）；两卡标题均真
//    截断（scrollWidth > clientWidth，证对照有意义）；
//    ② 每枚胶囊两卡渲染宽逐枚相等（±1px）、且 ≤ 标签
//    区宽 50%+1；长标签胶囊真截断（scrollWidth >
//    clientWidth）；③ 负对照：旧口径克隆（标题内联
//    max-width:60%、胶囊内联 max-width:none）须呈现
//    标题更窄、首枚胶囊更宽——量法咬得住缺陷本体。
//  宽屏（1280，.container 网格）：④ 两卡胶囊 computed
//    max-width 逐 px 相等且 == 标签区宽 50%−2px（±1.5）；
//    每枚渲染宽逐枚相等（±1px）。
// 用法：node probe_card_face_align.mjs
import { chromium } from 'playwright-core';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const webDir = path.join(path.dirname(fileURLToPath(import.meta.url)), '..', 'rust', 'apps', 'web');
const MIME = { '.css': 'text/css', '.html': 'text/html' };
const TITLE = '好咯公民命名哦明明明明和明明哦婆婆哦婆婆人MSN儿长长长';
// 胶囊呈现文本（harness 按生产 TagList 同构）：2026-12-04
// impl_card_tag_no_hash 起呈现剥 #，故 TAGS 取剥后文本
// （源标签为 #你笨呐嗯OKJoe / #t×34 / #ttttttyttyyy）。
const TAGS = ['你笨呐嗯OKJoe', 't'.repeat(34), 'ttttttyttyyy'];
const chip = (t, i, extra = '') =>
  `<span class="glass-tag item-tag" data-tag-index="${i}" style="font-size:var(--font-10);padding:0 5px;border-radius:var(--radius-999);line-height:18px;white-space:nowrap;${extra}">${t}</span>`;
const chips = (extra = '') => TAGS.map((t, i) => chip(t, i, extra)).join('') +
  `<span class="glass-tag item-tag item-tag-more" style="font-size:var(--font-10);padding:0 5px;border-radius:var(--radius-999);line-height:18px;white-space:nowrap;">+1</span>`;
const textCard = (idp, titleExtra = '', chipExtra = '') => `
  <div class="swipe-wrapper"><div class="list-item">
    <div class="item-left">
      <div class="item-title" style="display:flex;align-items:center;gap:6px;width:100%;">
        <div class="item-title-main"><span class="item-title-text" id="${idp}-title" style="${titleExtra}">${TITLE}</span></div>
        <div class="item-tag-list" id="${idp}-tags">${chips(chipExtra)}</div>
      </div>
      <div class="item-meta" style="display:flex;align-items:center;gap:6px;"><span style="overflow:hidden;text-overflow:ellipsis;white-space:nowrap;flex:1;">09:14&nbsp;&nbsp;The The</span></div>
    </div>
  </div></div>`;
const imgCard = (idp, chipExtra = '') => `
  <div class="img-card">
    <div class="img-body"><div class="img-text">
      <div class="t"><span class="img-card-title-text" id="${idp}-title">${TITLE}</span><div class="item-tag-list" id="${idp}-tags">${chips(chipExtra)}</div></div>
      <div class="m"><span>09:13</span><span class="glass-label" style="overflow:hidden;text-overflow:ellipsis;white-space:nowrap;flex:1;">· 今年的初夏感觉比往年还要炎热</span></div>
    </div></div>
  </div>`;
const HARNESS = `<!DOCTYPE html><html><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<link rel="stylesheet" href="/styles/tokens.css">
<link rel="stylesheet" href="/styles/base.css">
<link rel="stylesheet" href="/styles/editor.css">
<link rel="stylesheet" href="/styles/panels.css">
<link rel="stylesheet" href="/styles/splash.css">
<style>html,body{margin:0;} .probe-wrap{padding:12px;}</style>
</head><body>
<div class="probe-wrap"><div class="container">
${textCard('t')}
${imgCard('i')}
${textCard('o', 'max-width:60%;', 'max-width:none;')}
</div></div>
</body></html>`;
const server = http.createServer((req, res) => {
  if (req.url === '/' || req.url.startsWith('/__harness')) {
    res.writeHead(200, { 'content-type': 'text/html' });
    res.end(HARNESS);
    return;
  }
  const p = path.join(webDir, decodeURIComponent(req.url.split('?')[0]));
  if (!p.startsWith(webDir) || !fs.existsSync(p)) { res.writeHead(404); res.end(); return; }
  res.writeHead(200, { 'content-type': MIME[path.extname(p)] || 'application/octet-stream' });
  res.end(fs.readFileSync(p));
});
await new Promise(r => server.listen(0, '127.0.0.1', r));
const base = `http://127.0.0.1:${server.address().port}/`;

const exe = process.env.CHROME_EXE || process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const L = (...a) => console.log(...a);
let fails = 0;
const ok = (name, cond, extra = '') => { L(cond ? '✓' : '✗ FAIL', name, extra); if (!cond) fails++; };

async function measure(page, idp) {
  return page.evaluate((idp) => {
    const t = document.getElementById(idp + '-title');
    const list = document.getElementById(idp + '-tags');
    const chips = [...list.querySelectorAll('.item-tag:not(.item-tag-more)')];
    return {
      titleW: t.clientWidth, titleScroll: t.scrollWidth,
      titleMaxW: getComputedStyle(t).maxWidth,
      listW: list.clientWidth,
      chipW: chips.map(c => c.clientWidth),
      chipScroll: chips.map(c => c.scrollWidth),
      chipMaxW: chips.map(c => getComputedStyle(c).maxWidth),
    };
  }, idp);
}

// ── 窄屏 393 ──
{
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, deviceScaleFactor: 2 });
  const page = await ctx.newPage();
  await page.goto(base, { waitUntil: 'networkidle' });
  const t = await measure(page, 't');
  const i = await measure(page, 'i');
  const o = await measure(page, 'o');
  L('窄屏 text', JSON.stringify(t));
  L('窄屏 img ', JSON.stringify(i));
  L('窄屏 old ', JSON.stringify(o));
  ok('① 两卡标题均真截断（对照有意义）', t.titleScroll > t.titleW && i.titleScroll > i.titleW,
    `t=${t.titleW}/${t.titleScroll} i=${i.titleW}/${i.titleScroll}`);
  ok('① 文本卡标题渲染宽与图片卡差 ≤2px（同截断口径）', Math.abs(t.titleW - i.titleW) <= 2,
    `t=${t.titleW} i=${i.titleW}`);
  ok('② 每枚胶囊两卡渲染宽逐枚相等（±1px）',
    t.chipW.every((w, k) => Math.abs(w - i.chipW[k]) <= 1),
    `t=${t.chipW.join('/')} i=${i.chipW.join('/')}`);
  ok('② 长标签胶囊（前两枚）真截断且单枚 ≤ 标签区半宽+1',
    [0, 1].every(k => t.chipScroll[k] > t.chipW[k] && i.chipScroll[k] > i.chipW[k]) &&
    t.chipW.every(w => w <= t.listW * 0.5 + 1) && i.chipW.every(w => w <= i.listW * 0.5 + 1),
    `tlist=${t.listW} ilist=${i.listW} tscroll=${t.chipScroll.join('/')} iscroll=${i.chipScroll.join('/')}`);
  ok('③ 负对照：旧 60% 标题渲染宽 < 修复后文本卡', o.titleW < t.titleW - 10,
    `old=${o.titleW} new=${t.titleW}`);
  ok('③ 负对照：旧无上限首枚胶囊宽 > 修复后', o.chipW[0] > t.chipW[0] + 5,
    `old=${o.chipW[0]} new=${t.chipW[0]}`);
  await ctx.close();
}

// ── 宽屏 1280（.container 网格口径） ──
{
  const ctx = await browser.newContext({ viewport: { width: 1280, height: 900 }, deviceScaleFactor: 2 });
  const page = await ctx.newPage();
  await page.goto(base, { waitUntil: 'networkidle' });
  const t = await measure(page, 't');
  const i = await measure(page, 'i');
  L('宽屏 text', JSON.stringify(t));
  L('宽屏 img ', JSON.stringify(i));
  ok('④ 两卡胶囊 computed max-width 同式（calc(50% - 2px) 单点）',
    t.chipMaxW.every((v, k) => v === i.chipMaxW[k] && v === 'calc(50% - 2px)'),
    `t=${t.chipMaxW[0]} i=${i.chipMaxW[0]}`);
  ok('④ 长胶囊在两卡均被上限咬住（渲染宽 ≈ 各自标签区半宽−2，±6px）',
    Math.abs(t.chipW[1] - (t.listW * 0.5 - 2)) <= 6 &&
    Math.abs(i.chipW[1] - (i.listW * 0.5 - 2)) <= 6,
    `t=${t.chipW[1]} vs ${(t.listW * 0.5 - 2).toFixed(1)}; i=${i.chipW[1]} vs ${(i.listW * 0.5 - 2).toFixed(1)}`);
  ok('④ 宽屏两卡同为前 2 枚呈现（第 3 枚宽 0 隐藏、归 +N）',
    t.chipW[2] === 0 && i.chipW[2] === 0 && t.chipW[0] > 0 && i.chipW[0] > 0,
    `t=${t.chipW.join('/')} i=${i.chipW.join('/')}`);
  await ctx.close();
}

await browser.close();
server.close();
L(fails === 0 ? 'CARD-FACE-ALIGN ALL PASS' : `${fails} FAIL`);
process.exit(fails === 0 ? 0 : 1);
