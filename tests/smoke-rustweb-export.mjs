// Rust Web 冒烟 · 导出全路径（2026-11-21 导出根治批）：
// 三格式各一轮「导出 → 返回 → 体检」：块几何与导出前一致、
// 无残留遮罩/类、正文可点击可打字且桥同步、下载文件名净化；
// 导出内容口径：MD（标题层级/图片 data URL/画廊/附件纯文本/
import { chromium } from 'playwright-core';
import { makeChecker, zipStore } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
const checker = makeChecker('eq');
const { ok, L  } = checker;

const base = process.argv[2] || 'http://localhost:8096/';
const origBase = process.argv[3] || 'http://localhost:8097/';


// ---------- stored zip（内存夹具，无磁盘依赖） ----------

const now = new Date();
const ts = now.toISOString();
const ts3 = new Date(now.getTime() - 3 * 864e5).toISOString();
const PNG1_B64 = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';
const PNG2_B64 = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';
const png1 = Buffer.from(PNG1_B64, 'base64');
const png2 = Buffer.from(PNG2_B64, 'base64');
const para = (bid, text) => ({ id: bid, type: 'paragraph', children: [{ text }] });
const richDoc = [
  { id: 'x-head', type: 'heading', attrs: { level: 2 }, children: [{ text: '导出小标题' }] },
  { id: 'x-p1', type: 'paragraph', children: [{ text: '普通段落 ' }, { text: '加粗', bold: true }, { text: ' 结尾文字。' }] },
  { id: 'x-todo1', type: 'todo', attrs: { checked: true }, children: [{ text: '已完成待办' }] },
  { id: 'x-todo2', type: 'todo', attrs: { checked: false }, children: [{ text: '未完成待办' }] },
  { id: 'x-quote', type: 'quote', children: [{ text: '引用一行' }] },
  para('x-code', '```js\nconst a = 1;\n```'),
  para('x-list', '- 苹果\n- 香蕉'),
  para('x-callout', '> [!NOTE]\n提示内容'),
  { id: 'x-img', type: 'image', attrs: { fileId: 'img1' }, children: [] },
  { id: 'x-gal', type: 'gallery', attrs: { items: ['img1', 'img2'] }, children: [] },
  { id: 'x-att', type: 'attachment', fileId: 'att1', name: '报告.pdf', status: 'done', image: false, children: [] },
  { id: 'x-link', type: 'link-card', url: 'https://example.com/page', meta: { title: '示例页面', subtitle: '副标题', source: 'example.com', cover: '' }, status: 'done', children: [] },
  { id: 'x-music', type: 'musicCard', url: 'https://music.example.com/song', meta: { title: '示例歌曲', subtitle: '示例歌手', source: '示例音乐', cover: '' }, status: 'done', children: [] },
  { id: 'x-itc', type: 'imgTextCard', attrs: { fileId: 'img1' }, children: [{ text: '图文卡片说明' }] },
  { id: 'x-div', type: 'divider', children: [] },
];
for (let i = 0; i < 10; i++) richDoc.push(para('x-fill' + i, '填充段落 ' + i + '：' + '内容文字'.repeat(10)));
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: ts, memos: [
    { id: 'rich1', title: '打印测试', pinned: false, createdAt: ts, updatedAt: ts, doc: richDoc },
    { id: 'rich2', title: '另一篇', pinned: false, createdAt: ts3, updatedAt: ts3, doc: [para('y1', '第二篇正文。')] },
  ], avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: { img1: { name: '图一.png', type: 'image/png' }, img2: { name: '图二.png', type: 'image/png' }, att1: { name: '报告.pdf', type: 'application/pdf' } } }) },
  { name: 'attachments/img1', data: png1 },
  { name: 'attachments/img2', data: png2 },
  { name: 'attachments/att1', data: Buffer.from('%PDF-1.4 fake pdf bytes for export test') },
]);

const SNAP = () => {
  const blocks = [...document.querySelectorAll('.editor-body [data-bid]')].slice(0, 30).map(el => {
    const r = el.getBoundingClientRect();
    return { bid: el.getAttribute('data-bid'), x: Math.round(r.x * 10) / 10, y: Math.round(r.y * 10) / 10, w: Math.round(r.width * 10) / 10, h: Math.round(r.height * 10) / 10 };
  });
  const hit = document.elementFromPoint(innerWidth / 2, Math.min(innerHeight - 40, 500));
  const root = document.querySelector('#editor-root');
  return {
    blocks,
    bodyClass: document.body.className,
    bodyStyle: document.body.getAttribute('style') || '',
    rootStyle: root ? (root.getAttribute('style') || '') : '?',
    overlays: [...document.querySelectorAll('.menu-scrim,.sheet-scrim,.editor-export-panel,.editor-menu-panel,.bg-sheet')].map(e => e.className),
    hitInBody: !!(hit && hit.closest && hit.closest('.editor-body')),
    hitLabel: hit ? hit.tagName + '.' + String(hit.className).slice(0, 30) : 'none',
  };
};

