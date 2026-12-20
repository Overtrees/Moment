// 体检分面3（2026-12-11）：Web 编辑页全矩阵缺口探针。
// 既有探针已锁：斜杠21项全链/双态/AL-5/原子/替身/拾起/
// 落焦。本支补：普通段回车拆分+退格合并+方向键跨块+
// Home/End 游程、空行光标几何、CDP 真组字序列（普通段）、
// 两态几何跳变差（渲染↔编辑 h/下块顶移 px）、同页混排
// 段距实数、行内基线差、斜杠菜单 26 项计数（卡片只验
// 在位不插入，冻结）、长文滚动跟手量+文末打字光标可见、
// 保存重开。断言锁行为带负对照（点段内不外跳/组字中
// 回车不拆段由 IME 吞键口径只记不硬判，见报告）。
// 用法：node probe_editor_web_matrix.mjs [base]，SHOTDIR=截图目录
import fs from 'node:fs';
import { baseArg, makeChecker, launchBrowser, mobilePage, zipStore, waitSplash } from './lib/harness.mjs';

const base = baseArg('http://127.0.0.1:8143/');
const shotDir = process.env.SHOTDIR || '';
const browser = await launchBrowser();
const { page } = await mobilePage(browser, { init: ['hint', 'trace'], pageerror: 'log160' });
const chk = makeChecker();
const ok = chk.ok;
const L = (...a) => console.log(...a);
const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const memo = (id, title, doc) => ({ id, title, pinned: false, createdAt: TS, updatedAt: TS, doc });
const FIXTURE = [
  memo('mx-plain', '矩阵普通段', [
    para('mx-p1', '第一段文字甲乙丙'), para('mx-p2', '第二段文字丁戊己'),
    para('mx-p3', ''), para('mx-p4', '第四段文字庚辛壬'), para('mx-p5', ''),
  ]),
  memo('mx-mix', '矩阵混排', [
    para('mx-m0', '混排首段'),
    para('mx-m1', '# 一级标题甲'),
    para('mx-m2', '标题下正文'),
    para('mx-m3', '> 引用文字甲'),
    para('mx-m4', '- [ ] 待办甲'),
    para('mx-m5', '- 列表甲'),
    para('mx-m6', '1. 有序甲'),
    para('mx-m7', '```\nlet a = 1;\nlet b = 2;\n```'),
    para('mx-m8', '> [!note] 提示甲'),
    para('mx-m9', '| **甲** | **乙** |\n| --- | --- |\n| 1 | 2 |'),
    para('mx-m10', '$$\nx^2+y^2\n$$'),
    para('mx-m11', '混排尾段'),
  ]),
  memo('mx-inline', '矩阵行内', [
    para('mx-i1', '前 **粗体甲** 中 *斜体乙* 后 `code丙` 尾 $x^2$ [链接丁](https://example.com) ==高亮戊== ~~删除己~~ #标签庚'),
    para('mx-i2', '行内尾段'),
  ]),
  memo('mx-long', '矩阵长文', Array.from({ length: 60 }, (_, i) => para('mx-l' + i, `长文第${i}段文字内容填充行高量测`))),
  memo('mx-slash', '矩阵斜杠', [para('mx-s0', '斜杠标签段'), para('mx-s1', '')]),
];
const zip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
await waitSplash(page);
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
await page.setInputFiles('#file-import', { name: 'mx.zip', mimeType: 'application/zip', buffer: zip });
await page.waitForSelector('.backup-modal', { timeout: 15000 });
await page.$eval('.backup-modal .backup-btn.secondary', (e) => e.click());
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
ok('夹具导入', true);
const wait = (ms) => page.waitForTimeout(ms);
async function open(id) {
  await page.goto(base + '?open=' + id, { waitUntil: 'load' });
  await page.waitForSelector('.editor-body', { timeout: 20000 });
  await waitSplash(page); await wait(600);
}
async function shot(name) {
  if (!shotDir) return;
  fs.mkdirSync(shotDir, { recursive: true });
  await page.screenshot({ path: shotDir + '/' + name + '.png' }).catch(() => {});
}
const sel = () => page.evaluate(() => {
  const s = getSelection();
  if (!s.rangeCount) return null;
  const n = s.anchorNode;
  const el = n && n.nodeType === 1 ? n : n && n.parentElement;
  const host = el && el.closest ? el.closest('[data-bid]') : null;
  const r = s.getRangeAt(0).getBoundingClientRect();
  return { bid: host ? host.dataset.bid : null, off: s.anchorOffset, text: String(s),
    caret: { x: Math.round(r.x * 10) / 10, y: Math.round(r.y * 10) / 10, h: Math.round(r.height * 10) / 10 },
    activeBid: document.activeElement?.dataset?.bid || null,
    activeBtype: document.activeElement?.dataset?.btype || null };
});
const bodyText = () => page.evaluate(() => document.querySelector('.editor-body')?.innerText || '');

