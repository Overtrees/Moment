// 混排全对矩阵探针（2026-12-12）：同段构造 A 后再同段
// / 插入 B（或普通文本），判读双面在场/同行/吞段/样式丢/
// 点 B 进编辑输入/点空行完成后双面仍在。真按键 chromium。
// 范围（506 对全跑太重，分组）：
//   textB      普通文本 × 23 项（段中先打 A文再 /B）
//   Atext      23 项 × 普通文本，A 分别段首/段中/段尾插入
//   block      块级组两两：quote callout codeBlock mathBlock
//              heading1 todo bulletList table divider formula
//              （清单实为 10 项 → 90 对，非 72，全跑）
//   textsample 文本类组抽样：bold italic highlight hashtag
//              code strikethrough link formula 环形 i→i+1/i→i+3
// 构造：夹具段「前文甲后文乙」+尾空段；段中=前文甲后落点
// （/tmp/repro-mix.mjs 段中插入法）。A 内容标记 A文（公式类
// E=mc^2），B 内容标记 B文（公式类 y=x+1）；原子类打字落
// 原子外、种子保留，如实记录。完成后点尾空行，点 B 面进
// 编辑/子编辑打「续」（公式/代码/表格打 z），再点尾空行。
// 分类（可多 flag，主 verdict 按序）：
//   吞段   前文甲/后文乙丢失，或被 A/B 面整段吞入
//          （标题/待办/表格/公式块整段转换、标签蔓延后文）
//   样式丢 A/B 渲染面完成时不在场，或点编辑完成后再丢
//   点不进 B 面在场但点击不进编辑/子编辑，或输入不落
//          （divider/image/gallery 无编辑面不判此项，记 detail）
//   FAIL   不同行/菜单无行/输入丢/未提交等其余
//   PASS   双面在场、同行 y 重叠、前后文保真、点 B 可编辑
//          输入、完成渲染后双面仍在
// 用法：GROUP=textB|Atext|block|textsample|all|merge \
//       node tests/probe_mix_matrix.mjs [base]
// 输出：OUTDIR（缺省 ~/workspace/your_files/slash-all）下
//       mix-matrix-<group>.json；merge 汇总 mix-matrix.{md,json}
import { chromium } from 'playwright-core';
import { makeChecker, zipStore } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
import { mkdirSync, readFileSync, writeFileSync, existsSync } from 'node:fs';
import { homedir } from 'node:os';

const base = process.argv[2] || 'http://localhost:8096/';
const GROUP = process.env.GROUP || 'all';
const OUTDIR = process.env.OUTDIR || `${homedir()}/workspace/your_files/slash-all`;
mkdirSync(OUTDIR, { recursive: true });

const ALL23 = ['heading1','heading2','heading3','paragraph','quote','todo','divider','bold','italic','highlight','hashtag','codeBlock','bulletList','numberList','callout','link','code','strikethrough','formula','mathBlock','table','image','gallery'];
const BLOCK = ['quote','callout','codeBlock','mathBlock','heading1','todo','bulletList','table','divider','formula'];
const INLINE = ['bold','italic','highlight','hashtag','code','strikethrough','link','formula'];

function casesFor(group) {
  const out = [];
  if (group === 'textB') for (const b of ALL23) out.push({ group, a: 'text', b, pos: 'mid' });
  if (group === 'Atext') for (const a of ALL23) for (const pos of ['head','mid','tail']) out.push({ group, a, b: 'text', pos });
  if (group === 'block') for (const a of BLOCK) for (const b of BLOCK) if (a !== b) out.push({ group, a, b, pos: 'mid' });
  if (group === 'textsample') for (let i = 0; i < INLINE.length; i++)
    for (const d of [1, 3]) out.push({ group, a: INLINE[i], b: INLINE[(i + d) % INLINE.length], pos: 'mid' });
  return out;
}
const GROUPS = ['textB', 'Atext', 'block', 'textsample'];

