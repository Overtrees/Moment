// 波次2 W3 探针合并（2026-12-07 退役审计 §1.3）：banner_radius 并入 smoke-visual。
// 各段原文整段包为 async 函数顺序执行，断言零删、判据不变；
// 段退出码聚合，任一段红则整支红。分级登记 tests/l1_manifest.json。
import { chromium } from 'playwright-core';
import { makeChecker } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
import { fileURLToPath } from 'node:url';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';

async function seg_visual() {
// Rust Web 视觉度量冒烟：把原版关键度量逐项量出来断言（头像/胶囊/
// 行圆角/fab/标题/待办圈/斜杠行/设置顶距全随令牌或规格公式派生，
// 图片块左右缩进已退役(ml 0)）

const fixture = (name) => fileURLToPath(new URL('./fixtures/' + name, import.meta.url));

const url = process.argv[2] || 'http://localhost:8096/';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true, acceptDownloads: true });
const page = await ctx.newPage();
const errors = [];
page.on('pageerror', (e) => errors.push(String(e)));
const ok = (name, cond, val) => console.log((cond ? '✓ ' : '✗ ') + name + (val !== undefined ? ' = ' + val : ''));
const near = (a, b, tol = 1.5) => Math.abs(a - b) <= tol;

await page.goto(url, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });

// 令牌派生期望（线 BU 锁行为改判）：度量期望全出
// tokens.css 令牌现值（临时元素实算）或 CSS 规格
// 公式，不复制 px 字面——令牌改值时期望随令牌走。
const tokPx = (name, prop = 'width') => page.evaluate(({ name, prop }) => {
  const d = document.createElement('div');
  d.style.position = 'absolute'; d.style.visibility = 'hidden';
  d.style[prop] = `var(${name})`;
  document.body.appendChild(d);
  const v = parseFloat(getComputedStyle(d)[prop]);
  d.remove();
  return v;
}, { name, prop });
const tokRaw = (name) => page.evaluate((n) =>
  getComputedStyle(document.documentElement).getPropertyValue(n).trim(), name);
const cssRuleNum = (reSrc) => page.evaluate((src) => {
  const re = new RegExp(src);
  for (const sh of document.styleSheets) {
    let rules; try { rules = sh.cssRules; } catch { continue; }
    for (const r of rules) {
      const m = re.exec(r.cssText || '');
      if (m) return parseFloat(m[1]);
    }
  }
  return NaN;
}, reSrc);

// —— 列表页 ——
const avatarBox = await page.$eval('h1.page-title > *', (e) => { const r = e.getBoundingClientRect(); return { w: r.width, h: r.height }; });
const avatarTok = await tokPx('--chrome-avatar');
ok('avatar 随 --chrome-avatar 令牌', near(avatarBox.w, avatarTok) && near(avatarBox.h, avatarTok), `${avatarBox.w}x${avatarBox.h} tok=${avatarTok}`);
const triggerH = await page.$eval('.glass-search-trigger', (e) => e.getBoundingClientRect().height);
const capsuleTok = await tokPx('--chrome-capsule-h');
ok('search trigger height 随胶囊令牌', near(triggerH, capsuleTok), `${triggerH} tok=${capsuleTok}`);
const sh = await page.$eval('.section-header', (e) => { const cs = getComputedStyle(e); return { fs: cs.fontSize, fw: cs.fontWeight }; });
const font14Tok = await tokPx('--font-14', 'fontSize');
const boldTok = await tokRaw('--font-weight-bold');
ok('section-header 随字号/粗体令牌', near(parseFloat(sh.fs), font14Tok) && sh.fw === boldTok, JSON.stringify(sh));
const rowRadius = await page.$eval('.list-item', (e) => getComputedStyle(e).borderRadius);
const radius32Tok = await tokPx('--radius-32');
ok('list row radius 随 --radius-32 令牌', near(parseFloat(rowRadius), radius32Tok), rowRadius);
const newInFirstGroup = await page.evaluate(() => {
  const g = document.querySelector('.container .list-group');
  return g && g.innerText.includes('新建笔记');
});
ok('new-note card in first list-group', !!newInFirstGroup);

