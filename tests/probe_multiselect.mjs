// 波次2 W3 探针合并（2026-12-07 退役审计 §1.3）：ms_check_left + selected_highlight 并入 multiselect 系。
// 各段原文整段包为 async 函数顺序执行，断言零删、判据不变；
// 段退出码聚合，任一段红则整支红。分级登记 tests/l1_manifest.json。
import { chromium } from 'playwright-core';
import { makeChecker } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
import { execSync } from 'node:child_process';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

async function seg_multiselect() {
// 专用探针：列表页多选（P-02，impl_list_multiselect_20261203）。
// 定案：长按一篇进入多选（该篇即勾选）→ 底部操作栏（导出/
// 删除）→ 导出选格式后多篇再选打包（ZIP 每篇一文件 / 合并
// 一份）；删除走软删单点 + 整组撤销窗。关单条件：
//     项 == 两篇标题（库序）+ .md；
// 用法：node probe_multiselect.mjs [base]
const base = process.argv[2] || 'http://localhost:8096/';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const chk = makeChecker();
const L = chk.L;
const ok = chk.ok;
const page = await browser.newPage({ viewport: { width: 390, height: 844 } });

// 备忘行 = 带滑动动作的 wrapper（列表首行「新建笔记」虚拟卡
// 同为 .swipe-wrapper 但无 .swipe-actions、非备忘，须排除）。
const rows = () => page.locator('.swipe-wrapper:has(.swipe-actions)');
const rowTitle = async (i) => {
  const t = await rows().nth(i).locator('.img-card, .list-item').first().innerText();
  return t.split('\n').map(s => s.trim()).filter(Boolean)[0] || '';
};
async function longPress(i) {
  const box = await rows().nth(i).boundingBox();
  await page.mouse.move(box.x + box.width / 2, box.y + box.height / 2);
  await page.mouse.down();
  await page.waitForTimeout(650);
  await page.mouse.up();
  await page.waitForTimeout(150);
}
async function enterTwo() {
  await longPress(0);
  await rows().nth(1).locator('.img-card, .list-item').first().click();
  await page.waitForTimeout(120);
}

await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.swipe-wrapper:has(.swipe-actions)', { timeout: 20000 });
// 生产构建含 Rust 开屏页（#mn-splash 全屏固定层、约
// 1.5s 驻留）：开屏退场前行已渲染但按压命中的是开屏
// 层、不到行仲裁——等开屏节点脱离后再按（合入生产
// 后首跑实证；分支 dist 无开屏页时此等待即刻通过）。
await page.waitForSelector('#mn-splash', { state: 'detached', timeout: 20000 }).catch(() => {});
await page.waitForTimeout(600);
const total0 = await rows().count();
ok('种子列表在场（≥3 行）', total0 >= 3, `rows=${total0}`);
const titleA = await rowTitle(0);
const titleB = await rowTitle(1);
L('  前两行标题:', JSON.stringify([titleA, titleB]));

// ① 长按进入
await longPress(0);
ok('操作栏在场', await page.locator('.multi-bar').count() === 1);
const barAnim = await page.locator('.multi-bar').evaluate(el => getComputedStyle(el).animationName).catch(() => '');
ok('操作栏进场动画 = toastSlideUpBar', barAnim === 'toastSlideUpBar', barAnim);
ok('勾选圈 on ×1', await page.locator('.multi-check.on').count() === 1);
const checkAnim = await page.locator('.multi-check').first().evaluate(el => getComputedStyle(el).animationName).catch(() => '');
ok('勾选圈出现动画 = multiCheckIn', checkAnim === 'multiCheckIn', checkAnim);
ok('首行 wrapper .multi-selected', await rows().nth(0).evaluate(el => el.classList.contains('multi-selected')));

// ② 勾选切换与计数
await rows().nth(1).locator('.img-card, .list-item').first().click();
await page.waitForTimeout(120);
let countText = await page.locator('.multi-bar-count').innerText();
ok('计数 = 2', countText.includes('2'), countText);
ok('勾选圈 on ×2', await page.locator('.multi-check.on').count() === 2);
await rows().nth(0).locator('.img-card, .list-item').first().click();
await page.waitForTimeout(120);
countText = await page.locator('.multi-bar-count').innerText();
ok('取消后计数 = 1', countText.includes('1') && !countText.includes('2'), countText);
ok('取消后勾选圈 on ×1', await page.locator('.multi-check.on').count() === 1);
await rows().nth(0).locator('.img-card, .list-item').first().click();
await page.waitForTimeout(120);

// ③ ZIP 导出（MD）
async function exportVia(kind, packRowIdx) {
  await page.locator('.multi-bar-btn.accent').click();
  await page.waitForSelector('.multi-sheet', { timeout: 5000 });
  const dlPromise = page.waitForEvent('download', { timeout: 15000 });
  const fmtRows = page.locator('.multi-sheet .multi-row');
  await fmtRows.nth(kind === 'md' ? 0 : kind === 'html' ? 1 : 2).click();
  await page.waitForTimeout(200);
  // 线 AS 子面板：MD/HTML 先经形态/压缩子面板的
  // 导出钮再到打包段（PDF 直达打包段、无此钮）。
  const goBtn = page.locator('.multi-sheet .export-go');
  if (await goBtn.count()) {
    await goBtn.click();
    await page.waitForTimeout(200);
  }
  if (packRowIdx !== null) {
    await page.locator('.multi-sheet .multi-row').nth(packRowIdx).click();
  }
  const dl = await dlPromise;
  const path = await dl.path();
  const fs = await import('node:fs');
  return fs.readFileSync(path);
}
function zipNames(buf) {
  // 中央目录回读（消费方口径）：找 EOCD → 遍历 CD 条目名。
  let eocd = -1;
  for (let i = buf.length - 22; i >= 0; i--) { if (buf.readUInt32LE(i) === 0x06054b50) { eocd = i; break; } }
  if (eocd < 0) return [];
  const count = buf.readUInt16LE(eocd + 10);
  let off = buf.readUInt32LE(eocd + 16);
  const names = [];
  for (let n = 0; n < count; n++) {
    const nameLen = buf.readUInt16LE(off + 28);
    const extraLen = buf.readUInt16LE(off + 30);
    const commentLen = buf.readUInt16LE(off + 32);
    names.push(buf.subarray(off + 46, off + 46 + nameLen).toString('utf8'));
    off += 46 + nameLen + extraLen + commentLen;
  }
  return names;
}
const zipBuf = await exportVia('md', 0);
const names = zipNames(zipBuf);
ok('ZIP 清单逐项 == 两篇标题.md（库序）',
  names.length === 2 && names[0] === `${titleA}.md` && names[1] === `${titleB}.md`,
  JSON.stringify(names));
ok('导出后已退出多选', await page.locator('.multi-bar').count() === 0);

// ④ 合并 MD
await enterTwo();
const mergedMd = (await exportVia('md', 1)).toString('utf8');
const ia = mergedMd.indexOf(titleA), ib = mergedMd.indexOf(titleB);
ok('合并 MD 两篇按序在位', ia >= 0 && ib > ia, `ia=${ia} ib=${ib}`);
ok('合并 MD 篇间 --- 分隔', mergedMd.includes('\n---\n'));

// ⑤ 合并 HTML 分段底色
await enterTwo();
const mergedHtml = (await exportVia('html', 1)).toString('utf8');
const sections = [...mergedHtml.matchAll(/<section class="export-section" style="([^"]*)"/g)];
ok('合并 HTML section ×2', sections.length === 2, `n=${sections.length}`);
ok('每段内联 background-color', sections.every(s => s[1].includes('background-color:')), sections.map(s => s[1]).join(' | '));
const ha = mergedHtml.indexOf(titleA), hb = mergedHtml.indexOf(titleB);
ok('合并 HTML 两篇按序在位', ha >= 0 && hb > ha);

// ⑥ 批量删除 + 整组撤销
await enterTwo();
await page.locator('.multi-bar-btn.danger').click();
await page.waitForTimeout(400);
ok('删除后行数 -2', await rows().count() === total0 - 2, `rows=${await rows().count()} total0=${total0}`);
const toastText = await page.locator('.backup-toast.has-action .backup-toast-text').innerText().catch(() => '');
ok('撤销 toast 文案含篇数 2', toastText.includes('2'), toastText);
await page.locator('.undo-toast-btn').click();
await page.waitForTimeout(400);
ok('撤销后行数全量恢复', await rows().count() === total0, `rows=${await rows().count()}`);
ok('撤销后首行标题恢复', (await rowTitle(0)) === titleA);

// ⑦ 取消退出
await longPress(0);
ok('再次进入多选', await page.locator('.multi-bar').count() === 1);
await page.locator('.multi-bar-btn').first().click();
await page.waitForTimeout(200);
ok('取消后操作栏消失', await page.locator('.multi-bar').count() === 0);
ok('取消后勾选圈全消失', await page.locator('.multi-check').count() === 0);

await browser.close();
L(chk.fails === 0 ? 'PROBE MULTISELECT ALL PASS' : `PROBE MULTISELECT ${chk.fails} FAIL`);
return (chk.fails === 0 ? 0 : 1);
  return 0;
}

