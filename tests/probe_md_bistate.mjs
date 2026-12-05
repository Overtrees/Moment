// 专用探针（骨架）：MD 双态状态机（web-md-bistate 丙线，2026-12-05）。
// 覆盖新交互五条 + 公式双态（MB-A/B/C/D/E/F/X，设计与处置账见
// docs/reports/census_web_md_bistate_tests_20261205.md）。
// 断言只经「态契约访问器」读状态（锁状态机机制、不锁类名字面）；
// 甲/乙线契约（AL-1）未落定前 CONTRACT.bound=false，运行即以
// 退出码 2 停跑并打印 SKELETON——不冒充通过、不接入 run_all。
// 契约落定后只改下方 CONTRACT 表一处（访问器实现 + bound=true）。
// 注：playwright-core 走动态 import——未绑定时须在加载它之前停跑。

// ================= 态契约访问器（AL-1 待对齐） =================
const CONTRACT = {
  bound: false,
  // 块态：'edit' | 'render' | null（非双态块）
  async stateOf(page, bid) { throw new Error('CONTRACT UNBOUND: stateOf'); },
  // 编辑面源码字面（骨架 + 文本）
  async editText(page, bid) { throw new Error('CONTRACT UNBOUND: editText'); },
  // 渲染面：{ present, text, html }
  async renderFace(page, bid) { throw new Error('CONTRACT UNBOUND: renderFace'); },
  // 块根元素句柄选择器（供点击/量测）
  blockSel(bid) { throw new Error('CONTRACT UNBOUND: blockSel'); },
  // 渲染态内的公式面（MB-F）：{ present, hasSource }
  async mathFace(page, bid) { throw new Error('CONTRACT UNBOUND: mathFace'); },
  // Diag 迁移记行检索词（MB-X1）：{ enterEdit, commit, reEdit }
  diagTokens: { enterEdit: '__AL1_DIAG_ENTER_EDIT', commit: '__AL1_DIAG_COMMIT', reEdit: '__AL1_DIAG_REEDIT' },
};
if (!CONTRACT.bound) {
  console.log('SKELETON: probe_md_bistate 未绑定态契约（AL-1 待对齐），断言未运行。');
  process.exit(2);
}
const { chromium } = await import('playwright-core');

const base = process.argv[2] || 'http://localhost:8096/';
const exe = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const L = (...a) => console.log(...a);
let fails = 0;
const ok = (name, cond, extra = '') => { L(cond ? '✓' : '✗ FAIL', name, extra); if (!cond) fails++; };

// ---- 夹具（与 probe_slash_anchor 同路：ZIP 导入 + IDB 组装读） ----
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
  end.setUint32(12, cdSize, true); end.setUint16(16, offset, true);
  return Buffer.concat([...chunks, ...central, Buffer.from(end.buffer)]);
}
const ts = new Date().toISOString();
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const memo = (id, title, doc) => ({ id, title, pinned: false, createdAt: ts, updatedAt: ts, doc });
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: ts, memos: [
    memo('mb-main', '双态主篇', [para('mb-p0', '起始段落')]),
    memo('mb-md', '双态MD段篇', [para('mb-m0', '前文'), para('mb-m1', '## 标题行'), para('mb-m2', '后文段落')]),
    memo('mb-math', '双态公式篇', [para('mb-f0', '前 $x^2$ 后')]),
    memo('mb-tail', '双态尾篇', [para('mb-t0', '唯一前段'), para('mb-t1', '> 引用尾行')]),
  ], avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);