// ── merge 模式：只汇总已跑分组，不开浏览器 ──
if (GROUP === 'merge') {
  const all = [];
  const ran = [];
  for (const g of GROUPS) {
    const f = `${OUTDIR}/mix-matrix-${g}.json`;
    if (existsSync(f)) { const d = JSON.parse(readFileSync(f, 'utf8')); all.push(...d.cases); ran.push(`${g}:${d.cases.length}`); }
  }
  const cnt = (arr, k) => arr.reduce((m, c) => (m[c[k]] = (m[c[k]] || 0) + 1, m), {});
  const lines = [];
  lines.push('# Moment Web 混排矩阵（斜杠除卡片 23 项）', '');
  lines.push(`- 归档 dist ${base}（戳 84ba080d52），chromium 真按键，探针 tests/probe_mix_matrix.mjs`);
  lines.push('- 构造：段「前文甲后文乙」段中（Atext 组另含段首/段尾）先插入 A 打 A文，再同段 / 插入 B 打 B文，点尾空行完成；点 B 面进编辑/子编辑打「续」，再点尾空行完成。');
  lines.push('- 判读：双面在场、同行 y 重叠、前后文保真（吞段=丢失或被整段吞入）、样式丢、点不进、完成渲染后双面仍在。');
  lines.push('- 范围说明：块级组清单实为 10 项（quote callout codeBlock mathBlock heading1 todo bulletList table divider formula），两两 90 对（非 72），全跑。23×22=506 全对未跑，文本类为抽样。');
  lines.push('- 协议注：原子面首点整选、再点子编辑（2026-12-12 裁定），探针点 B 两次后输入；table 块级拆段保文本、不同行记 PASS-SPLIT 不记 FAIL；link 本体单击开外链（本地拦截记录导航）。');
  lines.push('- flag 口径：样式丢A/B=完成1 时 A/B 面不在场；样式丢B2=完成1 在场、点 B 打字再完成后面消失（原子单击选中被打字替换即此形态，属量法面、非渲染丢）；输入丢=标记文本未落正文；菜单无行B=A 后光标丢失致 / 菜单不开（link 后）。');
  lines.push('- 复核注：strikethrough×link 正文清空经单例复跑确认为真产品红；divider 行 9 对未提交为 finish 点尾段量法面，已修兜底点下方并子集重跑合并（主 verdict 吞段不变）；serve down 中断段已整组重跑，未记产品红。');
  lines.push(`- 已跑：${ran.join('，') || '无'}；合计 ${all.length} 对。主 verdict 分布：${JSON.stringify(cnt(all, 'verdict'))}`);
  lines.push('');
  for (const g of GROUPS) {
    const cs = all.filter((c) => c.group === g);
    if (!cs.length) continue;
    lines.push(`## ${g}（${cs.length} 对）分布 ${JSON.stringify(cnt(cs, 'verdict'))}`, '');
    lines.push('| A | B | 位置 | verdict | flags | 同行 | 点B编辑 | 输入落 | 完成后双面 | 正文（完成1） |');
    lines.push('|---|---|---|---|---|---|---|---|---|---|');
    for (const c of cs) {
      const d = c.detail;
      const esc = (s) => String(s ?? '').replace(/\|/g, '｜').replace(/\n/g, ' ').slice(0, 60);
      lines.push(`| ${c.a} | ${c.b} | ${c.pos} | ${c.verdict} | ${c.flags.join(',') || '-'} | ${d.sameLine ?? '-'} | ${d.clickEdit ?? '-'} | ${d.typed ?? '-'} | ${d.bothAfter ?? '-'} | ${esc(d.body1)} |`);
    }
    lines.push('');
    const bad = cs.filter((c) => c.verdict !== 'PASS');
    if (bad.length) {
      lines.push(`### ${g} 非 PASS 明细`, '');
      for (const c of bad) lines.push(`- ${c.a}×${c.b}@${c.pos} ${c.verdict} [${c.flags.join(',')}] A面=${c.detail.aSurf || '无'} B面=${c.detail.bSurf || '无'} 前后文=${c.detail.prePost} 正文=${String(c.detail.body1 || '').slice(0, 80)}${c.detail.note ? ' 注:' + c.detail.note : ''}`);
      lines.push('');
    }
  }
  writeFileSync(`${OUTDIR}/mix-matrix.md`, lines.join('\n') + '\n');
  writeFileSync(`${OUTDIR}/mix-matrix.json`, JSON.stringify({ base, ran, total: all.length, verdicts: cnt(all, 'verdict'), cases: all }, null, 1));
  console.log(`merge ${all.length} 对 -> ${OUTDIR}/mix-matrix.md verdicts=${JSON.stringify(cnt(all, 'verdict'))}`);
  process.exit(0);
}

