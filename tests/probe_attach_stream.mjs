// 专用探针（任务36 Web 附件真流式，L2/nightly/behavior）：
// 附件本体以 Blob 落 IDB attachments 店，入店指纹/去重
// 复核/回读呈现/导出 zip 全程分块、不整文件驻留 JS/WASM
// 堆。行为锁（不锁代码/日志形态）：
// ① 100MiB+ 图案文件经 #file-attach 入店落行，IDB 值
//    instanceof Blob 且 size 全量，流读 FNV 与源逐值等；
// ② 同文件二次添加去重命中同 fid、店内只一份大 Blob；
// ③ 存量 Uint8Array 双读：把已入店附件值降级覆写为
//    Uint8Array（旧版形态）后重载，附件行仍可打开
//    （share File size 全量）；
// ④ 导出备份 zip 往返：大附件与存量附件条目解压后
//    size/FNV 与源逐值等（导出分块喂 writer 不丢字节）；
// ⑤ 负对照：同名异内容大文件不误去重（新 fid）。
// 用法：node probe_attach_stream.mjs [base]
import { chromium } from 'playwright-core';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import zlib from 'node:zlib';
import { makeChecker, zipStore } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
import { enableTruth, readTruth } from './lib/truth.mjs';
const checker = makeChecker('fail');
const { ok } = checker;
const L = (...a) => console.log(...a);
const base = process.argv[2] || 'http://localhost:8096/';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });

const fnv = (buf) => {
  let h = 0xcbf29ce484222325n;
  for (const b of buf) { h ^= BigInt(b); h = (h * 0x100000001b3n) & 0xffffffffffffffffn; }
  return h.toString(16).padStart(16, '0');
};
const BIG_SIZE = 100 * 1024 * 1024 + 12345;
const bigBuf = Buffer.alloc(BIG_SIZE);
for (let i = 0; i < BIG_SIZE; i++) bigBuf[i] = (i * 31 + (i >> 13)) % 251;
const bigFnv = fnv(bigBuf);
const legacyBytes = Buffer.concat([Buffer.from('%PDF-1.4 legacy\n'), Buffer.alloc(5000, 0x4c)]);
const ts = new Date().toISOString();
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: ts, memos: [
    { id: 'as-memo', title: '附件流式探针', pinned: false, createdAt: ts, updatedAt: ts, doc: [
      { id: 'as-p1', type: 'paragraph', children: [{ text: '流式探针' }] },
      { id: 'as-a1', type: 'attachment', attrs: { fileId: 'att-legacy-1' }, name: 'legacy.pdf', status: 'done', image: false },
    ] }] }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {
    'att-legacy-1': { name: 'legacy.pdf', type: 'application/pdf' },
  } }) },
  { name: 'attachments/att-legacy-1', data: legacyBytes },
]);

const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true, isMobile: true, acceptDownloads: true });
await enableTruth(ctx);
await ctx.addInitScript(() => {
  localStorage.setItem('moment_hint_editor_v1', '1');
  window.__shareFiles = [];
  Object.defineProperty(navigator, 'share', { configurable: true, value: (data) => {
    window.__shareFiles.push((data.files || []).map((f) => ({ name: f.name, type: f.type, size: f.size })));
    return Promise.resolve();
  } });
  Object.defineProperty(navigator, 'canShare', { configurable: true, value: () => true });
});
const page = await ctx.newPage();
page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 200)));

const attBlocks = async () => {
  const truth = await readTruth(page);
  const m = ((truth && truth.memos) || []).find((x) => x.title === '附件流式探针');
  return m ? m.doc.filter((b) => b.type === 'attachment') : [];
};
// IDB attachments 店普查：[{id, kind, size}]，kind=blob/typed/other
const storeCensus = () => page.evaluate(async () => {
  const db = await new Promise((res, rej) => { const r = indexedDB.open('moment-web'); r.onsuccess = () => res(r.result); r.onerror = () => rej(r.error); });
  const store = db.transaction('attachments', 'readonly').objectStore('attachments');
  const keys = await new Promise((res) => { const rq = store.getAllKeys(); rq.onsuccess = () => res(rq.result); });
  const vals = await new Promise((res) => { const rq = store.getAll(); rq.onsuccess = () => res(rq.result); });
  return keys.map((id, i) => {
    const v = vals[i];
    return { id, kind: v instanceof Blob ? 'blob' : (ArrayBuffer.isView(v) ? 'typed' : typeof v), size: v?.size ?? v?.byteLength ?? v?.length ?? -1 };
  });
});
// 流读店内值算 FNV（探针侧独立复算，不整读入 JS 堆语义外）
const storeFnv = (fid) => page.evaluate(async (f) => {
  const db = await new Promise((res, rej) => { const r = indexedDB.open('moment-web'); r.onsuccess = () => res(r.result); r.onerror = () => rej(r.error); });
  const v = await new Promise((res) => { const rq = db.transaction('attachments', 'readonly').objectStore('attachments').get(f); rq.onsuccess = () => res(rq.result); rq.onerror = () => res(undefined); });
  if (!v) return null;
  const blob = v instanceof Blob ? v : new Blob([v]);
  let h = 0xcbf29ce484222325n;
  const reader = blob.stream().getReader();
  for (;;) {
    const { done, value } = await reader.read();
    if (done) break;
    for (const b of value) { h ^= BigInt(b); h = (h * 0x100000001b3n) & 0xffffffffffffffffn; }
  }
  return h.toString(16).padStart(16, '0');
}, fid);

