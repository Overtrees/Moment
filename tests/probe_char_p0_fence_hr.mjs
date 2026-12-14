// MD 交互链 P0 两件回归探针（fix_md_p0_fence_hr_20261207）。
//
// P0-1 改判（2026-12-14 D 空段原子化，注血统）：空段
//   /code、/mathBlock 不再落围栏骨架源码态（旧口径光标
//   落围栏间空行、首字入围栏、空行回车提交渲染），改产
//   代码/块公式原子+开面板改种子；等价断言：产原子、面
//   板种子、改字未提交不串原子、Enter 提交渲染面、提交
//   后同行续打。手打 ``` 逐行回车拆段、多行粘贴亦拆段
//   （2026-12-14 实测），不成围栏，多行围栏覆盖由存量
//   文档路径守（probe_md_bistate mb-code）。
// 负对照：-- 不触发分割线（保持文本）。

import { baseArg, makeChecker, launchBrowser, mobilePage, waitSplash, zipStore } from './lib/harness.mjs';

const base = baseArg();

const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const memoOf = (id, title, doc) => ({ id, title, pinned: false, createdAt: TS, updatedAt: TS, doc });
const FIXTURE = [
  memoOf('p0-code', 'P0 代码围栏', [para('pc-a', '起始段落'), para('pc-empty', ''), para('pc-tail', '收尾段落')]),
  memoOf('p0-hr', 'P0 分割线', [para('ph-a', '分割线前段'), para('ph-empty', ''), para('ph-tail', '分割线后段')]),
  memoOf('p0-neg', 'P0 负对照', [para('pn-a', '负对照前段'), para('pn-empty', ''), para('pn-tail', '负对照后段')]),
];
const zip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

const browser = await launchBrowser();
const { ctx, page } = await mobilePage(browser, { ctx: { deviceScaleFactor: 2 }, init: ['hint'], pageerror: 'log160' });

await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', { name: 'p0.zip', mimeType: 'application/zip', buffer: zip });
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.secondary');
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 15000 });

const { ok, done } = makeChecker('probe-inline');

const openMemo = async (id) => {
  await page.goto(base + '?open=' + id, { waitUntil: 'load' });
  await page.waitForSelector('.editor-body [data-bid]', { timeout: 15000 });
  await waitSplash(page, { timeout: 10000, polling: null, swallow: false });
  await page.waitForTimeout(600);
};

const clickBid = async (bid) => {
  const r = await page.evaluate((b) => {
    const e = document.querySelector(`[data-bid="${b}"]`);
    if (!e) return null;
    e.scrollIntoView({ block: 'center' });
    const rect = e.getBoundingClientRect();
    return { x: rect.left + 24, y: rect.top + rect.height / 2 };
  }, bid);
  if (!r) throw new Error('块未找到: ' + bid);
  for (let attempt = 0; attempt < 3; attempt++) {
    await page.waitForTimeout(200);
    await page.mouse.click(r.x, r.y);
    await page.waitForTimeout(350);
    const focused = await page.evaluate((b) => {
      const s = getSelection();
      const el = s.anchorNode?.nodeType === 1 ? s.anchorNode : s.anchorNode?.parentElement;
      return el?.closest?.('[data-bid]')?.dataset.bid === b;
    }, bid);
    if (focused) return;
  }
  throw new Error('点击未落焦: ' + bid);
};

// 原子+面板形态状态（D 改判）：原子面清单、面板草稿、
// 是否有源码接管、编辑区全文。
const atomState = () => page.evaluate(() => ({
  atoms: [...document.querySelectorAll('.editor-body span.mn-atom')]
    .map((a) => a.className.replace('mn-atom ', '') + ':' + a.textContent),
  panel: document.querySelector('.mn-atom-editor')?.value ?? null,
  mdsrc: !!document.querySelector('.editor-body [data-btype="mdsrc"]'),
  body: document.querySelector('.editor-body')?.innerText || '',
}));

