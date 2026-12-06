// 探针（普查）：Web 编辑态选图换面轨迹
// （fix_card_edit_image_transitions 普查件）：逐卡型走真实
// 选图回程（长按→卡菜单→编辑→点图区→filechooser 塞图），
// 以 rAF 逐帧记录各面 {包裹高 / img 自然尺寸 / 占位在位 /
// 格网子元素} 轨迹，判读四轴：陈旧（换图不生效）/ 占位空窗
// （闪白面）/ 高度跳变 / 硬切。本探针只取证不设观感断言，
// 终态正确性（图已换到位）为硬断言。
// 用法：node probe_card_edit_swap.mjs [baseURL]
import { chromium } from 'playwright-core';
import { execSync } from 'node:child_process';

const base = process.argv[2] || 'http://localhost:8126/';
const exe = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';

execSync(`python3 - <<'PYEOF'
import json, struct, zlib
def png(w, h, rgb=(0, 0, 0)):
    def chunk(tag, data):
        c = struct.pack('>I', len(data)) + tag + data
        return c + struct.pack('>I', zlib.crc32(tag + data) & 0xffffffff)
    ihdr = struct.pack('>IIBBBBB', w, h, 8, 2, 0, 0, 0)
    row = b'\\x00' + bytes(rgb) * w
    return (b'\\x89PNG\\r\\n\\x1a\\n' + chunk(b'IHDR', ihdr)
            + chunk(b'IDAT', zlib.compress(row * h)) + chunk(b'IEND', b''))
open('/tmp/swap_pick_tall.png', 'wb').write(png(900, 1600, (200, 40, 40)))
open('/tmp/swap_pick_sq.png', 'wb').write(png(800, 800, (140, 40, 200)))
open('/tmp/swap_pick_wide.png', 'wb').write(png(1600, 900, (230, 140, 30)))
doc = [
    {"id": "p-ref", "type": "paragraph", "children": [{"text": "SWAP-REF 参照段落"}]},
    {"id": "sw-itc", "type": "imgTextCard", "attrs": {"fileId": "swA"}, "children": [{"text": "图文卡换图"}]},
    {"id": "sw-gal", "type": "gallery", "attrs": {"items": [{"fileId": "swA"}]}, "children": []},
    {"id": "sw-img", "type": "image", "attrs": {"fileId": "swB"}, "children": []},
    {"id": "sw-itc0", "type": "imgTextCard", "attrs": {}, "children": [{"text": "图文卡加图"}]},
    {"id": "sw-img0", "type": "image", "attrs": {}, "children": []},
    {"id": "p-end", "type": "paragraph", "children": [{"text": "SWAP-END 尾段"}]},
]
atts = {"swA": {"name": "land.png", "type": "image/png"},
        "swB": {"name": "sq.png", "type": "image/png"}}
memo = {"id": "swap-memo", "title": "SWAP 普查", "pinned": False,
        "createdAt": "2026-11-28T10:00:00+08:00", "updatedAt": "2026-11-28T10:00:00+08:00", "doc": doc}
z = __import__('zipfile').ZipFile('/tmp/swap_probe.zip', 'w')
z.writestr('memos.json', json.dumps({"version": 2, "memos": [memo]}, ensure_ascii=False))
z.writestr('manifest.json', json.dumps({"version": 1, "attachments": atts}))
z.writestr('attachments/swA', png(1600, 900, (40, 200, 40)))
z.writestr('attachments/swB', png(1000, 1000, (40, 40, 200)))
z.close()
print('swap_probe.zip ready')
PYEOF`);

let fails = 0;
const ok = (name, cond, extra = '') => { console.log(cond ? '✓' : '✗ FAIL', name, extra); if (!cond) fails++; };
const info = (name, extra = '') => console.log('  ·', name, extra);

const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true, isMobile: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
page.on('pageerror', (e) => console.log('PAGEERROR', String(e).slice(0, 200)));
const cdp = await ctx.newCDPSession(page);
const touch = (type, x, y) => cdp.send('Input.dispatchTouchEvent', {
  type, touchPoints: type === 'touchEnd' || type === 'touchCancel' ? [] : [{ x, y, id: 1 }],
});

