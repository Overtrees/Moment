// 探针：Web 手机横屏右侧竖栏（用户 2026-12-11 按
// iOS 手机横屏同款，搜索贴键盘按 Web 特性适配）。
// 行为锁：横屏竖栏几何（56 钮/顶 20 右缘 8/间距 14/
// 内容右预留 76/网格 3 列，2026-12-28 贴缘口径）+ 贴键盘胶囊（fixed
// 底部居中、visualViewport 键盘高模拟下底距=键盘
// 高+1）+ 命中/空态 + 负对照（竖屏原地展开、
// 桌面细指针低高窗口退回原地、旧紧凑页眉不现）。
import fs from 'node:fs';
import { serveArg, makeChecker, launchBrowser, mobilePage, waitSplash } from './lib/harness.mjs';
import { webkit } from 'playwright-core';

const { base, server } = await serveArg();
// MOMENT_ENGINE=webkit 走 WebKit 引擎验 Safari 面
// （visualViewport/聚焦缩放），Chromium 不冒充。
const browser = process.env.MOMENT_ENGINE === 'webkit'
  ? await webkit.launch() : await launchBrowser();
const chk = makeChecker();
const ok = chk.ok;
const shot = async (page, name) => {
  if (!process.env.MOMENT_SHOT_DIR) return;
  fs.mkdirSync(process.env.MOMENT_SHOT_DIR, { recursive: true });
  await page.screenshot({ path: `${process.env.MOMENT_SHOT_DIR}/${name}.png` });
};
const open = async (w, h, touch = true) => {
  const { page } = await mobilePage(browser, {
    init: ['hint'],
    ctx: { viewport: { width: w, height: h }, hasTouch: touch },
  });
  page.on('pageerror', (e) => console.log('PAGEERROR', String(e).slice(0, 200)));
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 30000 });
  await waitSplash(page).catch(() => {});
  await page.waitForTimeout(700);
  return page;
};
const geo = (page) => page.evaluate(() => {
  const r = (s) => {
    const e = document.querySelector(s);
    if (!e) return null;
    const b = e.getBoundingClientRect();
    return { x: b.x, y: b.y, w: b.width, h: b.height, right: innerWidth - b.right,
      pos: getComputedStyle(e).position };
  };
  const cont = document.querySelector('.container');
  const cs = getComputedStyle(cont);
  const card = document.querySelector('.container .swipe-wrapper, .container .img-card');
  const cap = document.querySelector('.page-title.compact');
  return {
    avatar: r('.home-avatar-wrap > div, .home-avatar-wrap > img'), trig: r('.glass-search-trigger'),
    panel: r('.glass-search-panel'),
    capsule: cap ? { ...r('.page-title.compact'),
      vis: getComputedStyle(cap).visibility } : null,
    padTop: parseFloat(cs.paddingTop), padRight: parseFloat(cs.paddingRight),
    cols: cs.gridTemplateColumns.split(' ').length,
    colWidths: cs.gridTemplateColumns.split(' ').map((v) => parseFloat(v)),
    cardW: card ? card.getBoundingClientRect().width : 0,
    cardRight: card ? innerWidth - card.getBoundingClientRect().right : 0,
    kbVar: document.documentElement.style.getPropertyValue('--search-kb'),
    coarse: matchMedia('(pointer: coarse)').matches,
  };
});

// ① 手机横屏 874×402：右侧竖栏同 iOS 几何
let page = await open(874, 402);
let g = await geo(page);
ok('① 横屏粗指针媒体命中', g.coarse, JSON.stringify(g));
ok('① 头像右栏顶距 20/右缘 8、径 56',
  Math.abs(g.avatar.y - 20) <= 2 && Math.abs(g.avatar.right - 8) <= 2
    && Math.abs(g.avatar.w - 56) <= 2, JSON.stringify(g.avatar));
