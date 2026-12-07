// G11 导出往返探针（行为覆盖补齐，PDF 阶段二线 C）：
// 含文本/图片/卡块/列表/公式的笔记，断言三条导出链内容不丢：
//  ① HTML 导出物含标题/正文/列表项/卡说明/公式/内嵌图；
//  ② PDF 打印面（导出 PDF 开打印窗，page.pdf 落盘）可解析
//     （%PDF 头 + 页数 ≥1 + %%EOF）、文本层可抽取且含标题
//     正文、图片 XObject 在场；
//  ③ 备份导出包（zip）导入全新上下文往返，编辑页内容全量
//     在场（标题/正文/列表/卡/公式源码/图片）。
// 范式照 probe_export_sync.mjs（夹具 zip 替换导入 + __blobs
// 捕获导出物）。用法：node probe_export_pdf_roundtrip.mjs [base]
import { chromium } from 'playwright-core';
import { exe } from './lib/launch.mjs';
import zlib from 'node:zlib';

const base = process.argv[2] || 'http://localhost:8096/';

let failures = 0;
const ok = (name, cond, val) => {
  if (!cond) failures++;
  console.log((cond ? '✓ ' : '✗ ') + name + (val !== undefined ? ' = ' + val : ''));
};

// ── zip store（夹具打包，照 export_sync 范式）──
const crcTable = (() => { const t = []; for (let n = 0; n < 256; n++) { let c = n; for (let k = 0; k < 8; k++) c = c & 1 ? 0xEDB88320 ^ (c >>> 1) : c >>> 1; t[n] = c >>> 0; } return t; })();
function crc32(buf) { let c = 0xFFFFFFFF; for (const b of buf) c = crcTable[(c ^ b) & 0xFF] ^ (c >>> 8); return (c ^ 0xFFFFFFFF) >>> 0; }
function zipStore(files) {
  const enc = new TextEncoder();
  const chunks = []; const central = []; let offset = 0;
  for (const f of files) {
    const name = enc.encode(f.name); const data = typeof f.data === 'string' ? enc.encode(f.data) : f.data;
    const crc = crc32(data); const size = data.length;
    const lh = new DataView(new ArrayBuffer(30));
    lh.setUint32(0, 0x04034b50, true); lh.setUint16(4, 20, true); lh.setUint16(6, 0x0800, true);
    lh.setUint32(14, crc, true); lh.setUint32(18, size, true); lh.setUint32(22, size, true);
    lh.setUint16(26, name.length, true);
    chunks.push(Buffer.from(lh.buffer), Buffer.from(name), Buffer.from(data));
    const ch = new DataView(new ArrayBuffer(46));
    ch.setUint32(0, 0x02014b50, true); ch.setUint16(4, 20, true); ch.setUint16(6, 20, true); ch.setUint16(8, 0x0800, true);
    ch.setUint32(16, crc, true); ch.setUint32(20, size, true); ch.setUint32(24, size, true);
    ch.setUint16(28, name.length, true); ch.setUint32(42, offset, true);
    central.push(Buffer.from(ch.buffer), Buffer.from(name)); offset += 30 + name.length + size;
  }
  const cdSize = central.reduce((a, c) => a + c.length, 0);
  const end = new DataView(new ArrayBuffer(22));
  end.setUint32(0, 0x06054b50, true); end.setUint16(8, files.length, true); end.setUint16(10, files.length, true);
  end.setUint32(12, cdSize, true); end.setUint32(16, offset, true);
  return Buffer.concat([...chunks, ...central, Buffer.from(end.buffer)]);
}

