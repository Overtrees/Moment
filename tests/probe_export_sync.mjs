// 导出跟随当前页面探针（audit_export_web_sync_20261203）：
// 大字号档（19px）+ 英文 + 独立双栏 + video 文件块夹具下，
// HTML 导出须：lang=en-US、<html> 钉 font-size:19px、双栏
// 结构保留（两物理栏 + export-cols 类、左右栏内容不串）、
// video src 为 data: 内嵌且全文无 blob: 残留；MD 导出图文
// 说明前缀走英文（Caption:）；深色上下文导出
// data-export-theme=dark。
import { chromium } from 'playwright-core';

const base = process.argv[2] || 'http://localhost:8096/';
const exe = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';

let failures = 0;
const ok = (name, cond, val) => {
  if (!cond) failures++;
  console.log((cond ? '✓ ' : '✗ ') + name + (val !== undefined ? ' = ' + val : ''));
};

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
    central.push(Buffer.from(ch.buffer), Buffer.from(name));
    offset += 30 + name.length + size;
  }
  const cdSize = central.reduce((a, c) => a + c.length, 0);
  const end = new DataView(new ArrayBuffer(22));
  end.setUint32(0, 0x06054b50, true); end.setUint16(8, files.length, true); end.setUint16(10, files.length, true);
  end.setUint32(12, cdSize, true); end.setUint32(16, offset, true);
  return Buffer.concat([...chunks, ...central, Buffer.from(end.buffer)]);
}

const now = new Date();
const ts = now.toISOString();
const PNG1_B64 = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';
const png1 = Buffer.from(PNG1_B64, 'base64');
const mp4 = Buffer.concat([Buffer.from([0, 0, 0, 24]), Buffer.from('ftypisom'), Buffer.from([0, 0, 0, 0]), Buffer.from('isomiso2'), Buffer.alloc(64, 7)]);
const doc = [
  { id: 'a1', type: 'paragraph', children: [{ text: '左栏甲段落' }] },
  { id: 'v1', type: 'video', attrs: { fileId: 'vid1' }, children: [] },
  { id: 'c1', type: 'imgTextCard', attrs: { fileId: 'img1' }, children: [{ text: '图文说明文字' }] },
  { id: 'a2', type: 'paragraph', children: [{ text: '右栏乙段落' }] },
];
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: ts, memos: [
    { id: 'xsync1', title: 'Sync Probe', pinned: false, createdAt: ts, updatedAt: ts, doc,
      layout: { version: 1, mode: 'independent', left: ['a1', 'v1', 'c1'], right: ['a2'] } },
  ], avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: { vid1: { name: 'clip.mp4', type: 'video/mp4' }, img1: { name: '图一.png', type: 'image/png' } } }) },
  { name: 'attachments/vid1', data: mp4 },
  { name: 'attachments/img1', data: png1 },
]);

const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });

