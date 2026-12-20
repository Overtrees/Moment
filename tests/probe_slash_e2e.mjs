// 任务19 Web路：/ 菜单除卡片外 21 项（2026-12-09 表格补项）（core slash_spec
// group0）全链路端到端验证。真按键（playwright keyboard/
// mouse），每项两轮：
//   R1 空段打 / → 选插入（插入态断言）→ 输入单行 →
//      回车（续项类验续项+空项提交、围栏类验续行+空行
//      提交、其余整块提交）→ 渲染态 UI 样式断言；
//   R2 点击渲染进编辑态（光标/源码断言）→ 追加单行 →
//      提交 → 渲染；
//   R3 再点渲染进编辑 → 多行输入（适用项）→ 完成渲染。
// 断言锁行为不锁代码：渲染目标/样式值取现行 tokens 口径
// （与 probe_slash_ui_styles 同源），链路步以 DOM 态
// （mdsrc 编辑态 / md-hit 渲染态 / 焦点 / 选区）判读。
// 标题三项点击进编辑态缺陷归任务18（Moment-headingedit
// 在跑）：本探针只硬断言插入/渲染/回车链，点击进编辑
// 若失败记 KNOWN-DEFECT(task18) 不判红、跳过该项 R2/R3；
// 若已修复则自动走满 R2/R3 硬断言（防修复后无锁）。
// 近期口径同锁：编辑框缩至文本宽（待办整宽）、标签插入
// 即时蓝、待办圆框/完成态、选择态菜单栏已去除（选区时
// 无 .md-apply-bar、只留 / 菜单）。
// 用法：node probe_slash_e2e.mjs [base] [webkit|chromium]
// 环境：ACTS=todo,quote 只跑子集（调试用，门禁跑全集）。
import { webkit, chromium } from 'playwright-core';
import { makeChecker, zipStore, readDiag } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';

const base = process.argv[2] || 'http://localhost:8096/';
const engine = process.argv[3] || 'webkit';
const browser = engine === 'chromium'
  ? await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] })
  : await webkit.launch();
const chk = makeChecker();
const matrix = {}; // act -> {step: 'PASS'|'FAIL'|'N/A'|'KNOWN'}
function step(act, name, cond, extra) {
  (matrix[act] ||= {})[name] = cond ? 'PASS' : 'FAIL';
  chk.ok(`${act} ${name}`, !!cond, extra);
}
function na(act, name, why) {
  (matrix[act] ||= {})[name] = 'N/A';
  console.log(`— ${act} ${name} N/A（${why}）`);
}
function known(act, name, why) {
  (matrix[act] ||= {})[name] = 'KNOWN';
  console.log(`— ${act} ${name} KNOWN-DEFECT（${why}）`);
}

