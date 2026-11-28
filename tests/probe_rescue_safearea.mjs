// 探针（救援层安全区，fix_rescue_safearea_census）：
// Web 救援层（index.html 外壳：看门狗救援条 #mn-rescue-bar
// + ?rescue=1 救援面板 #mn-rescue）在带刘海视口下的安全
// 区实测——CDP Emulation.setSafeAreaInsetsOverride
// 注入 iPhone
// 15 Pro 级运行时 inset（竖屏 top59/bottom34、横屏
// left59/right59/bottom21），量测：
//   ① env 探针元素四边 computed padding 与注入值对账
//      （证注入生效、非纸面）；
//   ② 面板：遮罩四边 computed padding + 卡四边到视口
//      缘距离 + 末位动作钮距视口底距离；
//   ③ 救援条：条三边到视口缘距离（条由看门狗在应用
//      未启动 12s 后出——本探针只服 index.html、模块
//      脚本 404 即应用永不启动，条必出）。
// 用法：node probe_rescue_safearea.mjs <base-url>
//   base 下须有 before/ 与 after/ 两版 index.html。
// Chromium 口径（tree）。
import { chromium } from 'playwright-core';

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
