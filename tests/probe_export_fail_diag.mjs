// 专用探针：Web PDF/导出失败决策支（诊断残 gap S3，
// plan_diag_gap_bridge_web_dd211_20261206 §三 S3）。
// 受控激发并断言 Diag（localStorage moment_diag_v1）：
//  ① 负对照：成功开窗写入路径不得出现 blocked/gone/
// 用法：node probe_export_fail_diag.mjs [baseURL]
import { chromium } from 'playwright-core';
import { makeChecker } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
const checker = makeChecker('fail');
const { ok } = checker;

const base = process.argv[2] || 'http://localhost:8096/';
const L = (...a) => console.log(...a);

const diagLines = (page) => page.evaluate(() => {
  try {
    const raw = localStorage.getItem('moment_diag_v1') || '[]';
    const v = JSON.parse(raw);
    return Array.isArray(v) ? v.map(String) : String(v).split('\n');
  } catch { return []; }
});
async function waitDiag(page, pred, timeout = 20000) {
  const t0 = Date.now();
  while (Date.now() - t0 < timeout) {
    const lines = await diagLines(page);
    if (pred(lines)) return lines;
    await page.waitForTimeout(250);
  }
  return diagLines(page);
}

const FAIL_EDIT = [
  'export pdf blocked by popup blocker',
  'export pdf window gone before write',
  'export pdf collect failed, window closed',
];

const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const rows = (page) => page.locator('.swipe-wrapper:has(.swipe-actions)');

async function readyHome(page) {
  await page.addInitScript(() => {
    try { localStorage.setItem('moment_hint_editor_v1', '1'); } catch (e) {}
  });
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.swipe-wrapper:has(.swipe-actions)', { timeout: 30000 });
  await page.waitForSelector('#mn-splash', { state: 'detached', timeout: 20000 }).catch(() => {});
  await page.waitForTimeout(600);
}

async function openEditorExportPdf(page) {
  await rows(page).nth(0).locator('.img-card, .list-item').first().click();
  await page.waitForSelector('.editor-fab.right', { timeout: 15000 });
  await page.waitForFunction(
    () => !document.getElementById('mn-splash') && (!document.querySelector('#editor-root') || document.querySelector('#editor-root').getAnimations().length === 0),
    null,
    { timeout: 15000, polling: 100 },
  ).catch(() => {});
  await page.click('.editor-fab.right');
  await page.waitForSelector('.editor-menu-panel', { timeout: 8000 });
  await page.locator('.editor-menu-panel .menu-item', { hasText: /导出|Export/ }).first().click();
  await page.waitForSelector('.editor-export-panel', { timeout: 8000 });
  await page.waitForTimeout(400);
  await page.click('[data-export-format="pdf"]');
}

async function backToList(page) {
  const back = page.locator('.editor-fab.left').first();
  if (await back.count()) {
    await back.click().catch(() => {});
    await page.waitForSelector('.swipe-wrapper:has(.swipe-actions)', { timeout: 15000 }).catch(() => {});
    await page.waitForTimeout(400);
  } else {
    await page.goto(base, { waitUntil: 'load' });
    await readyHome(page);
  }
}

async function longPressRow(page, i) {
  const box = await rows(page).nth(i).boundingBox();
  if (!box) throw new Error('no row box ' + i);
  await page.mouse.move(box.x + box.width / 2, box.y + box.height / 2);
  await page.mouse.down();
  await page.waitForTimeout(700);
  await page.mouse.up();
  await page.waitForTimeout(150);
}

async function multiExportPdf(page) {
  await longPressRow(page, 0);
  await page.waitForSelector('.multi-bar', { timeout: 8000 });
  // 再勾第二行，走 merge 包（PDF 禁用 zip）
  if (await rows(page).count() > 1) {
    await rows(page).nth(1).locator('.img-card, .list-item').first().click();
    await page.waitForTimeout(120);
  }
  await page.locator('.multi-bar-btn.accent').click();
  await page.waitForSelector('.multi-sheet', { timeout: 5000 });
  await page.locator('.multi-sheet .multi-row').nth(2).click(); // PDF
  await page.waitForTimeout(200);
  // stage2：merge（zip 对 pdf disabled）
  const stageRows = page.locator('.multi-sheet .multi-row');
  const n = await stageRows.count();
  if (n >= 1) {
    // 点未 disabled 的 merge 行
    const merge = page.locator('.multi-sheet .multi-row:not([disabled])').last();
    await merge.click();
  }
}

