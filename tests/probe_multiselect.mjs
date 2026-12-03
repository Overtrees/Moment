// 专用探针：列表页多选（P-02，impl_list_multiselect_20261203）。
// 定案：长按一篇进入多选（该篇即勾选）→ 底部操作栏（导出/
// 删除）→ 导出选格式后多篇再选打包（ZIP 每篇一文件 / 合并
// 一份）；删除走软删单点 + 整组撤销窗。关单条件：
//  ① 长按首行 → .multi-bar 在场（进场动画名 toastSlideUpBar）、
//     首行勾选圈 .multi-check.on ×1 且出现动画 multiCheckIn、
//     行 wrapper 带 .multi-selected；
//  ② 点第二行 → 计数含「2」、勾选圈 on ×2；再点首行取消 →
//     计数「1」、on ×1（点按态即时切换）；
//  ③ 导出 MD → 打包段（两行）→ ZIP 下载：中央目录文件名逐
//     项 == 两篇标题（库序）+ .md；
//  ④ 合并 MD 下载：两篇标题按库序在位、篇间有 --- 分隔；
//  ⑤ 合并 HTML 下载：.export-section ×2、每段内联
//     background-color（各自底色承载）；
//  ⑥ 删除两篇 → 列表行数 -2、撤销 toast 文案含「2」→ 点撤
//     销 → 行数与两篇标题全量恢复；
//  ⑦ 取消退出 → 操作栏消失、勾选圈全数消失。
// 数据：全新档案首启自动播种 6 篇（双端定案种子集），探针
// 只取列表前两行、标题从 DOM 动态读（不写死种子标题/顺序）。
// 用法：node probe_multiselect.mjs [base]
import { chromium } from 'playwright-core';
const base = process.argv[2] || 'http://localhost:8096/';
const exe = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const L = (...a) => console.log(...a);
let fails = 0;
const ok = (name, cond, extra = '') => { L(cond ? '✓' : '✗ FAIL', name, extra); if (!cond) fails++; };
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
L(fails === 0 ? 'PROBE MULTISELECT ALL PASS' : `PROBE MULTISELECT ${fails} FAIL`);
process.exit(fails === 0 ? 0 : 1);
