// 探针：Web 搜索命中口径/排序/待删排除 + 双路对账
// （W-c G7，nightly，行为锁：断言落 DOM 结果集与标题序，
// 不锁代码/日志；manifest 入册由主线统一处理）。
//
// 双路统一口径（fix_search_dual_unify，2026-12-08；
// 前史：W-c G7 通读登记 D1–D3 双路分叉、断言锁 Web
// 现行）：判定单源 core::search——双形态 haystack
// 精确并集（spaced=标题+doc 文本类字段空格拼接，旧
// Web 形态；plain=doc 节点 text 无分隔拼接，旧存储
// 形态），查询 trim+小写后任一形态子串命中。
//  Web（本探针实测面）：list.rs matches_search 消费
//   core haystack（缓存）。main.rs 管线：sorted_refs
//   （pinned 降序、updatedAt 降序）→ 排除待删 → 子串
//   过滤 → build_groups（置顶组在前、其余按
//   createdAt 分组）。
//  存储（iOS/FFI 面，本探针不直测）：Store::search
//   以双形态落索引做候选（≥3 字 FTS5 trigram 双列
//   spaced/plain、<3 字 LIKE 双列、索引非现行全扫回
//   退），候选经 core 判定复验；同序、同排除待删。
//   双路同集同序由 cargo 契约测
//   storage search_dual_unify_tests 逐查询锁。
//
// D1–D3 改判（血统：2026-12-07 登记分叉 → 本批统一
// 取并集全命中）：
//  D1 跨段短语「松针泉」：旧 Web 不命中 → 改判命中
//     （plain 形态），② 断言集加入跨段篇。
//  D2 跨字段带空格「甲 乙」：Web 本命中、断言不变；
//     存储侧改判命中（spaced 入索引），cargo 契约锁。
//     无空格「甲乙」两旧口径皆不命中、统一不发明邻
//     接，负对照保留。
//  D3 link-card meta.title「卡片针词」：Web 本命中、
//     断言不变；存储侧改判命中，cargo 契约锁。
// 折叠量法：同组文本 >2 时列表折叠只渲首卡+「展开 N
// 条」（main.rs render_sub，搜索态同规——命中 >2 亦须
// 点开才见全集，是否搜索态应自动展开待裁定，登记）。
// 本探针读数前点首卡展开（展开态按组持久），断言落
// 展开后的 DOM 全集。
// 用法：node probe_search_hits.mjs [base]
import { chromium } from 'playwright-core';
import { exe } from './lib/launch.mjs';

const base = process.argv[2] || 'http://localhost:8096/';
const L = (...a) => console.log(...a);
let fails = 0;
const ok = (name, cond, extra = '') => { L(cond ? '✓' : '✗ FAIL', name, extra); if (!cond) fails++; };
const eq = (a, b) => JSON.stringify(a) === JSON.stringify(b);

// ── ZIP（STORE）构造（probe_search_cache 同式）──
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

// ── 夹具：同 createdAt（同组，排序只由 pinned/updatedAt
// 决定）、updatedAt 错开；待删篇置顶+最新，排除须压过排序 ──
const NOW = Date.now();
const iso = (ms) => new Date(ms).toISOString();
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const memo = (id, title, updMinAgo, doc, extra = {}) => ({
  id, title, pinned: false,
  createdAt: iso(NOW - 180 * 60000), updatedAt: iso(NOW - updMinAgo * 60000),
  doc, ...extra,
});
const memos = [
  memo('sh-pin', '置顶命中篇', 600, [para('p1', '松针泉在置顶正文')], { pinned: true }),
  memo('sh-title', '松针泉标题篇', 10, [para('p2', '无针正文甲')]),
  memo('sh-body', '正文命中篇', 20, [para('p3', '山间松针泉水清')]),
  memo('sh-del', '待删命中篇', 5, [para('p4', '松针泉在待删正文')], { pinned: true, deletedAt: NOW - 60000 }),
  memo('sh-case', '大小写篇', 30, [para('p5', 'AlphaNeedle 出现于此')]),
  memo('sh-substr', '子串内嵌篇', 40, [para('p6', 'xxalphaneedlexx 内嵌')]),
  memo('sh-crosspara', '跨段篇', 50, [para('p7', '段尾松针'), para('p8', '泉水潺潺')]),
  memo('sh-crossfield', '跨界甲', 60, [para('p9', '乙丙丁戊')]),
  memo('sh-tag', '标签篇', 70, [para('p10', '周末去爬山 #标签甲 好天气')]),
  memo('sh-tagplain', '提及篇', 80, [para('p11', '标签甲在句中无井号')]),
  memo('sh-pct', '百分号篇', 90, [para('p12', '折扣 100% 达成目标')]),
  memo('sh-pctctl', '千分对照篇', 100, [para('p13', '折扣 1000 达成目标')]),
  memo('sh-under', '下划线篇', 110, [para('p14', 'code a_b end')]),
  memo('sh-underctl', '通配对照篇', 120, [para('p15', 'code axb end')]),
  memo('sh-linkmeta', '链接卡篇', 130, [
    { id: 'p16', type: 'link-card', url: 'https://example.com/x', meta: { title: '卡片针词标题', source: 'Example' }, children: [{ text: '' }] },
    para('p17', '普通正文'),
  ]),
  memo('sh-tie-a', '并列甲篇', 140, [para('p18', '并列词在此')]),
  memo('sh-tie-b', '并列乙篇', 140, [para('p19', '并列词亦在此')]),
  memo('sh-plain', '无关篇', 150, [para('p20', '完全无关的内容')]),
];
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: iso(NOW), memos, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => { try { localStorage.setItem('moment_hint_editor_v1', '1'); } catch (e) {} });
const page = await ctx.newPage();
page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 200)));