// ---------- ① 负对照：成功 PDF 不得出失败前缀 ----------
{
  L('--- NEG editor pdf success ---');
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
  await ctx.addInitScript(() => localStorage.setItem('moment_diag_trace_v1', '1')); // Diag trace 档：本探针断言流水行（IMGPAGE/CENSUS/SPLASH 等），显式开 trace
  const page = await ctx.newPage();
  await page.addInitScript(() => {
    window.__seq = [];
    window.open = () => {
      window.__seq.push('open');
      return {
        closed: false,
        focus() {},
        print() { window.__seq.push('print'); },
        document: {
          open() { window.__seq.push('doc.open'); },
          write() { window.__seq.push('write'); },
          close() { window.__seq.push('doc.close'); },
          images: [],
        },
      };
    };
  });
  await readyHome(page);
  const before = await diagLines(page);
  await openEditorExportPdf(page);
  const lines = await waitDiag(page, (l) =>
    l.some((x) => x.includes('export pdf window opened') || x.includes('export pdf doc') || x.includes('export pdf blocked')),
  20000);
  const fresh = lines.filter((x) => !before.includes(x));
  ok('NEG 成功路径无编辑页失败前缀', !FAIL_EDIT.some((p) => fresh.some((x) => x.includes(p))),
    fresh.filter((x) => FAIL_EDIT.some((p) => x.includes(p))).join(' | '));
  ok('NEG 成功路径见到开窗或 doc 行',
    fresh.some((x) => x.includes('export pdf window opened') || x.includes('export pdf doc')),
    fresh.filter((x) => x.includes('export pdf')).join(' | '));
  await ctx.close();
}

// ---------- ② 编辑页 popup blocked ----------
{
  L('--- POS editor pdf blocked ---');
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
  await ctx.addInitScript(() => localStorage.setItem('moment_diag_trace_v1', '1')); // Diag trace 档：本探针断言流水行（IMGPAGE/CENSUS/SPLASH 等），显式开 trace
  const page = await ctx.newPage();
  await page.addInitScript(() => { window.open = () => null; });
  await readyHome(page);
  const before = await diagLines(page);
  await openEditorExportPdf(page);
  const lines = await waitDiag(page, (l) => l.some((x) => x.includes('export pdf blocked by popup blocker')), 20000);
  const fresh = lines.filter((x) => !before.includes(x));
  ok('编辑页 blocked 记行', fresh.some((x) => x.includes('export pdf blocked by popup blocker')),
    fresh.filter((x) => x.includes('export pdf')).join(' | '));
  ok('编辑页 blocked 负对照：无 gone/collect',
    !fresh.some((x) => x.includes('window gone before write') || x.includes('collect failed')),
    fresh.filter((x) => x.includes('export pdf')).join(' | '));
  await ctx.close();
}

// ---------- ③ 编辑页 window gone before write ----------
{
  L('--- POS editor pdf window gone ---');
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
  await ctx.addInitScript(() => localStorage.setItem('moment_diag_trace_v1', '1')); // Diag trace 档：本探针断言流水行（IMGPAGE/CENSUS/SPLASH 等），显式开 trace
  const page = await ctx.newPage();
  await page.addInitScript(() => {
    window.open = () => ({
      closed: true,
      focus() {},
      print() {},
      document: { open() {}, write() {}, close() {}, images: [] },
    });
  });
  await readyHome(page);
  const before = await diagLines(page);
  await openEditorExportPdf(page);
  const lines = await waitDiag(page, (l) =>
    l.some((x) => x.includes('export pdf window gone before write') || x.includes('export pdf blocked') || x.includes('collect failed')),
  25000);
  const fresh = lines.filter((x) => !before.includes(x));
  ok('编辑页 window gone 记行', fresh.some((x) => x.includes('export pdf window gone before write')),
    fresh.filter((x) => x.includes('export pdf')).join(' | '));
  ok('编辑页 gone 负对照：无 blocked',
    !fresh.some((x) => x.includes('export pdf blocked by popup blocker')),
    fresh.filter((x) => x.includes('export pdf')).join(' | '));
  await ctx.close();
}

