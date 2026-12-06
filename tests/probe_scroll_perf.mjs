// 探针：Web 版首页滚动性能对照（fix_home_scroll_perf 的
// 原生 vs Web 验收门，用户 2026-11-30 19:54 立标：原生
// 每一项不得低于 Web）。
//
// 与原生 home_scroll_perf 景同口径：
//  - 夹具同分布：count 篇（~4% 置顶 i%25、~45% 图篇、
//    createdAt 散 400 天、~10% 含搜索针词「松针泉」、
//    ~20% 首段带 #性能 #样本、图片为真实图共享 fid
//    K=12/24 张 960×720 PNG 本探针内合成）；
//  - 量测五项：导入后首帧落定、定距（≤6000px）定速
//    （900px/s）程序化滚动的 rAF 帧分布（frames/gt16/
//    gt33/max/p95）、搜索两针（命中/未命中，键入到列
//    表落定）、开篇（点按到编辑器块出现）、JS 堆
//    （Chromium 口径，WebKit 无此面则 null）；
//  - 程序化滚动与真手指的口径差与原生景同注：输入
//    面不同、帧构成同路可判读。
//
// 量法口径（2026-12-03 按现行 DOM 修正，审计 §7.4
// 登记的三处脱节已根治）：
//  - 卡片计数：首页双形并计——文本行 .list-item 与
//    图卡 .img-card，地标限定在语义容器
//    .page-current .container 内，且剔除新建卡行
//    （.list-item 内含 .new-card-title 者）。列表为
//    窗口化呈现（首屏 20–30 卡），DOM 计数以窗口
//    为准、非全量。
//  - 首帧落定双记：导入路径落定（importSettle，回
//    首页后行数 plateau 值与耗时；导入路径存在首
//    组停滞缺陷时 plateau 停在首组、由
//    importStalled 标记）与 reload 落定
//    （reloadSettle，§七对照表 Web 格口径，
//    firstFrameMs 取此值）。
//  - 搜索：搜索胶囊为二态——收起时只有
//    .glass-search-trigger，须先点 trigger 展开
//    面板、.glass-search-input 出现后才可键入。
//  - 开篇：点图卡卡面 .img-body；同日组卡首击为
//    展开组（不打开），须循环重定位再击，openMs
//    自末次点击起算至编辑器首块 [data-bid] 出现；
//    返回走编辑器 .editor-fab.left（不用 goBack）。
//  - 导入后回首页为两级返回（备份子页→设置主
//    页→首页），逐级点返回钮直至首页容器出现；
//    设置行同为 .list-item，无作用域计数会误读。
//  - 滚动驱动：滚动体自 .container 语义容器向上
//    溯源首个可滚祖先（终点 document 滚动体），
//    不再全 DOM 扫描猜测。
//  - 落定判据统一为动画落定口径：行数连续 3 次
//    （200ms 间隔）不变视为落定，不取过渡中读数。
// 入仓实跑（2026-12-03，tree 无头 Chromium、生产
// 口径 dist）：三档全绿、与审计 §七同量级（帧
// 463/513/797 零长帧、reload 落定 827/831/838ms、
// 搜索命中 315/314/334ms、开篇 49/74/65ms），账见
// docs/reports/audit_dev_dimensions_20261203.md §八。
//
// 用法：node probe_scroll_perf.mjs [base] [count]
//   base  = 已服务的 Web 构建（dist），缺省
//           http://localhost:8096/
//   count = 13 / 100 / 1000（缺省 100，上限 1500）
// 引擎：默认 Chromium headless shell（仓内探针惯
// 例）；PERFWEB_ENGINE=webkit 时改走 Playwright
// WebKit（须 box 上装有 webkit 构建，缺失即报错退
// 出、不静默换引擎——引擎口径必须如实）。
import { chromium, webkit } from 'playwright-core';
import zlib from 'node:zlib';

const base = process.argv[2] || 'http://localhost:8096/';
const count = Math.min(Math.max(parseInt(process.argv[3] || '100', 10) || 100, 1), 1500);
const engineName = process.env.PERFWEB_ENGINE || 'chromium';
const L = (...a) => console.log(...a);
let fails = 0;
const ok = (name, cond, extra = '') => { L(cond ? '✓' : '✗ FAIL', name, extra); if (!cond) fails++; };