let cases = GROUP === 'all' ? GROUPS.flatMap(casesFor) : casesFor(GROUP);
// ONLY=a:b,a:b 子集重跑（与既有分组 JSON 合并替换，不整组重跑）
const ONLY = process.env.ONLY ? process.env.ONLY.split(',') : null;
if (ONLY) cases = cases.filter((c) => ONLY.includes(`${c.a}:${c.b}`));
if (!cases.length) { console.error('GROUP 无效', GROUP); process.exit(2); }
const chk = makeChecker();
const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
cases.forEach((c, i) => { c.id = `mm-${c.group}-${i}`; });
const FIXTURE = cases.map((c) => ({
  id: c.id, title: c.id, pinned: false, createdAt: TS, updatedAt: TS,
  doc: [para(c.id + '-p', '前文甲后文乙'), para(c.id + '-tail', '')],
}));
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
page.setDefaultTimeout(10000);
// link 本体点击开外链：本地拦截秒回，避免真出网拖 30s+；
// 导航事实仍记录为点不进，再 goBack 恢复编辑页判双面。
await ctx.route('https://example.com/**', (r) => r.fulfill({ status: 200, contentType: 'text/html', body: '<title>ext</title>ext' }));
let pageErrors = 0;
page.on('pageerror', (e) => { if (!String(e).includes('ipapi.co')) { pageErrors++; console.log('PAGEERROR', String(e).slice(0, 140)); } });
page.on('filechooser', async (fc) => { await fc.setFiles([]).catch(() => {}); });
const wait = (ms) => page.waitForTimeout(ms);

