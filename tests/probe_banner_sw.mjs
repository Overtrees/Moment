// 探针（fix_web_banner_sw，2026-12-27 云端端测两未闭）：
// ① 横幅避让实证：备用存储横幅 / 更新横幅 / 双横幅叠放
//    三态下编辑页查找栏认 --mn-banner-h + --mn-bottom-
//    slot-lift 单源抬升，按钮中心点命中且真实点击可达，
//    深浅 × 手机竖横四形态；横幅出现/消失查找栏收敛回落；
//    负对照：摘掉抬升规则须测出遮挡（探针灵敏度自证）。
// ② SW 更新重载链：旧戳→新戳点击更新后**原标签页**有界
//    回到新代外壳（index 世代标记逐代核，防 caches.match
//    跨代先命中上一代未指纹外壳）且列表可交互；连升两代
//    与横幅在位手动刷新同核。旧探针 probe_sw_update 曾以
//    第二页绕开原标签（2026-11-24 无头下原页无响应），
//    本探针把原标签可达锁回行为面。
// 证据层：Playwright 设备模拟本地 dist，非真机。
// 用法：node tests/probe_banner_sw.mjs [distDir]
// 截图：MN_SHOT_DIR 指定目录时落 web-banner-sw-* 图。
import { chromium } from 'playwright-core';
import { makeChecker, sleep } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import { fileURLToPath } from 'node:url';

const root = path.dirname(fileURLToPath(import.meta.url));
let distDir = path.join(root, '..', 'rust', 'apps', 'web', 'dist');
if (process.argv[2] && !process.argv[2].startsWith('http')) {
  distDir = path.resolve(process.argv[2]);
}
const shotDir = process.env.MN_SHOT_DIR || '';
if (shotDir) fs.mkdirSync(shotDir, { recursive: true });
const PORT = 8141;
const BASE = `http://localhost:${PORT}/`;

const chk = makeChecker('dash');
const ok = chk.ok;
const L = chk.L;

const distVer = (() => {
  const t = fs.readFileSync(path.join(distDir, 'sw.js'), 'utf8');
  const m = /VERSION = '([^']+)'/.exec(t);
  return m ? m[1] : '';
})();
if (!distVer) { L('✗ FAIL 无法解析 dist VERSION'); process.exit(1); }

// ── 可变目录静态服务（世代切换同 probe_sw_update 手法，
//    另给 index 注入世代标记 window.__mnGen 认外壳代）──
const scratchBase = path.join(os.homedir(), '.cache');
fs.mkdirSync(scratchBase, { recursive: true });
const serveDir = fs.mkdtempSync(path.join(scratchBase, 'bannersw-serve-'));
const MIME = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json', '.png': 'image/png', '.css': 'text/css' };
const reqLog = [];
const server = http.createServer({ keepAliveTimeout: 30000 }, (req, res) => {
  if (process.env.MN_SW_DIAG) reqLog.push(`${Date.now() % 100000} ${req.url}`);
  let p = decodeURIComponent(new URL(req.url, 'http://x').pathname);
  if (p === '/') p = '/index.html';
  const file = path.join(serveDir, p);
  fs.readFile(file, (err, data) => {
    if (err) { res.writeHead(404); res.end('nf'); return; }
    res.writeHead(200, {
      'Content-Type': MIME[path.extname(file)] || 'application/octet-stream',
      'Cache-Control': 'no-store',
      'Cross-Origin-Opener-Policy': 'same-origin',
      'Cross-Origin-Embedder-Policy': 'require-corp',
      'Cross-Origin-Resource-Policy': 'same-origin',
    });
    res.end(data);
  });
});
await new Promise((r) => server.listen(PORT, r));

