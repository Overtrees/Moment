// 探针（feat_seed_placeholder_coverage）：种子占位文 Web 侧
// 可执行覆盖——六串走键（[199]/[200]）此前在 Web 只有静态
// 锁；本探针五语逐语言真跑斜杠命令读回落盘对账：
//   bold 无选区 → 字面 **editor.inline_seed**（Web 段落的
// 用户路径，桥在编辑器挂载时按已应用语言注入种子）。
// 血统改判（2026-12-09 demo_mix 种子追加，用户裁定种
// 子 6→7）：夹具库冷启追加 demo_mix 且列表置首，开篇
// 坐标旧口径在开屏退场前取、被追加篇顶移失效整支超
// 时——改开屏后新鲜取坐标 + 滚入视口 + 命中守卫 + 一
// 次重试，断言不变。
// 用法：node probe_seed_placeholder.mjs [base]
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';
import { L, baseArg, makeChecker, launchBrowser, mobilePage, waitSplash, zipStore } from './lib/harness.mjs';
import { enableTruth, readTruth } from './lib/truth.mjs';

const base = baseArg();
const here = dirname(fileURLToPath(import.meta.url));
const pack = (code) => JSON.parse(readFileSync(
  join(here, '..', 'rust', 'apps', 'web', 'lang', code + '.json'),
  'utf8'));
const browser = await launchBrowser();
const { ok, done } = makeChecker();

const ts = new Date().toISOString();
const paras = [];
for (let i = 1; i <= 30; i++) paras.push({ id: 'sp-' + i, type: 'paragraph', children: [{ text: '' }] });
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: ts, memos: [
    { id: 'seed-memo', title: '种子占位探针', pinned: false, createdAt: ts, updatedAt: ts, doc: paras },
  ], avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

async function importFixture(page) {
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 20000 });
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 8000 });
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
  await page.setInputFiles('#file-import', { name: 'seed_placeholder.zip', mimeType: 'application/zip', buffer: fixtureZip });
  await page.waitForSelector('.backup-modal', { timeout: 8000 });
  // P-05 双钮改判（2026-12-06 分诊）：primary=合并导入，夹具整库替换须点 secondary
  await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
  await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
  // 落定等待：导入主写完成后双写镜像仍可能在飞，
  // 立即整页重载会赶上冷启对账把导入收敛回旧态
  // （实测竞态：慢跑不现、快跑必现）。回列表等夹
  // 具篇可见 + 镜像宽限后再进语言轮。
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForFunction(() => [...document.querySelectorAll('.swipe-wrapper')].some((e) => e.textContent.includes('种子占位探针')), null, { timeout: 15000 });
  // 替换导入即收口（fix_web_seed_import_toast）：
  // 夹具备份无 mix/studio 追加旗，冷启不得回填两篇
  // 种子（此前只空库盖戳，非空旧备份 reload 后种子
  // 复活并把夹具篇顶进折叠组，本探针整支超时）。
  { const truth = await readTruth(page);
    const titles = truth && truth.memos ? truth.memos.map((m) => m.title) : [];
    ok('替换导入后种子篇不复活（mix/studio）',
      titles.includes('种子占位探针')
        && !titles.includes('周末小旅行计划')
        && !titles.includes('阳台小花园手记'),
      JSON.stringify(titles)); }
  await page.waitForTimeout(3000);
}

// 落盘回读（__mnTruth 真值通道，纯 SQLite 默认后 IDB 镜像
// 停更改判；waitBlock 条件轮询保留）：回夹具篇全块原形。
const readBlocks = async (page) => {
  const truth = await readTruth(page);
  const m = truth && truth.memos ? truth.memos.find((x) => x.title === '种子占位探针') : null;
  return m ? m.doc : null;
};
const textOf = (b) => (b.children || []).map((c) => c.text || '').join('');
async function waitBlock(page, bid, pred, timeoutMs = 8000) {
  const t0 = Date.now();
  let blocks = null;
  while (Date.now() - t0 < timeoutMs) {
    blocks = await readBlocks(page);
    const b = blocks && blocks.find((x) => x.id === bid);
    if (b && pred(b)) return b;
    await page.waitForTimeout(400);
  }
  return blocks && blocks.find((x) => x.id === bid);
}