async function seg_ms_check_left() {
// 专用探针：多选勾选框改位几何（impl_multiselect_check_left_
// 20261203，用户 2026-12-03 16:09 改判）。关单条件（窄屏列表
// + 宽屏网格两形态、逐卡型）：
//  ① 多选态每行勾选框在场、宽 20（回收页口径）、在卡面左侧
// 用法：node probe_ms_check_left.mjs [base]

const base = process.argv[2] || 'http://localhost:8096/';

execSync(`python3 - <<'PYEOF'
import json, zipfile, datetime, base64
now = datetime.datetime.now().astimezone()
def ts(mins):
    return (now - datetime.timedelta(minutes=mins)).isoformat()
def para(i, text):
    return {"id": f"p{i}", "type": "paragraph", "children": [{"text": text}]}
def memo(i, title, doc, pinned=False, mins=0):
    return {"id": f"ms{i}", "title": title, "pinned": pinned,
            "createdAt": ts(mins + 60), "updatedAt": ts(mins), "doc": doc}
TAGS = "#长途旅行记录 #摄影器材清单 #周末计划安排"
memos = [
    memo(1, "置顶标签卡", [para(1, "正文 " + TAGS)], pinned=True, mins=1),
    memo(2, "短题", [para(2, "随手记 " + TAGS)], mins=2),
    memo(3, "长标题无标签卡长标题无标签卡长标题", [para(3, "普通正文")], mins=3),
    memo(4, "音乐卡", [para(4, "最近在听的歌"), {"id": "m4", "type": "musicCard", "attrs": {"title": "歌"}}], mins=4),
    memo(5, "附件PDF卡", [{"id": "a5", "type": "attachment", "fileId": "att-pdf", "status": "done", "image": False}, para(5, "附件说明")], mins=5),
    memo(6, "图文标签卡", [{"id": "i6", "type": "image", "fileId": "att-png"}, para(6, "说明 " + TAGS)], mins=6),
    memo(7, "画廊卡", [{"id": "g7", "type": "gallery", "attrs": {"items": [{"fileId": "att-png"}, {"fileId": "att-png"}]}, "items": [{"fileId": "att-png"}, {"fileId": "att-png"}]}, para(7, "画廊说明")], mins=7),
    memo(8, "图文行卡", [{"id": "r8", "type": "imageTextRow", "fileId": "att-png"}, para(8, "行说明")], mins=8),
    memo(9, "附件图卡", [{"id": "a9", "type": "attachment", "fileId": "att-png", "status": "done", "image": True}], mins=9),
]
data = {"version": 2, "exportedAt": ts(0), "memos": memos, "avatars": {}}
man = {"version": 1, "attachments": {
    "att-png": {"name": "pic.png", "type": "image/png"},
    "att-pdf": {"name": "doc.pdf", "type": "application/pdf"},
}}
png = base64.b64decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==')
pdf = b'%PDF-1.4\\n1 0 obj\\n<<>>\\nendobj\\n%%EOF'
z = zipfile.ZipFile('/tmp/ms_check_left.zip', 'w')
z.writestr('memos.json', json.dumps(data, ensure_ascii=False))
z.writestr('manifest.json', json.dumps(man, ensure_ascii=False))
z.writestr('attachments/att-png', png)
z.writestr('attachments/att-pdf', pdf)
z.close()
print('ms_check_left.zip ready')
PYEOF`);

const chk = makeChecker();
const L = chk.L;
const ok = chk.ok;

const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const page = await browser.newPage({ viewport: { width: 390, height: 844 } });
page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 200)));

