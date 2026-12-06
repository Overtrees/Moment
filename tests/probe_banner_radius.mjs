// 专用探针：横幅圆角与卡面同令牌（fix_ephemeral_banner_radius）。
// 病史：2026-12-03 20:08 用户真机截图实报——首页「无痕/
// 临时会话」横幅（.storage-readonly-banner，只读降级/
// 只读打开/会话 ephemeral/session 四支共用一 class）圆
// 角与上下备忘卡明显不同心。定因：横幅 border-radius
// 写裸值 28px 未走令牌，卡面 .list-item 走
// var(--radius-32)；且卡高 ≈61pt 时 32 ≈ 半高成胶囊、
// 横幅两行高 ≈63pt 时 28 < 半高留直边段，形状族不同
// （用户截图弧拟合：横幅 R≈26.7pt 纯圆、卡 ≈32pt 胶
// 囊）。修复：横幅改走 var(--radius-32)（panels.css 单
// 点、四支同 class 一并归一），源级锁 verify_rustweb
// §63。
// 本探针锁三层（样式级联取源树真实 styles 五件、按生
// 产 concat 序 tokens→base→editor→panels→splash 挂载，
// 与 build.rs 的 OUT_DIR 副本级联语义一致；挂载元素按
// 生产 DOM 同构）：
//  ① computed：横幅四角 border-*-radius 与卡面逐角相
//     等（同为 32px）；
//  ② 几何：横幅两行自然高下有效半径 == 半高（直边段
//     ≈0、成胶囊，与卡面同族）；像素弧拟合（DSF3 截
//     图扫右上角剖面、圆拟合）横幅与卡面拟合值差 ≤3px
//     且横幅 ≥30px；
//  ③ 负对照：同 class 克隆体内联压回旧裸值 28px（模
//     拟修复前）——computed 须为 28px、直边段 >2px、
//     弧拟合 ≈28±3，证量法咬得住缺陷本体；负对照不过
//     则本探针结论作废。
// 用法：node probe_banner_radius.mjs
import { chromium } from 'playwright-core';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const webDir = path.join(path.dirname(fileURLToPath(import.meta.url)), '..', 'rust', 'apps', 'web');
const MIME = { '.css': 'text/css', '.html': 'text/html' };
const HARNESS = `<!DOCTYPE html><html><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<link rel="stylesheet" href="/styles/tokens.css">
<link rel="stylesheet" href="/styles/base.css">
<link rel="stylesheet" href="/styles/editor.css">
<link rel="stylesheet" href="/styles/panels.css">
<link rel="stylesheet" href="/styles/splash.css">
<style>html,body{margin:0;background:#000;} .probe-wrap{padding:120px 16px 0;}</style>
</head><body>
<div class="probe-wrap">
  <div class="swipe-wrapper"><div class="list-item" id="card">
    <div class="item-left">
      <div class="item-title"><span class="item-title-main"><span class="item-title-text">装修踩坑清单</span></span></div>
      <div class="item-meta">昨天&nbsp; 无更多文本</div>
    </div>
  </div></div>
</div>
<div class="storage-readonly-banner" id="banner"><span>无痕/临时会话：本地数据库在此模式下不可用，本次内容只保存在此窗口，关闭后即清除。</span></div>
<div class="storage-readonly-banner" id="banner-old" style="border-radius:28px; bottom: 200px;"><span>无痕/临时会话：本地数据库在此模式下不可用，本次内容只保存在此窗口，关闭后即清除。</span></div>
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
  hasTouch: true, isMobile: true, colorScheme: 'dark',
  userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1',
});
const page = await ctx.newPage();
await page.goto(base, { waitUntil: 'networkidle' });

const read = (id) => page.evaluate((id) => {
  const el = document.getElementById(id);
  const cs = getComputedStyle(el);
  const r = el.getBoundingClientRect();
  return {
    radii: [cs.borderTopLeftRadius, cs.borderTopRightRadius, cs.borderBottomRightRadius, cs.borderBottomLeftRadius],
    h: el.offsetHeight,
    rect: { x: r.x, y: r.y, width: r.width, height: r.height },
  };
}, id);
const banner = await read('banner');
const card = await read('card');
const old = await read('banner-old');
L('banner radii', banner.radii.join('/'), 'h', banner.h);
L('card   radii', card.radii.join('/'), 'h', card.h);
L('oldctl radii', old.radii.join('/'), 'h', old.h);

// ① computed 逐角同值
ok('① 横幅四角 computed 与卡面逐角相等', banner.radii.every((v, i) => v === card.radii[i]),
  `banner=${banner.radii[0]} card=${card.radii[0]}`);
ok('① 横幅圆角为 32px（--radius-32 令牌值）', banner.radii.every(v => v === '32px'), banner.radii[0]);

// ② 几何：有效半径与直边段（CSS px；高度取
// getBoundingClientRect 分数高——offsetHeight 整数舍
// 入会给胶囊态凭空记 1px 直边段，量法口径注记）
const seg = (info) => {
  const R = parseFloat(info.radii[0]);
  const h = info.rect.height;
  return { R, eff: Math.min(R, h / 2), straight: h - 2 * Math.min(R, h / 2) };
};
const sb = seg(banner), so = seg(old);
ok('② 横幅两行高下直边段 ≤1.5px（同高旧值 9px、已归胶囊族）',
  sb.straight <= 1.5 && so.straight - sb.straight >= 5,
  `h=${banner.rect.height.toFixed(1)} R=${sb.R} straight=${sb.straight.toFixed(2)} old=${so.straight.toFixed(2)}`);

// ② 像素弧拟合：截元素右上角，页内 canvas 解码扫行
// 取最右形状像素（亮度 >12 判形状：深色玻璃面压纯黑
// 底约 17-31、警告边框为亮橙），圆拟合
// inset(d) = R - sqrt(R²-(R-d)²)，
// 返回 CSS px 口径拟合值。
async function fitArc(id) {
  const info = await read(id);
  const clip = {
    x: info.rect.x + info.rect.width - 60, y: info.rect.y,
    width: 60, height: Math.min(60, info.rect.height),
  };
  const buf = await page.screenshot({ clip, type: 'png' });
  const b64 = buf.toString('base64');
  return page.evaluate(async (b64) => {
    const img = await new Promise((res, rej) => {
      const i = new Image(); i.onload = () => res(i); i.onerror = rej;
      i.src = 'data:image/png;base64,' + b64;
    });
    const cv = document.createElement('canvas');
    cv.width = img.width; cv.height = img.height;
    const g = cv.getContext('2d', { willReadFrequently: true });
    g.drawImage(img, 0, 0);
    const data = g.getImageData(0, 0, img.width, img.height).data;
    const W = img.width, H = img.height;
    const pts = [];
    for (let y = 0; y < H; y++) {
      let rx = -1;
      for (let x = W - 1; x >= 0; x--) {
        const i = (y * W + x) * 4;
        if (Math.max(data[i], data[i + 1], data[i + 2]) > 12) { rx = x; break; }
      }
      if (rx >= 0) pts.push([y, W - 1 - rx]);
    }
    let best = null;
    for (let R = 40; R <= 130; R++) {
      let err = 0, n = 0;
      for (const [d, inset] of pts) {
        if (d <= R && inset <= R + 6) {
          const pred = R - Math.sqrt(Math.max(R * R - (R - d) * (R - d), 0));
          err += (pred - inset) * (pred - inset); n++;
        }
      }
      if (n > 10 && (!best || err / n < best.mse)) best = { R, mse: err / n };
    }
    return best ? best.R / (img.width / 60) : null;
  }, b64);
}
const fitB = await fitArc('banner');
const fitC = await fitArc('card');
const fitO = await fitArc('banner-old');
L('弧拟合(css px) banner', fitB, 'card', fitC, 'oldctl', fitO);
ok('② 像素弧拟合：横幅 ≥30px 且与卡面差 ≤3px',
  fitB !== null && fitC !== null && fitB >= 30 && Math.abs(fitB - fitC) <= 3,
  `banner=${fitB} card=${fitC}`);

// ③ 负对照（旧裸值 28px）：量法须判它与修复态不同
ok('③ 负对照 computed == 28px 且 != 横幅', old.radii.every(v => v === '28px') && old.radii[0] !== banner.radii[0], old.radii[0]);
ok('③ 负对照直边段 >2px（非胶囊）', so.straight > 2, `straight=${so.straight.toFixed(2)}`);
ok('③ 负对照弧拟合 ≈28±3px', fitO !== null && Math.abs(fitO - 28) <= 3, `oldfit=${fitO}`);

await browser.close();
server.close();
L(fails === 0 ? 'ALL PASS' : `${fails} FAIL`);
process.exit(fails === 0 ? 0 : 1);
