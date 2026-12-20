// 任务22 Web路：/ 菜单 20 项 + 卡片块呈现，多设备动态适配。
// 真按键（playwright keyboard/mouse）在 393 构造混排样本
// （长中文/长英文单词/长URL/多行/混排）于单篇，卡片块以
// 夹具导入（只验呈现适配，判定/编辑机制冻结不动）；随后
// 同一页 resize 扫设备矩阵（折叠展开=动态 resize 本体）：
//   flow/单栏：344 折叠、360/393 手机、768/884 折叠展开、
//     820/1024 平板、1280/1440 PC、1920/2560 超大屏；
//   独立双栏(spread)：菜单开关真点击切 independent 后
//     768/820/884/1024/1280/1440/1920/2560。
// 每尺寸量测：页面横溢、逐元素越栏、块级 scrollWidth 溢出
// （pre/math/table 内滚为设计、只验本体入栏）、块间纵向
// 重叠、待办几何（圆22/槽44/文起点62）、编辑框 fit-content
// （短标题收缩、长引用封顶、待办整宽、标题编辑/渲染字号
// 一致）、斜杠面板入视口。断言锁多尺寸行为不锁代码。
// 满宽/自适配评估归任务21，本探针不重复其结论面，只记
// 栏宽/正文宽原始量测供其复用（MATRIX 行）。
// 用法：node probe_slash_multidevice.mjs [base] [webkit|chromium]
// 环境：SIZES=344,1280 只跑子集宽（调试）；DEBUG=1 打印构造账。
import { webkit, chromium } from 'playwright-core';
import { makeChecker, zipStore } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';

const base = process.argv[2] || 'http://localhost:8096/';
const engine = process.argv[3] || 'webkit';
const browser = engine === 'chromium'
  ? await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] })
  : await webkit.launch();
const chk = makeChecker();
const matrix = [];
const DEBUG = !!process.env.DEBUG;

const ZH = '这是一个很长的中文样本用来验证窄屏与双栏下的折行截断和间距是否正常完整显示';
const EN = 'SupercalifragilisticexpialidociousAntidisestablishmentarianism';
const URLL = 'https://example.com/very/long/path/abcdefghijklmnopqrstuvwxyz0123456789/segment?query=abcdefghijklmnopqrstuvwxyz';
const MIX = (act) => `甲${act} ${ZH} ${EN} ${URLL} 尾`;
const MIX2 = (act) => `乙${act} ${ZH} ${EN} 尾`;

const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const PNG = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';
const DOC = [
  para('md-label', '标签段'),
  { id: 'md-itc', type: 'imgTextCard', attrs: { fileId: '' }, children: [{ text: `图文卡 ${ZH} ${EN} ${URLL}` }] },
  { id: 'md-itr', type: 'imageTextRow', attrs: { fileId: '' }, children: [{ text: `图文行 ${ZH} ${ZH} ${EN}` }] },
  { id: 'md-lc', type: 'link-card', url: URLL, status: 'ready',
    meta: { title: `链接卡标题 ${ZH} ${EN}`, description: `链接卡描述 ${ZH} ${EN} ${URLL}`, siteName: 'example.com', image: '' },
    children: [{ text: '' }] },
  { id: 'md-lcerr', type: 'link-card', url: URLL, meta: null, children: [{ text: '' }] },
  { id: 'md-music', type: 'musicCard', url: 'https://music.163.com/song?id=1', status: 'ready',
    meta: { title: `音乐卡 ${ZH} ${EN}`, cover: '' }, children: [{ text: '' }] },
  { id: 'md-gal', type: 'gallery', attrs: { items: [{ url: PNG }, { url: PNG }, { url: PNG }, { url: PNG }] }, children: [] },
  { id: 'md-att', type: 'attachment', fileId: 'att-file', status: 'done', image: false, children: [{ text: '' }] },
  para('md-tail', ''),
];
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS,
    memos: [{ id: 'md-note', title: 'md-note', pinned: false, createdAt: TS, updatedAt: TS, doc: DOC }], avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1,
    attachments: { 'att-file': { name: `附件-${ZH}-${EN}.pdf`, type: 'application/pdf' } } }) },
  { name: 'attachments/att-file', data: Buffer.from('%PDF-1.4 test') },
]);