async function importFixture(page) {
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 20000 });
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 8000 });
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
  await page.setInputFiles('#file-import', { name: 'md_bistate.zip', mimeType: 'application/zip', buffer: fixtureZip });
  await page.waitForSelector('.backup-modal', { timeout: 8000 });
  await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
  await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
}
async function openMemo(page, id) {
  await page.goto(base + '?open=' + id, { waitUntil: 'load' });
  await page.waitForSelector('.editor-body [data-bid]', { timeout: 15000 });
  await page.waitForTimeout(800);
}
const readDoc = (page, title) => page.evaluate(async (t) => {
  const db = await new Promise((res, rej) => { const r = indexedDB.open('moment-web'); r.onsuccess = () => res(r.result); r.onerror = () => rej(r.error); });
  const getKv = (k) => new Promise((res) => { const rq = db.transaction('kv', 'readonly').objectStore('kv').get(k); rq.onsuccess = () => res(rq.result); rq.onerror = () => res(undefined); });
  const legacy = await getKv('memos_json');
  let raw = legacy;
  if (raw === undefined) {
    const meta = await getKv('backup_meta'); if (!meta) return null;
    const order = JSON.parse((await getKv('memos_order')) || '[]');
    const [vals, ks] = await Promise.all([
      new Promise((res) => { const rq = db.transaction('memos', 'readonly').objectStore('memos').getAll(); rq.onsuccess = () => res(rq.result || []); rq.onerror = () => res([]); }),
      new Promise((res) => { const rq = db.transaction('memos', 'readonly').objectStore('memos').getAllKeys(); rq.onsuccess = () => res(rq.result || []); rq.onerror = () => res([]); }),
    ]);
    const byId = new Map(ks.map((k, i) => [String(k), vals[i]]));
    const root = JSON.parse(meta);
    root.memos = order.map((id) => byId.get(String(id))).filter((v) => v !== undefined).map((v) => JSON.parse(v));
    raw = JSON.stringify(root);
  }
  const data = JSON.parse(raw);
  const m = (Array.isArray(data) ? data : data.memos || []).find((x) => x.title === t);
  if (!m) return null;
  const textOf = (n) => (n.children || []).map((c) => c.text || '').join('');
  return m.doc.map((b) => ({ id: b.id, type: b.type, text: textOf(b) }));
}, title);
const caretInfo = (page) => page.evaluate(() => {
  const s = window.getSelection(); if (!s.rangeCount) return null;
  const node = s.getRangeAt(0).startContainer;
  const el = node.nodeType === 1 ? node.closest('[data-bid]') : node.parentElement.closest('[data-bid]');
  return { bid: el ? el.dataset.bid : null, off: s.getRangeAt(0).startOffset, focusInEditor: !!document.activeElement?.closest?.('.editor-body') || document.activeElement?.dataset?.bid !== undefined };
});
async function clickBlockStart(page, bid) {
  const pt = await page.evaluate((b) => {
    const el = document.querySelector('[data-bid="' + b + '"]');
    if (!el) return null;
    const r = el.getBoundingClientRect();
    return { x: r.x + 24, y: r.y + r.height / 2 };
  }, bid);
  if (pt) await page.mouse.click(pt.x, pt.y);
  await page.waitForTimeout(250);
}
// 在当前光标段行尾开斜杠并点选 act 行，返回新块 bid（文档序末位新增/转化块）
async function slashPick(page, act) {
  await page.keyboard.press('End');
  await page.keyboard.type('/');
  await page.waitForSelector('.slash-panel .slash-row[data-act="' + act + '"]', { timeout: 8000 });
  await page.click('.slash-panel .slash-row[data-act="' + act + '"]');
  await page.waitForTimeout(500);
}

const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 160)));
await importFixture(page);

// ---------- MB-E 普通段落回车（规则⑤，先行基线） ----------
await openMemo(page, 'mb-main');
await clickBlockStart(page, 'mb-p0');
await page.keyboard.press('End');
await page.keyboard.press('Enter');
await page.waitForTimeout(400);
{ const d = await readDoc(page, '双态主篇');
  ok('MB-E1 普通段回车拆两段', !!d && d.length === 2 && d[0].text === '起始段落' && d[1].text === '', JSON.stringify(d));
  const st = await CONTRACT.stateOf(page, 'mb-p0');
  ok('MB-E2 普通段回车不触发态迁移', st === null, 'state=' + st); }

