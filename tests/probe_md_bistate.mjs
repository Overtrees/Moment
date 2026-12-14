// 专用探针：MD 双态呈现面 + 斜杠套用面（web-md-
// bistate-view 与双态套用批合流绑定）。选区浮条已于
// 2026-12-09 用户裁定整删（只保留 / 菜单），MB-A/F/NC
// 改判为「选中不弹菜单、原生选区/复制不破、/ 菜单
// 不受影响」行为锁，注血统。
// 病史：MD 源段的渲染态（.md-hit 预览）与源码编辑态
// 分界，状态契约只能靠 data-btype 旁敲；渲染态的键盘激
// 「不毁选区」负对照（选中/Esc 后原生选区端点逐
//   stateOf   = hitInfo/editState：render ⇔ .md-hit
//   renderFace= hitInfo().text（.md-hit textContent）
//   blockSel  = [data-bid="..."] ∪ .md-hit[data-bids]
//   mathFace  = .md-hit 内 .math-inline/MathML 在位
// 用法：node probe_md_bistate.mjs [base]
import { L, baseArg, makeChecker, launchBrowser, mobilePage, zipStore } from './lib/harness.mjs';

const base = baseArg();
const browser = await launchBrowser();
const { ok, done } = makeChecker();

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
    para('mb-mhead', '# 多行标题行\n正文一行'),
    para('mb-mlink', '$a+b$ [链接](https://example.com) 与 [公式 $c+d$](https://example.com)'),
  ]),
];
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

const { ctx, page } = await mobilePage(browser, { init: ['hint'], pageerror: 'log160' });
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
  return { bid: el.dataset.bid, state: el.dataset.mdstate, cls: el.className, text: el.textContent.replace(/\u00a0/g, ' '), lines: el.innerText.split('\n').length };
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
// 血统改判（尾巴4 新夹具 mb-mhead/mb-mlink 加入）：
// .md-hit 期望由写死计数 4 改为夹具 MD 源段组集合——
// 每组恰一处渲染热区、普通段（mb-p*/mb-trail）零热
// 区，清单甲乙同组并一处。加夹具只改此集合，不锁计数。
const EXPECTED_HITS = ['mb-head', 'mb-math', 'mb-l1,mb-l2', 'mb-code', 'mb-mhead', 'mb-mlink'];
let hits = await hitInfo();
ok('渲染态 .md-hit 恰为夹具 MD 源段组集合且全带 data-mdstate=render',
  JSON.stringify(hits.map((h) => h.bids).sort()) === JSON.stringify([...EXPECTED_HITS].sort())
    && hits.every((h) => h.state === 'render'), JSON.stringify(hits.map((h) => h.bids)));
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

// ---------- AL-7 改判（任务28 内容底缘判据）：
// 点内容区（含下半字形）进编辑；点内容底缘下方
// 空白带才走下方一行。旧「过半即下」判据退役，
// 本节按实测几何锁对应分支，注血统。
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
    let contentBottom = r.top;
    for (const child of hit.children) {
      contentBottom = Math.max(contentBottom, child.getBoundingClientRect().bottom);
    }
    if (contentBottom <= r.top) contentBottom = r.bottom;
    const gap = r.bottom - contentBottom;
    const x = r.left + Math.min(28, Math.max(8, r.width / 2));
    const y = gap >= 4 ? contentBottom + gap / 2 : r.top + r.height * 0.78;
    hit.dispatchEvent(new MouseEvent('click', {
      bubbles: true, cancelable: true, clientX: x, clientY: y, view: window,
    }));
    return { y, mid: r.top + r.height / 2, h: r.height, contentBottom, bottom: r.bottom, gap };
  });
  ok('AL-7 已发 click（几何在案）', !!clicked && clicked.y > clicked.mid, JSON.stringify(clicked));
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
  if (clicked && clicked.gap >= 4) {
    ok('AL-7 点内容底缘下空白 → 光标落下方行（尾随段）段首',
      caret?.bid === 'mb-trail' && caret?.off === 0, JSON.stringify(caret));
    ok('AL-7 点空白后代码块保持渲染态（未进编辑）',
      afterHits.some((h) => h.bids === 'mb-code' && h.state === 'render'),
      JSON.stringify(afterHits.map((h) => h.bids + ':' + h.state)));
  } else {
    ok('AL-7 点代码内容下半 → 进编辑态（新判据）',
      caret?.bid === 'mb-code' &&
      !afterHits.some((h) => h.bids === 'mb-code' && h.state === 'render'),
      JSON.stringify({ caret, hits: afterHits.map((h) => h.bids + ':' + h.state) }));
    // 还原渲染态供后续节：点尾随段提交
    await page.click('[data-bid="mb-trail"]');
    await page.waitForTimeout(600);
    const restored = await hitInfo();
    ok('AL-7 还原：代码块回渲染态',
      restored.some((h) => h.bids === 'mb-code' && h.state === 'render'),
      JSON.stringify(restored.map((h) => h.bids + ':' + h.state)));
  }
}