async function runCase(colorScheme, label) {
  const ctx = await browser.newContext({ viewport: { width: 1280, height: 900 }, acceptDownloads: true, colorScheme });
  const page = await ctx.newPage();
  page.on('pageerror', (e) => console.log('pageerror:', String(e).slice(0, 200)));
  await page.addInitScript(() => {
    window.__blobs = [];
    const oc = URL.createObjectURL.bind(URL);
    URL.createObjectURL = (b) => { try { window.__blobs.push(b); } catch (e) {} return oc(b); };
  });
  // 1) 默认语（中文 UI）导入夹具
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 20000 });
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 8000 });
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
  await page.setInputFiles('#file-import', { name: 'export_sync.zip', mimeType: 'application/zip', buffer: fixtureZip });
  await page.waitForSelector('.backup-modal', { timeout: 8000 });
  await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
  await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
  // 2) 切大字号 + 英文，打开双栏篇
  await page.evaluate(() => {
    localStorage.setItem('sj_fontsize', 'large');
    localStorage.setItem('moment_lang', 'en-US');
  });
  await page.goto(base + '?open=xsync1', { waitUntil: 'load' });
  await page.waitForSelector('.editor-body [data-bid]', { timeout: 15000 });
  await page.waitForFunction(() => {
    const v = document.querySelector('.editor-body video');
    return v && (v.getAttribute('src') || '').length > 0;
  }, null, { timeout: 10000 }).catch(() => {});
  await page.waitForTimeout(600);
  const env = await page.evaluate(() => ({
    rootFs: getComputedStyle(document.documentElement).fontSize,
    cols: document.querySelectorAll('.editor-body > .editor-column').length,
    videoSrc: (document.querySelector('.editor-body video') || {}).getAttribute ? document.querySelector('.editor-body video').getAttribute('src') : null,
  }));
  ok(`${label} 前提：根字号 19px`, env.rootFs === '19px', env.rootFs);
  ok(`${label} 前提：编辑页双栏两物理栏`, env.cols === 2, env.cols);
  ok(`${label} 前提：video 已载入（blob 源）`, !!env.videoSrc && env.videoSrc.startsWith('blob:'), String(env.videoSrc).slice(0, 30));
  // 3) 导出 HTML
  await page.evaluate(() => { window.__blobs.length = 0; });
  await page.click('.editor-fab.right');
  await page.waitForSelector('.editor-menu-panel', { timeout: 8000 });
  await page.locator('.editor-menu-panel .menu-item', { hasText: 'Export' }).first().click();
  await page.waitForSelector('.editor-export-panel', { timeout: 8000 });
  await page.waitForTimeout(400);
  await page.click('[data-export-format="html"]');
  await page.waitForTimeout(1500);
  const html = await page.evaluate(async () => {
    const b = window.__blobs.find((x) => x.type && x.type.includes('text/html'));
    return b ? await b.text() : null;
  });
  ok(`${label} HTML 导出物已捕获`, !!html, html ? html.length : 0);
  if (html && process.env.DEBUG) {
    const tagEnd = html.indexOf('>', html.indexOf('<html'));
    console.log('HTMLTAG', html.slice(html.indexOf('<html'), tagEnd).slice(0, 500));
    console.log('chrome-snapshot:', html.includes('editor-title-dock'), 'fallback-header:', html.includes('moment-export-dock'), 'data-bid:', html.includes('data-bid='));
    const bi = html.indexOf('blob:');
    console.log('blob ctx:', bi >= 0 ? html.slice(Math.max(0, bi - 120), bi + 60) : 'none');
    const bo = html.indexOf('<div class="editor-body');
    console.log('BODY OPEN:', html.slice(bo, bo + 220));
    const vi = html.indexOf('<video');
    console.log('VIDEO TAG:', vi >= 0 ? html.slice(vi, vi + 160) : 'none');
    const ls = await page.evaluate(() => ({ lang: localStorage.getItem('moment_lang'), pack: !!localStorage.getItem('moment_pack_en-US') }));
    console.log('LS:', JSON.stringify(ls));
  }
  if (html) {
    const htmlTag = html.slice(html.indexOf('<html'), html.indexOf('>', html.indexOf('<html')));
    ok(`${label} lang 跟随 en-US`, htmlTag.includes('lang="en-US"'), htmlTag.slice(0, 60));
    ok(`${label} 根字号钉 19px`, htmlTag.includes('font-size:19px'));
    ok(`${label} 主题跟随 ${colorScheme}`, html.includes(`data-export-theme="${colorScheme === 'dark' ? 'dark' : 'light'}"`));
    ok(`${label} 双栏类 export-cols-independent`, html.includes('export-cols export-cols-independent'));
    // 栏标记须在正文 wrapper 段内找：全文首现是被捕获的
    // 应用 CSS 里的同名选择器，会假红（量法教训）。
    const w = html.indexOf('<div class="editor-body export-cols');
    const li = w >= 0 ? html.indexOf('data-editor-column="left"', w) : -1;
    const ri = w >= 0 ? html.indexOf('data-editor-column="right"', w) : -1;
    ok(`${label} 两物理栏都在`, li >= 0 && ri > li);
    const zj = w >= 0 ? html.indexOf('左栏甲段落', w) : -1;
    const yy = w >= 0 ? html.indexOf('右栏乙段落', w) : -1;
    ok(`${label} 左栏内容在左栏、右栏内容在右栏`, zj > li && zj < ri && yy > ri, `L${li} Z${zj} R${ri} Y${yy}`);
    ok(`${label} video 为 data: 内嵌`, /<video[^>]+src="data:video\//.test(html));
    ok(`${label} 全文无 blob: 残留`, !html.includes('blob:'));
  }
  // 4) 导出 MD（英文说明前缀）
  await page.evaluate(() => { window.__blobs.length = 0; });
  await page.click('.editor-fab.right');
  await page.waitForSelector('.editor-menu-panel', { timeout: 8000 });
  await page.locator('.editor-menu-panel .menu-item', { hasText: 'Export' }).first().click();
  await page.waitForSelector('.editor-export-panel', { timeout: 8000 });
  await page.waitForTimeout(400);
  await page.click('[data-export-format="markdown"]');
  await page.waitForTimeout(1500);
  const md = await page.evaluate(async () => {
    const b = window.__blobs.find((x) => x.type && x.type.includes('text/markdown'));
    return b ? await b.text() : null;
  });
  ok(`${label} MD 导出物已捕获`, !!md, md ? md.length : 0);
  if (md) {
    ok(`${label} MD 图文说明前缀英文 Caption:`, md.includes('Caption: 图文说明文字'), md.split('\n').find((l) => l.includes('图文说明')) || '');
    ok(`${label} MD video 为 📎 名`, md.includes('📎 clip.mp4'));
    ok(`${label} MD 无中文说明前缀残留`, !md.includes('说明：'));
  }
  await ctx.close();
}

await runCase('light', '浅色');
await runCase('dark', '深色');
await browser.close();
console.log(failures === 0 ? 'PROBE EXPORT SYNC ALL PASS' : `PROBE EXPORT SYNC FAILED (${failures})`);
process.exit(failures === 0 ? 0 : 1);