// ── 导入夹具（probe_search_cache 同路）──
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 30000 });
await page.waitForSelector('#mn-splash', { state: 'detached', timeout: 20000 }).catch(() => {});
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', { name: 'searchhits.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 60000 });
await page.click('.editor-fab.left').catch(() => {});
await page.waitForSelector('.list-item', { timeout: 30000 });
await page.reload({ waitUntil: 'load' });
await page.waitForSelector('#mn-splash', { state: 'detached', timeout: 30000 });
await page.waitForSelector('.list-item', { timeout: 30000 });
await page.waitForTimeout(800);

// 列表标题读数（probe_recycle_bin 量法：文本行与图文卡
// 两形态都收，「新建笔记」卡按文案排除）。
const titles = async () => {
  const ts = await page.locator('.item-title-text, .img-card-title-text').allInnerTexts();
  return ts.map((t) => t.trim()).filter((t) => t && t !== '新建笔记');
};
// 点折叠首卡展开该组（折叠态 on_open 只展开不开编辑页）；
// 点击使搜索框失焦关面板，query 保留、过滤不丢。
async function expandAll() {
  for (let i = 0; i < 6; i++) {
    const wrap = page.locator('.card-expand-wrapper').first();
    if ((await wrap.count()) === 0) break;
    await wrap.locator('.list-item').first().click({ timeout: 5000 });
    await page.waitForTimeout(350);
  }
}
async function search(q) {
  const input = page.locator('.glass-search-input').first();
  if (!(await input.isVisible().catch(() => false))) {
    await page.click('.glass-search-trigger', { timeout: 8000 });
    await input.waitFor({ state: 'visible', timeout: 8000 });
    await page.waitForTimeout(200);
  }
  await input.click();
  await page.keyboard.press('Control+a');
  if (q) await page.keyboard.type(q, { delay: 20 });
  else await page.keyboard.press('Backspace');
  await page.waitForFunction(
    (v) => document.querySelector('.glass-search-input')?.value === v, q, { timeout: 5000 });
  await page.waitForTimeout(250);
  await expandAll();
  let last = null, stable = 0;
  for (let i = 0; i < 50 && stable < 3; i++) {
    const cur = await titles();
    if (last && eq(cur, last)) stable++;
    else { stable = 0; last = cur; }
    await page.waitForTimeout(120);
  }
  return last;
}
const expectHits = async (name, q, expected) => {
  const got = await search(q);
  ok(name, eq(got, expected), `q=${JSON.stringify(q)} got=[${got.join(',')}]`);
};

// ── ① 全量列表：置顶在前、updatedAt 降序、待删不在 ──
{
  // 折叠特征：今日组 16 篇 >2，展开前只露首卡+展开提示；
  // 置顶组 1 篇不折叠。搜索态同规（见头注登记）。
  const folded = await titles();
  const wrapText = await page.locator('.card-expand-wrapper').first().innerText().catch(() => '');
  ok('① 同组 >2 折叠只露首卡+展开提示',
    eq(folded, ['置顶命中篇', '松针泉标题篇']) && /展开\s*16\s*条/.test(wrapText),
    `${folded.join(',')} | ${wrapText.replace(/\n/g, ' ')}`);
  await expandAll();
  const got = await titles();
  const head = ['置顶命中篇', '松针泉标题篇', '正文命中篇', '大小写篇', '子串内嵌篇', '跨段篇', '跨界甲',
    '标签篇', '提及篇', '百分号篇', '千分对照篇', '下划线篇', '通配对照篇', '链接卡篇'];
  ok('① 全量 17 篇（待删排除）', got.length === 17 && !got.includes('待删命中篇'), got.join(','));
  ok('① 序=置顶→updatedAt 降序（并列两篇序不锁）',
    eq(got.slice(0, 14), head) && eq([...got.slice(14, 16)].sort(), ['并列乙篇', '并列甲篇']) && got[16] === '无关篇',
    got.join(','));
}

