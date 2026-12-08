// 特征探针（Phase 0 线 B）：卡块现行行为护栏（冻结面）。
// 用户 2026-12-07 裁定双端卡块机制已达预期、整体冻结；
// 本探针只锁现行呈现与编辑进出作回归护栏，不断言新行为、
// 不为探针改产品代码。深水面已有 probe_card_menu（菜单/
// 用法：node probe_char_card_guard.mjs [base]
import { chromium } from 'playwright-core';
import { makeChecker, zipStore } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';

const base = process.argv[2] || 'http://localhost:8096/';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });

const chk = makeChecker();
const ok = chk.ok;
const L = chk.L;



const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const PNG = Buffer.from('iVBORw0KGgoAAAANSUhEUgAAAAQAAAAECAYAAACp8Z5+AAAAGklEQVR42mP8z8BQz0BEwMDAwMDEwMDAAAAASUVORK5CYII=', 'base64');
// 夹具形态同 probe_card_menu（卡块节点形单源）。
const FIXTURE = [{
  id: 'cg-main', title: '卡块护栏篇', pinned: false, createdAt: TS, updatedAt: TS,
  doc: [
    para('cg-p1', '首段文字'),
    { id: 'cg-itc', type: 'imgTextCard', attrs: { fileId: 'imgA' }, children: [{ text: '图文说明甲' }] },
    { id: 'cg-img', type: 'image', attrs: { fileId: 'imgB' }, children: [] },
    { id: 'cg-gal', type: 'gallery', attrs: { items: ['g1', 'g2'] }, children: [] },
    { id: 'cg-mus', type: 'musicCard', status: 'ready', url: 'https://music.163.com/song?id=123', meta: { title: '测试歌曲', subtitle: '歌手', source: '网易云音乐' }, children: [{ text: '' }] },
    { id: 'cg-lnk', type: 'link-card', url: 'https://example.com/article', children: [{ text: '' }] },
    { id: 'cg-att', type: 'attachment', fileId: 'attF', status: 'done', image: false, children: [{ text: '' }] },
    { id: 'cg-div', type: 'divider', children: [] },
    para('cg-p2', '尾段文字'),
    para('cg-tail', ''),
  ],
}];
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {
    imgA: { name: 'a.png', type: 'image/png' }, imgB: { name: 'b.png', type: 'image/png' },
    g1: { name: 'g1.png', type: 'image/png' }, g2: { name: 'g2.png', type: 'image/png' },
    attF: { name: '说明.txt', type: 'text/plain' },
  } }) },
  { name: 'attachments/imgA', data: PNG },
  { name: 'attachments/imgB', data: PNG },
  { name: 'attachments/g1', data: PNG },
  { name: 'attachments/g2', data: PNG },
  { name: 'attachments/attF', data: Buffer.from('hello file', 'utf8') },
]);