// ── ZIP（STORE）构造（probe_b_group 同式）──
const crcTable = (() => { const t = []; for (let n = 0; n < 256; n++) { let c = n; for (let k = 0; k < 8; k++) c = c & 1 ? 0xEDB88320 ^ (c >>> 1) : c >>> 1; t[n] = c >>> 0; } return t; })();
function crc32(buf) { let c = 0xFFFFFFFF; for (const b of buf) c = crcTable[(c ^ b) & 0xFF] ^ (c >>> 8); return (c ^ 0xFFFFFFFF) >>> 0; }
function zipStore(files) {
  const enc = new TextEncoder(); const chunks = []; const central = []; let offset = 0;
  for (const f of files) {
    const name = enc.encode(f.name); const data = typeof f.data === 'string' ? enc.encode(f.data) : f.data;
    const crc = crc32(data); const size = data.length;
    const lh = new DataView(new ArrayBuffer(30));
    lh.setUint32(0, 0x04034b50, true); lh.setUint16(4, 20, true); lh.setUint16(6, 0x0800, true);
    lh.setUint32(14, crc, true); lh.setUint32(18, size, true); lh.setUint32(22, size, true); lh.setUint16(26, name.length, true);
    chunks.push(Buffer.from(lh.buffer), Buffer.from(name), Buffer.from(data));
    const ch = new DataView(new ArrayBuffer(46));
    ch.setUint32(0, 0x02014b50, true); ch.setUint16(4, 20, true); ch.setUint16(6, 20, true); ch.setUint16(8, 0x0800, true);
    ch.setUint32(16, crc, true); ch.setUint32(20, size, true); ch.setUint32(24, size, true); ch.setUint16(28, name.length, true); ch.setUint32(42, offset, true);
    central.push(Buffer.from(ch.buffer), Buffer.from(name)); offset += 30 + name.length + size;
  }
  const cdSize = central.reduce((a, c) => a + c.length, 0);
  const end = new DataView(new ArrayBuffer(22));
  end.setUint32(0, 0x06054b50, true); end.setUint16(8, files.length, true); end.setUint16(10, files.length, true);
  end.setUint32(12, cdSize, true); end.setUint32(16, offset, true);
  return Buffer.concat([...chunks, ...central, Buffer.from(end.buffer)]);
}

// ── 真实图合成（960×720 RGB PNG，色块阵列——解码
// 面真实、体积近真实照片量级）──
function pngRGB(width, height, seedHue) {
  const raw = Buffer.alloc((width * 3 + 1) * height);
  for (let y = 0; y < height; y++) {
    const rowOff = y * (width * 3 + 1);
    raw[rowOff] = 0;
    const band = Math.floor(y / 120);
    for (let x = 0; x < width; x++) {
      const cell = Math.floor(x / 120);
      const v = ((cell * 7 + band * 13 + seedHue * 31) % 160) + 60;
      const o = rowOff + 1 + x * 3;
      raw[o] = v; raw[o + 1] = (v * 2 + seedHue * 17) % 256; raw[o + 2] = (v * 3 + band * 29) % 256;
    }
  }
  const idat = zlib.deflateSync(raw, { level: 6 });
  const chunk = (type, data) => {
    const len = Buffer.alloc(4); len.writeUInt32BE(data.length);
    const td = Buffer.concat([Buffer.from(type, 'ascii'), data]);
    const crc = Buffer.alloc(4); crc.writeUInt32BE(crc32(td));
    return Buffer.concat([len, td, crc]);
  };
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(width, 0); ihdr.writeUInt32BE(height, 4);
  ihdr[8] = 8; ihdr[9] = 2; // 8-bit RGB
  return Buffer.concat([
    Buffer.from([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]),
    chunk('IHDR', ihdr), chunk('IDAT', idat), chunk('IEND', Buffer.alloc(0)),
  ]);
}

// ── 夹具（与原生 perfSeed 同分布参数）──
const imageCount = count <= 100 ? 12 : 24;
const fids = [];
const files = [];
const attachmentsMeta = {};
for (let k = 0; k < imageCount; k++) {
  const fid = `att-perfweb-img${k}`;
  fids.push(fid);
  attachmentsMeta[fid] = { name: `perf-${k}.png`, type: 'image/png' };
  files.push({ name: `attachments/${fid}`, data: pngRGB(960, 720, k + 1) });
}
const bodyText = '山川湖海与城市灯火交替出现，记录每一次出发和抵达时的心情变化，把沿途的风、雨和晚霞都收进这一页里。';
const now = Date.now();
const memos = [];
for (let i = 0; i < count; i++) {
  const created = new Date(now - (i * 400 / Math.max(count, 1)) * 86400000 - (i % 3600) * 1000);
  const iso = created.toISOString();
  const doc = [];
  if (i % 100 < 45) {
    const fid = fids[i % fids.length];
    if (i % 3 === 0) {
      doc.push({ id: `b-perf-${i}-g`, type: 'gallery', attrs: { items: [{ fileId: fid }, { fileId: fids[(i + 1) % fids.length] }] }, children: [] });
    } else {
      doc.push({ id: `b-perf-${i}-i`, type: 'image', attrs: { fileId: fid }, children: [] });
    }
  }
  const paras = 1 + (i % 3);
  for (let p = 0; p < paras; p++) {
    let text = `性能样本正文 ${i}-${p} ` + bodyText + bodyText;
    if (i % 10 === 0 && p === 0) text += ' 松针泉';
    if (p === 0 && i % 5 === 0) text += ' #性能 #样本';
    doc.push({ id: `b-perf-${i}-${p}`, type: 'paragraph', children: [{ text }] });
  }
  memos.push({
    id: `m-perfweb-${i}`, title: `「自检」性能样本 ${i}`,
    pinned: i % 25 === 0, createdAt: iso,
    updatedAt: new Date(created.getTime() + 3600000).toISOString(),
    doc,
  });
}
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: new Date().toISOString(), memos, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: attachmentsMeta }) },
  ...files,
]);
L(`fixture: count=${count} images=${imageCount} zip=${(fixtureZip.length / 1048576).toFixed(2)}MB engine=${engineName}`);

