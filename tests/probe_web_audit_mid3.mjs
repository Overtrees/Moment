// 探针：体检修复线2 Web 中三项之②③（2026-12-11）
// ②长键值 chip（合法上限 45 字）窄屏横溢裁切：封顶
//   面内折行，scrollWidth 不超视口、全文在面内；
//   负对照短 chip 恒单行不折。
// ③原子子编辑裸 textarea：补标题+取消/保存双钮
//   （触屏取消路径）、浮层几何钳入视口；取消/Esc
//   原文不变、保存落新文（行为锁带负对照）。
// ①表格宽屏失焦提交由 probe_table_enter_chip 锁。
import { serveArg, makeChecker, launchBrowser, mobilePage, waitSplash, zipStore } from './lib/harness.mjs';
const { base, server } = await serveArg();
const browser = await launchBrowser();
const { ok, finish } = makeChecker();
const ts = new Date().toISOString();
const para = (id, children) => ({ id, type: 'paragraph', children });
const LONG_KV = '参数甲 12345 · 参数乙 67890 · 参数丙 12345 · 参数丁 67890';
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: ts, memos: [
    { id: 'mid3-1', title: '体检中三项', pinned: false, createdAt: ts, updatedAt: ts, doc: [
      para('p-kv', [{ text: '参数表 `' + LONG_KV + '` 完' }]),
      para('p-kv-short', [{ text: '短表 `宽 466 · 高 678` 完' }]),
      para('p-atom', [
        { text: '前文填充前文填充前文填充前文' },
        { type: 'callout', id: 'a1', calloutType: 'note', children: [{ text: '标注丁' }] },
        { text: '尾文' },
      ]),
      para('p-tail', [{ text: '' }]),
    ] },
  ], avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);
const { page } = await mobilePage(browser, { init: [() => { try { localStorage.setItem('moment_hint_editor_v1', '1'); } catch (e) {} }] });
let pageErrors = 0;
page.on('pageerror', (e) => {
  if (String(e).includes('ipapi.co')) return;
  pageErrors++; console.log('PAGEERROR', String(e).slice(0, 160));
});
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', { name: 'mid3.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
await page.goto(base + '?open=mid3-1', { waitUntil: 'load' });
await page.waitForFunction(() => document.querySelector('code.mn-kv-chip'), null, { timeout: 20000 });
await waitSplash(page, { anim: true });

// ② 长 chip 封顶折行 + 短 chip 负对照
const kv = await page.evaluate(() => {
  const chips = [...document.querySelectorAll('code.mn-kv-chip')];
  const box = (el) => { const b = el.getBoundingClientRect();
    return { left: b.left, right: b.right, w: b.width, h: b.height, text: el.textContent }; };
  return {
    n: chips.length,
    long: chips[0] ? box(chips[0]) : null,
    short: chips[1] ? box(chips[1]) : null,
    scrollW: document.documentElement.scrollWidth,
    innerW: window.innerWidth,
  };
});
ok('长短键值 chip 各一枚', kv.n === 2, JSON.stringify(kv));
ok('长 chip 右缘不超视口', !!kv.long && kv.long.right <= kv.innerW, JSON.stringify(kv.long));
ok('页面无横向溢出', kv.scrollW <= kv.innerW, JSON.stringify(kv));
ok('长 chip 面内折行且全文在', !!kv.long && kv.long.h > 30 && kv.long.text.includes('参数丁 67890'),
  JSON.stringify(kv.long));
ok('负对照短 chip 恒单行', !!kv.short && kv.short.h < 30 && kv.short.right <= kv.innerW,
  JSON.stringify(kv.short));

// ③ 原子子编辑：双钮/标题/几何 + 取消/保存/Esc 三路
const atomText = () => page.evaluate(() =>
  document.querySelector('[data-bid="p-atom"] .mn-atom-callout')?.textContent || null);