// 斜杠真跑：点空段 → 键入 / → 点目标行（与手指同路）。
async function slashDo(page, bid, act) {
  // 多轮编辑后编辑器滚动位会恢复到中段，目标块可能
  // 在视口外：先滚入视口中央再取点击坐标。
  const pt = await page.evaluate(async (b) => {
    const el = document.querySelector('[data-bid="' + b + '"]');
    if (!el) return null;
    el.scrollIntoView({ block: 'center' });
    await new Promise((r) => setTimeout(r, 250));
    const r = el.getBoundingClientRect();
    return { x: r.x + 24, y: r.y + r.height / 2 };
  }, bid);
  if (!pt) return false;
  await page.keyboard.press('Escape');
  await page.waitForTimeout(150);
  await page.mouse.click(pt.x, pt.y);
  await page.waitForTimeout(250);
  // 落点锁（fix/web-atomize-2red）：单点须落本段——活
  // 动段翻渲染重渲吞首点、同坐标重点串邻段即此红。
  // 重点兜底保留供后续断言继续，但单点落点逐次断言。
  const inBlock = await page.evaluate((b) => {
    const s = window.getSelection();
    if (!s.rangeCount) return false;
    const n = s.getRangeAt(0).startContainer;
    const el = n.nodeType === 1 ? n.closest('[data-bid]') : n.parentElement.closest('[data-bid]');
    return !!el && el.getAttribute('data-bid') === b;
  }, bid);
  ok('单点落本段 ' + bid + '（' + act + ' 前）', inBlock);
  if (!inBlock) {
    await page.mouse.click(pt.x, pt.y);
    await page.waitForTimeout(250);
  }
  await page.keyboard.type('/');
  await page.waitForSelector('.slash-panel .slash-row', { timeout: 8000 });
  await page.click('.slash-row[data-act="' + act + '"]');
  return true;
}

const { ctx, page } = await mobilePage(browser, { init: ['hint'], pageerror: 'log160' });
await enableTruth(ctx);
await importFixture(page);