const rows = () => page.locator('.swipe-wrapper:has(.swipe-actions)');

await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.swipe-wrapper', { timeout: 20000 });
await page.waitForSelector('#mn-splash', { state: 'detached', timeout: 20000 }).catch(() => {});
await page.waitForTimeout(600);

// 导入夹具（设置 → 备份与恢复 → 选 zip → 确认；同 probe_list_cards）
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', '/tmp/ms_check_left.zip');
await page.waitForSelector('.backup-modal', { timeout: 8000 });
// P-05 双钮随迁（2026-12-03 合流批二轮）：primary 已是「合并导入」，
// 本探针要整库替换夹具，改点「替换导入」副钮（同合流批一轮 57 处口径）。
await page.click('.backup-modal .backup-btn:has-text("替换导入")');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
await page.click('.editor-fab.left');
await page.waitForSelector('.set-g-general', { timeout: 8000 });
await page.click('.editor-fab.left');
await page.waitForSelector('.glass-search-trigger', { state: 'attached', timeout: 8000 });
await page.waitForSelector('.swipe-wrapper:has(.swipe-actions)', { timeout: 8000 });
await page.waitForTimeout(800);

// 展开折叠子列（展开钮在首卡 meta 行；展开/收起同
// .expand-btn 类、靠文案区分——只点「展开」，点到收起
// 会把已展开组切回收起，首跑实证）。
for (let i = 0; i < 8; i++) {
  const btn = page.locator('.swipe-wrapper:has(.swipe-actions) .expand-btn', { hasText: '展开' }).first();
  if (await btn.count() === 0) break;
  await btn.click().catch(() => {});
  await page.waitForTimeout(350);
}
const rowCount = await rows().count();
ok('夹具行数 = 9', rowCount === 9, `rows=${rowCount}`);

