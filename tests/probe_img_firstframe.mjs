// 图片重进首帧探针（fix_image_card_skeleton_flash，2026-11-28）。
// 病象：Web BlobMedia 每次挂载恒回 IDB 取字节、新铸 Blob
// URL，进入/重进含图备忘首帧恒占位（.atomic-placeholder
// 或无 src 的预留 img），图随后才到——可见占位闪。
// 根治：已解析媒体 (fid, gen) 进程内缓存 + 信号同步种子，
// 重进首帧即图面。本探针：导入双图夹具（image 块 +
// imgTextCard，走设置页备份导入 UI 流，与 probe_img_
// reserve 同口径）→ 首进预热（两图上屏）→ 装
// MutationObserver → 返回列表 → 重进 → 断言观察窗内：
//   ① .atomic-placeholder 节点零插入；
//   ② 无 src 的 img 节点零插入；
//   ③ 带 src 的 img 插入 ≥2（两 fid 呈现点均直达）；
//   ④ 列表封面空占位 div.img-cover 零插入；
//   ⑤ 列表封面 img.img-cover 带 src 插入 ≥1。
// ④⑤ 为封面管线并入格（feat_home_b_tuning_coverimg）：
// CoverImg 此前自立管线（恒空信号起步、不入共享缓存），
// 返回列表重呈封面必先插空占位 div、图随后替换——与
// 编辑器图面同形异步。并入 MEDIA_URL_CACHE 后回列
// 首帧即带 src 的 img。旧构建负对照：①②④ 必红。
// 用法：node tests/probe_img_firstframe.mjs [baseUrl]
import { chromium } from 'playwright-core';
import fs from 'node:fs';

const exe = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';

const BASE = process.argv[2] || 'http://127.0.0.1:8901';
let pass = 0, fail = 0;
const ok = (name, cond, extra = '') => {
  if (cond) { pass++; console.log('  ✓', name); }
  else { fail++; console.log('  ✗', name, extra); }
};

// ---- 最小 ZIP 构造（与 probe_img_reserve 同夹具） ----
const CRC_TABLE = (() => {
  const t = new Uint32Array(256);
  for (let n = 0; n < 256; n++) {
    let c = n;
    for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
    t[n] = c >>> 0;
  }
  return t;
})();
function crc32(buf) {
  let c = 0xffffffff;
  for (const b of buf) c = CRC_TABLE[(c ^ b) & 0xff] ^ (c >>> 8);
  return (c ^ 0xffffffff) >>> 0;
}
function makeZip(files) {
  const enc = new TextEncoder();
  const chunks = []; const central = []; let offset = 0;
  for (const [name, data] of files) {
    const nb = enc.encode(name);
    const crc = crc32(data);
    const lh = new DataView(new ArrayBuffer(30));
    lh.setUint32(0, 0x04034b50, true); lh.setUint16(4, 20, true);
    lh.setUint32(14, crc, true);
    lh.setUint32(18, data.length, true); lh.setUint32(22, data.length, true);
    lh.setUint16(26, nb.length, true);
    chunks.push(new Uint8Array(lh.buffer), nb, data);
    const ch = new DataView(new ArrayBuffer(46));
    ch.setUint32(0, 0x02014b50, true); ch.setUint16(4, 20, true);
    ch.setUint16(6, 20, true); ch.setUint32(16, crc, true);
    ch.setUint32(20, data.length, true); ch.setUint32(24, data.length, true);
    ch.setUint16(28, nb.length, true); ch.setUint32(42, offset, true);
    central.push(new Uint8Array(ch.buffer), nb);
    offset += 30 + nb.length + data.length;
  }
  const cdSize = central.reduce((s, c) => s + c.length, 0);
  const end = new DataView(new ArrayBuffer(22));
  end.setUint32(0, 0x06054b50, true);
  end.setUint16(8, files.length, true); end.setUint16(10, files.length, true);
  end.setUint32(12, cdSize, true); end.setUint32(16, offset, true);
  chunks.push(...central, new Uint8Array(end.buffer));
  const total = chunks.reduce((s, c) => s + c.length, 0);
  const out = new Uint8Array(total); let p = 0;
  for (const c of chunks) { out.set(c, p); p += c.length; }
  return out;
}
async function solidPng(page, w, h, rgb) {
  return page.evaluate(async ([w, h, rgb]) => {
    const c = document.createElement('canvas'); c.width = w; c.height = h;
    const x = c.getContext('2d');
    x.fillStyle = `rgb(${rgb[0]},${rgb[1]},${rgb[2]})`; x.fillRect(0, 0, w, h);
    const blob = await new Promise(r => c.toBlob(r, 'image/png'));
    return Array.from(new Uint8Array(await blob.arrayBuffer()));
  }, [w, h, rgb]);
}

const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const ctx = await browser.newContext({
  viewport: { width: 390, height: 844 }, locale: 'zh-CN',
});
const page = await ctx.newPage();
page.on('pageerror', e => console.log('  [pageerror]', String(e).slice(0, 160)));

await page.goto(BASE + '/', { waitUntil: 'load' });
await page.waitForSelector('h1.page-title', { timeout: 20000 });