// 导入夹具并打开
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 20000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', { name: 'att_stream.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
await page.goto(base + '?open=as-memo', { waitUntil: 'load' });
await page.waitForSelector('#editor-root .attachment-file', { timeout: 15000 });
await page.waitForFunction(() => !document.getElementById('mn-splash'), null, { timeout: 15000, polling: 100 }).catch(() => {});

// ① 100MiB+ 入店：落行 + IDB Blob 本体 + FNV 全等
// 堆峰值量测：入店前基线 vs 落行后（强制 GC 后）
// usedJSHeapSize 差——真流式下应远小于文件体积。
const heapUsed = async () => {
  const cdp = await ctx.newCDPSession(page);
  await cdp.send('HeapProfiler.collectGarbage').catch(() => {});
  await cdp.detach().catch(() => {});
  return page.evaluate(() => performance.memory?.usedJSHeapSize ?? -1);
};
const heapBefore = await heapUsed();
// >50MiB 须以文件路径喂 setInputFiles（playwright 上限）
fs.mkdirSync(path.join(os.homedir(), '.tmp'), { recursive: true });
const bigDir = fs.mkdtempSync(path.join(os.homedir(), '.tmp', 'mn-attstream-big-'));
const bigPath = path.join(bigDir, 'big-stream.bin');
fs.writeFileSync(bigPath, bigBuf);
await page.setInputFiles('#file-attach', bigPath);
const bigRow = await page.waitForFunction(
  () => [...document.querySelectorAll('#editor-root .attachment-file')].some((r) => r.innerText.includes('big-stream.bin')),
  null, { timeout: 60000, polling: 250 }).then(() => true).catch(() => false);
ok('① 100MiB+ 附件入店落行', bigRow);
await page.waitForTimeout(1000);
const bigBlock = (await attBlocks()).find((b) => b.name === 'big-stream.bin');
const bigFid = bigBlock?.attrs?.fileId;
const census1 = await storeCensus();
const bigEntry = census1.find((e) => e.id === bigFid);
ok('① IDB 值是 Blob 本体且 size 全量', !!bigEntry && bigEntry.kind === 'blob' && bigEntry.size === BIG_SIZE,
  JSON.stringify(bigEntry));
ok('① 流读 FNV 与源逐值等', !!bigFid && (await storeFnv(bigFid)) === bigFnv);
const heapAfter = await heapUsed();
const heapDeltaMiB = (heapAfter - heapBefore) / 1048576;
L(`heap before=${(heapBefore / 1048576).toFixed(1)}MiB after=${(heapAfter / 1048576).toFixed(1)}MiB delta=${heapDeltaMiB.toFixed(1)}MiB file=${(BIG_SIZE / 1048576).toFixed(1)}MiB`);
ok('① 入店后 JS 堆增量远小于文件体积（<1/4 文件，整文件不驻留）',
  heapBefore > 0 && heapDeltaMiB < BIG_SIZE / 1048576 / 4,
  `delta=${heapDeltaMiB.toFixed(1)}MiB`);

// ② 同文件二次添加：去重同 fid、店内只一份大 Blob
await page.setInputFiles('#file-attach', bigPath);
await page.waitForFunction(
  () => [...document.querySelectorAll('#editor-root .attachment-file')].filter((r) => r.innerText.includes('big-stream.bin')).length === 2,
  null, { timeout: 60000, polling: 250 }).catch(() => {});
await page.waitForTimeout(1000);
const bigFids = (await attBlocks()).filter((b) => b.name === 'big-stream.bin').map((b) => b.attrs.fileId);
ok('② 二次添加两块同 fid（双流复核去重）', bigFids.length === 2 && bigFids[0] === bigFids[1], JSON.stringify(bigFids));
const census2 = await storeCensus();
ok('② 店内大 Blob 只一份', census2.filter((e) => e.size === BIG_SIZE).length === 1,
  JSON.stringify(census2));

// ⑤ 负对照：同名异内容（尾字节翻转）不误去重
const altBuf = Buffer.from(bigBuf);
altBuf[BIG_SIZE - 1] ^= 0xff;
const altDir = fs.mkdtempSync(path.join(os.homedir(), '.tmp', 'mn-attstream-alt-'));
const altPath = path.join(altDir, 'big-stream.bin');
fs.writeFileSync(altPath, altBuf);
await page.setInputFiles('#file-attach', altPath);
await page.waitForFunction(
  () => [...document.querySelectorAll('#editor-root .attachment-file')].filter((r) => r.innerText.includes('big-stream.bin')).length === 3,
  null, { timeout: 60000, polling: 250 }).catch(() => {});
