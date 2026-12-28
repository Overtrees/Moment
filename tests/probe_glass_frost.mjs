// 探针（fix_web_glass_frost，用户 2026-12-27 内置
// 浏览器实报 Web 导出菜单半透明透字无磨砂、云端
// Chromium 同面正常）：WebKit 前缀版 backdrop-
// filter 对 var() 静默失效且别名后置覆盖标准版，
// 构建期展开 -webkit- 字面量前置+标准 var() 后置。
// 断言：①编辑页菜单/导出面板、标题胶囊、fab 计
// 算样式 backdrop-filter 含 blur 且底色半透明
// （落定后量）；②全部注入样式表文本无
// -webkit-backdrop-filter: var( 残留且字面量形态
// 在位（WebKit 消费面，Chromium 计算样式测不出
// 前缀形态）；③条纹背板像素：面板区灰度方差低
// （磨砂），负对照注入 backdrop-filter:none 后
// 方差显著升高（透字），撤除恢复。
// 可见效果判据（fix_web_glass_visible，2026-12-27
// 双路端测磨砂不可见）：条纹相对判据只证 blur 在
// 位——alpha .80 白底下条纹照样被抹平判绿，人眼
// 却只见近纯白（判据与真用户路径分叉的假绿）。
// 补锁：①各面计算 alpha 上限（控件 ≤.66、浮层 ≤.78
// 2026-12-28 菜单压图卡可读档，
// 历史透出量级，.80 旧值恰红）；②彩色背板透色
// 像素——饱和绿背板下浮层空白区须透出绿意，负
// 对照提实 alpha .97 后绿意消失。
// 证据层：Playwright Chromium 本地 dist 设备模拟；
// WebKit 像素绘制在 Playwright WPE/GTK 软件栅格
// 不绘 backdrop-filter（字面量亦然，2026-12-27
// 实测），WebKit 磨砂终判认内置浏览器实跑。
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { launchBrowser, makeChecker, serveArg, zipStore, sleep } from './lib/harness.mjs';

const chk = makeChecker('plain'); const ok = chk.ok;
const { base, server } = await serveArg();
const browser = await launchBrowser();

const memo = {
  id: 'glass1', title: '磨砂夹具',
  doc: [
    { id: 'glass1-a', type: 'paragraph', children: [{ text: '高对比正文撑满面板背板。'.repeat(6) }] },
    ...Array.from({ length: 20 }, (_, i) => ({
      id: `glass1-f${i}`, type: 'paragraph',
      children: [{ text: `填充段 ${i} 正文正文正文正文正文。`.repeat(3) }],
    })),
    { id: 'glass1-tail', type: 'paragraph', children: [{ text: '' }] },
  ],
  createdAt: '2026-12-27T00:00:00.000Z', updatedAt: '2026-12-27T00:00:00.000Z',
};
const zipPath = path.join(fs.mkdtempSync(path.join(os.homedir(), '.cache/mn-glass-')), 'fixture.zip');
fs.writeFileSync(zipPath, zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: '2026-12-27T00:00:00.000Z', memos: [memo] }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]));

