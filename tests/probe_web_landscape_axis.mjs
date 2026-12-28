// Web 全页横屏同步探针（2026-12-28）：正文缘距统一
// 66 距屏（首页/子页/扩展同账）、右钮认钮心 31
// （46 钮右缘 8、56 钮右缘 3）、双栏分隔线居槽
// 中、切换过渡 0.3s、大屏页眉轴（1130 档不偏、
// 经典滚动条认 axis-w 不漂）、扩展 sheet 入子页
// 族（cap 1020/槽距 28/关闭钮入栏）、--mn-sbw
// 全局写入冷启在位。证据层：Playwright 设备模拟
// + 真实样式表/面板注入样式原文，非真机 Safari。
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { launchBrowser, makeChecker } from './lib/harness.mjs';

const chk = makeChecker('plain'); const ok = chk.ok;
const root = path.join(path.dirname(fileURLToPath(import.meta.url)), '..');
const css = ['tokens', 'base', 'panels'].map((n) =>
  fs.readFileSync(path.join(root, `rust/apps/web/styles/${n}.css`), 'utf8')).join('\n');
const panelJs = fs.readFileSync(path.join(root, 'rust/apps/web/plugin-host/panel.js'), 'utf8');
const panelStyle = panelJs.match(/root\.innerHTML = `<style>([\s\S]*?)<\/style>/)[1];
const indexHtml = fs.readFileSync(path.join(root, 'rust/apps/web/index.html'), 'utf8');
const sbwScript = indexHtml.match(/<script>(\(function\(\)\{var w=[\s\S]*?)<\/script>/)[1];

const fixture = `<!DOCTYPE html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<script>${sbwScript}</script><style>${css}</style><style>${panelStyle}</style></head>
<body>
<header><h1 class="page-title"><span class="home-avatar-wrap" id="avatar" style="display:block;width:56px;height:56px"></span></h1>
<button class="glass-search-trigger" id="search">s</button></header>
<main class="container" id="home"><div class="list-group"><div id="home-card" style="height:40px;background:#888"></div></div></main>
<div class="page-content cq" id="sub"><div class="set-groups" id="setg">
<div id="g1" style="height:120px;background:#999"></div><div id="g2" style="height:120px;background:#aaa"></div></div>
<div class="backup-groups" id="bkg"><div id="b1" style="height:60px;background:#bbb"></div><div id="b2" style="height:60px;background:#ccc"></div></div></div>
<button class="editor-fab left" id="fab" style="width:46px;height:46px">‹</button>
<div id="mn-plugin-panel" style="position:fixed;inset:0;display:flex;align-items:flex-end;justify-content:center">
<div class="mn-sheet" id="sheet"><div style="display:flex;justify-content:space-between"><strong>扩展</strong>
<button data-act="close" id="close">关闭</button></div>
<div class="mn-cols" id="cols"><div id="c1" style="height:50px;background:#999"></div><div id="c2" style="height:50px;background:#aaa"></div></div>
</div></div>
<div style="height:200vh"></div>
</body></html>`;

const browser = await launchBrowser();
const near = (a, b, t = 1.5) => Math.abs(a - b) <= t;

async function measure(vp, opts = {}) {
  const ctx = await browser.newContext({ viewport: vp, hasTouch: true, isMobile: !!opts.mobile });
  const page = await ctx.newPage();
  await page.setContent(fixture, { waitUntil: 'load' });
  if (opts.safe) await page.evaluate(() => {
    document.documentElement.style.setProperty('--rail-safe-left', '59px');
    document.documentElement.style.setProperty('--rail-safe-right', '59px');
  });
  await page.waitForTimeout(450); // padding 0.3s 过渡落定后量测
  const m = await page.evaluate(() => {
    const r = (id) => { const b = document.getElementById(id).getBoundingClientRect();
      return { l: b.left, r: b.right, w: b.width, cx: b.left + b.width / 2 }; };
    const cs = (id, p, pseudo) => getComputedStyle(document.getElementById(id), pseudo)[p];
    return {
      iw: innerWidth, cw: document.documentElement.clientWidth,
      sbw: getComputedStyle(document.documentElement).getPropertyValue('--mn-sbw').trim(),
      home: (() => { const b = document.getElementById('home').getBoundingClientRect(); const c = getComputedStyle(document.getElementById('home')); return { l: b.left + parseFloat(c.paddingLeft), r: b.right - parseFloat(c.paddingRight), w: b.width }; })(), sub: r('setg'), sheet: r('sheet'), cols: r('cols'),
      c1: r('c1'), c2: r('c2'), b1: r('b1'), b2: r('b2'),
      avatar: r('avatar'), search: r('search'), fab: r('fab'), close: r('close'),
      titlePadL: parseFloat(cs('avatar', 'paddingLeft')) ,
      pageTitlePadL: parseFloat(getComputedStyle(document.querySelector('.page-title')).paddingLeft),
      containerPadL: parseFloat(cs('home', 'paddingLeft')),
      trans: cs('home', 'transitionDuration'), subTrans: cs('sub', 'transitionDuration'),
      rule: cs('setg', 'columnRuleWidth') + ' ' + cs('setg', 'columnRuleStyle'),
      bkLineLeft: parseFloat(cs('bkg', 'left', '::before')),
      colsGap: parseFloat(cs('cols', 'columnGap')),
      colsLine: cs('cols', 'left', '::before'),
    };
  });
  await ctx.close();
  return m;
}

// 852 横屏（安全区 59 模拟刘海侧）
const m = await measure({ width: 852, height: 393 }, { mobile: true, safe: true });
console.log('852:', JSON.stringify(m));
ok('sbw 全局写入在位（冷启首页）', m.sbw !== '', m.sbw);
ok('首页正文左缘距屏 66', near(m.home.l, 66), m.home.l);
ok('首页正文右缘距屏 66', near(m.iw - m.home.r, 66), m.iw - m.home.r);
ok('子页正文左缘距屏 66', near(m.sub.l, 66), m.sub.l);
ok('子页正文右缘距屏 66', near(m.iw - m.sub.r, 66), m.iw - m.sub.r);
ok('扩展正文左缘距屏 66', near(m.cols.l, 66), m.cols.l);
ok('扩展正文右缘距屏 66', near(m.iw - m.cols.r, 66), m.iw - m.cols.r);
ok('首页 56 钮钮心距屏 31', near(m.iw - m.avatar.cx, 31), m.iw - m.avatar.cx);
ok('首页搜索钮钮心距屏 31', near(m.iw - m.search.cx, 31), m.iw - m.search.cx);
ok('子页 46 钮右缘距屏 8', near(m.iw - m.fab.r, 8), m.iw - m.fab.r);
ok('扩展关闭钮右缘距屏 8', near(m.iw - m.close.r, 8), m.iw - m.close.r);
ok('首页正文与钮净空 ≥0（实测 7）', near((m.avatar.l - m.home.r), 7), m.avatar.l - m.home.r);
ok('子页正文与钮净空 12', near(m.fab.l - m.sub.r, 12), m.fab.l - m.sub.r);
ok('扩展双列槽距 28', near(m.c2.l - m.c1.r, 28), m.c2.l - m.c1.r);
ok('扩展分隔线居槽中', near(parseFloat(m.colsLine), m.cols.w / 2), m.colsLine);
ok('备份分隔线居槽中', near(m.bkLineLeft, (m.b1.r + m.b2.l) / 2 - m.b1.l + (m.b1.l - m.sub.l)), m.bkLineLeft);
ok('设置双列分隔线在位', m.rule.startsWith('1px solid'), m.rule);
ok('切换过渡 0.3s（首页/子页）', m.trans === '0.3s' && m.subTrans === '0.3s', m.trans + '/' + m.subTrans);

// 大屏 1160（1130–1207 旧偏 4 档）
const d = await measure({ width: 1160, height: 800 });
console.log('1160:', JSON.stringify(d));
ok('1160 页眉轴距 36（不偏 4）', near(d.pageTitlePadL, 36), d.pageTitlePadL);
ok('1160 扩展 sheet cap 1020', near(d.sheet.w, 1020), d.sheet.w);

// 大屏 1440 经典滚动条：轴认 client 宽不漂
const e = await measure({ width: 1440, height: 900 });
console.log('1440:', JSON.stringify(e));
ok('1440 sbw 实测写入', parseFloat(e.sbw) === e.iw - e.cw, e.sbw);
ok('1440 页眉轴=容器边框缘+36', near(e.pageTitlePadL - 36, (e.cw - 1240) / 2), e.pageTitlePadL);
ok('1440 扩展 sheet cap 1020 不恒 720', near(e.sheet.w, 1020), e.sheet.w);

// 负对照：竖屏 393 首页内距不入横屏口径
const p = await measure({ width: 393, height: 852 }, { mobile: true });
console.log('393:', JSON.stringify(p));
ok('竖屏负对照：容器内距 16', near(p.containerPadL, 16), p.containerPadL);

await browser.close();
console.log(`probe_web_landscape_axis: ${chk.pass}/${chk.total} pass`);
process.exit(chk.fails ? 1 : 0);
