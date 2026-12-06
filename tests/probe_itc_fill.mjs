// 专用探针：Web 图文卡（imgTextCard）满宽量测
// （fix/web-imgtext-fill，用户 2026-11-28 指示 Web 同查）。
// 量法：夹具一篇含竖/横/方三张图文卡 + 图文行对照 +
// 首尾参照段落，导入后在三种形态下逐卡量：
//   A 窄屏 393x852（单栏）
//   B 宽屏 1280x900 流式双栏（is-flow-columns）
//   C 宽屏 1280x900 独立双栏（is-independent-scroll，
//     localStorage sj_editor_independent_scroll=1）
// 每卡账：栏宽参照（.blk-wrap 宽）/ 卡宽 / 图区宽 /
// img 宽高 / 自然尺寸 / 期望高 min(图区宽*高宽比,468) /
// 右侧空带（wrap 右缘 - 卡右缘、图区右缘 - img 右缘）。
// 用法：node probe_itc_fill.mjs [baseURL]
//   默认 http://localhost:8126/
import { chromium } from 'playwright-core';
import { execSync } from 'node:child_process';
import fs from 'node:fs';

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
doc = [
    {"id": "p-ref", "type": "paragraph", "children": [{"text": "ITC-REF 参照段落：栏宽以块包裹盒为准，本段与卡片同栏。"}]},
    {"id": "c-port", "type": "imgTextCard", "attrs": {"fileId": "itcP"}, "children": [{"text": "竖图图文卡"}]},
    {"id": "c-land", "type": "imgTextCard", "attrs": {"fileId": "itcL"}, "children": [{"text": "横图图文卡"}]},
    {"id": "c-sq", "type": "imgTextCard", "attrs": {"fileId": "itcS"}, "children": [{"text": "方图图文卡"}]},
    {"id": "r-land", "type": "imageTextRow", "attrs": {"fileId": "itrL"}, "children": [{"text": "图文行对照"}]},
    {"id": "c-small", "type": "imgTextCard", "attrs": {"fileId": "itcSmall"}, "children": [{"text": "小图图文卡"}]},
    {"id": "c-svg", "type": "imgTextCard", "attrs": {"fileId": "itcSvg"}, "children": [{"text": "SVG图文卡"}]},
    {"id": "p-end", "type": "paragraph", "children": [{"text": "ITC-END 尾段"}]},
]
atts = {
    "itcP": {"name": "port.png", "type": "image/png"},
    "itcL": {"name": "land.png", "type": "image/png"},
    "itcS": {"name": "sq.png", "type": "image/png"},
    "itrL": {"name": "row.png", "type": "image/png"},
    "itcSmall": {"name": "small.png", "type": "image/png"},
    "itcSvg": {"name": "vec.svg", "type": "image/svg+xml"},
}
memo = {"id": "itc-fill", "title": "ITC-FILL 量测", "pinned": False,
        "createdAt": "2026-11-28T10:00:00+08:00", "updatedAt": "2026-11-28T10:00:00+08:00", "doc": doc}
