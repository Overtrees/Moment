// 专用探针：多选勾选框改位几何（impl_multiselect_check_left_
// 20261203，用户 2026-12-03 16:09 改判）。关单条件（窄屏列表
// + 宽屏网格两形态、逐卡型）：
//  ① 多选态每行勾选框在场、宽 20（回收页口径）、在卡面左侧
//     外：check.right ≤ card.left + 0.5，间隙 card.left -
//     check.right ∈ [11,13]（内缩 32 = 框 20 + 间隙 12）；
//  ② 卡左缘内缩量 ∈ [31,33]、右缘位移 ∈ [-1,1]（右缘不动）；
//  ③ 勾选框垂直中心与卡中心差 ≤ 2；
//  ④ 勾选框与卡面元素 bbox 零相交：标签 chip、标题文字行
//     （Range 行盒）、展开钮、置顶点（逐个量测、交叠面积
//     > 0.5 即红）；
//  ⑤ 退出多选后卡左缘复位（位移 ∈ [-1,1]）、勾选框消失。
// 夹具：备份 ZIP 导入（与 probe_list_cards 同路）——置顶
// 标签卡/短题标签卡/长标题卡/音乐卡/附件 PDF 卡（文本形）
// + 图文标签卡/画廊卡/图文行卡/附件图卡（图片形）。
// 用法：node probe_ms_check_left.mjs [base]
import { chromium } from 'playwright-core';
import { execSync } from 'node:child_process';

const base = process.argv[2] || 'http://localhost:8096/';
const exe = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';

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

let fails = 0;
const L = (...a) => console.log(...a);
const ok = (name, cond, extra = '') => { L(cond ? '✓' : '✗ FAIL', name, extra); if (!cond) fails++; };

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
await page.waitForSelector('.seg-row', { timeout: 8000 });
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
L(fails === 0 ? 'PROBE MS CHECK LEFT ALL PASS' : `PROBE MS CHECK LEFT ${fails} FAIL`);
process.exit(fails === 0 ? 0 : 1);
