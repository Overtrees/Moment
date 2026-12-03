// 探针：导入 → 回首页收敛等价（fix_web_import_render_20261203 立项）。
// 背景：维度审计 §七曾记「导入后回首页只渲染首组 2 卡、≥120s
// 不落定」为呈现收敛缺陷；本线三档（13/100/1000）忠实复现证伪
// ——真因为量测口径（折叠组 DOM 卡数 ≠ 篇数 + 选择器误读，见
// 报告）。本探针把正确的收敛判据固化为机制断言：
//   导入路径回首页的 DOM 落定态（组头/文本卡/图卡/封面 img 数）
//   必须与同一库 reload 后的落定态逐值相等，且在限时内达成；
//   Diag 须有 IMPORT ok memos=N 与随后的 PERF recompute memos=N
//   （收敛链事件面在位）。reload 侧以等值驱动等待（启动期中
//   间稳定态≠终局，任意稳定判据会误锁，见 settleEqual 注）。
// 注意：首页分组渲染对 >2 的子组折叠为首卡 + 展开钮（原版
// 口径），DOM 卡数结构性小于篇数——严禁用篇数作期望卡数。
// 负对照：--tamper 少点一次返回（停在设置页），落定断言必须
// 恰红（证明断言非空转）。
// 用法：node probe_import_home_settle.mjs [base] [--tamper]
import { chromium } from 'playwright-core';

const args = process.argv.slice(2);
const TAMPER = args.includes('--tamper');
const base = args.find((a) => a.startsWith('http')) || 'http://localhost:8096/';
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

const JPEG = Buffer.from('/9j/4AAQSkZJRgABAQEASABIAAD/2wBDAP//////////////////////////////////////////////////////////////////////////////////////2wBDAf//////////////////////////////////////////////////////////////////////////////////////wAARCAABAAEDASIAAhEBAxEB/8QAFAABAAAAAAAAAAAAAAAAAAAACf/EABQQAQAAAAAAAAAAAAAAAAAAAAD/xAAUAQEAAAAAAAAAAAAAAAAAAAAA/8QAFBEBAAAAAAAAAAAAAAAAAAAAAP/aAAwDAQACEQMRAD8AvwH/2Q==', 'base64');
const dayMs = 86400000;
const iso = (daysAgo) => new Date(Date.now() - daysAgo * dayMs).toISOString();
function fixtureZip(n) {
  const memos = [];
  for (let i = 0; i < n; i++) {
    const daysAgo = Math.floor((i / n) * 400) + (i % 3);
    const isImg = i % 20 < 9; // ~45% 图篇（与跑数夹具同式）
    const doc = isImg
      ? [{ id: 'b' + i, type: 'image', attrs: { fileId: 'fximg1' }, children: [{ text: '' }] }]
      : [{ id: 'b' + i, type: 'paragraph', children: [{ text: (i % 10 === 0 ? '松针泉 ' : '') + '收敛篇' + i + ' 正文' }] }];
    memos.push({ id: 'fxs-' + String(i).padStart(3, '0'), title: '收敛篇' + i, pinned: i < Math.max(1, Math.round(n * 0.04)), createdAt: iso(daysAgo), updatedAt: iso(daysAgo), doc });
  }
  return zipStore([
    { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: iso(0), memos, avatars: {} }) },
    { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: { fximg1: { name: 'fx.jpg', type: 'image/jpeg' } } }) },
    { name: 'attachments/fximg1', data: JPEG },
  ]);
}

