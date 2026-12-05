// 专用探针：MD 双态呈现面（web-md-bistate-view）。
// 病史：MD 源段的渲染态（.md-hit 预览）与源码编辑态
// （mdsrc）此前无显式状态标记、编辑态与普通段落同形无
// 分界，状态契约只能靠 data-btype 旁敲；渲染态的键盘激
// 活（行内预览 aria-label 承诺「按回车或空格编辑」）无
// 接线。本探针锁呈现面：两态 DOM 标记（data-mdstate）
// 恰位、渲染态成品样式（不带骨架字面）、点击回编辑
// （含点公式本体）、列表组合并进入、块级预览键盘进入、
// 代码编辑态多行源码完整（丙线裁决：代码编辑态可多行
// 续写）、块级预览后下方一行（尾随段）存在且点入落段
// 首。状态机本体（回车生效/失焦不提交）归双态甲线，不
// 在本探针断言面。
// 用法：node probe_md_bistate.mjs [base]
import { chromium } from 'playwright-core';

const base = process.argv[2] || 'http://localhost:8096/';
const exe = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const L = (...a) => console.log(...a);
let fails = 0;
const ok = (name, cond, extra = '') => { L(cond ? '✓' : '✗ FAIL', name, extra); if (!cond) fails++; };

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

const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const memoOf = (id, title, doc) => ({ id, title, pinned: false, createdAt: TS, updatedAt: TS, doc });
const FIXTURE = [
  memoOf('mb-main', '双态呈现篇', [
    para('mb-head', '# 双态标题行'),
    para('mb-math', '# 公式 $x^2+y^2$ 览'),
    para('mb-l1', '- 清单甲'),
    para('mb-l2', '- 清单乙'),
    para('mb-code', '```\nlet a = 1;\nlet b = 2;\n```'),
  ]),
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
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', { name: 'md_bistate_fixture.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
ok('夹具导入成功', true);

await page.goto(base + '?open=mb-main', { waitUntil: 'load' });
await page.waitForSelector('.editor-body .md-hit', { timeout: 15000 });
await page.waitForTimeout(700);

const hitInfo = () => page.evaluate(() => [...document.querySelectorAll('.editor-body .md-hit')].map((h) => ({
  bids: h.dataset.bids, state: h.dataset.mdstate, text: h.textContent,
})));
const editState = () => page.evaluate(() => {
  const el = document.querySelector('.editor-body [data-btype="mdsrc"]');
  if (!el) return null;
  return { bid: el.dataset.bid, state: el.dataset.mdstate, cls: el.className, text: el.textContent, lines: el.innerText.split('\n').length };
});

// ---------- 渲染态：标记恰位 + 成品样式（无骨架字面） ----------
let hits = await hitInfo();
ok('渲染态 .md-hit 恰 4 处且全带 data-mdstate=render',
  hits.length === 4 && hits.every((h) => h.state === 'render'), JSON.stringify(hits.map((h) => h.bids)));
ok('标题渲染态无 # 字面', hits.find((h) => h.bids === 'mb-head')?.text === '双态标题行',
  JSON.stringify(hits.find((h) => h.bids === 'mb-head')));

// ---------- 下方一行：块级预览（代码，文末）后尾随段存在、点入落段首 ----------
const trail = await page.evaluate(() => {
  const codeHit = document.querySelector('.editor-body .md-hit[data-bids="mb-code"]');
  if (!codeHit) return null;
  const els = [...document.querySelectorAll('.editor-body [data-bid]')];
  const t = els.find((el) => codeHit.compareDocumentPosition(el) & Node.DOCUMENT_POSITION_FOLLOWING);
  return t ? { bid: t.dataset.bid, editable: !!t.closest('[contenteditable="true"]') } : null;
});
ok('代码预览后下方一行（尾随段）存在且可编辑', !!trail && trail.editable, JSON.stringify(trail));
if (trail) {
  await page.click(`[data-bid="${trail.bid}"]`);
  await page.waitForTimeout(300);
  const caret = await page.evaluate(() => {
    const s = window.getSelection();
    if (!s || !s.anchorNode) return null;
    const host = s.anchorNode.nodeType === 1 ? s.anchorNode : s.anchorNode.parentElement;
    return { bid: host?.closest('[data-bid]')?.dataset.bid, off: s.anchorOffset };
  });
  ok('点下方一行 → 光标落该段段首', caret?.bid === trail.bid && caret?.off === 0, JSON.stringify(caret));
}

// ---------- 点击回编辑：标题（骨架回归 + 编辑态标记/分界类） ----------
await page.click('.md-hit[data-bids="mb-head"]');
await page.waitForSelector('[data-btype="mdsrc"]', { timeout: 8000 }).catch(() => {});
let es = await editState();
ok('点标题预览 → 源码编辑态（标记 edit + .md-src 分界类）',
  es?.bid === 'mb-head' && es?.state === 'edit' && es.cls.includes('md-src'), JSON.stringify(es));
ok('编辑态骨架完整（# 与标题文本在）', !!es && es.text.includes('# 双态标题行'), JSON.stringify(es?.text));

// ---------- 公式同规：点公式本体 → 同入源码编辑 ----------
const hasMath = await page.evaluate(() => !!document.querySelector('.md-hit[data-bids="mb-math"] .math-inline math'));
ok('公式渲染态在位（.math-inline 内 MathML）', hasMath);
await page.click('.md-hit[data-bids="mb-math"] .math-inline');
await page.waitForFunction(() => document.querySelector('[data-btype="mdsrc"]')?.dataset.bid === 'mb-math', null, { timeout: 8000 }).catch(() => {});
es = await editState();
ok('点公式 → 源码编辑态且 $…$ 字面完整', es?.bid === 'mb-math' && es.text.includes('$x^2+y^2$'), JSON.stringify(es?.text));

// ---------- 列表组：点击合并进入（双成员源码同归首块） ----------
await page.click('.md-hit[data-bids="mb-l1,mb-l2"]');
await page.waitForFunction(() => document.querySelector('[data-btype="mdsrc"]')?.dataset.bid === 'mb-l1', null, { timeout: 8000 }).catch(() => {});
es = await editState();
ok('点列表组 → 合并源码编辑（甲乙同段）',
  es?.bid === 'mb-l1' && es.text.includes('- 清单甲') && es.text.includes('- 清单乙'), JSON.stringify(es?.text));

// ---------- 代码块：键盘进入（聚焦热区 + 回车）+ 多行源码 ----------
await page.evaluate(() => document.querySelector('.md-hit[data-bids="mb-code"]')?.focus());
await page.keyboard.press('Enter');
await page.waitForFunction(() => document.querySelector('[data-btype="mdsrc"]')?.dataset.bid === 'mb-code', null, { timeout: 8000 }).catch(() => {});
es = await editState();
ok('键盘回车进代码编辑态', es?.bid === 'mb-code' && es?.state === 'edit', JSON.stringify(es?.bid));
ok('代码编辑态多行源码完整（围栏 + 两行代码）',
  !!es && es.lines >= 4 && es.text.includes('let a = 1;') && es.text.includes('let b = 2;'),
  JSON.stringify({ lines: es?.lines, text: es?.text }));

await browser.close();
L(fails === 0 ? 'PROBE PASS' : `PROBE FAILURES: ${fails}`);
process.exit(fails === 0 ? 0 : 1);
