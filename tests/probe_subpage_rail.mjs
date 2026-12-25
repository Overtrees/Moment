// 横屏竖栏全页面入栏探针（线 AD，2026-12-18）：现行
// styles 渲染编辑页/子页夹具，横屏粗指针视口断言页头
// 钮入右栏列（钮心=栏心规格+安全区、返回上/右槽下/钮距随规格、
// 标题坞居中于内容区、菜单面板锚栏列）；竖屏对照逐值
// 不变（左右顶角 inset/钮心距缘随规格）。安全区经
// --rail-safe-* 覆写模拟刘海侧 67。负对照：CSS_DIR 指
// 旧版 styles 时横屏断言须红（旧钮位左右顶角）。
// 自服务：node tests/probe_subpage_rail.mjs
import { readFileSync, mkdirSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { makeChecker } from './lib/harness.mjs';
import { launchBrowser } from './lib/launch.mjs';

const root = path.join(path.dirname(fileURLToPath(import.meta.url)), '..');
const cssDir = process.env.CSS_DIR || path.join(root, 'rust/apps/web/styles');
const css = ['tokens.css', 'base.css', 'editor.css', 'panels.css']
  .map((f) => readFileSync(path.join(cssDir, f), 'utf8')).join('\n');
const SHOT = process.env.SHOT_DIR || '/tmp/subpage-rail-shots';
mkdirSync(SHOT, { recursive: true });
const chk = makeChecker();
const ok = chk.ok;

// 规格常数出 CSS 真源解析（线 BU 锁行为改判）：
// 栏心/栏顶/钮距/钮径/面板锚/栏预留/竖屏 inset
// 全自现行 styles 文本提取，CSS 改值时期望随之
// 走、消费漂移才红；提取失败即抛错红，不静默过。
const specNum = (re, name) => {
  const m = re.exec(css);
  if (!m) throw new Error('subpage-rail spec parse failed: ' + name);
  return parseFloat(m[1]);
};
const RAIL_CENTER = specNum(/right: calc\((\d+(?:\.\d+)?)px \+ var\(--rail-safe-right\) - var\(--chrome-fab\) \/ 2\)/, 'rail-center');
const RAIL_TOP = specNum(/--chrome-fab\) \/ 2\); top: (\d+)px/, 'rail-top');
const RAIL_GAP = specNum(/top: calc\(\d+px \+ var\(--chrome-fab\) \+ (\d+)px\)/, 'rail-gap');
const FAB_PX = specNum(/--chrome-fab: calc\((\d+)px \* var\(--chrome-scale\)\)/, 'fab')
  * specNum(/--chrome-scale: ([\d.]+);/, 'chrome-scale');