// zip 读取（导出包对账：中央目录 + store/deflate 两形）
function unzipEntries(buf) {
  const out = new Map();
  let eocd = -1;
  for (let i = buf.length - 22; i >= 0; i--) {
    if (buf.readUInt32LE(i) === 0x06054b50) { eocd = i; break; }
  }
  if (eocd < 0) return out;
  const count = buf.readUInt16LE(eocd + 10);
  let off = buf.readUInt32LE(eocd + 16);
  for (let n = 0; n < count; n++) {
    if (buf.readUInt32LE(off) !== 0x02014b50) break;
    const method = buf.readUInt16LE(off + 10);
    const size = buf.readUInt32LE(off + 20);
    const nameLen = buf.readUInt16LE(off + 28);
    const extraLen = buf.readUInt16LE(off + 30);
    const commentLen = buf.readUInt16LE(off + 32);
    const localOff = buf.readUInt32LE(off + 42);
    const name = buf.toString('utf8', off + 46, off + 46 + nameLen);
    const lNameLen = buf.readUInt16LE(localOff + 26);
    const lExtraLen = buf.readUInt16LE(localOff + 28);
    const dataStart = localOff + 30 + lNameLen + lExtraLen;
    const raw = buf.subarray(dataStart, dataStart + size);
    try { out.set(name, method === 8 ? zlib.inflateRawSync(raw) : Buffer.from(raw)); } catch (e) { /* 坏条目留空，断言面报 */ }
    off += 46 + nameLen + extraLen + commentLen;
  }
  return out;
}

// 64×64 纯色 PNG（真图字节，PDF 图片 XObject 判读不靠 1×1 占位）
function makePng(size = 64) {
  const chunk = (type, data) => {
    const len = Buffer.alloc(4); len.writeUInt32BE(data.length);
    const body = Buffer.concat([Buffer.from(type, 'ascii'), data]);
    const crc = Buffer.alloc(4); crc.writeUInt32BE(crc32(body));
    return Buffer.concat([len, body, crc]);
  };
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(size, 0); ihdr.writeUInt32BE(size, 4);
  ihdr[8] = 8; ihdr[9] = 2; // 8bit RGB
  const row = Buffer.concat([Buffer.from([0]), Buffer.alloc(size * 3, 0x66)]);
  const raw = Buffer.concat(Array.from({ length: size }, () => row));
  return Buffer.concat([
    Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
    chunk('IHDR', ihdr), chunk('IDAT', zlib.deflateSync(raw)), chunk('IEND', Buffer.alloc(0)),
  ]);
}

