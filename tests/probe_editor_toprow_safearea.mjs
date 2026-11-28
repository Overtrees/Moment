// 探针（Web 编辑器顶行簇安全区收口，fix_web_editor_toprow_safearea）：
// 浮动面线（fix_web_float_safearea_sides §5）表外登记的同病簇——
// .editor-fab.left/.right（两侧 16 写死）、.editor-menu-panel /
// .editor-export-panel（right 16 写死、须与右 fab 右缘对齐）、
// .editor-title-dock（left/right 62 写死 = 16 边距 + 46 fab 宽）
// ——改走 tokens.css 顶行 inset 变量对（--editor-top-inset-left/
// right = max(16px, env(safe-area-inset-*))）的派生后，在带刘海
// 视口下的横向几何实测。
// CDP Emulation.setSafeAreaInsetsOverride 注入 iPhone 15 Pro 级
// inset（竖屏 top59/bottom34/两侧0、横屏 left59/right59/bottom21），
// 与 probe_float_safearea.mjs 同方法同注入档。
// 量法：合成元素挂真实样式表级联（tokens→base→editor→panels，
// 与应用拼接同序），动画/过渡置 none 后读 rect 边距；env 探针
// 元素逐跑对账注入值（证注入生效）。
// 期望：竖屏 before == after 逐值相同（fab 16/16、面板右 16、
// 面板−fab 对齐差 0、dock 预留 62/62）；横屏 before = 竖屏同值
// （写死原值、病灶），after = fab 59/59、面板右 59、对齐差 0、
// dock 预留 105/105（59 + 46）。
// 用法：node probe_editor_toprow_safearea.mjs <stage-root>
//   stage-root 下须有 before/ 与 after/，各含
//   styles/{tokens,base,editor,panels}.css。
// Chromium 口径（tree），WebKit 终判留真机格。
import { chromium } from 'playwright-core';
import fs from 'node:fs';
import path from 'node:path';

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

let failures = 0;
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
    if (!envOk) failures += 1;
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
        failures += 1;
        L(`  ✗ ${name}: got ${r1(got)} want ${want}`);
      }
    }
    await ctx.close();
  }
}
await browser.close();
L(failures === 0 ? 'PROBE PASS' : `PROBE FAIL (${failures})`);
process.exit(failures === 0 ? 0 : 1);