// ── 浏览器 ──
let browser;
if (engineName === 'webkit') {
  const exe = process.env.HOME + '/.cache/ms-playwright/webkit-2311/pw_run.sh';
  try {
    browser = await webkit.launch({ executablePath: exe });
  } catch (e) {
    L('WEBKIT LAUNCH FAILED (box 上无 WebKit 构建则装：npx playwright install webkit)', String(e).slice(0, 200));
    process.exit(2);
  }
} else {
  const exe = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
  browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
}
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => { try { localStorage.setItem('moment_hint_editor_v1', '1'); } catch (e) {} });
const page = await ctx.newPage();
page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 200)));

// ── 行计数（双形并计、地标限定语义容器、剔新建卡行）──
const ROW_SEL = '.page-current .container .list-item:not(:has(.new-card-title)), .page-current .container .img-card';
const rowCount = () => page.locator(ROW_SEL).count();
// 落定：行数连续 3 次（200ms 间隔）不变且 >0。
async function settleCount(maxMs) {
  let last = -1, stable = 0;
  const t0 = Date.now();
  while (Date.now() - t0 < maxMs) {
    const n = await rowCount();
    if (n === last && n > 0) { stable++; if (stable >= 3) return { n, ms: Date.now() - t0 }; }
    else { stable = 0; last = n; }
    await page.waitForTimeout(200);
  }
  return { n: last, ms: -1 };
}

