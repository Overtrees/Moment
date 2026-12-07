// 专用探针：回收页顶部概要卡（2026-12-07 用户裁定形态）。
// 夹具：存续篇 + 待删篇（删于 1 天前，独占附件 500B）。
// 断言：
//  ① 卡内三行（容量「1 篇 · 占用 500 B」/「自动清理」/
//     说明行）文本 rect 恒在卡 rect 内、scrollWidth≤
//     clientWidth、左内距 ≥12px（左缘裁切负对照），
//     容量行与自动清理行间有分隔线；393 与 320 两宽；
//  ② 卡内无勾选框；toggle（role=switch）存在，初始
//     aria-checked 与自动清理设置一致（缺失偏好=开），
//     开态底色绿（--color-success #34c759）；
//  ③ 点击切换：状态翻转、偏好落盘、Diag 决策行
//     persisted=1；关态底色灰（负对照）；退出重进回收
//     页保持关态；再点回开态落盘；
//  ④ 失败路径自检：注入 localStorage 写失败（仅自动
//     清理键）后切换，Diag 记 persisted=0 + reason，
//     断点可读；恢复后切换 persisted=1。
// 用法：node probe_recycle_card.mjs [baseURL|distDir]
//   baseURL（如 http://localhost:8098/）直打现行服务，
//   种子页经路由拦截同源注入；无参自带静态服务打 dist。
import { chromium } from 'playwright-core';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.dirname(fileURLToPath(import.meta.url));
const arg = process.argv[2] || '';
let server = null;
let BASE;
if (arg.startsWith('http')) {
  BASE = arg.endsWith('/') ? arg : arg + '/';
} else {
  const distDir = arg ? path.resolve(arg) : path.join(root, '..', 'rust', 'apps', 'web', 'dist');
  const MIME = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json', '.png': 'image/png', '.css': 'text/css' };
  server = http.createServer((req, res) => {
    let p = decodeURIComponent(new URL(req.url, 'http://x').pathname);
    res.setHeader('Cross-Origin-Opener-Policy', 'same-origin');
    res.setHeader('Cross-Origin-Embedder-Policy', 'require-corp');
    res.setHeader('Cross-Origin-Resource-Policy', 'same-origin');
    res.setHeader('Cache-Control', 'no-store');
    if (p === '/') p = '/index.html';
    const fp = path.join(distDir, p);
    if (!fp.startsWith(distDir) || !fs.existsSync(fp) || fs.statSync(fp).isDirectory()) { res.writeHead(404); res.end('nf'); return; }
    res.writeHead(200, { 'Content-Type': MIME[path.extname(fp)] || 'application/octet-stream' });
    fs.createReadStream(fp).pipe(res);
  });
  await new Promise((r) => server.listen(8173, r));
  BASE = 'http://localhost:8173/';
}
const L = (...a) => console.log(...a);
let fails = 0;
const ok = (name, cond, extra = '') => { L(cond ? '✓' : '✗ FAIL', name, extra); if (!cond) fails++; };
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

const NOW = Date.now();
const iso = (ms) => new Date(ms).toISOString();
const para = (id, text) => ({ type: 'paragraph', id, children: [{ text }] });
const img = (id, fileId) => ({ type: 'image', id, attrs: { fileId } });
const memo = (id, title, deletedAt, doc) => ({
  id, title, pinned: false,
  createdAt: iso(NOW - 86400000), updatedAt: iso(NOW - 3600000),
  ...(deletedAt ? { deletedAt } : {}),
  doc,
});
const FIXTURE = JSON.stringify({
  version: 2,
  memos: [
    memo('keep-1', '存续篇', null, [para('k1', '保留内容')]),
    memo('bin-a', '回收甲', NOW - 86400000, [img('a1', 'att-del'), para('a2', '甲正文')]),
  ],
});
const MANIFEST = JSON.stringify({
  version: 1,
  attachments: { 'att-del': { name: 'del.png', type: 'image/png' } },
});
const SEED_HTML = `<!doctype html><meta charset="utf-8"><script>
localStorage.setItem('moment_backend_v1', 'idb');
localStorage.removeItem('moment_recycle_autopurge_v1');
const req = indexedDB.open('moment-web', 1);
req.onupgradeneeded = () => { const db = req.result; db.createObjectStore('kv'); db.createObjectStore('attachments'); };
req.onsuccess = () => {
  const db = req.result;
  const tx = db.transaction(['kv', 'attachments'], 'readwrite');
  tx.objectStore('kv').put(${JSON.stringify(FIXTURE)}, 'memos_json');
  tx.objectStore('kv').put(${JSON.stringify(MANIFEST)}, 'manifest_raw');
  tx.objectStore('attachments').put(new Uint8Array(500), 'att-del');
  tx.oncomplete = () => {
    localStorage.setItem('moment_seed_demo_backfill_v1', '1');
    location.replace('/');
  };
};
</script>seeding`;