for (const scheme of ['light', 'dark']) {
  const ctx = await browser.newContext({
    viewport: { width: 393, height: 852 }, hasTouch: true, colorScheme: scheme,
  });
  await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
  const page = await ctx.newPage();
  const errors = [];
  page.on('pageerror', (e) => errors.push(String(e)));
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item, .img-card, h1.page-title', { timeout: 30000 });
  await sleep(800);
  {
    // 每 scheme 独立 context 独立存储，夹具逐个导入
    await page.$eval('h1.page-title', (e) => e.click());
    await page.waitForSelector('.page-content', { timeout: 15000 });
    await page.click('.set-row:has-text("备份与恢复")');
    await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
    await page.setInputFiles('#file-import', zipPath);
    await page.waitForSelector('.backup-modal', { timeout: 15000 });
    await page.click('.backup-modal .backup-btn.danger:has-text("替换导入")');
    await page.waitForFunction(
      () => document.querySelector('.backup-toast')?.innerText.includes('已导入'),
      { timeout: 60000 },
    );
    ok('fixture imported', true);
  }
  await page.goto(base + '?open=glass1', { waitUntil: 'load' });
  await page.waitForSelector('.editor-body [data-bid]', { timeout: 30000 });
  await sleep(1200);

  const face = (sel) => page.evaluate((s) => {
    const el = document.querySelector(s);
    if (!el) return null;
    const cs = getComputedStyle(el);
    return { bf: cs.backdropFilter, bg: cs.backgroundColor };
  }, sel);
  const alpha = (bg) => {
    const m = /rgba\([^,]+,[^,]+,[^,]+,\s*([0-9.]+)\)/.exec(bg || '');
    return m ? parseFloat(m[1]) : 1;
  };
  for (const [name, sel] of [['title-capsule', '.editor-title-capsule'], ['fab', '.editor-fab.right']]) {
    const f = await face(sel);
    ok(`${scheme} ${name} frost computed`, !!f && f.bf.includes('blur') && alpha(f.bg) <= 0.66,
      JSON.stringify(f));
  }

  // 样式表形态：-webkit- var() 零残留 + 字面量在位
  const sheets = await page.evaluate(() => {
    const texts = [...document.querySelectorAll('style')].map((s) => s.textContent || '');
    const all = texts.join('\n');
    return {
      wkVar: (all.match(/-webkit-backdrop-filter:\s*var\(/g) || []).length,
      wkLit: (all.match(/-webkit-backdrop-filter:\s*blur\(/g) || []).length,
    };
  });
  ok(`${scheme} stylesheet no -webkit var()`, sheets.wkVar === 0, JSON.stringify(sheets));
  ok(`${scheme} stylesheet -webkit literal present`, sheets.wkLit >= 30, JSON.stringify(sheets));

  // 菜单面板
  await page.click('.editor-fab.right');
  await page.waitForSelector('.editor-menu-panel', { timeout: 15000 });
  await sleep(700);
  let f = await face('.editor-menu-panel');
  ok(`${scheme} menu-panel frost computed`, !!f && f.bf.includes('blur') && alpha(f.bg) <= 0.66,
    JSON.stringify(f));

  // 导出面板 + 条纹背板像素判据
  await page.click('.editor-menu-panel .menu-item:has-text("导出")');
  await page.waitForSelector('.editor-export-panel', { timeout: 15000 });
  await sleep(900);
  f = await face('.editor-export-panel');
  ok(`${scheme} export-panel frost computed`, !!f && f.bf.includes('blur') && alpha(f.bg) <= 0.66,
    JSON.stringify(f));

  const stdevInPanel = async () => {
    const box = await page.$eval('.editor-export-panel', (e) => {
      const r = e.getBoundingClientRect();
      return { x: r.x, y: r.y, width: r.width, height: r.height };
    });
    const shot = await page.screenshot({
      clip: { x: box.x + 8, y: box.y + box.height - 44, width: box.width - 16, height: 36 },
    });
    return page.evaluate(async (b64) => {
      const img = new Image();
      await new Promise((res, rej) => { img.onload = res; img.onerror = rej; img.src = 'data:image/png;base64,' + b64; });
      const c = document.createElement('canvas');
      c.width = img.width; c.height = img.height;
      const g = c.getContext('2d');
      g.drawImage(img, 0, 0);
      const d = g.getImageData(0, 0, c.width, c.height).data;
      // 列均值方差：竖条纹背板在列向成周期、面板文本行
      // 列均值后摊平，磨砂 blur 把列周期抹平、透字保留。
      const cols = new Array(c.width).fill(0);
      for (let y = 0; y < c.height; y++) {
        for (let x = 0; x < c.width; x++) cols[x] += d[(y * c.width + x) * 4];
      }
      const means = cols.map((v) => v / c.height);
      const mean = means.reduce((a, v) => a + v, 0) / means.length;
      return Math.sqrt(means.reduce((a, v) => a + (v - mean) ** 2, 0) / means.length);
    }, shot.toString('base64'));
  };
  await page.evaluate(() => {
    // 条纹须入面板同父且 z 序紧贴面板下方（--z-panel
    // 3002）：挂 body 顶层在面板 backdrop root 之外、
    // 采样不到，像素判据恒假红。
    const panel = document.querySelector('.editor-export-panel');
    const d = document.createElement('div');
    d.id = 'mn-glass-stripes';
    d.style.cssText = 'position:fixed;inset:0;z-index:3001;pointer-events:none;'
      + 'background:repeating-linear-gradient(90deg,#000 0 4px,#fff 4px 8px)';
    panel.parentElement.insertBefore(d, panel);
  });
  await sleep(400);
  const frostStd = await stdevInPanel();
  await page.evaluate(() => {
    const s = document.createElement('style');
    s.id = 'mn-glass-neg';
    s.textContent = '.editor-export-panel{backdrop-filter:none !important;-webkit-backdrop-filter:none !important}';
    document.head.appendChild(s);
  });
  await sleep(400);
  const negStd = await stdevInPanel();
  await page.evaluate(() => {
    document.getElementById('mn-glass-neg')?.remove();
    document.getElementById('mn-glass-stripes')?.remove();
  });
  await sleep(300);
  console.log(`${scheme} pixel col-stdev frost=${frostStd.toFixed(2)} neg=${negStd.toFixed(2)}`);
  // 相对判据：磨砂列方差须压到透字负对照一半以下
  // （面板内容本身贡献残余列方差，绝对阈值硬编无据）。
  ok(`${scheme} export-panel pixel frost`, frostStd < negStd / 2, `stdev=${frostStd.toFixed(2)}`);
  ok(`${scheme} negative control see-through`, negStd > frostStd + 8,
    `frost=${frostStd.toFixed(2)} neg=${negStd.toFixed(2)}`);

  // 彩色背板透色：饱和绿入面板同父下方，浮层空白
  // 区均值须带绿意（g 显著高于 r/b 均值）；负对照
  // 提实 alpha .97 后绿意塌陷，证判据锁浓度非摆设。
  const meanInPanel = async () => {
    const box = await page.$eval('.editor-export-panel', (e) => {
      const r = e.getBoundingClientRect();
      return { x: r.x, y: r.y, width: r.width, height: r.height };
    });
    const shot = await page.screenshot({
      clip: { x: box.x + 8, y: box.y + box.height - 44, width: box.width - 16, height: 36 },
    });
    return page.evaluate(async (b64) => {
      const img = new Image();
      await new Promise((res, rej) => { img.onload = res; img.onerror = rej; img.src = 'data:image/png;base64,' + b64; });
      const c = document.createElement('canvas');
      c.width = img.width; c.height = img.height;
      const g = c.getContext('2d');
      g.drawImage(img, 0, 0);
      const d = g.getImageData(0, 0, c.width, c.height).data;
      const m = [0, 0, 0];
      for (let i = 0; i < d.length; i += 4) { m[0] += d[i]; m[1] += d[i + 1]; m[2] += d[i + 2]; }
      const n = d.length / 4;
      return m.map((v) => v / n);
    }, shot.toString('base64'));
  };
  await page.evaluate(() => {
    const panel = document.querySelector('.editor-export-panel');
    const d = document.createElement('div');
    d.id = 'mn-glass-tint';
    d.style.cssText = 'position:fixed;inset:0;z-index:3001;pointer-events:none;background:rgb(0,180,0)';
    panel.parentElement.insertBefore(d, panel);
  });
  await sleep(400);
  const tint = await meanInPanel();
  const tintGain = tint[1] - (tint[0] + tint[2]) / 2;
  await page.evaluate(() => {
    const s = document.createElement('style');
    s.id = 'mn-glass-tint-neg';
    s.textContent = '.editor-export-panel{background:rgba(255,255,255,0.97) !important}';
    document.head.appendChild(s);
  });
  await sleep(400);
  const tintNeg = await meanInPanel();
  const tintNegGain = tintNeg[1] - (tintNeg[0] + tintNeg[2]) / 2;
  await page.evaluate(() => {
    document.getElementById('mn-glass-tint-neg')?.remove();
    document.getElementById('mn-glass-tint')?.remove();
  });
  console.log(`${scheme} tint gain=${tintGain.toFixed(1)} neg=${tintNegGain.toFixed(1)}`);
  ok(`${scheme} export-panel visible tint`, tintGain > 18, `gain=${tintGain.toFixed(1)}`);
  ok(`${scheme} tint negative control solid`, tintNegGain < tintGain / 3,
    `gain=${tintGain.toFixed(1)} neg=${tintNegGain.toFixed(1)}`);

  ok(`${scheme} no page errors`, errors.length === 0, errors.join(' | ').slice(0, 200));
  await ctx.close();
}

console.log(`GLASS-FROST PROBE ${chk.pass}/${chk.total} PASS`);
await browser.close();
if (server) server.close();
process.exit(chk.fails ? 1 : 0);
