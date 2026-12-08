// 专用探针：列表删除 → 回收页两态模型（feat_web_recycle_bin，
// 改判自旧 U3 8 秒撤销窗探针）。
// 沿革：旧探针锁「8 秒窗到期真删 + 窗口内重载再水化 toast」；
// 删除模型经用户 2026-11-30 定案改为回收页两态后，本探针改锁：
// 用法：node probe_delete_undo.mjs [base]
import { chromium} from 'playwright-core';
import { makeChecker } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
const checker = makeChecker('fail');
const { ok } = checker;
const base = process.argv[2] || 'http://localhost:8096/';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox']});
const L = (...a) => console.log(...a);

const ctx = await browser.newContext({ viewport: { width: 393, height: 852}, hasTouch: true, isMobile: true});
// Diag trace 档（波次2分级）：RECYCLE enter 为流水行，探针显式开 trace 断言
await ctx.addInitScript(() => localStorage.setItem('moment_diag_trace_v1', '1'));
const page = await ctx.newPage();
const cdp = await ctx.newCDPSession(page);
const touch = (type, x, y) => cdp.send('Input.dispatchTouchEvent', {
type, touchPoints: type === 'touchEnd' || type === 'touchCancel'? []: [{ x, y, id: 1}],
});
await page.goto(base, { waitUntil: 'load'});
await page.waitForSelector('.list-item', { timeout: 30000});
// 就绪门（2026-12-06 普查补全，定因见
// docs/reports/probe_drift_rootfix_20261206.md）：原固定
// 1000ms 后即以 CDP 触摸串左滑删除，落在 #mn-splash 覆
// 盖窗内时触点被覆盖层吞（与 card_menu ② 同根）。整替
await page.waitForFunction(
  () => {
    const r = document.querySelector('#editor-root');
    return !document.getElementById('mn-splash') && (!r || r.getAnimations().length === 0);
  },
  null,
  { timeout: 15000, polling: 100 }
).catch(() => {});

const diagLines = () => page.evaluate(() => {
try { return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]');} catch (e) { return [];}
});
const diagHas = async (substr, tries = 24) => {
for (let i = 0; i < tries; i++) {
const lines = await diagLines();
if (lines.some((l) => String(l).includes(substr))) return true;
await page.waitForTimeout(500);
}
return false;
};
// 跨启落定锁（2026-12-08，dualwatch 同类）：重载后目标行
// 计数须相对重载前递增，旧行残留不算本启落定。
const diagCount = async (substr) => (await diagLines()).filter((l) => String(l).includes(substr)).length;
const diagInc = async (substr, before, tries = 24) => {
for (let i = 0; i < tries; i++) {
if ((await diagCount(substr)) > before) return true;
await page.waitForTimeout(500);
}
return false;
};
const rowByTitle = (title) => page.locator('.swipe-wrapper', { hasText: title});
// 左滑走 CDP 真实触摸串（pointer→touch→兼容回声全程）：
// 合成鼠标拖拽的尾随 click 会把刚打开的动作层收起（鼠标
// 无 touchmove preventDefault 等价物），不代表触摸口径。
const swipeDelete = async (title) => {
const row = rowByTitle(title).first();
const card = row.locator('.list-item,.img-card').first();
const box = await card.boundingBox();
const cy = box.y + box.height / 2;
const sx = box.x + box.width - 40;
await touch('touchStart', sx, cy);
for (let dx = -20; dx >= -150; dx -= 15) {
await touch('touchMove', sx + dx, cy);
await page.waitForTimeout(30);
}
await touch('touchEnd', sx - 150, cy);
await page.waitForTimeout(500);
await row.locator('.act-del').click();
await page.waitForTimeout(600);
};

// ① 删除 → toast（纯反馈 + 快捷撤销）
await swipeDelete('装修踩坑清单');
ok('① 删除后行消失', (await rowByTitle('装修踩坑清单').count()) === 0);
const toast = page.locator('.backup-toast.has-action');
ok('① 撤销 toast 出现', (await toast.count()) === 1);
ok('① toast 文案', (await toast.innerText()).includes('备忘已删除'));
ok('① Diag 记软删入回收页', await diagHas('(swipe, recycle bin)'));

