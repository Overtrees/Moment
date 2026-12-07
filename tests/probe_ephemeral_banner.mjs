// 专用探针：常驻横幅近实底 + 无黄边无黑影 + 编辑页底部避让
// （fix_ephemeral_banner，2026-12-07）。
// 病史：无痕/临时会话横幅（.storage-readonly-banner 四支
// 共用一 class）底色 --glass-overlay-bg 玻璃段 0.84 太透
// 且无阴影，正文透出叠字；编辑页 .editor-pad 底部内距
// 仅 safe+32，双横幅（无痕 ≈65 + 更新条抬升 lift ≈58）
// 压住末段滚不出（用户真机实报）。
// 修复：① panels.css 横幅作用域覆写底色近实（浅 0.97 /
// 深 0.98，reduced-transparency 0.98/0.99 与 base.css
// 逐值同），边框 --glass-overlay-border、box-shadow
// none（2026-12-07 真机改判去黄边与阴影黑块）；② main.rs 横幅在场量测观察器写 body.mn-banner-
// present + --mn-banner-h（实测高），editor.css 在场时
// .editor-pad 底部内距 += 横幅高 + lift + 16（lift 消费
// 槽位协调器 --mn-bottom-slot-lift 同源，协调器不动、
// 层级 3900<5000<6000<9999 不动）；③ Diag BANNER 决策
// 行（event→present/bannerH/lift/avoid→verdict+why）。
// 本探针锁：
//  ① 横幅在场：computed 背景 alpha ≥0.95（浅/深两档）、
//     box-shadow none、边框非警告黄、z-index 3900；
//  ② 避让量：pad 底部内距 == 基线 + 横幅高 + lift + 16；
//     编辑页滚到底末块 rect 底边在横幅顶之上；
//  ③ 更新条同场：lift 生效、横幅与更新条 rect 零重叠、
//     避让量随 lift 同步增大、末块仍滚得出；
//  ④ 负对照：横幅撤场后类/变量同撤、pad 内距回落基线
//     逐值；
//  ⑥ 绘制序（fix_banner_editor_stack，2026-12-07）：
//     横幅挂 App 根层编辑器槽位之后，编辑页 elementFromPoint
//     中心命中横幅本体、祖先链无 .page-current——旧挂点在
//     .page-current（z1 层叠上下文）内被同 z1 且 DOM 在后的
//     .editor-stage 整层压住，z3900 被困父上下文，唯独编辑
//     页正文盖横幅呈透明叠字；合成挂载按生产挂点（根层、
//     槽位后），生产挂点本体由 verify §87 结构锁守。
//  ⑤ 失败路径自检：人为摘除在场标记（模拟观察器失效）
//     → pad 回落基线（断点可检出），观察器自愈重写并记
//     event=marker-repair Diag 行；Diag 分级口径：只记
//     L1 决策（在场翻转/避让量/repair），无 init 健康行、
//     无 lift 流水。
// 无痕模拟口径：与 probe_bottom_slot_stack 同——生产同构
// 合成挂载（同 class/文案），协调器与量测观察器的输入
// 就是 DOM 在场与高度，与生产渲染无别；真实 ephemeral
// 存储路径由 probe_storage_mode / sqlite_bench 守。
// 用法：node probe_ephemeral_banner.mjs [base]（默认 8097）
import { chromium } from 'playwright-core';
const base = process.argv[2] || 'http://localhost:8097/';
const exe = process.env.CHROME_EXE || process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const L = (...a) => console.log(...a);
let fails = 0;
const ok = (name, cond, extra = '') => { L(cond ? '✓' : '✗ FAIL', name, extra); if (!cond) fails++; };
const INSET = 34;

// 长备忘 fixture（导入路径与 probe_gap_below 同构）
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
const paras = Array.from({ length: 30 }, (_, i) => ({
  id: `bn-p${i}`, type: 'paragraph',
  children: [{ text: i === 29 ? '末段标记：这一段必须能完整滚出横幅区。' : `第 ${i + 1} 段正文，填充编辑页高度以便滚动到底量测末块位置。` }],
}));
const zip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: [{ id: 'bannerx', title: '横幅避让', pinned: false, createdAt: TS, updatedAt: TS, doc: paras }], avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