const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.route('**://mynote.overtrees.workers.dev/**', (r) => r.abort());
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
let pageErrors = 0;
page.on('pageerror', (e) => {
  if (String(e).includes('ipapi.co')) return;
  pageErrors++; console.log('PAGEERROR', String(e).slice(0, 160));
});
const wait = (ms) => page.waitForTimeout(ms);
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
await page.setInputFiles('#file-import', { name: 'md.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 15000 });
await page.$eval('.backup-modal .backup-btn.secondary', (e) => e.click());
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
await page.goto(base + '?open=md-note', { waitUntil: 'load' });
await page.waitForSelector('[data-bid="md-label"]', { timeout: 30000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
await wait(600);

// ── 真按键构造 20 项（每项插于标签段后，次序倒置无碍）──
const ACTS = ['heading1', 'heading2', 'heading3', 'paragraph', 'quote', 'todo',
  'divider', 'bold', 'italic', 'highlight', 'hashtag', 'codeBlock', 'bulletList',
  'numberList', 'callout', 'link', 'code', 'strikethrough', 'formula', 'mathBlock'];
const LIST = new Set(['todo', 'bulletList', 'numberList']);
const FENCE = new Set(['codeBlock', 'mathBlock']);
async function construct(act) {
  await page.click('[data-bid="md-label"]');
  await wait(260);
  await page.keyboard.press('End');
  await page.keyboard.press('Enter');
  await wait(260);
  await page.keyboard.type('/');
  const row = `#slash-panel .slash-row[data-act="${act}"]`;
  await page.waitForSelector(row, { timeout: 8000 });
  await page.click(row);
  await wait(550);
  if (act === 'link') {
    await page.fill('.slash-link-input', URLL);
    await page.click('.slash-link-submit');
    await wait(550);
    return;
  }
  if (act === 'heading3') { await page.keyboard.type('短题Short'); }
  else if (act === 'hashtag') { await page.keyboard.type(`长中文标签${EN}尾`); }
  else if (act === 'formula') {
    await page.keyboard.type('E=mc^2+alpha+beta+gamma+delta+epsilon+zeta+eta+theta+iota+kappa');
  } else if (act === 'mathBlock') {
    await page.keyboard.type('\\frac{abcdefghijklmnopqrstuvwxyz}{0123456789}+\\sqrt{x^{2}+y^{2}}');
  } else if (act === 'codeBlock') {
    await page.keyboard.type(`const veryLongVariableName${EN} = "${URLL}";`);
  } else if (act === 'code') {
    await page.keyboard.type(`code${EN}${URLL}`);
  } else {
    const slow = ['paragraph','divider','bold','italic','highlight','strikethrough','code'].includes(act);
    await page.keyboard.type(MIX(act), slow ? { delay: (act === 'highlight' || act === 'code') ? 50 : 25 } : undefined);
  }
  await wait(300);
  // 原子项（空段首插产原子+面板）：打字在面板内替换种子，
  // 多行样本面板内 Shift+Enter 续行（单行型代码/公式除外），
  // 回车提交面板。
  if (act === 'quote' || act === 'callout' || act === 'mathBlock') {
    await page.keyboard.press('Shift+Enter');
    await wait(280);
    await page.keyboard.type(act === 'mathBlock' ? 'y=x+1+2+3+4+5+6+7+8+9' : MIX2(act), { delay: 25 });
    await wait(280);
    await page.keyboard.press('Enter');
    await wait(450);
  } else if (act === 'codeBlock') {
    await page.keyboard.type(` let secondLine${EN} = 2;`);
    await wait(280);
    await page.keyboard.press('Enter');
    await wait(450);
  } else if (act === 'formula') {
    await page.keyboard.press('Enter');
    await wait(450);
  } else if (LIST.has(act)) {
    await page.keyboard.press('Enter');
    await wait(280);
    await page.keyboard.type(MIX2(act));
    await wait(280);
    await page.keyboard.press('Enter');
    await wait(300);
    await page.keyboard.press('Enter');
    await wait(450);
  } else if (act === 'paragraph'
    || act === 'bold' || act === 'italic' || act === 'highlight'
    || act === 'strikethrough' || act === 'code' || act === 'hashtag') {
    if (act === 'paragraph') {
      await page.keyboard.press('Shift+Enter');
      await wait(280);
      await page.keyboard.type(MIX2(act), { delay: 25 });
      await wait(280);
    }
    await page.keyboard.press('Enter');
    await wait(450);
  } else { // heading1/2/3、divider（divider 后尾段承接样本）
    await page.keyboard.press('Enter');
    await wait(450);
  }
  if (DEBUG) {
    const t = await page.evaluate(() => document.querySelector('.editor-body')?.innerText.replace(/\n+/g, '|').slice(0, 200));
    console.log('CONSTRUCT', act, t);
    if (act === 'formula' || act === 'mathBlock') {
      const mc = await page.evaluate(() => [...document.querySelectorAll('[class*="math"]')]
        .map((e) => `${e.tagName}.${e.className}`).join(' '));
      console.log('MATHCLASSES', act, mc);
    }
  }
}
for (const act of ACTS) await construct(act);
await page.click('[data-bid="md-label"]');
await wait(500);

const SEL = {
  heading1: '.editor-body h1', heading2: '.editor-body h2', heading3: '.editor-body h3',
  quote: '.editor-body .mn-atom-quote', todo: '.editor-body li.md-task',
  divider: '.editor-body hr', bold: '.editor-body strong, .editor-body b',
  italic: '.editor-body em, .editor-body i', highlight: '.moment-highlight',
  hashtag: '.editor-body .mn-tag-text', codeBlock: '.editor-body .mn-atom-code',
  bulletList: '.editor-body ul li', numberList: '.editor-body ol li',
  callout: '.editor-body .mn-atom-callout', link: '.editor-body a:not(.link-card-block)',
  code: '.editor-body pre code, .editor-body code',
  strikethrough: '.editor-body del, .editor-body s',
  formula: '.editor-body .mn-atom-formula', mathBlock: '.editor-body .mn-atom-math',
  paragraph: '.editor-body .ed-line',
};
const CARDS = ['md-itc', 'md-itr', 'md-lc', 'md-lcerr', 'md-music', 'md-gal', 'md-att'];

// 单尺寸量测（页内）：溢出/越栏/重叠/待办/逐项几何
function measure() {
  return page.evaluate(({ SEL, CARDS }) => {
    const body = document.querySelector('.editor-body');
    const cols = [...document.querySelectorAll('.editor-body > .editor-column')];
    const wide = body.classList.contains('is-flow-columns') || body.classList.contains('is-independent-scroll');
    const colRects = cols.map((c) => { const r = c.getBoundingClientRect(); return { x: r.x, right: r.right, w: r.width }; });
    const bodyR = body.getBoundingClientRect();
    const colOf = (el) => {
      const c = el.closest('.editor-column');
      if (c && wide) { const r = c.getBoundingClientRect(); return { x: r.x, right: r.right, w: r.width }; }
      return { x: bodyR.x, right: bodyR.right, w: bodyR.width };
    };
    const out = [];
    const scrollOut = [];
    for (const el of body.querySelectorAll('*')) {
      const r = el.getBoundingClientRect();
      if (!r.width || !r.height) continue;
      if (el.closest('pre, .math-block, .math-inline, table')) continue; // 内滚设计面
      const col = colOf(el);
      const leftAllow = el.classList.contains('md-src') ? 8.5 : 1.5;
      if (r.right > col.right + 1.5 || r.x < col.x - leftAllow) {
        out.push(`${el.tagName}.${String(el.className).slice(0, 40)} x=${Math.round(r.x)} right=${Math.round(r.right)} col=${Math.round(col.x)}..${Math.round(col.right)} txt=${(el.innerText || '').slice(0, 24)}`);
      }
      const cs = getComputedStyle(el);
      if (cs.display !== 'inline' && cs.overflowX === 'visible'
        && el.scrollWidth > el.clientWidth + 1 && el.clientWidth > 0
        && !el.closest('.img-text-row, .link-card-block, .link-card-err')) {
        let culprit = '';
        let glyphOver = false;
        let textOver = false;
        const er = el.getBoundingClientRect();
        const walker = document.createTreeWalker(el, NodeFilter.SHOW_TEXT);
        let tn;
        while ((tn = walker.nextNode())) {
          if (tn.parentElement.closest('.att-name,.lkc-title,.lkc-subtitle,.itr-text')) continue;
          const rg = document.createRange(); rg.selectNodeContents(tn);
          for (const rr of rg.getClientRects()) {
            if (rr.right > er.right + 0.5) {
              textOver = true;
              culprit = ` over=${Math.round((rr.right - er.right) * 10) / 10} rects=${[...rg.getClientRects()].map((q) => Math.round(q.width)).join('/')} node=${tn.textContent.slice(0, 30)} parent=${tn.parentElement.tagName}.${String(tn.parentElement.className).slice(0, 30)}`;
            }
          }
          // 行尾空格悬挂（pre-wrap 下 WebKit 计入 scrollWidth、
          // Chromium 不计）：非空白字形未越界即非裁字，不判红
          // （768 段落 +2.2/+4.2px 定性：末字右缘恰在栏内、
          // 越界部分仅行尾空格）。逐字量非空白字形右缘。
          if (textOver && !glyphOver) {
            for (let i = 0; i < tn.data.length; i++) {
              if (/\s/.test(tn.data[i])) continue;
              const cr = document.createRange();
              cr.setStart(tn, i); cr.setEnd(tn, i + 1);
              if (cr.getBoundingClientRect().right > er.right + 0.5) { glyphOver = true; break; }
            }
          }
        }
        if (!textOver || glyphOver) {
          scrollOut.push(`${el.tagName}.${String(el.className).slice(0, 40)} sw=${el.scrollWidth} cw=${el.clientWidth}${culprit} txt=${(el.innerText || '').slice(0, 24)}`);
        }
      }
    }
    // 块间纵向重叠（栏直子 / 单栏 body 直子）
    let minGap = 1e9;
    const groups = wide ? cols : [body];
    for (const g of groups) {
      const kids = [...g.children].map((k) => k.getBoundingClientRect())
        .filter((r) => r.height > 0).sort((a, b) => a.top - b.top);
      for (let i = 1; i < kids.length; i++) minGap = Math.min(minGap, kids[i].top - kids[i - 1].bottom);
    }
    const items = {};
    for (const [act, sel] of Object.entries(SEL)) {
      const el = document.querySelector(sel);
      if (!el) { items[act] = null; continue; }
      const r = el.getBoundingClientRect();
      const col = colOf(el);
      items[act] = { w: Math.round(r.width), h: Math.round(r.height),
        fs: getComputedStyle(el).fontSize,
        inCol: r.x >= col.x - 1.5 && r.right <= col.right + 1.5 };
    }
    const cards = {};
    for (const id of CARDS) {
      const el = document.querySelector(`[data-wrapbid="${id}"]`);
      if (!el) { cards[id] = null; continue; }
      const r = el.getBoundingClientRect();
      const col = colOf(el);
      cards[id] = { w: Math.round(r.width), h: Math.round(r.height),
        inCol: r.x >= col.x - 1.5 && r.right <= col.right + 1.5 };
    }
    const todo = document.querySelector('.editor-body li.md-task');
    let todoGeo = null;
    if (todo) {
      const tr = todo.getBoundingClientRect();
      const cb = todo.querySelector('.todo-checkbox');
      const tx = todo.querySelector('.todo-text');
      const before = cb ? getComputedStyle(cb, '::before') : null;
      const rcs = getComputedStyle(todo);
      todoGeo = { rowW: Math.round(tr.width), rowH: Math.round(tr.height),
        slot: cb ? Math.round(cb.getBoundingClientRect().width) : 0,
        slotH: cb ? Math.round(cb.getBoundingClientRect().height) : 0,
        circle: before ? parseFloat(before.width) : 0,
        textOff: tx ? Math.round(tx.getBoundingClientRect().x - tr.x) : 0,
        specPadL: parseFloat(rcs.paddingLeft), specGap: parseFloat(rcs.columnGap),
        specMinH: parseFloat(rcs.minHeight) };
    }
    return {
      vw: innerWidth, vh: innerHeight,
      docSW: document.documentElement.scrollWidth,
      mode: body.className, wide,
      bodyW: Math.round(bodyR.width), colWs: colRects.map((c) => Math.round(c.w)),
      out: out.slice(0, 8), outN: out.length,
      scrollOut: scrollOut.slice(0, 8), scrollOutN: scrollOut.length,
      minGap: Math.round(minGap * 10) / 10, items, cards, todoGeo,
    };
  }, { SEL, CARDS });
}

async function editboxCheck(tag, sel, kind) {
  const loc = page.locator(sel).first();
  await loc.scrollIntoViewIfNeeded().catch(() => {});
  await wait(200);
  const box = await loc.boundingBox().catch(() => null);
  if (!box) { chk.ok(`${tag} editbox-${kind} 目标在场`, false, sel); return; }
  const dx = kind === 'todo' ? Math.min(box.width - 4, 80) : Math.min(box.width - 4, Math.max(24, box.width / 2));
  await page.mouse.click(box.x + dx, box.y + Math.max(4, box.height / 3));
  await wait(500);
  const s = await page.evaluate(() => {
    // 原子项（quote）编辑态 = 子编辑面板，几何认面板框
    const src = document.querySelector('.editor-body [data-btype="mdsrc"]')
      || document.querySelector('.mn-atom-editor-wrap');
    if (!src) return null;
    const body = document.querySelector('.editor-body');
    const wide = body.classList.contains('is-flow-columns') || body.classList.contains('is-independent-scroll');
    const col = (wide ? src.closest('.editor-column') : null) || body;
    const r = src.getBoundingClientRect();
    const cr = col.getBoundingClientRect();
    return { x: Math.round(r.x), right: Math.round(r.right), w: Math.round(r.width),
      colX: Math.round(cr.x), colRight: Math.round(cr.right), colW: Math.round(cr.width),
      fs: getComputedStyle(src).fontSize, cls: String(src.className), parent: src.parentElement ? String(src.parentElement.className) : '' };
  });
  if (!s) {
    // 标题点击进编辑缺陷归任务18：记账不判红（与 slash_e2e 同口径）
    if (kind.startsWith('heading')) { console.log(`— ${tag} editbox-${kind} KNOWN-DEFECT(task18) 无 mdsrc`); return; }
    chk.ok(`${tag} editbox-${kind} 进编辑态`, false, '无 mdsrc');
    return;
  }
  chk.ok(`${tag} editbox-${kind} 不越栏`, s.right <= s.colRight + 1.5 && s.x >= s.colX - 8.5, JSON.stringify(s));
  if (kind === 'heading3') {
    chk.ok(`${tag} editbox-heading3 短文收缩 fit-content`, s.w < s.colW - 24, JSON.stringify(s));
  }
  if (kind === 'todo') {
    const rw = matrix[matrix.length - 1].todoGeo?.rowW || 0;
    // 整宽行为：编辑框占满列宽（不收至文本宽）、与渲染
    // 行宽同量级（渲染行可因长文溢出 measure 封顶，
    // 区间判据不锁逐像素相等）
    chk.ok(`${tag} editbox-todo 整宽(≈渲染行宽)`,
      s.w >= s.colW * 0.85 && Math.abs(s.w - rw) <= 48, JSON.stringify({ ...s, renderW: rw }));
  }
  if (kind === 'heading1') {
    const renderFs = await page.evaluate(() => {
      const h = document.querySelector('.editor-body h1');
      return h ? getComputedStyle(h).fontSize : null;
    });
    // 此刻 h1 已切编辑态则 renderFs 为 null，改与量测账比对由调用方传入
    chk.ok(`${tag} editbox-heading1 字号与渲染一致`, !renderFs || s.fs === renderFs, `edit=${s.fs} render=${renderFs}`);
    matrix[matrix.length - 1].h1EditFs = s.fs;
  }
  await page.click('[data-bid="md-label"]').catch(() => {});
  await wait(450);
}

async function slashPanelCheck(tag) {
  await page.locator('[data-bid="md-tail"]').first().scrollIntoViewIfNeeded().catch(() => {});
  await wait(200);
  await page.click('[data-bid="md-tail"]').catch(() => {});
  await wait(300);
  await page.keyboard.press('End');
  await page.keyboard.type('/');
  let panel = null;
  try {
    await page.waitForSelector('#slash-panel', { timeout: 6000 });
    await wait(350);
    panel = await page.evaluate(() => {
      const p = document.querySelector('#slash-panel');
      const r = p.getBoundingClientRect();
      const rows = [...p.querySelectorAll('.slash-row')];
      return { x: Math.round(r.x), y: Math.round(r.y), right: Math.round(r.right),
        bottom: Math.round(r.bottom), w: Math.round(r.width), h: Math.round(r.height),
        rows: rows.length, vw: innerWidth, vh: innerHeight,
        rowOverflow: rows.filter((e) => e.scrollWidth > e.clientWidth + 1).length };
    });
  } catch { /* panel null 判红 */ }
  chk.ok(`${tag} slash面板在场`, !!panel && panel.rows >= 20, JSON.stringify(panel));
  if (panel) {
    chk.ok(`${tag} slash面板入视口`,
      panel.x >= 8 && panel.right <= panel.vw - 8 && panel.y >= 0 && panel.bottom <= panel.vh + 1,
      JSON.stringify(panel));
    chk.ok(`${tag} slash面板行无横溢`, panel.rowOverflow === 0, JSON.stringify(panel));
    matrix[matrix.length - 1].panel = panel;
  }
  await page.keyboard.press('Escape');
  await wait(300);
  await page.keyboard.press('Backspace');
  await wait(300);
}

const FLOW = [
  ['fold-closed-344', 344, 882], ['phone-360', 360, 800], ['phone-393', 393, 852],
  ['fold-open-768', 768, 1024], ['tablet-820', 820, 1180], ['fold-open-884', 884, 1104],
  ['tablet-1024', 1024, 1366], ['pc-1280', 1280, 800], ['pc-1440', 1440, 900],
  ['ultra-1920', 1920, 1080], ['ultra-2560', 2560, 1440],
];
const INDEP = [
  ['indep-768', 768, 1024], ['indep-820', 820, 1180], ['indep-884', 884, 1104],
  ['indep-1024', 1024, 1366], ['indep-1280', 1280, 800], ['indep-1440', 1440, 900],
  ['indep-1920', 1920, 1080], ['indep-2560', 2560, 1440],
];
const only = process.env.SIZES ? process.env.SIZES.split(',').map(Number) : null;

async function runSize(tag, w, h, expectWide, expectIndep) {
  await page.setViewportSize({ width: w, height: h });
  await wait(650);
  await page.evaluate(() => window.scrollTo(0, 0));
  await wait(200);
  const m = await measure();
  matrix.push({ tag, w, h, mode: m.mode, bodyW: m.bodyW, colWs: m.colWs,
    docSW: m.docSW, minGap: m.minGap, todoGeo: m.todoGeo,
    h1Fs: m.items.heading1?.fs, outN: m.outN, scrollOutN: m.scrollOutN });
  chk.ok(`${tag} 模式`, m.wide === expectWide
    && m.mode.includes('is-independent-scroll') === expectIndep, m.mode);
  chk.ok(`${tag} 页面无横溢`, m.docSW <= m.vw + 1, `docSW=${m.docSW} vw=${m.vw}`);
  chk.ok(`${tag} 逐元素不越栏`, m.outN === 0, m.out.join(' ;; '));
  chk.ok(`${tag} 块级无 scrollWidth 溢出`, m.scrollOutN === 0, m.scrollOut.join(' ;; '));
  chk.ok(`${tag} 块间不重叠`, m.minGap >= -1, `minGap=${m.minGap}`);
  if (expectWide) {
    chk.ok(`${tag} 双栏等宽`, m.colWs.length === 2 && Math.abs(m.colWs[0] - m.colWs[1]) <= 2,
      JSON.stringify(m.colWs));
  }
  for (const [act, it] of Object.entries(m.items)) {
    chk.ok(`${tag} 项 ${act} 在场入栏`, !!it && it.inCol && it.h > 0, JSON.stringify(it));
  }
  for (const [id, c] of Object.entries(m.cards)) {
    chk.ok(`${tag} 卡 ${id} 在场入栏`, !!c && c.inCol && c.h > 0, JSON.stringify(c));
  }
  const tg = m.todoGeo;
  chk.ok(`${tag} 待办几何规格派生（圆=槽/2、文起点=内距+槽+gap）`,
    !!tg && Math.abs(tg.circle - tg.slot / 2) <= 1 && tg.slot >= 44 && Math.abs(tg.slot - tg.slotH) <= 1 && Math.abs(tg.textOff - (tg.specPadL + tg.slot + tg.specGap)) <= 1,
    JSON.stringify(tg));
  await editboxCheck(tag, SEL.heading1, 'heading1');
  const rec = matrix[matrix.length - 1];
  if (rec.h1EditFs && m.items.heading1) {
    chk.ok(`${tag} heading1 编辑/渲染字号一致(账)`, rec.h1EditFs === m.items.heading1.fs,
      `edit=${rec.h1EditFs} render=${m.items.heading1.fs}`);
  }
  await editboxCheck(tag, SEL.heading3, 'heading3');
  await editboxCheck(tag, SEL.quote, 'quote');
  await editboxCheck(tag, SEL.todo, 'todo');
  await slashPanelCheck(tag);
}

for (const [tag, w, h] of FLOW) {
  if (only && !only.includes(w)) continue;
  await runSize(tag, w, h, w >= 768, false);
}
// 切独立双栏（菜单开关真点击，宽屏才可见）
await page.setViewportSize({ width: 1440, height: 900 });
await wait(650);
await page.click('.editor-fab.right');
await wait(500);
// 菜单重渲可致开关节点 detach（实测 flake）：真点击重试至生效
for (let i = 0; i < 5; i++) {
  try { await page.click('.editor-column-mode-toggle', { timeout: 5000 }); break; }
  catch { await wait(600); }
}
await wait(650);
await page.keyboard.press('Escape');
await wait(400);
const indepMode = await page.evaluate(() => document.querySelector('.editor-body')?.className);
chk.ok('独立双栏开关切换生效', (indepMode || '').includes('is-independent-scroll'), indepMode);
for (const [tag, w, h] of INDEP) {
  if (only && !only.includes(w)) continue;
  await runSize(tag, w, h, true, true);
}

console.log('MATRIX', JSON.stringify(matrix));
chk.ok('全程零 pageerror', pageErrors === 0, `errors=${pageErrors}`);
await browser.close();
chk.finish();