// —— 设置页 ——
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
const padTop = await page.$eval('.page-content', (e) => getComputedStyle(e).paddingTop);
// 顶距 = calc(env(safe-area-inset-top) + 81px)（2026-11-28 改判，
// fix_web_frame_top_inset.md）：无头环境安全区 = 0 → computed 81px；
// 真机（安全区 59）为 140px、与原生新标准间隙同为 28。
const fabTok = await tokPx('--chrome-fab');
const padBase = await cssRuleNum('padding: calc\\(env\\(safe-area-inset-top\\) \\+ (\\d+)px \\+ var\\(--chrome-fab\\)\\)');
ok('settings content padding-top = safe + 规格基数 + fab 令牌', near(parseFloat(padTop), padBase + fabTok), `${padTop} base=${padBase} fab=${fabTok}`);
await page.click('.editor-fab.left');
await page.waitForSelector('.glass-search-trigger', { state: 'attached', timeout: 8000 }); // 等列表真到位（设置页关闭出场 280ms；.list-item 在设置页自身也有，不可作到位判据；触发钮在滚动态表头下 visibility:hidden，故只判在场）

// —— 编辑器 ——（先导入仓内构造夹具拿到图片块）
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', fixture('web-smoke.zip'));
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), { timeout: 15000 });
await page.click('.editor-fab.left');
await page.waitForSelector('.seg-row', { timeout: 8000 }); // .seg-row 为设置页独有：等它出现才证明备份页已关闭到位（出场 280ms；.page-content 在备份页自身已成立，不能作到位判据）
await page.click('.editor-fab.left');
await page.waitForSelector('.img-card', { timeout: 8000 });
await page.click('.img-card:has-text("封面样例")');
await page.waitForSelector('.detail', { timeout: 8000 });

const fabBox = await page.$eval('.editor-fab.left', (e) => { const r = e.getBoundingClientRect(); return { w: r.width, h: r.height }; });
ok('editor fab 随 --chrome-fab 令牌', near(fabBox.w, fabTok) && near(fabBox.h, fabTok), `${fabBox.w}x${fabBox.h} tok=${fabTok}`);
const capsuleH = await page.$eval('.editor-title-capsule', (e) => e.getBoundingClientRect().height);
ok('title capsule height 随胶囊令牌', near(capsuleH, capsuleTok), `${capsuleH} tok=${capsuleTok}`);
const atomicMl = await page.$eval('.detail .atomic', (e) => getComputedStyle(e).marginLeft);
ok('attachment atomic full-bleed (margin-left 0)', atomicMl === '0px', atomicMl);
const bodyCs = await page.$eval('.editor-body', (e) => { const cs = getComputedStyle(e); return { fs: cs.fontSize, lh: cs.lineHeight }; });
const bodyFontTok = await tokPx('--md-font-body', 'fontSize');
const lhRatioTok = parseFloat(await tokRaw('--md-line-height'));
ok('editor body 随正文字号/行高令牌', near(parseFloat(bodyCs.fs), bodyFontTok) && near(parseFloat(bodyCs.lh), bodyFontTok * lhRatioTok), JSON.stringify(bodyCs));