const ctx = await browser.newContext({
  viewport: { width: 393, height: 852 }, deviceScaleFactor: 2,
  hasTouch: true, isMobile: true, colorScheme: 'light',
  userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1',
});
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
page.on('pageerror', (e) => L('PAGE_ERROR', String(e).slice(0, 160)));
const cdp = await ctx.newCDPSession(page);
await cdp.send('Emulation.setSafeAreaInsetsOverride', { insets: { top: 59, left: 0, bottom: INSET, right: 0 } });
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 30000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', { name: 'bn.zip', mimeType: 'application/zip', buffer: zip });
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.secondary');
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 15000 });
// 导入 toast 退场后再进编辑页，基线不受 lift 干扰
await page.waitForFunction(() => !document.querySelector('.backup-toast'), null, { timeout: 15000 }).catch(() => {});
await page.goto(base + '?open=bannerx', { waitUntil: 'load' });
await page.waitForSelector('.editor-pad', { timeout: 15000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 10000 });
await page.waitForTimeout(600);

const state = () => page.evaluate(() => {
  const pad = document.querySelector('.editor-pad');
  const banner = document.querySelector('.storage-readonly-banner');
  const swupd = document.querySelector('#mn-swupd');
  const bids = document.querySelectorAll('.editor-body [data-bid]');
  const last = bids[bids.length - 1];
  const rect = (el) => el ? { top: el.getBoundingClientRect().top, bottom: el.getBoundingClientRect().bottom, h: el.offsetHeight } : null;
  const bcs = banner ? getComputedStyle(banner) : null;
  return {
    padBottom: pad ? parseFloat(getComputedStyle(pad).paddingBottom) : null,
    bodyClass: document.body.classList.contains('mn-banner-present'),
    bannerHVar: document.documentElement.style.getPropertyValue('--mn-banner-h'),
    lift: document.documentElement.style.getPropertyValue('--mn-bottom-slot-lift'),
    banner: rect(banner),
    bannerBg: bcs ? bcs.backgroundColor : null,
    bannerShadow: bcs ? bcs.boxShadow : null,
    bannerBorder: bcs ? bcs.borderTopColor : null,
    bannerZ: bcs ? bcs.zIndex : null,
    swupd: rect(swupd),
    last: rect(last),
    hitBanner: (() => { if (!banner) return null; const r = banner.getBoundingClientRect();
      const hit = document.elementFromPoint(r.left + r.width / 2, r.top + r.height / 2);
      return !!hit && (hit === banner || banner.contains(hit)); })(),
    bannerInPageCurrent: banner ? !!banner.closest('.page-current') : null,
    bannerBackdrop: bcs ? bcs.backdropFilter : null,
    scrollY: window.scrollY,
    maxScroll: document.documentElement.scrollHeight - innerHeight,
  };
});
const alphaOf = (rgba) => {
  const m = /rgba?\(([^)]*)\)/.exec(rgba || '');
  if (!m) return null;
  const parts = m[1].split(',').map((s) => parseFloat(s));
  return parts.length === 4 ? parts[3] : 1;
};
const diagBanner = () => page.evaluate(() => {
  try {
    return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]')
      .filter((l) => l.includes('] BANNER '));
  } catch { return []; }
});
const scrollBottom = async () => {
  await page.evaluate(() => window.scrollTo(0, document.documentElement.scrollHeight));
  await page.waitForTimeout(350);
};

// ── 基线：横幅不在场 ──────────────────────────────
let st = await state();
const basePad = st.padBottom;
L('基线 padBottom', basePad, 'maxScroll', st.maxScroll);
ok('基线：无在场类/变量', !st.bodyClass && st.bannerHVar === '', `class=${st.bodyClass} var="${st.bannerHVar}"`);
ok('基线：pad 底部 == inset+32', Math.abs(basePad - (INSET + 32)) <= 0.6, `pad=${basePad}`);
ok('基线：编辑页可滚动（量法前提）', st.maxScroll > 400, `maxScroll=${st.maxScroll}`);

