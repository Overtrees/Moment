// Web 大屏动态尺寸探针（fix_web_bigscreen_chrome）：
// 现行 styles 四表（tokens→base→editor→panels 同序）
// 渲染编辑页顶栏+首页+子页页头夹具，多档视口断言
// --chrome-scale 分档（<600:1 / ≥600:1.18 / ≥1000:1.3，
// 高<560 横屏不放大；2026-12-18 与 iOS chromeScale 同谓词
// 700→600 对齐）与各控件计算值同倍率，截图对照。
// 自服务：node tests/probe_web_bigscreen_chrome.mjs
import { readFileSync, mkdirSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { makeChecker } from './lib/harness.mjs';
import { launchBrowser } from './lib/launch.mjs';

const root = path.join(path.dirname(fileURLToPath(import.meta.url)), '..');
const css = ['tokens.css', 'base.css', 'editor.css', 'panels.css']
  .map((f) => readFileSync(path.join(root, 'rust/apps/web/styles', f), 'utf8')).join('\n');
const SHOT = process.env.SHOT_DIR || '/tmp/webbig-shots';
mkdirSync(SHOT, { recursive: true });
const chk = makeChecker();
const ok = chk.ok;

const body = `
<div style="background:var(--primary-bg);min-height:100vh">
<button class="editor-fab left" id="fab-l"><svg viewBox="0 0 24 24" width="22" height="22"><polyline points="15 18 9 12 15 6"/></svg></button>
<button class="editor-fab right" id="fab-r"><svg viewBox="0 0 24 24" width="22" height="22"><circle cx="12" cy="12" r="2"/></svg></button>
<div class="editor-title-dock" id="dock">
  <button class="editor-avatar-button" id="avatar"></button>
  <div class="editor-title-capsule" id="capsule">
    <input class="editor-title-input" id="tinput" value="标题胶囊字数位">
    <div class="editor-title-meta" id="tmeta">今天 21:42</div>
  </div>
</div>
<div class="page-title compact" id="compact" style="top:200px">此刻</div>
<button class="glass-search-trigger" id="search" style="top:260px;right:20px"><svg viewBox="0 0 24 24" width="20" height="20"></svg><span>搜索</span></button>
<div class="home-avatar-wrap" id="home-avatar" style="position:absolute;top:340px;left:20px;width:calc(72px * var(--chrome-scale));height:calc(72px * var(--chrome-scale))"><svg viewBox="0 0 24 24"></svg></div>
<button class="recycle-head-capsule" id="recycle-head" style="top:440px">多选</button>
<div style="position:absolute;top:520px;left:20px;display:flex;gap:8px">
  <button class="seg-btn sel" id="seg">分段</button>
  <button class="backup-btn" id="backup">备份</button>
  <button class="recycle-action-btn restore" id="raction">恢复</button>
</div>
<div class="page-content" id="pcontent"></div>
<div class="editor-pad" id="epad"></div>
<div class="export-head" id="ehead" style="position:absolute;top:600px;left:20px;width:300px"><button class="export-back" id="eback"></button><div class="export-title" id="etitle">导出</div></div>
<div class="home-avatar-menu" id="amenu" style="top:700px"><button id="amenubtn">菜单</button></div>
<div class="editor-menu-panel" id="mpanel" style="top:800px"><div class="menu-inner"><button class="menu-item" id="mitem"><span class="menu-icon"><svg viewBox="0 0 24 24"></svg></span><span class="menu-copy"><span class="menu-title" id="mtitle">分享</span><span class="menu-sub">副</span></span></button></div></div>
<button class="diag-export-btn" id="diagbtn" style="top:900px"><svg id="diagsvg" viewBox="0 0 24 24"></svg></button>
</div>`;

const tiers = [
  { name: 'phone393', w: 393, h: 852, scale: 1 },
  { name: 'fold344', w: 344, h: 882, scale: 1 },
  { name: 'edge599', w: 599, h: 900, scale: 1 },
  { name: 'edge600', w: 600, h: 900, scale: 1.18 },
  { name: 'duo669', w: 669, h: 951, scale: 1.18 },
  { name: 'foldopen768', w: 768, h: 1024, scale: 1.18 },
  { name: 'tablet884', w: 884, h: 1100, scale: 1.18 },
  { name: 'duo951', w: 951, h: 669, scale: 1.18 },
  { name: 'ipad1024', w: 1024, h: 768, scale: 1.3 },
  { name: 'pc1280', w: 1280, h: 800, scale: 1.3 },
  { name: 'pc1600', w: 1600, h: 900, scale: 1.3 },
  { name: 'ultra2560', w: 2560, h: 1440, scale: 1.3 },
  { name: 'landscape844', w: 844, h: 390, scale: 1 },
];
const near = (a, b) => Math.abs(a - b) <= 0.6;

const browser = await launchBrowser();
for (const t of tiers) {
  const ctx = await browser.newContext({ viewport: { width: t.w, height: t.h } });
  const page = await ctx.newPage();
  await page.setContent(`<!doctype html><html><head><meta charset="utf-8"><style>${css}</style></head><body>${body}</body></html>`);
  const m = await page.evaluate(() => {
    const r = (id) => { const e = document.getElementById(id); const b = e.getBoundingClientRect(); const cs = getComputedStyle(e);
      return { w: b.width, h: b.height, font: parseFloat(cs.fontSize), padTop: parseFloat(cs.paddingTop) }; };
    return {
      scale: parseFloat(getComputedStyle(document.documentElement).getPropertyValue('--chrome-scale')),
      fab: r('fab-l'), avatar: r('avatar'), capsule: r('capsule'), tinput: r('tinput'),
      compact: r('compact'), search: r('search'), homeAvatar: r('home-avatar'),
      recycleHead: r('recycle-head'), seg: r('seg'), backup: r('backup'),
      raction: r('raction'), pcontent: r('pcontent'), epad: r('epad'), eback: r('eback'), etitle: r('etitle'), amenu: r('amenu'), amenubtn: r('amenubtn'), mpanel: r('mpanel'), mitem: r('mitem'), mtitle: r('mtitle'), diagsvg: r('diagsvg'),
    };
  });
  const s = t.scale, p = `${t.name}(${t.w}x${t.h}) `;
  ok(p + `scale=${s}`, near(m.scale, s), String(m.scale));
  ok(p + 'fab 46×scale', near(m.fab.w, 46 * s) && near(m.fab.h, 46 * s), JSON.stringify(m.fab));
  ok(p + '头像 72×scale', near(m.avatar.w, 72 * s), JSON.stringify(m.avatar));
  ok(p + '胶囊高 66×scale', near(m.capsule.h, 66 * s), JSON.stringify(m.capsule));
  ok(p + '标题字 14×scale', near(m.tinput.font, 14 * s), String(m.tinput.font));
  ok(p + '搜索标签字 15×scale', near(m.search.font, 15 * s), String(m.search.font));
  ok(p + '导出返回 46×scale', near(m.eback.w, 46 * s) && near(m.etitle.font, 15 * s), JSON.stringify(m.eback));
  ok(p + '头像菜单 176×scale', near(m.amenu.w, 176 * s) && near(m.amenubtn.font, 15 * s), JSON.stringify(m.amenu));
  ok(p + '编辑菜单 246×scale', near(m.mpanel.w, 246 * s) && near(m.mtitle.font, 15 * s), JSON.stringify(m.mpanel));
  ok(p + '回收动作字 14×scale', near(m.raction.font, 14 * s), String(m.raction.font));
  ok(p + '日志导出图标 20×scale', near(m.diagsvg.w, 20 * s), JSON.stringify(m.diagsvg));
  ok(p + '搜索胶囊 66×scale', near(m.search.h, 66 * s), JSON.stringify(m.search));
  ok(p + '首页头像 72×scale', near(m.homeAvatar.w, 72 * s), JSON.stringify(m.homeAvatar));
  ok(p + '回收页头 46×scale', near(m.recycleHead.h, 46 * s), JSON.stringify(m.recycleHead));
  ok(p + '分段钮 32×scale', near(m.seg.h, 32 * s), JSON.stringify(m.seg));
  ok(p + '备份钮 44×scale', near(m.backup.h, 44 * s), JSON.stringify(m.backup));
  ok(p + '子页顶距 35+fab', near(m.pcontent.padTop, 35 + 46 * s), String(m.pcontent.padTop));
  ok(p + '编辑顶距 155×scale', near(m.epad.padTop, 155 * s), String(m.epad.padTop));
  await page.screenshot({ path: `${SHOT}/${t.name}.png` });
  await ctx.close();
}
await browser.close();
chk.finish('probe_web_bigscreen_chrome');
