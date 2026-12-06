// 玻璃模糊实测探针（fix_glass_blur_census）：深色/饱和图压钮取证。
// 机制判别（三路）：夹具图左 6% 纯蓝、余纯红，竖向均一——
// 编辑页返回钮（.editor-fab.left，玻璃 control 档）滚至红蓝界
// 压钮位时，对钮盘环采样点 + 钮外两侧背板点做像素对账：
//   ① 背板两点须异色（蓝/红），否则定位无效、判失败重报；
//   ② 钮环各点 G 通道均值：不透明冒充 ≈255；玻璃罩层合成
//      预测 = 罩层 alpha × 255（背板红/蓝 G 恒 0）：照抄代
//      0.9 罩层 ≈230（实测合）；2026-11-28 透出初改判后
//      control 罩层 0.6 → ≈153（实测合）；同日再改判三档
//      统一透出 16%、control 罩层 0.84 → ≈214；
//   ③ 钮环各点 (R−B) 离散度：真模糊 → 界面被抹匀、离散小；
//      只有罩无模糊 → 各点随背板分裂、离散大。
// 标题胶囊（.editor-title-capsule）左端压纯红区，同样看 G 均值。
// 引擎：chromium（本地 headless shell）/ webkit（本地 WPE
// MiniBrowser，WebKit 口径、非 iOS 真机终判）双跑，argv[3] 选。
// 用法：node probe_glass_blur.mjs [base] [chromium|webkit]
import { chromium, webkit } from 'playwright-core';
import zlib from 'node:zlib';

const base = process.argv[2] || 'http://localhost:8096/';
const engine = process.argv[3] || 'chromium';
const L = (...a) => console.log(...a);

// ── 工具：CRC32 + ZIP store（同 probe_avatar_button 口径） ──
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
// 纯色分带 PNG（左 frac 纯蓝、余纯红），无损 store 式 IDAT。
function splitPNG(w, h, frac) {
  const raw = Buffer.alloc((w * 4 + 1) * h);
  const bx = Math.floor(w * frac);
  for (let y = 0; y < h; y++) {
    const row = y * (w * 4 + 1);
    raw[row] = 0;
    for (let x = 0; x < w; x++) {
      const o = row + 1 + x * 4;
      if (x < bx) { raw[o] = 0; raw[o + 1] = 0; raw[o + 2] = 255; }
      else { raw[o] = 255; raw[o + 1] = 0; raw[o + 2] = 0; }
      raw[o + 3] = 255;
    }
  }
  const chunk = (type, data) => {
    const len = Buffer.alloc(4); len.writeUInt32BE(data.length);
    const td = Buffer.concat([Buffer.from(type), data]);
    const crc = Buffer.alloc(4); crc.writeUInt32BE(crc32(td));
    return Buffer.concat([len, td, crc]);
  };
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(w, 0); ihdr.writeUInt32BE(h, 4);
  ihdr[8] = 8; ihdr[9] = 6;
  return Buffer.concat([
    Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]),
    chunk('IHDR', ihdr),
    chunk('IDAT', zlib.deflateSync(raw, { level: 6 })),
    chunk('IEND', Buffer.alloc(0)),
  ]);
}

const ts = new Date().toISOString();
const filler = Array.from({ length: 14 }, (_, i) => ({
  id: 'g1-f' + i, type: 'paragraph',
  children: [{ text: '填充段落 ' + (i + 1) + '：' + '玻璃模糊量测需要足够的滚动行程。'.repeat(6) }],
}));
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: ts, memos: [
    { id: 'glass-1', title: '玻璃量测', pinned: false, createdAt: ts, updatedAt: ts,
      doc: [
        { id: 'g1-img', type: 'image', attrs: { fileId: 'glassband' }, children: [{ text: '' }] },
        ...filler,
      ] },
  ], avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: { glassband: { name: 'band.png', type: 'image/png' } } }) },
  { name: 'attachments/glassband', data: splitPNG(800, 1000, 0.06) },
]);

const exe = engine === 'webkit'
  ? process.env.HOME + '/.cache/ms-playwright/webkit-2388/pw_run.sh'
  : process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
