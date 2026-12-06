// 专用探针：MD 双态呈现面 + 套用面（web-md-bistate-view
// 与双态套用批合流绑定；丙线 MB 断言集经本文件头
// CONTRACT 表绑定实跑形态——原骨架版 bound=false/
// 退出码 2 形态已退役，本文件即绑定后形态）。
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
// 套用面（MB 集）：三入口分流（打 / 新建为既有面、
// 本探针锁入口②选区浮条与入口③顶栏钮开同一面
// 板）、多段选区逐段套用、公式选区包裹、编辑态内
// 再套用（换骨架/脱骨架）、骨架弱化 span 在位、
// 「不毁选区」负对照（浮条开/关后原生选区端点逐
// 字不变）。
// CONTRACT（丙线骨架表 → 本文件绑定）：
//   bound     = true（下列访问器即本文件实现）
//   stateOf   = hitInfo/editState：render ⇔ .md-hit
//               [data-mdstate="render"]；edit ⇔
//               [data-btype="mdsrc"][data-mdstate="edit"]
//   editText  = editState().text（mdsrc 口径）
//   renderFace= hitInfo().text（.md-hit textContent）
//   blockSel  = [data-bid="..."] ∪ .md-hit[data-bids]
//   mathFace  = .md-hit 内 .math-inline/MathML 在位
//   diagTokens= 入编辑 'md preview -> source edit'、
//               套用 'md apply span'、提交 'md source
//               done'（词面以 dispatch/ops 实际记行为准）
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
    para('mb-p1', '普通段落甲选中文字'),
    para('mb-p2', '普通段落乙尾巴'),
    para('mb-p3', '公式包裹目标文字'),
    para('mb-code', '```\nlet a = 1;\nlet b = 2;\n```'),
    para('mb-trail', ''),
    para('mb-p4', '负对照甲段落'),
    para('mb-p5', '负对照乙段落'),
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
// 套用面访问器（CONTRACT 绑定）：浮条项集与原生选区端点。
const barInfo = () => page.evaluate(() => {
  const bar = document.querySelector('.md-apply-bar');
  if (!bar) return null;
  return { acts: [...bar.querySelectorAll('[data-act]')].map((b) => b.dataset.act) };
});
const selInfo = () => page.evaluate(() => {
  const s = window.getSelection();
  if (!s.rangeCount) return null;
  const bidOf = (n) => {
    const el = n && n.nodeType === 1 ? n : n && n.parentElement;
    return el && el.closest ? el.closest('[data-bid]')?.dataset.bid : null;
  };
  return { text: s.toString(), aBid: bidOf(s.anchorNode), fBid: bidOf(s.focusNode) };
});
// 以文本游走口径在 [data-bid] 元素内建选区（偏移 = JS 字符串长）。
const selectAcross = (aBid, aOff, fBid, fOff) => page.evaluate(([aBid, aOff, fBid, fOff]) => {
  const pos = (bid, off) => {
    const el = document.querySelector(`[data-bid="${bid}"]`);
    const w = document.createTreeWalker(el, NodeFilter.SHOW_TEXT);
    let n = null; let acc = 0; let last = null;
    while ((n = w.nextNode())) {
      last = n;
      if (acc + n.textContent.length >= off) return [n, off - acc];
      acc += n.textContent.length;
    }
    return [last, last ? last.textContent.length : 0];
  };
  const [an, ao] = pos(aBid, aOff);
  const [fn, fo] = pos(fBid, fOff);
  const r = document.createRange();
  r.setStart(an, ao);
  r.setEnd(fn, fo);
  const s = window.getSelection();
  s.removeAllRanges();
  s.addRange(r);
}, [aBid, aOff, fBid, fOff]);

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