// 斜杠面板开启偶发竞态（面板重渲夺焦）：逐字输入并
// 等待行出现，失败时倾倒状态再抛（量法定罪留证）。
const slashPick = async (filter, act) => {
  await page.keyboard.type('/');
  await page.waitForSelector('#slash-panel', { timeout: 8000 }).catch(() => {});
  await page.keyboard.type(filter, { delay: 60 });
  try {
    await page.waitForSelector(`#slash-panel [data-act="${act}"]`, { timeout: 8000 });
  } catch (e) {
    console.log('SLASH FAIL STATE', JSON.stringify(await page.evaluate(() => ({
      panel: !!document.querySelector('#slash-panel'),
      acts: [...document.querySelectorAll('#slash-panel [data-act]')].map((x) => x.dataset.act),
      active: document.activeElement?.dataset?.bid || document.activeElement?.tagName,
      body: (document.querySelector('.editor-body')?.innerText || '').slice(0, 80),
    }))));
    throw e;
  }
  await page.click(`#slash-panel [data-act="${act}"]`);
  await page.waitForTimeout(700);
};

const bodyDump = () => page.evaluate(() => ({
  units: [...document.querySelectorAll('.editor-body > *')].map((e) => ({
    cls: String(e.className).slice(0, 28),
    bid: e.getAttribute('data-bid') || e.getAttribute('data-bids') || e.getAttribute('data-wrapbid') || '',
    txt: (e.innerText || '').replace(/\n/g, '/').slice(0, 24),
  })),
  hr: document.querySelectorAll('.editor-body hr').length,
  blkHr: document.querySelectorAll('.editor-body .blk-hr').length,
  divider: document.querySelectorAll('.editor-body [data-btype="divider"], .editor-body [data-wtype="divider"]').length,
  diag: (() => { try { return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]').slice(-6); } catch { return []; } })(),
}));

// ---------- P0-1：/code 空段原子+面板（D 改判） ----------
await openMemo('p0-code');
await clickBid('pc-empty');
await slashPick('code', 'codeBlock');
{
  let st = await atomState();
  ok('P0-1 /code 空段产代码原子+面板种子 code、无围栏骨架',
    st.atoms.some((a) => a.startsWith('mn-atom-code:') && a.endsWith(':code'))
      && st.panel === 'code' && !st.mdsrc,
    JSON.stringify(st));
  await page.keyboard.type('let z = 9;');
  await page.waitForTimeout(500);
  st = await atomState();
  ok('P0-1 面板改字未提交：草稿在面板、原子仍种子',
    st.panel === 'let z = 9;'
      && st.atoms.some((a) => a.startsWith('mn-atom-code:') && a.endsWith(':code')),
    JSON.stringify(st));
  await page.keyboard.press('Enter');
  await page.waitForTimeout(700);
  st = await atomState();
  ok('P0-1 Enter 提交：渲染面代码原子含正文、面板关闭、无源码接管',
    st.atoms.some((a) => a.startsWith('mn-atom-code:') && a.includes('let z = 9;'))
      && st.panel === null && !st.mdsrc,
    JSON.stringify(st));
  // 提交后光标落原子后：同行续打不串入原子、不丢字
  await page.keyboard.type('续打');
  await page.waitForTimeout(600);
  st = await atomState();
  ok('P0-1 提交后同行续打、原子正文保真',
    st.body.includes('续打')
      && st.atoms.some((a) => a.startsWith('mn-atom-code:') && a.includes('let z = 9;') && !a.includes('续打')),
    JSON.stringify(st));
  // 同机制泛化：/mathBlock 空段同产块公式原子+面板
  await clickBid('pc-tail');
  await page.keyboard.press('End');
  await page.keyboard.press('Enter');
  await page.waitForTimeout(500);
  await slashPick('math', 'mathBlock');
  st = await atomState();
  ok('P0-1 同机制：/mathBlock 空段产块公式原子+面板种子 x、无 $$ 骨架',
    st.atoms.some((a) => a.startsWith('mn-atom-math:') && a.endsWith(':x'))
      && st.panel === 'x' && !st.mdsrc,
    JSON.stringify(st));
  await page.keyboard.type('E=mc^2');
  await page.waitForTimeout(500);
  st = await atomState();
  ok('P0-1 同机制：面板改字未提交、原子仍种子',
    st.panel === 'E=mc^2'
      && st.atoms.some((a) => a.startsWith('mn-atom-math:') && a.endsWith(':x')),
    JSON.stringify(st));
  await page.keyboard.press('Enter');
  await page.waitForTimeout(700);
  st = await atomState();
  ok('P0-1 同机制：Enter 提交渲染面含公式、面板关闭',
    st.atoms.some((a) => a.startsWith('mn-atom-math:') && a.includes('E=mc^2'))
      && st.panel === null && !st.mdsrc,
    JSON.stringify(st));
  await page.keyboard.type('续打');
  await page.waitForTimeout(600);
  st = await atomState();
  ok('P0-1 同机制：提交后同行续打、公式保真',
    st.body.includes('续打')
      && st.atoms.some((a) => a.startsWith('mn-atom-math:') && a.includes('E=mc^2') && !a.includes('续打')),
    JSON.stringify(st));
}

// ---------- P0-2：输入 --- 出分割线 ----------
await openMemo('p0-hr');
await clickBid('ph-empty');
await page.keyboard.type('---');
await page.waitForTimeout(900);
{
  const d = await bodyDump();
  ok('P0-2 输入 --- 后有可见分割线节点（hr）', d.hr >= 1, JSON.stringify(d.units));
  const texts = d.units.map((u) => u.txt).join('|');
  ok('P0-2 前后段内容不丢', texts.includes('分割线前段') && texts.includes('分割线后段'), texts);
  // 焦点须落在分割线后的可编辑段（非前段、非 BODY）：
  // 续打不得串入前段、不得丢字。
  const selBid = await page.evaluate(() => {
    const s = getSelection();
    const el = s.anchorNode?.nodeType === 1 ? s.anchorNode : s.anchorNode?.parentElement;
    return el?.closest?.('[data-bid]')?.dataset.bid || null;
  });
  ok('P0-2 焦点落在分割线后可编辑段', !!selBid && selBid !== 'ph-a' && selBid !== 'ph-empty', JSON.stringify(selBid));
  await page.keyboard.type('续打');
  await page.waitForTimeout(600);
  const after = await page.evaluate(() => ({
    a: document.querySelector('[data-bid="ph-a"]')?.innerText || '',
    tail: document.querySelector('[data-bid="ph-tail"]')?.innerText || '',
    body: document.querySelector('.editor-body')?.innerText || '',
  }));
  ok('P0-2 续打不串入前段、不丢字', after.a === '分割线前段' && after.body.includes('续打'), JSON.stringify(after));
}

// ---------- 负对照 ----------
await openMemo('p0-neg');
await clickBid('pn-empty');
await page.keyboard.type('--');
await page.waitForTimeout(700);
{
  const d = await bodyDump();
  const txt = await page.evaluate(() => document.querySelector('[data-bid="pn-empty"]')?.innerText || '');
  ok('负对照：-- 不触发分割线、文本保留', d.hr === 0 && txt.includes('--'), JSON.stringify({ hr: d.hr, txt }));
  // 补第三个 - 后应成线（与 P0-2 同路，防「永不触发」式假绿）
  await page.keyboard.type('-');
  await page.waitForTimeout(900);
  const d2 = await bodyDump();
  ok('负对照续：补齐 --- 后成线', d2.hr >= 1, JSON.stringify(d2.units));
}

await browser.close();
done('ALL PASS', (f) => `FAILURES: ${f}`);