// ── PDF 文本抽取（ToUnicode CMap + 内容流 Tj/TJ，
// Chromium 打印面产物口径；不依赖 pdftotext 外部工具）──
function parsePdf(buf) {
  const latin = buf.toString('latin1');
  const objects = new Map(); // num -> {dict, stream(Buffer|null)}
  const re = /(\d+)\s+0\s+obj\b([\s\S]*?)endobj/g;
  let m;
  while ((m = re.exec(latin)) !== null) {
    const num = Number(m[1]); const body = m[2];
    let stream = null;
    const si = body.indexOf('stream');
    if (si >= 0) {
      let start = si + 6;
      if (body[start] === '\r') start++;
      if (body[start] === '\n') start++;
      const ei = body.lastIndexOf('endstream');
      const raw = Buffer.from(body.slice(start, ei).replace(/\r?\n$/, ''), 'latin1');
      if (/FlateDecode/.test(body.slice(0, si))) {
        try { stream = zlib.inflateSync(raw); } catch (e) { stream = null; }
      } else stream = raw;
    }
    objects.set(num, { dict: body, stream });
  }
  // ToUnicode CMap 解析：bfchar / bfrange → code(数字) → unicode 串
  const parseCMap = (text) => {
    const map = new Map();
    const hexToStr = (h) => {
      let s = '';
      for (let i = 0; i + 4 <= h.length; i += 4) s += String.fromCharCode(parseInt(h.slice(i, i + 4), 16));
      if (h.length % 4 === 2) s += String.fromCharCode(parseInt(h.slice(-2), 16));
      return s;
    };
    for (const sec of text.matchAll(/beginbfchar([\s\S]*?)endbfchar/g)) {
      for (const p of sec[1].matchAll(/<([0-9A-Fa-f]+)>\s*<([0-9A-Fa-f]+)>/g)) {
        map.set(parseInt(p[1], 16), hexToStr(p[2]));
      }
    }
    for (const sec of text.matchAll(/beginbfrange([\s\S]*?)endbfrange/g)) {
      for (const p of sec[1].matchAll(/<([0-9A-Fa-f]+)>\s*<([0-9A-Fa-f]+)>\s*(<([0-9A-Fa-f]+)>|\[([^\]]*)\])/g)) {
        const lo = parseInt(p[1], 16); const hi = parseInt(p[2], 16);
        if (p[4]) {
          const base = parseInt(p[4].slice(-4), 16);
          const prefix = p[4].length > 4 ? hexToStr(p[4].slice(0, -4)) : '';
          for (let c = lo; c <= hi; c++) map.set(c, prefix + String.fromCharCode(base + (c - lo)));
        } else if (p[5]) {
          const vals = [...p[5].matchAll(/<([0-9A-Fa-f]+)>/g)].map((v) => hexToStr(v[1]));
          vals.forEach((v, i) => map.set(lo + i, v));
        }
      }
    }
    return map;
  };
  // 字体对象 → cmap
  const fontCmaps = new Map();
  for (const [num, o] of objects) {
    const tu = o.dict.match(/\/ToUnicode\s+(\d+)\s+0\s+R/);
    if (tu) {
      const cmapObj = objects.get(Number(tu[1]));
      if (cmapObj && cmapObj.stream) fontCmaps.set(num, parseCMap(cmapObj.stream.toString('latin1')));
    }
  }
  const union = new Map();
  for (const cmap of fontCmaps.values()) for (const [k, v] of cmap) if (!union.has(k)) union.set(k, v);

  let pages = 0; let images = 0; let text = '';
  // 内容流文本抽取：字体名/XObject 名取本流 Resources
  // （页与 Form XObject 各带一份——页眉 chrome/卡块文本
  // 在 Form 内，须随 Do 递归，pdftotext 对账坐实）。
  const extractStream = (dictText, stream, depth) => {
    if (!stream || depth > 5) return '';
    const fontByName = new Map();
    for (const f of dictText.matchAll(/\/(F\w*)\s+(\d+)\s+0\s+R/g)) fontByName.set(f[1], Number(f[2]));
    const xobjByName = new Map();
    for (const f of dictText.matchAll(/\/(X\w*)\s+(\d+)\s+0\s+R/g)) xobjByName.set(f[1], Number(f[2]));
    const content = stream.toString('latin1');
    let curFont = null; let out = '';
    const decodeHex = (hex) => {
      const cmap = (curFont && fontCmaps.get(fontByName.get(curFont))) || union;
      const h = hex.replace(/\s+/g, '');
      let str = ''; let twoByteHit = 0;
      for (let i = 0; i + 4 <= h.length; i += 4) if (cmap.has(parseInt(h.slice(i, i + 4), 16))) twoByteHit++;
      if (h.length >= 4 && twoByteHit > 0) {
        for (let i = 0; i + 4 <= h.length; i += 4) str += cmap.get(parseInt(h.slice(i, i + 4), 16)) ?? '';
      } else {
        for (let i = 0; i + 2 <= h.length; i += 2) str += cmap.get(parseInt(h.slice(i, i + 2), 16)) ?? String.fromCharCode(parseInt(h.slice(i, i + 2), 16));
      }
      return str;
    };
    const tokenRe = /\/(F\w*)\s+[\d.]+\s+Tf|\/(X\w*)\s+Do|<([0-9A-Fa-f\s]+)>\s*Tj|\[([^\]]*)\]\s*TJ|\((?:\\.|[^\\()])*\)\s*Tj/g;
    let t;
    while ((t = tokenRe.exec(content)) !== null) {
      if (t[1]) { curFont = t[1]; continue; }
      if (t[2]) {
        const xo = objects.get(xobjByName.get(t[2]));
        if (xo && /\/Subtype\s*\/Form/.test(xo.dict)) out += extractStream(xo.dict, xo.stream, depth + 1);
        continue;
      }
      if (t[3]) out += decodeHex(t[3]);
      else if (t[4]) for (const h of t[4].matchAll(/<([0-9A-Fa-f\s]+)>/g)) out += decodeHex(h[1]);
      else out += t[0].slice(1, t[0].lastIndexOf(')')).replace(/\\(.)/g, '$1');
    }
    return out;
  };
  for (const [, o] of objects) {
    if (/\/Subtype\s*\/Image/.test(o.dict)) images++;
    if (!/\/Type\s*\/Page(?![a-zA-Z])/.test(o.dict)) continue;
    pages++;
    let resText = o.dict;
    const resRef = o.dict.match(/\/Resources\s+(\d+)\s+0\s+R/);
    if (resRef && objects.get(Number(resRef[1]))) resText += objects.get(Number(resRef[1])).dict;
    const contentRefs = [];
    const cm = o.dict.match(/\/Contents\s+(\d+)\s+0\s+R/) || o.dict.match(/\/Contents\s*\[([^\]]*)\]/);
    if (cm) {
      if (cm[1] && /^\d+$/.test(cm[1])) contentRefs.push(Number(cm[1]));
      else for (const r of (cm[1] || '').matchAll(/(\d+)\s+0\s+R/g)) contentRefs.push(Number(r[1]));
    }
    for (const ref of contentRefs) {
      const cObj = objects.get(ref);
      if (cObj) text += extractStream(resText, cObj.stream, 0) + '\n';
    }
  }
  return { pages, images, text };
}