// ---------- ④ 多选 PDF blocked / gone ----------
{
  L('--- POS multi pdf blocked ---');
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
  await ctx.addInitScript(() => localStorage.setItem('moment_diag_trace_v1', '1')); // Diag trace 档：本探针断言流水行（IMGPAGE/CENSUS/SPLASH 等），显式开 trace
  const page = await ctx.newPage();
  await page.addInitScript(() => { window.open = () => null; });
  await readyHome(page);
  const before = await diagLines(page);
  await multiExportPdf(page);
  const lines = await waitDiag(page, (l) => l.some((x) => x.includes('multi export pdf blocked by popup blocker')), 20000);
  const fresh = lines.filter((x) => !before.includes(x));
  ok('多选 blocked 记行', fresh.some((x) => x.includes('multi export pdf blocked by popup blocker')),
    fresh.filter((x) => x.includes('multi export')).join(' | '));
  await ctx.close();
}
{
  L('--- POS multi pdf window gone ---');
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
  await ctx.addInitScript(() => localStorage.setItem('moment_diag_trace_v1', '1')); // Diag trace 档：本探针断言流水行（IMGPAGE/CENSUS/SPLASH 等），显式开 trace
  const page = await ctx.newPage();
  await page.addInitScript(() => {
    window.open = () => ({
      closed: true,
      focus() {},
      print() {},
      document: { open() {}, write() {}, close() {}, images: [] },
    });
  });
  await readyHome(page);
  const before = await diagLines(page);
  await multiExportPdf(page);
  const lines = await waitDiag(page, (l) =>
    l.some((x) => x.includes('multi export pdf window gone before write') || x.includes('multi export pdf blocked')),
  25000);
  const fresh = lines.filter((x) => !before.includes(x));
  ok('多选 window gone 记行', fresh.some((x) => x.includes('multi export pdf window gone before write')),
    fresh.filter((x) => x.includes('multi export')).join(' | '));
  ok('多选 gone 负对照：无 blocked',
    !fresh.some((x) => x.includes('multi export pdf blocked by popup blocker')),
    fresh.filter((x) => x.includes('multi export')).join(' | '));
  await ctx.close();
}

// ---------- ⑤ 导出面板：负对照正常关闭；代际弃置尽力激发 ----------
async function openExportPanel(page) {
  await page.click('.editor-fab.right');
  await page.waitForSelector('.editor-menu-panel', { timeout: 8000 });
  await page.locator('.editor-menu-panel .menu-item', { hasText: /导出|Export/ }).first().click();
  await page.waitForSelector('.editor-export-panel', { timeout: 8000 });
}

{
  L('--- NEG export panel normal close ---');
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
  await ctx.addInitScript(() => localStorage.setItem('moment_diag_trace_v1', '1')); // Diag trace 档：本探针断言流水行（IMGPAGE/CENSUS/SPLASH 等），显式开 trace
  const page = await ctx.newPage();
  await readyHome(page);
  await rows(page).nth(0).locator('.img-card, .list-item').first().click();
  await page.waitForSelector('.editor-fab.right', { timeout: 15000 });
  await page.waitForFunction(() => !document.getElementById('mn-splash'), null, { timeout: 15000 }).catch(() => {});
  const before = await diagLines(page);
  await openExportPanel(page);
  await page.waitForTimeout(500); // 等开场落定
  await page.keyboard.press('Escape');
  const lines = await waitDiag(page, (l) => l.some((x) => x.includes('export panel closed')), 8000);
  const fresh = lines.filter((x) => !before.includes(x));
  ok('NEG 正常关闭：export panel closed', fresh.some((x) => x.includes('export panel closed')),
    fresh.filter((x) => x.includes('export')).join(' | '));
  ok('NEG 正常关闭：无 open/close discarded',
    !fresh.some((x) => x.includes('export open discarded') || x.includes('export close discarded')),
    fresh.filter((x) => x.includes('discarded')).join(' | '));
  await ctx.close();
}