ok('① 搜索圆钮同径 56、头像下间距 14、右缘 8',
  Math.abs(g.trig.w - 56) <= 2 && Math.abs(g.trig.h - 56) <= 2
    && Math.abs(g.trig.y - (g.avatar.y + 56 + 14)) <= 2
    && Math.abs(g.trig.right - 8) <= 2, JSON.stringify(g.trig));
ok('① 内容全高顶距 20、右预留 76、网格 3 列',
  Math.abs(g.padTop - 20) <= 2 && Math.abs(g.padRight - 76) <= 2 && g.cols === 3,
  JSON.stringify(g));
// 网格判读：三列列宽逐列同值≈卡宽，截图只显左列
// 是种子分组少条（新建单独/置顶 1 条）右空，非列数
// 未生效（用户 2026-12-11 指图核账）。
ok('① 三列列宽逐列≈卡宽 244（左列独显为分组少条）',
  g.colWidths.length === 3
    && g.colWidths.every((w) => Math.abs(w - g.cardW) <= 2 && w > 200),
  JSON.stringify({ colWidths: g.colWidths, cardW: g.cardW }));
// 「此刻」胶囊同 iOS：静止于顶不显，滚动紧凑后
// 屏幕全宽居中（竖栏预留 90 不计入，中心=874/2）。
ok('① 静止于顶胶囊不显', g.capsule && g.capsule.vis === 'hidden',
  JSON.stringify(g.capsule));
await shot(page, 'web-landscape-home');
await page.evaluate(() => window.scrollTo(0, 160));
await page.waitForTimeout(600);
g = await geo(page);
ok('① 滚动紧凑胶囊屏幕居中（中心=437）',
  g.capsule && g.capsule.vis === 'visible'
    && Math.abs(g.capsule.x + g.capsule.w / 2 - 874 / 2) <= 2,
  JSON.stringify(g.capsule));
await shot(page, 'web-landscape-compact');
// 安全区模拟（刘海在右：inset-right 47、bottom 21）：
// 钮探入安全区右缘恒 8、内容右预留恒 76 不双扣、胶囊中心随
// 安全区偏移至 (874-47)/2。变量间接模拟 env()。
await page.evaluate(() => {
  const s = document.documentElement.style;
  s.setProperty('--rail-safe-right', '47px');
  s.setProperty('--rail-safe-bottom', '21px');
});
await page.waitForTimeout(300);
g = await geo(page);
ok('① 安全区钮贴缘 8/内容预留 76 不双扣',
  Math.abs(g.avatar.right - 8) <= 2 && Math.abs(g.trig.right - 8) <= 2
    && Math.abs(g.padRight - 76) <= 2, JSON.stringify(g));
ok('① 安全区胶囊中心偏移至安全区中心 413.5',
  Math.abs(g.capsule.x + g.capsule.w / 2 - (874 - 47) / 2) <= 2,
  JSON.stringify(g.capsule));
await page.evaluate(() => window.scrollTo(0, 0));
await page.waitForTimeout(600);

// ② 横屏搜索贴键盘胶囊：无键盘时底距 1，模拟
// visualViewport 收缩（软键盘升起）后底距随键盘高
await page.click('.glass-search-trigger');
await page.waitForSelector('.glass-search-panel', { timeout: 8000 });
await page.waitForTimeout(300);
g = await geo(page);
ok('② 胶囊 fixed 底部安全区居中、底距=inset-bottom 21+1、宽≤560',
  g.panel.pos === 'fixed' && Math.abs(402 - (g.panel.y + g.panel.h) - 22) <= 2
    && Math.abs(g.panel.x + g.panel.w / 2 - (874 - 47) / 2) <= 2 && g.panel.w <= 560,
  JSON.stringify(g.panel));
await page.evaluate(() => {
  // 模拟软键盘升起：visualViewport 高收缩 180 并派发 resize
  const vv = window.visualViewport;
  Object.defineProperty(vv, 'height', { get: () => innerHeight - 180, configurable: true });
  vv.dispatchEvent(new Event('resize'));
});
await page.waitForTimeout(300);
g = await geo(page);
ok('② 键盘升起胶囊跟随（底距=键盘高 180+1）',
  Math.abs(402 - (g.panel.y + g.panel.h) - 181) <= 2 && g.kbVar === '180px',
  JSON.stringify({ panel: g.panel, kbVar: g.kbVar }));
