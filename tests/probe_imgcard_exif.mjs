// probe_imgcard_exif.mjs — EXIF 竖图图高定向锁（线 Q）。
//
// 病史：字节尺寸解析（imgsize）只认 JPEG SOF 存储尺寸、
// 忽略 EXIF 方向，手机竖拍图（存储横图+方向 6/8）的预留
// 宽高比与浏览器 natural（已定向）相反：图文卡 cover 裁
// 成横条、独立图/MD 图盒高错位，补推位移失据（云端双栏
// 实证 437px→100px 裁切条）。根治：解析器返回定向后尺
// 寸（JPEG APP1/PNG eXIf/WebP EXIF 同走 orient_size）。
//
// 断言（行为锁，不锁文本）：同像素竖图 EXIF6 与无 EXIF
// 两形，在图文卡/独立图/MD 预览三面盒高逐值一致（±2）、
// 预留 aspect-ratio == 显示宽高比（natural 逐值）、MD 源
// 码往返后盒高稳定。负对照：定向失效（orient 恒等）时
// EXIF 面盒高与无 EXIF 面分叉判红（单测同锁）。
// 用法：node probe_imgcard_exif.mjs [base]
import { L, baseArg, makeChecker, launchBrowser, mobilePage, zipStore, sleep } from './lib/harness.mjs';

const base = baseArg();
const browser = await launchBrowser();
const { ok, finish } = makeChecker();
const { ctx, page } = await mobilePage(browser, {
  ctx: { viewport: { width: 1280, height: 900 } },
  init: ['hint'],
  pageerror: 'log160',
});
page.setDefaultTimeout(30000);

const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });

await page.goto(base, { waitUntil: 'load' });
await page.waitForFunction(() => !document.querySelector('#mn-splash') && !document.querySelector('#mn-splash-static') && !!document.querySelector('h1.page-title'), null, { timeout: 60000 });

// 夹具图：canvas 生成 JPEG；EXIF 形在 SOI 后拼 APP1
// （Exif\0\0 + TIFF IFD0 方向 6），存储 1600x900、
// 显示 900x1600；无 EXIF 形直接生成 900x1600。
const imgs = await page.evaluate(async () => {
  async function jpegBytes(w, h, rgb) {
    const c = document.createElement('canvas'); c.width = w; c.height = h;
    const x = c.getContext('2d'); x.fillStyle = `rgb(${rgb[0]},${rgb[1]},${rgb[2]})`; x.fillRect(0, 0, w, h);
    const blob = await new Promise((r) => c.toBlob(r, 'image/jpeg', 0.9));
    return new Uint8Array(await blob.arrayBuffer());
  }
  function exifApp1(orientation) {
    // TIFF 小端：头 8 + IFD0（条数 1 + 条目 12 + 下一 IFD 4）
    const tiff = new Uint8Array(8 + 2 + 12 + 4);
    const dv = new DataView(tiff.buffer);
    tiff[0] = 0x49; tiff[1] = 0x49; dv.setUint16(2, 42, true); dv.setUint32(4, 8, true);
    dv.setUint16(8, 1, true);
    dv.setUint16(10, 0x0112, true); dv.setUint16(12, 3, true); dv.setUint32(14, 1, true);
    dv.setUint16(18, orientation, true);
    const payload = new Uint8Array(6 + tiff.length);
    payload.set([0x45, 0x78, 0x69, 0x66, 0, 0], 0); payload.set(tiff, 6);
    const seg = new Uint8Array(4 + payload.length);
    seg[0] = 0xFF; seg[1] = 0xE1;
    new DataView(seg.buffer).setUint16(2, payload.length + 2, false);
    seg.set(payload, 4);
    return seg;
  }
  const stored = await jpegBytes(1600, 900, [200, 60, 60]);
  const app1 = exifApp1(6);
  const exif = new Uint8Array(stored.length + app1.length);
  exif.set(stored.subarray(0, 2), 0); exif.set(app1, 2); exif.set(stored.subarray(2), 2 + app1.length);
  const plain = await jpegBytes(900, 1600, [60, 60, 200]);
  const b64 = (u8) => { let s = ''; for (let i = 0; i < u8.length; i += 8192) s += String.fromCharCode(...u8.subarray(i, i + 8192)); return btoa(s); };
  return { exif: Array.from(exif), plain: Array.from(plain), exifUri: 'data:image/jpeg;base64,' + b64(exif), plainUri: 'data:image/jpeg;base64,' + b64(plain) };
});