async function importAndOpen(page) {
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 20000 });
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 8000 });
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
  await page.setInputFiles('#file-import', { name: 'export_rich.zip', mimeType: 'application/zip', buffer: fixtureZip });
  await page.waitForSelector('.backup-modal', { timeout: 8000 });
  await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
  await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
  await page.goto(base + '?open=rich1', { waitUntil: 'load' });
  await page.waitForSelector('.editor-body [data-bid]', { timeout: 15000 });
  await page.waitForTimeout(900);
  // 等媒体块图片就绪（导出快照以实时 DOM 为准，图未到齐时
  // 快照里是占位形态）；等不到不中断，后续断言会如实反映
  await page.waitForFunction(() => document.querySelectorAll('.editor-body img').length >= 4, null, { timeout: 8000 }).catch(() => {});
  await page.waitForTimeout(300);
  // 基线落定门（2026-12-03 四红根治）：编辑器在开屏
  // phase 0 已挂载于开屏之下（DOM 在、整页 opacity 抑
  // 制），上面固定等待合计 ~1.4s 短于开屏退出拍
  // ~1.52s——不开此门，调用方的 S0 基线会抓到开屏单色
  await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 10000 });
}

async function healthCheck(page, label, s0) {
  const s1 = await page.evaluate(SNAP);
  const diffs = [];
  if (s1.blocks.length !== s0.blocks.length) diffs.push(`count ${s0.blocks.length}->${s1.blocks.length}`);
  const n = Math.min(s0.blocks.length, s1.blocks.length);
  for (let i = 0; i < n; i++) {
    if (s0.blocks[i].bid !== s1.blocks[i].bid) { diffs.push(`bid[${i}]`); continue; }
    if (Math.abs(s0.blocks[i].y - s1.blocks[i].y) > 1.5) diffs.push(`${s0.blocks[i].bid}.y ${s0.blocks[i].y}->${s1.blocks[i].y}`);
    if (Math.abs(s0.blocks[i].x - s1.blocks[i].x) > 1.5) diffs.push(`${s0.blocks[i].bid}.x`);
    if (Math.abs(s0.blocks[i].h - s1.blocks[i].h) > 1.5) diffs.push(`${s0.blocks[i].bid}.h ${s0.blocks[i].h}->${s1.blocks[i].h}`);
    if (Math.abs(s0.blocks[i].w - s1.blocks[i].w) > 1.5) diffs.push(`${s0.blocks[i].bid}.w`);
  }
  ok(`${label} 返回后块几何与导出前一致`, diffs.length === 0, diffs.join(';') || 'identical');
  ok(`${label} 返回后无残留遮罩/面板`, s1.overlays.length === 0, JSON.stringify(s1.overlays));
  ok(`${label} 返回后 body/root 类与样式未变`, s1.bodyClass === s0.bodyClass && s1.bodyStyle === s0.bodyStyle && s1.rootStyle === s0.rootStyle);
  ok(`${label} 返回后正文中心命中正文`, s1.hitInBody, s1.hitLabel);
  // 打字探针的目标块须恒为可编辑块：x-p1 是存量 bool 标记段，
  // S3 起打开时归一为字面形态、按统一分类渲染为 md 预览（无
  // data-bid、点击进源码编辑），不再是普通可编辑段落；改用
  // 恒可编辑的引用块 x-quote，断言意图（返回后可打字且桥
  const pt = await page.evaluate(() => {
    const el = document.querySelector('.editor-body [data-bid="x-quote"]');
    if (!el) return null;
    const r = el.getBoundingClientRect();
    return { x: r.x + r.width / 2, y: r.y + r.height / 2 };
  });
  let alive = false;
  if (pt) {
    await page.mouse.click(pt.x, pt.y);
    await page.waitForTimeout(300);
    await page.keyboard.type('Z');
    await page.waitForTimeout(700);
    alive = await page.evaluate(() => {
      const el = document.querySelector('.editor-body [data-bid="x-quote"]');
      const dom = el ? el.innerText.includes('Z') : false;
      const sync = window.__mnSyncAll ? JSON.stringify(window.__mnSyncAll()).includes('Z') : false;
      return dom && sync;
    });
    await page.keyboard.press('Backspace');
    await page.waitForTimeout(300);
  }
  ok(`${label} 返回后可打字且桥同步`, alive);
}