// ── ② 命中口径：标题/正文/置顶序/待删排除/跨段 D1 改判 ──
// D1 改判（2026-12-08 双路统一）：跨段篇经 plain 形
// 态命中入集（旧断言锁 Web 不命中、集无跨段篇）。
await expectHits('② 三字词命中标题+正文+置顶+跨段，序=置顶→新→旧，待删不入',
  '松针泉', ['置顶命中篇', '松针泉标题篇', '正文命中篇', '跨段篇']);
await expectHits('② 两字短词同集+跨段篇（段尾含词）',
  '松针', ['置顶命中篇', '松针泉标题篇', '正文命中篇', '跨段篇']);
await expectHits('② 一字词同集（泉水段命中跨段篇）',
  '泉', ['置顶命中篇', '松针泉标题篇', '正文命中篇', '跨段篇']);
await expectHits('② 查询首尾空格 trim 后同集（含跨段，D1 改判同批）',
  ' 松针泉 ', ['置顶命中篇', '松针泉标题篇', '正文命中篇', '跨段篇']);
await expectHits('② 待删篇标题词零命中', '待删命中', []);
await expectHits('② 待删篇正文短语零命中', '松针泉在待删', []);

// ── ③ 大小写与子串（非全词）──
await expectHits('③ 小写查混合大小写+内嵌子串', 'alphaneedle', ['大小写篇', '子串内嵌篇']);
await expectHits('③ 大写查同集（大小写不敏感）', 'ALPHANEEDLE', ['大小写篇', '子串内嵌篇']);
await expectHits('③ 词内子串命中（非全词匹配）', 'needle', ['大小写篇', '子串内嵌篇']);
await expectHits('③ 带空格拆词不命中（字面子串）', 'alpha needle', []);

// ── ④ 跨字段拼接 D2（Web 本命中；存储改判由 cargo 契约锁）──
await expectHits('④ 标题尾+正文首无空格短语不命中', '甲乙', []);
await expectHits('④ 带空格短语命中跨字段拼接（D2 统一后双路命中）', '甲 乙', ['跨界甲']);

// ── ⑤ 标签 # 映射（与存储 FTS 口径同义）──
await expectHits('⑤ 带 # 只命中带标签篇', '#标签甲', ['标签篇']);
await expectHits('⑤ 不带 # 命中标签+纯提及', '标签甲', ['标签篇', '提及篇']);

// ── ⑥ 通配符字面（LIKE 转义口径同义，负对照在夹具）──
await expectHits('⑥ 100% 字面命中，不误伤 1000 篇', '100%', ['百分号篇']);
await expectHits('⑥ 单 % 字面命中', '%', ['百分号篇']);
await expectHits('⑥ a_b 字面命中，不误伤 axb 篇', 'a_b', ['下划线篇']);
await expectHits('⑥ 单 _ 字面命中', '_', ['下划线篇']);

// ── ⑦ meta 面 D3 + 并列集 + 未命中空态 + 清空恢复 ──
await expectHits('⑦ link-card meta.title 可搜（D3 统一后双路命中）', '卡片针词', ['链接卡篇']);
{
  const got = await search('并列词');
  ok('⑦ 同 updatedAt 两篇同命中（序不锁）',
    eq([...got].sort(), ['并列乙篇', '并列甲篇']), got.join(','));
}
await expectHits('⑦ 未命中词零结果', '不存在的词组qxq', []);
ok('⑦ 未命中呈空态', (await page.locator('.empty-state').count()) >= 1);
{
  const got = await search('');
  ok('⑦ 清空查询恢复全量 17 篇', got.length === 17 && got[0] === '置顶命中篇', got.join(','));
}

// ── ⑧ 负对照：待删篇确在回收页（导入未剥标记、非夹具失效）──
await page.keyboard.press('Escape').catch(() => {});
await page.waitForTimeout(300);
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.waitForTimeout(600);
{
  const row = page.locator('.set-row', { hasText: '回收页' }).first();
  const txt = (await row.innerText().catch(() => '')).replace(/\n/g, ' ');
  ok('⑧ 设置回收行计数 1（待删标记在位）', txt.includes('1'), txt);
}

await browser.close();
L(fails === 0 ? 'ALL PASS' : `SEARCHHITS FAIL ${fails}`);
process.exit(fails ? 1 : 0);