const exe = process.env.CHROME_EXE || process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const ctx = await browser.newContext({
  viewport: { width: 393, height: 852 },
  hasTouch: true, isMobile: true, colorScheme: 'light',
  userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Mobile/15E148 Safari/604.1',
});
const page = await ctx.newPage();
await page.route('**/__seed.html', (route) => route.fulfill({ contentType: 'text/html', body: SEED_HTML }));
const readDiag = () => page.evaluate(() => {
  try { return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]'); } catch { return []; }
}).catch(() => []);
const diagHas = async (substr, tries = 30) => {
  for (let i = 0; i < tries; i++) {
    const lines = await readDiag();
    if (lines.some((l) => String(l).includes(substr))) return true;
    await sleep(400);
  }
  return false;
};
const openRecycle = async () => {
  await page.locator('.set-row', { hasText: '回收页' }).first().click();
  await page.waitForSelector('.recycle-summary-card', { timeout: 10000 });
  await sleep(600);
};
const cardGeom = () => page.evaluate(() => {
  const card = document.querySelector('.recycle-summary-card');
  const cr = card.getBoundingClientRect();
  const textRect = (el) => {
    const range = document.createRange();
    range.selectNodeContents(el);
    const r = range.getBoundingClientRect();
    return { left: r.left, right: r.right, top: r.top, bottom: r.bottom };
  };
  const rows = {};
  for (const [name, sel] of Object.entries({
    capacity: '.recycle-capacity',
    autopurge: '.recycle-autopurge-row .item-title-text',
    note: '.recycle-autopurge-note',
  })) {
    const el = card.querySelector(sel);
    rows[name] = el ? {
      text: el.textContent.trim(),
      rect: textRect(el),
      scrollW: el.scrollWidth, clientW: el.clientWidth,
    } : null;
  }
  const div = card.querySelector('.about-div');
  const toggle = card.querySelector('.recycle-autopurge-toggle');
  return {
    card: { left: cr.left, right: cr.right, top: cr.top, bottom: cr.bottom, scrollW: card.scrollWidth, clientW: card.clientWidth },
    rows,
    divider: div ? { top: div.getBoundingClientRect().top, height: div.getBoundingClientRect().height } : null,
    checkboxes: card.querySelectorAll('input[type="checkbox"]').length,
    toggle: toggle ? {
      role: toggle.getAttribute('role'),
      checked: toggle.getAttribute('aria-checked'),
      bg: getComputedStyle(toggle).backgroundColor,
      inlineStyle: toggle.getAttribute('style'),
    } : null,
    cardInlineStyles: [...card.querySelectorAll('[style]')].length,
  };
});
const geomOk = (g, tag) => {
  for (const name of ['capacity', 'autopurge', 'note']) {
    const r = g.rows[name];
    ok(`${tag} ${name} 行文本 rect 在卡内且不溢出`,
      !!r && r.rect.left >= g.card.left + 12 && r.rect.right <= g.card.right - 4
        && r.rect.top >= g.card.top && r.rect.bottom <= g.card.bottom
        && r.scrollW <= r.clientW,
      r ? `${r.text} left-inset=${(r.rect.left - g.card.left).toFixed(1)} sw=${r.scrollW} cw=${r.clientW}` : 'missing');
  }
  ok(`${tag} 卡 scrollWidth≤clientWidth`, g.card.scrollW <= g.card.clientW, `${g.card.scrollW}/${g.card.clientW}`);
};

await page.goto(BASE + '__seed.html', { waitUntil: 'load' }).catch(() => {});
await page.waitForSelector('.list-item', { timeout: 15000 }).catch(() => {});
await sleep(800);
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.backup-card', { timeout: 10000 });
await sleep(600);
await openRecycle();

// ① 三行几何 + 分隔线 + 文案（等容量落定）
let cap = '';
for (let i = 0; i < 25 && !cap.includes('500 B'); i++) {
  cap = await page.locator('.recycle-capacity').innerText().catch(() => '');
  if (!cap.includes('500 B')) await sleep(400);
}
ok('① 容量行 = 1 篇 · 占用 500 B', cap.trim() === '1 篇 · 占用 500 B', cap.trim());
let g = await cardGeom();
geomOk(g, '① 393宽');
ok('① 说明行完整文案', g.rows.note?.text === '删除超过 30 天的备忘会在打开应用时永久删除', g.rows.note?.text || '');
ok('① 分隔线在容量行与自动清理行之间',
  !!g.divider && g.divider.height > 0
    && g.divider.top >= g.rows.capacity.rect.bottom
    && g.divider.top <= g.rows.autopurge.rect.top,
  JSON.stringify(g.divider));
