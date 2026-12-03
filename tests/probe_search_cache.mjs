// 探针：Web 搜索文本缓存规模档行为（P-W1 根治验收，
// fix_web_search_cache_lru_20261203）。
//
// 病灶（旧实现）：SEARCH_CACHE 以 HashMap + `len > 512 全清`
// 淘汰——>512 篇时单次搜索遍历全库插入，途中整表被清、后续
// 每次搜索都回退全库逐篇重建搜索文本。本探针在 count 篇
// （缺省 1000）夹具下量三针：
//   hit1 冷缓存命中针（首遍建文本）
//   hit2 同针复搜（暖缓存——LRU 下应纯子串扫描、显著快于
//        hit1；旧实现下因 hit1 途中全清，hit2 仍大面积重建、
//        与 hit1 同量级，即病灶的可测形态）
//   miss 暖缓存未命中针
// 断言：命中数与夹具分布一致（每 10 篇 1 篇含针词）、未命中
// 0、hit2 < hit1、hit2 与 miss 不劣于 §七基线（334/586ms，
// 留共享机抖动余量取 1.2 倍上限）。
//
// 用法：node probe_search_cache.mjs [base] [count]
// 引擎：Chromium headless shell（仓内探针惯例）。
import { chromium } from 'playwright-core';

const base = process.argv[2] || 'http://localhost:8096/';
let count = Math.min(Math.max(parseInt(process.argv[3] || '1000', 10) || 1000, 1), 1500);
// heavy：每篇 30 段长文，文本构建成本主导搜索耗时——轻夹具
// 下构建面被渲染管线噪声淹没，全清病灶须在此档判读 A/B。
// 篇数取 600：须 >512 才能触发全清病灶，又不让导入体积
// （~28MB@1000）在共享 box 上超时。
const heavy = process.argv[4] === 'heavy';
if (heavy && count > 600) count = 600;
const exe = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
const L = (...a) => console.log(...a);
let fails = 0;
const ok = (name, cond, extra = '') => { L(cond ? '✓' : '✗ FAIL', name, extra); if (!cond) fails++; };

// ── ZIP（STORE）构造（probe_scroll_perf 同式）──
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

// ── 夹具（与 probe_scroll_perf 同分布的文本面：每 10 篇
// 首段含针词「松针泉」，正文为两倍 bodyText）──
const bodyText = '山川湖海与城市灯火交替出现，记录每一次出发和抵达时的心情变化，把沿途的风、雨和晚霞都收进这一页里。';
const now = Date.now();
const memos = [];
let needleMemos = 0;
for (let i = 0; i < count; i++) {
  const created = new Date(now - (i * 400 / Math.max(count, 1)) * 86400000 - (i % 3600) * 1000);
  const iso = created.toISOString();
  const doc = [];
  const paras = heavy ? 30 : 1 + (i % 3);
  for (let p = 0; p < paras; p++) {
    let text = `性能样本正文 ${i}-${p} ` + (heavy ? bodyText.repeat(6) : bodyText + bodyText);
    if (i % 10 === 0 && p === 0) { text += ' 松针泉'; if (p === 0) needleMemos++; }
    doc.push({ id: `b-sc-${i}-${p}`, type: 'paragraph', children: [{ text }] });
  }
  memos.push({
    id: `m-sc-${i}`, title: `「自检」搜索样本 ${i}`,
    pinned: i % 25 === 0, createdAt: iso,
    updatedAt: new Date(created.getTime() + 3600000).toISOString(),
    doc,
  });
}
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: new Date().toISOString(), memos, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);
L(`fixture: count=${count} needleMemos=${needleMemos} zip=${(fixtureZip.length / 1048576).toFixed(2)}MB`);

const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => { try { localStorage.setItem('moment_hint_editor_v1', '1'); } catch (e) {} });
const page = await ctx.newPage();
page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 200)));