const codes = ['zh-CN', 'zh-TW', 'en-US', 'ja-JP', 'ko-KR'];
let cursor = 0; // 夹具段消耗游标（sp-1 起逐段取用）
for (const code of codes) {
  const P = pack(code);
  const inlineSeed = P['editor.inline_seed'];
  const linkSeed = P['editor.link_seed'];
  // 语言落定：偏好键 + 非默认语言等包缓存落盘（启动即
  // 应用的凭据），再从列表点开夹具篇（桥挂载时注入）。
  await page.goto(base, { waitUntil: 'load' });
  await page.evaluate((c) => localStorage.setItem('moment_lang', c), code);
  await page.reload({ waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 20000 });
  if (code !== 'zh-CN') {
    await page.waitForFunction((c) => !!localStorage.getItem('moment_pack_' + c), code, { timeout: 15000 });
  }
  // 开篇：按标题叶节点坐标真点。夹具篇经首轮编辑后
  // 首页卡形态会变（纯文本段时 .list-item 文本卡、含
  // 图文卡后转 .img-card 图文卡，标题类亦不同），故
  // 经行容器 .swipe-wrapper 定位、取标题叶节点坐标。
  // 开屏就绪门先行（splash 覆层吞点 + 追加种子篇置首
  // 顶移旧坐标），坐标新鲜取、滚入视口、命中守卫。
  await waitSplash(page, { staticEl: true });
  const freshBox = () => page.evaluate(async () => {
    const rows = [...document.querySelectorAll('.swipe-wrapper')];
    const row = rows.find((x) => x.textContent.includes('种子占位探针'));
    if (!row) return null;
    row.scrollIntoView({ block: 'center' });
    await new Promise((r) => setTimeout(r, 300));
    const leaf = [...row.querySelectorAll('*')].find((e) => e.children.length === 0 && e.textContent === '种子占位探针');
    const target = leaf || row;
    const r = target.getBoundingClientRect();
    const x = r.x + Math.min(60, r.width / 2);
    const y = r.y + r.height / 2;
    const hit = document.elementFromPoint(x, y);
    if (!hit || !row.contains(hit)) return null;
    return { x, y };
  }).catch(() => null);
  let opened = false;
  for (let attempt = 0; attempt < 2 && !opened; attempt++) {
    const itemBox = await freshBox();
    if (!itemBox) break;
    await page.mouse.click(itemBox.x, itemBox.y);
    opened = await page.waitForSelector('.editor-body [data-bid]', { timeout: 8000 })
      .then(() => true).catch(() => false);
  }
  if (!opened) { ok(code + ' 列表中定位并打开夹具篇', false); break; }
  // 桥在编辑器挂载时 eval 注入（异步），轮询等注入落位。
  await page.waitForFunction(() => window.__mnSeedInline !== undefined, null, { timeout: 10000 }).catch(() => {});
  const inj = await page.evaluate(() => ({ i: window.__mnSeedInline, l: window.__mnSeedLink }));
  ok(code + ' 桥注入 inline/link == 包解析值', inj.i === inlineSeed && inj.l === linkSeed, JSON.stringify(inj));

  const bids = [];
  for (let k = 0; k < 5; k++) bids.push('sp-' + (++cursor));

  // bold 无选区 → 字面 **种子**（Web MD 字面形态）
  await slashDo(page, bids[0], 'bold');
  { const want = '**' + inlineSeed + '**';
    const b = await waitBlock(page, bids[0], (x) => textOf(x) === want);
    ok(code + ' editor.inline_seed（bold 写点）', !!b && textOf(b) === want, JSON.stringify(b)); }

  // highlight 无选区 → 字面 ==种子==
  await slashDo(page, bids[1], 'highlight');
  { const want = '==' + inlineSeed + '==';
    const b = await waitBlock(page, bids[1], (x) => textOf(x) === want);
    ok(code + ' editor.inline_seed（highlight 写点）', !!b && textOf(b) === want, JSON.stringify(b)); }

  // link 无选区 → 表单填 URL 提交 → 字面 [种子](url)
  await slashDo(page, bids[2], 'link');
  await page.waitForSelector('.slash-link-form', { timeout: 8000 });
  await page.click('.slash-link-input');
  await page.keyboard.press('Control+a');
  await page.keyboard.type('https://example.com');
  await page.keyboard.press('Enter');
  { const want = '[' + linkSeed + '](https://example.com)';
    // 落盘文本尾随一行换行是编辑行序列化形态（插入点后
    // 的行尾 <br>），非种子写入值的一部分，比较时剥除。
    const strip = (s) => s.replace(/\n+$/, '');
    const b = await waitBlock(page, bids[2], (x) => strip(textOf(x)) === want);
    ok(code + ' editor.link_seed（link 写点）', !!b && strip(textOf(b)) === want, JSON.stringify(b)); }

  // imgTextCard → 块型 + media.imgtext_seed
  await slashDo(page, bids[3], 'imgTextCard');
  { const b = await waitBlock(page, bids[3], (x) => x.type === 'imgTextCard' && textOf(x) === P['media.imgtext_seed']);
    ok(code + ' media.imgtext_seed（Web 写点）', !!b && b.type === 'imgTextCard' && textOf(b) === P['media.imgtext_seed'], JSON.stringify(b)); }

  // imageTextRow → 块型 + media.imgtext_row_seed
  await slashDo(page, bids[4], 'imageTextRow');
  { const b = await waitBlock(page, bids[4], (x) => x.type === 'imageTextRow' && textOf(x) === P['media.imgtext_row_seed']);
    ok(code + ' media.imgtext_row_seed（Web 写点）', !!b && b.type === 'imageTextRow' && textOf(b) === P['media.imgtext_row_seed'], JSON.stringify(b)); }

  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 20000 });
}

await ctx.close();
await browser.close();
done('ALL PASS', (f) => `FAILURES: ${f}`);