const pngRed = new Uint8Array(await solidPng(page, 900, 450, [255, 0, 0]));
const pngGreen = new Uint8Array(await solidPng(page, 640, 320, [0, 200, 0]));
const memo = {
  id: 'ff1', title: '首帧夹具', pinned: false,
  createdAt: '2026-11-22T10:00:00+08:00', updatedAt: '2026-11-22T10:00:00+08:00',
  doc: [
    { id: 'ff-t', type: 'paragraph', children: [{ text: '首帧探针正文' }] },
    { id: 'ff-img', type: 'image', attrs: { fileId: 'ffred' }, children: [] },
    { id: 'ff-card', type: 'imgTextCard', attrs: { fileId: 'ffgreen' }, children: [{ text: '图文卡文本' }] },
  ],
};
const enc = new TextEncoder();
const zip = makeZip([
  ['memos.json', enc.encode(JSON.stringify({ version: 2, memos: [memo] }))],
  ['manifest.json', enc.encode(JSON.stringify({
    version: 1,
    attachments: {
      ffred: { name: 'ffred.png', type: 'image/png' },
      ffgreen: { name: 'ffgreen.png', type: 'image/png' },
    },
  }))],
  ['attachments/ffred', pngRed],
  ['attachments/ffgreen', pngGreen],
]);
fs.writeFileSync('/tmp/ff_firstframe.zip', zip);

// 备份导入 UI 流（probe_img_reserve 同口径）
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', '/tmp/ff_firstframe.zip');
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
await page.waitForFunction(
  () => document.querySelector('.backup-toast')?.innerText.includes('已导入'),
  null, { polling: 200, timeout: 15000 });
await page.click('.editor-fab.left');
await page.waitForSelector('.seg-row', { timeout: 8000 });
await page.click('.editor-fab.left');
await page.waitForSelector('.glass-search-trigger', { state: 'attached', timeout: 10000 });

const openMemo = async () => {
  await page.evaluate(() => {
    const el = [...document.querySelectorAll('.img-card-title-text, .list-item .item-title-text')]
      .find((e) => e.textContent.includes('首帧夹具'));
    if (el) el.click();
  });
  await page.waitForSelector('.detail', { timeout: 8000 });
};
const editorBlobImgs = () => page.evaluate(() =>
  Array.from(document.querySelectorAll('.detail img'))
    .filter(i => (i.getAttribute('src') || '').startsWith('blob:')));

// 首进（冷路预热）：两图上屏
await openMemo();
await page.waitForFunction(
  () => Array.from(document.querySelectorAll('.detail img'))
    .filter(i => (i.getAttribute('src') || '').startsWith('blob:') && i.naturalWidth > 0).length >= 2,
  null, { timeout: 15000 });
await page.waitForTimeout(400);
ok('⓪ 首进冷路两图最终上屏（预热成立）', (await editorBlobImgs()).length >= 2);

// 装观察器：统计占位节点与无 src img 的插入
await page.evaluate(() => {
  window.__ff = { placeholder: 0, imgNoSrc: 0, imgWithSrc: 0, coverPlaceholder: 0, coverImg: 0 };
  const scan = (node) => {
    if (node.nodeType !== 1) return;
    const els = [node, ...node.querySelectorAll('*')];
    for (const el of els) {
      if (el.classList && el.classList.contains('atomic-placeholder')) window.__ff.placeholder++;
      if (el.tagName === 'DIV' && el.classList && el.classList.contains('img-cover')) window.__ff.coverPlaceholder++;
      if (el.tagName === 'IMG') {
        if ((el.getAttribute('src') || '').length > 0) {
          window.__ff.imgWithSrc++;
          if (el.classList && el.classList.contains('img-cover')) window.__ff.coverImg++;
        }
        else window.__ff.imgNoSrc++;
      }
    }
  };
  window.__ffObs = new MutationObserver((muts) => {
    for (const m of muts) for (const n of m.addedNodes) scan(n);
  });
  window.__ffObs.observe(document.body, { childList: true, subtree: true });
});

// 返回列表
await page.click('.editor-fab.left');
await page.waitForSelector('.glass-search-trigger', { state: 'attached', timeout: 10000 });
await page.waitForTimeout(300);

// 重进同篇
await openMemo();
await page.waitForFunction(
  () => Array.from(document.querySelectorAll('.detail img'))
    .filter(i => (i.getAttribute('src') || '').startsWith('blob:') && i.naturalWidth > 0).length >= 2,
  null, { timeout: 15000 });
await page.waitForTimeout(250);

const ff = await page.evaluate(() => {
  window.__ffObs.disconnect();
  return window.__ff;
});
console.log('firstframe counters:', JSON.stringify(ff));
ok('① 重进观察窗内 .atomic-placeholder 零插入', ff.placeholder === 0, JSON.stringify(ff));
ok('② 重进观察窗内无 src 的 img 零插入', ff.imgNoSrc === 0, JSON.stringify(ff));
ok('③ 重进带 src 的 img 插入 ≥2（两呈现点直达）', ff.imgWithSrc >= 2, JSON.stringify(ff));
ok('④ 回列封面空占位 div.img-cover 零插入（封面并入共享管线）', ff.coverPlaceholder === 0, JSON.stringify(ff));
ok('⑤ 回列封面 img.img-cover 带 src 插入 ≥1（首帧即图面）', ff.coverImg >= 1, JSON.stringify(ff));

await browser.close();
console.log(`\nprobe_img_firstframe: ${pass} passed, ${fail} failed`);
if (fail === 0 && pass > 0) console.log('ALL PASS');
process.exit(fail ? 1 : 0);
