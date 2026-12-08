// 波次2 W3 探针合并（2026-12-07 退役审计 §1.3）：safearea 三支合一（按需档，须 stage-root 夹具参数，见各段头注）。
// 各段原文整段包为 async 函数顺序执行，断言零删、判据不变；
// 段退出码聚合，任一段红则整支红。分级登记 tests/l1_manifest.json。
import { chromium } from 'playwright-core';
import fs from 'node:fs';
import path from 'node:path';
import { makeChecker } from './lib/harness.mjs';

async function seg_editor_toprow_safearea() {
// 探针（Web 编辑器顶行簇安全区收口，fix_web_editor_toprow_safearea）：
// 浮动面线（fix_web_float_safearea_sides §5）表外登记的同病簇——
// .editor-fab.left/.right（两侧 16 写死）、.editor-menu-panel /
// .editor-export-panel（right 16 写死、须与右 fab 右缘对齐）、
// 用法：node probe_editor_toprow_safearea.mjs <stage-root>

const exe = process.env.CHROME_EXE || '/usr/bin/chromium';
const stage = process.argv[2] || '/tmp/toprowstage';
const browser = await chromium.launch({
  executablePath: exe,
  args: ['--no-sandbox'],
});
const L = (...a) => console.log(...a);
const r1 = (n) => Math.round(n * 10) / 10;

const CONFIGS = [
  { name: 'portrait', w: 393, h: 852,
    insets: { top: 59, left: 0, bottom: 34, right: 0 } },
  { name: 'landscape', w: 852, h: 393,
    insets: { top: 0, left: 59, bottom: 21, right: 59 } },
];

async function trySetInsets(session, insets) {
  const variants = [
    ['Emulation.setSafeAreaInsetsOverride', { insets }],
    ['Emulation.setSafeAreaInsets', { safeAreaInsets: insets }],
    ['Emulation.setSafeAreaInsets', { insets }],
  ];
  for (const [m, p] of variants) {
    try { await session.send(m, p); return m; } catch (e) { /* 下一形态 */ }
  }
  return null;
}

function readStage(version) {
  const dir = path.join(stage, version);
  return ['tokens', 'base', 'editor', 'panels']
    .map((n) => fs.readFileSync(path.join(dir, 'styles', `${n}.css`), 'utf8'))
    .join('\n');
}

const BODY = `
<button class="editor-fab left" id="t-fab-l"></button>
<button class="editor-fab right" id="t-fab-r"></button>
<div class="editor-title-dock" id="t-dock"><div style="width:10px;height:10px"></div></div>
<div class="editor-menu-panel" id="t-menu"><div class="menu-inner"></div></div>
<div class="editor-export-panel" id="t-export"><div class="export-inner"></div></div>`;

async function measure(page) {
  return page.evaluate(() => {
    const out = {};
    const rect = (id) => {
      const el = document.getElementById(id);
      el.style.animation = 'none';
      el.style.transition = 'none';
      const r = el.getBoundingClientRect();
      return { left: r.left, rightGap: innerWidth - r.right };
    };
    out.fabL = rect('t-fab-l');
    out.fabR = rect('t-fab-r');
    out.menu = rect('t-menu');
    out.exportP = rect('t-export');
    out.dock = rect('t-dock');
    // 面板右缘与右 fab 右缘对齐差（两 rect 的 rightGap 之差）
    out.alignMenu = out.menu.rightGap - out.fabR.rightGap;
    out.alignExport = out.exportP.rightGap - out.fabR.rightGap;
    // env 注入对账
    const d = document.createElement('div');
    d.style.cssText = 'position:fixed;top:0;left:0;visibility:hidden;'
      + 'padding-top:env(safe-area-inset-top);padding-bottom:env(safe-area-inset-bottom);'
      + 'padding-left:env(safe-area-inset-left);padding-right:env(safe-area-inset-right)';
    document.body.appendChild(d);
    const ecs = getComputedStyle(d);
    out.env = { top: parseFloat(ecs.paddingTop), bottom: parseFloat(ecs.paddingBottom),
                left: parseFloat(ecs.paddingLeft), right: parseFloat(ecs.paddingRight) };
    d.remove();
    return out;
  });
}

const checker = makeChecker();
for (const version of ['before', 'after']) {
  const css = readStage(version);
  for (const cfg of CONFIGS) {
    const ctx = await browser.newContext({
      viewport: { width: cfg.w, height: cfg.h },
      deviceScaleFactor: 3, isMobile: true, hasTouch: true,
      userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) '
        + 'AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1',
    });
    const meta = '<meta name="viewport" content="width=device-width, '
      + 'initial-scale=1, viewport-fit=cover">';
    const page = await ctx.newPage();
    const session = await ctx.newCDPSession(page);
    const how = await trySetInsets(session, cfg.insets);
    await page.setContent(`${meta}<style>${css}</style>${BODY}`,
      { waitUntil: 'load' });
    await page.waitForTimeout(400);
    const m = await measure(page);
    const envOk = m.env.top === cfg.insets.top && m.env.bottom === cfg.insets.bottom
      && m.env.left === cfg.insets.left && m.env.right === cfg.insets.right;
    if (!envOk) checker.bump();
    L(`[${version}/${cfg.name}] cdp=${how} env=${envOk ? 'OK' : 'FAIL ' + JSON.stringify(m.env)}`);
    L(`  fabL=${r1(m.fabL.left)} fabR=${r1(m.fabR.rightGap)} menuR=${r1(m.menu.rightGap)}`
      + ` exportR=${r1(m.exportP.rightGap)} alignMenu=${r1(m.alignMenu)} alignExport=${r1(m.alignExport)}`
      + ` dockL=${r1(m.dock.left)} dockR=${r1(m.dock.rightGap)}`);
    const land = cfg.name === 'landscape';
    const expSide = version === 'after' && land ? 59 : 16;
    const expDock = version === 'after' && land ? 105 : 62;
    const checks = [
      ['fabL.left', m.fabL.left, expSide],
      ['fabR.right', m.fabR.rightGap, expSide],
      ['menu.right', m.menu.rightGap, expSide],
      ['export.right', m.exportP.rightGap, expSide],
      ['alignMenu', m.alignMenu, 0],
      ['alignExport', m.alignExport, 0],
      ['dock.left', m.dock.left, expDock],
      ['dock.right', m.dock.rightGap, expDock],
    ];
    for (const [name, got, want] of checks) {
      if (Math.abs(got - want) > 0.6) {
        checker.bump();
        L(`  ✗ ${name}: got ${r1(got)} want ${want}`);
      }
    }
    await ctx.close();
  }
}
await browser.close();
L(checker.fails === 0 ? 'PROBE PASS' : `PROBE FAIL (${checker.fails})`);
return (checker.fails === 0 ? 0 : 1);
  return 0;
}