z = __import__('zipfile').ZipFile('/tmp/itc_probe.zip', 'w')
z.writestr('memos.json', json.dumps({"version": 2, "memos": [memo]}, ensure_ascii=False))
z.writestr('manifest.json', json.dumps({"version": 1, "attachments": atts}))
z.writestr('attachments/itcP', png(900, 1600, (200, 40, 40)))
z.writestr('attachments/itcL', png(1600, 900, (40, 200, 40)))
z.writestr('attachments/itcS', png(1000, 1000, (40, 40, 200)))
z.writestr('attachments/itrL', png(1600, 900, (200, 200, 40)))
z.writestr('attachments/itcSmall', png(200, 150, (200, 120, 40)))
z.writestr('attachments/itcSvg', b'<svg xmlns="http://www.w3.org/2000/svg" width="800" height="600"><rect width="800" height="600" fill="#8844cc"/></svg>')
z.close()
print('itc_probe.zip ready')
PYEOF`);

let pass = 0, fail = 0;
function ok(name, cond, extra = '') {
  if (cond) { pass++; console.log('  ok', name); }
  else { fail++; console.log('  FAIL', name, extra); }
}

const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });

async function importFixture(page) {
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('h1.page-title', { timeout: 15000 });
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 8000 });
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
  await page.setInputFiles('#file-import', '/tmp/itc_probe.zip');
  await page.waitForSelector('.backup-modal', { timeout: 8000 });
  await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
  await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { polling: 200, timeout: 15000 });
  await page.click('.editor-fab.left');
  await page.waitForSelector('.seg-row', { timeout: 8000 });
  await page.click('.editor-fab.left');
  await page.waitForSelector('.glass-search-trigger', { state: 'attached', timeout: 10000 });
}

async function openMemo(page) {
  await page.evaluate(() => {
    const el = [...document.querySelectorAll('.img-card-title-text, .list-item .item-title-text')]
      .find((e) => e.textContent.includes('ITC-FILL'));
    if (el) el.click();
  });
  await page.waitForSelector('.detail', { timeout: 8000 });
  // 位图卡（前 4 张）解码即算就绪；SVG 卡单独记账（其解码
  // 依赖 Blob MIME，属本线深挖候选，不阻塞其余量测）。
  await page.waitForFunction(() =>
    [...document.querySelectorAll('.itc-img-wrap img')].slice(0, 4).every((i) => i.naturalWidth > 0),
    null, { polling: 200, timeout: 15000 });
  await page.waitForTimeout(500);
}

const measure = (page) => page.evaluate(() => {
  const R = (el) => el ? el.getBoundingClientRect() : null;
  const cards = [...document.querySelectorAll('.img-text-card')].map((card) => {
    const wrap = card.closest('.blk-wrap');
    const iw = card.querySelector('.itc-img-wrap');
    const img = iw ? iw.querySelector('img') : null;
    const cr = R(card), wr = R(wrap), ir = R(iw), gr = R(img);
    const nat = img ? [img.naturalWidth, img.naturalHeight] : [0, 0];
    return {
      wrapW: wr ? +wr.width.toFixed(1) : null,
      cardW: cr ? +cr.width.toFixed(1) : null,
      cardGapR: (wr && cr) ? +(wr.right - cr.right).toFixed(1) : null,
      cardGapL: (wr && cr) ? +(cr.left - wr.left).toFixed(1) : null,
      itcWrapW: ir ? +ir.width.toFixed(1) : null,
      imgW: gr ? +gr.width.toFixed(1) : null,
      imgH: gr ? +gr.height.toFixed(1) : null,
      imgGapR: (ir && gr) ? +(ir.right - gr.right).toFixed(1) : null,
      nat: nat.join('x'),
      expectH: (ir && nat[0]) ? +Math.min(ir.width * nat[1] / nat[0], 468).toFixed(1) : null,
      imgStyle: img ? (img.getAttribute('style') || '') : null,
      cardCS: getComputedStyle(card).width,
    };
  });
  const row = document.querySelector('.img-text-row');
  const rowWrap = row ? row.closest('.blk-wrap') : null;
  const rr = R(row), rwr = R(rowWrap);
  const ref = document.querySelector('.blk-wrap[data-wtype="paragraph"]');
  const body = document.querySelector('.editor-body');
  return {
    bodyClass: body ? body.className : null,
    bodyW: body ? +body.getBoundingClientRect().width.toFixed(1) : null,
    refWrapW: ref ? +ref.getBoundingClientRect().width.toFixed(1) : null,
    cards,
    row: row ? {
      wrapW: rwr ? +rwr.width.toFixed(1) : null,
      rowW: rr ? +rr.width.toFixed(1) : null,
      gapR: (rwr && rr) ? +(rwr.right - rr.right).toFixed(1) : null,
    } : null,
  };
});

function checkAll(tag, m) {
  console.log(`[${tag}] body=${m.bodyClass} bodyW=${m.bodyW} refWrapW=${m.refWrapW}`);
  const names = ['竖图卡', '横图卡', '方图卡', '小图卡', 'SVG卡'];
  m.cards.forEach((c, i) => {
    console.log(`  ${names[i]}: wrap=${c.wrapW} card=${c.cardW} gapL=${c.cardGapL} gapR=${c.cardGapR} itcWrap=${c.itcWrapW} img=${c.imgW}x${c.imgH} nat=${c.nat} expectH=${c.expectH} style=${c.imgStyle}`);
    ok(`${tag} ${names[i]} 卡满栏（|卡宽-栏宽|<=1）`, c.wrapW !== null && Math.abs(c.cardW - c.wrapW) <= 1, `card=${c.cardW} wrap=${c.wrapW}`);
    ok(`${tag} ${names[i]} img 满图区宽（<=1）`, c.itcWrapW !== null && Math.abs(c.imgW - c.itcWrapW) <= 1, `img=${c.imgW} itcWrap=${c.itcWrapW}`);
    ok(`${tag} ${names[i]} img 高=派生值（±1.5）`, c.expectH !== null && Math.abs(c.imgH - c.expectH) <= 1.5, `imgH=${c.imgH} expect=${c.expectH}`);
    if (i === 4) ok(`${tag} SVG卡 已解码（nat 非 0）`, c.nat !== '0x0', `nat=${c.nat}`);
  });
  if (m.row) {
    console.log(`  图文行: wrap=${m.row.wrapW} row=${m.row.rowW} gapR=${m.row.gapR}`);
    ok(`${tag} 图文行满栏（对照）`, Math.abs(m.row.rowW - m.row.wrapW) <= 1, `row=${m.row.rowW} wrap=${m.row.wrapW}`);
  }
}

// A 窄屏单栏（含冷启首帧采样：卡出现即量、解码后复量）
{
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true, colorScheme: 'light' });
  const page = await ctx.newPage();
  page.on('pageerror', (e) => console.log('PAGEERROR', String(e).slice(0, 160)));
  await importFixture(page);
  // 首帧采样：点开备忘、卡元素一出现就量（图未解码态）
  await page.evaluate(() => {
    const el = [...document.querySelectorAll('.img-card-title-text, .list-item .item-title-text')]
      .find((e) => e.textContent.includes('ITC-FILL'));
    if (el) el.click();
  });
  await page.waitForSelector('.img-text-card', { timeout: 8000 });
  const early = await measure(page);
  console.log('[A-首帧] 冷启未解码态采样:');
  early.cards.forEach((c, i) => {
    console.log(`  card${i}: wrap=${c.wrapW} card=${c.cardW} gapR=${c.cardGapR} itcWrap=${c.itcWrapW} img=${c.imgW}x${c.imgH} nat=${c.nat}`);
    ok(`A-首帧 card${i} 卡满栏`, c.wrapW !== null && Math.abs(c.cardW - c.wrapW) <= 1, `card=${c.cardW} wrap=${c.wrapW}`);
  });
  await page.waitForFunction(() =>
    [...document.querySelectorAll('.itc-img-wrap img')].slice(0, 4).every((i) => i.naturalWidth > 0),
    null, { polling: 200, timeout: 15000 });
  await page.waitForTimeout(500);
  const m = await measure(page);
  checkAll('A-窄屏', m);
  await page.screenshot({ path: '/tmp/itc_a_narrow.png', fullPage: true });
  await ctx.close();
}

// D 横屏低高（852x393：宽而矮，单栏宽形态）
{
  const ctx = await browser.newContext({ viewport: { width: 852, height: 393 }, hasTouch: true, colorScheme: 'light' });
  const page = await ctx.newPage();
  page.on('pageerror', (e) => console.log('PAGEERROR', String(e).slice(0, 160)));
  await importFixture(page);
  await openMemo(page);
  const m = await measure(page);
  checkAll('D-横屏', m);
  await page.screenshot({ path: '/tmp/itc_d_land.png', fullPage: true });
  await ctx.close();
}

// B/C 宽屏双栏（同一 profile：先流式、后置 LS 旗标重开为独立）
{
  const ctx = await browser.newContext({ viewport: { width: 1280, height: 900 }, colorScheme: 'light' });
  const page = await ctx.newPage();
  page.on('pageerror', (e) => console.log('PAGEERROR', String(e).slice(0, 160)));
  await importFixture(page);
  await openMemo(page);
  const mb = await measure(page);
  checkAll('B-宽屏流式', mb);
  await page.screenshot({ path: '/tmp/itc_b_flow.png', fullPage: true });
  // 回列表 → 置独立旗标 → 重开（twopane 信号在编辑器挂载时读 LS）
  await page.click('.editor-fab.left');
  await page.waitForSelector('.glass-search-trigger', { state: 'attached', timeout: 10000 });
  await page.evaluate(() => localStorage.setItem('sj_editor_independent_scroll', '1'));
  await openMemo(page);
  const mc = await measure(page);
  checkAll('C-宽屏独立', mc);
  await page.screenshot({ path: '/tmp/itc_c_indep.png', fullPage: true });
  await ctx.close();
}

console.log(`\nITC-FILL: pass=${pass} fail=${fail}`);
if (fail === 0 && pass > 0) console.log('ALL PASS');
await browser.close();
process.exit(fail ? 1 : 0);