const browser = engine === 'webkit'
  ? await webkit.launch({ executablePath: exe })
  : await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 } });
const page = await ctx.newPage();
page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 200)));
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 30000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', { name: 'glass.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });

await page.goto(base + '?open=glass-1', { waitUntil: 'load' });
await page.waitForSelector('.editor-fab.left', { timeout: 15000 });
await page.waitForSelector('.editor-body img', { timeout: 15000 });
await page.waitForTimeout(600);

// 计算样式（CSS 交付面）：bg 应为 @supports 半透值、filter 应为 blur。
const css = await page.$eval('.editor-fab.left', (e) => {
  const c = getComputedStyle(e);
  return { bg: c.backgroundColor, bf: c.backdropFilter || c.webkitBackdropFilter || '' };
});
L('CSS fab', JSON.stringify(css));

// 滚动态：把图带滚到钮下（图顶 ≤ 10 且图底 ≥ 70）。
await page.evaluate(() => {
  const img = document.querySelector('.editor-body img');
  const r = img.getBoundingClientRect();
  window.scrollTo(0, window.scrollY + r.top - 6);
});
await page.waitForTimeout(500);
const geom = await page.evaluate(() => {
  const fab = document.querySelector('.editor-fab.left').getBoundingClientRect();
  const img = document.querySelector('.editor-body img').getBoundingClientRect();
  const cap = document.querySelector('.editor-title-capsule')?.getBoundingClientRect();
  return { fab: { x: fab.x, y: fab.y, w: fab.width, h: fab.height },
           img: { x: img.x, y: img.y, w: img.width, h: img.height },
           cap: cap ? { x: cap.x, y: cap.y, w: cap.width, h: cap.height } : null };
});
L('GEOM', JSON.stringify(geom));

// 截图 → 同页 canvas 解码采样（data URL 不污染 canvas）。
const shot = await page.screenshot();
const b64 = Buffer.from(shot).toString('base64');
const samples = await page.evaluate(async ({ b64, geom }) => {
  const img = new Image();
  await new Promise((res, rej) => { img.onload = res; img.onerror = rej; img.src = 'data:image/png;base64,' + b64; });
  const cv = document.createElement('canvas');
  cv.width = img.width; cv.height = img.height;
  const cx = cv.getContext('2d');
  cx.drawImage(img, 0, 0);
  const px = (x, y) => { const d = cx.getImageData(Math.round(x), Math.round(y), 1, 1).data; return [d[0], d[1], d[2]]; };
  const fcx = geom.fab.x + geom.fab.w / 2, fcy = geom.fab.y + geom.fab.h / 2;
  const ring = [];
  for (let i = 0; i < 10; i++) {
    const a = (i / 10) * Math.PI * 2;
    ring.push(px(fcx + Math.cos(a) * 17, fcy + Math.sin(a) * 17));
  }
  const backL = px(fcx - 34, fcy), backR = px(fcx + 34, fcy);
  let capPts = [];
  if (geom.cap) {
    for (const dx of [14, 22, 30]) capPts.push(px(geom.cap.x + dx, geom.cap.y + geom.cap.h / 2));
  }
  return { ring, backL, backR, capPts };
}, { b64, geom });
const mean = (arr, i) => arr.reduce((a, p) => a + p[i], 0) / arr.length;
const spreadRB = samples.ring.map(p => p[0] - p[2]);
const spread = Math.max(...spreadRB) - Math.min(...spreadRB);
L('BACKDROP L/R', JSON.stringify(samples.backL), JSON.stringify(samples.backR));
L('FAB ring mean RGB', [0, 1, 2].map(i => Math.round(mean(samples.ring, i))).join(','),
  'G≈', Math.round(mean(samples.ring, 1)), 'R-B spread', spread);
L('FAB ring pts', samples.ring.map(p => p.join('/')).join(' '));
if (samples.capPts.length) L('CAPSULE pts (over red)', samples.capPts.map(p => p.join('/')).join(' '),
  'G≈', Math.round(mean(samples.capPts, 1)));
await browser.close();