await shot(page, 'web-landscape-search-kb');

// ③ 横屏命中/空态，Esc 收起清监听
await page.keyboard.type('使用指南', { delay: 20 });
await page.waitForTimeout(600);
let titles = (await page.locator('.item-title-text, .img-card-title-text').allInnerTexts())
  .map((t) => t.trim());
ok('③ 横屏命中种子篇', titles.includes('使用指南'), titles.join(','));
await page.keyboard.press('Control+a');
await page.keyboard.type('不存在xyz', { delay: 20 });
await page.waitForTimeout(600);
ok('③ 横屏空态', (await page.locator('.empty-state').count()) >= 1);
await page.keyboard.press('Escape');
await page.waitForTimeout(300);
g = await geo(page);
ok('③ Esc 收起回竖栏圆钮、键盘监听清理',
  !g.panel && !!g.trig && g.kbVar === '', JSON.stringify(g));
await page.close();

// ③b 编辑页 852×393（2026-12-28 Web 同构 iOS）：
// 默认真单列、坞横排无 meta、右钮贴缘；开双栏等宽
// 分隔线居中、右栏深滚坞紧凑（认最大值）；关回单列。
page = await open(852, 393);
await page.evaluate(() => {
  const t = [...document.querySelectorAll('.img-card-title-text, .list-item .item-title-text')]
    .find((e) => e.textContent.includes('使用指南'));
  if (t) t.click();
});
await page.waitForSelector('#editor-root .editor-body', { timeout: 8000 });
await page.waitForTimeout(900);
const egeo = () => page.evaluate(() => {
  const body = document.querySelector('#editor-root .editor-body');
  const dock = document.querySelector('.editor-title-dock');
  const fab = document.querySelector('.editor-fab.right');
  const cols = [...document.querySelectorAll('.editor-column')];
  const br = body.getBoundingClientRect();
  return {
    cls: body.className, dockH: dock.getBoundingClientRect().height,
    dockRow: getComputedStyle(dock).flexDirection,
    meta: getComputedStyle(document.querySelector('.editor-title-meta')).display,
    fabRight: innerWidth - fab.getBoundingClientRect().right,
    sbw: document.documentElement.style.getPropertyValue('--mn-sbw'),
    padRight: parseFloat(getComputedStyle(document.querySelector('.editor-pad')).paddingRight),
    bodyCx: br.x + br.width / 2,
    colW: cols.map((c) => c.getBoundingClientRect().width),
    sepX: cols.length === 2
      ? (cols[0].getBoundingClientRect().right + cols[1].getBoundingClientRect().left) / 2 : 0,
    dockScrolled: dock.classList.contains('scrolled'),
  };
});
let eg = await egeo();
ok('③b 横屏默认真单列（非 flow）、坞横排无 meta',
  !eg.cls.includes('is-flow') && !eg.cls.includes('is-independent')
    && eg.dockRow === 'row' && eg.meta === 'none' && eg.dockH <= 80,
  JSON.stringify(eg));
ok('③b 右钮贴缘 8+滚动条宽、正文右扩预留 66+滚动条宽',
  Math.abs(eg.fabRight - 8 - parseFloat(eg.sbw || 0)) <= 2
    && Math.abs(eg.padRight - 66 - parseFloat(eg.sbw || 0)) <= 2,
  JSON.stringify(eg));
await shot(page, 'web-landscape-editor-single');
await page.click('.editor-fab.right');
await page.waitForSelector('.editor-column-mode-toggle', { timeout: 8000 });
await page.$eval('.editor-column-mode-toggle', (e) => e.click());
await page.waitForTimeout(700);
eg = await egeo();
ok('③b 开双栏独立等宽、分隔线居内容中线±2',
  eg.cls.includes('is-independent-scroll')
    && Math.abs(eg.colW[0] - eg.colW[1]) <= 2
    && Math.abs(eg.sepX - eg.bodyCx) <= 2, JSON.stringify(eg));