const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 160)));
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
await page.setInputFiles('#file-import', { name: 'char_card_guard.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 15000 });
await page.click('.backup-modal .backup-btn.secondary');
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
await page.goto(base + '?open=cg-main', { waitUntil: 'load' });
await page.waitForSelector('.editor-body [data-wrapbid]', { timeout: 30000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
await page.waitForTimeout(900);
ok('夹具导入成功', true);

const wrapInfo = (bid) => page.evaluate((b) => {
  const el = document.querySelector(`[data-wrapbid="${b}"]`);
  if (!el) return null;
  const r = el.getBoundingClientRect();
  return {
    wtype: el.dataset.wtype, cls: el.className, h: Math.round(r.height),
    text: (el.textContent || '').slice(0, 60),
    imgs: el.querySelectorAll('img').length,
    hr: !!el.querySelector('hr'),
  };
}, bid);
const wrapCenter = async (bid) => {
  await page.evaluate((b) => document.querySelector(`[data-wrapbid="${b}"]`)?.scrollIntoView({ block: 'center' }), bid);
  await page.waitForTimeout(350);
  return page.evaluate((b) => {
    const r = document.querySelector(`[data-wrapbid="${b}"]`).getBoundingClientRect();
    return { x: r.left + r.width / 2, y: r.top + r.height / 2 };
  }, bid);
};
const menuItems = () => page.evaluate(() => {
  const p = document.querySelector('.card-menu-panel');
  return p ? [...p.querySelectorAll('.menu-item')].map((b) => b.textContent.trim()) : null;
});
const rightClickMenu = async (bid) => {
  const pt = await wrapCenter(bid);
  await page.mouse.click(pt.x, pt.y, { button: 'right' });
  await page.waitForSelector('.card-menu-panel', { timeout: 10000 }).catch(() => {});
  await page.waitForTimeout(500);
  return menuItems();
};

// ---------- 呈现普查：六类卡块 + 分隔线 ----------
const census = [
  ['cg-itc', 'imgTextCard', '图文说明甲'],
  ['cg-img', 'image', null],
  ['cg-gal', 'gallery', null],
  ['cg-mus', 'musicCard', '测试歌曲'],
  ['cg-lnk', 'link-card', null],
  ['cg-att', 'attachment', null],
  ['cg-div', 'divider', null],
];
for (const [bid, wtype, needle] of census) {
  const info = await wrapInfo(bid);
  ok(`卡块呈现 ${wtype}：wrap 在位且可见${needle ? '、关键文本在位' : ''}`,
    !!info && info.wtype === wtype && info.h > 0 && (!needle || info.text.includes(needle)),
    JSON.stringify(info));
}
{
  const gal = await wrapInfo('cg-gal');
  ok('图库呈现：格内图片 2 张', gal?.imgs === 2, JSON.stringify(gal));
  const div = await wrapInfo('cg-div');
  ok('分隔线呈现：hr 节点在位', div?.hr === true, JSON.stringify(div));
}

// ---------- 非编辑态点图文文本区：只选中不开表 ----------
{
  const pt = await page.evaluate(() => {
    const el = document.querySelector('[data-wrapbid="cg-itc"]');
    el.scrollIntoView({ block: 'center' });
    const r = el.getBoundingClientRect();
    return { x: r.left + r.width / 2, y: r.bottom - 18 };
  });
  await page.waitForTimeout(350);
  await page.mouse.click(pt.x, pt.y);
  await page.waitForTimeout(700);
  const info = await wrapInfo('cg-itc');
  const sheet = await page.evaluate(() => !!document.querySelector('.image-text-sheet'));
  ok('非编辑态点图文文本区：只选中（sel 类）不开底表、不入编辑态',
    !!info && info.cls.includes('sel') && !info.cls.includes('card-editing') && !sheet,
    JSON.stringify({ cls: info?.cls, sheet }));
}

// ---------- 菜单编辑入态 → 点卡外退态（图文卡） ----------
{
  const items = await rightClickMenu('cg-itc');
  ok('图文卡右键菜单含编辑+删除', !!items && items.length === 2, JSON.stringify(items));
  await page.evaluate(() => {
    const btn = [...document.querySelectorAll('.card-menu-panel .menu-item')]
      .find((b) => !b.classList.contains('danger'));
    btn?.click();
  });
  await page.waitForTimeout(800);
  let info = await wrapInfo('cg-itc');
  ok('菜单编辑入编辑态（card-editing 类）', !!info && info.cls.includes('card-editing'),
    JSON.stringify(info?.cls));
  await page.evaluate(() => document.querySelector('[data-bid="cg-p2"]')?.scrollIntoView({ block: 'center' }));
  await page.waitForTimeout(300);
  await page.click('[data-bid="cg-p2"]');
  await page.waitForTimeout(800);
  info = await wrapInfo('cg-itc');
  ok('点卡外退出编辑态', !!info && !info.cls.includes('card-editing'), JSON.stringify(info?.cls));
}

// ---------- 图库编辑入态 ----------
{
  const items = await rightClickMenu('cg-gal');
  ok('图库右键菜单含编辑项', !!items && items.length === 2, JSON.stringify(items));
  await page.evaluate(() => {
    const btn = [...document.querySelectorAll('.card-menu-panel .menu-item')]
      .find((b) => !b.classList.contains('danger'));
    btn?.click();
  });
  await page.waitForTimeout(800);
  const info = await wrapInfo('cg-gal');
  ok('图库菜单编辑入编辑态', !!info && info.cls.includes('card-editing'), JSON.stringify(info?.cls));
  await page.keyboard.press('Escape');
  await page.waitForTimeout(500);
}

// ---------- 音乐卡菜单构成（有编辑）→ Esc 关 ----------
{
  const items = await rightClickMenu('cg-mus');
  ok('音乐卡右键菜单含编辑+删除', !!items && items.length === 2, JSON.stringify(items));
  await page.keyboard.press('Escape');
  await page.waitForTimeout(600);
  const after = await menuItems();
  ok('Esc 关闭卡菜单', after === null, JSON.stringify(after));
}

await browser.close();
L(chk.fails === 0 ? 'ALL PASS' : `PROBE FAILURES: ${chk.fails}`);
process.exit(chk.fails === 0 ? 0 : 1);