async function seg_float_safearea() {
// 探针（Web 浮动面安全区两侧公式，fix_web_float_safearea_sides）：
// 救援普查 §3 登记的层外同病面——#mn-swupd（外壳）、应用
// toast（.backup-toast）、只读横幅（.storage-readonly-banner）、
// 手势提示条（.gesture-hint）、存储阻断面（.storage-blocked）、
// 用法：node probe_float_safearea.mjs <stage-root>

const exe = process.env.CHROME_EXE || '/usr/bin/chromium';
const stage = process.argv[2] || '/tmp/floatstage';
const browser = await chromium.launch({
  executablePath: exe,
  args: ['--no-sandbox'],
});
const L = (...a) => console.log(...a);
const r1 = (n) => Math.round(n * 10) / 10;

const CONFIGS = [
  { name: 'portrait', w: 393, h: 852,
    insets: { top: 59, left: 0, bottom: 34, right: 0 } },
  { name: 'landscape', w: 852, h: 393,
    insets: { top: 0, left: 59, bottom: 21, right: 59 } },
];

async function trySetInsets(session, insets) {
  const variants = [
    ['Emulation.setSafeAreaInsetsOverride', { insets }],
    ['Emulation.setSafeAreaInsets', { safeAreaInsets: insets }],
    ['Emulation.setSafeAreaInsets', { insets }],
  ];
  for (const [m, p] of variants) {
    try { await session.send(m, p); return m; } catch (e) { /* 下一形态 */ }
  }
  return null;
}

function readStage(version) {
  const dir = path.join(stage, version);
  const html = fs.readFileSync(path.join(dir, 'index.html'), 'utf8');
  const shellCss = [...html.matchAll(/<style[^>]*>([\s\S]*?)<\/style>/g)]
    .map((m) => m[1]).join('\n');
  const appCss = ['tokens', 'base', 'panels']
    .map((n) => fs.readFileSync(path.join(dir, 'styles', `${n}.css`), 'utf8'))
    .join('\n');
  return { shellCss, appCss };
}

const APP_BODY = `
<div class="backup-toast" id="f-toast"><span class="backup-toast-text">备份完成</span></div>
<div class="storage-readonly-banner" id="f-ro">当前为只读模式</div>
<div class="gesture-hint" id="f-gh"><span class="gesture-hint-text">手势提示</span></div>
<div class="storage-blocked" id="f-sb"><div>存储不可用</div></div>
<div class="eb-badge" id="f-ebb"></div>
<div class="eb-panel" id="f-ebp"></div>
<button class="diag-export-btn" id="f-deb">导出日志</button>`;

async function measure(page, part) {
  return page.evaluate((part) => {
    const out = {};
    const rect = (id) => {
      const el = document.getElementById(id);
      el.style.animation = 'none';
      const r = el.getBoundingClientRect();
      return { left: r.left, rightGap: innerWidth - r.right,
               bottomGap: innerHeight - r.bottom };
    };
    if (part === 'app') {
      out.toast = rect('f-toast');
      out.readonly = rect('f-ro');
      out.gesture = rect('f-gh');
      out.ebBadge = rect('f-ebb');
      out.ebPanel = rect('f-ebp');
      out.diagBtn = rect('f-deb');
      const sb = document.getElementById('f-sb');
      const cs = getComputedStyle(sb);
      out.blockedPad = { left: parseFloat(cs.paddingLeft),
                         right: parseFloat(cs.paddingRight) };
    } else {
      const sw = document.getElementById('mn-swupd');
      sw.style.animation = 'none';
      const r = sw.getBoundingClientRect();
      out.swupd = { left: r.left, rightGap: innerWidth - r.right };
    }
    // env 注入对账
    const d = document.createElement('div');
    d.style.cssText = 'position:fixed;top:0;left:0;visibility:hidden;'
      + 'padding-top:env(safe-area-inset-top);padding-bottom:env(safe-area-inset-bottom);'
      + 'padding-left:env(safe-area-inset-left);padding-right:env(safe-area-inset-right)';
    document.body.appendChild(d);
    const ecs = getComputedStyle(d);
    out.env = { top: parseFloat(ecs.paddingTop), bottom: parseFloat(ecs.paddingBottom),
                left: parseFloat(ecs.paddingLeft), right: parseFloat(ecs.paddingRight) };
    d.remove();
    return out;
  }, part);
}

const checker = makeChecker();
for (const version of ['before', 'after']) {
  const { shellCss, appCss } = readStage(version);
  for (const cfg of CONFIGS) {
    const ctx = await browser.newContext({
      viewport: { width: cfg.w, height: cfg.h },
      deviceScaleFactor: 3, isMobile: true, hasTouch: true,
      userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) '
        + 'AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1',
    });
    const meta = '<meta name="viewport" content="width=device-width, '
      + 'initial-scale=1, viewport-fit=cover">';
    // 应用面
    const p1 = await ctx.newPage();
    const s1 = await ctx.newCDPSession(p1);
    const how = await trySetInsets(s1, cfg.insets);
    await p1.setContent(`${meta}<style>${appCss}</style>${APP_BODY}`,
      { waitUntil: 'load' });
    await p1.waitForTimeout(400);
    const app = await measure(p1, 'app');
    // 外壳面（#mn-swupd 合成元素挂外壳样式）
    const p2 = await ctx.newPage();
    const s2 = await ctx.newCDPSession(p2);
    await trySetInsets(s2, cfg.insets);
    await p2.setContent(`${meta}<style>${shellCss}</style>`
      + '<div id="mn-swupd"><span class="mn-swupd-text">有新版本</span></div>',
      { waitUntil: 'load' });
    await p2.waitForTimeout(400);
    const shell = await measure(p2, 'shell');
    const envOk = app.env.top === cfg.insets.top && app.env.bottom === cfg.insets.bottom
      && app.env.left === cfg.insets.left && app.env.right === cfg.insets.right;
    if (!envOk) checker.bump();
    const bar = (o) => `${r1(o.left)}/${r1(o.rightGap)}`;
    L(`[${version}/${cfg.name}] cdp=${how} env=${envOk ? 'OK' : 'FAIL ' + JSON.stringify(app.env)}`);
    L(`  toast=${bar(app.toast)} readonly=${bar(app.readonly)} gesture=${bar(app.gesture)}`
      + ` blockedPad=${r1(app.blockedPad.left)}/${r1(app.blockedPad.right)}`
      + ` ebBadgeR=${r1(app.ebBadge.rightGap)} ebPanelR=${r1(app.ebPanel.rightGap)}`
      + ` diagBtnR=${r1(app.diagBtn.rightGap)} swupd=${bar(shell.swupd)}`);
    // 期望对账
    const land = cfg.name === 'landscape';
    const expBar = version === 'after' && land ? 59 : 16;
    const expBlocked = (version === 'after' && land ? 83 : 24);
    const expRight = expBar;
    const checks = [
      ['toast.left', app.toast.left, expBar], ['toast.right', app.toast.rightGap, expBar],
      ['readonly.left', app.readonly.left, expBar], ['readonly.right', app.readonly.rightGap, expBar],
      ['gesture.left', app.gesture.left, expBar], ['gesture.right', app.gesture.rightGap, expBar],
      ['blocked.padL', app.blockedPad.left, expBlocked], ['blocked.padR', app.blockedPad.right, expBlocked],
      ['ebBadge.right', app.ebBadge.rightGap, expRight], ['ebPanel.right', app.ebPanel.rightGap, expRight],
      ['diagBtn.right', app.diagBtn.rightGap, expRight],
      ['swupd.left', shell.swupd.left, expBar], ['swupd.right', shell.swupd.rightGap, expBar],
    ];
    for (const [name, got, want] of checks) {
      if (Math.abs(got - want) > 0.6) {
        checker.bump();
        L(`  ✗ ${name}: got ${r1(got)} want ${want}`);
      }
    }
    await ctx.close();
  }
}
await browser.close();
L(checker.fails === 0 ? 'PROBE PASS' : `PROBE FAIL (${checker.fails})`);
return (checker.fails === 0 ? 0 : 1);
  return 0;
}