// ── 夹具：文本/图片/卡块/列表/公式全集一篇 ──
const ts = new Date().toISOString();
// 标题 ≤10 标量：导出页眉胶囊超 10 截断（shownTitle 口径），
// 打印窗/PDF 文本断言须以全题在场为据。
const TITLE = 'RoundTr往返';
const doc = [
  { id: 'r-h', type: 'heading', attrs: { level: 1 }, children: [{ text: '章节标题HeadingRT' }] },
  { id: 'r-p', type: 'paragraph', children: [{ text: '正文往返BodyRT段落，含公式 $E=mc^2$ 在行内。' }] },
  { id: 'r-img', type: 'image', attrs: { fileId: 'imgRT' }, children: [] },
  { id: 'r-card', type: 'imgTextCard', attrs: { fileId: 'imgRT' }, children: [{ text: '图文卡说明CardRT' }] },
  { id: 'r-list', type: 'bulleted-list', children: [
    { type: 'list-item', id: 'r-li1', children: [{ text: '列表项甲ListRT' }] },
    { type: 'list-item', id: 'r-li2', children: [{ text: '列表项乙' }] },
  ] },
  { id: 'r-math', type: 'paragraph', children: [{ text: '$$\n\\frac{a}{b}+x^2\n$$' }] },
  { id: 'r-tail', type: 'paragraph', children: [{ text: '尾段TailRT' }] },
];
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: ts, memos: [
    { id: 'rt1', title: TITLE, pinned: false, createdAt: ts, updatedAt: ts, doc },
  ], avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: { imgRT: { name: '往返图.png', type: 'image/png' } } }) },
  { name: 'attachments/imgRT', data: makePng() },
]);

const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });

async function importZip(page, zip, name) {
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 20000 });
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 8000 });
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
  await page.setInputFiles('#file-import', { name, mimeType: 'application/zip', buffer: zip });
  await page.waitForSelector('.backup-modal', { timeout: 8000 });
  await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
  await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
}

async function openExportPanel(page) {
  await page.click('.editor-fab.right');
  await page.waitForSelector('.editor-menu-panel', { timeout: 8000 });
  await page.locator('.editor-menu-panel .menu-item', { hasText: '导出' }).first().click();
  await page.waitForSelector('.editor-export-panel', { timeout: 8000 });
  await page.waitForTimeout(400);
}