// 逐行量测（页面内一次取全）：卡盒、勾选框盒、chip/标题行
// 盒/展开钮/置顶点盒。标题行盒走 Range.getClientRects（实
// 际字形行，不用元素全宽盒冒充）。
const measure = () => page.evaluate(() => {
  const R = (el) => { if (!el) return null; const r = el.getBoundingClientRect(); return { x: r.x, y: r.y, w: r.width, h: r.height, right: r.right, bottom: r.bottom, cx: r.x + r.width / 2, cy: r.y + r.height / 2 }; };
  const lineRects = (el) => {
    if (!el || !el.firstChild) return [];
    const range = document.createRange();
    range.selectNodeContents(el);
    return [...range.getClientRects()].map((r) => ({ x: r.x, y: r.y, w: r.width, h: r.height, right: r.right, bottom: r.bottom }));
  };
  return [...document.querySelectorAll('.swipe-wrapper')].filter((w) => w.querySelector('.swipe-actions')).map((w) => {
    const card = w.querySelector('.img-card, .list-item');
    const titleEl = card.querySelector('.item-title-text, .img-card-title-text');
    return {
      label: (card.getAttribute('aria-label') || '').split('，')[0],
      form: card.classList.contains('img-card') ? 'img' : 'text',
      card: R(card),
      check: R(w.querySelector('.multi-check')),
      tags: [...card.querySelectorAll('.item-tag')].map(R),
      titleLines: lineRects(titleEl),
      expandBtn: R(card.querySelector('.expand-btn')),
      pinDot: R(card.querySelector('.pin-dot')),
    };
  });
});
const inter = (a, b) => {
  if (!a || !b) return 0;
  const w = Math.min(a.right, b.right) - Math.max(a.x, b.x);
  const h = Math.min(a.bottom, b.bottom) - Math.max(a.y, b.y);
  return (w > 0 && h > 0) ? w * h : 0;
};
async function longPressRow(i) {
  // 展开段点击会把页面滚下（click 自动滚入视野），首行可至
  // 视口上方 y<0——boundingBox 为负时 mouse 按在视口外、永不
  // 命中（实证：scrollY=935 时两轮长按零进入）。先滚回视野
  // 再取盒，与真手指前提一致（手指也只能按看得见的行）。
  await rows().nth(i).scrollIntoViewIfNeeded();
  await page.waitForTimeout(350);
  const box = await rows().nth(i).boundingBox();
  await page.mouse.move(box.x + box.width / 2, box.y + box.height / 2);
  await page.mouse.down();
  await page.waitForTimeout(650);
  await page.mouse.up();
  await page.waitForTimeout(500); // 让位过渡 220ms + 余量
}
function checkPhase(tag, normal, multi) {
  const byLabel = new Map(normal.map((r) => [r.label, r]));
  let checked = 0;
  for (const r of multi) {
    const n = byLabel.get(r.label);
    if (!n || !r.check) { ok(`${tag} ${r.label} 勾选框在场`, false); continue; }
    checked++;
    const gap = r.card.x - r.check.right;
    const inset = r.card.x - n.card.x;
    const rightDrift = Math.abs(r.card.right - n.card.right);
    const vOff = Math.abs(r.check.cy - r.card.cy);
    ok(`${tag} ${r.label} 框宽20/间隙12/内缩32/右缘不动/垂直居中`,
      Math.abs(r.check.w - 20) <= 1.5 && gap >= 11 && gap <= 13 && inset >= 31 && inset <= 33 && rightDrift <= 1 && vOff <= 2,
      `w=${r.check.w.toFixed(1)} gap=${gap.toFixed(1)} inset=${inset.toFixed(1)} rDrift=${rightDrift.toFixed(1)} vOff=${vOff.toFixed(1)} form=${r.form}`);
    const hits = [];
    r.tags.forEach((t, i) => { const a = inter(r.check, t); if (a > 0.5) hits.push(`tag${i}:${a.toFixed(1)}`); });
    r.titleLines.forEach((t, i) => { const a = inter(r.check, t); if (a > 0.5) hits.push(`title${i}:${a.toFixed(1)}`); });
    if (inter(r.check, r.expandBtn) > 0.5) hits.push('expandBtn');
    if (inter(r.check, r.pinDot) > 0.5) hits.push('pinDot');
    ok(`${tag} ${r.label} 勾选框与卡面元素零相交`, hits.length === 0, hits.join(' '));
  }
  ok(`${tag} 量测行数 = 9`, checked === 9, `checked=${checked}`);
}

