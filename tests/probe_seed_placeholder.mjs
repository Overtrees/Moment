// 探针（feat_seed_placeholder_coverage）：种子占位文 Web 侧
// 可执行覆盖——六串走键（[199]/[200]）此前在 Web 只有静态
// 锁；本探针五语逐语言真跑斜杠命令读回落盘对账：
//   bold 无选区 → 字面 **editor.inline_seed**（Web 段落的
//     规范落盘形态为 MD 字面：桥 applyInline 造 <b> 元素、
//     回 Rust 序列化为 **…**，与 highlight 同构；原生侧
//     则为带 bold 标记的 run，两端形态各自成形、种子值
//     本身逐字对账）
//   highlight 无选区 → 字面 ==editor.inline_seed==
//   link 无选区 → 字面 [editor.link_seed](url)
//   imgTextCard → 块 type=imgTextCard、text=media.imgtext_seed
//   imageTextRow → 块 type=imageTextRow、text=media.imgtext_row_seed
// 期望值自 rust/apps/web/lang 五包直读（不转抄）；语言经
// moment_lang 偏好 + 包缓存落定后从列表点开夹具篇（真实
// 用户路径，桥在编辑器挂载时按已应用语言注入种子）。
// callout/list 两串 Web 写点由 ops.rs cargo 测覆盖
// （true_form_callout/list），不在本探针面。
// 用法：node probe_seed_placeholder.mjs [base]
import { chromium } from 'playwright-core';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';

const base = process.argv[2] || 'http://localhost:8096/';
const here = dirname(fileURLToPath(import.meta.url));
const pack = (code) => JSON.parse(readFileSync(
  join(here, '..', 'rust', 'apps', 'web', 'lang', code + '.json'),
  'utf8'));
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

const ts = new Date().toISOString();
const paras = [];
for (let i = 1; i <= 30; i++) paras.push({ id: 'sp-' + i, type: 'paragraph', children: [{ text: '' }] });
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: ts, memos: [
    { id: 'seed-memo', title: '种子占位探针', pinned: false, createdAt: ts, updatedAt: ts, doc: paras },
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
  await page.setInputFiles('#file-import', { name: 'seed_placeholder.zip', mimeType: 'application/zip', buffer: fixtureZip });
  await page.waitForSelector('.backup-modal', { timeout: 8000 });
  // P-05 双钮改判（2026-12-06 分诊）：primary=合并导入，夹具整库替换须点 secondary
  await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
  await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
  // 落定等待：导入主写完成后双写镜像仍可能在飞，
  // 立即整页重载会赶上冷启对账把导入收敛回旧态
  // （实测竞态：慢跑不现、快跑必现）。回列表等夹
  // 具篇可见 + 镜像宽限后再进语言轮。
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForFunction(() => [...document.querySelectorAll('.swipe-wrapper')].some((e) => e.textContent.includes('种子占位探针')), null, { timeout: 15000 });
  await page.waitForTimeout(3000);
}

// 落盘回读（IDB 组装读，与 probe_slash_anchor readDoc 同
// 通道）：回夹具篇全块（type + children 原形）。
const readBlocks = (page) => page.evaluate(async () => {
  const db = await new Promise((res, rej) => { const r = indexedDB.open('moment-web'); r.onsuccess = () => res(r.result); r.onerror = () => rej(r.error); });
  const raw = await (async () => {
    const getKv = (k) => new Promise((res) => { const rq = db.transaction('kv', 'readonly').objectStore('kv').get(k); rq.onsuccess = () => res(rq.result); rq.onerror = () => res(undefined); });
    const legacy = await getKv('memos_json');
    if (legacy !== undefined) return legacy;
    const meta = await getKv('backup_meta');
    if (!meta) return undefined;
    const order = JSON.parse((await getKv('memos_order')) || '[]');
    const [vals, ks] = await Promise.all([
      new Promise((res) => { const rq = db.transaction('memos', 'readonly').objectStore('memos').getAll(); rq.onsuccess = () => res(rq.result || []); rq.onerror = () => res([]); }),
      new Promise((res) => { const rq = db.transaction('memos', 'readonly').objectStore('memos').getAllKeys(); rq.onsuccess = () => res(rq.result || []); rq.onerror = () => res([]); }),
    ]);
    const byId = new Map(ks.map((k, i) => [String(k), vals[i]]));
    const root = JSON.parse(meta);
    root.memos = order.map((id) => byId.get(String(id))).filter((v) => v !== undefined).map((v) => JSON.parse(v));
    return JSON.stringify(root);
  })();
  if (!raw) return null;
  const data = JSON.parse(raw);
  const memos = Array.isArray(data) ? data : data.memos;
  const m = (memos || []).find((x) => x.title === '种子占位探针');
  return m ? m.doc : null;
});
const textOf = (b) => (b.children || []).map((c) => c.text || '').join('');
async function waitBlock(page, bid, pred, timeoutMs = 8000) {
  const t0 = Date.now();
  let blocks = null;
  while (Date.now() - t0 < timeoutMs) {
    blocks = await readBlocks(page);
    const b = blocks && blocks.find((x) => x.id === bid);
    if (b && pred(b)) return b;
    await page.waitForTimeout(400);
  }
  return blocks && blocks.find((x) => x.id === bid);
}

