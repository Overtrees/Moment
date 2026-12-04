// 专用探针：多选选中高亮形状同心（fix_square_highlight_
// corners_20261204；原生真机实报的 Web 对照面）。
// 病史：2026-12-04 用户原生真机实报——多选已选卡背后
// 浅蓝矩形四角直角突出于胶囊卡圆角之外（原生定因：
// 行尾修饰器以裸 Color 矩形作 background、挂卡面之外
// 不吃卡自身 clipShape；根治见原生 SelectionTint 单
// 点 + verify_ios [223] SH223）。Web 同面普查结论：
// 选中标记 = 卡本体 inset box-shadow 内描边（base.css
// .swipe-wrapper.multi-selected .list-item/.img-card），
// 描边画在卡自身边框盒内、随卡 border-radius 成形，
// 卡外无任何高亮层——本探针锁此形态防回潮：
//  ① computed：已选卡四角 radius 逐角 32px、box-shadow
//     为 inset + accent 色；wrapper 无背景层；未选卡
//     box-shadow 为 none（负对照基线）；
//  ② 像素逐角：已选卡边框盒四角内侧点（弧外）像素
//     == 页面底色（直角高亮像素零检出）；顶边中点环
//     内点带 accent（描边确在且贴弧）；
//  ③ 负对照（缺陷克隆）：卡后垫一层同帧直角 accent
//     淡色层（复刻原生缺陷形态）——四角采样必须检出
//     与底色之差，证量法咬得住缺陷本体；检不出则本
//     探针结论作废。
// 样式级联取源树真实 styles 五件、按生产 concat 序挂
// 载（与 probe_banner_radius 同法）；页面底色取浅色
// 默认根色 #DAE3F0 同值纯色（玻璃面在其上合成均匀）。
// 用法：node probe_selected_highlight.mjs
import { chromium } from 'playwright-core';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const webDir = path.join(path.dirname(fileURLToPath(import.meta.url)), '..', 'rust', 'apps', 'web');
const MIME = { '.css': 'text/css', '.html': 'text/html' };
const CARD = (id) => `
  <div class="swipe-wrapper" id="${id}-wrap"><div class="list-item" id="${id}">
    <div class="item-left">
      <div class="item-title"><span class="item-title-main"><span class="item-title-text">随手记｜小暑前</span></span></div>
      <div class="item-meta">09:13&nbsp; 今年的初夏感觉比往年还要炎热</div>
    </div>
  </div></div>`;