// ② 撤销恢复（回收页恢复同核心）
await toast.locator('.undo-toast-btn').click();
await page.waitForTimeout(600);
ok('② 撤销后行恢复', (await rowByTitle('装修踩坑清单').count()) === 1);
ok('② toast 消失', (await page.locator('.backup-toast.has-action').count()) === 0);
ok('② Diag 记 recycle restore', await diagHas('recycle restore id='));

// ③ 再删 → 过呈现期：toast 收起但零定删（负对照）
await swipeDelete('装修踩坑清单');
ok('③ 再删后行消失', (await rowByTitle('装修踩坑清单').count()) === 0);
await page.waitForTimeout(9500);
ok('③ 呈现期后 toast 自行收起', (await page.locator('.backup-toast.has-action').count()) === 0);
{
const lines = await diagLines();
ok('③ 负对照：无定删 Diag',!lines.some((l) => String(l).includes('(purge, recycle bin)') || String(l).includes('expired')));
ok('③ 负对照：无到期/再水化旧行',!lines.some((l) => String(l).includes('rehydrated')));
}
const holdsBefore = await diagCount('recycle bin holds 1 memos on load');
await page.reload({ waitUntil: 'load'});
await page.waitForSelector('.list-item', { timeout: 30000});
// 就绪门：等本启 holds 落账 + 开屏卸载再判隐藏（旧版
// 固定 1000ms 可能落在种子列表未被持久态替换的窗口，
// 行短暂在场误红——2026-12-08 存量红定因）。
const holdsInc = await diagInc('recycle bin holds 1 memos on load', holdsBefore);
await page.waitForFunction(() => !document.getElementById('mn-splash'), null, { timeout: 15000, polling: 100 }).catch(() => {});
ok('③ 重载后行仍隐藏（在回收页、非真删）', (await rowByTitle('装修踩坑清单').count()) === 0);
ok('③ Diag 本启新增 recycle bin holds 行', holdsInc);

// ④ 设置页入口（带计数）→ 回收页 → 多选恢复
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.backup-card', { timeout: 10000});
await page.waitForTimeout(600);
const recycleRow = page.locator('.set-row', { hasText: '回收页'});
ok('④ 设置页回收行在场', (await recycleRow.count()) === 1);
ok('④ 回收行带计数 1', (await recycleRow.first().innerText()).includes('1'));
await recycleRow.first().click();
await page.waitForSelector('.recycle-row', { timeout: 10000});
await page.waitForTimeout(500);
ok('④ 回收页行在场', (await page.locator('.recycle-row', { hasText: '装修踩坑清单'}).count()) === 1);
const rowText = await page.locator('.recycle-row').first().innerText();
ok('④ 行 meta 带删除时间与块数', rowText.includes('删除') && rowText.includes('个块'), rowText.replace(/\n/g, ' '));
ok('④ Diag 记 RECYCLE enter', await diagHas('RECYCLE enter n=1'));
// 多选恢复：铅笔 → 勾选行 → 底部恢复钮。
await page.locator('.editor-fab.right').click();
await page.waitForTimeout(400);
await page.locator('.recycle-row').first().click();
await page.waitForTimeout(300);
await page.locator('.recycle-action-btn.restore').click();
await page.waitForTimeout(700);
ok('④ Diag 记 restore_batch', await diagHas('RECYCLE restore_batch n=1'));
// 返回设置 → 返回列表 → 行恢复。
await page.locator('.editor-fab.left').click();
await page.waitForTimeout(700);
await page.locator('.editor-fab.left').click();
await page.waitForTimeout(900);
ok('④ 恢复后列表行回位', (await rowByTitle('装修踩坑清单').count()) === 1);

await browser.close();
L(checker.fails === 0? 'ALL PASS': `${checker.fails} FAILURES`);
process.exit(checker.fails === 0? 0: 1);