// 斜杠真跑：点空段 → 键入 / → 点目标行（与手指同路）。
async function slashDo(page, bid, act) {
  // 多轮编辑后编辑器滚动位会恢复到中段，目标块可能
  // 在视口外：先滚入视口中央再取点击坐标。
  const pt = await page.evaluate(async (b) => {
    const el = document.querySelector('[data-bid="' + b + '"]');
    if (!el) return null;
    el.scrollIntoView({ block: 'center' });
    await new Promise((r) => setTimeout(r, 250));
    const r = el.getBoundingClientRect();
    return { x: r.x + 24, y: r.y + r.height / 2 };
  }, bid);
  if (!pt) return false;
  await page.keyboard.press('Escape');
  await page.waitForTimeout(150);
  await page.mouse.click(pt.x, pt.y);
  await page.waitForTimeout(250);
  // 落点守卫：选区须落在目标块内才键入（前一步的表
  // 单/面板态未清时点击可能不落焦）。
  const inBlock = await page.evaluate((b) => {
    const s = window.getSelection();
    if (!s.rangeCount) return false;
    const n = s.getRangeAt(0).startContainer;
    const el = n.nodeType === 1 ? n.closest('[data-bid]') : n.parentElement.closest('[data-bid]');
    return !!el && el.getAttribute('data-bid') === b;
  }, bid);
  if (!inBlock) {
    await page.mouse.click(pt.x, pt.y);
    await page.waitForTimeout(250);
  }
  await page.keyboard.type('/');
  await page.waitForSelector('.slash-panel .slash-row', { timeout: 8000 });
  await page.click('.slash-row[data-act="' + act + '"]');
  return true;
}

const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 160)));
await importFixture(page);