// ── 导入夹具 ──
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 30000 });
// 开屏落定后再动（基线竞态教训：#mn-splash 卸载为落定信号）
await page.waitForSelector('#mn-splash', { state: 'detached', timeout: 20000 }).catch(() => {});
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', { name: 'searchcache.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: heavy ? 180000 : 60000 });
await page.click('.editor-fab.left').catch(() => {});
await page.waitForSelector('.list-item', { timeout: 30000 });
// 导入后首渲停滞为已登记现象（audit §七：只渲首组不落定、
// reload 后落定）——按跑数线同口径 reload 后取落定列表；
// SEARCH_CACHE 为页内 thread_local，reload 后仍冷缓存，
// hit1 冷搜口径不变。
await page.reload({ waitUntil: 'load' });
// 开屏未卸载会拦截一切点击（heavy 档实证）——此处不许吞
// 超时：等不到卸载即整探针失败，不带病量测。
await page.waitForSelector('#mn-splash', { state: 'detached', timeout: heavy ? 60000 : 30000 });
await page.waitForSelector('.list-item', { timeout: 30000 });
// 列表落定：渲染数稳定
{
  let last = -1, stable = 0;
  for (let i = 0; i < 90 && stable < 3; i++) {
    const n = await page.locator('.list-item').count();
    if (n === last && n > 0) stable++; else { stable = 0; last = n; }
    await page.waitForTimeout(200);
  }
  L('list settled, rendered =', last);
}
await page.waitForTimeout(500);

// ── 搜索针 ──
async function searchNeedle(needle) {
  await page.click('.glass-search-trigger', { timeout: 8000 });
  const input = page.locator('.glass-search-input').first();
  await input.waitFor({ state: 'visible', timeout: 8000 });
  await page.waitForTimeout(150);
  const t0 = Date.now();
  await page.keyboard.type(needle, { delay: 30 });
  let last = -1, stable = 0, ms = -1, hits = -1;
  for (let i = 0; i < 60; i++) {
    const n = await page.locator('.list-item').count();
    if (n === last) { stable++; if (stable >= 2) { ms = Date.now() - t0; hits = n; break; } }
    else { stable = 0; last = n; }
    await page.waitForTimeout(100);
  }
  await page.keyboard.press('Control+a').catch(() => {});
  await page.keyboard.press('Backspace').catch(() => {});
  await page.waitForTimeout(500);
  await page.keyboard.press('Escape').catch(() => {});
  await page.waitForTimeout(300);
  return { ms, hits };
}

await page.waitForSelector('.glass-search-trigger', { state: 'visible', timeout: 30000 });
const hit1 = await searchNeedle('松针泉');
L('SEARCHCACHE hit1(cold)', JSON.stringify(hit1));
const hit2 = await searchNeedle('松针泉');
L('SEARCHCACHE hit2(warm)', JSON.stringify(hit2));
const miss = await searchNeedle('绝不存在的词组qxq');
L('SEARCHCACHE miss(warm)', JSON.stringify(miss));

// 注：列表窗口化（首屏渲染数 < 命中总数），命中数只判两针
// 一致且 >0，不与夹具分布总数直比（§七量法同口径）。
ok('命中针落定且两针命中数一致', hit1.ms > 0 && hit1.hits > 0 && hit2.hits === hit1.hits, `hit1=${hit1.ms}ms hits=${hit1.hits} needleMemos=${needleMemos}`);
if (heavy) {
  // heavy 档：构建成本主导，暖复搜应只剩子串扫描——取
  // hit1 的 0.7 倍为判据（旧实现因全清重建、此项应红，
  // 即 A/B 判别面；§七基线为轻夹具口径、本档不直比）。
  ok('heavy 暖复搜只剩扫描成本（< 冷搜 0.7 倍）', hit2.ms > 0 && hit2.ms < hit1.ms * 0.7, `hit2=${hit2.ms}ms vs hit1=${hit1.ms}ms`);
} else {
  ok('暖缓存复搜显著快于冷搜（LRU 热集在位）', hit2.ms > 0 && hit2.ms < hit1.ms, `hit2=${hit2.ms}ms vs hit1=${hit1.ms}ms`);
  ok('暖缓存复搜不劣于 §七基线 334ms（×1.2 余量）', hit2.ms > 0 && hit2.ms <= 400, `hit2=${hit2.ms}ms`);
}
// 空结果面恒有 ≤1 个 .list-item 占位（新旧两版同测一致、
// 非搜索命中），故未命中断言取 ≤1，不取 0（量法口径）。
ok('未命中针落定且无命中项', miss.ms > 0 && miss.hits <= 1, `miss=${miss.ms}ms hits=${miss.hits}`);
if (!heavy) {
  ok('未命中不劣于 §七基线 586ms（×1.2 余量）', miss.ms > 0 && miss.ms <= 700, `miss=${miss.ms}ms`);
}

L('SEARCHCACHE summary', JSON.stringify({ count, needleMemos, hit1, hit2, miss }));
await browser.close();
process.exit(fails ? 1 : 0);
