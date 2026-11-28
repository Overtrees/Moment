// 探针（Web 浮动面安全区两侧公式，fix_web_float_safearea_sides）：
// 救援普查 §3 登记的层外同病面——#mn-swupd（外壳）、应用
// toast（.backup-toast）、只读横幅（.storage-readonly-banner）、
// 手势提示条（.gesture-hint）、存储阻断面（.storage-blocked）、
// 错误徽章/面板（.eb-badge/.eb-panel）、诊断导出钮
// （.diag-export-btn）——在带刘海视口下的两侧边距实测。
// CDP Emulation.setSafeAreaInsetsOverride 注入 iPhone 15 Pro
// 级 inset（竖屏 top59/bottom34/两侧0、横屏 left59/right59/
// bottom21），与 probe_rescue_safearea.mjs 同方法同注入档。
// 量法：合成元素挂真实样式表（外壳取 index.html 全部
// <style> 块；应用面取 tokens→base→panels 级联子集——被测
// 选择器只定义于 base/panels，editor.css 无同名规则，经
// grep 核实），动画置 none 后读 rect 边距 / computed
// padding；env 探针元素逐跑对账注入值（证注入生效）。
// 期望：竖屏 before == after 逐值相同（16、storage-blocked
// 24）；横屏 before = 16/24（写死原值），after = 59
// （storage-blocked = 59+24 = 83）。
// 用法：node probe_float_safearea.mjs <stage-root>
//   stage-root 下须有 before/ 与 after/，各含 index.html 与
//   styles/{tokens,base,panels}.css。
// Chromium 口径（tree），WebKit 终判留真机格。
import { chromium } from 'playwright-core';
import fs from 'node:fs';
import path from 'node:path';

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

let failures = 0;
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
    if (!envOk) failures += 1;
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