await shot(page, 'web-landscape-editor-dual');
await page.evaluate(() => {
  document.querySelector('.editor-column[data-editor-column="right"]').scrollTop = 200;
});
await page.waitForTimeout(600);
eg = await egeo();
ok('③b 右栏深滚坞紧凑（认两栏最大值）', eg.dockScrolled, JSON.stringify(eg));
await page.click('.editor-fab.right');
await page.waitForSelector('.editor-column-mode-toggle', { timeout: 8000 });
await page.$eval('.editor-column-mode-toggle', (e) => e.click());
await page.waitForTimeout(700);
eg = await egeo();
ok('③b 关双栏回真单列（非 flow）',
  !eg.cls.includes('is-flow') && !eg.cls.includes('is-independent'),
  JSON.stringify(eg));
await page.close();

// ④ 竖屏负对照：布局逐值不变（头像左上、触发钮
// 右上、容器顶距 46/右距 16 原值）、原地展开、
// --search-kb 不写（用户 2026-12-11 竖向不动）
page = await open(393, 852);
g = await geo(page);
ok('④ 竖屏头像左上原位、触发钮右上、容器原内距',
  g.avatar.x < 60 && g.avatar.y < 60 && g.trig.y < 100
    && Math.abs(g.padTop - 46) <= 2 && Math.abs(g.padRight - 16) <= 2,
  JSON.stringify(g));
ok('④ 竖屏静止于顶胶囊不显', g.capsule && g.capsule.vis === 'hidden',
  JSON.stringify(g.capsule));
await page.evaluate(() => window.scrollTo(0, 160));
await page.waitForTimeout(600);
g = await geo(page);
ok('④ 竖屏滚动紧凑胶囊屏幕居中（中心=196.5）',
  g.capsule && g.capsule.vis === 'visible'
    && Math.abs(g.capsule.x + g.capsule.w / 2 - 393 / 2) <= 2,
  JSON.stringify(g.capsule));
await page.evaluate(() => window.scrollTo(0, 0));
await page.waitForTimeout(600);
await page.click('.glass-search-trigger');
await page.waitForSelector('.glass-search-panel', { timeout: 8000 });
await page.waitForTimeout(300);
g = await geo(page);
ok('④ 竖屏原地展开（absolute 右上、键盘变量不写）',
  g.panel.pos === 'absolute' && g.panel.y < 100 && g.kbVar === '',
  JSON.stringify(g));
await shot(page, 'web-portrait-search');
await page.close();

// ⑤ 桌面细指针低高窗口负对照：退回原地展开
page = await open(874, 402, false);
g = await geo(page);
ok('⑤ 桌面细指针不进竖栏（头像非右栏 56）',
  !g.coarse && Math.abs(g.avatar.right - 8) > 2, JSON.stringify(g));
await page.click('.glass-search-trigger');
await page.waitForSelector('.glass-search-panel', { timeout: 8000 });
await page.waitForTimeout(300);
g = await geo(page);
ok('⑤ 桌面搜索原地展开非贴键盘',
  g.panel.pos === 'absolute' && g.kbVar === '', JSON.stringify(g.panel));
await page.close();

// ⑥ 平板横屏/PC 不动：页眉原位、网格列数既有
page = await open(1180, 820);
g = await geo(page);
ok('⑥ 平板横屏页眉原位（头像左上）', g.avatar.x < 60 && g.avatar.y < 60,
  JSON.stringify(g.avatar));
await shot(page, 'web-tablet-landscape');
await page.close();

await browser.close();
if (server) server.close();
console.log(chk.fails === 0 ? 'ALL PASS' : `WEBLANDSCAPERAIL FAIL ${chk.fails}`);
process.exit(chk.fails ? 1 : 0);