// ---------- MB-A/B 逐项：选入编辑态 → 改文本 → 回车渲染 ----------
const KINDS = [
  { act: 'heading1', label: '标题一', typeText: '双态标题', renderHas: '双态标题' },
  { act: 'quote', label: '引用', typeText: '双态引用', renderHas: '双态引用' },
  { act: 'todo', label: '待办', typeText: '双态待办', renderHas: '双态待办' },
  { act: 'bulletList', label: '无序列表', typeText: '双态列表项', renderHas: '双态列表项' },
  { act: 'numberList', label: '有序列表', typeText: '双态有序项', renderHas: '双态有序项' },
  { act: 'callout', label: '标注', typeText: '双态标注', renderHas: '双态标注' },
  { act: 'codeBlock', label: '代码', typeText: 'code line', renderHas: 'code line' },
];
for (const k of KINDS) {
  await openMemo(page, 'mb-main');
  const before = await readDoc(page, '双态主篇');
  await clickBlockStart(page, before[before.length - 1].id);
  await slashPick(page, k.act);
  const dAfter = await readDoc(page, '双态主篇');
  const newBid = dAfter[dAfter.length - 1].id;
  const st1 = await CONTRACT.stateOf(page, newBid);
  ok(`MB-A1 ${k.label} 选入 = 编辑态`, st1 === 'edit', 'state=' + st1);
  const et = await CONTRACT.editText(page, newBid);
  ok(`MB-A4 ${k.label} 编辑态骨架在位`, typeof et === 'string' && et.length >= 0 && et !== null, JSON.stringify(et));
  await page.keyboard.type(k.typeText);
  await page.waitForTimeout(200);
  const stMid = await CONTRACT.stateOf(page, newBid);
  ok(`MB-B3 ${k.label} 打字不提交（仍编辑态）`, stMid === 'edit', 'state=' + stMid);
  const nBefore = (await readDoc(page, '双态主篇')).length;
  await page.keyboard.press('Enter');
  await page.waitForTimeout(500);
  const st2 = await CONTRACT.stateOf(page, newBid);
  const rf = await CONTRACT.renderFace(page, newBid);
  ok(`MB-B1 ${k.label} 回车 = 渲染态且呈新文本`, st2 === 'render' && !!rf && rf.present && rf.text.includes(k.renderHas), 'state=' + st2 + ' rf=' + JSON.stringify(rf && rf.text));
  if (k.act !== 'codeBlock' && !k.act.includes('List')) {
    const nAfter = (await readDoc(page, '双态主篇')).length;
    ok(`MB-B2 ${k.label} 回车不拆块`, nAfter === nBefore, nBefore + '->' + nAfter);
  }
  // MB-C 往返：点渲染态回编辑态、源码恒等、再改再渲染
  const srcBefore = await CONTRACT.editText(page, newBid).catch(() => null);
  await clickBlockStart(page, newBid);
  const st3 = await CONTRACT.stateOf(page, newBid);
  ok(`MB-C1 ${k.label} 点渲染态 = 回编辑态`, st3 === 'edit', 'state=' + st3);
  const et2 = await CONTRACT.editText(page, newBid);
  ok(`MB-C1 ${k.label} 往返源码含已提交文本`, typeof et2 === 'string' && et2.includes(k.typeText), JSON.stringify(et2));
  await page.keyboard.press('Enter');
  await page.waitForTimeout(400);
  const st4 = await CONTRACT.stateOf(page, newBid);
  ok(`MB-C2 ${k.label} 再回车回渲染态`, st4 === 'render', 'state=' + st4);
  void srcBefore;
}

// ---------- MB-A2/A3 负对照：卡片块豁免 / 行内动作不产双态块 ----------
await openMemo(page, 'mb-main');
{ const d = await readDoc(page, '双态主篇');
  await clickBlockStart(page, d[d.length - 1].id);
  await slashPick(page, 'highlight');
  const d2 = await readDoc(page, '双态主篇');
  const last = d2[d2.length - 1];
  const st = await CONTRACT.stateOf(page, last.id);
  ok('MB-A3 行内动作不产双态块', st === null, 'state=' + st); }