// ── ①② 横幅注入（生产同构）──────────────────────
await page.evaluate(() => {
  const d = document.createElement('div');
  d.className = 'storage-readonly-banner';
  d.setAttribute('role', 'alert');
  const s = document.createElement('span');
  s.textContent = '无痕/临时会话：本地数据库在此模式下不可用，本次内容只保存在此窗口，关闭后即清除。';
  d.appendChild(s);
  // 生产挂点同构：App 根层、编辑器槽位之后（非 .page-current 内）
  const stage = document.querySelector('.editor-stage');
  if (stage && stage.parentNode) stage.parentNode.insertBefore(d, stage.nextSibling);
  else document.body.appendChild(d);
});
await page.waitForFunction(() => document.body.classList.contains('mn-banner-present'), null, { timeout: 5000 });
await page.waitForTimeout(300);
st = await state();
L('横幅在场', JSON.stringify(st.banner), 'bg', st.bannerBg, 'shadow', st.bannerShadow, 'pad', st.padBottom);
ok('① 浅色背景 alpha ≥0.95（近实底）', alphaOf(st.bannerBg) >= 0.95, `bg=${st.bannerBg} alpha=${alphaOf(st.bannerBg)}`);
ok('① box-shadow none（无黑块）', st.bannerShadow === 'none', st.bannerShadow);
ok('① 边框非警告黄', st.bannerBorder !== 'rgb(255, 149, 0)', st.bannerBorder);
ok('① z-index 3900 不变', st.bannerZ === '3900', `z=${st.bannerZ}`);
ok('⑥ 编辑页绘制序：中心命中横幅本体（不被编辑器层压）', st.hitBanner === true, `hitBanner=${st.hitBanner}`);
ok('⑥ 横幅不在 .page-current 层叠上下文内', st.bannerInPageCurrent === false, `inPageCurrent=${st.bannerInPageCurrent}`);
ok('② --mn-banner-h == 横幅实测高', st.bannerHVar === `${st.banner.h}px`, `var=${st.bannerHVar} h=${st.banner.h}`);
ok('② pad 底部 == 基线+横幅高+16（lift=0）',
  Math.abs(st.padBottom - (basePad + st.banner.h + 16)) <= 0.6,
  `pad=${st.padBottom} want=${basePad + st.banner.h + 16}`);
await scrollBottom();
st = await state();
ok('② 滚到底末块底边在横幅顶之上', st.last && st.banner && st.last.bottom <= st.banner.top - 8,
  `lastBottom=${st.last && st.last.bottom.toFixed(1)} bannerTop=${st.banner && st.banner.top.toFixed(1)} clearance=${st.last && st.banner ? (st.banner.top - st.last.bottom).toFixed(1) : '?'}`);

// 深色档 alpha
await page.emulateMedia({ colorScheme: 'dark' });
await page.waitForTimeout(300);
st = await state();
ok('① 深色背景 alpha ≥0.95', alphaOf(st.bannerBg) >= 0.95, `bg=${st.bannerBg} alpha=${alphaOf(st.bannerBg)}`);
ok('① 深色 box-shadow none（无黑块）', st.bannerShadow === 'none', st.bannerShadow);
ok('① 深色边框非警告黄', st.bannerBorder !== 'rgb(255, 149, 0)', st.bannerBorder);
await page.emulateMedia({ colorScheme: 'light' });
await page.waitForTimeout(300);

// ── ③ 更新条同场（双横幅）────────────────────────
await page.evaluate(() => {
  const bar = document.createElement('div');
  bar.id = 'mn-swupd';
  bar.setAttribute('role', 'status');
  bar.innerHTML = '<span class="mn-swupd-text">新版本可用</span><button class="mn-swupd-btn">点击更新</button><button class="mn-swupd-close">×</button>';
  document.body.appendChild(bar);
});
await page.waitForTimeout(400);
await page.evaluate(() => {
  const el = document.querySelector('#mn-swupd');
  if (el) for (const a of el.getAnimations()) a.finish();
});
await page.waitForTimeout(200);
st = await state();
const liftPx = parseFloat(st.lift) || 0;
L('双横幅 lift', st.lift, 'banner', JSON.stringify(st.banner), 'swupd', JSON.stringify(st.swupd), 'pad', st.padBottom);
ok('③ lift == 更新条高+8（协调器同源）', st.swupd && liftPx === st.swupd.h + 8, `lift=${st.lift} swupdH=${st.swupd && st.swupd.h}`);
ok('③ 横幅与更新条 rect 零重叠', st.banner && st.swupd && st.banner.bottom <= st.swupd.top - 7,
  `bannerBottom=${st.banner && st.banner.bottom.toFixed(1)} swupdTop=${st.swupd && st.swupd.top.toFixed(1)}`);
