// 探针（feat_web_find + feat_web_theme_toggle，
// 2026-12-26 内置浏览器实跑两缺口根治）：
// A 页内查找：更多菜单「查找」行在位点开、Cmd+F
// 唤起、输入命中计数 n/m（大小写不敏感）、Custom
// Highlight 高亮在位、上/下跳计数与滚动、Esc 关
// 清高亮；负对照：首页 Cmd+F 不唤起查找栏（不劫
// 持编辑页外其他面）、无命中 0/0。
// B 外观三档：系统深色下跟随=深、强制浅=浅、强
// 制深=深、回跟随=深（computed --primary-bg 逐值
// 认 tokens 单源浅/深值）、localStorage 持久重载
// 保持；负对照：强制浅时系统深色不盖回。
// 证据层：Playwright 设备模拟本地 dist，非真机。
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { launchBrowser, makeChecker, serveArg, zipStore, sleep, diagHas } from './lib/harness.mjs';

const chk = makeChecker('plain'); const ok = chk.ok;
const { base, server } = await serveArg();
const browser = await launchBrowser();

const filler = (i) => ({
  id: `find1-f${i}`, type: 'paragraph',
  children: [{ text: `填充段 ${i}，撑高正文使命中跳转产生可测滚动位移。`.repeat(2) }],
});
const memo = {
  id: 'find1', title: '查找夹具',
  doc: [
    { id: 'find1-a', type: 'paragraph', children: [{ text: 'Alpha 开头命中' }] },
    ...Array.from({ length: 30 }, (_, i) => filler(i)),
    { id: 'find1-b', type: 'paragraph', children: [{ text: '中间 alpha 命中' }] },
    ...Array.from({ length: 30 }, (_, i) => filler(30 + i)),
    { id: 'find1-c', type: 'paragraph', children: [{ text: '末尾 ALPHA 命中' }] },
    { id: 'find1-tail', type: 'paragraph', children: [{ text: '' }] },
  ],
  createdAt: '2026-12-26T00:00:00.000Z', updatedAt: '2026-12-26T00:00:00.000Z',
};
const zipPath = path.join(fs.mkdtempSync(path.join(os.homedir(), '.cache/mn-find-')), 'fixture.zip');
fs.writeFileSync(zipPath, zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: '2026-12-26T00:00:00.000Z', memos: [memo] }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]));

const ctx = await browser.newContext({
  viewport: { width: 393, height: 852 }, hasTouch: true, colorScheme: 'dark',
});
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
const errors = [];
page.on('pageerror', (e) => errors.push(String(e)));
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card, h1.page-title', { timeout: 30000 });
await sleep(800);

// ---------- B 外观三档（系统深色） ----------
const themeState = () => page.evaluate(() => ({
  attr: document.documentElement.getAttribute('data-theme'),
  stored: localStorage.getItem('moment_theme_v1'),
  primaryBg: getComputedStyle(document.documentElement).getPropertyValue('--primary-bg').trim().toLowerCase(),
  bodyBg: getComputedStyle(document.body).backgroundColor,
  sel: document.querySelector('[data-theme-pref].sel')?.dataset.themePref || null,
}));
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('[data-theme-pref="light"]', { timeout: 15000 });
await sleep(600);
let ts = await themeState();
ok('theme system follows dark', ts.attr === null && ts.primaryBg === '#000000' && ts.sel === 'system', JSON.stringify(ts));
await page.click('[data-theme-pref="light"]');
await sleep(500);
ts = await themeState();
ok('theme forced light overrides system dark', ts.attr === 'light' && ts.stored === 'light' && ts.primaryBg === '#dae3f0' && ts.sel === 'light', JSON.stringify(ts));
await page.click('[data-theme-pref="dark"]');
await sleep(500);
ts = await themeState();
ok('theme forced dark', ts.attr === 'dark' && ts.stored === 'dark' && ts.primaryBg === '#000000' && ts.sel === 'dark', JSON.stringify(ts));
await page.click('[data-theme-pref="system"]');
await sleep(500);
ts = await themeState();
ok('theme back to system dark', ts.attr === null && ts.stored === 'system' && ts.primaryBg === '#000000', JSON.stringify(ts));
await page.click('[data-theme-pref="light"]');
await sleep(500);
await page.reload({ waitUntil: 'load' });
await page.waitForSelector('h1.page-title', { timeout: 30000 });
await sleep(800);
ts = await themeState();
ok('theme persists across reload', ts.attr === 'light' && ts.stored === 'light' && ts.primaryBg === '#dae3f0', JSON.stringify(ts));

