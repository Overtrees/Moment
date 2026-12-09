// 行内长 URL 打字丢字重排行为锁（fix/long-url-typing，
// 任务22 遗留）。定因双机制：①斜杠 URL 抑制只认
// token 起首 scheme/www，裸域名路径与中文前缀
// scheme 漏判，面板随打字常开、Enter 执行过滤命中
// 的命令剥 token/转块（丢字）；②每键双 rAF 焦点恢
// 复守卫只认 activeElement===段元素，游程段宿主恒
// 为 .run-host 故永不命中，恢复把光标拽回陈旧偏移，
// 打字间隔小于两帧即段内重排（真 /query 快打同病）。
// 本探针真按键逐字打：正例锁 URL 全文逐字 + 面板不
// 开 + Enter 正常分段；负对照锁真命令与近似非 URL
// token（v1.2/todo）面板照常开。用法：
// node probe_long_url_typing.mjs [base]
import { chromium } from 'playwright-core';
import {
  makeChecker, zipStore, serveDist, mobilePage, waitSplash, sleep,
} from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';

const chk = makeChecker();
const ok = chk.ok;
const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const NAMES = ['fastbare', 'cjk', 'bareenter', 'https', 'fastslash',
  'legit', 'version', 'ipport'];
const FIXTURE = NAMES.map((name) => ({
  id: 'lu-' + name, title: 'lu' + name, pinned: false,
  createdAt: TS, updatedAt: TS,
  doc: [para('b-' + name, ''), para('tail-' + name, '')],
}));
const zip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);
const arg = process.argv[2] || '';
const served = arg.startsWith('http') ? null : await serveDist({});
const base = served ? served.base : arg;
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const { page } = await mobilePage(browser, { init: ['hint', 'trace'], pageerror: 'log160' });
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
await page.setInputFiles('#file-import', { name: 'long_url.zip', mimeType: 'application/zip', buffer: zip });
await page.waitForSelector('.backup-modal', { timeout: 15000 });
await page.click('.backup-modal .backup-btn.secondary');
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
ok('夹具导入成功', true);

const snap = (bid) => page.evaluate((b) => {
  const el = document.querySelector(`[data-bid="${b}"]`);
  const s = getSelection();
  const n = s?.anchorNode;
  const blk = n ? (n.nodeType === 1 ? n : n.parentElement)?.closest?.('[data-bid]') : null;
  let off = null;
  if (blk && s.rangeCount) {
    const r = document.createRange();
    r.selectNodeContents(blk); r.setEnd(s.anchorNode, s.anchorOffset);
    off = r.toString().replace(/\u200b/g, '').length;
  }
  return {
    // 涂装元素后空格以 nbsp 承载（防首字吞），量法归一
    text: el?.textContent?.replace(/\u200b/g, '').replace(/\u00a0/g, ' '),
    btype: el?.dataset.btype,
    caretBid: blk?.dataset.bid, off,
    slash: !!document.querySelector('#slash-panel'),
    selRow: document.querySelector('#slash-panel .slash-row.sel')?.dataset.act,
    blockCount: document.querySelectorAll('.editor-body [data-bid]').length,
  };
}, bid);
async function open(name) {
  await page.goto(base + '?open=lu-' + name, { waitUntil: 'load' });
  await page.waitForSelector('.editor-body [data-bid]', { timeout: 30000 });
  await waitSplash(page);
  await sleep(600);
  await page.click(`[data-bid="b-${name}"]`);
  await sleep(400);
}
async function typeCase(name, typed, delay) {
  await open(name);
  await page.keyboard.type(typed, { delay });
  await sleep(900);
  return snap('b-' + name);
}

// 裸域名长路径快打（delay 0）：全文逐字、无面板、光标在尾
{
  const url = 'example.com/very/long/path_segment_here/another_one_here/more_segments_here/final_part';
  const s = await typeCase('fastbare', url, 0);
  ok('裸域名长 URL 快打全文逐字不重排不丢字',
    s.text === url && s.caretBid === 'b-fastbare' && s.off === url.length,
    JSON.stringify(s));
  ok('裸域名长 URL 打字全程斜杠面板不开', !s.slash, JSON.stringify(s));
}
// 中文前缀 scheme：全文逐字、无面板；Enter 正常分段不执行命令
{
  const url = '链接：https://example.com/very/long/path/todo';
  const s = await typeCase('cjk', url, 10);
  ok('中文前缀 https 长 URL 全文逐字且面板不开',
    s.text === url && !s.slash, JSON.stringify(s));
  await page.keyboard.press('Enter');
  await sleep(900);
  const s2 = await snap('b-cjk');
  ok('中文前缀 URL 后 Enter 只分段（不转 todo、不剥 token）',
    s2.text === url && s2.btype === 'paragraph' && s2.blockCount === 3,
    JSON.stringify(s2));
}
// 裸域名以命令词收尾 + Enter：不执行 code、不插种子
{
  const url = 'see example.com/very/long/path/code';
  const s = await typeCase('bareenter', url, 10);
  ok('裸域名命令词收尾全文逐字且面板不开',
    s.text === url && !s.slash, JSON.stringify(s));
  await page.keyboard.press('Enter');
  await sleep(900);
  const s2 = await snap('b-bareenter');
  ok('裸域名后 Enter 只分段（不套 code、不丢 token）',
    s2.text === url && s2.btype === 'paragraph' && s2.blockCount === 3,
    JSON.stringify(s2));
}
// 对照：空格后 https 长 URL（旧口径已抑制）不回退
{
  const url = 'see https://example.com/very/long/path_segment_here/another_one?query=abc_def#frag-ment end';
  const s = await typeCase('https', url, 5);
  ok('空格后 https 长 URL 全文逐字且面板不开',
    s.text === url && !s.slash, JSON.stringify(s));
}
// 真斜杠查询快打：query 逐字不重排（焦点恢复陈旧守卫锁）
{
  const s = await typeCase('fastslash', '/heading1', 0);
  ok('真斜杠查询快打逐字不重排且面板开',
    s.text === '/heading1' && s.slash && s.off === 9, JSON.stringify(s));
}
// 负对照：真命令照常开面板且选中命中项
{
  const s = await typeCase('legit', '/todo', 10);
  ok('负对照 /todo 面板照常开且选中 todo',
    s.slash && s.selRow === 'todo', JSON.stringify(s));
}
// 负对照：v1.2/todo 非域名（末标签单数字）面板照常开
{
  const s = await typeCase('version', 'v1.2/todo', 10);
  ok('负对照 v1.2/todo 面板照常开（抑制不误伤）',
    s.slash && s.selRow === 'todo', JSON.stringify(s));
}
// IPv4 与 localhost:port 裸路径同抑制
{
  const url = '192.168.0.1:8080/admin/long/path_here';
  const s = await typeCase('ipport', url, 5);
  ok('IPv4:port 长路径全文逐字且面板不开',
    s.text === url && !s.slash, JSON.stringify(s));
  await open('ipport');
  // 同篇续打 localhost 形需新段：尾段打字
  await page.click('[data-bid="tail-ipport"]');
  await sleep(400);
  const url2 = 'localhost:3000/very/long/path_here';
  await page.keyboard.type(url2, { delay: 5 });
  await sleep(900);
  const s2 = await snap('tail-ipport');
  ok('localhost:port 长路径全文逐字且面板不开',
    s2.text === url2 && !s2.slash, JSON.stringify(s2));
}

await browser.close();
if (served) served.server.close();
chk.finish();