// ---------- AL-7：点 MD 块下半空白 → 下方一行行首（块保持渲染态） ----------
{
  await page.evaluate(() => {
    const ae = document.activeElement;
    if (ae && ae.blur) ae.blur();
  });
  await page.waitForTimeout(200);
  const beforeHits = await hitInfo();
  ok('AL-7 前置：代码块仍为渲染态',
    beforeHits.some((h) => h.bids === 'mb-code' && h.state === 'render'),
    JSON.stringify(beforeHits.map((h) => h.bids + ':' + h.state)));
  const clicked = await page.evaluate(() => {
    const hit = document.querySelector('.editor-body .md-hit[data-bids="mb-code"]');
    if (!hit) return null;
    const r = hit.getBoundingClientRect();
    const x = r.left + Math.min(28, Math.max(8, r.width / 2));
    const y = r.top + r.height * 0.78;
    hit.dispatchEvent(new MouseEvent('click', {
      bubbles: true, cancelable: true, clientX: x, clientY: y, view: window,
    }));
    return { y, mid: r.top + r.height / 2, h: r.height };
  });
  ok('AL-7 已对代码预览下半发 click', !!clicked && clicked.y > clicked.mid, JSON.stringify(clicked));
  await page.waitForTimeout(600);
  const caret = await page.evaluate(() => {
    const s = window.getSelection();
    if (!s || !s.anchorNode) return null;
    const host = s.anchorNode.nodeType === 1 ? s.anchorNode : s.anchorNode.parentElement;
    const block = host?.closest('[data-bid]');
    let off = s.anchorOffset;
    if (s.anchorNode && s.anchorNode.nodeType === 1) off = 0;
    return { bid: block?.dataset.bid, off };
  });
  const afterHits = await hitInfo();
  ok('AL-7 点代码下半 → 光标落下方行（尾随段）段首',
    caret?.bid === 'mb-trail' && caret?.off === 0, JSON.stringify(caret));
  ok('AL-7 点下半后代码块保持渲染态（未进编辑）',
    afterHits.some((h) => h.bids === 'mb-code' && h.state === 'render'),
    JSON.stringify(afterHits.map((h) => h.bids + ':' + h.state)));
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

// ═══ MB 套用面（双态套用批；CONTRACT 绑定）═══

// ---------- MB-D 骨架弱化：编辑态挂载初值骨架 span 在位 ----------
await page.click('.md-hit[data-bids="mb-head"]');
await page.waitForFunction(() => document.querySelector('[data-btype="mdsrc"]')?.dataset.bid === 'mb-head', null, { timeout: 8000 }).catch(() => {});
const skel = await page.evaluate(() => {
  const el = document.querySelector('[data-btype="mdsrc"]');
  if (!el) return null;
  return { spans: [...el.querySelectorAll('.md-skel')].map((s) => s.textContent), text: el.textContent };
});
ok('MB-D 骨架弱化：标题骨架 # 包 .md-skel、正文逐字不变',
  !!skel && skel.spans.includes('# ') && skel.text === '# 双态标题行', JSON.stringify(skel));

// ---------- MB-C 编辑态内再套用：换骨架（标题→引用）→ 脱骨架 ----------
await page.keyboard.type('/yy');
await page.waitForSelector('#slash-panel', { timeout: 8000 }).catch(() => {});
ok('MB-C 编辑态内打 / 开菜单（mdsrc 侦测放行）', !!(await page.$('#slash-panel')));
await page.click('#slash-panel [data-act="quote"]');
await page.waitForFunction(() => {
  const el = document.querySelector('[data-btype="mdsrc"]');
  return el && el.dataset.bid === 'mb-head' && el.textContent.includes('> 双态标题行');
}, null, { timeout: 8000 }).catch(() => {});
es = await editState();
ok('MB-C 换项=换骨架：标题源码 → 引用源码（正文逐字、# 不残留）',
  es?.bid === 'mb-head' && es.text.includes('> 双态标题行') && !es.text.includes('#'), JSON.stringify(es?.text));
await page.keyboard.type('/wb');
await page.waitForSelector('#slash-panel', { timeout: 8000 }).catch(() => {});
await page.click('#slash-panel [data-act="paragraph"]');
await page.waitForFunction(() => {
  if (document.querySelector('[data-btype="mdsrc"]')) return false;
  const el = document.querySelector('[data-bid="mb-head"]');
  return !!el && el.textContent === '双态标题行' && !document.querySelector('.md-hit[data-bids="mb-head"]');
}, null, { timeout: 8000 }).catch(() => {});
es = await editState();
ok('MB-C 脱骨架：paragraph 剥引用骨架回普通段（退出编辑态、正文逐字）',
  es === null && !!(await page.$('[data-bid="mb-head"]')));

// ---------- MB-A 入口②：多段选区浮条逐段套用（todo） ----------
await selectAcross('mb-p1', 2, 'mb-p2', 3);
await page.waitForSelector('.md-apply-bar', { timeout: 8000 }).catch(() => {});
const bar = await barInfo();
ok('MB-A 有选区 → 浮条浮出且项集含双态项+公式+普通文本',
  !!bar && bar.acts.includes('todo') && bar.acts.includes('formula') && bar.acts.includes('paragraph') && bar.acts.includes('heading1'),
  JSON.stringify(bar));
await page.click('.md-apply-bar [data-act="todo"]');
await page.waitForFunction(() => document.querySelector('[data-btype="mdsrc"]')?.dataset.bid === 'mb-p1', null, { timeout: 8000 }).catch(() => {});
es = await editState();
ok('MB-A 逐段套用：首段入编辑态、整段包待办骨架（选区外文本不丢）',
  es?.bid === 'mb-p1' && es.text === '- [ ] 普通段落甲选中文字', JSON.stringify(es?.text));
hits = await hitInfo();
ok('MB-A 逐段套用：次段独立成源码段（渲染态待办预览、正文在位）',
  hits.some((h) => h.bids === 'mb-p2' && h.state === 'render' && h.text.includes('普通段落乙尾巴')),
  JSON.stringify(hits.map((h) => h.bids)));

// ---------- MB-F 公式选区包裹（入口②行内路） ----------
await selectAcross('mb-p3', 4, 'mb-p3', 6);
await page.waitForSelector('.md-apply-bar', { timeout: 8000 }).catch(() => {});
await page.click('.md-apply-bar [data-act="formula"]');
await page.waitForFunction(() => document.querySelector('[data-btype="mdsrc"]')?.dataset.bid === 'mb-p3', null, { timeout: 8000 }).catch(() => {});
es = await editState();
ok('MB-F 公式包裹：选区文字成 TeX 主体、宿段入编辑态',
  es?.bid === 'mb-p3' && es.text === '公式包裹$目标$文字', JSON.stringify(es?.text));

// ---------- MB-NC 负对照：浮条开/关不毁选区 ----------
await selectAcross('mb-p4', 0, 'mb-p5', 3);
await page.waitForSelector('.md-apply-bar', { timeout: 8000 }).catch(() => {});
const selBefore = await selInfo();
await page.keyboard.press('Escape');
await page.waitForSelector('.md-apply-bar', { state: 'detached', timeout: 8000 }).catch(() => {});
const selAfter = await selInfo();
ok('MB-NC 浮条 Esc 关闭后原生选区端点逐字不变（不毁选区）',
  !!selBefore && !!selAfter && selBefore.text === selAfter.text
    && selBefore.aBid === selAfter.aBid && selBefore.fBid === selAfter.fBid,
  JSON.stringify({ selBefore, selAfter }));

// ---------- MB-A3 入口③：顶栏钮开同一面板、段级套当前段 ----------
await page.click('[data-bid="mb-p5"]');
await page.waitForTimeout(300);
await page.click('.editor-fab.md-menu');
await page.waitForSelector('#slash-panel', { timeout: 8000 }).catch(() => {});
ok('MB-A3 仅光标点样式钮 → 同一斜杠面板打开', !!(await page.$('#slash-panel')));
await page.click('#slash-panel [data-act="heading2"]');
await page.waitForFunction(() => document.querySelector('[data-btype="mdsrc"]')?.dataset.bid === 'mb-p5', null, { timeout: 8000 }).catch(() => {});
es = await editState();
ok('MB-A3 段级项套当前段：普通段 → 二级标题源码编辑态',
  es?.bid === 'mb-p5' && es.text === '## 负对照乙段落', JSON.stringify(es?.text));

await browser.close();
L(fails === 0 ? 'ALL PASS' : `PROBE FAILURES: ${fails}`);
process.exit(fails === 0 ? 0 : 1);