// 待办勾选圈：把首个段落转待办后量 ::before
await page.click('.editor-fab.left');
await page.waitForSelector('.list-item', { timeout: 8000 });
await page.click('.list-item:has-text("检索样例") .item-title-text');
await page.waitForSelector('.detail .ed-line', { timeout: 8000 });
const titleFs = await page.$eval('.editor-title-input', (e) => getComputedStyle(e).fontSize);
ok('title input 随 --font-14 令牌 (short title)', near(parseFloat(titleFs), font14Tok), titleFs);
await page.click('.detail .ed-line >> nth=0');
await page.keyboard.press('End');
await page.keyboard.press('Enter');
await page.keyboard.type('/');
await page.waitForSelector('.slash-panel .slash-row', { timeout: 8000 });
const slashW = await page.$eval('.slash-panel', (e) => e.getBoundingClientRect().width);
const slashMax = await cssRuleNum('\\.slash-panel[^}]*width: min\\((\\d+)px');
const slashGutter = await cssRuleNum('\\.slash-panel[^}]*100vw - (\\d+)px');
const vwNow = page.viewportSize().width;
ok('slash panel width 随规格公式 min(上限, vw-边距)', near(slashW, Math.min(slashMax, vwNow - slashGutter)), `${slashW} max=${slashMax} gutter=${slashGutter} vw=${vwNow}`);
const rowH = await page.$eval('.slash-panel .slash-row', (e) => e.getBoundingClientRect().height);
const rowMinH = await page.$eval('.slash-panel .slash-row', (e) => parseFloat(getComputedStyle(e).minHeight));
ok('slash row height 达行规格 min-height', rowH >= rowMinH - 0.5 && rowH >= 44, `${rowH} minH=${rowMinH}`);
await page.click('.slash-panel .slash-row[data-act="todo"]');
// MD 双态（与 w2 同序）：斜杠待办先入源码态；键入非空项 →
// 回车续项 → 空项回车 drop-commit → .md-hit 任务预览
// （input[type=checkbox]）。真型 .todo-checkbox 几何改走夹具
// 内原生 todo 块（仍 22px/50%，版式断言不放宽）。
await page.waitForTimeout(400);
await page.keyboard.type('样');
await page.keyboard.press('Enter');
await page.waitForTimeout(300);
await page.keyboard.press('Enter');
await page.waitForFunction(() => {
  const hit = [...document.querySelectorAll('.md-hit')].find((h) =>
    h.querySelector('input[type="checkbox"]')
  );
  return !!hit;
}, { timeout: 8000 });
ok('slash todo commits to md preview checkbox', true);
// 真型勾选圈几何：夹具「检索样例」自带原生 todo 块
await page.waitForSelector('.todo-checkbox', { timeout: 8000 });
const cb = await page.$eval('.todo-checkbox', (e) => { const cs = getComputedStyle(e, '::before'); return { w: cs.width, br: cs.borderRadius, slot: e.getBoundingClientRect().width }; });
ok('todo checkbox ::before 圆径=槽/2 且圆形', near(parseFloat(cb.w), cb.slot / 2) && cb.br === '50%', JSON.stringify(cb));

// 纯图片块：斜杠「图片」选图 → .atomic[data-type=image] 两侧 36px
await page.evaluate(() => {
  const f = document.getElementById('file-media');
  f.dataset.armed = '1';
});
await page.click('.detail .ed-line >> nth=0');
await page.keyboard.press('End');
await page.keyboard.press('Enter');
await page.keyboard.type('/');
await page.waitForSelector('.slash-panel .slash-row', { timeout: 8000 });
const mediaDl = page.waitForEvent('filechooser', { timeout: 8000 }).catch(() => null);
await page.click('.slash-panel .slash-row[data-act="image"]');
const chooser = await mediaDl;
if (chooser) await chooser.setFiles('/tmp/px.png');
await page.waitForSelector('.detail .atomic[data-type="image"]', { timeout: 10000 });
const imgMl = await page.$eval('.detail .atomic[data-type="image"]', (e) => getComputedStyle(e).marginLeft);
// 2026-11-28 改判：图片/图集 atomic 左右 36px 缩进退役，现 margin:8px 0（见 editor.css）。
ok('image atomic margin-left 0 (36px inset retired)', imgMl === '0px', imgMl);