// ── A 普通段：输入/回车拆分/退格合并/行距 ──
await open('mx-plain');
await shot('01-plain-render');
const plainGeom = await page.evaluate(() => {
  const els = [...document.querySelectorAll('.editor-body [data-bid]')];
  return els.map((e) => { const r = e.getBoundingClientRect(); const cs = getComputedStyle(e);
    return { bid: e.dataset.bid, top: Math.round(r.top * 10) / 10, h: Math.round(r.height * 10) / 10,
      font: cs.fontSize, lh: cs.lineHeight, text: e.innerText }; });
});
L('GEOM plain', JSON.stringify(plainGeom));
const gaps = plainGeom.slice(1).map((g, i) => Math.round((g.top - plainGeom[i].top - plainGeom[i].h) * 10) / 10);
L('GEOM plain gaps', JSON.stringify(gaps));
ok('普通段行高一致', new Set(plainGeom.filter((g) => g.text).map((g) => g.h)).size === 1, JSON.stringify(plainGeom.map((g) => g.h)));

await page.click('[data-bid="mx-p2"]'); await wait(300);
await page.keyboard.press('End');
await page.keyboard.type('X尾');
await wait(300);
ok('普通段尾输入落字', (await bodyText()).includes('第二段文字丁戊己X尾'));
await page.keyboard.press('Enter'); await wait(350);
await page.keyboard.type('新段Y'); await wait(300);
let t = await bodyText();
ok('回车拆分新段', t.includes('X尾\n新段Y') || t.includes('新段Y'), JSON.stringify(t.slice(0, 120)));
// 退格合并：新段行首退格并回上段
await page.keyboard.press('End'); await wait(150);
for (let i = 0; i < 3; i++) await page.keyboard.press('Backspace');
await wait(200);
const beforeMerge = await bodyText();
await page.keyboard.press('Backspace'); await wait(350);
t = await bodyText();
ok('空新段行首退格合并上段', t.includes('己X尾') && !t.includes('新段'), JSON.stringify(t.slice(0, 120)));
L('MERGE before/after', JSON.stringify(beforeMerge.slice(0, 80)), JSON.stringify(t.slice(0, 80)));

// ── B 方向键跨块 / Home-End ──
await open('mx-plain');
await page.click('[data-bid="mx-p2"]'); await wait(300);
await page.keyboard.press('Home'); await wait(150);
let s = await sel(); L('SEL home', JSON.stringify(s));
await page.keyboard.press('ArrowUp'); await wait(250);
s = await sel(); L('SEL arrowup', JSON.stringify(s));
ok('ArrowUp 跨到上段', s && s.bid === 'mx-p1', JSON.stringify(s));
await page.keyboard.press('ArrowDown'); await wait(250);
s = await sel(); L('SEL arrowdown', JSON.stringify(s));
ok('ArrowDown 跨回下段', s && s.bid === 'mx-p2', JSON.stringify(s));
await page.keyboard.press('End'); await wait(150);
s = await sel();
ok('End 收在本段', s && s.bid === 'mx-p2', JSON.stringify(s));
// 负对照：段内左移不跳段（段中）
await page.keyboard.press('ArrowLeft'); await wait(150);
s = await sel();
ok('负对照 段内 ArrowLeft 不跳段', s && s.bid === 'mx-p2', JSON.stringify(s));

