// 行内几何基线探针（P0 交付物，见
// docs/reports/plan_md_inline_parity_20261207.md §六）。
//
// 用途：把「同一行多 MD 语法」的真实盒模型量成与 core 契约同构的
// JSON，供 scripts/verify_parity.py 与 core::md::metrics 对账。
// 这是唯一能把「两端是否等价」变成可机械判定的入口之一（另一半
// 是 iOS 侧 TextKit 断言，见方案 §七 L2）。
//
// 前置：`rust/apps/web/build.sh` 出 dist 并起静态服务，例如
//   python3 -m http.server 8096 -d rust/apps/web/dist
// 跑：
//   node tests/probe_inline_geometry.mjs http://localhost:8096/
//   node tests/probe_inline_geometry.mjs http://localhost:8096/ --json > /tmp/geo.json
//
// 输出字段（每 kind 一条）：
//   kind / boxH / boxW / padX / padY / radius / fontSize / centerDelta
//   centerDelta = 该行内盒垂直中心 − 同段普通文字垂直中心（px）
//   合格线：|centerDelta| ≤ 1.0，padX 全员相等，radius 全员相等。

import { chromium } from 'playwright-core';
import { writeFileSync } from 'node:fs';

const base = process.argv[2] || 'http://localhost:8096/';
const asJson = process.argv.includes('--json');
const CHROME = process.env.CHROME || (process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell');

// ---- 最小 zip 写入器（夹具导入用；与 probe_md_bistate 同法） ----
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

const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const memo = (id, title, doc) => ({ id, title, pinned: false, createdAt: TS, updatedAt: TS, doc });

const FIXTURE = {
  id: 'inline-geo',
  title: '行内几何',
  doc: [
    para('geo-mix', '前**粗体**中==高亮==后$x^2$尾`code`末'), // 五类混排
    para('geo-adj', '**粗**==亮==`码`'),                        // 紧邻异类
    para('geo-h2h', '==丙====丁=='),                            // 相邻同类（粘连面）
    para('geo-wrap', '一段足够长的文字用来触发折行并观察==跨行折行的高亮块==在第二行的底色范围与内边距'), 
    para('geo-sup', '上下标 x^2^ 与 H~2~O'),
  ],
};
const zip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: [memo(FIXTURE.id, FIXTURE.title, FIXTURE.doc)], avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

const browser = await chromium.launch({ executablePath: CHROME, args: ['--no-sandbox'] });
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true, deviceScaleFactor: 2 });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
page.on('pageerror', (e) => console.error('PAGEERROR', String(e).slice(0, 140)));

await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', { name: 'geo.zip', mimeType: 'application/zip', buffer: zip });
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.secondary');
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 15000 });
await page.goto(base + '?open=' + FIXTURE.id, { waitUntil: 'load' });
await page.waitForSelector('.editor-body .md-hit', { timeout: 15000 });
await page.waitForTimeout(900);

const raw = await page.evaluate(() => {
  const hits = [...document.querySelectorAll('.md-hit')];
  const hitOf = (bid) => hits.find((h) => (h.getAttribute('data-bids') || '').split(',').map((x) => x.trim()).includes(bid)) || null;
  const inlineSel = 'strong,em,code,mark,.moment-highlight,.math-inline,math,a,del,s';
  const out = {};
  for (const bid of ['geo-mix', 'geo-adj', 'geo-h2h', 'geo-wrap', 'geo-sup']) {
    const h = hitOf(bid);
    if (!h) { out[bid] = null; continue; }
    // 普通文字的垂直中心（取首个非 inline 的文字 rect）
    let textCenter = null;
    const tw = document.createTreeWalker(h, NodeFilter.SHOW_TEXT);
    let n;
    while ((n = tw.nextNode())) {
      if (!n.textContent.trim()) continue;
      if (n.parentElement.closest(inlineSel)) continue;
      const r = document.createRange(); r.selectNodeContents(n);
      const b = r.getBoundingClientRect();
      if (b.height > 0) { textCenter = (b.top + b.bottom) / 2; break; }
    }
    const items = [...h.querySelectorAll(inlineSel)].map((e) => {
      const r = e.getBoundingClientRect();
      const s = getComputedStyle(e);
      const px = (v) => parseFloat(v) || 0;
      return {
        tag: e.tagName + (e.className ? '.' + String(e.className).split(' ')[0] : ''),
        text: (e.textContent || '').slice(0, 10),
        boxTop: +r.top.toFixed(2), boxBottom: +r.bottom.toFixed(2),
        boxH: +r.height.toFixed(2), boxW: +r.width.toFixed(2),
        padX: +(((px(s.paddingLeft) + px(s.paddingRight)) / 2)).toFixed(2),
        padY: +(((px(s.paddingTop) + px(s.paddingBottom)) / 2)).toFixed(2),
        radius: +px(s.borderTopLeftRadius).toFixed(2),
        fontSize: +px(s.fontSize).toFixed(2),
        padXl: +px(s.paddingLeft).toFixed(2), padXr: +px(s.paddingRight).toFixed(2),
        verticalAlign: s.verticalAlign,
      };
    });
    // 相邻盒的水平间隙
    const gaps = [];
    for (let i = 0; i + 1 < items.length; i++) {
      gaps.push({ a: items[i].tag, b: items[i + 1].tag, gap: +(items[i + 1].boxTop !== null ? 0 : 0) });
    }
    const boxes = [...h.querySelectorAll(inlineSel)].map((e) => e.getBoundingClientRect());
    const realGaps = [];
    for (let i = 0; i + 1 < boxes.length; i++) realGaps.push(+(boxes[i + 1].left - boxes[i].right).toFixed(2));
    out[bid] = { textCenter: textCenter === null ? null : +textCenter.toFixed(2), items, gaps: realGaps };
  }
  return out;
});

