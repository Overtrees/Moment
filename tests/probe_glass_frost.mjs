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
  if (scheme === 'light') {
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
    ok(`${scheme} ${name} frost computed`, !!f && f.bf.includes('blur') && alpha(f.bg) < 1,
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
  ok(`${scheme} menu-panel frost computed`, !!f && f.bf.includes('blur') && alpha(f.bg) < 1,
    JSON.stringify(f));

  // 导出面板 + 条纹背板像素判据
  await page.click('.editor-menu-panel .menu-item:has-text("导出")');
  await page.waitForSelector('.editor-export-panel', { timeout: 15000 });
  await sleep(900);
  f = await face('.editor-export-panel');
  ok(`${scheme} export-panel frost computed`, !!f && f.bf.includes('blur') && alpha(f.bg) < 1,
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
      let sum = 0, n = 0;
      const vals = [];
      for (let i = 0; i < d.length; i += 16) { const v = d[i]; vals.push(v); sum += v; n++; }
      const mean = sum / n;
      return Math.sqrt(vals.reduce((a, v) => a + (v - mean) ** 2, 0) / n);
    }, shot.toString('base64'));
  };
  await page.evaluate(() => {
    const d = document.createElement('div');
    d.id = 'mn-glass-stripes';
    d.style.cssText = 'position:fixed;inset:0;z-index:1;pointer-events:none;'
      + 'background:repeating-linear-gradient(90deg,#000 0 4px,#fff 4px 8px)';
    document.body.appendChild(d);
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
  ok(`${scheme} export-panel pixel frost`, frostStd < 6, `stdev=${frostStd.toFixed(2)}`);
  ok(`${scheme} negative control see-through`, negStd > frostStd + 8,
    `frost=${frostStd.toFixed(2)} neg=${negStd.toFixed(2)}`);

  ok(`${scheme} no page errors`, errors.length === 0, errors.join(' | ').slice(0, 200));
  await ctx.close();
}

console.log(`GLASS-FROST PROBE ${chk.pass}/${chk.total} PASS`);
await browser.close();
if (server) server.close();
process.exit(chk.fails ? 1 : 0);