async function seg_rescue_safearea() {
// 探针（救援层安全区，fix_rescue_safearea_census）：
// Web 救援层（index.html 外壳：看门狗救援条 #mn-rescue-bar
// + ?rescue=1 救援面板 #mn-rescue）在带刘海视口下的安全
// 区实测——CDP Emulation.setSafeAreaInsetsOverride
// 用法：node probe_rescue_safearea.mjs <base-url>

const exe = process.env.CHROME_EXE
  || '/usr/bin/chromium';
const base = process.argv[2] || 'http://localhost:8107';
const browser = await chromium.launch({
  executablePath: exe,
  args: ['--no-sandbox'],
});
const L = (...a) => console.log(...a);

const CONFIGS = [
  { name: 'portrait', w: 393, h: 852,
    insets: { top: 59, left: 0, bottom: 34, right: 0 } },
  { name: 'landscape', w: 852, h: 393,
    insets: { top: 0, left: 59, bottom: 21, right: 59 } },
];

async function trySetInsets(session, insets) {
  // 方法名以 tree Chromium 154 的 /json/protocol 实查
  // 为准：Emulation.setSafeAreaInsetsOverride
  // { insets: SafeAreaInsets{top,left,bottom,right} }。
  const variants = [
    ['Emulation.setSafeAreaInsetsOverride', { insets }],
    ['Emulation.setSafeAreaInsets', { safeAreaInsets: insets }],
    ['Emulation.setSafeAreaInsets', { insets }],
  ];
  for (const [m, p] of variants) {
    try {
      await session.send(m, p);
      return m;
    } catch (e) { /* 下一形态 */ }
  }
  return null;
}

async function envProbe(page) {
  return page.evaluate(() => {
    const d = document.createElement('div');
    d.style.cssText = 'position:fixed;top:0;left:0;visibility:hidden;'
      + 'padding-top:env(safe-area-inset-top);'
      + 'padding-bottom:env(safe-area-inset-bottom);'
      + 'padding-left:env(safe-area-inset-left);'
      + 'padding-right:env(safe-area-inset-right)';
    document.body.appendChild(d);
    const cs = getComputedStyle(d);
    const out = {
      top: parseFloat(cs.paddingTop),
      bottom: parseFloat(cs.paddingBottom),
      left: parseFloat(cs.paddingLeft),
      right: parseFloat(cs.paddingRight),
    };
    d.remove();
    return out;
  });
}

const r1 = (n) => Math.round(n * 10) / 10;

for (const version of ['before', 'after']) {
  for (const cfg of CONFIGS) {
    const ctx = await browser.newContext({
      viewport: { width: cfg.w, height: cfg.h },
      deviceScaleFactor: 3,
      isMobile: true,
      hasTouch: true,
      userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 '
        + 'like Mac OS X) AppleWebKit/605.1.15 (KHTML, '
        + 'like Gecko) Version/18.0 Mobile/15E148 Safari/604.1',
    });
    // ── 面板 ──
    const page = await ctx.newPage();
    const s1 = await ctx.newCDPSession(page);
    const how = await trySetInsets(s1, cfg.insets);
    await page.goto(`${base}/${version}/?rescue=1`,
      { waitUntil: 'load' });
    await page.waitForSelector('.mn-rescue-card',
      { timeout: 10000 });
    const env = await envProbe(page);
    const envOk = env.top === cfg.insets.top
      && env.bottom === cfg.insets.bottom
      && env.left === cfg.insets.left
      && env.right === cfg.insets.right;
    const panel = await page.evaluate(() => {
      const ov = document.getElementById('mn-rescue');
      const card = ov.querySelector('.mn-rescue-card');
      const cs = getComputedStyle(ov);
      const r = card.getBoundingClientRect();
      const btns = ov.querySelectorAll(
        '.mn-rescue-actions button');
      const b = btns[btns.length - 1]
        .getBoundingClientRect();
      return {
        pad: {
          t: parseFloat(cs.paddingTop),
          r: parseFloat(cs.paddingRight),
          b: parseFloat(cs.paddingBottom),
          l: parseFloat(cs.paddingLeft),
        },
        card: {
          left: r.left, top: r.top,
          rightGap: innerWidth - r.right,
          bottomGap: innerHeight - r.bottom,
        },
        lastBtnBottomGap: innerHeight - b.bottom,
      };
    });
    L(`[${version}/${cfg.name}] cdp=${how} env注入`
      + `=${envOk ? 'OK' : 'FAIL ' + JSON.stringify(env)}`);
    L(`  panel pad t/r/b/l = ${r1(panel.pad.t)}/`
      + `${r1(panel.pad.r)}/${r1(panel.pad.b)}/`
      + `${r1(panel.pad.l)}`);
    L(`  panel card left/top/rightGap/bottomGap = `
      + `${r1(panel.card.left)}/${r1(panel.card.top)}/`
      + `${r1(panel.card.rightGap)}/`
      + `${r1(panel.card.bottomGap)}`
      + ` lastBtnBottomGap=${r1(panel.lastBtnBottomGap)}`);
    // ── 救援条（看门狗 12s）──
    const page2 = await ctx.newPage();
    const s2 = await ctx.newCDPSession(page2);
    await trySetInsets(s2, cfg.insets);
    await page2.goto(`${base}/${version}/`,
      { waitUntil: 'load' });
    await page2.waitForSelector('#mn-rescue-bar',
      { timeout: 25000 });
    const bar = await page2.evaluate(() => {
      const el = document.getElementById('mn-rescue-bar');
      const r = el.getBoundingClientRect();
      return {
        left: r.left,
        rightGap: innerWidth - r.right,
        bottomGap: innerHeight - r.bottom,
      };
    });
    L(`  bar left/rightGap/bottomGap = ${r1(bar.left)}/`
      + `${r1(bar.rightGap)}/${r1(bar.bottomGap)}`);
    await ctx.close();
  }
}
await browser.close();
L('DONE');
  return 0;
}

let __fails = 0;
console.log('===== SEG editor_toprow_safearea =====');
try { __fails += (await seg_editor_toprow_safearea()) ? 1 : 0; } catch (e) { console.log('SEG editor_toprow_safearea ERROR', String(e).slice(0, 300)); __fails++; }
console.log('===== SEG float_safearea =====');
try { __fails += (await seg_float_safearea()) ? 1 : 0; } catch (e) { console.log('SEG float_safearea ERROR', String(e).slice(0, 300)); __fails++; }
console.log('===== SEG rescue_safearea =====');
try { __fails += (await seg_rescue_safearea()) ? 1 : 0; } catch (e) { console.log('SEG rescue_safearea ERROR', String(e).slice(0, 300)); __fails++; }
console.log(__fails === 0 ? 'ALL PASS' : `MERGED FAILURES: ${__fails}`);
process.exit(__fails === 0 ? 0 : 1);