function checkExportDoc(html, label) {
  ok(`${label} 主题已钉死（非 system）`, /data-export-theme="(light|dark)"/.test(html) && /style="color-scheme:(light|dark);--/.test(html));
  ok(`${label} 页眉为 chrome 快照（真实标题坞）`, html.includes('editor-title-dock') && html.includes('editor-fab left') || html.includes('editor-title-dock'));
  // 快照标记改查恒可编辑块 x-head（x-p1 自 S3 归一后是 md
  // 预览、无 data-bid，见 healthCheck 注）；模型 fallback 的
  // HTML 不含任何 data-bid，断言意图不变。
  ok(`${label} 正文为实时快照（含 data-bid）`, html.includes('data-bid="x-head"'));
  const dataImgs = (html.match(/<img[^>]+src="data:image\//g) || []).length;
  ok(`${label} 图片全部 data: 内嵌（图+画廊x2+图文卡）`, dataImgs >= 4, dataImgs);
  ok(`${label} 无 blob: 残留`, !html.includes('blob:'));
  ok(`${label} 待办为 checkbox 结构而非字形`, html.includes('todo-checkbox') && !html.includes('☑') && !html.includes('☐'));
  ok(`${label} 代码块已渲染（无围栏源码泄漏）`, html.includes('<pre') && !html.includes('```'));
  ok(`${label} 标注已渲染（无 [!NOTE] 源码泄漏）`, !html.includes('[!NOTE]'));
  for (const s of ['报告.pdf', '示例页面', '示例歌曲', '图文卡片说明', '已完成待办']) {
    ok(`${label} 内容含「${s}」`, html.includes(s));
  }
}

const MEASURE = () => {
  const q = (s) => document.querySelector(s);
  const cs = (el, p) => { if (!el) return null; return getComputedStyle(el).getPropertyValue(p); };
  const body = q('.editor-body');
  const header = q('.moment-export-header');
  return {
    shellPadTop: cs(q('.moment-export-shell'), 'padding-top'),
    headerH: header ? Math.round(header.getBoundingClientRect().height) : null,
    bodyFont: cs(body, 'font-size'),
    h2Font: cs(q('.editor-body .blk-h2, .editor-body .blk-h1, .editor-body .note-heading h2, .editor-body h2'), 'font-size'),
    preFont: cs(q('.editor-body pre'), 'font-size'),
    imgs: document.querySelectorAll('.editor-body img').length,
    todoBoxes: document.querySelectorAll('.editor-body .todo-checkbox').length,
    todoGeo: (() => {
      // 快照路径待办行 = 编辑面 .todo-row[.done]，模型兜底
      // 路径 = .note-todo[.is-checked]；两形态同规格（44 槽/
      // 左内距 6/gap 12/单行 34，iOS 对齐），量测双认（2026-12-06 双态合流批改判：
      // 原只认 .note-todo，快照路径恒 null 系量法漂移）。
      const row = q('.editor-body .note-todo, .editor-body .todo-row');
      const doneRow = q('.editor-body .note-todo.is-checked, .editor-body .todo-row.done');
      if (!row) return null;
      const rr = row.getBoundingClientRect();
      const slot = row.querySelector('.todo-checkbox').getBoundingClientRect();
      const txt = row.querySelector('.todo-text').getBoundingClientRect();
      const para = q('.editor-body p, .editor-body .note-text:not(.note-todo)');
      const pr = para ? para.getBoundingClientRect() : null;
      const dt = doneRow ? doneRow.querySelector('.todo-text') : null;
      const rcs = getComputedStyle(row);
      return {
        slotW: Math.round(slot.width), slotH: Math.round(slot.height),
        slotLeft: +(slot.left - rr.left).toFixed(1),
        textOff: +(txt.left - rr.left).toFixed(1),
        rowH: Math.round(rr.height), txtH: Math.round(txt.height),
        specPadL: parseFloat(rcs.paddingLeft), specPadT: parseFloat(rcs.paddingTop),
        specPadB: parseFloat(rcs.paddingBottom), specGap: parseFloat(rcs.columnGap),
        specMinH: parseFloat(rcs.minHeight),
        paraOff: pr ? +(pr.left - rr.left).toFixed(1) : null,
        doneStrike: dt ? cs(dt, 'text-decoration-line') : null,
      };
    })(),
    text: body ? body.innerText : '',
    headerText: header ? header.innerText : '',
    fabsOutsideHeader: [...document.querySelectorAll('.editor-fab')].filter(e => !e.closest('.moment-export-header')).length,
    junk: document.querySelectorAll('#editor-root,.menu-scrim,#slash-panel,.editor-export-panel,.editor-menu-panel').length,
  };
};

const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const captured = {};

for (const format of ['pdf', 'markdown', 'html']) {
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true, acceptDownloads: true });
  const page = await ctx.newPage();
  const errors = [];
  page.on('pageerror', (e) => errors.push(String(e)));
  let dlName = null;
  page.on('download', (d) => { dlName = d.suggestedFilename(); });
  await page.addInitScript(() => {
    window.__exportHtml = null;
    window.__seq = [];
    window.__blobs = [];
    window.__dlNames = [];
    // 无头 shell 的 download 事件不回传 download 属性名，
    // 改用 MutationObserver 抓锚点挂载瞬间的 download 值
    const mo = new MutationObserver((recs) => {
      for (const r of recs) for (const n of r.addedNodes) {
        if (n && n.tagName === 'A' && n.getAttribute('download')) window.__dlNames.push(n.getAttribute('download'));
        if (n && n.querySelectorAll) n.querySelectorAll('a[download]').forEach(a => window.__dlNames.push(a.getAttribute('download')));
      }
    });
    mo.observe(document, { childList: true, subtree: true });
    const oc = URL.createObjectURL.bind(URL);
    URL.createObjectURL = (b) => { try { window.__blobs.push(b); } catch (e) {} return oc(b); };
    window.open = () => {
      window.__seq.push('open');
      return {
        closed: false,
        focus() {},
        requestAnimationFrame(cb) { return setTimeout(cb, 16); },
        addEventListener() {},
        innerWidth: 816,
        print() { window.__seq.push('print'); },
        document: {
          open() { window.__seq.push('doc.open'); },
          write(s) { window.__seq.push('write'); window.__exportHtml = s; },
          close() { window.__seq.push('doc.close'); },
          images: [],
          querySelectorAll() { return []; },
          createElement() { return { style: {}, className: '', textContent: '', offsetHeight: 100, appendChild() {} }; },
          body: { firstChild: null, style: {}, appendChild() {} },
          head: { appendChild() {} },
        },
      };
    };
  });
  await importAndOpen(page);
  const s0 = await page.evaluate(SNAP);
  await page.click('.editor-fab.right');
  await page.waitForSelector('.editor-menu-panel', { timeout: 8000 });
  await page.locator('.editor-menu-panel .menu-item', { hasText: '导出' }).first().click();
  await page.waitForSelector('.editor-export-panel', { timeout: 8000 });
  await page.waitForTimeout(400);
  await page.click(`[data-export-format="${format}"]`);
  // 线 AS：MD/HTML 点按进子面板（形态/压缩），点导出钮才出文件。
  if (format !== 'pdf') {
    await page.waitForSelector('.export-go', { timeout: 8000 });
    ok(`${format} 子面板在位`, await page.locator('.export-opt-group').count() >= 2);
    await page.click('.export-go');
  }
  await page.waitForTimeout(1800);
  if (format === 'pdf') {
    const cap = await page.evaluate(() => ({ seq: window.__seq, html: window.__exportHtml }));
    ok('pdf 调用序 open→doc.open→write→print', JSON.stringify(cap.seq) === JSON.stringify(['open', 'doc.open', 'write', 'doc.close', 'print']), cap.seq.join('>'));
    ok('pdf 导出文档已生成', !!cap.html && cap.html.length > 50000, cap.html ? cap.html.length : 0);
    captured.pdfHtml = cap.html;
    if (cap.html) checkExportDoc(cap.html, 'pdf文档');
    await page.emulateMedia({ media: 'print' });
    await page.waitForTimeout(300);
    await page.emulateMedia({ media: 'screen' });
    await page.waitForTimeout(300);
  } else {
    const content = await page.evaluate(async () => {
      const b = window.__blobs[window.__blobs.length - 1];
      return b ? await b.text() : null;
    });
    const anchorName = await page.evaluate(() => window.__dlNames[window.__dlNames.length - 1] || null);
    ok(`${format} 下载文件名净化`, anchorName === '打印测试.' + (format === 'markdown' ? 'md' : 'html'), `${anchorName} (dl event: ${dlName})`);
    if (format === 'markdown') {
      const md = content || '';
      captured.md = md;
      ok('md 标题行', md.startsWith('# 打印测试'));
      ok('md 标题块层级与原版一致（## 而非 ###）', md.includes('\n## 导出小标题\n'));
      ok('md 待办', md.includes('- [x] 已完成待办') && md.includes('- [ ] 未完成待办'));
      ok('md 图片为 data URL', /<img src="data:image\/png;base64,[^"]*" alt="图一\.png">/.test(md));  // AO 折行形态：data 图走 <img> 折行形
      ok('md 画廊两图齐全', (md.match(/<img src="data:image\/png;base64,[^"]*" alt="图[一二]\.png">/g) || []).length >= 3);
      ok('md 附件为纯文本口径', md.includes('📎 报告.pdf') && !md.includes('[📎'));
      ok('md 链接卡', md.includes('[示例页面](https://example.com/page)'));
      ok('md 音乐卡', md.includes('[示例歌曲](https://music.example.com/song)'));
      ok('md 图文卡带说明', md.includes('说明：图文卡片说明'));
      ok('md 代码段原样', md.includes('```js\nconst a = 1;\n```'));
    } else {
      captured.htmlDoc = content;
      if (content) checkExportDoc(content, 'html文档');
    }
  }
  await healthCheck(page, format, s0);
  ok(`${format} 全程无 pageerror`, errors.length === 0, errors.slice(0, 2).join(' | '));
  await ctx.close();
}

// ---------- 线 AS：压缩子面板真路径 ----------
// 行为锁：默认关导出 PNG 原图；体积优先+WebP
// 后 PNG 截图类无损转 WebP（引用 mime 变、
// 体积不增）；选项落盘（localStorage 键在位）；
// PDF 路径不受选项影响（恒 PNG 原图）。
{
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true, acceptDownloads: true });
  const page = await ctx.newPage();
  page.on('pageerror', (e) => console.log('AS pageerror:', String(e).slice(0, 200)));
  page.on('console', (m) => { if (m.type() === 'error') console.log('AS console:', m.text().slice(0, 200)); });
  await page.addInitScript(() => {
    window.__exportHtml = null;
    window.__blobs = [];
    const oc = URL.createObjectURL.bind(URL);
    URL.createObjectURL = (b) => { try { window.__blobs.push(b); } catch (e) {} return oc(b); };
    window.open = () => ({
      closed: false,
      focus() {},
      requestAnimationFrame(cb) { return setTimeout(cb, 16); },
      addEventListener() {},
      innerWidth: 816,
      print() {},
      document: {
        open() {},
        write(s) { window.__exportHtml = s; },
        close() {},
        images: [],
        querySelectorAll() { return []; },
        createElement() { return { style: {}, className: '', textContent: '', offsetHeight: 100, appendChild() {} }; },
        body: { firstChild: null, style: {}, appendChild() {} },
        head: { appendChild() {} },
      },
    });
  });
  // AS 夹具：大图 PNG（35KB 截图类）专用导入，
  // 1×1 小图无损转码不更小、锁不出 WebP 路径。
  const bigPng = Buffer.from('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', 'base64');
  const asZip = zipStore([
    { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: ts, memos: [
      { id: 'as1', title: '压缩测试', pinned: false, createdAt: ts, updatedAt: ts, doc: [
        para('a-p1', '压缩段正文'),
        { id: 'a-img', type: 'image', attrs: { fileId: 'big1' }, children: [] },
      ] },
    ], avatars: {} }) },
    { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: { big1: { name: '截图.png', type: 'image/png' } } }) },
    { name: 'attachments/big1', data: bigPng },
  ]);
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 20000 });
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 8000 });
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
  await page.setInputFiles('#file-import', { name: 'as.zip', mimeType: 'application/zip', buffer: asZip });
  await page.waitForSelector('.backup-modal', { timeout: 8000 });
  await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
  await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
  await page.goto(base + '?open=as1', { waitUntil: 'load' });
  await page.waitForSelector('.editor-body [data-bid]', { timeout: 15000 });
  await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 10000 });
  async function openMdSub() {
    await page.click('.editor-fab.right');
    await page.waitForSelector('.editor-menu-panel', { timeout: 8000 });
    await page.locator('.editor-menu-panel .menu-item', { hasText: '导出' }).first().click();
    await page.waitForSelector('.editor-export-panel', { timeout: 8000 });
    await page.waitForTimeout(300);
    await page.click('[data-export-format="markdown"]');
    await page.waitForSelector('.export-go', { timeout: 8000 });
  }
  async function lastMd() {
    return await page.evaluate(async () => {
      const b = window.__blobs[window.__blobs.length - 1];
      return b ? await b.text() : '';
    });
  }
  await openMdSub();
  await page.click('.export-go');
  await page.waitForTimeout(1500);
  const mdOff = await lastMd();
  ok('AS 默认关 PNG 原图', /<img src="data:image\/png;base64,/.test(mdOff) && !mdOff.includes('data:image/webp'));
  await openMdSub();
  // 体积优先（第三个档位钮）→ 格式默认 JPEG，改选 WebP。
  await page.locator('.export-opt-group .seg-btn', { hasText: '体积优先' }).click();
  await page.locator('.export-opt-group .seg-btn', { hasText: 'WebP' }).click();
  const persisted = await page.evaluate(() => localStorage.getItem('moment_export_image_opts_v1'));
  ok('AS 选项落盘', !!persisted && persisted.includes('compact') && persisted.includes('webp'), persisted || '');
  const blobsBefore = await page.evaluate(() => window.__blobs.length);
  await page.click('.export-go');
  // 压缩编码在 wasm 侧耗时随机器浮动：等新 blob 落地而非固定等待。
  await page.waitForFunction((n) => window.__blobs.length > n, blobsBefore, { timeout: 90000 });
  const mdCompact = await lastMd();
  ok('AS 体积优先 WebP 引用', mdCompact.includes('<img src="data:image/webp;base64,'));
  ok('AS 压缩体积不增', mdCompact.length <= mdOff.length, `${mdCompact.length} vs ${mdOff.length}`);
  // PDF 保真：选项开着时 PDF 文档仍 PNG 原图。
  await page.click('.editor-fab.right');
  await page.waitForSelector('.editor-menu-panel', { timeout: 8000 });
  await page.locator('.editor-menu-panel .menu-item', { hasText: '导出' }).first().click();
  await page.waitForSelector('.editor-export-panel', { timeout: 8000 });
  await page.waitForTimeout(300);
  await page.click('[data-export-format="pdf"]');
  await page.waitForTimeout(1800);
  const pdfHtml = await page.evaluate(() => window.__exportHtml || '');
  ok('AS PDF 恒原图', pdfHtml.includes('data:image/png') && !pdfHtml.includes('data:image/webp'));
  // 复位关，避免污染后续段（新 context 本不共享，仍显式复位）。
  await page.evaluate(() => localStorage.removeItem('moment_export_image_opts_v1'));
  await ctx.close();
}

