// 专用探针：标签派生取材对 run 分段不敏感
// （fix_web_tag_derive_concat_20261204）。
// 病史：原生 hashtag 全链线宿主实测坐实——派生只扫
// 段落首个子节点文本时，斜杠插入产生的分段形（# 与
// 单 run 对照不回归、无标签面负对照恒空。
// 用法：node probe_tag_derive.mjs [base]
import { chromium } from 'playwright-core';
import { makeChecker, zipStore } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';

const base = process.argv[2] || 'http://localhost:8096/';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });

const chk = makeChecker();
const ok = chk.ok;
const L = chk.L;



const TS = '2026-01-01T00:00:00.000Z';
// 逐篇异组：列表按相对日期桶分组（今天/昨天/过去7天/
// 过去30天/N月）、同组文本卡 >2 即折叠只露首卡（原版
// 既有形态），卡面实读须逐篇各落一桶。日期按相对今天
// 的偏移派生（2026-12-06 改判：写死日期跨期后三篇同落
const OFFSETS = [0, 1, 3, 10, 60];
const day = (d) => new Date(Date.now() - OFFSETS[d - 1] * 86400000).toISOString();
const para = (id, children) => ({ id, type: 'paragraph', children });
const memoOf = (id, title, doc, d) => ({ id, title, pinned: false, createdAt: day(d), updatedAt: day(d), doc });
const FIXTURE = [
  // 变体 1：# 独立 run（斜杠选区加 # 的落盘形）。
  memoOf('td-seg-hash', '分段井号篇', [para('td-seg-hash-p1', [{ text: '#' }, { text: '旅行日记' }, { text: ' 正文甲' }])], 1),
  // 变体 2：标签中途被 run 边界截断（基点呈错值「爬」）。
  memoOf('td-seg-mid', '分段截断篇', [para('td-seg-mid-p1', [{ text: '#爬' }, { text: '山 笔记' }])], 2),
  // 变体 3：首 run 空串、标签在后续 run。
  memoOf('td-seg-empty', '分段空首篇', [para('td-seg-empty-p1', [{ text: '' }, { text: '#独行' }])], 3),
  // 单 run 对照：既有命中形态。
  memoOf('td-ctl', '单 run 对照篇', [para('td-ctl-p1', [{ text: '周末 #露营 好天气' }])], 4),
  // 负对照：孤立 # 不成标签；待办块含 # 不在段落扫描面。
  memoOf('td-neg', '负对照篇', [
    para('td-neg-p1', [{ text: '价格 # 5 元' }]),
    { id: 'td-neg-t1', type: 'todo', attrs: { checked: false }, children: [{ text: '#待办不入' }] },
  ], 5),
];
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 160)));
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });

// ---------- 导入夹具 ----------
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', { name: 'tag_derive_fixture.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
ok('夹具导入成功', true);
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
await page.waitForFunction(() => document.body.innerText.includes('负对照篇'), null, { timeout: 10000 });

// ---------- 卡面胶囊实读 ----------
const tagInfo = await page.evaluate(() => {
  const cards = [...document.querySelectorAll('.list-item')];
  const find = (t) => cards.find((c) => c.innerText.includes(t));
  const tags = (c) => (c ? [...c.querySelectorAll('.item-tag')].map((e) => e.innerText.trim()) : null);
  return {
    segHash: tags(find('分段井号篇')),
    segMid: tags(find('分段截断篇')),
    segEmpty: tags(find('分段空首篇')),
    ctl: tags(find('单 run 对照篇')),
    neg: tags(find('负对照篇')),
  };
});
L('胶囊实读', JSON.stringify(tagInfo));
ok('变体1 # 独立 run → [旅行日记]', JSON.stringify(tagInfo.segHash) === JSON.stringify(['旅行日记']), JSON.stringify(tagInfo.segHash));
ok('变体2 中途截断 → [爬山]（不呈错值「爬」）', JSON.stringify(tagInfo.segMid) === JSON.stringify(['爬山']), JSON.stringify(tagInfo.segMid));
ok('变体3 首 run 空串 → [独行]', JSON.stringify(tagInfo.segEmpty) === JSON.stringify(['独行']), JSON.stringify(tagInfo.segEmpty));
ok('单 run 对照 → [露营] 不回归', JSON.stringify(tagInfo.ctl) === JSON.stringify(['露营']), JSON.stringify(tagInfo.ctl));
ok('负对照无胶囊（孤立 # + 待办 #）', Array.isArray(tagInfo.neg) && tagInfo.neg.length === 0, JSON.stringify(tagInfo.neg));

await browser.close();
L(chk.fails === 0 ? 'TAG-DERIVE ALL PASS' : `TAG-DERIVE FAILURES: ${chk.fails}`);
process.exit(chk.fails === 0 ? 0 : 1);
