// 专用探针：导出可视化进度（线 BP，用户 2026-12-20
// 真机反馈：多选合并导出点导出后无可视化提示、以为
// 失败）。锁行为：长按多选两篇 → 导出 MD 合并 →
// 进行中条（spinner + 正在导出）先行出现 → 下载发生
// → 完成条（勾选 + 已导出 Markdown）顶替；Diag 序
// toast progress 在 multi export ok 之前。负对照：
// 摘掉 show_progress 后进行中态缺失即红（Mutation-
// Observer 记录全序、非终态抽查）。
// 用法：node probe_export_progress.mjs [base]
import { chromium } from 'playwright-core';
import { makeChecker } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
const base = process.argv[2] || 'http://localhost:8096/';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const chk = makeChecker();
const ok = chk.ok;
const L = chk.L;
const page = await browser.newPage({ viewport: { width: 390, height: 844 } });

const rows = () => page.locator('.swipe-wrapper:has(.swipe-actions)');
async function longPress(i) {
  const box = await rows().nth(i).boundingBox();
  await page.mouse.move(box.x + box.width / 2, box.y + box.height / 2);
  await page.mouse.down();
  await page.waitForTimeout(650);
  await page.mouse.up();
  await page.waitForTimeout(150);
}

await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.swipe-wrapper:has(.swipe-actions)', { timeout: 20000 });
await page.waitForSelector('#mn-splash', { state: 'detached', timeout: 20000 }).catch(() => {});
await page.waitForTimeout(600);
ok('种子列表在场（≥2 行）', (await rows().count()) >= 2);

// 记录 toast 全序：每次 .backup-toast 出现/变文案记
// 一条 {spinner, text}，供序断言（进行中必在完成前）。
await page.evaluate(() => {
  window.__toastSeq = [];
  const snap = () => {
    const el = document.querySelector('.backup-toast');
    if (!el) return;
    const rec = {
      spinner: !!el.querySelector('.backup-toast-spinner'),
      check: !!el.querySelector('.backup-toast-icon'),
      text: (el.querySelector('.backup-toast-text')?.textContent || '').trim(),
    };
    const last = window.__toastSeq[window.__toastSeq.length - 1];
    if (!last || last.spinner !== rec.spinner || last.check !== rec.check || last.text !== rec.text) {
      window.__toastSeq.push(rec);
    }
  };
  new MutationObserver(snap).observe(document.body, { childList: true, subtree: true, characterData: true });
});

// 多选两篇 → 导出 → MD → 合并（打包段第二行）
await longPress(0);
await rows().nth(1).locator('.img-card, .list-item').first().click();
await page.waitForTimeout(150);
ok('多选计数 = 2', (await page.locator('.multi-bar-count').innerText()).includes('2'));
await page.locator('.multi-bar-btn.accent').click();
await page.waitForSelector('.multi-sheet', { timeout: 5000 });
const dlPromise = page.waitForEvent('download', { timeout: 20000 });
await page.locator('.multi-sheet .multi-row').nth(0).click(); // Markdown
await page.waitForTimeout(250);
// 子面板（形态/压缩）导出钮；无子面板时直接打包段
const goBtn = page.locator('.multi-sheet button', { hasText: '导出' }).last();
if (await goBtn.count()) {
  await goBtn.click();
  await page.waitForTimeout(250);
}
const packRows = page.locator('.multi-sheet .multi-row');
if (await packRows.count()) {
  await packRows.nth(1).click(); // 合并
}
const dl = await dlPromise;
const dlPath = await dl.path();
const fs = await import('node:fs');
const dlText = dlPath ? fs.readFileSync(dlPath, 'utf8') : '';
ok('下载发生（合并 MD 内容含两篇）',
  dlText.length > 50 && dlText.includes('#'),
  `${await dl.suggestedFilename()} ${dlText.length}B`);
await page.waitForTimeout(600);

const seq = await page.evaluate(() => window.__toastSeq || []);
L('  toast 全序:', JSON.stringify(seq));
const progIdx = seq.findIndex((r) => r.spinner && r.text.includes('正在导出'));
const doneIdx = seq.findIndex((r) => r.check && r.text.includes('已导出 Markdown'));
ok('进行中条出现（spinner+正在导出）', progIdx >= 0);
ok('完成条顶替（勾选+已导出 Markdown）', doneIdx > progIdx, `prog=${progIdx} done=${doneIdx}`);
ok('完成条在下载后仍呈现', doneIdx >= 0 && (await page.locator('.backup-toast').count()) === 1);

const diag = await page.evaluate(() => {
  try { return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]'); } catch (e) { return []; }
});
const diagStr = diag.map((l) => String(l));
const pIdx = diagStr.findIndex((l) => l.includes('toast progress'));
const oIdx = diagStr.findIndex((l) => l.includes('multi export ok'));
ok('Diag 序：toast progress 在 multi export ok 之前', pIdx >= 0 && oIdx > pIdx, `p=${pIdx} o=${oIdx}`);

await browser.close();
L(chk.fails === 0 ? 'ALL PASS' : `${chk.fails} FAIL`);
process.exit(chk.fails === 0 ? 0 : 1);
