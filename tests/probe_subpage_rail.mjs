// 横屏竖栏全页面入栏探针（线 AD，2026-12-18）：现行
// styles 渲染编辑页/子页夹具，横屏粗指针视口断言页头
// 钮入右栏列（钮心 48+安全区、返回上/右槽下/钮距 14、
// 标题坞居中于内容区、菜单面板锚栏列）；竖屏对照逐值
// 不变（左右顶角 inset 16、钮心距缘 39）。安全区经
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

const editorBody = `
<div style="background:var(--primary-bg);min-height:100vh">
<button class="editor-fab left" id="back">‹</button>
<button class="editor-fab right" id="more">•••</button>
<div class="editor-title-dock" id="dock"><div class="page-title compact" style="position:static;transform:none">标题</div></div>
<div class="editor-menu-panel" id="panel"><div class="export-head"><div class="export-title">菜单</div></div></div>
</div>`;
const settingsBody = `
<div style="background:var(--primary-bg);min-height:100vh">
<button class="editor-fab left" id="back">‹</button>
<div class="page-title compact" id="title">设置</div>
<div class="page-content"><div class="backup-card"><div class="set-row"><span>外观</span></div></div></div>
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
    for (const id of ['back', 'more', 'edit', 'confirm', 'capsule', 'dock', 'panel', 'title', 'purge', 'restore']) {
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

for (const safe of [0, 67]) {
  const tag = safe ? 'notch' : 'plain';
  const center = 48 + safe;
  { // 编辑页横屏
    const { page, ctx, rects } = await render(browser, editorBody, LAND, safe);
    await page.screenshot({ path: `${SHOT}/web-land-editor-${tag}.png` });
    ok(`land-editor-${tag} back-center`, Math.abs((rects.vw - rects.back.cx) - center) <= 1, `fromRight=${(rects.vw - rects.back.cx).toFixed(2)} expect=${center}`);
    ok(`land-editor-${tag} back-top`, Math.abs(rects.back.y - 20) <= 1, `top=${rects.back.y}`);
    ok(`land-editor-${tag} more-center`, Math.abs((rects.vw - rects.more.cx) - center) <= 1, `fromRight=${(rects.vw - rects.more.cx).toFixed(2)}`);
    ok(`land-editor-${tag} gap14`, Math.abs((rects.more.y - rects.back.bottom) - 14) <= 1, `gap=${(rects.more.y - rects.back.bottom).toFixed(2)}`);
    const dockCenter = (rects.dock.x + rects.dock.right) / 2;
    const contentCenter = safe + (rects.vw - safe - 90 - safe) / 2;
    ok(`land-editor-${tag} dock-center`, Math.abs(dockCenter - contentCenter) <= 1, `dock=${dockCenter.toFixed(2)} expect=${contentCenter}`);
    ok(`land-editor-${tag} panel-anchor`, Math.abs((rects.vw - rects.panel.right) - (20 + safe)) <= 1 && Math.abs(rects.panel.y - (20 + 46 * 2 + 20)) <= 1, `panelRightFrom=${(rects.vw - rects.panel.right).toFixed(2)} panelTop=${rects.panel.y}`);
    await ctx.close();
  }
  { // 设置子页横屏
    const { page, ctx, rects } = await render(browser, settingsBody, LAND, safe);
    await page.screenshot({ path: `${SHOT}/web-land-settings-${tag}.png` });
    ok(`land-settings-${tag} back-center`, Math.abs((rects.vw - rects.back.cx) - center) <= 1, `fromRight=${(rects.vw - rects.back.cx).toFixed(2)} expect=${center}`);
    ok(`land-settings-${tag} back-top`, Math.abs(rects.back.y - 20) <= 1, `top=${rects.back.y}`);
    const titleCenter = safe + (rects.vw - 2 * safe) / 2;
    ok(`land-settings-${tag} title-center`, Math.abs(rects.title.cx - titleCenter) <= 1.5, `titleCx=${rects.title.cx.toFixed(2)} expect=${titleCenter}`);
    await ctx.close();
  }
  { // 回收页横屏（普通态双钮）
    const { page, ctx, rects } = await render(browser, recycleBody, LAND, safe);
    await page.screenshot({ path: `${SHOT}/web-land-recycle-${tag}.png` });
    ok(`land-recycle-${tag} back-center`, Math.abs((rects.vw - rects.back.cx) - center) <= 1, `fromRight=${(rects.vw - rects.back.cx).toFixed(2)}`);
    ok(`land-recycle-${tag} edit-center`, Math.abs((rects.vw - rects.edit.cx) - center) <= 1, `fromRight=${(rects.vw - rects.edit.cx).toFixed(2)}`);
    ok(`land-recycle-${tag} gap14`, Math.abs((rects.edit.y - rects.back.bottom) - 14) <= 1, `gap=${(rects.edit.y - rects.back.bottom).toFixed(2)}`);
    await ctx.close();
  }
  { // 回收页横屏（多选态胶囊居中栏列）
    const { page, ctx, rects } = await render(browser, recycleSelBody, LAND, safe);
    await page.screenshot({ path: `${SHOT}/web-land-recycle-sel-${tag}.png` });
    ok(`land-recycle-sel-${tag} capsule-center`, Math.abs((rects.vw - rects.capsule.cx) - center) <= 1, `fromRight=${(rects.vw - rects.capsule.cx).toFixed(2)} expect=${center}`);
    ok(`land-recycle-sel-${tag} capsule-top`, Math.abs(rects.capsule.y - 20) <= 1, `top=${rects.capsule.y}`);
    ok(`land-recycle-sel-${tag} capsule-circle`, Math.abs(rects.capsule.w - 46) <= 1 && Math.abs(rects.capsule.h - 46) <= 1, `w=${rects.capsule.w} h=${rects.capsule.h}`);
    const disp = await page.evaluate(() => ({
      text: getComputedStyle(document.getElementById('capText')).display,
      icon: getComputedStyle(document.getElementById('capIcon')).display,
      aria: document.getElementById('capsule').getAttribute('aria-label'),
    }));
    ok(`land-recycle-sel-${tag} capsule-iconform`, disp.text === 'none' && disp.icon === 'flex' && disp.aria === '取消全选', JSON.stringify(disp));
    ok(`land-recycle-sel-${tag} confirm-center`, Math.abs((rects.vw - rects.confirm.cx) - center) <= 1, `fromRight=${(rects.vw - rects.confirm.cx).toFixed(2)}`);
    ok(`land-recycle-sel-${tag} gap14`, Math.abs((rects.confirm.y - rects.capsule.bottom) - 14) <= 1, `gap=${(rects.confirm.y - rects.capsule.bottom).toFixed(2)}`);
    ok(`land-recycle-sel-${tag} actions-railreserve`, Math.abs((rects.vw - rects.purge.right) - (90 + safe)) <= 1 && Math.abs(rects.restore.x - (16 + safe)) <= 1, `purgeFromRight=${(rects.vw - rects.purge.right).toFixed(2)} restoreX=${rects.restore.x}`);
    await ctx.close();
  }
}
{ // 竖屏对照：逐值不变（左右顶角 inset 16、钮心距缘 39、顶 7）
  const { page, ctx, rects } = await render(browser, editorBody, PORT, 0);
  await page.screenshot({ path: `${SHOT}/web-port-editor.png` });
  ok('port-editor back-left', Math.abs(rects.back.cx - 39) <= 1, `cx=${rects.back.cx}`);
  ok('port-editor more-right', Math.abs((rects.vw - rects.more.cx) - 39) <= 1, `fromRight=${(rects.vw - rects.more.cx).toFixed(2)}`);
  ok('port-editor tops', Math.abs(rects.back.y - 7) <= 1 && Math.abs(rects.more.y - 7) <= 1, `backTop=${rects.back.y} moreTop=${rects.more.y}`);
  await ctx.close();
}
{
  const { page, ctx, rects } = await render(browser, recycleBody, PORT, 0);
  await page.screenshot({ path: `${SHOT}/web-port-recycle.png` });
  ok('port-recycle back-left', Math.abs(rects.back.cx - 39) <= 1, `cx=${rects.back.cx}`);
  ok('port-recycle edit-right', Math.abs((rects.vw - rects.edit.cx) - 39) <= 1, `fromRight=${(rects.vw - rects.edit.cx).toFixed(2)}`);
  await ctx.close();
}
await browser.close();
chk.finish('SUBPAGE-RAIL');