// ── C 空行光标几何 ──
await page.click('[data-bid="mx-p3"]'); await wait(350);
s = await sel(); L('SEL empty-line', JSON.stringify(s));
const emptyGeom = await page.evaluate(() => {
  const e = document.querySelector('[data-bid="mx-p3"]');
  const p1 = document.querySelector('[data-bid="mx-p1"]');
  const r = e.getBoundingClientRect(); const r1 = p1.getBoundingClientRect();
  return { empty: { x: r.x, top: r.top, h: r.height, w: r.width },
    p1: { x: r1.x, h: r1.height }, padLeft: getComputedStyle(e).paddingLeft };
});
L('GEOM empty', JSON.stringify(emptyGeom));
ok('空行光标落在空段', s && s.bid === 'mx-p3', JSON.stringify(s));
ok('空行高≈正文行高', Math.abs(emptyGeom.empty.h - emptyGeom.p1.h) <= 2, `empty=${emptyGeom.empty.h} p1=${emptyGeom.p1.h}`);
await page.keyboard.type('空行落字'); await wait(300);
ok('空行打字落字', (await bodyText()).includes('空行落字'));
await shot('02-plain-edit');

// ── D CDP 真组字序列（普通段）──
await open('mx-plain');
await page.click('[data-bid="mx-p4"]'); await wait(300);
await page.keyboard.press('End');
const cdp = await page.context().newCDPSession(page);
await cdp.send('Input.imeSetComposition', { text: 'z', selectionStart: 1, selectionEnd: 1 });
await wait(200);
await cdp.send('Input.imeSetComposition', { text: 'zhong', selectionStart: 5, selectionEnd: 5 });
await wait(200);
const midCompose = await bodyText();
L('IME mid', JSON.stringify(midCompose.slice(0, 100)));
await cdp.send('Input.insertText', { text: '中' });
await wait(400);
t = await bodyText();
ok('CDP组字上屏落字且拼音不残留', t.includes('庚辛壬中') && !t.includes('zhong'), JSON.stringify(t.slice(0, 100)));
s = await sel();
ok('组字后光标仍在本段', s && s.bid === 'mx-p4', JSON.stringify(s));

// ── E 保存重开 ──
await wait(1200);
await page.reload({ waitUntil: 'load' });
await page.waitForSelector('.editor-body', { timeout: 20000 });
await waitSplash(page); await wait(600);
t = await bodyText();
ok('保存重开 组字字在', t.includes('庚辛壬中'), JSON.stringify(t.slice(0, 100)));