// ---------- PDF 被拦截时的提示与健康 ----------
{
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
  const page = await ctx.newPage();
  await page.addInitScript(() => { window.open = () => null; });
  await importAndOpen(page);
  const s0 = await page.evaluate(SNAP);
  await page.click('.editor-fab.right');
  await page.waitForSelector('.editor-menu-panel', { timeout: 8000 });
  await page.locator('.editor-menu-panel .menu-item', { hasText: '导出' }).first().click();
  await page.waitForSelector('.editor-export-panel', { timeout: 8000 });
  await page.waitForTimeout(400);
  await page.click('[data-export-format="pdf"]');
  // PDF 失败投失败 toast（failtoast，用户 2026-12-08
  // 裁定去除原错误徽章浮点）——等 toast 出现，断言文案
  // 对应 export.pdf_blocked，且无浮点残留。
  let toastMsg = '';
  try {
    await page.waitForFunction(() => (document.querySelector('.fail-toast')?.innerText || '').includes('阻止了 PDF 导出窗口'), null, { timeout: 6000 });
    toastMsg = await page.evaluate(() => document.querySelector('.fail-toast')?.innerText || '');
  } catch (e) {}
  ok('pdf 被拦截时给出明确提示', toastMsg.includes('阻止了 PDF 导出窗口'), toastMsg);
  ok('pdf 失败无诊断浮点残留', await page.evaluate(() => !document.querySelector('.eb-badge')));
  await page.waitForTimeout(900);
  await healthCheck(page, 'pdf-blocked', s0);
  await ctx.close();
}