await page.waitForTimeout(1000);
const bigFids3 = (await attBlocks()).filter((b) => b.name === 'big-stream.bin').map((b) => b.attrs.fileId);
ok('⑤ 同名异内容新 fid（尾字节差异被双流复核识破）',
  bigFids3.length === 3 && bigFids3[2] !== bigFids3[0], JSON.stringify(bigFids3));

// ③ 存量双读：legacy 值降级为 Uint8Array 后重载仍可打开
await page.evaluate(async () => {
  const db = await new Promise((res, rej) => { const r = indexedDB.open('moment-web'); r.onsuccess = () => res(r.result); r.onerror = () => rej(r.error); });
  const v = await new Promise((res) => { const rq = db.transaction('attachments', 'readonly').objectStore('attachments').get('att-legacy-1'); rq.onsuccess = () => res(rq.result); });
  const bytes = new Uint8Array(await v.arrayBuffer());
  await new Promise((res, rej) => { const rq = db.transaction('attachments', 'readwrite').objectStore('attachments').put(bytes, 'att-legacy-1'); rq.onsuccess = res; rq.onerror = () => rej(rq.error); });
});
const census3 = await storeCensus();
ok('③ 降级后 legacy 值为 Uint8Array（旧版形态在位）',
  census3.find((e) => e.id === 'att-legacy-1')?.kind === 'typed', JSON.stringify(census3));
await page.goto(base + '?open=as-memo', { waitUntil: 'load' });
await page.waitForSelector('#editor-root .attachment-file', { timeout: 15000 });
await page.waitForTimeout(1000);
const legacyRow = page.locator('#editor-root .attachment-file', { hasText: 'legacy.pdf' }).first();
await legacyRow.click();
await page.waitForTimeout(1200);
const shareFiles = await page.evaluate(() => window.__shareFiles);
ok('③ 存量 Uint8Array 双读打开：share File 全量',
  shareFiles.flat().some((f) => f.name === 'legacy.pdf' && f.size === legacyBytes.length),
  JSON.stringify(shareFiles));

// ④ 导出往返：zip 内大附件 + 存量附件字节全等
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 20000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('.backup-row', { timeout: 8000 });
// canShare 桩使导出走 share 面：改关 share 使其回落下载
await page.evaluate(() => {
  Object.defineProperty(navigator, 'canShare', { configurable: true, value: () => false });
});
const dlPromise = page.waitForEvent('download', { timeout: 90000 });
await page.click('.backup-row:has-text("导出备份")');
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn:has-text("确认导出")');
const dl = await dlPromise;
const zipPath = path.join(fs.mkdtempSync(path.join(os.homedir(), '.tmp', 'mn-attstream-')), 'export.zip');
await dl.saveAs(zipPath);
const zipBuf = fs.readFileSync(zipPath);
// 最小 zip 读：扫本地头、deflate 条目 inflateRaw
const entries = new Map();
for (let off = 0; off + 30 <= zipBuf.length;) {
  if (zipBuf.readUInt32LE(off) !== 0x04034b50) break;
  const method = zipBuf.readUInt16LE(off + 8);
  const compSize = zipBuf.readUInt32LE(off + 18);
  const nameLen = zipBuf.readUInt16LE(off + 26);
  const extraLen = zipBuf.readUInt16LE(off + 28);
  const name = zipBuf.toString('utf8', off + 30, off + 30 + nameLen);
  const dataStart = off + 30 + nameLen + extraLen;
  const comp = zipBuf.subarray(dataStart, dataStart + compSize);
  entries.set(name, method === 8 ? zlib.inflateRawSync(comp) : Buffer.from(comp));
  off = dataStart + compSize;
}
const bigEntryZip = entries.get(`attachments/${bigFid}`);
ok('④ 导出 zip 大附件条目 size/FNV 全等',
  !!bigEntryZip && bigEntryZip.length === BIG_SIZE && fnv(bigEntryZip) === bigFnv,
  bigEntryZip ? `len=${bigEntryZip.length}` : `entries=${[...entries.keys()].join(',')}`);
const legacyEntryZip = entries.get('attachments/att-legacy-1');
ok('④ 导出 zip 存量附件条目字节全等（双读喂入）',
  !!legacyEntryZip && legacyEntryZip.equals(legacyBytes),
  legacyEntryZip ? `len=${legacyEntryZip.length}` : 'missing');

// Diag 决策面：Chromium 有 Blob.stream，slice 回落
// 决策行（blob stream unavailable, slice-chunk read
// fallback）不得出现——出现即流式读面已降级。
const diagText = await page.evaluate(() => localStorage.getItem('moment_diag_v1') || '');
ok('⑥ Diag 无 stream 回落决策行（真流式读面在位）',
  !diagText.includes('slice-chunk read fallback'));

await browser.close();
L(`probe_attach_stream: ${checker.total - checker.fails}/${checker.total} pass`);
L(checker.fails === 0 ? 'ALL PASS' : `${checker.fails} FAIL`);
process.exit(checker.fails === 0 ? 0 : 1);