// ---------- 导入夹具 ----------
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
await page.setInputFiles('#file-import', zipPath);
await page.waitForSelector('.backup-modal', { timeout: 15000 });
await page.click('.backup-modal .backup-btn.danger:has-text("替换导入")');
await page.waitForFunction(
  () => document.querySelector('.backup-toast')?.innerText.includes('已导入'),
  { timeout: 60000 },
);
ok('fixture imported via danger replace', true);
await page.goto(base + '?open=find1', { waitUntil: 'load' });
await page.waitForSelector('.editor-body [data-bid]', { timeout: 30000 });
await sleep(1200);

// ---------- A 菜单行唤起 ----------
await page.click('.editor-fab.right');
await page.waitForSelector('.editor-menu-panel', { timeout: 15000 });
await sleep(600);
const menuText = await page.$eval('.editor-menu-panel', (e) => e.innerText);
ok('find menu row present', menuText.includes('查找') && menuText.includes('Cmd+F'), menuText.replace(/\n/g, '/'));
await page.click('.editor-menu-panel .menu-item:has-text("查找")');
await page.waitForSelector('.editor-find-bar', { timeout: 15000 });
await sleep(500);
ok('find bar opens from menu', true);
const focused = await page.evaluate(() => document.activeElement?.className || '');
ok('find input focused', String(focused).includes('editor-find-input'), focused);

// 输入命中：大小写不敏感 3 处
await page.keyboard.type('alpha');
await page.waitForFunction(
  () => document.querySelector('.editor-find-count')?.textContent.trim() === '1/3',
  { timeout: 15000 },
);
ok('find count case-insensitive 1/3', true);
const hl = await page.evaluate(() => ({
  all: CSS.highlights?.get('mn-find')?.size ?? -1,
  cur: CSS.highlights?.get('mn-find-current')?.size ?? -1,
}));
ok('find highlights present', hl.all === 3 && hl.cur === 1, JSON.stringify(hl));
ok('find diag decision line', await diagHas(page, 'find n=1/3'));