// 归一化：每 kind 一条，centerDelta 以同段普通文字为基准
const kinds = {};
for (const [bid, seg] of Object.entries(raw)) {
  if (!seg) continue;
  for (const it of seg.items) {
    const key = it.tag.split('.')[0] === 'SPAN' ? it.tag : it.tag;
    const center = (it.boxTop + it.boxBottom) / 2;
    const rec = {
      kind: key,
      sample: bid,
      boxH: it.boxH, boxW: it.boxW,
      padX: it.padX, padXl: it.padXl, padXr: it.padXr, padY: it.padY,
      radius: it.radius, fontSize: it.fontSize,
      centerDelta: seg.textCenter === null ? null : +(center - seg.textCenter).toFixed(2),
    };
    const prev = kinds[key];
    if (!prev) kinds[key] = rec;
    else if (prev.centerDelta === null && rec.centerDelta !== null) kinds[key] = rec;
  }
}

// 契约期望（与方案 §5.1 同值；core::md::metrics 落地后改读 FFI）
const CONTRACT = { boxH: 22.4, padX: 4.48, radius: 4, centerDelta: 0 };
const TOL = 1.0;
// 只有「带底色的行内盒」适用 padX/radius/boxH 契约；
// 粗体/斜体/链接只是字形属性，公式走 attachment，各按各自规则。
const DECORATED = /moment-highlight|^CODE$|^DEL$|^S$/;
const MATH = /math/i;
const fails = [];
for (const [kind, r] of Object.entries(kinds)) {
  if (r.centerDelta !== null && Math.abs(r.centerDelta) > TOL) {
    fails.push(`${kind}: centerDelta=${r.centerDelta} (|Δ|>${TOL})`);
  }
  if (!DECORATED.test(kind)) continue;
  if (Math.abs(r.radius - CONTRACT.radius) > 0.5) fails.push(`${kind}: radius=${r.radius} (期望 ${CONTRACT.radius})`);
  if (Math.abs(r.padX - CONTRACT.padX) > 0.5) fails.push(`${kind}: padX=${r.padX} (期望 ${CONTRACT.padX})`);
  if (Math.abs(r.boxH - CONTRACT.boxH) > TOL) fails.push(`${kind}: boxH=${r.boxH} (期望 ${CONTRACT.boxH})`);
}
// 相邻同类粘连
const h2h = raw['geo-h2h'];
if (h2h && h2h.gaps.some((g) => Math.abs(g) < 1.0)) fails.push(`相邻同类粘连: gaps=${JSON.stringify(h2h.gaps)} (期望 ≥1.9)`);

if (asJson) {
  writeFileSync('/tmp/inline_geometry.json', JSON.stringify({ kinds, raw, fails }, null, 1));
  console.log('WROTE /tmp/inline_geometry.json');
} else {
  console.log('kind                      boxH   padX(L/R)     radius  fs     Δcenter');
  for (const r of Object.values(kinds)) {
    console.log(
      `${r.kind.padEnd(24)} ${String(r.boxH).padStart(6)} ${String(r.padXl + '/' + r.padXr).padStart(10)} ${String(r.radius).padStart(8)} ${String(r.fontSize).padStart(6)} ${String(r.centerDelta).padStart(8)}`
    );
  }
  if (fails.length) { console.log('\nFAIL:'); for (const f of fails) console.log('  ✗ ' + f); }
  else console.log('\nALL PASS (vs 方案 §5.1 契约)');
}

await browser.close();
process.exit(fails.length === 0 ? 0 : 1);