const openEditor = async () => {
  await page.locator('[data-bid="p-atom"] .mn-atom-callout').first().dblclick();
  await page.waitForSelector('.mn-atom-editor', { timeout: 8000 });
  await page.waitForTimeout(300);
};
await openEditor();
const ed = await page.evaluate(() => {
  const wrap = document.querySelector('.mn-atom-editor-wrap');
  const ta = document.querySelector('.mn-atom-editor');
  const btns = [...document.querySelectorAll('.mn-atom-editor-wrap .slash-link-actions button')];
  const b = (wrap || ta).getBoundingClientRect();
  return {
    wrap: !!wrap,
    title: wrap?.querySelector('.slash-link-title')?.textContent || '',
    aria: ta?.getAttribute('aria-label') || '',
    btns: btns.map((x) => ({ t: x.textContent.trim(), h: x.getBoundingClientRect().height })),
    left: b.left, right: b.right, top: b.top, bottom: b.bottom,
    innerW: window.innerWidth, innerH: window.innerHeight,
  };
});
ok('子编辑浮层带标题', ed.wrap && ed.title.length > 0, JSON.stringify(ed));
ok('子编辑 textarea 有 aria-label', ed.aria.length > 0, JSON.stringify(ed));
ok('取消/保存双钮在位且触靶≥44', ed.btns.length === 2 && ed.btns.every((x) => x.h >= 44),
  JSON.stringify(ed.btns));
ok('浮层几何钳入视口', ed.left >= 0 && ed.right <= ed.innerW && ed.top >= 0 && ed.bottom <= ed.innerH,
  JSON.stringify(ed));
// 取消路（触屏 tap）：改文后点取消，原文不变
await page.locator('.mn-atom-editor').fill('标注改坏');
await page.locator('.mn-atom-editor-wrap .slash-link-actions button').first().tap();
await page.waitForTimeout(600);
ok('取消后浮层关闭', await page.evaluate(() => !document.querySelector('.mn-atom-editor')));
ok('取消原文不变（负对照）', (await atomText()) === '标注丁', await atomText());
// 保存路：改文点保存，新文落面
await openEditor();
await page.locator('.mn-atom-editor').fill('标注新词');
await page.locator('.mn-atom-editor-wrap .slash-link-actions button').last().tap();
await page.waitForTimeout(900);
ok('保存后浮层关闭', await page.evaluate(() => !document.querySelector('.mn-atom-editor')));
ok('保存新文落原子面', (await atomText()) === '标注新词', await atomText());
// Esc 路（旧路径保留）：改文按 Esc，原文不变
await openEditor();
await page.locator('.mn-atom-editor').fill('标注再改');
await page.keyboard.press('Escape');
await page.waitForTimeout(600);
ok('Esc 取消原文不变', (await atomText()) === '标注新词', await atomText());
// 变体路（与 iOS 同集）：开浮层点警告 chip 保存，面类换变体
const atomCls = () => page.evaluate(() =>
  document.querySelector('[data-bid="p-atom"] .mn-atom-callout')?.className || '');
await openEditor();
const chips = await page.evaluate(() =>
  [...document.querySelectorAll('.mn-atom-variants button')]
    .map((b) => ({ t: b.textContent.trim(), h: b.getBoundingClientRect().height,
                   sel: b.classList.contains('sel') })));
ok('callout 五变体 chip 在位且当前选中', chips.length === 5
  && chips.filter((c) => c.sel).length === 1 && chips.every((c) => c.h >= 32),
  JSON.stringify(chips));
await page.locator('.mn-atom-variants button').nth(2).tap();
await page.locator('.mn-atom-editor-wrap .slash-link-actions button').last().tap();
await page.waitForTimeout(900);
ok('保存换变体落面（warning）', (await atomCls()).includes('mn-atom-callout-warning'),
  await atomCls());
// 负对照：换变体后取消，变体不变
await openEditor();
await page.locator('.mn-atom-variants button').nth(1).tap();
await page.locator('.mn-atom-editor-wrap .slash-link-actions button').first().tap();
await page.waitForTimeout(600);
ok('取消换变体不变（负对照）', (await atomCls()).includes('mn-atom-callout-warning'),
  await atomCls());
ok('零 pageerror', pageErrors === 0, String(pageErrors));
await browser.close();
server?.close();
finish('probe_web_audit_mid3');