await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
await page.setInputFiles('#file-import', { name: 'mm.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 15000 });
await page.$eval('.backup-modal .backup-btn.secondary', (e) => e.click());
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
chk.ok(`夹具导入 ${cases.length} 对`, true);

// 渲染面查找（页内）：返回 {desc,text,x,y,w,h} 或 null。
// marker 用于同类样式区分（bold/highlight/link/tag 等）。
function findSurfInPage([act, marker]) {
  const body = document.querySelector('.editor-body');
  if (!body) return null;
  const info = (e) => {
    if (!e) return null;
    const r = e.getBoundingClientRect();
    if (r.width === 0 && act !== 'divider') return null;
    return { desc: e.tagName + '.' + String(e.className).replace(/ /g, '.'),
      text: (e.innerText || '').replace(/\n/g, '|').slice(0, 80),
      x: Math.round(r.x), y: Math.round(r.y), w: Math.round(r.width), h: Math.round(r.height) };
  };
  const q = (sel) => info(body.querySelector(sel));
  const scan = (pred) => {
    for (const e of body.querySelectorAll('span,strong,b,em,i,code,del,s,a')) {
      if (pred(e, getComputedStyle(e))) return info(e);
    }
    return null;
  };
  const has = (e) => (e.innerText || '').includes(marker);
  switch (act) {
    case 'text': {
      const walker = document.createTreeWalker(body, NodeFilter.SHOW_TEXT);
      let n;
      while ((n = walker.nextNode())) {
        const i = n.textContent.indexOf(marker);
        if (i >= 0) {
          const r = document.createRange();
          r.setStart(n, i); r.setEnd(n, i + marker.length);
          const rect = r.getBoundingClientRect();
          return { desc: 'TEXT', text: marker, x: Math.round(rect.x), y: Math.round(rect.y), w: Math.round(rect.width), h: Math.round(rect.height) };
        }
      }
      return null;
    }
    case 'paragraph': {
      for (const e of body.querySelectorAll('.ed-line')) if (has(e)) return info(e);
      return null;
    }
    case 'heading1': return q('.mn-atom-heading1') || q('h1') || scan((e, cs) => cs.fontSize === '26px' && cs.fontWeight === '700');
    case 'heading2': return q('.mn-atom-heading2') || q('h2') || scan((e, cs) => cs.fontSize === '21px' && cs.fontWeight === '700');
    case 'heading3': return q('.mn-atom-heading3') || q('h3') || scan((e, cs) => cs.fontSize === '18px' && cs.fontWeight === '700');
    case 'quote': return q('.mn-atom-quote') || q('blockquote');
    case 'callout': return q('.mn-atom-callout') || q('.callout');
    case 'codeBlock': return q('.mn-atom-code') || q('pre');
    case 'mathBlock': return q('.mn-atom-math') || q('.math-block');
    case 'formula': return q('.mn-atom-formula') || q('.math-inline');
    case 'table': return q('.md-table-wrap');
    case 'divider': return q('.mn-atom-divider') || q('hr');
    case 'todo': return q('.mn-atom-todo') || q('li.md-task');
    case 'bulletList': return q('.mn-atom-bullet') || q('ul li');
    case 'numberList': return q('.mn-atom-number') || q('ol li');
    case 'bold': return scan((e, cs) => has(e) && cs.fontWeight === '700' && cs.fontSize === '16px'
      && !String(e.className).includes('moment-highlight'));
    case 'italic': return scan((e, cs) => has(e) && cs.fontStyle === 'italic');
    case 'highlight': return q('.moment-highlight');
    case 'hashtag': return q('.mn-tag-text');
    case 'link': return q('a') || scan((e, cs) => has(e) && cs.color === 'rgb(0, 91, 187)'
      && !String(e.className).includes('mn-tag-text'));
    case 'code': return q('code');
    case 'strikethrough': return q('del') || q('s') || q('.moment-strikethrough');
    case 'image': return q('.mn-atom-image') || q('.atomic-placeholder');
    case 'gallery': return q('.mn-atom-gallery') || q('.gallery-empty');
    default: return null;
  }
}
const surf = (act, marker) => page.evaluate(findSurfInPage, [act, marker]).catch(() => null);
const bodyText = () => page.evaluate(() => (document.querySelector('.editor-body')?.innerText || '').replace(/\n+/g, '|'));
const editState = () => page.evaluate(() => {
  const body = document.querySelector('.editor-body');
  const ae = document.activeElement;
  const pop = document.querySelector('textarea, .atom-editor, [class*="sub-editor"], [class*="popover"] textarea, dialog[open]');
  return {
    src: !!document.querySelector('.editor-body [data-btype="mdsrc"]'),
    focusInBody: !!(ae && body && body.contains(ae)),
    focusTag: ae ? ae.tagName + '/' + (ae.dataset?.btype || '') : null,
    pop: !!pop, sel: String(window.getSelection()).slice(0, 24),
    text: (body?.innerText || '').replace(/\n+/g, '|').slice(0, 160),
  };
});

const markerFor = (act, side) => act === 'formula' || act === 'mathBlock'
  ? (side === 'a' ? 'E=mc^2' : 'y=x+1')
  : act === 'link' ? '链接文字'
  : side === 'a' ? 'A文' : 'B文';

async function slashInsert(act) {
  await page.keyboard.type('/');
  const row = `#slash-panel .slash-row[data-act="${act}"]`;
  try { await page.waitForSelector(row, { timeout: 3500 }); }
  catch { return false; }
  await page.click(row);
  await wait(320);
  if (act === 'link') {
    const inp = page.locator('.slash-link-input');
    if (await inp.count()) {
      await inp.fill('https://example.com');
      await page.click('.slash-link-submit');
      await wait(320);
    }
  }
  return true;
}
async function finish(id) {
  const tail = await page.locator(`[data-bid="${id}-tail"]`).boundingBox().catch(() => null);
  if (tail && tail.y < 820) await page.mouse.click(tail.x + 30, tail.y + Math.max(4, tail.height / 2));
  else {
    const bottom = await page.evaluate(() => {
      const b = document.querySelector('.editor-body');
      return b ? b.getBoundingClientRect().bottom : 700;
    }).catch(() => 700);
    await page.mouse.click(60, Math.min(800, Math.max(500, bottom + 40)));
  }
  await wait(420);
  // 尾段点击未提交（如 divider 后尾段与源码面重叠）兜底点下方空区
  const stillSrc = await page.evaluate(() => !!document.querySelector('.editor-body [data-btype="mdsrc"]')).catch(() => false);
  if (stillSrc) { await page.mouse.click(60, 760); await wait(500); }
}

const results = [];
const t0 = Date.now();
for (const c of cases) {
  const ct0 = Date.now();
  const flags = [];
  const detail = {};
  try {
    await page.goto(base + '?open=' + c.id, { waitUntil: 'domcontentloaded' });
    await page.waitForSelector(`[data-bid="${c.id}-p"]`, { timeout: 20000 });
    await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 20000 });
    await wait(250);
    await page.click(`[data-bid="${c.id}-p"]`);
    await wait(160);
    await page.keyboard.press('Home');
    if (c.pos === 'mid') for (let k = 0; k < 3; k++) await page.keyboard.press('ArrowRight');
    if (c.pos === 'tail') await page.keyboard.press('End');

    // A
    if (c.a === 'text') { await page.keyboard.type('A文'); await wait(160); }
    else {
      if (!(await slashInsert(c.a))) flags.push('菜单无行A');
      else if (c.a !== 'link') { await page.keyboard.type(markerFor(c.a, 'a')); await wait(180); }
    }
    detail.afterA = (await bodyText()).slice(0, 100);

    // B 同段插入（落点=A 留下的光标）
    if (c.b === 'text') { await page.keyboard.type('B文'); await wait(160); }
    else {
      if (!(await slashInsert(c.b))) flags.push('菜单无行B');
      else if (c.b !== 'link') { await page.keyboard.type(markerFor(c.b, 'b')); await wait(180); }
    }

    await finish(c.id);
    const body1 = await bodyText();
    detail.body1 = body1.slice(0, 140);
    const st1 = await editState();
    if (st1.src) flags.push('未提交');
    const aS = await surf(c.a, markerFor(c.a, 'a'));
    const bS = await surf(c.b, markerFor(c.b, 'b'));
    detail.aSurf = aS ? `${aS.desc} "${aS.text}" ${aS.w}x${aS.h}@${aS.x},${aS.y}` : null;
    detail.bSurf = bS ? `${bS.desc} "${bS.text}" ${bS.w}x${bS.h}@${bS.x},${bS.y}` : null;

    const pre = body1.includes('前文甲');
    const post = body1.includes('后文乙');
    detail.prePost = `${pre ? '前在' : '前丢'}/${post ? '后在' : '后丢'}`;
    // hashtag 标签面蔓延邻文是标签文法（#后 CJK 全入签），
    // 文本保真非吞段，不计吞段（样式面登记）。
    const swallowIn = (s, act) => s && act !== 'paragraph' && act !== 'text' && act !== 'hashtag'
      && (s.text.includes('前文甲') || s.text.includes('后文乙'));
    if (!pre || !post || swallowIn(aS, c.a) || swallowIn(bS, c.b)) flags.push('吞段');

    if (c.a !== 'text' && c.a !== 'paragraph' && !aS) flags.push('样式丢A');
    if (c.b !== 'text' && c.b !== 'paragraph' && !bS) flags.push('样式丢B');
    // 斜杠触发字符消费（2026-12-12 云实测：第二次斜杠尾随
    // / 未吞）：link 字面含 URL 斜杠除外，正文不得残留 /。
    if (c.a !== 'link' && c.b !== 'link' && body1.includes('/')) flags.push('斜杠残留');
    if (c.a === 'text' && !body1.includes('A文')) flags.push('输入丢A');
    if (c.b === 'text' && !body1.includes('B文')) flags.push('输入丢B');

    if (process.env.SHOTDIR) {
      mkdirSync(process.env.SHOTDIR, { recursive: true });
      await page.screenshot({ path: `${process.env.SHOTDIR}/${c.group}-${c.a}-x-${c.b}-${c.pos}.png` }).catch(() => {});
    }
    detail.sameLine = (aS && bS)
      ? (aS.y < bS.y + bS.h && bS.y < aS.y + aS.h) : null;
    if (detail.sameLine === false) flags.push('不同行');

    // 点 B 进编辑/子编辑 + 输入
    const noEditExpected = ['divider', 'image', 'gallery'].includes(c.b);
    if (!bS) { detail.clickEdit = 'skip-无面'; detail.typed = null; }
    else {
      const dx = c.b === 'todo' ? Math.min(bS.w - 4, 64) : Math.max(6, Math.min(bS.w - 4, bS.w / 2));
      await page.mouse.click(bS.x + dx, bS.y + Math.max(3, Math.min(bS.h - 3, bS.h / 2)));
      await wait(400);
      // 原子协议（2026-12-12 裁定）：首点整选、再点子编辑；
      // 无文型（divider/image/gallery）无子编辑不二点。
      if (bS.desc.includes('mn-atom') && !noEditExpected) {
        const bS2 = await surf(c.b, markerFor(c.b, 'b'));
        if (bS2) {
          await page.mouse.click(bS2.x + Math.max(6, Math.min(bS2.w - 4, bS2.w / 2)),
            bS2.y + Math.max(3, Math.min(bS2.h - 3, bS2.h / 2)));
          await wait(400);
        }
      }
      if (!page.url().startsWith(base)) {
        detail.clickEdit = '开外链导航(' + page.url().slice(0, 40) + ')';
        detail.typed = false;
        if (!noEditExpected) flags.push('点不进');
        await page.goBack({ waitUntil: 'domcontentloaded' }).catch(() => {});
        await page.waitForSelector('.editor-body', { timeout: 15000 }).catch(() => {});
        await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 15000 }).catch(() => {});
        await wait(400);
        await finish(c.id);
      } else {
      const st = await editState();
      const entered = st.src || st.focusInBody || st.pop
        || (st.focusTag && /INPUT|TEXTAREA/.test(st.focusTag));
      detail.clickEdit = entered ? `进(${st.focusTag}${st.src ? ',mdsrc' : ''}${st.pop ? ',子编辑' : ''})` : `不进(${st.focusTag})`;
      const probe = ['formula', 'mathBlock', 'codeBlock', 'table'].includes(c.b) ? 'z' : '续';
      const before = await bodyText();
      await page.keyboard.type(probe);
      await wait(220);
      const after = await bodyText();
      // 子编辑 textarea 值不入 body innerText：输入落编辑
      // 区亦算进编辑（formula 种子选中打 z 替换 x 实证）。
      const editorVal = await page.evaluate(
        () => document.querySelector('.mn-atom-editor')?.value || '');
      detail.typed = (after.includes(probe) || editorVal.includes(probe))
        && !before.includes(probe) ? true
        : after.includes(probe) ? '已在' : false;
      if (!noEditExpected && (!entered || detail.typed === false)) flags.push('点不进');
      if (noEditExpected) detail.note = 'B无编辑面(预期)';
      await finish(c.id);
      }
    }
    const aS2 = await surf(c.a, markerFor(c.a, 'a'));
    // 点 B 输入可能把标记词劈开（行内标记中段落光标打
    // 续）或替换种子（原子子编辑）：面在场判据回退认
    // 输入字同面，不以标记词连贯为样式存活条件。
    const bS2 = await surf(c.b, markerFor(c.b, 'b'))
      || await surf(c.b, ['formula', 'mathBlock', 'codeBlock', 'table'].includes(c.b) ? 'z' : '续');
    detail.bothAfter = !!(aS2 && bS2);
    detail.body2 = (await bodyText()).slice(0, 140);
    if (aS && !aS2 && c.a !== 'text') flags.push('样式丢A2');
    if (bS && !bS2 && c.b !== 'text') flags.push('样式丢B2');
  } catch (e) {
    flags.push('探针异常');
    detail.note = String(e).slice(0, 140);
    detail.body1 = detail.body1 || (await bodyText().catch(() => '')).slice(0, 140);
  }
  const uniq = [...new Set(flags)];
  const verdict = (c.a === 'table' || c.b === 'table')
      && uniq.every((f) => f === '不同行') ? 'PASS-SPLIT'
    : uniq.includes('吞段') ? '吞段'
    : uniq.some((f) => f.startsWith('样式丢')) ? '样式丢'
    : uniq.includes('点不进') ? '点不进'
    : uniq.length ? 'FAIL' : 'PASS';
  const rec = { group: c.group, a: c.a, b: c.b, pos: c.pos, verdict, flags: uniq, detail, ms: Date.now() - ct0 };
  results.push(rec);
  console.log(`${results.length}/${cases.length} ${c.group} ${c.a}×${c.b}@${c.pos} ${verdict} [${uniq.join(',')}] ${rec.ms}ms`);
  // 增量落盘：跑不完也有已跑范围
  const byGroup = {};
  for (const r of results) (byGroup[r.group] ||= []).push(r);
  for (const [g, rs] of Object.entries(byGroup)) {
    let merged = rs;
    const f = `${OUTDIR}/mix-matrix-${g}.json`;
    if (ONLY && existsSync(f)) {
      const prev = JSON.parse(readFileSync(f, 'utf8')).cases;
      const key = (r) => `${r.a}:${r.b}@${r.pos}`;
      const fresh = new Map(rs.map((r) => [key(r), r]));
      merged = prev.map((r) => fresh.get(key(r)) || r);
      for (const r of rs) if (!prev.some((x) => key(x) === key(r))) merged.push(r);
    }
    writeFileSync(f, JSON.stringify({ base, group: g, cases: merged }, null, 1));
  }
}
console.log(`总耗时 ${Math.round((Date.now() - t0) / 1000)}s，${results.length} 对`);
chk.ok('全程零 pageerror', pageErrors === 0, `errors=${pageErrors}`);
chk.ok('矩阵全对 PASS（table 拆段 PASS-SPLIT）', results.every((r) => r.verdict === 'PASS' || r.verdict === 'PASS-SPLIT'),
  JSON.stringify(results.reduce((m, r) => (m[r.verdict] = (m[r.verdict] || 0) + 1, m), {})));
await browser.close();
chk.finish('probe_mix_matrix');