// 下一个：计数 2/3 + 滚动位移
const y0 = await page.evaluate(() => window.scrollY);
await page.click('.editor-find-btn[aria-label="下一个"]');
await page.waitForFunction(
  () => document.querySelector('.editor-find-count')?.textContent.trim() === '2/3',
  { timeout: 15000 },
);
await sleep(900);
const y1 = await page.evaluate(() => window.scrollY);
ok('find next 2/3 and scrolls', y1 > y0 + 100, `y ${y0}->${y1}`);
// 上一个回 1/3
await page.click('.editor-find-btn[aria-label="上一个"]');
await page.waitForFunction(
  () => document.querySelector('.editor-find-count')?.textContent.trim() === '1/3',
  { timeout: 15000 },
);
ok('find prev back to 1/3', true);
// 重开恢复（2026-12-27 云端实跑：Esc 后 Ctrl+F 重开
// 计数保留、高亮未恢复）：步进到 2/3 后 Esc 关、
// Meta+F 重开，计数序位与高亮须同恢复。
await page.click('.editor-find-btn[aria-label="下一个"]');
await page.waitForFunction(
  () => document.querySelector('.editor-find-count')?.textContent.trim() === '2/3',
  { timeout: 15000 },
);
await page.keyboard.press('Escape');
await page.waitForFunction(() => !document.querySelector('.editor-find-bar'), { timeout: 15000 });
await page.keyboard.press('Meta+f');
await page.waitForSelector('.editor-find-bar', { timeout: 15000 });
await page.waitForFunction(
  () => (CSS.highlights?.get('mn-find')?.size ?? 0) === 3
    && document.querySelector('.editor-find-count')?.textContent.trim() === '2/3',
  { timeout: 15000 },
);
const hlReopen = await page.evaluate(() => ({
  all: CSS.highlights?.get('mn-find')?.size ?? -1,
  cur: CSS.highlights?.get('mn-find-current')?.size ?? -1,
  count: document.querySelector('.editor-find-count')?.textContent.trim(),
}));
ok('find reopen restores highlights and count', hlReopen.all === 3 && hlReopen.cur === 1 && hlReopen.count === '2/3', JSON.stringify(hlReopen));
// 常驻横幅避让（同批云端实跑：备用存储横幅常驻底部
// 完全遮挡查找栏上/下/关闭钮）：注入同类横幅触发
// 量测单源，查找栏须整体位于横幅顶上方且钮可命中
// 实点；负对照：横幅撤场后查找栏回落底槽。
await page.evaluate(() => {
  const d = document.createElement('div');
  d.className = 'storage-readonly-banner';
  d.id = 'probe-fake-banner';
  d.textContent = '本地数据库暂时不可用，已切换到备用存储，本次修改会正常保存，下次启动将自动恢复。';
  document.body.appendChild(d);
});
await page.waitForFunction(() => document.body.classList.contains('mn-banner-present'), { timeout: 15000 });
await sleep(400);
const geo = await page.evaluate(() => {
  const bar = document.querySelector('.editor-find-bar').getBoundingClientRect();
  const ban = document.querySelector('#probe-fake-banner').getBoundingClientRect();
  const btn = document.querySelector('.editor-find-btn[aria-label="下一个"]');
  const br = btn.getBoundingClientRect();
  const hit = document.elementFromPoint(br.left + br.width / 2, br.top + br.height / 2);
  return { barBottom: bar.bottom, banTop: ban.top, hitBtn: !!hit?.closest('.editor-find-btn') };
});
ok('find bar above resident banner and buttons hittable', geo.barBottom <= geo.banTop - 4 && geo.hitBtn, JSON.stringify(geo));
await page.click('.editor-find-btn[aria-label="下一个"]');
await page.waitForFunction(
  () => document.querySelector('.editor-find-count')?.textContent.trim() === '3/3',
  { timeout: 15000 },
);
ok('find next clickable with banner present', true);
await page.evaluate(() => document.querySelector('#probe-fake-banner')?.remove());
await page.waitForFunction(() => !document.body.classList.contains('mn-banner-present'), { timeout: 15000 });
await sleep(400);
const barBottomGap = await page.evaluate(() => window.innerHeight - document.querySelector('.editor-find-bar').getBoundingClientRect().bottom);
ok('find bar returns after banner leaves', barBottomGap >= 8 && barBottomGap <= 24, String(barBottomGap));
// 无命中负对照 0/0
await page.fill('.editor-find-input', '不存在的词zzz');
await page.waitForFunction(
  () => document.querySelector('.editor-find-count')?.textContent.trim() === '0/0',
  { timeout: 15000 },
);
ok('find no match 0/0', true);
// Esc 关 + 清高亮
await page.keyboard.press('Escape');
await page.waitForFunction(() => !document.querySelector('.editor-find-bar'), { timeout: 15000 });
const hlAfter = await page.evaluate(() => ({
  all: CSS.highlights?.get('mn-find')?.size ?? 0,
  cur: CSS.highlights?.get('mn-find-current')?.size ?? 0,
}));
ok('find esc closes and clears highlights', hlAfter.all === 0 && hlAfter.cur === 0, JSON.stringify(hlAfter));

// Cmd+F 唤起
await page.keyboard.press('Meta+f');
await page.waitForSelector('.editor-find-bar', { timeout: 15000 });
ok('find cmd+f opens bar', true);
await page.keyboard.press('Escape');
await page.waitForFunction(() => !document.querySelector('.editor-find-bar'), { timeout: 15000 });

// 负对照：回首页 Cmd+F 不唤起（不劫持其他面）
await page.click('.editor-fab.left');
await page.waitForSelector('h1.page-title', { timeout: 30000 });
await sleep(1000);
await page.keyboard.press('Meta+f');
await sleep(700);
const homeBar = await page.evaluate(() => !!document.querySelector('.editor-find-bar'));
ok('find cmd+f not hijacked on home', homeBar === false);

ok('no page errors', errors.length === 0, errors.join(' | ').slice(0, 200));
console.log(`FIND-THEME PROBE ${chk.pass}/${chk.total} PASS`);
await browser.close();
if (server) server.close();
process.exit(chk.fails ? 1 : 0);