const codes = ['zh-CN', 'zh-TW', 'en-US', 'ja-JP', 'ko-KR'];
let cursor = 0; // 夹具段消耗游标（sp-1 起逐段取用）
for (const code of codes) {
  const P = pack(code);
  const inlineSeed = P['editor.inline_seed'];
  const linkSeed = P['editor.link_seed'];
  // 语言落定：偏好键 + 非默认语言等包缓存落盘（启动即
  // 应用的凭据），再从列表点开夹具篇（桥挂载时注入）。
  await page.goto(base, { waitUntil: 'load' });
  await page.evaluate((c) => localStorage.setItem('moment_lang', c), code);
  await page.reload({ waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 20000 });
  if (code !== 'zh-CN') {
    await page.waitForFunction((c) => !!localStorage.getItem('moment_pack_' + c), code, { timeout: 15000 });
  }
  // 开篇：按标题叶节点坐标真点。夹具篇经首轮编辑后
  // 首页卡形态会变（纯文本段时 .list-item 文本卡、含
  // 图文卡后转 .img-card 图文卡，标题类亦不同），故
  // 经行容器 .swipe-wrapper 定位、取标题叶节点坐标，
  // 对两种卡形都成立。冷启首帧先出演示态、落盘库随
  // 后换入，须轮询等夹具行进 DOM 再取坐标。
  const itemBox = await page.waitForFunction(() => {
    const rows = [...document.querySelectorAll('.swipe-wrapper')];
    const row = rows.find((x) => x.textContent.includes('种子占位探针'));
    if (!row) return null;
    const leaf = [...row.querySelectorAll('*')].find((e) => e.children.length === 0 && e.textContent === '种子占位探针');
    const target = leaf || row;
    const r = target.getBoundingClientRect();
    return { x: r.x + Math.min(60, r.width / 2), y: r.y + r.height / 2 };
  }, null, { timeout: 15000 }).then((h) => h.jsonValue()).catch(() => null);
  if (!itemBox) { ok(code + ' 列表中定位夹具篇', false); break; }
  await page.mouse.click(itemBox.x, itemBox.y);
  await page.waitForSelector('.editor-body [data-bid]', { timeout: 15000 });
  // 桥在编辑器挂载时 eval 注入（异步），轮询等注入落位。
  await page.waitForFunction(() => window.__mnSeedInline !== undefined, null, { timeout: 10000 }).catch(() => {});
  const inj = await page.evaluate(() => ({ i: window.__mnSeedInline, l: window.__mnSeedLink }));
  ok(code + ' 桥注入 inline/link == 包解析值', inj.i === inlineSeed && inj.l === linkSeed, JSON.stringify(inj));

  const bids = [];
  for (let k = 0; k < 5; k++) bids.push('sp-' + (++cursor));

  // bold 无选区 → 字面 **种子**（Web MD 字面形态）
  await slashDo(page, bids[0], 'bold');
  { const want = '**' + inlineSeed + '**';
    const b = await waitBlock(page, bids[0], (x) => textOf(x) === want);
    ok(code + ' editor.inline_seed（bold 写点）', !!b && textOf(b) === want, JSON.stringify(b)); }

  // highlight 无选区 → 字面 ==种子==
  await slashDo(page, bids[1], 'highlight');
  { const want = '==' + inlineSeed + '==';
    const b = await waitBlock(page, bids[1], (x) => textOf(x) === want);
    ok(code + ' editor.inline_seed（highlight 写点）', !!b && textOf(b) === want, JSON.stringify(b)); }

  // link 无选区 → 表单填 URL 提交 → 字面 [种子](url)
  await slashDo(page, bids[2], 'link');
  await page.waitForSelector('.slash-link-form', { timeout: 8000 });
  await page.click('.slash-link-input');
  await page.keyboard.press('Control+a');
  await page.keyboard.type('https://example.com');
  await page.keyboard.press('Enter');
  { const want = '[' + linkSeed + '](https://example.com)';
    // 落盘文本尾随一行换行是编辑行序列化形态（插入点后
    // 的行尾 <br>），非种子写入值的一部分，比较时剥除。
    const strip = (s) => s.replace(/\n+$/, '');
    const b = await waitBlock(page, bids[2], (x) => strip(textOf(x)) === want);
    ok(code + ' editor.link_seed（link 写点）', !!b && strip(textOf(b)) === want, JSON.stringify(b)); }

  // imgTextCard → 块型 + media.imgtext_seed
  await slashDo(page, bids[3], 'imgTextCard');
  { const b = await waitBlock(page, bids[3], (x) => x.type === 'imgTextCard' && textOf(x) === P['media.imgtext_seed']);
    ok(code + ' media.imgtext_seed（Web 写点）', !!b && b.type === 'imgTextCard' && textOf(b) === P['media.imgtext_seed'], JSON.stringify(b)); }

  // imageTextRow → 块型 + media.imgtext_row_seed
  await slashDo(page, bids[4], 'imageTextRow');
  { const b = await waitBlock(page, bids[4], (x) => x.type === 'imageTextRow' && textOf(x) === P['media.imgtext_row_seed']);
    ok(code + ' media.imgtext_row_seed（Web 写点）', !!b && b.type === 'imageTextRow' && textOf(b) === P['media.imgtext_row_seed'], JSON.stringify(b)); }

  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 20000 });
}

await ctx.close();
await browser.close();
L(fails === 0 ? 'ALL PASS' : ('FAILURES: ' + fails));
process.exit(fails === 0 ? 0 : 1);