// ---------- MB-D MD 段往返 + 点下方空白 ----------
await openMemo(page, 'mb-md');
{ const st0 = await CONTRACT.stateOf(page, 'mb-m1');
  ok('MB-D1 存量 MD 段初始 = 渲染态', st0 === 'render', 'state=' + st0);
  await clickBlockStart(page, 'mb-m1');
  const st1 = await CONTRACT.stateOf(page, 'mb-m1');
  const et = await CONTRACT.editText(page, 'mb-m1');
  ok('MB-D1 点 MD 段入编辑态且源码为原文', st1 === 'edit' && typeof et === 'string' && et.includes('## 标题行'), 'state=' + st1 + ' et=' + JSON.stringify(et));
  await page.keyboard.press('Enter');
  await page.waitForTimeout(400);
  const st2 = await CONTRACT.stateOf(page, 'mb-m1');
  ok('MB-D1 MD 段回车回渲染态', st2 === 'render', 'state=' + st2);
  // D2：点 MD 块下半部空白 → 光标落下方段行首
  const pt = await page.evaluate(() => {
    const el = document.querySelector('[data-bid="mb-m1"]');
    const wrap = el.closest('.blk-wrap') || el;
    const r = wrap.getBoundingClientRect();
    return { x: r.x + r.width / 2, y: r.bottom + 6 };
  });
  await page.mouse.click(pt.x, pt.y);
  await page.waitForTimeout(400);
  const ci = await caretInfo(page);
  ok('MB-D2 点 MD 块下方空白 = 下方段行首落点', !!ci && ci.bid === 'mb-m2' && ci.off === 0, JSON.stringify(ci)); }

// ---------- MB-D3 尾块下方新建 ----------
await openMemo(page, 'mb-tail');
{ const pt = await page.evaluate(() => {
    const el = document.querySelector('[data-bid="mb-t1"]');
    const wrap = el.closest('.blk-wrap') || el;
    const r = wrap.getBoundingClientRect();
    return { x: r.x + r.width / 2, y: r.bottom + 10 };
  });
  await page.mouse.click(pt.x, pt.y);
  await page.waitForTimeout(500);
  const d = await readDoc(page, '双态尾篇');
  const ci = await caretInfo(page);
  ok('MB-D3 末位 MD 块下方点按新建空段且光标落其行首', !!d && d.length === 3 && d[2].text === '' && !!ci && ci.off === 0, JSON.stringify(d) + ' ' + JSON.stringify(ci)); }

// ---------- MB-F 公式双态 ----------
await openMemo(page, 'mb-math');
{ const mf = await CONTRACT.mathFace(page, 'mb-f0');
  ok('MB-F1 公式渲染态呈渲染面、无源码兜底（合法 TeX）', !!mf && mf.present && mf.hasSource === false, JSON.stringify(mf));
  await clickBlockStart(page, 'mb-f0');
  const et = await CONTRACT.editText(page, 'mb-f0');
  ok('MB-F2 点公式入编辑态、TeX 字面可编辑', typeof et === 'string' && et.includes('$x^2$'), JSON.stringify(et));
  await page.keyboard.press('End');
  await page.keyboard.type('');
  // 改 TeX：全选编辑面文本重打（编辑面为该块源码）
  await page.keyboard.press('Control+a');
  await page.keyboard.type('前 $\\frac{1}{2}$ 后');
  await page.keyboard.press('Enter');
  await page.waitForTimeout(500);
  const mf2 = await CONTRACT.mathFace(page, 'mb-f0');
  const d = await readDoc(page, '双态公式篇');
  ok('MB-F3 改 TeX 回车再渲染、模型字面同步', !!mf2 && mf2.present && !!d && d[0].text.includes('$\\frac{1}{2}$'), JSON.stringify(d)); }

// ---------- MB-X1 Diag 迁移记行 ----------
{ const diag = await page.evaluate(() => {
    try { return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]'); } catch (e) { return []; }
  }).catch(() => []);
  const lines = (Array.isArray(diag) ? diag : []).map((x) => (typeof x === 'string' ? x : x.text || ''));
  ok('MB-X1 态迁移 Diag 记行在位（入编辑/提交）',
    lines.some((l) => l.includes(CONTRACT.diagTokens.enterEdit)) && lines.some((l) => l.includes(CONTRACT.diagTokens.commit)),
    'tokens=' + JSON.stringify(CONTRACT.diagTokens)); }

await ctx.close();
await browser.close();
L(fails === 0 ? 'MD-BISTATE ALL PASS' : ('MD-BISTATE FAILURES: ' + fails));
process.exit(fails === 0 ? 0 : 1);