const PANEL_RIGHT = specNum(/\.editor-menu-panel, \.editor-export-panel \{ right: calc\((\d+)px \+ var\(--rail-safe-right\)\); top: calc\(\d+px \+ var\(--chrome-fab\) \* 2 \+ \d+px\)/, 'panel-right');
const PANEL_TOP = specNum(/\.editor-menu-panel, \.editor-export-panel \{ right: calc\(\d+px \+ var\(--rail-safe-right\)\); top: calc\((\d+)px \+ var\(--chrome-fab\) \* 2 \+ (\d+)px\)/, 'panel-top-a')
  + FAB_PX * 2
  + (() => { const m = /\.editor-menu-panel, \.editor-export-panel \{ right: calc\(\d+px \+ var\(--rail-safe-right\)\); top: calc\(\d+px \+ var\(--chrome-fab\) \* 2 \+ (\d+)px\)/.exec(css); if (!m) throw new Error('panel-top-b'); return parseFloat(m[1]); })();
const RAIL_RESERVE = specNum(/\.editor-title-dock \{ left: var\(--rail-safe-left\); right: calc\((\d+)px/, 'rail-reserve');
const ACTIONS_LEFT = specNum(/\.recycle-actions \{ padding-left: calc\((\d+)px/, 'actions-left');
const PORT_INSET = specNum(/--editor-top-inset-left: max\((\d+)px/, 'port-inset');
const PORT_TOP = specNum(/\.recycle-head-capsule \{[^}]*top: calc\(env\(safe-area-inset-top\) \+ (\d+)px\)/, 'port-top');
const PORT_CENTER = PORT_INSET + FAB_PX / 2;
// 双列/堆叠相对关系锁：并排=右列贴左列右缘同顶、
// 列宽可比；堆叠=同左缘且落左列底缘之下。
const sideBySide = (a, b) => !!a && !!b && b.x >= a.right - 1 && Math.abs(b.y - a.y) <= 1 && b.w >= a.w * 0.5 && a.w > 0;
const stacked = (a, b) => !!a && !!b && Math.abs(b.x - a.x) <= 1 && b.y >= a.bottom - 1;
// 平衡多列流：分组按高平衡分列，右列未必是第二组
// （四组夹具右列为技巧/关于）；双列事实 = 存在右列
// 组贴左列右缘且列宽可比，单列时全组同左缘。
const twoColGroups = (r) => [r.gData, r.gTips, r.gAbout].some((g) => sideBySide(r.gAppearance, g) || (g && g.x >= r.gAppearance.right - 1 && g.w >= r.gAppearance.w * 0.5));

const editorBody = `
<div style="background:var(--primary-bg);min-height:100vh">
<button class="editor-fab left" id="back">‹</button>
<button class="editor-fab right" id="more">•••</button>
<div class="editor-title-dock" id="dock"><div class="page-title compact" style="position:static;transform:none">标题</div></div>
<div class="editor-pad" id="editorPad"><div id="editorText">正文</div></div>
<div class="slash-panel" id="slashPanel" style="left:0;top:0;width:9999px">斜杠</div>
<div class="mn-atom-editor-wrap" id="atomWrap" style="left:0;top:0;width:9999px">原子</div>
<div class="editor-menu-panel" id="panel"><div class="export-head"><div class="export-title">菜单</div></div></div>
</div>`;
const settingsBody = `
<div style="background:var(--primary-bg);min-height:100vh">
<button class="editor-fab left" id="back">‹</button>
<div class="page-title compact" id="title">设置</div>
<div class="page-content cq" id="pageContent"><div class="set-groups">
<div class="set-group set-g-appearance" id="gAppearance"><div class="section-header section-head-tight">外观</div><div class="backup-card"><div class="set-row"><span>外观</span></div></div><div class="page-gap"></div></div>
<div class="set-group set-g-data" id="gData"><div class="section-header section-head-tight">数据</div><div class="backup-card"><div class="set-row"><span>备份</span></div></div><div class="page-gap"></div></div>
<div class="set-group set-g-tips" id="gTips"><div class="section-header section-head-tight">技巧</div><div class="backup-card"><div class="set-row"><span>手势</span></div></div><div class="page-gap"></div></div>
<div class="set-group set-g-about" id="gAbout"><div class="section-header section-head-tight">关于</div><div class="backup-card"><div class="about-row"><div class="item-title">版本</div><span class="about-val">2.2.8</span></div><div class="about-div"></div><div class="about-row about-contact" id="contactRow"><div class="item-title" id="contactLabel">联系方式</div><span class="about-val" id="contactEmail" style="font-size:0.85rem;">overcanopies@gmail.com</span></div></div></div>
</div></div>
</div>`;
const cardGridBody = `
<div style="background:var(--primary-bg);min-height:100vh">
<div class="page-content page-content-wide cq">
<div class="backup-card recycle-entries" id="entries">
<div class="recycle-row" id="r1"><div class="item-left"><div class="item-title">条目一</div></div></div><div class="about-div"></div>
<div class="recycle-row" id="r2"><div class="item-left"><div class="item-title">条目二</div></div></div><div class="about-div"></div>
<div class="recycle-row" id="r3"><div class="item-left"><div class="item-title">条目三</div></div></div>
</div>
<div class="backup-card gesture-grid" id="gestures">
<div class="gesture-row" id="gr1"><div class="item-left"><div class="gesture-name">手势一</div></div></div><div class="about-div"></div>
<div class="gesture-row" id="gr2"><div class="item-left"><div class="gesture-name">手势二</div></div></div>
</div>
<div class="list-group lang-group" id="langs">
<div class="list-item" id="l1"><div class="item-left">简体中文</div></div>
<div class="list-item" id="l2"><div class="item-left">English</div></div>
</div>
</div></div>`;
const recycleEmptyBody = `
<div class="recycle-page">
<button class="editor-fab left" id="back">‹</button>
<div class="page-title compact" id="title">回收</div>
<div class="page-content page-content-wide cq"><div class="recycle-body empty">
<div class="backup-card recycle-summary-card" id="sumCard"><div class="recycle-capacity">共 0 项</div><div class="about-div"></div><div class="set-row recycle-autopurge-row"><div class="item-left"><div class="item-title"><span class="item-title-text">自动清理</span></div></div></div><div class="recycle-autopurge-note">超过 30 天自动删除。</div></div>
<div class="backup-card" id="emptyCard"><div class="recycle-empty">回收站是空的</div></div>
</div></div>
</div>`;
const recycleBody = `
<div class="recycle-page">
<button class="editor-fab left" id="back">‹</button>
<button class="editor-fab right" id="edit">✎</button>
<div class="page-title compact" id="title">回收</div>
<div class="page-content page-content-wide"><div class="backup-card"><div class="recycle-row"><span>条目</span></div></div></div>
</div>`;
const recycleSelBody = `
<div class="recycle-page">
<button class="recycle-head-capsule" id="capsule" aria-label="取消全选"><span class="recycle-head-icon" id="capIcon">☑</span><span class="recycle-head-text" id="capText">取消全选</span></button>
<button class="editor-fab right" id="confirm">✓</button>
<div class="page-title compact" id="title">回收</div>
<div class="page-content page-content-wide"></div>
<div class="recycle-actions"><button class="recycle-action-btn" id="restore">恢复</button><button class="recycle-action-btn" id="purge">删除</button></div>
</div>`;

async function render(browser, body, vp, safe) {
  const ctx = await browser.newContext({ viewport: vp, hasTouch: true, isMobile: vp.height < 600 });
  const page = await ctx.newPage();
  const safeCss = safe ? `<style>:root{--rail-safe-left:${safe}px;--rail-safe-right:${safe}px;--rail-safe-bottom:0px}</style>` : '';
  await page.setContent(`<style>${css}</style>${safeCss}${body}`, { waitUntil: 'load' });
  await page.waitForTimeout(150);
  const rects = await page.evaluate(() => {
    const out = {};
    for (const id of ['back', 'more', 'edit', 'confirm', 'capsule', 'dock', 'panel', 'title', 'purge', 'restore', 'gAppearance', 'gData', 'gTips', 'gAbout', 'contactRow', 'contactLabel', 'contactEmail', 'r1', 'r2', 'r3', 'gr1', 'gr2', 'l1', 'l2', 'editorPad', 'editorText', 'pageContent', 'slashPanel', 'atomWrap', 'bMain', 'bHist', 'dMain', 'dSide', 'dBody', 'dHistHead', 'sumCard', 'emptyCard']) {
      const el = document.getElementById(id);
      if (!el) continue;
      const r = el.getBoundingClientRect();
      out[id] = { x: r.x, y: r.y, w: r.width, h: r.height, cx: r.x + r.width / 2, cy: r.y + r.height / 2, right: r.right, bottom: r.bottom };
    }
    out.vw = innerWidth;
    return out;
  });
  return { page, ctx, rects };
}

const browser = await launchBrowser();
const LAND = { width: 874, height: 402 };
const PORT = { width: 402, height: 874 };
const LIVE = process.env.BASE_URL || '';

if (LIVE) {
  // 真页面模式（verify_live 归档/生产域）：横屏视口真
  // 路径 首页→头像菜单→设置→回收→编辑，量测页头钮心
  // 与双列落点（无刘海视口钮心距右缘 48）。
  const ctx = await browser.newContext({ viewport: LAND, hasTouch: true, isMobile: true });
  const page = await ctx.newPage();
  await page.goto(LIVE, { waitUntil: 'load', timeout: 30000 }).catch(() => {});
  await page.waitForTimeout(3000);
  const fab = async (sel) => page.evaluate((s) => {
    const el = document.querySelector(s);
    if (!el) return null;
    const r = el.getBoundingClientRect();
    return { fromRight: innerWidth - (r.x + r.width / 2), y: r.y, w: r.width, h: r.height, bottom: r.bottom, x: r.x };
  }, sel);
  await page.click('.home-avatar-wrap', { timeout: 8000 }).catch(() => {});
  await page.waitForTimeout(600);
  await page.evaluate(() => {
    const btns = [...document.querySelectorAll('.home-avatar-menu button, .home-avatar-menu div')];
    const t = btns.find((b) => b.textContent.includes('设置'));
    if (t) t.click();
  });
  await page.waitForSelector('.editor-fab.left', { timeout: 15000 }).catch(() => {});
  await page.waitForTimeout(600);
  await page.screenshot({ path: `${SHOT}/live-land-settings.png` });
  const back1 = await fab('.editor-fab.left');
  ok('live-settings back-center', !!back1 && Math.abs(back1.fromRight - RAIL_CENTER) <= 1, JSON.stringify(back1));
  const groups = await page.evaluate(() => {
    const a = document.querySelector('.set-g-appearance');
    if (!a) return null;
    const ra = a.getBoundingClientRect();
    // 平衡多列右列未必是第二组：任一分组贴左列右缘即双列
    const right = [...document.querySelectorAll('.set-group')].map((g) => g.getBoundingClientRect())
      .find((r) => r.x >= ra.right - 1 && r.width >= ra.width * 0.5);
    return { ax: ra.x, aw: ra.width, rx: right ? right.x : null, rw: right ? right.width : null };
  });
  ok('live-settings twocol', !!groups && groups.rx !== null, JSON.stringify(groups));
  await page.evaluate(() => {
    const rows = [...document.querySelectorAll('.set-row, .list-item')];
    const t = rows.find((b) => b.textContent.includes('回收'));
    if (t) t.click();
  });
  await page.waitForSelector('.editor-fab.left', { timeout: 15000 }).catch(() => {});
  await page.waitForTimeout(600);
  await page.screenshot({ path: `${SHOT}/live-land-recycle.png` });
  const back2 = await fab('.editor-fab.left');
  ok('live-recycle back-center', !!back2 && Math.abs(back2.fromRight - RAIL_CENTER) <= 1, JSON.stringify(back2));
  const edit = await fab('.editor-fab.right');
  if (edit) {
    ok('live-recycle edit-center', Math.abs(edit.fromRight - RAIL_CENTER) <= 1 && Math.abs((edit.y - back2.bottom) - RAIL_GAP) <= 1, JSON.stringify(edit));
    await page.click('.editor-fab.right', { timeout: 5000 }).catch(() => {});
    await page.waitForTimeout(800);
    await page.screenshot({ path: `${SHOT}/live-land-recycle-sel.png` });
    const cap = await page.evaluate(() => {
      const el = document.querySelector('.recycle-head-capsule');
      if (!el) return null;
      const r = el.getBoundingClientRect();
      return { fromRight: innerWidth - (r.x + r.width / 2), w: r.width, h: r.height, icon: getComputedStyle(el.querySelector('.recycle-head-icon')).display, text: getComputedStyle(el.querySelector('.recycle-head-text')).display };
    });
    ok('live-recycle capsule-circle', !!cap && Math.abs(cap.fromRight - RAIL_CENTER) <= 1 && Math.abs(cap.w - FAB_PX) <= 1 && Math.abs(cap.h - FAB_PX) <= 1 && cap.icon === 'flex' && cap.text === 'none', JSON.stringify(cap));
  }
  await ctx.close();
  await browser.close();
  chk.finish('SUBPAGE-RAIL-LIVE');
  process.exit(0);
}

for (const safe of [0, 67]) {
  const tag = safe ? 'notch' : 'plain';
  const center = RAIL_CENTER + safe;
  { // 编辑页横屏
    const { page, ctx, rects } = await render(browser, editorBody, LAND, safe);
    await page.screenshot({ path: `${SHOT}/web-land-editor-${tag}.png` });
    ok(`land-editor-${tag} back-center`, Math.abs((rects.vw - rects.back.cx) - center) <= 1, `fromRight=${(rects.vw - rects.back.cx).toFixed(2)} expect=${center}`);
    ok(`land-editor-${tag} back-top`, Math.abs(rects.back.y - RAIL_TOP) <= 1, `top=${rects.back.y}`);
    ok(`land-editor-${tag} more-center`, Math.abs((rects.vw - rects.more.cx) - center) <= 1, `fromRight=${(rects.vw - rects.more.cx).toFixed(2)}`);
    ok(`land-editor-${tag} gap14`, Math.abs((rects.more.y - rects.back.bottom) - RAIL_GAP) <= 1, `gap=${(rects.more.y - rects.back.bottom).toFixed(2)}`);
    const dockCenter = (rects.dock.x + rects.dock.right) / 2;
    const contentCenter = safe + (rects.vw - safe - RAIL_RESERVE - safe) / 2;
    ok(`land-editor-${tag} dock-center`, Math.abs(dockCenter - contentCenter) <= 1, `dock=${dockCenter.toFixed(2)} expect=${contentCenter}`);
    const pad = await page.evaluate(() => { const cs = getComputedStyle(document.getElementById('editorPad')); return { l: parseFloat(cs.paddingLeft), r: parseFloat(cs.paddingRight) }; });
    ok(`land-editor-${tag} pad-safearea`, Math.abs(pad.l - (24 + safe)) <= 1 && Math.abs(pad.r - (RAIL_RESERVE + safe)) <= 1, JSON.stringify(pad));
    ok(`land-editor-${tag} slash-clamp`, rects.slashPanel.w <= rects.vw - 24 - 2 * safe + 1, `w=${rects.slashPanel.w} vw=${rects.vw} safe=${safe}`);
    ok(`land-editor-${tag} atom-clamp`, rects.atomWrap.w <= rects.vw - 16 - 2 * safe + 1, `w=${rects.atomWrap.w} vw=${rects.vw} safe=${safe}`);
    ok(`land-editor-${tag} panel-anchor`, Math.abs((rects.vw - rects.panel.right) - (PANEL_RIGHT + safe)) <= 1 && Math.abs(rects.panel.y - PANEL_TOP) <= 1, `panelRightFrom=${(rects.vw - rects.panel.right).toFixed(2)} panelTop=${rects.panel.y}`);
    await ctx.close();
  }
  { // 设置子页横屏
    const { page, ctx, rects } = await render(browser, settingsBody, LAND, safe);
    await page.screenshot({ path: `${SHOT}/web-land-settings-${tag}.png` });
    ok(`land-settings-${tag} back-center`, Math.abs((rects.vw - rects.back.cx) - center) <= 1, `fromRight=${(rects.vw - rects.back.cx).toFixed(2)} expect=${center}`);
    ok(`land-settings-${tag} back-top`, Math.abs(rects.back.y - RAIL_TOP) <= 1, `top=${rects.back.y}`);
    const titleCenter = safe + (rects.vw - 2 * safe) / 2;
    ok(`land-settings-${tag} title-center`, Math.abs(rects.title.cx - titleCenter) <= 1.5, `titleCx=${rects.title.cx.toFixed(2)} expect=${titleCenter}`);
    const pcPad = await page.evaluate(() => { const cs = getComputedStyle(document.getElementById('pageContent')); return { l: parseFloat(cs.paddingLeft), r: parseFloat(cs.paddingRight) }; });
    ok(`land-settings-${tag} content-safearea`, Math.abs(pcPad.l - (24 + safe)) <= 1 && Math.abs(pcPad.r - (RAIL_RESERVE + safe)) <= 1, JSON.stringify(pcPad));
    ok(`land-settings-${tag} twocol`, twoColGroups(rects), `appX=${rects.gAppearance.x} dataX=${rects.gData.x} tipsX=${rects.gTips.x} appW=${rects.gAppearance.w}`);
    ok(`land-settings-${tag} twocol-rightcol`, rects.gTips.x >= rects.gAppearance.right - 1 && Math.abs(rects.gAbout.x - rects.gTips.x) <= 1, `tipsX=${rects.gTips.x} aboutX=${rects.gAbout.x}`);
    await ctx.close();
  }
  { // 卡片页双列网格横屏
    const { page, ctx, rects } = await render(browser, cardGridBody, LAND, safe);
    await page.screenshot({ path: `${SHOT}/web-land-cardgrids-${tag}.png` });
    ok(`land-cards-${tag} recycle-grid`, sideBySide(rects.r1, rects.r2), `r1x=${rects.r1.x} r2x=${rects.r2.x} r1w=${rects.r1.w}`);
    ok(`land-cards-${tag} gesture-grid`, sideBySide(rects.gr1, rects.gr2), `gr1x=${rects.gr1.x} gr2x=${rects.gr2.x}`);
    ok(`land-cards-${tag} lang-grid`, sideBySide(rects.l1, rects.l2), `l1x=${rects.l1.x} l2x=${rects.l2.x}`);
    await ctx.close();
  }
  { // 回收空态双列网格横屏（线 AQ：概要卡与空态卡并排，对齐 iOS SPB-2）
    const { page, ctx, rects } = await render(browser, recycleEmptyBody, LAND, safe);
    await page.screenshot({ path: `${SHOT}/web-land-recycle-empty-${tag}.png` });
    ok(`land-recycle-empty-${tag} sidebyside`, sideBySide(rects.sumCard, rects.emptyCard), `sumX=${rects.sumCard.x} emptyX=${rects.emptyCard.x} sumW=${rects.sumCard.w} emptyW=${rects.emptyCard.w}`);
    await ctx.close();
  }
  { // 回收页横屏（普通态双钮）
    const { page, ctx, rects } = await render(browser, recycleBody, LAND, safe);
    await page.screenshot({ path: `${SHOT}/web-land-recycle-${tag}.png` });
    ok(`land-recycle-${tag} back-center`, Math.abs((rects.vw - rects.back.cx) - center) <= 1, `fromRight=${(rects.vw - rects.back.cx).toFixed(2)}`);
    ok(`land-recycle-${tag} edit-center`, Math.abs((rects.vw - rects.edit.cx) - center) <= 1, `fromRight=${(rects.vw - rects.edit.cx).toFixed(2)}`);
    ok(`land-recycle-${tag} gap14`, Math.abs((rects.edit.y - rects.back.bottom) - RAIL_GAP) <= 1, `gap=${(rects.edit.y - rects.back.bottom).toFixed(2)}`);
    await ctx.close();
  }
  { // 回收页横屏（多选态胶囊居中栏列）
    const { page, ctx, rects } = await render(browser, recycleSelBody, LAND, safe);
    await page.screenshot({ path: `${SHOT}/web-land-recycle-sel-${tag}.png` });
    ok(`land-recycle-sel-${tag} capsule-center`, Math.abs((rects.vw - rects.capsule.cx) - center) <= 1, `fromRight=${(rects.vw - rects.capsule.cx).toFixed(2)} expect=${center}`);
    ok(`land-recycle-sel-${tag} capsule-top`, Math.abs(rects.capsule.y - RAIL_TOP) <= 1, `top=${rects.capsule.y}`);
    ok(`land-recycle-sel-${tag} capsule-circle`, Math.abs(rects.capsule.w - FAB_PX) <= 1 && Math.abs(rects.capsule.h - FAB_PX) <= 1, `w=${rects.capsule.w} h=${rects.capsule.h}`);
    const disp = await page.evaluate(() => ({
      text: getComputedStyle(document.getElementById('capText')).display,
      icon: getComputedStyle(document.getElementById('capIcon')).display,
      aria: document.getElementById('capsule').getAttribute('aria-label'),
    }));
    ok(`land-recycle-sel-${tag} capsule-iconform`, disp.text === 'none' && disp.icon === 'flex' && disp.aria === '取消全选', JSON.stringify(disp));
    ok(`land-recycle-sel-${tag} confirm-center`, Math.abs((rects.vw - rects.confirm.cx) - center) <= 1, `fromRight=${(rects.vw - rects.confirm.cx).toFixed(2)}`);
    ok(`land-recycle-sel-${tag} gap14`, Math.abs((rects.confirm.y - rects.capsule.bottom) - RAIL_GAP) <= 1, `gap=${(rects.confirm.y - rects.capsule.bottom).toFixed(2)}`);
    ok(`land-recycle-sel-${tag} actions-railreserve`, Math.abs((rects.vw - rects.purge.right) - (RAIL_RESERVE + safe)) <= 1 && Math.abs(rects.restore.x - (ACTIONS_LEFT + safe)) <= 1, `purgeFromRight=${(rects.vw - rects.purge.right).toFixed(2)} restoreX=${rects.restore.x}`);
    await ctx.close();
  }
}
{ // 竖屏对照：逐值不变（左右顶角 inset 16、钮心距缘 39、顶 7）
  const { page, ctx, rects } = await render(browser, editorBody, PORT, 0);
  await page.screenshot({ path: `${SHOT}/web-port-editor.png` });
  ok('port-editor back-left', Math.abs(rects.back.cx - PORT_CENTER) <= 1, `cx=${rects.back.cx}`);
  ok('port-editor more-right', Math.abs((rects.vw - rects.more.cx) - PORT_CENTER) <= 1, `fromRight=${(rects.vw - rects.more.cx).toFixed(2)}`);
  ok('port-editor tops', Math.abs(rects.back.y - PORT_TOP) <= 1 && Math.abs(rects.more.y - PORT_TOP) <= 1, `backTop=${rects.back.y} moreTop=${rects.more.y}`);
  await ctx.close();
}
{
  const { page, ctx, rects } = await render(browser, settingsBody, PORT, 0);
  await page.screenshot({ path: `${SHOT}/web-port-settings.png` });
  ok('port-settings singlecol', stacked(rects.gAppearance, rects.gData), `appX=${rects.gAppearance.x} dataX=${rects.gData.x} dataY=${rects.gData.y} appY=${rects.gAppearance.y}`);
  await ctx.close();
}
{
  const { page, ctx, rects } = await render(browser, cardGridBody, PORT, 0);
  await page.screenshot({ path: `${SHOT}/web-port-cardgrids.png` });
  ok('port-cards singlecol', stacked(rects.r1, rects.r2), `r1x=${rects.r1.x} r2x=${rects.r2.x} r2y=${rects.r2.y}`);
  await ctx.close();
}
{ // 回收空态竖屏对照：两卡全宽堆叠逐值不变（线 AQ）
  const { page, ctx, rects } = await render(browser, recycleEmptyBody, PORT, 0);
  await page.screenshot({ path: `${SHOT}/web-port-recycle-empty.png` });
  ok('port-recycle-empty stacked', stacked(rects.sumCard, rects.emptyCard), `sumX=${rects.sumCard.x} emptyX=${rects.emptyCard.x} emptyY=${rects.emptyCard.y} sumY=${rects.sumCard.y}`);
  await ctx.close();
}
{
  const { page, ctx, rects } = await render(browser, recycleBody, PORT, 0);
  await page.screenshot({ path: `${SHOT}/web-port-recycle.png` });
  ok('port-recycle back-left', Math.abs(rects.back.cx - PORT_CENTER) <= 1, `cx=${rects.back.cx}`);
  ok('port-recycle edit-right', Math.abs((rects.vw - rects.edit.cx) - PORT_CENTER) <= 1, `fromRight=${(rects.vw - rects.edit.cx).toFixed(2)}`);
  await ctx.close();
}
{ // 线 AH：Duo 展开竖等价档（669 竖）双列+联系行上下叠；500 档新阈值双列（旧 608 阈值单列，负对照）
  for (const [tag, vp] of [['duo-up', { width: 669, height: 951 }], ['narrow500', { width: 500, height: 800 }]]) {
    const { page, ctx, rects } = await render(browser, settingsBody, vp, 0);
    await page.screenshot({ path: `${SHOT}/web-${tag}-settings.png` });
    ok(`${tag}-settings twocol`, twoColGroups(rects), `appX=${rects.gAppearance.x} tipsX=${rects.gTips.x} appW=${rects.gAppearance.w}`);
    const mail = await page.evaluate(() => {
      const em = document.getElementById('contactEmail');
      const lab = document.getElementById('contactLabel');
      const cv = document.createElement('canvas').getContext('2d');
      cv.font = getComputedStyle(em).font;
      return { intrinsic: cv.measureText(em.textContent).width, w: em.getBoundingClientRect().width, scrollW: em.scrollWidth, clientW: em.clientWidth, emY: em.getBoundingClientRect().y, labBottom: lab.getBoundingClientRect().bottom, emX: em.getBoundingClientRect().x, labX: lab.getBoundingClientRect().x };
    });
    ok(`${tag}-contact stacked`, mail.emY >= mail.labBottom + 2 && Math.abs(mail.emX - mail.labX) <= 1, JSON.stringify(mail));
    ok(`${tag}-contact email-full`, mail.w >= mail.intrinsic - 1 && mail.scrollW <= mail.clientW + 1, JSON.stringify(mail));
    await ctx.close();
  }
  { // 手机竖屏 402：单列+联系行横排逐值不变
    const { page, ctx, rects } = await render(browser, settingsBody, PORT, 0);
    const mail = await page.evaluate(() => {
      const em = document.getElementById('contactEmail');
      const lab = document.getElementById('contactLabel');
      return { emY: em.getBoundingClientRect().y, labY: lab.getBoundingClientRect().y, emX: em.getBoundingClientRect().x, labX: lab.getBoundingClientRect().x, labRight: lab.getBoundingClientRect().right };
    });
    ok('port-contact inline', Math.abs(mail.emY - mail.labY) <= 4 && mail.emX >= mail.labRight - 1, JSON.stringify(mail));
    await ctx.close();
  }
}
{ // 线 AI：备份/诊断页双列（左主操作/设置+当天、右历史）+ 终端卡滚动条隐藏
  const backupBody = `
<div class="page-content cq page-content-wide"><div class="backup-groups">
<div class="backup-main" id="bMain"><div class="backup-hero"><div class="backup-hero-title">备份</div></div><div class="backup-card"><div class="backup-row"><span>导出</span></div></div><div class="backup-note warn">风险提示</div></div>
<div class="backup-history" id="bHist"><div class="backup-section-title">操作历史</div><div class="backup-card"><div class="backup-row"><span>导出成功</span></div></div></div>
</div></div>`;
  const diagBody = `
<div class="page-content cq page-content-wide"><div class="diag-groups">
<div class="diag-main" id="dMain"><div class="backup-card"><div class="set-row"><span>自动删除</span></div></div><div class="page-gap"></div><div class="section-header diag-today-head">今天</div><div class="diag-body diag-today" id="dBody">${'log line\n'.repeat(40)}</div></div>
<div class="diag-side" id="dSide"><div class="page-gap"></div><div class="section-header diag-history-head" id="dHistHead">历史</div><div class="diag-archives"><button class="diag-archive-card"><span>2026-12-18</span></button></div></div>
</div></div>`;
  { // 横屏 874：双列（右栏在左栏右侧、顶对齐、列宽≥202）
    const { page, ctx, rects } = await render(browser, backupBody, LAND, 0);
    await page.screenshot({ path: `${SHOT}/web-land-backup.png` });
    ok('land-backup twocol', sideBySide(rects.bMain, rects.bHist), `mainX=${rects.bMain.x} histX=${rects.bHist.x} mainW=${rects.bMain.w} histW=${rects.bHist.w}`);
    await ctx.close();
  }
  {
    const { page, ctx, rects } = await render(browser, diagBody, LAND, 0);
    await page.screenshot({ path: `${SHOT}/web-land-diag.png` });
    ok('land-diag twocol', sideBySide(rects.dMain, rects.dSide), `mainX=${rects.dMain.x} sideX=${rects.dSide.x} mainW=${rects.dMain.w} sideW=${rects.dSide.w}`);
    const sb = await page.evaluate(() => getComputedStyle(document.getElementById('dBody')).scrollbarWidth);
    ok('land-diag scrollbar-hidden', sb === 'none', `scrollbarWidth=${sb}`);
    await ctx.close();
  }
  { // 竖屏 402：单列顺序不变（右栏落左栏下方）
    const { page, ctx, rects } = await render(browser, backupBody, PORT, 0);
    await page.screenshot({ path: `${SHOT}/web-port-backup.png` });
    ok('port-backup singlecol', stacked(rects.bMain, rects.bHist), `mainX=${rects.bMain.x} histX=${rects.bHist.x} histY=${rects.bHist.y}`);
    await ctx.close();
  }
  {
    const { page, ctx, rects } = await render(browser, diagBody, PORT, 0);
    await page.screenshot({ path: `${SHOT}/web-port-diag.png` });
    ok('port-diag singlecol', stacked(rects.dMain, rects.dSide), `mainX=${rects.dMain.x} sideX=${rects.dSide.x} sideY=${rects.dSide.y}`);
    await ctx.close();
  }
}
{ // 手机横屏 844 刘海双侧模拟：安全区内距后内容宽
  // 仍双列（双列触发与 iOS 对齐，列宽下限派生；
  // 旧 708 阈值此档单列为负对照血统）
  const { page, ctx, rects } = await render(browser, settingsBody, { width: 844, height: 390 }, 67);
  await page.screenshot({ path: `${SHOT}/web-land844-settings-notch.png` });
  const pcPad = await page.evaluate(() => { const cs = getComputedStyle(document.getElementById('pageContent')); return { l: parseFloat(cs.paddingLeft), r: parseFloat(cs.paddingRight) }; });
  ok('land844-settings-notch content-safearea', Math.abs(pcPad.l - (24 + 67)) <= 1 && Math.abs(pcPad.r - (RAIL_RESERVE + 67)) <= 1, JSON.stringify(pcPad));
  ok('land844-settings-notch twocol', twoColGroups(rects), `appX=${rects.gAppearance.x} tipsX=${rects.gTips.x} appW=${rects.gAppearance.w}`);
  await ctx.close();
}
await browser.close();
chk.finish('SUBPAGE-RAIL');