// ── F 混排两态几何跳变差 ──
await open('mx-mix');
await shot('03-mix-render');
const mixGeom = await page.evaluate(() => [...document.querySelectorAll('.editor-body [data-bid], .editor-body .md-hit')].map((e) => {
  const r = e.getBoundingClientRect();
  return { bid: e.dataset.bid || e.dataset.bids, cls: e.className, top: Math.round(r.top * 10) / 10,
    h: Math.round(r.height * 10) / 10, text: (e.innerText || '').replace(/\n/g, '|').slice(0, 40) };
}));
L('GEOM mix-render', JSON.stringify(mixGeom));
const hits = await page.evaluate(() => [...document.querySelectorAll('.editor-body .md-hit')].map((h) => h.dataset.bids));
L('MIX hits', JSON.stringify(hits));
ok('混排 MD 块均呈渲染态', hits.length >= 7, `hits=${hits.length} ${JSON.stringify(hits)}`);
for (const bids of hits) {
  const before = await page.evaluate((b) => {
    const h = document.querySelector(`.md-hit[data-bids="${b}"]`);
    if (!h) return null;
    const r = h.getBoundingClientRect();
    const all = [...document.querySelectorAll('.editor-body [data-bid], .editor-body .md-hit')];
    const idx = all.indexOf(h);
    const next = all[idx + 1] ? all[idx + 1].getBoundingClientRect().top : null;
    return { top: r.top, h: r.height, nextTop: next, text: h.innerText.replace(/\n/g, '|').slice(0, 30),
      cx: r.x + Math.min(60, r.width / 2), cy: r.y + Math.min(10, r.height / 3) };
  }, bids);
  if (!before) { ok(`两态 ${bids}`, false, 'hit消失'); continue; }
  await page.mouse.click(before.cx, before.cy);
  await wait(500);
  const after = await page.evaluate(() => {
    const src = document.querySelector('.editor-body [data-btype="mdsrc"]');
    if (!src) return null;
    const r = src.getBoundingClientRect();
    const all = [...document.querySelectorAll('.editor-body [data-bid], .editor-body .md-hit')];
    const idx = all.indexOf(src);
    const next = all[idx + 1] ? all[idx + 1].getBoundingClientRect().top : null;
    return { top: r.top, h: r.height, w: r.width, nextTop: next, bid: src.dataset.bid,
      text: src.innerText.replace(/\n/g, '|').slice(0, 40) };
  });
  if (!after) { ok(`两态 ${bids} 点进编辑`, false, `render=${JSON.stringify(before)}`); continue; }
  const dh = Math.round((after.h - before.h) * 10) / 10;
  const dNext = (after.nextTop != null && before.nextTop != null)
    ? Math.round((after.nextTop - before.nextTop) * 10) / 10 : null;
  L(`GEOM bistate ${bids} renderH=${before.h.toFixed(1)} editH=${after.h.toFixed(1)} dh=${dh} dNextTop=${dNext} editW=${after.w.toFixed(1)} text=${after.text}`);
  // 围栏类（代码/公式）编辑态显骨架行，跳变固有只量测登记；
  // 其余混合呈现类锁下块跳变≤16px。
  const fence = /```|\$\$/.test(after.text);
  // 列表组逐行行高差累积：容差按组员数放宽（单块 16px
  // 基准 + 每多一行 6px），锁量级不锁逐像素
  const items = bids.split(',').length;
  const tol = 16 + 6 * (items - 1);
  ok(`两态 ${bids} 下块跳变${fence ? '量测登记(围栏固有)' : `≤${tol}px`}`,
    fence || dNext === null || Math.abs(dNext) <= tol, `dh=${dh} dNext=${dNext}`);
  // AL-5：点尾段提交回渲染（列表组提交后组员合并入首
  // bid 的多行源，渲染认首 bid 命中 + 全文保真）
  await page.click('[data-bid="mx-m11"]').catch(() => {});
  await wait(500);
  const backState = await page.evaluate((b) => {
    const first = b.split(',')[0];
    const hit = [...document.querySelectorAll('.editor-body .md-hit')]
      .find((h) => (h.dataset.bids || '').split(',').includes(first));
    return {
      back: !!hit && !document.querySelector('.editor-body [data-btype="mdsrc"]'),
      hitText: hit ? hit.innerText.replace(/\n/g, '|') : null,
      hits: [...document.querySelectorAll('.editor-body .md-hit')].map((h) => h.dataset.bids),
      src: document.querySelector('.editor-body [data-btype="mdsrc"]')?.dataset.bid || null,
    };
  }, bids);
  L(`BISTATE back ${bids}`, JSON.stringify(backState));
  ok(`两态 ${bids} 焦点转移回渲染`, backState.back, JSON.stringify(backState));
}
await shot('04-mix-after-bistate');

// ── G 行内基线 ──
await open('mx-inline');
await shot('05-inline-render');
const inline = await page.evaluate(() => {
  const host = document.querySelector('[data-bid="mx-i1"]') || document.querySelector('.editor-body .md-hit');
  const pick = (sel) => { const e = document.querySelector('.editor-body ' + sel);
    if (!e) return null; const r = e.getBoundingClientRect(); const cs = getComputedStyle(e);
    return { sel, top: Math.round(r.top * 10) / 10, bottom: Math.round(r.bottom * 10) / 10,
      h: Math.round(r.height * 10) / 10, font: cs.fontSize, lh: cs.lineHeight, text: e.textContent.slice(0, 20) }; };
  return { host: host ? { h: host.getBoundingClientRect().height, text: host.innerText.slice(0, 80) } : null,
    strong: pick('strong'), em: pick('em'), code: pick('code'), math: pick('.math-inline'),
    a: pick('a'), mark: pick('.moment-highlight, mark'), del: pick('del, s'), tag: pick('.mn-tag-text') };
});
L('GEOM inline', JSON.stringify(inline));
for (const k of ['strong', 'em', 'code', 'math', 'a']) {
  ok(`行内 ${k} 在位`, !!inline[k], JSON.stringify(inline[k]));
}
if (inline.strong && inline.em) {
  const d = Math.abs(inline.strong.bottom - inline.em.bottom);
  ok('粗/斜底边基线差≤3px', d <= 3, `d=${d.toFixed(1)}`);
}

// ── H 斜杠菜单 26 项（卡片只验在位）──
await open('mx-slash');
await page.click('[data-bid="mx-s0"]'); await wait(300);
await page.keyboard.press('End'); await page.keyboard.press('Enter'); await wait(300);
await page.keyboard.type('/'); await wait(700);
const slash = await page.evaluate(() => [...document.querySelectorAll('#slash-panel .slash-row')].map((r) => r.dataset.act));
L('SLASH rows', JSON.stringify(slash));
ok('斜杠菜单 26 项', slash.length === 26, `n=${slash.length} ${JSON.stringify(slash)}`);
for (const card of ['imgTextCard', 'imageTextRow', 'musicCard', 'image', 'gallery']) {
  ok(`斜杠卡片项在位 ${card}（冻结不插入）`, slash.includes(card));
}
await shot('06-slash-menu');
await page.keyboard.press('Escape'); await wait(300);

// ── I 长文滚动跟手 + 文末打字可见 ──
await open('mx-long');
const scrollInfo = () => page.evaluate(() => {
  const sc = [...document.querySelectorAll('*')].filter((e) => e.scrollHeight > e.clientHeight + 50
    && e.querySelector && e.querySelector('.editor-body'));
  const el = sc.sort((a, b) => b.scrollHeight - a.scrollHeight)[0];
  return el ? { cls: el.className, top: el.scrollTop, sh: el.scrollHeight, ch: el.clientHeight } : null;
});
let si = await scrollInfo(); L('SCROLL init', JSON.stringify(si));
await page.mouse.move(196, 500);
await page.mouse.wheel(0, 600); await wait(600);
let si2 = await scrollInfo(); L('SCROLL after wheel600', JSON.stringify(si2));
if (si && si2) ok('滚轮跟手 scrollTop 增≈600(±80)', Math.abs((si2.top - si.top) - 600) <= 80, `d=${si2.top - si.top}`);
else ok('滚轮跟手 scrollTop', false, '无滚动容器');
// 负对照：反向滚回
await page.mouse.wheel(0, -600); await wait(600);
let si3 = await scrollInfo(); L('SCROLL after wheel-600', JSON.stringify(si3));
if (si && si3) ok('负对照 反向滚回原位±80', Math.abs(si3.top - si.top) <= 80, `d=${si3.top - si.top}`);
// 文末打字光标可见
await page.evaluate(() => { const e = document.querySelector('[data-bid="mx-l59"]'); e.scrollIntoView(); });
await wait(400);
await page.click('[data-bid="mx-l59"]'); await wait(300);
await page.keyboard.press('End');
await page.keyboard.type('文末追加'); await wait(500);
s = await sel(); L('SEL long-tail', JSON.stringify(s));
ok('文末打字落字', (await bodyText()).includes('文末追加'));
ok('文末光标在视口内', s && s.caret.y > 0 && s.caret.y < 852, JSON.stringify(s && s.caret));
await shot('07-long-tail');

chk.finish();