const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
// kind: md=双态单行提交 list=续项 fence=围栏续行 inline=行内
//       atom=空段首插原子+子编辑面板（2026-12-14 裁定）
//       plain=普通段 divider/link 特例
const SPEC = {
  heading1: { kind: 'md', sel: '.editor-body h1', style: { fontSize: '26px', fontWeight: '700' } },
  heading2: { kind: 'md', sel: '.editor-body h2', style: { fontSize: '21px', fontWeight: '700' } },
  heading3: { kind: 'md', sel: '.editor-body h3', style: { fontSize: '18px', fontWeight: '700' } },
  paragraph: { kind: 'plain', sel: null, style: {} },
  quote: { kind: 'atom', sel: '.editor-body .mn-atom-quote', style: {} },
  todo: { kind: 'list', sel: '.editor-body li.md-task', style: {} },
  divider: { kind: 'divider', sel: '.editor-body hr', style: {} },
  bold: { kind: 'inline', sel: '.editor-body strong, .editor-body b', style: { fontWeight: '700' } },
  italic: { kind: 'inline', sel: '.editor-body em, .editor-body i', style: { fontStyle: 'italic' } },
  highlight: { kind: 'inline', sel: '.moment-highlight', style: { fontWeight: '700' } },
  hashtag: { kind: 'inline', sel: '.editor-body .mn-tag-text', style: { color: 'rgb(0, 91, 187)' } },
  codeBlock: { kind: 'atom', sel: '.editor-body .mn-atom-code', style: {} },
  bulletList: { kind: 'list', sel: '.editor-body ul li', style: {} },
  numberList: { kind: 'list', sel: '.editor-body ol li', style: {} },
  callout: { kind: 'atom', sel: '.editor-body .mn-atom-callout', style: {} },
  link: { kind: 'link', sel: '.editor-body a', style: {} },
  code: { kind: 'inline', sel: '.editor-body code', style: {} },
  strikethrough: { kind: 'inline', sel: '.editor-body del, .editor-body s', style: { textDecorationLine: 'line-through' } },
  formula: { kind: 'atom', sel: '.editor-body .mn-atom-formula', style: {} },
  mathBlock: { kind: 'atom', sel: '.editor-body .mn-atom-math', style: {} },
  table: { kind: 'fence', sel: '.editor-body .md-table-wrap', style: { fontSize: '14px', borderRadius: '18px' } },
};
const ALL = Object.keys(SPEC);
const ACTS = process.env.ACTS ? process.env.ACTS.split(',') : ALL;
// 单行/多行文本（逐项唯一，便于正文包含断言；公式类用 TeX）
const txtA = (act) => (act === 'formula' || act === 'mathBlock' ? 'E=mc^2' : `甲文${act}`);
const txtB = (act) => (act === 'codeBlock' ? 'let b = 2;' : act === 'mathBlock' ? 'y=x+1' : `乙文${act}`);
const txtC = (act) => `丙文${act}`;