// ---------- PDF 成功后遮罩残留（rAF 饥饿口径） ----------
// 开场动画靠双 rAF 清除 closing 态；页面被遮挡/隐藏、合成
// 器停摆时 rAF 永不触发。旧实现以 closing 视觉态作关闭门
// 闩，关闭被整体吞掉：透明 .menu-scrim 与 opacity-0 面板
{
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true, acceptDownloads: true });
  const page = await ctx.newPage();
  const errors = [];
  page.on('pageerror', (e) => errors.push(String(e)));
  await page.addInitScript(() => {
    window.requestAnimationFrame = () => 0; // rAF 饥饿：回调永不触发
    window.__seq = [];
    window.open = () => {
      window.__seq.push('open');
      return {
        closed: false,
        focus() {},
        requestAnimationFrame(cb) { return setTimeout(cb, 16); },
        addEventListener() {},
        innerWidth: 816,
        print() { window.__seq.push('print'); },
        document: {
          open() { window.__seq.push('doc.open'); },
          write(s) { window.__seq.push('write'); window.__exportHtml = s; },
          close() { window.__seq.push('doc.close'); },
          images: [],
          querySelectorAll() { return []; },
          createElement() { return { style: {}, className: '', textContent: '', offsetHeight: 100, appendChild() {} }; },
          body: { firstChild: null, style: {}, appendChild() {} },
          head: { appendChild() {} },
        },
      };
    };
  });
  // 导入流程本地复刻 importAndOpen：rAF 饥饿下
  // waitForFunction 的默认 rAF 轮询永不触发（实测导入 2s
  // 完成、等待却 60s 超时），完成判定改走 setTimeout 轮询
  // Diag 的 IMPORT ok 行；其余 waitForSelector 为突变驱动，
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 20000 });
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 8000 });
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
  await page.setInputFiles('#file-import', { name: 'export_rich.zip', mimeType: 'application/zip', buffer: fixtureZip });
  await page.waitForSelector('.backup-modal', { timeout: 8000 });
  await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
  let imported = false;
  for (let i = 0; i < 80 && !imported; i++) {
    imported = await page.evaluate(() => (localStorage.getItem('moment_diag_v1') || '').includes('IMPORT ok'));
    if (!imported) await page.waitForTimeout(250);
  }
  ok('pdf-raf-starved 夹具导入完成', imported);
  await page.goto(base + '?open=rich1', { waitUntil: 'load' });
  await page.waitForSelector('.editor-body [data-bid]', { timeout: 15000 });
  await page.waitForTimeout(900);
  await page.click('.editor-fab.right');
  await page.waitForSelector('.editor-menu-panel', { timeout: 8000 });
  await page.locator('.editor-menu-panel .menu-item', { hasText: '导出' }).first().click();
  await page.waitForSelector('.editor-export-panel', { timeout: 8000 });
  await page.waitForTimeout(600);
  await page.click('[data-export-format="pdf"]');
  let printed = false;
  for (let i = 0; i < 60 && !printed; i++) {
    printed = await page.evaluate(() => (window.__seq || []).includes('print'));
    if (!printed) await page.waitForTimeout(250);
  }
  ok('pdf-raf-starved 导出流程走完（open→write→print）', printed, (await page.evaluate(() => window.__seq || [])).join('>'));
  await page.waitForTimeout(1200);
  const s1 = await page.evaluate(SNAP);
  ok('pdf-raf-starved 导出后无残留遮罩/面板', s1.overlays.length === 0, JSON.stringify(s1.overlays));
  ok('pdf-raf-starved 导出后正文中心命中正文', s1.hitInBody, s1.hitLabel);
  let menuReopened = false;
  try {
    await page.click('.editor-fab.right');
    await page.waitForSelector('.editor-menu-panel', { timeout: 5000 });
    menuReopened = true;
  } catch (e) {}
  ok('pdf-raf-starved 导出后 ••• 可点开菜单', menuReopened);
  if (menuReopened) {
    await page.mouse.click(196, 500);
    await page.waitForTimeout(700);
    const s2 = await page.evaluate(SNAP);
    ok('pdf-raf-starved 菜单可经遮罩关闭且无残留', s2.overlays.length === 0, JSON.stringify(s2.overlays));
  }
  ok('pdf-raf-starved 全程无 pageerror', errors.length === 0, errors.slice(0, 2).join(' | '));
  await ctx.close();
}