// 导入 + 打开
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('h1.page-title', { timeout: 20000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', '/tmp/swap_probe.zip');
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
await page.goto(base + '?open=swap-memo', { waitUntil: 'load' });
await page.waitForSelector('.editor-body [data-wrapbid="sw-itc"]', { timeout: 15000 });
// 就绪门（2026-12-06 普查补全，定因见
// docs/reports/probe_drift_rootfix_20261206.md）：后续首个
// 命中交互（enterEdit 的 CDP touchStart 长按）在本门前只
// 有图片解码 waitForFunction + 固定 600ms，解码快时仍可
// 落在 #mn-splash 覆盖窗内被吞。先等覆盖退场 + 编辑根
// 动画落定（条件轮询、上限 15s），解码等待与 600ms 不动。
await page.waitForFunction(
  () => {
    const r = document.querySelector('#editor-root');
    return !document.getElementById('mn-splash') && (!r || r.getAnimations().length === 0);
  },
  null,
  { timeout: 15000, polling: 100 }
).catch(() => {});
await page.waitForFunction(() => {
  const q = (b, s) => document.querySelector('[data-wrapbid="' + b + '"] ' + s);
  const a = q('sw-itc', 'img'), g = q('sw-gal', 'img'), i = q('sw-img', 'img');
  return a && g && i && a.naturalWidth > 0 && g.naturalWidth > 0 && i.naturalWidth > 0;
}, null, { timeout: 15000 });
await page.waitForTimeout(600);
info('基线三图已解码');

// 轨迹记录器：rAF 逐帧采五面
const startTrace = () => page.evaluate(() => {
  const bids = ['sw-itc', 'sw-gal', 'sw-img', 'sw-itc0', 'sw-img0'];
  window.__trace = [];
  window.__traceStop = false;
  const snap = () => {
    const t = performance.now();
    const row = { t, s: {} };
    for (const b of bids) {
      const w = document.querySelector('[data-wrapbid="' + b + '"]');
      if (!w) { row.s[b] = null; continue; }
      const imgs = [...w.querySelectorAll('img')].map((i) => i.naturalWidth + 'x' + i.naturalHeight + (i.complete ? '' : '!'));
      row.s[b] = {
        h: Math.round(w.getBoundingClientRect().height * 10) / 10,
        imgs,
        ph: w.querySelectorAll('.atomic-placeholder, .itc-placeholder').length,
        kids: b === 'sw-gal' ? [...(w.querySelector('.gallery-grid')?.children || [])].map((c) => c.tagName).join(',') : undefined,
      };
    }
    window.__trace.push(row);
    if (!window.__traceStop) requestAnimationFrame(snap);
  };
  requestAnimationFrame(snap);
});
const stopTrace = async () => {
  await page.evaluate(() => { window.__traceStop = true; });
  await page.waitForTimeout(120);
  return page.evaluate(() => window.__trace);
};

const wrapPt = (bid, fx = 0.3, fy = 0.5) => page.evaluate(([b, fx, fy]) => {
  const w = document.querySelector('[data-wrapbid="' + b + '"]');
  if (!w) return null;
  w.scrollIntoView({ block: 'center' });
  const r = w.getBoundingClientRect();
  return { x: r.x + r.width * fx, y: r.y + r.height * fy, cx: r.x + r.width / 2, cy: r.y + r.height / 2 };
}, [bid, fx, fy]);
const zonePt = (bid, sel, fx = 0.3) => page.evaluate(([b, s, fx]) => {
  const w = document.querySelector('[data-wrapbid="' + b + '"]');
  const el = w ? w.querySelector(s) : null;
  if (!el) return null;
  el.scrollIntoView({ block: 'center' });
  const r = el.getBoundingClientRect();
  return { x: r.x + r.width * fx, y: r.y + r.height / 2 };
}, [bid, sel, fx]);

async function enterEdit(bid) {
  const r = await wrapPt(bid);
  await touch('touchStart', r.cx, r.cy);
  await page.waitForTimeout(750);
  const editPt = await page.evaluate(() => {
    const b = [...document.querySelectorAll('.card-menu-panel .menu-item')].find((x) => !x.classList.contains('danger'));
    if (!b) return null;
    const rc = b.getBoundingClientRect();
    return { x: rc.x + rc.width / 2, y: rc.y + rc.height / 2 };
  });
  await touch('touchEnd');
  await page.waitForTimeout(650);
  if (editPt) await page.touchscreen.tap(editPt.x, editPt.y);
  await page.waitForTimeout(500);
  const cls = await page.evaluate((b) => document.querySelector('[data-wrapbid="' + b + '"]')?.className || '', bid);
  return cls.includes('card-editing');
}
async function exitEdit() {
  const r = await wrapPt('p-ref');
  if (r) await page.touchscreen.tap(r.cx, r.cy);
  await page.waitForTimeout(500);
}
async function pick(bid, zoneSel, files) {
  const fcP = page.waitForEvent('filechooser', { timeout: 8000 });
  const pt = await zonePt(bid, zoneSel);
  if (!pt) return false;
  await page.touchscreen.tap(pt.x, pt.y);
  const fc = await fcP.catch(() => null);
  if (!fc) return false;
  await fc.setFiles(files);
  return true;
}
// 轨迹判读：目标面在换图窗内的关键事件
function analyze(trace, bid, label, expectNat) {
  const rows = trace.map((r) => r.s[bid]).filter(Boolean);
  const first = rows[0], last = rows[rows.length - 1];
  const natSeq = [];
  for (const r of rows) { const v = r.imgs.join('|'); if (natSeq[natSeq.length - 1] !== v) natSeq.push(v); }
  const hSeq = [];
  for (const r of rows) { if (hSeq[hSeq.length - 1] !== r.h) hSeq.push(r.h); }
  const phFrames = rows.filter((r) => r.ph > 0).length;
  const noImgFrames = rows.filter((r) => r.imgs.length === 0).length;
  const blankFrames = rows.filter((r) => r.imgs.some((s) => s.startsWith('0x0'))).length;
  info(label + ' 帧数', String(rows.length));
  info(label + ' 自然尺寸序', natSeq.join(' → '));
  info(label + ' 高度序', hSeq.join(' → '));
  info(label + ' 占位帧/无图帧/未解码帧', phFrames + '/' + noImgFrames + '/' + blankFrames);
  if (expectNat) ok(label + ' 终态图 = ' + expectNat, last.imgs.includes(expectNat), 'last=' + last.imgs.join('|'));
  return { phFrames, noImgFrames, blankFrames, hSeq, natSeq };
}

// A 图文卡换图（横 1600x900 → 竖 900x1600）
ok('A 入编辑态', await enterEdit('sw-itc'));
await startTrace();
ok('A 触发选图', await pick('sw-itc', '.itc-img-wrap', '/tmp/swap_pick_tall.png'));
await page.waitForTimeout(2600);
let tr = await stopTrace();
let an = analyze(tr, 'sw-itc', 'A 图文卡换图', '900x1600');
await exitEdit();

// B 画廊换图（格 0：横 → 方 800x800）
ok('B 入编辑态', await enterEdit('sw-gal'));
await startTrace();
ok('B 触发选图', await pick('sw-gal', '.gallery-grid img', '/tmp/swap_pick_sq.png'));
await page.waitForTimeout(2600);
tr = await stopTrace();
an = analyze(tr, 'sw-gal', 'B 画廊换图', '800x800');
{
  const rows = tr.map((r) => r.s['sw-gal']).filter(Boolean);
  const kidSeq = [];
  for (const r of rows) { if (kidSeq[kidSeq.length - 1] !== r.kids) kidSeq.push(r.kids); }
  info('B 格网子元素序', kidSeq.join(' → '));
}
await exitEdit();

// C 图文卡加图（空卡 → 横 1600x900）
ok('C 入编辑态', await enterEdit('sw-itc0'));
await startTrace();
ok('C 触发选图', await pick('sw-itc0', '.itc-placeholder', '/tmp/swap_pick_wide.png'));
await page.waitForTimeout(2600);
tr = await stopTrace();
an = analyze(tr, 'sw-itc0', 'C 图文卡加图', '1600x900');
await exitEdit();

// D 图块换图（方 1000x1000 → 竖 900x1600）
ok('D 入编辑态', await enterEdit('sw-img'));
await startTrace();
ok('D 触发选图', await pick('sw-img', 'img', '/tmp/swap_pick_tall.png'));
await page.waitForTimeout(2600);
tr = await stopTrace();
an = analyze(tr, 'sw-img', 'D 图块换图', '900x1600');
await exitEdit();

// E 画廊加图（操作条多选 2 张）
ok('E 入编辑态', await enterEdit('sw-gal'));
await startTrace();
ok('E 触发选图', await pick('sw-gal', '.gallery-add-bar', ['/tmp/swap_pick_wide.png', '/tmp/swap_pick_sq.png']));
await page.waitForTimeout(3200);
tr = await stopTrace();
{
  const rows = tr.map((r) => r.s['sw-gal']).filter(Boolean);
  const last = rows[rows.length - 1];
  const kidSeq = [];
  for (const r of rows) { if (kidSeq[kidSeq.length - 1] !== r.kids) kidSeq.push(r.kids); }
  info('E 格网子元素序', kidSeq.join(' → '));
  info('E 逐帧图数', rows.map((r) => r.imgs.length).filter((v, i, a) => a[i - 1] !== v).join(' → '));
  ok('E 终态 3 图', last.imgs.length === 3, 'last=' + last.imgs.join('|'));
}
await exitEdit();

await browser.close();
console.log(fails === 0 ? 'PROBE DONE (终态断言全过)' : 'PROBE DONE (' + fails + ' 终态断言红)');
