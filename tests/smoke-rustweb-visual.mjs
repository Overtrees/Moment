// Rust Web 视觉度量冒烟：把原版关键度量逐项量出来断言（头像 72 /
// 搜索胶囊 66 / 行圆角 32 / fab 46 / 标题胶囊 66 / 菜单 246 /
// 待办勾选圈 22 / 图片块左右缩进已退役(ml 0) / 斜杠行 48 / 设置页顶距 安全区+81）
import { chromium } from 'playwright-core';
import { fileURLToPath } from 'node:url';

const fixture = (name) => fileURLToPath(new URL('./fixtures/' + name, import.meta.url));

const url = process.argv[2] || 'http://localhost:8096/';
const exe = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true, acceptDownloads: true });
const page = await ctx.newPage();
const errors = [];
page.on('pageerror', (e) => errors.push(String(e)));
const ok = (name, cond, val) => console.log((cond ? '✓ ' : '✗ ') + name + (val !== undefined ? ' = ' + val : ''));
const near = (a, b, tol = 1.5) => Math.abs(a - b) <= tol;

await page.goto(url, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });

// —— 列表页 ——
const avatarBox = await page.$eval('h1.page-title > *', (e) => { const r = e.getBoundingClientRect(); return { w: r.width, h: r.height }; });
ok('avatar 72x72', near(avatarBox.w, 72) && near(avatarBox.h, 72), `${avatarBox.w}x${avatarBox.h}`);
const triggerH = await page.$eval('.glass-search-trigger', (e) => e.getBoundingClientRect().height);
ok('search trigger height 66', near(triggerH, 66), triggerH);
const sh = await page.$eval('.section-header', (e) => { const cs = getComputedStyle(e); return { fs: cs.fontSize, fw: cs.fontWeight }; });
ok('section-header 14px/700', sh.fs === '14px' && sh.fw === '700', JSON.stringify(sh));
const rowRadius = await page.$eval('.list-item', (e) => getComputedStyle(e).borderRadius);
ok('list row radius 32', rowRadius === '32px', rowRadius);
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
ok('settings content padding-top calc(safe 0 + 81)', padTop === '81px', padTop);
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
ok('editor fab 46x46', near(fabBox.w, 46) && near(fabBox.h, 46), `${fabBox.w}x${fabBox.h}`);
const capsuleH = await page.$eval('.editor-title-capsule', (e) => e.getBoundingClientRect().height);
ok('title capsule height 66', near(capsuleH, 66), capsuleH);
const atomicMl = await page.$eval('.detail .atomic', (e) => getComputedStyle(e).marginLeft);
ok('attachment atomic full-bleed (margin-left 0)', atomicMl === '0px', atomicMl);
const bodyCs = await page.$eval('.editor-body', (e) => { const cs = getComputedStyle(e); return { fs: cs.fontSize, lh: cs.lineHeight }; });
ok('editor body 16px/28px', bodyCs.fs === '16px' && bodyCs.lh === '28px', JSON.stringify(bodyCs));

// 待办勾选圈：把首个段落转待办后量 ::before
await page.click('.editor-fab.left');
await page.waitForSelector('.list-item', { timeout: 8000 });
await page.click('.list-item:has-text("检索样例") .item-title-text');
await page.waitForSelector('.detail .ed-line', { timeout: 8000 });
const titleFs = await page.$eval('.editor-title-input', (e) => getComputedStyle(e).fontSize);
ok('title input 14px (short title)', titleFs === '14px', titleFs);
await page.click('.detail .ed-line >> nth=0');
await page.keyboard.press('End');
await page.keyboard.press('Enter');
await page.keyboard.type('/');
await page.waitForSelector('.slash-panel .slash-row', { timeout: 8000 });
const slashW = await page.$eval('.slash-panel', (e) => e.getBoundingClientRect().width);
ok('slash panel width 360 (原版公式 min(360, vw-24))', near(slashW, 360), slashW);
const rowH = await page.$eval('.slash-panel .slash-row', (e) => e.getBoundingClientRect().height);
ok('slash row height >= 48', rowH >= 47.5, rowH);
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
const cb = await page.$eval('.todo-checkbox', (e) => { const cs = getComputedStyle(e, '::before'); return { w: cs.width, br: cs.borderRadius }; });
ok('todo checkbox ::before 22px circle', cb.w === '22px' && cb.br === '50%', JSON.stringify(cb));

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
ok('bg sheet floats 14px above bottom', near(sheetGap, 14, 2), sheetGap);

console.log('ERRORS:', errors.length ? errors.join(' | ') : 'none');
await browser.close();
