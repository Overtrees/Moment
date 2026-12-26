// 专用探针：手势可发现性（批 12 P-U1）。
//  ① 种子「使用指南」备忘在列表可见，打开后正文含左滑/
//     长按/斜杠/双栏各节标题；
//  ② 编辑器首次提示：首次打开编辑器时 .gesture-hint 在场，
// 用法：node probe_gestures.mjs [base]
import { chromium } from 'playwright-core';
import { makeChecker } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
const base = process.argv[2] || 'http://localhost:8096/';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });

const chk = makeChecker();
const ok = chk.ok;
const L = chk.L;


const ctx = await browser.newContext({ viewport: { width: 393, height: 852 } });
await ctx.addInitScript(() => localStorage.setItem('moment_diag_trace_v1', '1')); // Diag trace 档：本探针断言流水行（hint dismissed/gestures enter），显式开 trace
const page = await ctx.newPage();
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 30000 });
await page.waitForTimeout(800);

const diagHas = async (substr, tries = 20) => {
  for (let i = 0; i < tries; i++) {
    const lines = await page.evaluate(() => {
      try { return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]'); } catch (e) { return []; }
    });
    if (lines.some((l) => String(l).includes(substr))) return true;
    await page.waitForTimeout(500);
  }
  return false;
};

// ① 使用指南种子
const guideRow = page.locator('.swipe-wrapper', { hasText: '使用指南' });
ok('① 使用指南在列表可见', (await guideRow.count()) >= 1);
await guideRow.first().locator('.item-title-text').click();
await page.waitForSelector('.editor-stage', { timeout: 10000 });
await page.waitForTimeout(1000);
const bodyText = await page.locator('.detail').innerText();
for (const sec of ['左滑一行', '长按拖拽排序', '斜杠插入', '双栏', '搜索与备份']) {
  ok(`① 指南含「${sec}」节`, bodyText.includes(sec));
}
ok('① 指南含可试手势的待办行', bodyText.includes('试一试：长按这行'));
ok('① 指南含多选试行条（dg13）', bodyText.includes('试一试：长按列表里任意一篇备忘进入多选'));

// ② 编辑器首次提示（首次打开编辑器即本次）
const hint = page.locator('.gesture-hint');
ok('② 首次提示在场', (await hint.count()) === 1);
ok('② 提示文案含长按与斜杠', (await hint.innerText()).includes('长按块可拖拽排序'));
await hint.locator('button').click();
await page.waitForTimeout(500);
ok('② 点知道后消失', (await page.locator('.gesture-hint').count()) === 0);
ok('② 一次性标记落盘', await page.evaluate(() => localStorage.getItem('moment_hint_editor_v1') === '1'));
ok('② Diag 记 dismissed', await diagHas('editor gesture hint dismissed'));
await page.click('.editor-fab.left');
await page.waitForTimeout(1000);
await page.locator('.swipe-wrapper', { hasText: '使用指南' }).first().locator('.item-title-text').click();
await page.waitForSelector('.editor-stage', { timeout: 10000 });
await page.waitForTimeout(800);
ok('② 再次打开不再提示', (await page.locator('.gesture-hint').count()) === 0);
await page.click('.editor-fab.left');
await page.waitForTimeout(1000);

// ③ 设置页手势速览
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.backup-card', { timeout: 10000 });
await page.waitForTimeout(600);
const grow = page.locator('.set-row', { hasText: '手势速览' });
ok('③ 设置页有手势速览行', (await grow.count()) === 1);
await grow.first().click();
await page.waitForTimeout(900);
ok('③ 速览页 7 行', (await page.locator('.gesture-row').count()) === 7);
const gtext = await page.locator('.backup-card').innerText();
for (const n of ['左滑列表行', '长按多选', '长按拖拽', '长按换头像', '斜杠命令', '双栏编辑', '快速搜索']) {
  ok(`③ 速览含「${n}」`, gtext.includes(n));
}
const rowNames = await page.locator('.gesture-row .gesture-name').allInnerTexts();
ok('③ 头像行序位（长按拖拽 < 长按换头像 < 斜杠命令）',
  rowNames.indexOf('长按拖拽') >= 0
  && rowNames.indexOf('长按换头像') > rowNames.indexOf('长按拖拽')
  && rowNames.indexOf('斜杠命令') > rowNames.indexOf('长按换头像'),
  rowNames.join('/'));
ok('③ 头像行说明为双处合并口径', gtext.includes('首页头像与编辑页标题头像'));
ok('③ Diag 记 gestures enter', await diagHas('gestures enter slideIn'));
await page.click('.editor-fab.left');
await page.waitForTimeout(900);
ok('③ 返回回设置页', (await page.locator('.set-row', { hasText: '手势速览' }).count()) === 1);

// ④ 设置页使用指南行 → 指南页三组目录（Web 形态）
const guideSetRow = page.locator('.set-row', { hasText: '使用指南' });
ok('④ 设置页有使用指南行', (await guideSetRow.count()) === 1);
await guideSetRow.first().click();
await page.waitForTimeout(900);
ok('④ 指南页打开（三组）', (await page.locator('.guide-group').count()) === 3);
const guideText = await page.locator('.page-content').innerText();
for (const g of ['编辑与排版', '数据与扩展', '快捷与手势']) {
  ok(`④ 指南含「${g}」组`, guideText.includes(g));
}
ok('④ 指南行数 14（七节+手势七行）',
  (await page.locator('.guide-row').count()) === 14,
  String(await page.locator('.guide-row').count()));