// ── 导入 + 首帧落定（双口径）──
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector(ROW_SEL, { timeout: 30000 });
await page.$eval('.page-current h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', { name: 'perfweb.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 30000 });
// 回首页：导入后位于备份子页，返回为两级（子页→
// 设置主页→首页），逐级点 .editor-fab.left 直至首页
// 语义容器 .page-current .container 出现（单点一级
// 只回到设置主页，其 .list-item 为设置行、与首页行
// 同名——旧探针无作用域等待正中此误）。
for (let i = 0; i < 3; i++) {
  if (await page.locator('.page-current .container').count()) break;
  await page.click('.editor-fab.left').catch(() => {});
  await page.waitForTimeout(900);
}
await page.waitForSelector(ROW_SEL, { timeout: 20000 });
// 导入路径落定：plateau 值如实记（首组停滞缺陷在位时
// plateau 停在首组，不等全量、由 importStalled 标记）。
const imp = await settleCount(12000);
const importSettleMs = imp.ms, importRendered = imp.n;
// reload 落定（§七对照表 Web 格口径）：重载后行数落定。
await page.reload({ waitUntil: 'load' });
await page.waitForSelector(ROW_SEL, { timeout: 30000 });
const rel = await settleCount(20000);
const reloadSettleMs = rel.ms, rendered = rel.n;
const importStalled = importRendered > 0 && rendered > importRendered;
const firstFrameMs = reloadSettleMs;
ok('导入后列表落定', rendered > 0, `rendered=${rendered} reloadSettleMs=${reloadSettleMs} importRendered=${importRendered} importSettleMs=${importSettleMs} importStalled=${importStalled}`);
await page.waitForTimeout(800);

// ── 定距定速滚动（rAF 帧分布；滚动体自语义容器溯源）──
const drive = await page.evaluate(async () => {
  const cont = document.querySelector('.page-current .container');
  let best = null;
  let el = cont;
  while (el && el !== document.documentElement) {
    if (el.scrollHeight > el.clientHeight * 1.2 && el.clientHeight > 200) { best = el; break; }
    el = el.parentElement;
  }
  if (!best) best = document.scrollingElement;
  if (!best) return { error: 'no scroller' };
  const scroller = best === document.scrollingElement ? 'document' : (best.className || best.tagName);
  const deltas = [];
  let last = performance.now();
  let running = true;
  const loop = (t) => { deltas.push(t - last); last = t; if (running) requestAnimationFrame(loop); };
  requestAnimationFrame(loop);
  const vel = 900;
  const dist = Math.min(6000, Math.max(0, best.scrollHeight - best.clientHeight));
  const go = (dir) => new Promise((res) => {
    let moved = 0; let prev = performance.now();
    const tick = () => {
      const now = performance.now();
      const adv = vel * (now - prev) / 1000; prev = now;
      best.scrollTop += dir * adv; moved += adv;
      if (moved < dist) requestAnimationFrame(tick); else res();
    };
    requestAnimationFrame(tick);
  });
  await go(1);
  await go(-1);
  running = false;
  const d = deltas.slice(5);
  d.sort((a, b) => a - b);
  const q = (p) => d[Math.min(d.length - 1, Math.floor(d.length * p))] || 0;
  return {
    frames: d.length,
    gt16: d.filter((x) => x > 16.7).length,
    gt33: d.filter((x) => x > 33).length,
    max: d.length ? d[d.length - 1] : 0,
    p95: q(0.95),
    dist, scrollHeight: best.scrollHeight, scroller,
    heapMB: (performance.memory ? performance.memory.usedJSHeapSize / 1048576 : -1),
  };
});
L('PERFWEB drive', JSON.stringify(drive));
ok('滚动帧流成立', !drive.error && drive.frames > 50, `frames=${drive.frames}`);

// ── 搜索两针（先点 trigger 展开面板）──
async function ensureSearchOpen() {
  if (await page.locator('.page-current .glass-search-input').count()) return;
  await page.click('.page-current .glass-search-trigger', { timeout: 8000 });
  await page.waitForSelector('.page-current .glass-search-input', { timeout: 8000 });
}
async function searchNeedle(needle) {
  await ensureSearchOpen();
  const input = page.locator('.page-current .glass-search-input').first();
  await input.click({ timeout: 8000 }).catch(() => {});
  await page.waitForTimeout(150);
  const t0 = Date.now();
  await page.keyboard.type(needle, { delay: 30 });
  let last = -1, stable = 0, ms = -1, hits = -1;
  for (let i = 0; i < 40; i++) {
    const n = await rowCount();
    if (n === last) { stable++; if (stable >= 2) { ms = Date.now() - t0; hits = n; break; } }
    else { stable = 0; last = n; }
    await page.waitForTimeout(100);
  }
  // 清空复位
  await input.fill('').catch(() => {});
  await page.waitForTimeout(400);
  return { ms, hits };
}
let searchHit = { ms: -1, hits: -1 }, searchMiss = { ms: -1, hits: -1 };
try {
  searchHit = await searchNeedle('松针泉');
  searchMiss = await searchNeedle('绝不存在的词组qxq');
} catch (e) {
  L('SEARCH MEASURE FAILED', String(e).slice(0, 160));
}
L('PERFWEB search', JSON.stringify({ hit: searchHit, miss: searchMiss }));
ok('搜索命中针落定', searchHit.ms > 0 && searchHit.hits > 0, `hitMs=${searchHit.ms} hits=${searchHit.hits}`);

// ── 开篇（点 .img-body；同日组首击展开、循环重定位；
// 末击起算；返回走 .editor-fab.left）──
let openMs = -1, openClicks = 0;
try {
  for (let attempt = 0; attempt < 4 && openMs < 0; attempt++) {
    const bodies = page.locator('.page-current .container .img-card .img-body');
    const n = await bodies.count();
    if (!n) break;
    const t0 = Date.now();
    await bodies.nth(Math.floor(n / 2)).click();
    openClicks++;
    try {
      await page.waitForSelector('.editor-body [data-bid]', { timeout: 2500 });
      openMs = Date.now() - t0;
    } catch (e) { /* 首击为同日组展开时编辑器不出现，重定位再击 */ }
  }
  if (openMs > 0) {
    await page.click('.editor-fab.left');
    await page.waitForSelector(ROW_SEL, { timeout: 15000 });
  }
} catch (e) {
  L('OPEN MEASURE FAILED', String(e).slice(0, 160));
}
L('PERFWEB open', JSON.stringify({ openMs, openClicks }));
ok('开篇落定', openMs > 0, `openMs=${openMs} clicks=${openClicks}`);

L('PERFWEB summary', JSON.stringify({
  engine: engineName, tierCount: count, rendered,
  importRendered, importSettleMs, importStalled, reloadSettleMs, firstFrameMs,
  drive, searchHit, searchMiss, openMs, openClicks,
}));
await browser.close();
process.exit(fails ? 1 : 0);