ok('① 卡内零勾选框、零内联样式', g.checkboxes === 0 && g.cardInlineStyles === 0,
  `checkbox=${g.checkboxes} inline=${g.cardInlineStyles}`);
await page.setViewportSize({ width: 320, height: 700 });
await sleep(500);
g = await cardGeom();
geomOk(g, '① 320宽');
await page.setViewportSize({ width: 393, height: 852 });
await sleep(500);

// ② toggle 初始态与设置一致（缺失偏好 = 开）+ 绿色
g = await cardGeom();
const pref0 = await page.evaluate(() => localStorage.getItem('moment_recycle_autopurge_v1'));
ok('② toggle 存在 role=switch、初始开与默认设置一致',
  g.toggle?.role === 'switch' && g.toggle?.checked === 'true' && pref0 === null,
  JSON.stringify(g.toggle) + ` pref=${pref0}`);
ok('② 开态底色绿 --color-success', g.toggle?.bg === 'rgb(52, 199, 89)', g.toggle?.bg || '');

// ③ 点击关 → 翻转 + 落盘 + Diag + 灰色负对照；重进保持
await page.locator('.recycle-autopurge-toggle').click();
await sleep(600);
g = await cardGeom();
const pref1 = await page.evaluate(() => localStorage.getItem('moment_recycle_autopurge_v1'));
ok('③ 点击后关态且偏好落盘 = 0', g.toggle?.checked === 'false' && pref1 === '0',
  JSON.stringify(g.toggle) + ` pref=${pref1}`);
ok('③ 关态底色灰（负对照，非绿非蓝）', g.toggle?.bg === 'rgb(209, 209, 214)', g.toggle?.bg || '');
ok('③ Diag 决策行 persisted=1',
  await diagHas('autopurge_toggle -> off event=tap from=on verdict=apply', 5)
    && await diagHas('persisted=1 reason=user_toggle', 5));
await page.locator('.editor-fab.left').click();
await sleep(700);
await openRecycle();
g = await cardGeom();
ok('③ 重进回收页保持关态', g.toggle?.checked === 'false', JSON.stringify(g.toggle));
await page.locator('.recycle-autopurge-toggle').click();
await sleep(600);
g = await cardGeom();
const pref2 = await page.evaluate(() => localStorage.getItem('moment_recycle_autopurge_v1'));
ok('③ 再点回开态、落盘 = 1、底色绿',
  g.toggle?.checked === 'true' && pref2 === '1' && g.toggle?.bg === 'rgb(52, 199, 89)',
  JSON.stringify(g.toggle) + ` pref=${pref2}`);

// ④ 失败路径自检：写失败 → Diag persisted=0 断点可读
await page.evaluate(() => {
  const orig = Storage.prototype.setItem;
  window.__origSetItem = orig;
  Storage.prototype.setItem = function (k, v) {
    if (k === 'moment_recycle_autopurge_v1') throw new Error('injected write failure');
    return orig.call(this, k, v);
  };
});
await page.locator('.recycle-autopurge-toggle').click();
await sleep(600);
const failLine = (await readDiag()).map(String).filter((l) => l.includes('persisted=0')).pop() || '';
ok('④ 写失败 Diag 记 persisted=0 + reason（断点可读）',
  failLine.includes('autopurge_toggle -> off') && failLine.includes('storage_write_failed'),
  failLine);
const pref3 = await page.evaluate(() => localStorage.getItem('moment_recycle_autopurge_v1'));
ok('④ 写失败偏好未变（仍 = 1，重进将回退）', pref3 === '1', String(pref3));
await page.evaluate(() => { Storage.prototype.setItem = window.__origSetItem; });
await page.locator('.recycle-autopurge-toggle').click();
await sleep(600);
let lastToggle = '';
for (let i = 0; i < 15; i++) {
  lastToggle = (await readDiag()).map(String).filter((l) => l.includes('autopurge_toggle')).pop() || '';
  if (lastToggle.includes('autopurge_toggle -> on') && lastToggle.includes('persisted=1')) break;
  await sleep(400);
}
ok('④ 恢复后切换 Diag persisted=1', lastToggle.includes('autopurge_toggle -> on') && lastToggle.includes('persisted=1'), lastToggle);

await ctx.close();
await browser.close();
if (server) server.close();
L(fails === 0 ? 'ALL PASS' : `${fails} FAILURES`);
process.exit(fails === 0 ? 0 : 1);
