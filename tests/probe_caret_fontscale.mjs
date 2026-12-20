// 探针（线 BM）：Web 光标高度随字号缩放——经设置页真实
// 路径切小/中/大三档，量折叠选区矩形（=光标几何）与正文
// 计算字号，锁行为：三档高度单调、高比≈字号比（容差带）、
// 高/字号比落在行高比带内；深浅两态同景截图存 SHOTDIR。
// Web 原生 contenteditable 光标随根字号缩放（settings::
// font_px 写根字号、正文 1rem），本探针锁该行为不回退为
// 定值。用法：node probe_caret_fontscale.mjs [base]
import { mkdirSync } from 'node:fs';
import { homedir } from 'node:os';
import { baseArg, makeChecker, launchBrowser, mobilePage, waitSplash, zipStore } from './lib/harness.mjs';
const base = baseArg();
const SHOTDIR = process.env.SHOTDIR || `${homedir()}/workspace/your_files/caret-fontscale-20261220`;
mkdirSync(SHOTDIR, { recursive: true });
const browser = await launchBrowser();
const { ok, done } = makeChecker();

const ts = new Date().toISOString();
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: ts, memos: [
    { id: 'cf-font', title: '光标字号探针', pinned: false, createdAt: ts, updatedAt: ts,
      doc: [para('cf-1', '光标字号量测 abcdef'), para('cf-2', '第二行对照文本 ghijkl')] },
  ], avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

async function importFixture(page) {
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 20000 });
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 8000 });
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
  await page.setInputFiles('#file-import', { name: 'caret_fontscale.zip', mimeType: 'application/zip', buffer: fixtureZip });
  await page.waitForSelector('.backup-modal', { timeout: 8000 });
  await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
  await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
}

async function setFontSize(page, label) {
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 20000 });
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 8000 });
  await page.click(`.seg-btn:has-text("${label}")`);
  await page.waitForTimeout(350);
  return page.evaluate(() => parseFloat(getComputedStyle(document.documentElement).fontSize));
}

async function measureCaret(page) {
  await page.goto(base + '?open=cf-font', { waitUntil: 'load' });
  await page.waitForSelector('[data-bid="cf-1"]', { timeout: 15000 });
  await waitSplash(page, { anim: true });
  await page.click('[data-bid="cf-1"]');
  await page.waitForTimeout(250);
  const m = await page.evaluate(() => {
    const el = document.querySelector('[data-bid="cf-1"]');
    el.focus();
    const walker = document.createTreeWalker(el, NodeFilter.SHOW_TEXT);
    const n = walker.nextNode();
    const r = document.createRange();
    r.setStart(n, 4);
    r.collapse(true);
    const s = window.getSelection();
    s.removeAllRanges();
    s.addRange(r);
    const rects = [...r.getClientRects()];
    const b = r.getBoundingClientRect();
    const cs = getComputedStyle(el);
    return {
      nRects: rects.length,
      h: Math.round(b.height * 10) / 10,
      rect: { x: b.x, y: b.y, h: b.height },
      fs: parseFloat(cs.fontSize),
      lh: parseFloat(cs.lineHeight),
      rootFs: parseFloat(getComputedStyle(document.documentElement).fontSize),
      collapsed: s.isCollapsed,
    };
  });
  // 真键复位光标闪烁相位至可见段，截图同景可
  // 见光标本体（evaluate 直设选区截图常落熄灭段）。
  await page.keyboard.press('ArrowRight');
  await page.keyboard.press('ArrowLeft');
  await page.waitForTimeout(30);
  return m;
}

const SIZES = [['small', '小'], ['medium', '中'], ['large', '大']];
for (const scheme of ['light', 'dark']) {
  const { ctx, page } = await mobilePage(browser, { ctx: { colorScheme: scheme }, pageerror: 'log200' });
  await importFixture(page);
  const rows = [];
  for (const [key, label] of SIZES) {
    const rootFs = await setFontSize(page, label);
    const m = await measureCaret(page);
    rows.push({ key, label, rootFs, ...m });
    // 同景图：Chromium 无头截图不绘原生光标，以
    // 实测 Range 矩形同位同高叠加量测标（蓝标+
    // 高度注记）成图，断言已在叠加前完成。
    await page.evaluate((r) => {
      const d = document.createElement('div');
      d.id = 'bm-caret-mark';
      d.style.cssText = `position:fixed;left:${r.x}px;top:${r.y}px;width:2px;height:${r.h}px;background:#0a84ff;z-index:9999;pointer-events:none;`;
      const t = document.createElement('div');
      t.textContent = `${Math.round(r.h * 10) / 10}px`;
      t.style.cssText = `position:fixed;left:${r.x + 6}px;top:${r.y - 15}px;font-size:11px;color:#0a84ff;z-index:9999;pointer-events:none;font-family:sans-serif;background:rgba(255,255,255,.75);padding:0 2px;border-radius:2px;`;
      d.appendChild(t);
      document.body.appendChild(d);
    }, m.rect);
    await page.screenshot({ path: `${SHOTDIR}/caret-fontscale-${scheme}-${key}.png` });
    await page.evaluate(() => document.getElementById('bm-caret-mark')?.remove());
    ok(`${scheme} ${key} 光标矩形在场且折叠`, m.nRects >= 1 && m.collapsed && m.h > 0, JSON.stringify(m));
    ok(`${scheme} ${key} 正文计算字号认根字号`, Math.abs(m.fs - rootFs) <= 0.6, JSON.stringify(m));
    const ratio = m.h / m.fs;
    // Chromium 折叠矩形高认字形升降部（≈1.1×字号），
    // 非行高；锁行为认相对关系：比值落在字形带内
    // 且三档比值彼此一致（定值高回归会使比值随档
    // 位漂移并破坏单调）。
    ok(`${scheme} ${key} 光标高/字号比在字形比带内`, ratio >= 0.9 && ratio <= 1.8,
      `ratio=${ratio.toFixed(3)} h=${m.h} fs=${m.fs} lh=${m.lh}`);
  }
  const [s, mid, l] = rows;
  ok(`${scheme} 三档光标高单调随字号`, s.h < mid.h && mid.h < l.h, JSON.stringify(rows.map((r) => r.h)));
  const ratios = rows.map((r) => r.h / r.fs);
  ok(`${scheme} 三档高/字号比彼此一致（漂移 ≤25%）`,
    Math.max(...ratios) / Math.min(...ratios) <= 1.25,
    JSON.stringify(ratios.map((r) => Math.round(r * 1000) / 1000)));
  const hRatio = l.h / s.h;
  const fsRatio = l.fs / s.fs;
  ok(`${scheme} 高比≈字号比（容差 20%）`, Math.abs(hRatio / fsRatio - 1) <= 0.2,
    `hRatio=${hRatio.toFixed(3)} fsRatio=${fsRatio.toFixed(3)}`);
  await ctx.close();
}

await browser.close();
done('RESULT: ALL PASS', (f) => `RESULT: ${f} FAIL`);