const HARNESS = `<!DOCTYPE html><html><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<link rel="stylesheet" href="/styles/tokens.css">
<link rel="stylesheet" href="/styles/base.css">
<link rel="stylesheet" href="/styles/editor.css">
<link rel="stylesheet" href="/styles/panels.css">
<link rel="stylesheet" href="/styles/splash.css">
<style>html,body{margin:0;background:#DAE3F0;} .probe-wrap{padding:60px 16px 0;display:flex;flex-direction:column;gap:40px;}
.defect-wrap{position:relative;} .defect-tint{position:absolute;inset:0;background:rgba(0,122,255,0.08);}</style>
</head><body>
<div class="probe-wrap">
  ${CARD('plain')}
  <div class="swipe-wrapper multi-selected" id="sel-wrap"><div class="list-item" id="sel">
    <div class="item-left">
      <div class="item-title"><span class="item-title-main"><span class="item-title-text">好咯公民</span></span></div>
      <div class="item-meta">09:14&nbsp; The The</div>
    </div>
  </div></div>
  <div class="defect-wrap" id="defect-wrap"><div class="defect-tint"></div><div class="list-item" id="defect">
    <div class="item-left">
      <div class="item-title"><span class="item-title-main"><span class="item-title-text">缺陷克隆</span></span></div>
      <div class="item-meta">09:15&nbsp; 直角垫层复刻</div>
    </div>
  </div></div>
  <div class="swipe-wrapper multi-selected" id="img-wrap"><div class="img-card" id="imgc" style="height:80px"></div></div>
</div>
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

const ctx = await browser.newContext({
  viewport: { width: 393, height: 852 }, deviceScaleFactor: 3,
  hasTouch: true, isMobile: true, colorScheme: 'light',
});
const page = await ctx.newPage();
await page.goto(base, { waitUntil: 'networkidle' });
await page.waitForTimeout(300);

const read = (id) => page.evaluate((id) => {
  const el = document.getElementById(id);
  const cs = getComputedStyle(el);
  const r = el.getBoundingClientRect();
  return {
    radii: [cs.borderTopLeftRadius, cs.borderTopRightRadius, cs.borderBottomRightRadius, cs.borderBottomLeftRadius],
    shadow: cs.boxShadow,
    rect: { x: r.x, y: r.y, width: r.width, height: r.height },
  };
}, id);
const wrapBg = (id) => page.evaluate((id) =>
  getComputedStyle(document.getElementById(id)).backgroundColor, id);

const sel = await read('sel');
const plain = await read('plain');
const imgc = await read('imgc');
L('sel shadow', sel.shadow);
L('sel radii', sel.radii.join('/'));

// ① computed 形态
ok('① 已选卡四角 computed 逐角 32px（--radius-32）',
  sel.radii.every(v => v === '32px'), sel.radii[0]);
ok('① 已选卡 box-shadow 为 inset 内描边 + accent 色',
  sel.shadow.includes('inset') && sel.shadow.includes('rgb(0, 122, 255)'),
  sel.shadow.slice(0, 80));
ok('① 图卡已选同走 inset 描边（.img-card 同规则）',
  imgc.shadow.includes('inset') && imgc.shadow.includes('rgb(0, 122, 255)'),
  imgc.shadow.slice(0, 80));
ok('① 选中 wrapper 无背景层（卡外零高亮层）',
  (await wrapBg('sel-wrap')) === 'rgba(0, 0, 0, 0)', await wrapBg('sel-wrap'));
ok('① 负基线：未选卡 box-shadow 为 none',
  plain.shadow === 'none', plain.shadow);

// ② 像素逐角：整页截图一次解码，按 DSF 换算采样。
const shot = await page.screenshot({ type: 'png' });
const b64 = shot.toString('base64');
const DSF = 3;
const px = await page.evaluate(async (b64) => {
  const img = await new Promise((res, rej) => {
    const i = new Image(); i.onload = () => res(i); i.onerror = rej;
    i.src = 'data:image/png;base64,' + b64;
  });
  const cv = document.createElement('canvas');
  cv.width = img.width; cv.height = img.height;
  const g = cv.getContext('2d', { willReadFrequently: true });
  g.drawImage(img, 0, 0);
  const data = g.getImageData(0, 0, img.width, img.height).data;
  window.__sample = (x, y) => {
    const i = (Math.round(y) * img.width + Math.round(x)) * 4;
    return [data[i], data[i + 1], data[i + 2]];
  };
  return { w: img.width, h: img.height };
}, b64);
const sample = (xCss, yCss) => page.evaluate(([x, y]) =>
  window.__sample(x * 3, y * 3), [xCss, yCss]);
const dist = (a, b) => Math.max(Math.abs(a[0] - b[0]), Math.abs(a[1] - b[1]), Math.abs(a[2] - b[2]));
const bgPx = await sample(8, 30);
L('page bg px', bgPx.join(','));
const cornersOf = (r) => [
  [r.x + 3, r.y + 3], [r.x + r.width - 4, r.y + 3],
  [r.x + 3, r.y + r.height - 4], [r.x + r.width - 4, r.y + r.height - 4],
];
let selCornerMax = 0;
for (const [cx, cy] of cornersOf(sel.rect)) {
  selCornerMax = Math.max(selCornerMax, dist(await sample(cx, cy), bgPx));
}
ok('② 已选卡四角弧外像素 == 页面底色（直角高亮零检出）',
  selCornerMax <= 6, `maxΔ=${selCornerMax}`);
const ringPx = await sample(sel.rect.x + sel.rect.width / 2, sel.rect.y + 1);
ok('② 顶边中点环内像素带 accent（描边贴弧在位）',
  ringPx[2] > ringPx[0] + 30 && dist(ringPx, bgPx) > 30,
  `ring=${ringPx.join(',')}`);
const plainRingPx = await sample(plain.rect.x + plain.rect.width / 2, plain.rect.y + 1);
ok('② 负基线：未选卡顶边中点无 accent（无描边）',
  !(plainRingPx[2] > plainRingPx[0] + 30), `plain=${plainRingPx.join(',')}`);

// ③ 负对照：缺陷克隆（直角垫层）四角须被检出。
const defect = await read('defect');
let defCornerMin = 999;
for (const [cx, cy] of cornersOf(defect.rect)) {
  defCornerMin = Math.min(defCornerMin, dist(await sample(cx, cy), bgPx));
}
ok('③ 负对照：直角垫层克隆四角被检出（与底色差 ≥8）',
  defCornerMin >= 8, `minΔ=${defCornerMin}`);

await browser.close();
server.close();
L(fails === 0 ? 'ALL PASS' : `${fails} FAIL`);
process.exit(fails === 0 ? 0 : 1);