// 背景底表：悬浮（底边距 14）
await page.click('.editor-fab.right');
await page.waitForSelector('.editor-menu-panel', { timeout: 8000 });
await page.waitForTimeout(400);
await page.locator('.editor-menu-panel .menu-item:has-text("更换背景色")').click();
await page.waitForSelector('.bg-sheet', { timeout: 8000 });
await page.waitForTimeout(400);
const sheetGap = await page.evaluate(() => {
  const r = document.querySelector('.sheet-wrap').getBoundingClientRect();
  return window.innerHeight - r.bottom;
});
const sheetBottomTok = await page.$eval('.sheet-wrap', (e) => parseFloat(getComputedStyle(e).bottom));
ok('bg sheet floats 随 bottom 规格悬浮', near(sheetGap, sheetBottomTok, 2) && sheetGap > 0, `${sheetGap} bottom=${sheetBottomTok}`);

console.log('ERRORS:', errors.length ? errors.join(' | ') : 'none');
await browser.close();
  return errors.length ? 1 : 0;
}

async function seg_banner_radius() {
// 专用探针：横幅圆角与卡面同令牌（fix_ephemeral_banner_radius）。
// 病史：2026-12-03 20:08 用户真机截图实报——首页「无痕/
// 临时会话」横幅（.storage-readonly-banner，只读降级/
// 只读打开/会话 ephemeral/session 四支共用一 class）圆
// （用户截图弧拟合：横幅 R≈26.7pt 纯圆、卡 ≈32pt 胶
//  ③ 负对照：同 class 克隆体内联压回旧裸值 28px（模
//     弧拟合 ≈28±3，证量法咬得住缺陷本体；负对照不过
// 用法：node probe_banner_radius.mjs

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

const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });

const chk = makeChecker();
const ok = chk.ok;
const L = chk.L;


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
const radiusTok = await page.evaluate(() => {
  const d = document.createElement('div');
  d.style.position = 'absolute'; d.style.visibility = 'hidden';
  d.style.width = 'var(--radius-32)';
  document.body.appendChild(d);
  const v = parseFloat(getComputedStyle(d).width);
  d.remove();
  return v;
});
ok('① 横幅圆角随 --radius-32 令牌', banner.radii.every(v => Math.abs(parseFloat(v) - radiusTok) <= 1), `${banner.radii[0]} tok=${radiusTok}`);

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
ok('② 像素弧拟合：横幅达令牌半径-2 且与卡面差 ≤3px',
  fitB !== null && fitC !== null && fitB >= radiusTok - 2 && Math.abs(fitB - fitC) <= 3,
  `banner=${fitB} card=${fitC} tok=${radiusTok}`);

// ③ 负对照（旧裸值 28px）：量法须判它与修复态不同
const oldInlineR = await page.evaluate(() => parseFloat(document.getElementById('banner-old').style.borderRadius));
ok('③ 负对照 computed == 夹具内联旧值且 != 横幅', old.radii.every(v => Math.abs(parseFloat(v) - oldInlineR) <= 1) && old.radii[0] !== banner.radii[0], `${old.radii[0]} inline=${oldInlineR}`);
ok('③ 负对照直边段 >2px（非胶囊）', so.straight > 2, `straight=${so.straight.toFixed(2)}`);
ok('③ 负对照弧拟合 ≈夹具旧值±3px', fitO !== null && Math.abs(fitO - oldInlineR) <= 3, `oldfit=${fitO} inline=${oldInlineR}`);

await browser.close();
server.close();
L(chk.fails === 0 ? 'ALL PASS' : `${chk.fails} FAIL`);
return (chk.fails === 0 ? 0 : 1);
  return 0;
}

let __fails = 0;
console.log('===== SEG visual =====');
try { __fails += (await seg_visual()) ? 1 : 0; } catch (e) { console.log('SEG visual ERROR', String(e).slice(0, 300)); __fails++; }
console.log('===== SEG banner_radius =====');
try { __fails += (await seg_banner_radius()) ? 1 : 0; } catch (e) { console.log('SEG banner_radius ERROR', String(e).slice(0, 300)); __fails++; }
console.log(__fails === 0 ? 'ERRORS: none' : `ERRORS: ${__fails} segment(s) failed`);
process.exit(__fails === 0 ? 0 : 1);