ok('④ 扩展节如实 Web 形态（插件商店/无配对/界面操控不可用）',
  guideText.includes('插件商店') && guideText.includes('无配对')
  && guideText.includes('界面操控') && guideText.includes('Web 不提供'));
ok('④ Diag 记 guide enter src=settings',
  await diagHas('guide enter src=settings'));
// compact 单列：首组前两行上下堆叠
const compactBoxes = await page.locator('.guide-group').first()
  .locator('.guide-row').evaluateAll((els) => els.slice(0, 2)
    .map((e) => { const r = e.getBoundingClientRect(); return { x: r.x, y: r.y }; }));
ok('④ compact 单列堆叠', compactBoxes.length === 2
  && Math.abs(compactBoxes[0].x - compactBoxes[1].x) < 2
  && compactBoxes[1].y > compactBoxes[0].y, JSON.stringify(compactBoxes));
// 宽屏双列：首组前两行同排
await page.setViewportSize({ width: 1024, height: 800 });
await page.waitForTimeout(600);
const wideBoxes = await page.locator('.guide-group').first()
  .locator('.guide-row').evaluateAll((els) => els.slice(0, 2)
    .map((e) => { const r = e.getBoundingClientRect(); return { x: r.x, y: r.y }; }));
ok('④ 宽屏双列同排', wideBoxes.length === 2
  && Math.abs(wideBoxes[0].y - wideBoxes[1].y) < 2
  && wideBoxes[1].x > wideBoxes[0].x, JSON.stringify(wideBoxes));
await page.setViewportSize({ width: 393, height: 852 });
await page.waitForTimeout(400);
await page.click('.editor-fab.left');
await page.waitForTimeout(900);
ok('④ 指南返回回设置页',
  (await page.locator('.set-row', { hasText: '使用指南' }).count()) === 1);
await page.click('.editor-fab.left');
await page.waitForTimeout(900);

// ⑤ 编辑页导出面内容卡行 + 分享/剪贴板回落
await page.locator('.swipe-wrapper', { hasText: '使用指南' })
  .first().locator('.item-title-text').click();
await page.waitForSelector('.editor-stage', { timeout: 10000 });
await page.waitForTimeout(800);
const openExport = async () => {
  await page.click('.editor-fab.right');
  await page.waitForSelector('.editor-menu-panel', { timeout: 8000 });
  await page.locator('.editor-menu-panel .menu-item', { hasText: /导出|Export/ })
    .first().click();
  await page.waitForSelector('.editor-export-panel', { timeout: 8000 });
  await page.waitForTimeout(400);
};
await openExport();
const cardRow = page.locator('[data-export-format="card"]');
ok('⑤ 导出面内容卡行在位', (await cardRow.count()) === 1);
ok('⑤ 内容卡行描述「让这一刻被看见」',
  (await cardRow.innerText()).includes('让这一刻被看见'));
// canShare 通过 → navigator.share 纯文本（标题+摘要+来源）
await page.evaluate(() => {
  window.__cardShare = null;
  Object.defineProperty(navigator, 'canShare', {
    configurable: true, value: () => true,
  });
  Object.defineProperty(navigator, 'share', {
    configurable: true,
    value: (data) => { window.__cardShare = data; return Promise.resolve(); },
  });
});
await cardRow.click();
await page.waitForTimeout(700);
const shared = await page.evaluate(() => window.__cardShare);
ok('⑤ 内容卡走 navigator.share', !!shared && typeof shared.text === 'string',
  JSON.stringify(shared));
ok('⑤ 分享文本含标题+来源「来自 Moment」',
  !!shared && shared.text.includes('使用指南')
  && shared.text.includes('来自 Moment'));
ok('⑤ Diag 记 export card shared src=export',
  await diagHas('export card shared src=export'));
// canShare 不过 → 回落复制剪贴板 + 提示
await openExport();
await page.evaluate(() => {
  window.__cardCopy = null;
  Object.defineProperty(navigator, 'canShare', {
    configurable: true, value: () => false,
  });
  Object.defineProperty(navigator, 'clipboard', {
    configurable: true,
    value: { writeText: (t) => { window.__cardCopy = t; return Promise.resolve(); } },
  });
});
await page.locator('[data-export-format="card"]').click();
await page.waitForTimeout(700);
const copied = await page.evaluate(() => window.__cardCopy);
ok('⑤ canShare 不过回落复制剪贴板',
  typeof copied === 'string' && copied.includes('来自 Moment'),
  JSON.stringify(copied));
ok('⑤ 复制提示在场',
  (await page.locator('.backup-toast').innerText().catch(() => ''))
    .includes('内容卡已复制'));
ok('⑤ Diag 记 export card copied src=export',
  await diagHas('export card copied src=export'));

await browser.close();
L(chk.fails === 0 ? 'ALL PASS' : `${chk.fails} FAILURES`);
process.exit(chk.fails === 0 ? 0 : 1);