{
  L('--- POS export open discarded (race) ---');
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
  await ctx.addInitScript(() => localStorage.setItem('moment_diag_trace_v1', '1')); // Diag trace 档：本探针断言流水行（IMGPAGE/CENSUS/SPLASH 等），显式开 trace
  const page = await ctx.newPage();
  await readyHome(page);
  await rows(page).nth(0).locator('.img-card, .list-item').first().click();
  await page.waitForSelector('.editor-fab.right', { timeout: 15000 });
  await page.waitForFunction(() => !document.getElementById('mn-splash'), null, { timeout: 15000 }).catch(() => {});
  const before = await diagLines(page);
  await openExportPanel(page);
  // 开场双 rAF/150ms 未落定即关，抢代际
  await page.locator('.menu-scrim').last().click({ force: true }).catch(() => page.keyboard.press('Escape'));
  const lines = await waitDiag(page, (l) =>
    l.some((x) => x.includes('export open discarded: stale gen') || x.includes('export panel closed') || x.includes('export close discarded')),
  8000);
  const fresh = lines.filter((x) => !before.includes(x));
  const hitDiscard = fresh.some((x) => x.includes('export open discarded: stale gen'));
  const hitClose = fresh.some((x) => x.includes('export panel closed') || x.includes('export close discarded'));
  ok('开场抢关：discarded 或关闭收敛（尽力）', hitDiscard || hitClose,
    fresh.filter((x) => x.includes('export')).join(' | '));
  if (hitDiscard) L('  (hit export open discarded)');
  await ctx.close();
}

{
  L('--- POS export close discarded (race) ---');
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
  await ctx.addInitScript(() => localStorage.setItem('moment_diag_trace_v1', '1')); // Diag trace 档：本探针断言流水行（IMGPAGE/CENSUS/SPLASH 等），显式开 trace
  const page = await ctx.newPage();
  await readyHome(page);
  await rows(page).nth(0).locator('.img-card, .list-item').first().click();
  await page.waitForSelector('.editor-fab.right', { timeout: 15000 });
  await page.waitForFunction(() => !document.getElementById('mn-splash'), null, { timeout: 15000 }).catch(() => {});
  const before = await diagLines(page);
  await openExportPanel(page);
  await page.waitForTimeout(500);
  // 第一次关启动 220ms 计时；立即再点遮罩重排关闭 → 首回调 stale
  await page.locator('.menu-scrim').last().click({ force: true }).catch(() => page.keyboard.press('Escape'));
  await page.waitForTimeout(30);
  await page.locator('.menu-scrim').last().click({ force: true }).catch(() => page.keyboard.press('Escape'));
  const lines = await waitDiag(page, (l) =>
    l.some((x) => x.includes('export close discarded: stale gen') || x.includes('export panel closed')),
  8000);
  const fresh = lines.filter((x) => !before.includes(x));
  const hitDiscard = fresh.some((x) => x.includes('export close discarded: stale gen'));
  const hitClose = fresh.some((x) => x.includes('export panel closed'));
  ok('关闭重排：close discarded 或 panel closed（尽力）', hitDiscard || hitClose,
    fresh.filter((x) => x.includes('export')).join(' | '));
  if (hitDiscard) L('  (hit export close discarded)');
  await ctx.close();
}

await browser.close();
L(checker.fails === 0 ? 'ALL PASS' : `FAILURES: ${checker.fails}`);
process.exit(checker.fails === 0 ? 0 : 1);