// ---------- 点击回编辑：标题（骨架回归 + 编辑态标记/分界类） ----------
await page.click('.md-hit[data-bids="mb-head"]');
await page.waitForSelector('[data-btype="mdsrc"]', { timeout: 8000 }).catch(() => {});
let es = await editState();
ok('点标题预览 → 源码编辑态（标记 edit + .md-src 分界类）',
  es?.bid === 'mb-head' && es?.state === 'edit' && es.cls.includes('md-src'), JSON.stringify(es));
ok('编辑态骨架完整（# 与标题文本在）', !!es && es.text.includes('# 双态标题行'), JSON.stringify(es?.text));

// ---------- 公式面分流（2026-12-14 面板统一裁定改判，
// 注血统）：点公式面开编辑面板（旧口径点公式本体同入
// 源码已废）；点同段普通文本才进源码、$…$ 字面完整。
const hasMath = await page.evaluate(() => !!document.querySelector('.md-hit[data-bids="mb-math"] .math-inline math'));
ok('公式渲染态在位（.math-inline 内 MathML）', hasMath);
await page.click('.md-hit[data-bids="mb-math"] .math-inline');
await page.waitForSelector('.mn-atom-editor-wrap[data-face-kind="formula"]', { timeout: 8000 }).catch(() => {});
const faceVal = await page.evaluate(() =>
  document.querySelector('.mn-atom-editor-wrap[data-face-kind="formula"] textarea')?.value ?? null);
ok('点公式面 → 开公式面板且 tex 在位', faceVal === 'x^2+y^2', JSON.stringify(faceVal));
await page.keyboard.press('Escape');
await page.waitForFunction(() => !document.querySelector('.mn-atom-editor-wrap'), null, { timeout: 8000 }).catch(() => {});
const mathBox = await page.evaluate(() => {
  const h = document.querySelector('.md-hit[data-bids="mb-math"]');
  if (!h) return null;
  const r = h.getBoundingClientRect();
  return { x: r.x + 20, y: r.y + r.height / 2 };
});
await page.mouse.click(mathBox.x, mathBox.y);
await page.waitForFunction(() => document.querySelector('[data-btype="mdsrc"]')?.dataset.bid === 'mb-math', null, { timeout: 8000 }).catch(() => {});
es = await editState();
ok('点公式段普通文本 → 源码编辑态且 $…$ 字面完整', es?.bid === 'mb-math' && es.text.includes('$x^2+y^2$'), JSON.stringify(es?.text));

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
  return { spans: [...el.querySelectorAll('.md-skel')].map((s) => s.textContent.replace(/\u00a0/g, ' ')), text: el.textContent.replace(/\u00a0/g, ' ') };
});
ok('MB-D 骨架弱化：标题骨架 # 包 .md-skel、正文逐字不变',
  !!skel && skel.spans.includes('# ') && skel.text === '# 双态标题行', JSON.stringify(skel));

// ---------- MB-C 编辑态内再套用：骨架升格混排（标题+引用） ----------
// 2026-12-12 首行混排根治改判：骨架段斜杠异型不再整行
// 换骨架，骨架升格原子与新原子同行并存（用户真机：
// 引用开头混不了）。脱骨架 paragraph 路由单测/其他探针守。
await page.keyboard.type('/yy');
await page.waitForSelector('#slash-panel', { timeout: 8000 }).catch(() => {});
ok('MB-C 编辑态内打 / 开菜单（mdsrc 侦测放行）', !!(await page.$('#slash-panel')));
await page.click('#slash-panel [data-act="quote"]');
await page.waitForTimeout(700);
const mbc = await page.evaluate(() => ({
  atoms: [...document.querySelectorAll('.editor-body span.mn-atom')]
    .map((e) => e.className + ':' + e.textContent),
  text: document.querySelector('.editor-body')?.innerText || '',
  mdsrc: !!document.querySelector('[data-btype="mdsrc"]'),
}));
ok('MB-C 骨架升格混排：标题原子+引用原子同行、正文保真、无源码接管',
  mbc.atoms.some((a) => a.includes('heading')) && mbc.atoms.some((a) => a.includes('quote'))
    && mbc.text.includes('双态标题行') && !mbc.mdsrc, JSON.stringify(mbc));

// ---------- MB-A/F/NC 改判（2026-12-09 用户裁定删选区
// 浮条、只保留 / 菜单）：多段选区不弹菜单、选区不毁、
// 原生复制不破 ----------
await selectAcross('mb-p1', 2, 'mb-p2', 3);
await page.waitForTimeout(600); // > 旧浮条 120ms 去抖，负对照须等满
const selBefore = await selInfo();
ok('MB-A 多段选区不再弹菜单栏（.md-apply-bar 零命中）',
  !(await page.$('.md-apply-bar')) && !!selBefore && selBefore.aBid === 'mb-p1' && selBefore.fBid === 'mb-p2',
  JSON.stringify(selBefore));