const snap = (page) => page.evaluate(() => ({
  items: document.querySelectorAll('.list-item').length,
  imgCards: document.querySelectorAll('.img-card').length,
  headers: document.querySelectorAll('.section-header').length,
  coverImg: document.querySelectorAll('img.img-cover').length,
  coverDiv: document.querySelectorAll('div.img-cover').length,
}));
const sameSnap = (a, b) => JSON.stringify(a) === JSON.stringify(b);
async function settleSnap(page, timeoutMs = 20000) {
  const t0 = Date.now();
  let prev = null;
  while (Date.now() - t0 < timeoutMs) {
    const cur = await snap(page);
    if (prev && sameSnap(cur, prev)) return { snap: cur, ms: Date.now() - t0 };
    prev = cur;
    await page.waitForTimeout(1000);
  }
  return { snap: prev, ms: timeoutMs };
}
// reload 侧落定判据不能用「任意稳定态」：启动期存在中间稳定
// 态（种子库先行呈现、真库随后载入），稳定≠终局。reload 的终
// 局有确定目标——与导入路径落定态逐值相等——故以等值驱动等
// 待，到点仍不等才判红，并附全程轨迹供归因（2026-12-03 线上
// 实测中间态稳定 ≥1s 致旧判据误锁后补此口径）。
async function settleEqual(page, target, timeoutMs = 30000) {
  const t0 = Date.now();
  const traj = [];
  let last = null;
  while (Date.now() - t0 < timeoutMs) {
    const cur = await snap(page);
    if (!last || !sameSnap(cur, last)) traj.push(`${((Date.now() - t0) / 1000).toFixed(1)}s=${JSON.stringify(cur)}`);
    last = cur;
    if (sameSnap(cur, target)) return { snap: cur, ms: Date.now() - t0, traj };
    await page.waitForTimeout(400);
  }
  return { snap: last, ms: timeoutMs, traj };
}
const diagLines = (page) => page.evaluate(() => {
  try { return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]'); } catch (e) { return []; }
});

async function tier(n) {
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
  await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
  const page = await ctx.newPage();
  page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 160)));
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 30000 });
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 8000 });
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
  await page.setInputFiles('#file-import', { name: 'settle_fixture.zip', mimeType: 'application/zip', buffer: fixtureZip(n) });
  await page.waitForSelector('.backup-modal', { timeout: 10000 });
  await page.click('.backup-modal .backup-btn.primary');
  await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 30000 });
  // Diag 落 localStorage 有节流：轮询等行出现（上限 10s）。
  let lines = [];
  let impIdx = -1;
  for (let i = 0; i < 20 && impIdx < 0; i++) {
    lines = await diagLines(page);
    impIdx = lines.findIndex((s) => s.includes(`IMPORT ok memos=${n} `) || s.includes(`IMPORT ok memos=${n}`));
    if (impIdx < 0) await page.waitForTimeout(500);
  }
  ok(`[${n}] Diag IMPORT ok memos=${n}`, impIdx >= 0);
  const recomp = impIdx >= 0 && lines.slice(impIdx).some((s) => s.includes(`PERF list groups recompute memos=${n}`));
  ok(`[${n}] Diag 导入后 groups recompute memos=${n}`, recomp);
  // 回首页（backup -> settings -> list）；tamper 少点一次。
  await page.click('.editor-fab.left');
  await page.waitForTimeout(1200);
  if (!TAMPER) await page.click('.editor-fab.left');
  const t0 = Date.now();
  const home = await settleSnap(page, 20000);
  ok(`[${n}] 导入路径回首页限时落定`, home.ms < 20000 && home.snap.headers > 0, `ms=${home.ms} snap=${JSON.stringify(home.snap)}`);
  await page.reload({ waitUntil: 'load' });
  await page.waitForSelector('.list-item, .img-card', { timeout: 30000 });
  const re = await settleEqual(page, home.snap, 30000);
  ok(`[${n}] 导入路径落定态 == reload 落定态`, sameSnap(home.snap, re.snap), `import=${JSON.stringify(home.snap)} reload=${JSON.stringify(re.snap)} settleMs=${Date.now() - t0} traj=${re.traj.join(' | ')}`);
  await ctx.close();
}

await tier(13);
await tier(100);
await browser.close();
if (TAMPER) {
  // 负对照语义：tamper 跑必须红——若反而全绿说明断言空转，
  // 以退出码 2 标记负对照失效。
  if (fails === 0) { L('NEGATIVE CONTROL BROKEN: tamper run passed'); process.exit(2); }
  L(`NEGATIVE CONTROL OK: tamper run red as expected (fails=${fails})`);
  process.exit(0);
}
L(fails === 0 ? 'ALL PASS' : `FAILED ${fails}`);
process.exit(fails === 0 ? 0 : 1);