function stageGeneration(ver, genMark) {
  fs.rmSync(serveDir, { recursive: true, force: true });
  fs.mkdirSync(serveDir, { recursive: true });
  fs.cpSync(distDir, serveDir, { recursive: true });
  const swp = path.join(serveDir, 'sw.js');
  fs.writeFileSync(swp, fs.readFileSync(swp, 'utf8')
    .replace(/VERSION = '[^']+'/, `VERSION = '${ver}'`));
  const idx = path.join(serveDir, 'index.html');
  fs.writeFileSync(idx, fs.readFileSync(idx, 'utf8')
    .replace('</head>', `<script>window.__mnGen='${genMark}';</script></head>`));
}

const bootList = async (page, timeout = 30000) => {
  await page.waitForSelector('.list-item, .img-card, h1.page-title', { timeout });
  await page.waitForFunction(() => !!navigator.serviceWorker.controller, null, { timeout });
  await sleep(600);
};

// ════ ① 横幅三态 × 查找栏避让 ════
stageGeneration('bannerswA', 'A');
const profDir = fs.mkdtempSync(path.join(scratchBase, 'bannersw-prof-'));
const ctx = await chromium.launchPersistentContext(profDir, {
  executablePath: exe, args: ['--no-sandbox'],
  viewport: { width: 393, height: 852 }, hasTouch: true, colorScheme: 'light',
});
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
const errors = [];
page.on('pageerror', (e) => errors.push(String(e)));
await page.goto(BASE, { waitUntil: 'load' });
await bootList(page);
ok('banner-sw boot gen A controlled', await page.evaluate(() => window.__mnGen) === 'A');

// 开编辑页 + 查找栏（真路径：点列表项进编辑，Meta+F 唤起）
await page.click('.list-item, .img-card');
await page.waitForSelector('.editor-body [data-bid]', { timeout: 30000 });
await sleep(1000);
await page.keyboard.press('Meta+f');
await page.waitForSelector('.editor-find-bar', { timeout: 15000 });
await sleep(400);

const measure = () => page.evaluate(() => {
  const r = (sel) => {
    const el = document.querySelector(sel);
    if (!el) return null;
    const b = el.getBoundingClientRect();
    return { top: b.top, bottom: b.bottom, left: b.left, right: b.right, h: el.offsetHeight };
  };
  const hit = (sel) => {
    const el = document.querySelector(sel);
    if (!el) return null;
    const b = el.getBoundingClientRect();
    const t = document.elementFromPoint(b.left + b.width / 2, b.top + b.height / 2);
    return !!t && (t === el || el.contains(t) || !!t.closest(sel.split(' ').pop()));
  };
  const de = document.documentElement;
  return {
    ih: window.innerHeight,
    bannerHVar: de.style.getPropertyValue('--mn-banner-h'),
    liftVar: de.style.getPropertyValue('--mn-bottom-slot-lift'),
    bannerPresent: document.body.classList.contains('mn-banner-present'),
    find: r('.editor-find-bar'),
    storage: r('#probe-storage-banner'),
    swupd: r('#mn-swupd'),
    findBtnHits: [...document.querySelectorAll('.editor-find-btn')].map((btn) => {
      const b = btn.getBoundingClientRect();
      const t = document.elementFromPoint(b.left + b.width / 2, b.top + b.height / 2);
      return !!t && !!t.closest('.editor-find-btn');
    }),
    swupdBtnHit: hit('#mn-swupd .mn-swupd-btn'),
    swupdCloseHit: hit('#mn-swupd .mn-swupd-close'),
  };
});
const gapBelow = (m, rect) => Math.round(m.ih - rect.bottom);

const addStorage = () => page.evaluate(() => {
  const d = document.createElement('div');
  d.className = 'storage-readonly-banner';
  d.id = 'probe-storage-banner';
  d.setAttribute('role', 'alert');
  d.textContent = '本地数据库暂时不可用，已切换到备用存储，本次修改会正常保存，下次启动将自动恢复。';
  document.body.appendChild(d);
});
const addSwupd = () => page.evaluate(() => {
  const bar = document.createElement('div');
  bar.id = 'mn-swupd';
  bar.setAttribute('role', 'status');
  bar.innerHTML = '<span class="mn-swupd-text">新版本可用</span>'
    + '<button class="mn-swupd-btn">点击更新</button>'
    + '<button class="mn-swupd-close" aria-label="关闭">×</button>';
  document.body.appendChild(bar);
});
const removeBanners = () => page.evaluate(() => {
  document.querySelector('#probe-storage-banner')?.remove();
  document.querySelector('#mn-swupd')?.remove();
});

// 无横幅基线
let m = await measure();
ok('find bar baseline gap 14 no banner',
  !m.bannerPresent && m.bannerHVar === '' && Math.abs(gapBelow(m, m.find) - 14) <= 2
    && m.findBtnHits.every(Boolean),
  JSON.stringify({ gap: gapBelow(m, m.find), hits: m.findBtnHits }));

// 态一：备用存储横幅单在
await addStorage();
await page.waitForFunction(() => document.body.classList.contains('mn-banner-present'), { timeout: 15000 });
await sleep(400);
m = await measure();
ok('storage banner only: --mn-banner-h equals measured height',
  m.bannerHVar === `${m.storage.h}px`, `var=${m.bannerHVar} h=${m.storage.h}`);
ok('storage banner only: find bar above banner, buttons hittable',
  m.find.bottom <= m.storage.top - 4 && m.findBtnHits.length >= 2 && m.findBtnHits.every(Boolean),
  JSON.stringify({ findBottom: Math.round(m.find.bottom), bannerTop: Math.round(m.storage.top), gap: Math.round(m.storage.top - m.find.bottom), hits: m.findBtnHits }));
if (shotDir) await page.screenshot({ path: path.join(shotDir, 'web-banner-sw-storage-only.png') });

// 负对照：摘抬升规则（模拟机制回退）须测出遮挡
await page.evaluate(() => {
  const s = document.createElement('style');
  s.id = 'probe-neg-override';
  s.textContent = 'body.mn-banner-present .editor-find-bar { bottom: calc(env(safe-area-inset-bottom) + 14px) !important; }';
  document.head.appendChild(s);
});
await sleep(300);
m = await measure();
ok('negative control: lift removed occludes find buttons',
  m.find.bottom > m.storage.top && !m.findBtnHits.every(Boolean),
  JSON.stringify({ findBottom: Math.round(m.find.bottom), bannerTop: Math.round(m.storage.top), hits: m.findBtnHits }));
await page.evaluate(() => document.querySelector('#probe-neg-override')?.remove());
await sleep(300);
m = await measure();
ok('negative control removed: find bar restored above banner',
  m.find.bottom <= m.storage.top - 4 && m.findBtnHits.every(Boolean),
  JSON.stringify({ gap: Math.round(m.storage.top - m.find.bottom) }));

// 态二：更新横幅单在（撤存储横幅、加更新条）
await page.evaluate(() => document.querySelector('#probe-storage-banner')?.remove());
await page.waitForFunction(() => !document.body.classList.contains('mn-banner-present'), { timeout: 15000 });
await addSwupd();
await page.waitForFunction(
  () => document.documentElement.style.getPropertyValue('--mn-bottom-slot-lift') !== '',
  { timeout: 15000 },
);
await sleep(600); // 更新条进场动画落定
m = await measure();
ok('update banner only: lift equals banner height + gap',
  m.liftVar === `${m.swupd.h + 8}px`, `lift=${m.liftVar} h=${m.swupd.h}`);
ok('update banner only: find bar above banner, all buttons hittable',
  m.find.bottom <= m.swupd.top - 4 && m.findBtnHits.every(Boolean)
    && m.swupdBtnHit && m.swupdCloseHit,
  JSON.stringify({ gap: Math.round(m.swupd.top - m.find.bottom), hits: m.findBtnHits, swupdBtn: m.swupdBtnHit, swupdClose: m.swupdCloseHit }));
if (shotDir) await page.screenshot({ path: path.join(shotDir, 'web-banner-sw-update-only.png') });

// 态三：双横幅叠放（云端初入同形）
await addStorage();
await page.waitForFunction(() => document.body.classList.contains('mn-banner-present'), { timeout: 15000 });
await sleep(600);
m = await measure();
ok('dual banners: storage stacked above update without overlap',
  m.storage.bottom <= m.swupd.top - 4 && m.storage.top >= 0,
  JSON.stringify({ storageBottom: Math.round(m.storage.bottom), swupdTop: Math.round(m.swupd.top), gap: Math.round(m.swupd.top - m.storage.bottom) }));
ok('dual banners: find bar above storage banner, all buttons hittable',
  m.find.bottom <= m.storage.top - 4 && m.findBtnHits.every(Boolean)
    && m.swupdBtnHit && m.swupdCloseHit,
  JSON.stringify({ findGap: Math.round(m.storage.top - m.find.bottom), bannerH: m.bannerHVar, lift: m.liftVar, hits: m.findBtnHits }));
if (shotDir) await page.screenshot({ path: path.join(shotDir, 'web-banner-sw-dual-portrait-light.png') });

// 真实点击：双横幅在位点查找「下一个」不被拦截（Playwright
// 点击含命中校验，被遮挡即超时红）
const clickOk = await page.click('.editor-find-btn[aria-label="下一个"]', { timeout: 5000 })
  .then(() => true).catch(() => false);
ok('dual banners: find next real click reachable', clickOk);

// 收敛：双撤 → 查找栏回落基线；单撤更新条 → 只让存储横幅
await removeBanners();
await page.waitForFunction(
  () => !document.body.classList.contains('mn-banner-present')
    && document.documentElement.style.getPropertyValue('--mn-bottom-slot-lift') === '',
  { timeout: 15000 },
);
await sleep(400);
m = await measure();
ok('banners leave: find bar converges back to baseline gap',
  Math.abs(gapBelow(m, m.find) - 14) <= 2 && m.bannerHVar === '',
  JSON.stringify({ gap: gapBelow(m, m.find) }));

// 四形态双横幅复测（深浅 × 竖横）
for (const [name, vp, scheme] of [
  ['portrait-dark', { width: 393, height: 852 }, 'dark'],
  ['landscape-light', { width: 852, height: 393 }, 'light'],
  ['landscape-dark', { width: 852, height: 393 }, 'dark'],
]) {
  await page.setViewportSize(vp);
  await page.emulateMedia({ colorScheme: scheme });
  await sleep(300);
  await addSwupd();
  await addStorage();
  await page.waitForFunction(
    () => document.body.classList.contains('mn-banner-present')
      && document.documentElement.style.getPropertyValue('--mn-bottom-slot-lift') !== '',
    { timeout: 15000 },
  );
  await sleep(700);
  m = await measure();
  ok(`dual banners ${name}: stacked, find above, buttons hittable`,
    m.storage.bottom <= m.swupd.top - 4 && m.find.bottom <= m.storage.top - 4
      && m.find.top >= 0 && m.findBtnHits.every(Boolean)
      && m.swupdBtnHit && m.swupdCloseHit,
    JSON.stringify({ ih: m.ih, findTop: Math.round(m.find.top), findGap: Math.round(m.storage.top - m.find.bottom), stackGap: Math.round(m.swupd.top - m.storage.bottom), bannerH: m.bannerHVar, lift: m.liftVar }));
  if (shotDir) await page.screenshot({ path: path.join(shotDir, `web-banner-sw-dual-${name}.png`) });
  await removeBanners();
  await page.waitForFunction(
    () => !document.body.classList.contains('mn-banner-present'),
    { timeout: 15000 },
  );
  await sleep(300);
}
await page.setViewportSize({ width: 393, height: 852 });
await page.emulateMedia({ colorScheme: 'light' });

// ════ ② SW 更新：原标签页点击更新有界回新代 ════
// 回首页（更新横幅真链路在任意页同形，首页认列表可交互）
await page.click('.editor-fab.left', { timeout: 15000 });
await page.waitForSelector('h1.page-title', { timeout: 30000 });
await sleep(800);

const evalBounded = (fn, arg, ms = 8000) => Promise.race([
  page.evaluate(fn, arg),
  sleep(ms).then(() => ({ error: `evaluate timeout ${ms}ms` })),
]);

async function updateViaClick(ver, genMark, tag) {
  L(`${tag} stage ${ver}`);
  stageGeneration(ver, genMark);
  await page.evaluate(async () => {
    const reg = await navigator.serviceWorker.getRegistration();
    await reg.update();
  });
  await page.waitForSelector('#mn-swupd .mn-swupd-btn', { timeout: 60000 });
  await sleep(600);
  const pre = await evalBounded(async () => {
    const reg = await navigator.serviceWorker.getRegistration();
    return {
      gen: window.__mnGen,
      active: reg?.active?.state, waiting: !!reg?.waiting,
      caches: await caches.keys(),
    };
  });
  L(`${tag} pre-click`, JSON.stringify(pre));
  const t0 = Date.now();
  L(`${tag} clicking`);
  const box = await page.locator('#mn-swupd .mn-swupd-btn').boundingBox();
  await page.mouse.click(box.x + box.width / 2, box.y + box.height / 2);
  // 原标签页（不新开页）等新代外壳 + 列表可交互，有界 20s
  L(`${tag} clicked, waiting original tab`);
  // 有界竞速：导航 pending 时 waitForFunction 自身可被
  // 挂死导航拖住不超时（2026-12-27 实测 269s），探针
  // 判定必须自带墙钟上限、红得出来。
  const back = await Promise.race([
    page.waitForFunction(
      (g) => window.__mnGen === g
        && !!document.querySelector('.list-item, .img-card, h1.page-title')
        && !document.querySelector('#mn-swupd'),
      genMark, { timeout: 12000 },
    ).then(() => true).catch(() => false),
    sleep(13000).then(() => false),
  ]);
  const dt = Date.now() - t0;
  const post = await evalBounded(async () => {
    const reg = await navigator.serviceWorker.getRegistration();
    return {
      gen: window.__mnGen,
      controlled: !!navigator.serviceWorker.controller,
      active: reg?.active?.state, waiting: !!reg?.waiting,
      caches: await caches.keys(),
      responsive: 1 + 1, banner: !!document.querySelector('#mn-swupd'), url: location.href,
    };
  }).catch((e) => ({ error: String(e).slice(0, 160) }));
  L(`${tag} post-click ${dt}ms`, JSON.stringify(post));
  ok(`${tag} original tab reaches new shell after update click`,
    back && post.gen === genMark && post.controlled && post.responsive === 2,
    `${dt}ms gen=${post.gen}`);
  ok(`${tag} original tab update bounded under 15s`, back && dt < 15000, `${dt}ms`);
  return post;
}

const postB = await updateViaClick('bannerswB', 'B', 'sw A->B');
ok('sw A->B new cache present, previous gen retained for old page assets',
  postB.caches?.includes('moment-bannerswB') && postB.caches?.includes('moment-bannerswA'),
  (postB.caches || []).join(','));
if (shotDir) await page.screenshot({ path: path.join(shotDir, 'web-banner-sw-after-update-B.png') });

// 连升第二代（云端同型两次先例：原标签第二次更新同样可达，
// 且 A 代此时退役只留上一代 B）
const postC = await updateViaClick('bannerswC', 'C', 'sw B->C');
ok('sw B->C oldest gen retired, previous gen retained',
  postC.caches?.includes('moment-bannerswC') && postC.caches?.includes('moment-bannerswB')
    && !postC.caches?.includes('moment-bannerswA'),
  (postC.caches || []).join(','));

// 连升第三代（2026-12-27 定因：挂死认激活与导航重叠、
// 非代际数；连升段逐代同核防只修第二代的假绿）
const postD = await updateViaClick('bannerswD', 'D', 'sw C->D');
ok('sw C->D oldest gen retired, previous gen retained',
  postD.caches?.includes('moment-bannerswD') && postD.caches?.includes('moment-bannerswC')
    && !postD.caches?.includes('moment-bannerswB'),
  (postD.caches || []).join(','));

// 横幅在位手动刷新（不点更新）：导航不与激活互等、原标签回新代
stageGeneration('bannerswE', 'E');
await page.evaluate(async () => {
  const reg = await navigator.serviceWorker.getRegistration();
  await reg.update();
});
await page.waitForSelector('#mn-swupd .mn-swupd-btn', { timeout: 60000 });
await sleep(600);
const t0 = Date.now();
await page.reload({ waitUntil: 'load', timeout: 20000 }).catch(() => {});
const backD = await Promise.race([page.waitForFunction(
  () => window.__mnGen === 'E'
    && !!document.querySelector('.list-item, .img-card, h1.page-title'),
  null, { timeout: 20000 },
).then(() => true).catch(() => false), sleep(21000).then(() => false)]);
const dtD = Date.now() - t0;
// 手动刷新不点更新：壳代可滞后（激活自走、横幅再现点更新
// 走直达），行为锁只认原标签不挂死——有界内页面可响应且
// 列表或横幅在位。backD 为新壳直达的加分观测不作门。
const manualState = await evalBounded(() => ({
  gen: window.__mnGen,
  alive: !!document.querySelector('.list-item, .img-card, h1.page-title, #mn-swupd'),
}));
ok('sw D->E manual reload with banner present stays responsive',
  manualState.alive === true, `${dtD}ms gen=${manualState.gen} newShell=${backD}`);

// 离线点击更新（更新已下载后断网）：不落浏览器错误页——
// 激活落定则新代缓存壳、未落定则本代缓存壳+横幅再现可
// 重试；在线直通路在此必红（负对照面）
if (manualState.gen !== 'E') {
  const bE = await page.locator('#mn-swupd .mn-swupd-btn').boundingBox().catch(() => null);
  if (bE) {
    await page.mouse.click(bE.x + bE.width / 2, bE.y + bE.height / 2);
    await Promise.race([
      page.waitForFunction(() => window.__mnGen === 'E', null, { timeout: 15000 }).catch(() => {}),
      sleep(16000),
    ]);
  }
}
stageGeneration('bannerswF', 'F');
await page.evaluate(async () => {
  const reg = await navigator.serviceWorker.getRegistration();
  await reg.update();
});
await page.waitForSelector('#mn-swupd .mn-swupd-btn', { timeout: 60000 });
await sleep(600);
await ctx.setOffline(true);
await page.evaluate(() => { window.__mnPreClick = 1; });
const tF = Date.now();
const boxF = await page.locator('#mn-swupd .mn-swupd-btn').boundingBox();
await page.mouse.click(boxF.x + boxF.width / 2, boxF.y + boxF.height / 2);
const backF = await Promise.race([
  page.waitForFunction(
    () => !!document.querySelector('.list-item, .img-card, h1.page-title')
      && (window.__mnGen === 'F'
        || (!!window.__mnPreClick
          && !!document.querySelector('#mn-swupd .mn-swupd-btn:not([disabled])'))),
    null, { timeout: 20000 },
  ).then(() => true).catch(() => false),
  sleep(21000).then(() => false),
]);
const genF = await evalBounded(() => window.__mnGen);
await ctx.setOffline(false);
ok('sw E->F offline update click stays alive on cached shell',
  backF, `${Date.now() - tF}ms gen=${genF}`);

ok('no page errors', errors.length === 0, errors.join(' | ').slice(0, 200));
console.log(`BANNER-SW PROBE ${chk.pass}/${chk.total} PASS`);
await Promise.race([ctx.close(), sleep(10000)]);
server.close();
fs.rmSync(serveDir, { recursive: true, force: true });
fs.rmSync(profDir, { recursive: true, force: true });
process.exit(chk.fails ? 1 : 0);