const doc = [
  para('ih-p0', '图高探针：EXIF 竖图与无 EXIF 竖图同像素对照'),
  { id: 'ih-card-exif', type: 'imgTextCard', attrs: { fileId: 'exif1' }, children: [{ text: 'EXIF6 图文卡' }] },
  { id: 'ih-card-plain', type: 'imgTextCard', attrs: { fileId: 'plain1' }, children: [{ text: '无EXIF 图文卡' }] },
  { id: 'ih-img-exif', type: 'image', attrs: { fileId: 'exif1' }, children: [] },
  { id: 'ih-img-plain', type: 'image', attrs: { fileId: 'plain1' }, children: [] },
  para('ih-md-exif', '![exif](' + imgs.exifUri + ')'),
  para('ih-md-plain', '![plain](' + imgs.plainUri + ')'),
  para('ih-p9', '文末'),
];
const zip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: [{ id: 'ih-note', title: 'ih-note', pinned: false, createdAt: TS, updatedAt: TS, doc }], avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: { exif1: { name: 'exif6.jpg', type: 'image/jpeg' }, plain1: { name: 'plain.jpg', type: 'image/jpeg' } } }) },
  { name: 'attachments/exif1', data: new Uint8Array(imgs.exif) },
  { name: 'attachments/plain1', data: new Uint8Array(imgs.plain) },
]);
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content');
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached' });
await page.setInputFiles('#file-import', { name: 'ih.zip', mimeType: 'application/zip', buffer: zip });
await page.waitForSelector('.backup-modal');
await page.$eval('.backup-modal .backup-btn.secondary', (e) => e.click());
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
L('IMPORT ok');

await page.goto(base + '?open=ih-note', { waitUntil: 'domcontentloaded' });
await page.waitForSelector('[data-bid="ih-p0"]', { timeout: 60000 });
await page.evaluate(async () => {
  for (let y = 0; y < document.body.scrollHeight; y += 400) { scrollTo(0, y); await new Promise((r) => setTimeout(r, 120)); }
  scrollTo(0, 0);
});
await page.waitForFunction(() => {
  const imgs2 = [...document.querySelectorAll('.editor-body img')];
  return imgs2.length >= 6 && imgs2.every((i) => i.complete && i.naturalWidth > 0);
}, null, { timeout: 30000 });
await sleep(800);

const measureAll = () => page.evaluate(() => {
  const order = ['ih-card-exif', 'ih-card-plain', 'ih-img-exif', 'ih-img-plain', 'ih-md-exif', 'ih-md-plain'];
  const all = [...document.querySelectorAll('.editor-body img')];
  const out = {};
  order.forEach((bid, ix) => {
    const img = all[ix];
    if (!img) { out[bid] = { missing: true }; return; }
    const r = img.getBoundingClientRect();
    out[bid] = {
      w: Math.round(r.width), h: Math.round(r.height),
      natural: img.naturalWidth + 'x' + img.naturalHeight,
      style: img.getAttribute('style') || '',
    };
  });
  return out;
});

let m = await measureAll();
L(JSON.stringify(m));
const near = (a, b) => Math.abs(a - b) <= 2;
ok('EXIF 图浏览器 natural 为定向后 900x1600（夹具有效性）', m['ih-card-exif'].natural === '900x1600');
ok(`图文卡 EXIF/无EXIF 盒高一致 exif=${m['ih-card-exif'].h} plain=${m['ih-card-plain'].h}`, near(m['ih-card-exif'].h, m['ih-card-plain'].h));
ok(`独立图 EXIF/无EXIF 盒高一致 exif=${m['ih-img-exif'].h} plain=${m['ih-img-plain'].h}`, near(m['ih-img-exif'].h, m['ih-img-plain'].h));
ok(`MD 图 EXIF/无EXIF 盒高一致 exif=${m['ih-md-exif'].h} plain=${m['ih-md-plain'].h}`, near(m['ih-md-exif'].h, m['ih-md-plain'].h));
ok('图文卡 EXIF 预留比 == 显示比 900/1600', m['ih-card-exif'].style.includes('aspect-ratio:900/1600'));
ok('MD 图 EXIF 预留比 == 显示比 900/1600', m['ih-md-exif'].style.includes('aspect-ratio:900/1600'));

// MD 源码往返：进源码再退出，盒高稳定。
const mdBefore = m['ih-md-exif'].h;
await page.locator('[data-bid="ih-md-exif"]').tap({ position: { x: 40, y: 10 } }).catch(() => {});
await sleep(700);
await page.locator('[data-bid="ih-p9"]').tap({ position: { x: 40, y: 10 } }).catch(() => {});
await sleep(900);
m = await measureAll();
ok(`MD 源码往返后 EXIF 图盒高稳定 before=${mdBefore} after=${m['ih-md-exif'].h}`, near(m['ih-md-exif'].h, mdBefore));

await ctx.close();
await browser.close();
finish();