// ── 窄屏列表形态 ──
const normalN = await measure();
await longPressRow(0);
ok('窄屏 进入多选', await page.locator('.multi-bar').count() === 1);
const multiN = await measure();
checkPhase('窄屏', normalN, multiN);
await page.locator('.multi-bar-btn').first().click();
await page.waitForTimeout(500);
const exitN = await measure();
{
  const byLabel = new Map(normalN.map((r) => [r.label, r]));
  let restored = 0;
  for (const r of exitN) {
    const n = byLabel.get(r.label);
    if (n && Math.abs(r.card.x - n.card.x) <= 1 && !r.check) restored++;
  }
  ok('窄屏 退出后左缘复位 + 勾选框消失（9 行）', restored === 9, `restored=${restored}`);
}

// ── 宽屏网格形态 ──
await page.setViewportSize({ width: 1024, height: 900 });
await page.waitForTimeout(700);
const normalW = await measure();
await longPressRow(0);
ok('宽屏 进入多选', await page.locator('.multi-bar').count() === 1);
const multiW = await measure();
checkPhase('宽屏', normalW, multiW);
await page.locator('.multi-bar-btn').first().click();
await page.waitForTimeout(400);

await browser.close();
L(chk.fails === 0 ? 'PROBE MS CHECK LEFT ALL PASS' : `PROBE MS CHECK LEFT ${chk.fails} FAIL`);
return (chk.fails === 0 ? 0 : 1);
  return 0;
}