// ── 上下文一：导入夹具 → HTML / PDF / 备份包三导出 ──
const ctx1 = await browser.newContext({ viewport: { width: 1280, height: 900 }, acceptDownloads: true });
const page = await ctx1.newPage();
const errors = [];
page.on('pageerror', (e) => errors.push(String(e).slice(0, 160)));
await page.addInitScript(() => {
  window.__blobs = [];
  const oc = URL.createObjectURL.bind(URL);
  URL.createObjectURL = (b) => { try { window.__blobs.push(b); } catch (e) {} return oc(b); };
});
await importZip(page, fixtureZip, 'roundtrip_fixture.zip');
ok('夹具导入', true);
await page.goto(base + '?open=rt1', { waitUntil: 'load' });
await page.waitForSelector('.editor-body [data-bid]', { timeout: 15000 });
await page.waitForFunction(() => {
  const imgs = [...document.querySelectorAll('.editor-body img')];
  return imgs.length > 0 && imgs.every((i) => (i.getAttribute('src') || '').length > 0);
}, null, { timeout: 10000 }).catch(() => {});
await page.waitForTimeout(600);

// ① HTML 导出
await page.evaluate(() => { window.__blobs.length = 0; });
await openExportPanel(page);
await page.click('[data-export-format="html"]');
await page.waitForTimeout(1500);
const html = await page.evaluate(async () => {
  const b = window.__blobs.find((x) => x.type && x.type.includes('text/html'));
  return b ? await b.text() : null;
});
ok('HTML 导出物已捕获', !!html, html ? html.length : 0);
if (html) {
  ok('HTML 含标题', html.includes(TITLE));
  ok('HTML 含章节标题与正文', html.includes('章节标题HeadingRT') && html.includes('正文往返BodyRT段落'));
  ok('HTML 含列表项', html.includes('列表项甲ListRT') && html.includes('列表项乙'));
  ok('HTML 含卡块说明', html.includes('图文卡说明CardRT'));
  ok('HTML 公式在场（MathML 渲染）', html.includes('<math') && html.includes('<mfrac'));
  if (process.env.DEBUG) {
    for (const k of ['frac', 'E=mc', 'math', 'mjx', 'katex']) {
      const i = html.indexOf(k);
      console.log('HTMLDBG', k, i, i >= 0 ? html.slice(Math.max(0, i - 160), i + 160).replace(/\n/g, ' ') : '');
    }
  }
  ok('HTML 图片 data: 内嵌且无 blob: 残留', /<img[^>]+src="data:image\//.test(html) && !html.includes('blob:'));
}

// ② PDF 打印面：导出开打印窗 → page.pdf
await openExportPanel(page);
const popupPromise = ctx1.waitForEvent('page', { timeout: 15000 });
await page.click('[data-export-format="pdf"]');
const popup = await popupPromise;
await popup.waitForFunction(
  (title) => document.body && document.body.innerText.includes(title),
  TITLE, { timeout: 20000 });
const popupText = await popup.evaluate(() => document.body.innerText);
ok('打印窗含标题正文列表卡说明',
  popupText.includes(TITLE) && popupText.includes('正文往返BodyRT段落')
    && popupText.includes('列表项甲ListRT') && popupText.includes('图文卡说明CardRT'));
await popup.waitForFunction(
  () => [...document.images].every((i) => i.complete), null, { timeout: 10000 }).catch(() => {});
const pdfBuf = await popup.pdf({ printBackground: true });
ok('PDF 头 %PDF', pdfBuf.subarray(0, 4).toString() === '%PDF', pdfBuf.length);
ok('PDF 尾 %%EOF', pdfBuf.subarray(pdfBuf.length - 32).toString('latin1').includes('%%EOF'));
const pdf = parsePdf(pdfBuf);
if (process.env.DEBUG) { const fs = await import('node:fs'); fs.writeFileSync('/tmp/rt-probe.pdf', pdfBuf); console.log('PDFDBG text=', pdf.text.replace(/\n/g, '|')); }
ok('PDF 可解析页数 ≥1', pdf.pages >= 1, pdf.pages);
// ToUnicode 可能给康熙部首/兼容字形（⽂/⼄），NFKC 归一后断言。
const pdfTextFlat = pdf.text.normalize('NFKC').replace(/\s+/g, '');
ok('PDF 文本可抽取含标题', pdfTextFlat.includes('RoundTr') && pdfTextFlat.includes('往返'),
  pdfTextFlat.slice(0, 80));
ok('PDF 文本含正文与列表卡说明',
  pdfTextFlat.includes('BodyRT') && pdfTextFlat.includes('正文往返')
    && pdfTextFlat.includes('ListRT') && pdfTextFlat.includes('CardRT'));
ok('PDF 图片 XObject 在场', pdf.images >= 1, pdf.images);
await popup.close().catch(() => {});

// ③ 备份导出包
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('.backup-row', { timeout: 8000 });
await page.evaluate(() => { window.__blobs.length = 0; });
await page.click('.backup-row:has-text("导出备份")');
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.primary');
await page.waitForFunction(() => window.__blobs.length > 0, null, { timeout: 20000 });
const zipB64 = await page.evaluate(async () => {
  for (const b of window.__blobs) {
    const buf = new Uint8Array(await b.arrayBuffer());
    if (buf[0] === 0x50 && buf[1] === 0x4b) {
      let s = '';
      for (let i = 0; i < buf.length; i += 8192) s += String.fromCharCode(...buf.subarray(i, i + 8192));
      return btoa(s);
    }
  }
  return null;
});
ok('备份导出包已捕获（zip）', !!zipB64, zipB64 ? Math.floor(zipB64.length * 3 / 4) : 0);
const exportedZip = zipB64 ? Buffer.from(zipB64, 'base64') : null;
if (exportedZip) {
  const entries = unzipEntries(exportedZip);
  const memosJson = entries.get('memos.json')?.toString('utf8') || '';
  ok('导出包 memos.json 含标题正文列表卡公式',
    memosJson.includes(TITLE) && memosJson.includes('BodyRT')
      && memosJson.includes('ListRT') && memosJson.includes('CardRT')
      && memosJson.includes('frac{a}{b}'));
  ok('导出包附件图条目在场',
    [...entries.keys()].some((k) => k.startsWith('attachments/')),
    [...entries.keys()].join(','));
}
await ctx1.close();

// ── 上下文二：全新库导入导出包往返 ──
if (exportedZip) {
  const ctx2 = await browser.newContext({ viewport: { width: 1280, height: 900 }, acceptDownloads: true });
  const page2 = await ctx2.newPage();
  page2.on('pageerror', (e) => errors.push(String(e).slice(0, 160)));
  await importZip(page2, exportedZip, 'roundtrip_exported.zip');
  ok('导出包往返导入', true);
  await page2.goto(base + '?open=rt1', { waitUntil: 'load' });
  await page2.waitForSelector('.editor-body [data-bid]', { timeout: 15000 });
  await page2.waitForFunction(() => {
    const imgs = [...document.querySelectorAll('.editor-body img')];
    return imgs.length > 0 && imgs.every((i) => (i.getAttribute('src') || '').length > 0);
  }, null, { timeout: 10000 }).catch(() => {});
  await page2.waitForTimeout(600);
  const back = await page2.evaluate(() => ({
    body: document.querySelector('.editor-body')?.innerText || '',
    title: document.querySelector('.editor-title-input')?.value
      || document.querySelector('[class*="title"] input')?.value || '',
    imgs: document.querySelectorAll('.editor-body img').length,
    maths: document.querySelectorAll('.editor-body math, .editor-body .math-block').length,
  }));
  ok('往返后标题在场', back.title.includes(TITLE) || back.body.includes(TITLE), back.title);
  ok('往返后正文/章节/尾段不丢',
    back.body.includes('章节标题HeadingRT') && back.body.includes('正文往返BodyRT段落')
      && back.body.includes('尾段TailRT'));
  ok('往返后列表与卡说明不丢',
    back.body.includes('列表项甲ListRT') && back.body.includes('图文卡说明CardRT'));
  ok('往返后公式不丢（MathML 渲染在场，TeX 源已由导出包断言）', back.maths >= 1, back.maths);
  ok('往返后图片在场', back.imgs >= 1, back.imgs);
  await ctx2.close();
}

ok('无 pageerror', errors.length === 0, errors.slice(0, 2).join(' | '));
await browser.close();
console.log(failures === 0 ? 'PROBE EXPORT PDF ROUNDTRIP ALL PASS' : `PROBE EXPORT PDF ROUNDTRIP FAILED (${failures})`);
process.exit(failures === 0 ? 0 : 1);
