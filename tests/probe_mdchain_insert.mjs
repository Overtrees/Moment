// 审计探针（MD 全链线1 插入段）：斜杠菜单全部 MD 项逐一
// 插入，核骨架形态/光标落点/间距几何/Diag 决策行。
// 用法：node probe_mdchain_insert.mjs [base] [webkit|chromium]
import { webkit, chromium } from 'playwright-core';
import { makeChecker, zipStore } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';

const base = process.argv[2] || 'http://localhost:8097/';
const engine = process.argv[3] || 'webkit';
const browser = engine === 'chromium'
  ? await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] })
  : await webkit.launch();
const chk = makeChecker();
const ok = chk.ok;
const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const ACTS = (process.env.ACTS ? process.env.ACTS.split(',') : ['heading1','heading2','heading3','paragraph','quote','todo',
  'divider','bold','italic','highlight','hashtag','codeBlock','bulletList',
  'numberList','callout','link','code','strikethrough','formula','mathBlock']);
const FIXTURE = ACTS.map((a) => ({
  id: 'mc-' + a + 'x', title: 'mc-' + a + 'x', pinned: false,
  createdAt: TS, updatedAt: TS,
  doc: [para('mc-' + a + 'x-label', '标签段'), para('mc-' + a + 'x-tail', '')],
}));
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
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
await page.setInputFiles('#file-import', { name: 'mc.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 15000 });
await page.$eval('.backup-modal .backup-btn.secondary', (e) => e.click());
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
ok('夹具导入成功', true);

const snap = () => page.evaluate(() => {
  const el = document.querySelector('.editor-body [data-btype="mdsrc"]');
  const active = document.activeElement;
  const sel = getSelection();
  let caret = null;
  if (sel && sel.rangeCount) {
    const r0 = sel.getRangeAt(0);
    const probe = r0.cloneRange();
    try {
      if (probe.endContainer.nodeType === 3) {
        probe.setEnd(probe.endContainer, Math.min(probe.endOffset + 1, probe.endContainer.length));
      } else {
        const nxt = probe.endContainer.childNodes[probe.endOffset];
        if (nxt && nxt.nodeType === 3) { probe.setStart(nxt, 0); probe.setEnd(nxt, 1); }
        else if (nxt) probe.selectNodeContents(nxt);
      }
    } catch {}
    const cr = probe.getBoundingClientRect();
    caret = { x: Math.round(cr.x), y: Math.round(cr.y), off: r0.startOffset,
      node: r0.startContainer.nodeType === 3 ? r0.startContainer.textContent : r0.startContainer.nodeName };
  }
  let diag = [];
  try { diag = JSON.parse(localStorage.getItem('moment_diag_v1') || '[]').slice(-6); } catch {}
  const body = document.querySelector('.editor-body');
  return {
    src: el ? el.innerText.replace(/ /g, ' ').replace(/\n$/, '') : null,
    cls: el ? el.className : null,
    rect: el ? (() => { const r = el.getBoundingClientRect();
      return { x: Math.round(r.x), y: Math.round(r.y), w: Math.round(r.width), h: Math.round(r.height) }; })() : null,
    activeBid: active?.dataset?.bid || null,
    activeText: active ? (active.innerText || '').replace(/\n$/, '') : null,
    caret,
    selText: sel && sel.rangeCount ? sel.getRangeAt(0).toString() : null,
    hits: [...document.querySelectorAll('.editor-body .md-hit')].map((e) => e.textContent.trim().slice(0, 20)),
    panel: document.querySelector('.mn-atom-editor')?.value ?? null,
    atoms: [...document.querySelectorAll('.editor-body span.mn-atom')].map((e) => {
      try { return JSON.parse(e.getAttribute('data-mn-atom')).type; } catch (_) { return '?'; }
    }),
    links: [...document.querySelectorAll('.editor-body a')].map((a) => a.getAttribute('href')),
    hr: !!document.querySelector('.editor-body hr'),
    bodyText: body ? body.innerText.replace(/\n+/g, '|').slice(0, 120) : null,
    diag,
    overlays: [...document.querySelectorAll('[class*=modal],[class*=sheet],[class*=link],[class*=form]')].map(e=>e.className+':'+(e.innerText||'').slice(0,60)).slice(0,6),
  };
});

for (const act of ACTS) {
  await page.goto(base + '?open=mc-' + act + 'x', { waitUntil: 'load' });
  await page.waitForSelector(`[data-bid="mc-${act}x-label"]`, { timeout: 30000 });
  await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
  await page.waitForTimeout(700);
  await page.click(`[data-bid="mc-${act}x-label"]`);
  await page.waitForTimeout(400);
  await page.keyboard.press('End');
  await page.keyboard.press('Enter');
  await page.waitForTimeout(600);
  await page.keyboard.type('/');
  const row = `#slash-panel .slash-row[data-act="${act}"]`;
  try {
    await page.waitForSelector(row, { timeout: 8000 });
  } catch {
    console.log('ACT', act, 'NO-ROW');
    ok(act + ' 菜单行存在', false);
    continue;
  }
  await page.click(row);
  await page.waitForTimeout(900);
  const s1 = await snap();
  console.log('ACT', act, JSON.stringify(s1));
  if (act === 'quote') ok('空段引用即产原子开面板（无中途跳变）',
    s1.atoms.includes('quote') && s1.panel !== null && !s1.src, JSON.stringify({ atoms: s1.atoms, panel: s1.panel }));
  if (act === 'codeBlock') ok('空段代码即产原子开面板',
    s1.atoms.includes('codeBlock') && s1.panel !== null && !s1.src, JSON.stringify({ atoms: s1.atoms, panel: s1.panel }));
  if (act === 'divider') ok('分隔线选即渲染 hr+尾随段', s1.hr, JSON.stringify(s1.bodyText));
  if (act === 'link') {
    ok('链接弹表单', (s1.overlays||[]).some((o) => o.startsWith('slash-link-form')), JSON.stringify(s1.overlays));
    await page.fill('.slash-link-input', 'https://example.com');
    await page.click('.slash-link-submit');
    await page.waitForTimeout(800);
    const s3 = await snap();
    console.log('ACT-LINK-DONE', JSON.stringify({ src: s3.src, bodyText: s3.bodyText, hits: s3.hits }));
    ok('链接插入落正文', (s3.bodyText||'').includes('链接文字') && s3.links.includes('https://example.com'), s3.bodyText);
  }
  const INLINE_SEED = ['bold','italic','highlight','code','strikethrough','hashtag'];
  if (INLINE_SEED.includes(act)) {
    ok(act + ' 种子插入后选中（打字替换）', s1.selText === '文字', JSON.stringify(s1.selText));
  }
  // 补打一字核落点（link 可能弹表单，跳过打字）
  if (act !== 'link') {
    await page.keyboard.type('X');
    await page.waitForTimeout(500);
    const s2 = await snap();
    console.log('ACT-TYPE', act, JSON.stringify({ src: s2.src, cls: s2.cls, rect: s2.rect, activeText: s2.activeText, caret: s2.caret, bodyText: s2.bodyText }));
    if (INLINE_SEED.includes(act)) {
      ok(act + ' 打字替换种子（无文字X残留）',
        !(s2.bodyText||'').includes('文字') && (s2.bodyText||'').includes('X'),
        s2.bodyText);
    }
  }
}
ok('全程零 pageerror', pageErrors === 0, `errors=${pageErrors}`);
await browser.close();
chk.finish();