ok('③ pad 底部 == 基线+横幅高+lift+16',
  Math.abs(st.padBottom - (basePad + st.banner.h + liftPx + 16)) <= 0.6,
  `pad=${st.padBottom} want=${basePad + st.banner.h + liftPx + 16}`);
await scrollBottom();
st = await state();
ok('③ 双横幅滚到底末块仍在横幅顶之上', st.last && st.banner && st.last.bottom <= st.banner.top - 8,
  `lastBottom=${st.last && st.last.bottom.toFixed(1)} bannerTop=${st.banner && st.banner.top.toFixed(1)} clearance=${st.last && st.banner ? (st.banner.top - st.last.bottom).toFixed(1) : '?'}`);
await page.screenshot({ path: '/tmp/banner_editor_dual.png' });

// ── ⑤ 失败路径自检：摘标记 → 断点可检 → 自愈 ────
await page.evaluate(() => {
  document.body.classList.remove('mn-banner-present');
  document.documentElement.style.removeProperty('--mn-banner-h');
});
await page.waitForTimeout(500);
st = await state();
ok('⑤ 标记摘除后观察器自愈（类+变量恢复）',
  st.bodyClass && st.bannerHVar === `${st.banner.h}px`,
  `class=${st.bodyClass} var=${st.bannerHVar}`);
ok('⑤ 自愈后 pad 避让恢复',
  Math.abs(st.padBottom - (basePad + st.banner.h + liftPx + 16)) <= 0.6,
  `pad=${st.padBottom}`);

// ── ④ 负对照：全部撤场回落基线 ───────────────────
await page.evaluate(() => {
  document.querySelector('.storage-readonly-banner')?.remove();
  document.querySelector('#mn-swupd')?.remove();
});
await page.waitForFunction(() => !document.body.classList.contains('mn-banner-present'), null, { timeout: 5000 });
await page.waitForTimeout(300);
st = await state();
ok('④ 撤场后类/变量/lift 同撤', !st.bodyClass && st.bannerHVar === '' && st.lift === '',
  `class=${st.bodyClass} var="${st.bannerHVar}" lift="${st.lift}"`);
ok('④ pad 底部回落基线逐值', Math.abs(st.padBottom - basePad) <= 0.6, `pad=${st.padBottom} base=${basePad}`);

// ── Diag BANNER 决策行序列 ────────────────────────
// Diag 落盘可能节流，等撤场行入册再读全序列。
await page.waitForFunction(() => {
  try {
    return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]')
      .some((l) => l.includes('] BANNER ') && l.includes('present=false'));
  } catch { return false; }
}, null, { timeout: 5000 }).catch(() => {});
const lines = await diagBanner();
for (const l of lines) L('DIAG', l);
const has = (re) => lines.some((l) => re.test(l));
ok('Diag 无 init 健康行（分级：流水不记）', !has(/event=init/), `${lines.length} lines`);
ok('Diag 横幅在场决策行（avoid=横幅高+16）', has(/present=true .*lift=0 avoid=\d+ verdict=editor-pad-bottom\+=bannerH\+lift\+16/));
ok('Diag 无 slot-lift 流水（lift 由 CSS 直消费）', !has(/event=slot-lift/));
ok('Diag repair 行（失败路径自愈留痕）', has(/event=marker-repair present=true/));
ok('Diag 撤场行（回落 base）', has(/present=false .*verdict=editor-pad-bottom=base/));

await ctx.close();
await browser.close();
L(fails === 0 ? 'ALL PASS' : `${fails} FAILURES`);
process.exit(fails === 0 ? 0 : 1);
