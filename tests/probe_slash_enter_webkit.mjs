// 探针（fix_slash_enter_webkit_20261208）：WebKit 合成
// insertText 含 \n 同步派发 insertParagraph 重入
// mdEnterKey 递归爆栈（真机：列表回车「-」行暴增整屏、
// Maximum call stack at mdEnterKey）行为锁。WebKit 引擎
// 主跑（真机同核），Chromium 同断言回归。
// 覆盖：列表非空项回车恰续一项、再续、空项回车删行提交
// 转渲染；斜杠标题1 骨架打字回车转渲染；源码态多行粘贴
// 不爆栈逐行落；斜杠公式块空段原子+面板 Enter 提交（④
// 改判，见节内血统）；全程零 pageerror。
// 用法：node probe_slash_enter_webkit.mjs [base] [webkit|chromium]
import { webkit, chromium } from 'playwright-core';
import { makeChecker, zipStore } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';

const base = process.argv[2] || 'http://localhost:8096/';
const engine = process.argv[3] || 'webkit';
const browser = engine === 'chromium'
  ? await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] })
  : await webkit.launch();
const chk = makeChecker();
const ok = chk.ok;

const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const memoOf = (id, doc) => ({ id, title: id, pinned: false, createdAt: TS, updatedAt: TS, doc });
const FIXTURE = [
  memoOf('se-list', [para('se-list-a', '- 甲'), para('se-list-tail', '')]),
  memoOf('se-head', [para('se-head-label', '标签段'), para('se-head-tail', '')]),
  memoOf('se-formula', [para('se-formula-a', '$x$ 与 $y'), para('se-formula-tail', '')]),
  memoOf('se-paste', [para('se-paste-a', '- 甲'), para('se-paste-tail', '')]),
];
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
let pageErrors = 0;
page.on('pageerror', (e) => { pageErrors++; console.log('PAGEERROR', String(e).slice(0, 160)); });
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
await page.setInputFiles('#file-import', { name: 'slash_enter.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 15000 });
// WebKit 无痕横幅可能拦截点按，JS click 直达（行为等价）
await page.$eval('.backup-modal .backup-btn.secondary', (e) => e.click());
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
ok('夹具导入成功', true);

const openMemo = async (id) => {
  await page.goto(base + '?open=' + id, { waitUntil: 'load' });
  await page.waitForSelector('.editor-body [data-bid]', { timeout: 30000 });
  await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
  await page.waitForTimeout(700);
};
const srcText = () => page.evaluate(() => {
  const el = document.querySelector('.editor-body [data-btype="mdsrc"]');
  return el ? el.innerText.replace(/\u200b/g, '').replace(/ /g, ' ').replace(/\n$/, '') : null;
});
const enterSource = async (bid) => {
  await page.evaluate((b) => {
    const h = [...document.querySelectorAll('.editor-body .md-hit')]
      .find((e) => (e.dataset.bids || '').split(',').includes(b));
    if (h) h.click();
  }, bid);
  await page.waitForSelector('.editor-body [data-btype="mdsrc"]', { timeout: 10000 });
  await page.waitForTimeout(500);
  await page.keyboard.press('End');
};

// ① 列表续项：恰一项、不暴增、不爆栈
await openMemo('se-list');
await enterSource('se-list-a');
ok('列表进源码态', (await srcText()) === '- 甲', await srcText());
await page.keyboard.press('Enter');
await page.waitForTimeout(800);
let t = await srcText();
ok('回车恰续一项', t === '- 甲\n- ', JSON.stringify(t));
await page.keyboard.type('乙');
await page.waitForTimeout(400);
await page.keyboard.press('Enter');
await page.waitForTimeout(800);
t = await srcText();
ok('再回车恰续第三项', t === '- 甲\n- 乙\n- ', JSON.stringify(t));
// 空项回车：删空项提交转渲染
await page.keyboard.press('Enter');
await page.waitForTimeout(1000);
t = await srcText();
const hit = await page.evaluate(() => [...document.querySelectorAll('.editor-body .md-hit')]
  .some((e) => (e.dataset.bids || '').split(',').includes('se-list-a')));
ok('空项回车提交转渲染', t === null && hit, `src=${JSON.stringify(t)} hit=${hit}`);

// ② 斜杠标题1：骨架打字、回车转渲染（双态口径）
await openMemo('se-head');
await page.click('[data-bid="se-head-label"]');
await page.waitForTimeout(400);
await page.keyboard.press('End');
await page.keyboard.press('Enter');
await page.waitForTimeout(600);
await page.keyboard.type('/');
await page.waitForSelector('#slash-panel .slash-row[data-act="heading1"]', { timeout: 10000 });
await page.click('#slash-panel .slash-row[data-act="heading1"]');
await page.waitForTimeout(800);
t = await srcText();
ok('选标题1落骨架源码态', t !== null && t.startsWith('#'), JSON.stringify(t));
await page.keyboard.type('题');
await page.waitForTimeout(500);
t = await srcText();
ok('补字在源码态', t === '# 题', JSON.stringify(t));
await page.keyboard.press('Enter');
await page.waitForTimeout(1000);
t = await srcText();
const headHit = await page.evaluate(() => [...document.querySelectorAll('.editor-body .md-hit')]
  .some((e) => (e.textContent || '').includes('题')));
ok('回车转渲染标题', t === null && headHit, `src=${JSON.stringify(t)} hit=${headHit}`);

// ③ 源码态多行粘贴：不爆栈、逐行落
await openMemo('se-paste');
await enterSource('se-paste-a');
await page.evaluate(() => {
  const el = document.querySelector('[data-btype="mdsrc"]');
  const dt = new DataTransfer();
  dt.setData('text/plain', '乙\n- 丙');
  el.dispatchEvent(new ClipboardEvent('paste', { bubbles: true, cancelable: true, clipboardData: dt }));
});
await page.waitForTimeout(1000);
t = await srcText();
ok('多行粘贴逐行落', t === '- 甲乙\n- 丙', JSON.stringify(t));

// ④ 公式改判（2026-12-14 D 空段原子化，注血统）：空段
// 斜杠公式块不再落 $$ 围栏源码态（旧口径输入→回车续
// 行→空行回车渲染），改产块公式原子+开面板改种子；
// 等价断言：产原子、面板种子、改字未提交、Enter 提交
// 渲染面、提交后同行续打+回车下行不爆栈。行内公式段
// 源码态同规不变（下）。
await openMemo('se-head');
await page.click('[data-bid="se-head-label"]');
await page.waitForTimeout(400);
await page.keyboard.press('End');
await page.keyboard.press('Enter');
await page.waitForTimeout(600);
await page.keyboard.type('/');
await page.waitForSelector('#slash-panel .slash-row[data-act="mathBlock"]', { timeout: 10000 });
await page.click('#slash-panel .slash-row[data-act="mathBlock"]');
await page.waitForTimeout(800);
const atomState = () => page.evaluate(() => ({
  atoms: [...document.querySelectorAll('.editor-body span.mn-atom')]
    .map((a) => a.className.replace('mn-atom ', '') + ':' + a.textContent),
  panel: document.querySelector('.mn-atom-editor')?.value ?? null,
  mdsrc: !!document.querySelector('.editor-body [data-btype="mdsrc"]'),
  body: document.querySelector('.editor-body')?.innerText || '',
}));
let st = await atomState();
ok('选公式块空段产块公式原子+面板种子 x、无围栏源码态',
  st.atoms.some((a) => a.startsWith('mn-atom-math:') && a.endsWith(':x'))
    && st.panel === 'x' && !st.mdsrc,
  JSON.stringify(st));
await page.keyboard.type('E=mc^2');
await page.waitForTimeout(500);
st = await atomState();
ok('公式面板改字未提交：草稿在面板、原子仍种子',
  st.panel === 'E=mc^2'
    && st.atoms.some((a) => a.startsWith('mn-atom-math:') && a.endsWith(':x')),
  JSON.stringify(st));
await page.keyboard.press('Enter');
await page.waitForTimeout(800);
st = await atomState();
ok('公式 Enter 提交：渲染面含公式、面板关闭、无源码接管',
  st.atoms.some((a) => a.startsWith('mn-atom-math:') && a.includes('E=mc^2'))
    && st.panel === null && !st.mdsrc,
  JSON.stringify(st));
// 提交后光标落原子后：同行续打、回车下行续打不爆栈
await page.keyboard.type('续打');
await page.waitForTimeout(500);
await page.keyboard.press('Enter');
await page.waitForTimeout(600);
await page.keyboard.type('下行');
await page.waitForTimeout(500);
st = await atomState();
ok('公式提交后同行续打+回车下行、公式保真',
  st.body.includes('续打') && st.body.includes('下行')
    && st.atoms.some((a) => a.startsWith('mn-atom-math:') && a.includes('E=mc^2') && !a.includes('续打')),
  JSON.stringify(st));
await openMemo('se-formula');
await enterSource('se-formula-a');
await page.keyboard.press('Enter');
await page.waitForTimeout(800);
t = await srcText();
ok('行内公式段回车续行', t !== null && t.startsWith('$x$'), JSON.stringify(t));
await page.keyboard.press('Enter');
await page.waitForTimeout(1000);
t = await srcText();
ok('行内公式段空行回车提交', t === null, JSON.stringify(t));

ok('全程零 pageerror（无爆栈）', pageErrors === 0, `errors=${pageErrors}`);
await browser.close();
chk.finish();