// ---------- 打印侧量测：Rust 文档 vs 原版文档 ----------
{
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 } });
  const page = await ctx.newPage();
  let rustM = null;
  if (captured.pdfHtml) {
    await page.setContent(captured.pdfHtml, { waitUntil: 'load' });
    await page.emulateMedia({ media: 'print' });
    await page.waitForTimeout(300);
    rustM = await page.evaluate(MEASURE);
    ok('打印 文档无编辑器残留（根节点/遮罩/面板）', rustM.junk === 0, rustM.junk);
    ok('打印 FAB 仅出现在页眉快照内', rustM.fabsOutsideHeader === 0, rustM.fabsOutsideHeader);
    ok('打印 页眉含标题与副行', rustM.headerText.includes('打印测试') && rustM.headerText.includes('字'), rustM.headerText.replace(/\n/g, ' ').slice(0, 60));
    ok('打印 壳层 print 边距归零', rustM.shellPadTop === '0px', rustM.shellPadTop);
    ok('打印 正文图齐全', rustM.imgs >= 4, rustM.imgs);
    ok('打印 待办复选框齐全', rustM.todoBoxes === 2, rustM.todoBoxes);
    // §74 待办行几何收敛编辑页 .todo-row 规格（iOS 对齐）：44 槽贴左内距 6、
    // 文字起点 +62（6+44+12）、单行行高 34、已办删除线；段落负对照起点贴行左
    // （量测须能区分待办行与普通段落，防虚报）。
    const tg = rustM.todoGeo;
    const expRowH = tg ? (Number.isFinite(tg.specMinH) ? tg.specMinH : tg.specPadT + tg.specPadB + tg.txtH) : NaN;
    ok('打印 待办槽达触控下限且左贴行内距', tg && tg.slotW >= 44 && Math.abs(tg.slotW - tg.slotH) <= 1 && Math.abs(tg.slotLeft - tg.specPadL) <= 1, JSON.stringify(tg));
    ok('打印 待办单行行高随行规格', tg && Math.abs(tg.rowH - expRowH) <= 1, tg && tg.rowH);
    ok('打印 待办文字起点=内距+槽+gap', tg && Math.abs(tg.textOff - (tg.specPadL + tg.slotW + tg.specGap)) <= 1.5, tg && tg.textOff);
    ok('打印 已办文字带删除线', rustM.todoGeo && /line-through/.test(rustM.todoGeo.doneStrike || ''), rustM.todoGeo && rustM.todoGeo.doneStrike);
    ok('打印 段落负对照起点不带待办偏移', rustM.todoGeo && rustM.todoGeo.paraOff !== null && rustM.todoGeo.paraOff < 20, rustM.todoGeo && rustM.todoGeo.paraOff);
    ok('打印 标题字号大于正文', parseFloat(rustM.h2Font) > parseFloat(rustM.bodyFont), `${rustM.h2Font} vs ${rustM.bodyFont}`);
  }
  // 原版同输入生成（不可达则跳过整段）
  let origM = null;
  try {
    const opage = await ctx.newPage();
    await opage.goto(origBase + 'Moment.html', { waitUntil: 'load', timeout: 15000 });
    await opage.waitForFunction(() => !!window.MynoteEditorExport, null, { timeout: 12000 });
    const origHtml = await opage.evaluate(({ doc, files }) => {
      return window.MynoteEditorExport.toHTMLDocument(doc, '打印测试', files, null, {
        subtitle: '11月21日 · 100字', theme: 'light', themeVariables: {},
        pageBackgroundColor: '', pageTextColor: '', avatarUrl: '',
      });
    }, { doc: richDoc, files: {
      img1: { url: 'data:image/png;base64,' + PNG1_B64, name: '图一.png', type: 'image/png', size: png1.length },
      img2: { url: 'data:image/png;base64,' + PNG2_B64, name: '图二.png', type: 'image/png', size: png2.length },
      att1: { url: 'data:application/pdf;base64,' + Buffer.from('%PDF-1.4 fake pdf bytes for export test').toString('base64'), name: '报告.pdf', type: 'application/pdf', size: 38 },
    } });
    await opage.close();
    const p2 = await ctx.newPage();
    await p2.setContent(origHtml, { waitUntil: 'load' });
    await p2.emulateMedia({ media: 'print' });
    await p2.waitForTimeout(300);
    origM = await p2.evaluate(MEASURE);
    await p2.close();
    console.log('[orig-print] ' + JSON.stringify({ shellPadTop: origM.shellPadTop, headerH: origM.headerH, bodyFont: origM.bodyFont, h2Font: origM.h2Font, preFont: origM.preFont, imgs: origM.imgs, todoBoxes: origM.todoBoxes }));
  } catch (e) {
    console.log('SKIP 原版对照（8097 不可达或导出模块未就绪）: ' + String(e).slice(0, 120));
  }
  if (rustM && origM) {
    ok('对照 正文字号一致', rustM.bodyFont === origM.bodyFont, `${rustM.bodyFont} vs ${origM.bodyFont}`);
    ok('对照 壳层 print 边距一致', rustM.shellPadTop === origM.shellPadTop, `${rustM.shellPadTop} vs ${origM.shellPadTop}`);
    ok('对照 页眉高度近似（±26px）', Math.abs(rustM.headerH - origM.headerH) <= 26, `${rustM.headerH} vs ${origM.headerH}`);
    ok('对照 图片数一致', rustM.imgs === origM.imgs, `${rustM.imgs} vs ${origM.imgs}`);
    ok('对照 待办复选框数一致', rustM.todoBoxes === origM.todoBoxes, `${rustM.todoBoxes} vs ${origM.todoBoxes}`);
    ok('对照 标题字号一致', rustM.h2Font === origM.h2Font, `${rustM.h2Font} vs ${origM.h2Font}`);
    for (const s of ['报告.pdf', '示例页面', '示例歌曲', '图文卡片说明']) {
      ok(`对照 原版含「${s}」且 Rust 亦含`, origM.text.includes(s) && rustM.text.includes(s));
    }
  }
  await ctx.close();
}

await browser.close();
console.log('ERRORS: ' + (checker.fails ? `${checker.fails} assertion(s) failed` : 'none'));
process.exit(checker.fails ? 1 : 0);