async function seg_selected_highlight() {
// 专用探针：多选选中高亮形状同心（fix_square_highlight_
// corners_20261204；原生真机实报的 Web 对照面）。
// 病史：2026-12-04 用户原生真机实报——多选已选卡背后
// 浅蓝矩形四角直角突出于胶囊卡圆角之外（原生定因：
//     box-shadow 为 none（负对照基线）；
//  ③ 负对照（缺陷克隆）：卡后垫一层同帧直角 accent
//     淡色层（复刻原生缺陷形态）——四角采样必须检出
// 用法：node probe_selected_highlight.mjs

const webDir = path.join(path.dirname(fileURLToPath(import.meta.url)), '..', 'rust', 'apps', 'web');
const MIME = { '.css': 'text/css', '.html': 'text/html' };
const CARD = (id) => `
  <div class="swipe-wrapper" id="${id}-wrap"><div class="list-item" id="${id}">
    <div class="item-left">
      <div class="item-title"><span class="item-title-main"><span class="item-title-text">随手记｜小暑前</span></span></div>
      <div class="item-meta">09:13&nbsp; 今年的初夏感觉比往年还要炎热</div>
    </div>
  </div></div>`;
const HARNESS = `<!DOCTYPE html><html><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<link rel="stylesheet" href="/styles/tokens.css">
<link rel="stylesheet" href="/styles/base.css">
<link rel="stylesheet" href="/styles/editor.css">
<link rel="stylesheet" href="/styles/panels.css">
<link rel="stylesheet" href="/styles/splash.css">
<style>html,body{margin:0;background:#DAE3F0;} .probe-wrap{padding:60px 16px 0;display:flex;flex-direction:column;gap:40px;}
.defect-wrap{position:relative;} .defect-tint{position:absolute;inset:0;background:rgba(0,122,255,0.08);}</style>
</head><body>
<div class="probe-wrap">
  ${CARD('plain')}
  <div class="swipe-wrapper multi-selected" id="sel-wrap"><div class="list-item" id="sel">
    <div class="item-left">
      <div class="item-title"><span class="item-title-main"><span class="item-title-text">好咯公民</span></span></div>
      <div class="item-meta">09:14&nbsp; The The</div>
    </div>
  </div></div>
  <div class="defect-wrap" id="defect-wrap"><div class="defect-tint"></div><div class="list-item" id="defect">
    <div class="item-left">
      <div class="item-title"><span class="item-title-main"><span class="item-title-text">缺陷克隆</span></span></div>
      <div class="item-meta">09:15&nbsp; 直角垫层复刻</div>
    </div>
  </div></div>
  <div class="swipe-wrapper multi-selected" id="img-wrap"><div class="img-card" id="imgc" style="height:80px"></div></div>
</div>
</body></html>`;
const server = http.createServer((req, res) => {
  if (req.url === '/' || req.url.startsWith('/__harness')) {
    res.writeHead(200, { 'content-type': 'text/html' });
    res.end(HARNESS);
    return;
  }
  const p = path.join(webDir, decodeURIComponent(req.url.split('?')[0]));
  if (!p.startsWith(webDir) || !fs.existsSync(p)) { res.writeHead(404); res.end(); return; }
  res.writeHead(200, { 'content-type': MIME[path.extname(p)] || 'application/octet-stream' });
  res.end(fs.readFileSync(p));
});
await new Promise(r => server.listen(0, '127.0.0.1', r));
const base = `http://127.0.0.1:${server.address().port}/`;

const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const chk = makeChecker();
const L = chk.L;
const ok = chk.ok;

const ctx = await browser.newContext({
  viewport: { width: 393, height: 852 }, deviceScaleFactor: 3,
  hasTouch: true, isMobile: true, colorScheme: 'light',
});
const page = await ctx.newPage();
await page.goto(base, { waitUntil: 'networkidle' });
await page.waitForTimeout(300);

const read = (id) => page.evaluate((id) => {
  const el = document.getElementById(id);
  const cs = getComputedStyle(el);
  const r = el.getBoundingClientRect();
  return {
    radii: [cs.borderTopLeftRadius, cs.borderTopRightRadius, cs.borderBottomRightRadius, cs.borderBottomLeftRadius],
    shadow: cs.boxShadow,
    rect: { x: r.x, y: r.y, width: r.width, height: r.height },
  };
}, id);
const wrapBg = (id) => page.evaluate((id) =>
  getComputedStyle(document.getElementById(id)).backgroundColor, id);

const sel = await read('sel');
const plain = await read('plain');
const imgc = await read('imgc');
L('sel shadow', sel.shadow);
L('sel radii', sel.radii.join('/'));

// ① computed 形态
ok('① 已选卡四角 computed 逐角 32px（--radius-32）',
  sel.radii.every(v => v === '32px'), sel.radii[0]);
ok('① 已选卡 box-shadow 为 inset 内描边 + accent 色',
  sel.shadow.includes('inset') && sel.shadow.includes('rgb(0, 122, 255)'),
  sel.shadow.slice(0, 80));
ok('① 图卡已选同走 inset 描边（.img-card 同规则）',
  imgc.shadow.includes('inset') && imgc.shadow.includes('rgb(0, 122, 255)'),
  imgc.shadow.slice(0, 80));
ok('① 选中 wrapper 无背景层（卡外零高亮层）',
  (await wrapBg('sel-wrap')) === 'rgba(0, 0, 0, 0)', await wrapBg('sel-wrap'));
ok('① 负基线：未选卡 box-shadow 为 none',
  plain.shadow === 'none', plain.shadow);

// ② 像素逐角：整页截图一次解码，按 DSF 换算采样。
const shot = await page.screenshot({ type: 'png' });
const b64 = shot.toString('base64');
const DSF = 3;
const px = await page.evaluate(async (b64) => {
  const img = await new Promise((res, rej) => {
    const i = new Image(); i.onload = () => res(i); i.onerror = rej;
    i.src = 'data:image/png;base64,' + b64;
  });
  const cv = document.createElement('canvas');
  cv.width = img.width; cv.height = img.height;
  const g = cv.getContext('2d', { willReadFrequently: true });
  g.drawImage(img, 0, 0);
  const data = g.getImageData(0, 0, img.width, img.height).data;
  window.__sample = (x, y) => {
    const i = (Math.round(y) * img.width + Math.round(x)) * 4;
    return [data[i], data[i + 1], data[i + 2]];
  };
  return { w: img.width, h: img.height };
}, b64);
const sample = (xCss, yCss) => page.evaluate(([x, y]) =>
  window.__sample(x * 3, y * 3), [xCss, yCss]);
const dist = (a, b) => Math.max(Math.abs(a[0] - b[0]), Math.abs(a[1] - b[1]), Math.abs(a[2] - b[2]));
const bgPx = await sample(8, 30);
L('page bg px', bgPx.join(','));
const cornersOf = (r) => [
  [r.x + 3, r.y + 3], [r.x + r.width - 4, r.y + 3],
  [r.x + 3, r.y + r.height - 4], [r.x + r.width - 4, r.y + r.height - 4],
];
let selCornerMax = 0;
for (const [cx, cy] of cornersOf(sel.rect)) {
  selCornerMax = Math.max(selCornerMax, dist(await sample(cx, cy), bgPx));
}
ok('② 已选卡四角弧外像素 == 页面底色（直角高亮零检出）',
  selCornerMax <= 6, `maxΔ=${selCornerMax}`);
const ringPx = await sample(sel.rect.x + sel.rect.width / 2, sel.rect.y + 1);
ok('② 顶边中点环内像素带 accent（描边贴弧在位）',
  ringPx[2] > ringPx[0] + 30 && dist(ringPx, bgPx) > 30,
  `ring=${ringPx.join(',')}`);
const plainRingPx = await sample(plain.rect.x + plain.rect.width / 2, plain.rect.y + 1);
ok('② 负基线：未选卡顶边中点无 accent（无描边）',
  !(plainRingPx[2] > plainRingPx[0] + 30), `plain=${plainRingPx.join(',')}`);

// ③ 负对照：缺陷克隆（直角垫层）四角须被检出。
const defect = await read('defect');
let defCornerMin = 999;
for (const [cx, cy] of cornersOf(defect.rect)) {
  defCornerMin = Math.min(defCornerMin, dist(await sample(cx, cy), bgPx));
}
ok('③ 负对照：直角垫层克隆四角被检出（与底色差 ≥8）',
  defCornerMin >= 8, `minΔ=${defCornerMin}`);

await browser.close();
server.close();
L(chk.fails === 0 ? 'ALL PASS' : `${chk.fails} FAIL`);
return (chk.fails === 0 ? 0 : 1);
  return 0;
}

let __fails = 0;
console.log('===== SEG multiselect =====');
try { __fails += (await seg_multiselect()) ? 1 : 0; } catch (e) { console.log('SEG multiselect ERROR', String(e).slice(0, 300)); __fails++; }
console.log('===== SEG ms_check_left =====');
try { __fails += (await seg_ms_check_left()) ? 1 : 0; } catch (e) { console.log('SEG ms_check_left ERROR', String(e).slice(0, 300)); __fails++; }
console.log('===== SEG selected_highlight =====');
try { __fails += (await seg_selected_highlight()) ? 1 : 0; } catch (e) { console.log('SEG selected_highlight ERROR', String(e).slice(0, 300)); __fails++; }
console.log(__fails === 0 ? 'ALL PASS' : `MERGED FAILURES: ${__fails}`);
process.exit(__fails === 0 ? 0 : 1);