await ctx.grantPermissions(['clipboard-read', 'clipboard-write'], { origin: new URL(base).origin }).catch(() => {});
await page.evaluate(() => navigator.clipboard.writeText('SENTINEL')).catch(() => {});
await page.keyboard.press('Control+c');
await page.waitForTimeout(200);
const clip = await page.evaluate(async () => { try { return await navigator.clipboard.readText(); } catch (e) { return 'ERR:' + e.name; } });
ok('MB-NC 原生复制不破（剪贴板 = 选区文本逐字）',
  !!selBefore && clip === selBefore.text, JSON.stringify({ clip, sel: selBefore?.text }));
await page.keyboard.press('Escape');
await page.waitForTimeout(300);
const selAfter = await selInfo();
ok('MB-NC Esc 后原生选区端点逐字不变且仍无菜单栏',
  !!selBefore && !!selAfter && selBefore.text === selAfter.text
    && selBefore.aBid === selAfter.aBid && selBefore.fBid === selAfter.fBid
    && !(await page.$('.md-apply-bar')),
  JSON.stringify({ selBefore, selAfter }));

// ---------- / 菜单不受影响：空段打 / 开面板、项集在位 ----------
await page.click('[data-bid="mb-trail"]');
await page.keyboard.type('/');
await page.waitForSelector('#slash-panel', { timeout: 8000 }).catch(() => {});
const slashActs = await page.evaluate(() => [...document.querySelectorAll('#slash-panel [data-act]')].map((b) => b.dataset.act));
ok('MB-F / 菜单仍可用（面板浮出且含 todo/formula 项）',
  slashActs.includes('todo') && slashActs.includes('formula'), JSON.stringify(slashActs));
await page.keyboard.press('Escape');
await page.waitForTimeout(300);

// ---------- 入口③已撤（2026-12-07 用户裁定：顶栏 MD 钮移除） ----------
// 该钮曾以 .editor-fab.md-menu 开同一斜杠面板；钮与桥
// window.__mnOpenMdMenu 已整删，此处改负对照，防回归重加。
ok('MB-A3 顶栏 MD 钮已撤（.editor-fab.md-menu 零命中）',
  !(await page.$('.editor-fab.md-menu')));

// ---------- 尾巴4：多行 heading 编辑态放大 + 公式链接同段 ----------
// 多行混合段 classify=rich，旧编辑涂装整段不放大、提交才
// 放大（几何跳变）；修复按解析树 Heading 源区间逐行涂装。
const mheadPrev = await page.evaluate(() => {
  const hit = document.querySelector('.md-hit[data-bids="mb-mhead"]');
  const h = hit?.querySelector('h1');
  if (!hit || !h) return null;
  const cs = getComputedStyle(h);
  return { fontSize: parseFloat(cs.fontSize), lineHeight: parseFloat(cs.lineHeight),
           height: h.getBoundingClientRect().height, text: hit.textContent };
});
ok('尾巴4 多行段预览含 H1（标题行+正文行）',
  !!mheadPrev && mheadPrev.text.includes('多行标题行') && mheadPrev.text.includes('正文一行'),
  JSON.stringify(mheadPrev));
const mlink = await page.evaluate(() => {
  const hit = document.querySelector('.md-hit[data-bids="mb-mlink"]');
  if (!hit) return null;
  return { math: hit.querySelectorAll('.math-inline math').length,
           links: hit.querySelectorAll('a').length, text: hit.textContent };
});
ok('尾巴4 公式与链接同段双渲染（分离式+链接文本内式，$ 字面零残留）',
  !!mlink && mlink.math >= 2 && mlink.links >= 2
    && !mlink.text.includes('$a+b$') && !mlink.text.includes('$c+d$'),
  JSON.stringify(mlink));
await page.click('.md-hit[data-bids="mb-mhead"]');
await page.waitForFunction(() => document.querySelector('[data-btype="mdsrc"]')?.dataset.bid === 'mb-mhead', null, { timeout: 8000 }).catch(() => {});
const mheadEdit = await page.evaluate(() => {
  const el = document.querySelector('[data-btype="mdsrc"]');
  const line = el?.querySelector('.md-heading-line.md-heading-h1');
  if (!el || !line) return null;
  const cs = getComputedStyle(line);
  return { fontSize: parseFloat(cs.fontSize), lineHeight: parseFloat(cs.lineHeight),
           height: line.getBoundingClientRect().height,
           lineText: line.textContent.replace(/\u00a0/g, ' '),
           fullText: el.textContent.replace(/\u00a0/g, ' ') };
});
ok('尾巴4 多行 heading 编辑态标题行放大且与预览同字号/行高（零跳变）',
  !!mheadEdit && !!mheadPrev
    && Math.abs(mheadEdit.fontSize - mheadPrev.fontSize) <= 0.6
    && Math.abs(mheadEdit.lineHeight - mheadPrev.lineHeight) <= 1.5
    && mheadEdit.lineText.includes('多行标题行')
    && !mheadEdit.lineText.includes('正文一行')
    && mheadEdit.fullText.includes('# 多行标题行')
    && mheadEdit.fullText.includes('正文一行'),
  JSON.stringify({ mheadPrev, mheadEdit }));

await browser.close();
done('ALL PASS', (f) => `PROBE FAILURES: ${f}`);