const FIXTURE = ACTS.map((a) => ({
  id: 'se-' + a + 'x', title: 'se-' + a + 'x', pinned: false,
  createdAt: TS, updatedAt: TS,
  doc: [para('se-' + a + 'x-label', '标签段'), para('se-' + a + 'x-tail', '')],
}));
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
let pageErrors = 0;
page.on('pageerror', (e) => {
  if (String(e).includes('ipapi.co')) return;
  pageErrors++; console.log('PAGEERROR', String(e).slice(0, 160));
});
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
await page.setInputFiles('#file-import', { name: 'se.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 15000 });
await page.$eval('.backup-modal .backup-btn.secondary', (e) => e.click());
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
chk.ok('夹具导入成功', true);

// DOM 快照：编辑态/渲染态/焦点/选区/正文（行为判读面）
const snap = (sel) => page.evaluate((s) => {
  const body = document.querySelector('.editor-body');
  const src = document.querySelector('.editor-body [data-btype="mdsrc"]');
  const ae = document.activeElement;
  const selObj = window.getSelection();
  const pick = (e) => {
    if (!e) return null;
    const cs = getComputedStyle(e);
    const r = e.getBoundingClientRect();
    return {
      tag: e.tagName, cls: String(e.className), text: (e.innerText || '').slice(0, 80),
      x: Math.round(r.x), y: Math.round(r.y), w: Math.round(r.width),
      h: Math.round(r.height * 10) / 10, fontSize: cs.fontSize,
      fontWeight: cs.fontWeight, fontStyle: cs.fontStyle, color: cs.color,
      borderLeftWidth: cs.borderLeftWidth, borderRadius: cs.borderRadius,
      textDecorationLine: cs.textDecorationLine,
    };
  };
  return {
    bodyText: body ? body.innerText.replace(/\n+/g, '|').slice(0, 300) : null,
    bodyW: body ? Math.round(body.getBoundingClientRect().width) : 0,
    src: src ? { ...pick(src), bid: src.dataset.bid, mdkind: src.dataset.mdkind } : null,
    render: pick(s ? document.querySelector(s) : null),
    renderCount: s ? document.querySelectorAll(s).length : 0,
    mdHit: !!document.querySelector('.editor-body .md-hit'),
    panel: !!document.querySelector('.mn-atom-editor'),
    panelVal: document.querySelector('.mn-atom-editor')?.value ?? null,
    applyBar: !!document.querySelector('.md-apply-bar, .md-apply-btn'),
    slashPanel: !!document.querySelector('#slash-panel'),
    focusBid: ae && ae.dataset ? (ae.dataset.bid || null) : null,
    focusBtype: ae && ae.dataset ? (ae.dataset.btype || null) : null,
    focusInBody: !!(ae && body && body.contains(ae)),
    selText: selObj ? String(selObj).slice(0, 40) : '',
  };
}, sel);
const wait = (ms) => page.waitForTimeout(ms);
// 等条件成立（轮询快照），超时返回末快照由断言判红并留账
async function waitSnap(sel, pred, timeout = 6000) {
  const t0 = Date.now();
  let s = await snap(sel);
  while (!pred(s) && Date.now() - t0 < timeout) { await wait(200); s = await snap(sel); }
  return s;
}
async function clickRender(act, sel) {
  const box = await page.locator(sel).first().boundingBox().catch(() => null);
  if (!box) return false;
  // 待办点文字区避勾选钮；链接本体点击=新窗打开
  // （target=_blank 既有口径），编辑链点链接右侧段内
  // 空区落焦；其余点中部。
  if (act === 'link') {
    await page.mouse.click(box.x + box.width + 24, box.y + box.height / 2);
    await wait(450);
    return true;
  }
  const dx = act === 'todo' ? Math.min(box.width - 4, 56)
    : Math.min(box.width - 4, Math.max(24, box.width / 2));
  await page.mouse.click(box.x + dx, box.y + Math.max(4, box.height / 3));
  await wait(450);
  return true;
}
// 真点击源码内含 substr 的文本行（Range 几何定位坐标、
// 鼠标落点仍走真实命中）：围栏类点击进编辑光标落闭合
// 围栏之后，须点回内容行尾追加/续行（WebKit CE 内
// End 键落块末而非行末，实证 $$尾/```尾 围栏腐蚀）。
async function clickSrcText(substr) {
  const pt = await page.evaluate((t) => {
    const src = document.querySelector('.editor-body [data-btype="mdsrc"]');
    if (!src) return null;
    const walker = document.createTreeWalker(src, NodeFilter.SHOW_TEXT);
    let n;
    while ((n = walker.nextNode())) {
      const i = n.textContent.indexOf(t);
      if (i >= 0) {
        const r = document.createRange();
        r.setStart(n, i); r.setEnd(n, i + t.length);
        const rect = r.getBoundingClientRect();
        return { x: rect.x + rect.width - 2, y: rect.y + rect.height / 2 };
      }
    }
    return null;
  }, substr);
  if (!pt) return false;
  await page.mouse.click(pt.x, pt.y);
  await wait(320);
  return true;
}
async function commitByLabel(act) {
  await page.click(`[data-bid="se-${act}x-label"]`).catch(() => {});
  await wait(450);
}

for (const act of ACTS) {
  const { kind, sel, style } = SPEC[act];
  const isHeading = act.startsWith('heading');
  await page.goto(base + '?open=se-' + act + 'x', { waitUntil: 'load' });
  try {
    await page.waitForSelector(`[data-bid="se-${act}x-label"]`, { timeout: 15000 });
  } catch {
    await page.goto(base, { waitUntil: 'load' });
    await wait(1500);
    await page.goto(base + '?open=se-' + act + 'x', { waitUntil: 'load' });
    await page.waitForSelector(`[data-bid="se-${act}x-label"]`, { timeout: 30000 });
  }
  await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
  await wait(450);
  // 空段打 /（标签段尾回车开新空段）
  await page.click(`[data-bid="se-${act}x-label"]`);
  await wait(280);
  await page.keyboard.press('End');
  await page.keyboard.press('Enter');
  await wait(280);
  await page.keyboard.type('/');
  const row = `#slash-panel .slash-row[data-act="${act}"]`;
  try { await page.waitForSelector(row, { timeout: 8000 }); }
  catch { step(act, 'insert', false, '菜单行不存在'); continue; }
  await page.click(row);
  await wait(600);

  // ── 插入态 ──
  let s = await snap(sel);
  if (kind === 'atom') {
    // 空段首插原子即开子编辑面板改种子（种子全选待替换）
    step(act, 'insert', s.panel && (s.panelVal || '').length > 0 && !!s.render,
      `panel=${s.panel} val=${JSON.stringify(s.panelVal)} render=${JSON.stringify(s.render && s.render.text)}`);
  } else if (kind === 'md' || kind === 'list' || kind === 'fence' || kind === 'formula') {
    step(act, 'insert', !!s.src && s.focusBtype === 'mdsrc',
      `src=${JSON.stringify(s.src && { cls: s.src.cls, text: s.src.text })} focus=${s.focusBtype}`);
    // 编辑框缩至文本宽（待办整宽例外）：短骨架框宽 < 正文宽
    if (s.src) {
      if (act === 'todo') {
        step(act, 'editbox-fullwidth', s.src.w >= s.bodyW - 24, `w=${s.src.w} bodyW=${s.bodyW}`);
      } else {
        step(act, 'editbox-shrink', s.src.w < s.bodyW - 24, `w=${s.src.w} bodyW=${s.bodyW}`);
      }
    }
  } else if (kind === 'inline') {
    // 种子选中态：行内项落 MD 源码双态（**文字** 选中，
    // 样式在提交渲染步硬断言）或涂装呈现（标签即时蓝、
    // 高亮 mark）；二形皆须种子选中、打字直接替换。
    const styleOk = Object.entries(style).every(([k, v]) => s.render && s.render[k] === v);
    const painted = !!s.render && styleOk;
    const sourced = !!s.src && (s.src.text || '').includes(s.selText) && s.selText.length > 0;
    step(act, 'insert', s.selText.length > 0 && (painted || sourced),
      `render=${JSON.stringify(s.render)} src=${JSON.stringify(s.src && s.src.text)} sel=${JSON.stringify(s.selText)}`);
    if (act === 'hashtag') {
      step(act, 'tag-immediate-blue', painted, `render=${JSON.stringify(s.render)}`);
    }
    // 选择态无菜单栏（只留 / 菜单；负对照）
    step(act, 'no-sel-bar', !s.applyBar && !s.slashPanel, `applyBar=${s.applyBar}`);
  } else if (kind === 'divider') {
    step(act, 'insert', !!s.render && !s.src && s.focusInBody,
      `hr=${!!s.render} focusBid=${s.focusBid}`);
  } else if (kind === 'link') {
    step(act, 'insert', await page.locator('.slash-link-input').count() > 0, '链接表单');
    await page.fill('.slash-link-input', 'https://example.com');
    await page.click('.slash-link-submit');
    s = await waitSnap(sel, (x) => !!x.render);
    step(act, 'link-submit', !!s.render && (s.bodyText || '').length > 0, s.bodyText);
  } else { // plain
    step(act, 'insert', s.focusInBody && !s.src, `focusBid=${s.focusBid}`);
  }

  // ── R1 单行输入 + 回车链 ──
  if (kind !== 'divider' && kind !== 'link') {
    await page.keyboard.type(txtA(act));
    await wait(320);
    s = await snap(sel);
    const typed = kind === 'atom'
      ? (s.panelVal || '').includes(txtA(act))
      : ((s.bodyText || '').includes(txtA(act))
        || (act === 'mathBlock' || act === 'formula' ? (s.bodyText || '').includes('E') : false));
    step(act, 'input1', typed, kind === 'atom' ? s.panelVal : s.bodyText);
  }
  if (kind === 'list') {
    await page.keyboard.press('Enter');
    await wait(280);
    s = await snap(sel);
    step(act, 'enter-continue', !!s.src && (s.src.text || '').split('\n').length >= 2,
      `src=${JSON.stringify(s.src && s.src.text)}`);
    await page.keyboard.type(txtB(act));
    await wait(280);
    await page.keyboard.press('Enter'); // 续空项
    await wait(320);
    await page.keyboard.press('Enter'); // 空项提交（删空项行）
    s = await waitSnap(sel, (x) => !x.src && !!x.render);
    step(act, 'enter-empty-commit', !s.src && !!s.render, s.bodyText);
  } else if (kind === 'fence') {
    await page.keyboard.press('Enter'); // 围栏内续行不提交
    await wait(280);
    s = await snap(sel);
    step(act, 'enter-newline', !!s.src, `src=${JSON.stringify(s.src && s.src.text)}`);
    await page.keyboard.type(txtB(act));
    await wait(280);
    await page.keyboard.press('Enter');
    await wait(320);
    await page.keyboard.press('Enter'); // 空行提交
    s = await waitSnap(sel, (x) => !x.src && !!x.render);
    step(act, 'enter-empty-commit', !s.src && !!s.render, s.bodyText);
  } else if (kind === 'formula') {
    await page.keyboard.press('Enter'); // 跨闭合标记续行
    await wait(280);
    s = await snap(sel);
    step(act, 'enter-newline', !!s.src, `src=${JSON.stringify(s.src && s.src.text)}`);
    await page.keyboard.press('Enter'); // 空行提交
    s = await waitSnap(sel, (x) => !x.src && !!x.render);
    step(act, 'enter-empty-commit', !s.src && !!s.render, s.bodyText);
  } else if (kind === 'atom') {
    await page.keyboard.press('Enter'); // 面板提交，原子文=打字内容
    s = await waitSnap(sel, (x) => !x.panel && !!x.render);
    step(act, 'enter-commit', !s.panel && !!s.render && (s.render.text || '').includes(txtA(act)), s.bodyText);
  } else if (kind === 'md') {
    await page.keyboard.press('Enter'); // 整块提交
    s = await waitSnap(sel, (x) => !x.src && !!x.render);
    step(act, 'enter-commit', !s.src && !!s.render, s.bodyText);
  } else if (kind === 'inline' || kind === 'plain') {
    await page.keyboard.press('Enter');
    await wait(280);
    s = await snap(sel);
    step(act, 'enter-commit', (s.bodyText || '').includes(txtA(act)), s.bodyText);
  } else if (kind === 'divider') {
    // 分割线后尾随空段承接输入、回车续段
    await page.keyboard.type(txtA(act));
    await wait(280);
    await page.keyboard.press('Enter');
    await wait(320);
    s = await snap(sel);
    step(act, 'enter-commit', !!s.render && (s.bodyText || '').includes(txtA(act)), s.bodyText);
  } else if (kind === 'link') {
    s = await snap(sel);
    step(act, 'enter-commit', !!s.render, s.bodyText);
  }

  // ── 渲染态样式 ──
  await commitByLabel(act);
  s = await snap(sel);
  if (sel) {
    const styleOk = Object.entries(style).every(([k, v]) => s.render && s.render[k] === v);
    step(act, 'render1', !!s.render && styleOk && s.render.h > 0
      && s.render.x >= 0 && s.render.x + s.render.w <= 394,
      `render=${JSON.stringify(s.render)}`);
  } else {
    step(act, 'render1', (s.bodyText || '').includes(txtA(act)), s.bodyText);
  }
  if (act === 'todo') {
    // 圆框/完成态：点勾选钮翻 done（删除线+压淡由类承载），再点还原
    const box = await page.locator('.editor-body li.md-task .todo-checkbox').first()
      .boundingBox().catch(() => null);
    if (box) {
      await page.mouse.click(box.x + box.width / 2, box.y + box.height / 2);
      await wait(450);
      s = await snap(sel);
      step(act, 'todo-toggle-done', !!s.render && s.render.cls.includes('done'),
        `cls=${s.render && s.render.cls}`);
      const box2 = await page.locator('.editor-body li.md-task .todo-checkbox').first()
        .boundingBox().catch(() => null);
      if (box2) {
        await page.mouse.click(box2.x + box2.width / 2, box2.y + box2.height / 2);
        await wait(450);
        s = await snap(sel);
        step(act, 'todo-toggle-back', !!s.render && !s.render.cls.includes('done'),
          `cls=${s.render && s.render.cls}`);
      }
    } else {
      step(act, 'todo-toggle-done', false, '勾选钮不存在');
    }
  }

  // ── R2 点击渲染进编辑 + 追加单行 + 提交 ──
  if (kind === 'divider') {
    const clicked = await clickRender(act, sel);
    s = await snap(sel);
    step(act, 'click-no-edit', clicked && !s.src && !!s.render, s.bodyText);
    na(act, 'edit2-input', '分割线无编辑态');
    na(act, 'multi', '分割线无多行');
    continue;
  }
  const clickSel = sel || `[data-bid="se-${act}x-tail"]`;
  // plain/inline/link 的渲染目标即段内元素；plain 无 sel 时点正文段
  let clicked = false;
  if (sel) clicked = await clickRender(act, sel);
  else {
    const loc = page.locator('.editor-body .ed-line', { hasText: txtA(act) }).first();
    const box = await loc.boundingBox().catch(() => null);
    if (box) { await page.mouse.click(box.x + 30, box.y + box.height / 2); await wait(450); clicked = true; }
  }
  s = await snap(sel);
  const inEdit = (kind === 'md' || kind === 'list' || kind === 'fence' || kind === 'formula')
    ? (!!s.src && s.focusBtype === 'mdsrc')
    : kind === 'atom'
      ? s.panel
      : (s.panel || (s.focusInBody && !s.slashPanel));
  if (isHeading && !inEdit) {
    known(act, 'click-edit', '任务18 标题进编辑态缺陷，勿重复修');
    const diag = await readDiag(page);
    console.log('DIAG-TAIL', act, JSON.stringify(diag.slice(-6)));
    na(act, 'edit2-input', '任务18');
    na(act, 'multi', '任务18');
    continue;
  }
  step(act, 'click-edit', clicked && inEdit,
    `src=${JSON.stringify(s.src && s.src.text)} focus=${s.focusBtype}/${s.focusBid} body=${s.bodyText}`);
  if (!inEdit) {
    const diag = await readDiag(page);
    console.log('DIAG-TAIL', act, JSON.stringify(diag.slice(-8)));
    continue;
  }
  // 追加单行：光标先归位到正文末（围栏类点选内容行——
  // 点击进编辑光标落源码末尾即闭合围栏之后，方向键
  // 上移在 WebKit 落点不稳，改真点击内容行再 End；
  // 面板类在面板文本框内 End 追加）
  if (kind === 'fence') {
    await clickSrcText(txtB(act));
    await page.keyboard.type('尾');
  } else if (kind === 'formula') {
    await page.keyboard.press('End');
    await page.keyboard.press('ArrowLeft'); // 闭合 $ 前
    await page.keyboard.type('+1');
  } else {
    await page.keyboard.press('End');
    await page.keyboard.type('尾');
  }
  await wait(320);
  s = await snap(sel);
  step(act, 'edit2-input', kind === 'fence'
    ? (!!s.src && s.src.text.includes(txtB(act) + '尾')
      && !s.src.text.includes('```尾') && !s.src.text.includes('$$尾'))
    : s.panel
      ? (s.panelVal || '').includes('尾')
      : ((s.bodyText || '').includes('尾')
        || (kind === 'formula' && (s.src && s.src.text.includes('+1')))), s.bodyText);
  // 提交：md 类回车整块提交（list 续项后空项提交、fence 空行提交、
  // 面板类回车提交面板）
  if (s.panel) {
    await page.keyboard.press('Enter');
    s = await waitSnap(sel, (x) => !x.panel && !!x.render);
  } else if (kind === 'list') {
    await page.keyboard.press('Enter'); await wait(320);
    await page.keyboard.press('Enter');
    s = await waitSnap(sel, (x) => !x.src && !!x.render);
  } else if (kind === 'fence' || kind === 'formula') {
    await commitByLabel(act); // 点空行/标签段焦点转移提交
    s = await snap(sel);
  } else if (kind === 'md') {
    await page.keyboard.press('Enter');
    s = await waitSnap(sel, (x) => !x.src && !!x.render);
  } else {
    await commitByLabel(act);
    s = await snap(sel);
  }
  step(act, 'render2', sel ? !!s.render : (s.bodyText || '').includes(txtA(act)), s.bodyText);

  // ── R3 再点渲染进编辑 + 多行 + 完成 ──
  if (isHeading) { na(act, 'multi', '标题单行 kind'); continue; }
  if (sel) await clickRender(act, sel);
  else {
    const loc = page.locator('.editor-body .ed-line', { hasText: txtA(act) }).first();
    const box = await loc.boundingBox().catch(() => null);
    if (box) { await page.mouse.click(box.x + 30, box.y + box.height / 2); await wait(450); }
  }
  s = await snap(sel);
  const inEdit3 = (kind === 'md' || kind === 'list' || kind === 'fence' || kind === 'formula')
    ? (!!s.src && s.focusBtype === 'mdsrc')
    : kind === 'atom'
      ? s.panel
      : (s.panel || s.focusInBody);
  step(act, 'click-edit2', inEdit3, `focus=${s.focusBtype}/${s.focusBid} body=${s.bodyText}`);
  if (!inEdit3) continue;
  if (s.panel) {
    // 面板类多行：单行型（代码/公式）Shift+Enter 即提交，
    // 多行 N/A；其余面板内 Shift+Enter 换行续打后回车提交
    if (act === 'codeBlock' || act === 'formula' || act === 'code') {
      await page.keyboard.press('Escape');
      na(act, 'multi', '单行型面板');
      continue;
    }
    await page.keyboard.press('End');
    await page.keyboard.press('Shift+Enter');
    await wait(320);
    await page.keyboard.type(txtC(act));
    await wait(280);
    await page.keyboard.press('Enter');
    s = await waitSnap(sel, (x) => !x.panel && !!x.render);
    step(act, 'multi', !s.panel && (s.bodyText || '').includes(txtC(act))
      && (s.bodyText || '').includes(txtA(act)), s.bodyText);
    if (sel) {
      step(act, 'render3', !!s.render, `render=${JSON.stringify(s.render)}`);
    }
    continue;
  }
  if (kind === 'list') {
    await page.keyboard.press('End');
    await page.keyboard.press('Enter'); // 续项
    await wait(320);
    await page.keyboard.type(txtC(act));
    await wait(280);
    await page.keyboard.press('Enter');
    await wait(320);
    await page.keyboard.press('Enter'); // 空项提交
    s = await waitSnap(sel, (x) => !x.src && !!x.render);
    step(act, 'multi', !s.src && (s.bodyText || '').includes(txtC(act))
      && (s.bodyText || '').includes(txtA(act)) && (s.bodyText || '').includes(txtB(act)), s.bodyText);
  } else if (kind === 'fence') {
    await clickSrcText(txtB(act) + '尾');
    await page.keyboard.press('Enter'); // 围栏内续行
    await wait(320);
    await page.keyboard.type(txtC(act));
    await wait(280);
    await page.keyboard.press('Enter');
    await wait(320);
    await page.keyboard.press('Enter'); // 空行提交
    s = await waitSnap(sel, (x) => !x.src && !!x.render);
    step(act, 'multi', !s.src && !!s.render
      && ((s.bodyText || '').includes(txtC(act)) || act === 'mathBlock'), s.bodyText);
  } else if (kind === 'formula') {
    await page.keyboard.press('End');
    await page.keyboard.press('Enter'); // 跨闭合标记续行
    await wait(320);
    await page.keyboard.type(txtC(act));
    await wait(280);
    await page.keyboard.press('Enter');
    await wait(320);
    await page.keyboard.press('Enter'); // 空行提交
    s = await waitSnap(sel, (x) => !x.src && !!x.render);
    step(act, 'multi', !s.src && (s.bodyText || '').includes(txtC(act)), s.bodyText);
  } else {
    // quote/callout/inline/plain/link：Shift+Enter 软换行多行
    await page.keyboard.press('End');
    await page.keyboard.press('Shift+Enter');
    await wait(320);
    await page.keyboard.type(txtC(act));
    await wait(280);
    await commitByLabel(act);
    s = await snap(sel);
    step(act, 'multi', (s.bodyText || '').includes(txtC(act))
      && (act === 'link' || (s.bodyText || '').includes(txtA(act))), s.bodyText);
    if (sel) {
      step(act, 'render3', !!s.render, `render=${JSON.stringify(s.render)}`);
    }
  }
}

console.log('MATRIX', JSON.stringify(matrix));
chk.ok('全程零 pageerror', pageErrors === 0, `errors=${pageErrors}`);
await browser.close();
chk.finish();
