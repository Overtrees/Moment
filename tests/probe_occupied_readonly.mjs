// B-5 续项专项探针（tree Chromium 口径，impl_b5_readonly_
// open）：占用态只读打开全链实证——
//   R1 进入：同 context 双页，页1 导入微型包（3 篇 3 附
//      件）持锁；页2 占用页长等待阈值（120s）前「只读打
//      开」钮缺席、阈值后与导出钮同拍在场；点只读打开 →
//      占用层卸载、只读横幅在场（专属文案「只读模式：…
//      修改不会保存」）、列表呈现镜像 3 篇、Diag
//      enter_readonly source=occupied memos=3。
//   R2 零写负对照：只读态内两路写尝试——① 编辑器改字
//      保存（save_backup_delta 面）须被门面拒（Diag
//      write_blocked source=occupied-open）；② 备份页再
//      导入（save_all 面）须无 IMPORT ok 落地。两路后
//      IDB 镜像指纹（meta + 篇序内容指纹 + 附件数）与进
//      入前逐值相等——库字节零变化以对账证、不以 UI 观
//      感证。
//   R3 接管恢复：关闭页1（持有方释放）→ 看守探得接管
//      （Diag readonly takeover available）→ 横幅重开钮
//      出现 → 点之整页重载 → 只读横幅与占用层皆缺席、
//      编辑保存 save_sync 成功行落地（可写恢复实证）。
//   全程页2 无 wasm trap（pageerror 含 unreachable 即
//   红）。
// 用法：node probe_occupied_readonly.mjs <base>
//   阈值等待使总时长约 3.5–4.5 分钟（与 B-5 镜像探针同
//   量级）；夹具 gen_b8_big_backup.py 同目录。
import { chromium } from 'playwright-core';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { execSync } from 'node:child_process';

const base = process.argv[2] || 'http://localhost:8096/';
const exe = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const L = (...a) => console.log(...a);
let fails = 0;
const ok = (name, cond, extra = '') => { L(cond ? '✓' : '✗ FAIL', name, extra); if (!cond) fails++; };
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

const diagLines = (page) => page.evaluate(() => {
  try {
    const raw = localStorage.getItem('moment_diag_v1') || '[]';
    const v = JSON.parse(raw);
    return Array.isArray(v) ? v.map(String) : String(v).split('\n');
  } catch { return []; }
});
async function waitDiag(page, re, timeout = 60000) {
  const t0 = Date.now();
  while (Date.now() - t0 < timeout) {
    if ((await diagLines(page)).some((l) => re.test(l))) return true;
    await sleep(600);
  }
  return false;
}
// IDB 镜像组装读（与 idb::load_mirror_state 同口径；另带
// meta 原文供指纹——meta 含信封/收口标记，写路径若偷改
// 信封亦在指纹面内）。
const mirrorRead = (page) => page.evaluate(() => new Promise((resolve) => {
  const req = indexedDB.open('moment-web', 2);
  req.onerror = () => resolve(null);
  req.onsuccess = () => {
    const db = req.result;
    try {
      const tx = db.transaction(['kv', 'memos', 'attachments'], 'readonly');
      const kv = tx.objectStore('kv');
      const memosStore = tx.objectStore('memos');
      const attStore = tx.objectStore('attachments');
      const out = { meta: null, order: [], byId: {}, attCount: 0 };
      kv.get('backup_meta').onsuccess = (e) => { out.meta = e.target.result || null; };
      kv.get('memos_order').onsuccess = (e) => {
        try { out.order = JSON.parse(e.target.result || '[]'); } catch { out.order = []; }
      };
      memosStore.getAllKeys().onsuccess = (e) => { out.keys = e.target.result; };
      memosStore.getAll().onsuccess = (e) => { out.vals = e.target.result; };
      attStore.count().onsuccess = (e) => { out.attCount = e.target.result; };
      tx.oncomplete = () => {
        (out.keys || []).forEach((k, i) => { out.byId[String(k)] = out.vals[i]; });
        const memos = [];
        const seen = new Set();
        for (const id of out.order) {
          if (out.byId[id] !== undefined) { memos.push(JSON.parse(out.byId[id])); seen.add(id); }
        }
        Object.keys(out.byId).filter((k) => !seen.has(k)).sort()
          .forEach((k) => memos.push(JSON.parse(out.byId[k])));
        db.close();
        resolve({
          meta: out.meta,
          count: memos.length,
          attCount: out.attCount,
          memos: memos.map((m) => ({ id: String(m.id), updatedAt: String(m.updatedAt || ''), title: String(m.title || '') })),
        });
      };
      tx.onerror = () => { db.close(); resolve(null); };
    } catch { resolve(null); }
  };
}));
const fnv1a = (s) => {
  let h = 0xcbf29ce484222325n;
  for (const b of new TextEncoder().encode(s)) {
    h ^= BigInt(b);
    h = (h * 0x100000001b3n) & 0xffffffffffffffffn;
  }
  return h.toString(16).padStart(16, '0');
};
const fullFingerprint = (mirror) => fnv1a(
  `${mirror.meta || ''}\n${mirror.attCount}\n${mirror.memos.map((m) => `${m.id}|${m.updatedAt}|${m.title}`).join('\n')}`,
);

// ---------- 前置：页1 导入 + 持锁 ----------
const tinyZip = path.join(os.tmpdir(), 'b5ro_tiny_backup.zip');
execSync(`python3 "${path.join(path.dirname(new URL(import.meta.url).pathname), 'gen_b8_big_backup.py')}" ${tinyZip} 3 0`);
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, acceptDownloads: true });
const p1 = await ctx.newPage();
await p1.goto(base, { waitUntil: 'load' });
await p1.waitForSelector('.list-item, .empty-state', { timeout: 60000 });
await p1.waitForSelector('#mn-splash', { state: 'detached', timeout: 20000 }).catch(() => {});
await p1.$eval('h1.page-title', (e) => e.click()).catch(() => {});
await p1.waitForSelector('.page-content', { timeout: 15000 }).catch(() => {});
await p1.click('.set-row:has-text("备份与恢复")');
await p1.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
await p1.setInputFiles('#file-import', tinyZip);
await p1.waitForSelector('.backup-modal', { timeout: 15000 });
await p1.click('.backup-modal .backup-btn.primary');
ok('前置 页1 导入完成', await waitDiag(p1, /IMPORT ok memos=/, 120000));
let mirror1 = null;
for (let i = 0; i < 40; i++) {
  mirror1 = await mirrorRead(p1);
  if (mirror1 && mirror1.count === 3 && mirror1.attCount === 3) break;
  await sleep(1500);
}
ok('前置 页1 镜像已收敛 3/3', !!mirror1 && mirror1.count === 3 && mirror1.attCount === 3,
  mirror1 ? `memos=${mirror1.count} atts=${mirror1.attCount}` : 'null');

// ---------- R1 进入只读 ----------
const p2 = await ctx.newPage();
const pageErrors = [];
p2.on('pageerror', (e) => pageErrors.push(String(e)));
const t0 = Date.now();
await p2.goto(base, { waitUntil: 'load' });
await p2.waitForSelector('.storage-blocked', { timeout: 60000 });
ok('R1 页2 出占用页', true, `after=${Date.now() - t0}ms`);
await p2.waitForSelector('#mn-splash', { state: 'detached', timeout: 20000 }).catch(() => {});
await p2.waitForTimeout(4000);
ok('R1 阈值前只读打开钮缺席', (await p2.$('.storage-readonly-open-btn')) === null);
const fpBefore = fullFingerprint(await mirrorRead(p2));
const btnDeadline = t0 + 185000;
let roBtn = null;
while (Date.now() < btnDeadline) {
  roBtn = await p2.$('.storage-readonly-open-btn');
  if (roBtn) break;
  await sleep(3000);
}
ok('R1 阈值后只读打开钮在场', !!roBtn, `shown_at≈${Date.now() - t0}ms`);
ok('R1 只读打开钮文案', !!roBtn && (await roBtn.innerText()).includes('只读打开'),
  roBtn ? (await roBtn.innerText()).trim() : 'none');
await roBtn.click();
await p2.waitForSelector('.storage-readonly-banner', { timeout: 30000 });
const bannerText = await p2.$eval('.storage-readonly-banner', (e) => e.innerText);
ok('R1 只读横幅为占用专属文案（明示只读）',
  bannerText.includes('只读模式') && bannerText.includes('修改不会保存'), bannerText.trim().slice(0, 60));
ok('R1 占用层已卸载', (await p2.$('.storage-blocked')) === null);
await p2.waitForSelector('.list-item', { timeout: 30000 });
// 篇目量法（2026-12-03 首跑改判）：首页按日期组折叠——
// 3 篇夹具同日（6/1）只呈 1 张卡 + 「展开 3 条」，直数
// .list-item 恒为 1、非呈现缺失。量法 = 展开折叠组后
// 再数卡数（与组内篇数对账）。
const listText0 = await p2.$eval('.page-current', (e) => e.innerText);
if (listText0.includes('展开')) {
  await p2.evaluate(() => {
    const el = [...document.querySelectorAll('.page-current *')]
      .find((n) => n.children.length === 0 && /展开\s*\d+\s*条/.test(n.textContent || ''));
    if (el) el.click();
  });
  await sleep(1200);
}
const itemCount = await p2.$$eval('.list-item', (els) => els.length);
ok('R1 列表呈现镜像篇目（展开日期组后计数）', itemCount >= 3, `items=${itemCount}`);
ok('R1 Diag enter_readonly 行', await waitDiag(p2, /enter_readonly source=occupied memos=3/, 30000),
  (await diagLines(p2)).filter((l) => l.includes('enter_readonly')).pop() || 'none');

// ---------- R2 零写负对照 ----------
// 写尝试①：编辑器改字保存（delta 面）。判据双证：
// write_blocked 是 log_once 去重行（加载期归一写回若先
// 被拒会先行消费该行），故以「本笔必记的 EDIT save err
// 新行（尝试偏移后）」证本笔被拒、以 write_blocked 全
// 程存在证门面记账在位。
const diagOff = (await diagLines(p2)).length;
await p2.locator('.page-current .container .list-item, .page-current .container .img-card').first().click();
await p2.waitForSelector('.editor-body [data-bid]', { timeout: 15000 });
await p2.locator('.editor-body [data-bid]').first().click();
await p2.keyboard.type('X');
let saveErrSeen = false;
{
  const t = Date.now();
  while (Date.now() - t < 45000) {
    const ls = await diagLines(p2);
    if (ls.slice(diagOff).some((l) => l.includes('save err'))) { saveErrSeen = true; break; }
    await sleep(600);
  }
}
ok('R2 编辑保存被门面拒（save err 新行）', saveErrSeen,
  (await diagLines(p2)).slice(diagOff).filter((l) => l.includes('save err')).join(' | ') || 'none');
ok('R2 write_blocked 记账在位（来源 occupied-open）',
  (await diagLines(p2)).some((l) => /write_blocked: readonly=true unavailable=false source=occupied-open/.test(l)),
  (await diagLines(p2)).filter((l) => l.includes('write_blocked')).pop() || 'none');
await p2.click('.editor-fab.left');
await p2.waitForSelector('.editor-body', { state: 'detached', timeout: 15000 }).catch(() => {});
await p2.waitForSelector('.list-item', { timeout: 15000 });
// 写尝试②：备份页再导入（save_all 面）——不得有 IMPORT
// ok 落地（Diag 计数与尝试前同）。
const importOkBefore = (await diagLines(p2)).filter((l) => /IMPORT ok/.test(l)).length;
await p2.$eval('h1.page-title', (e) => e.click()).catch(() => {});
await p2.waitForSelector('.page-content', { timeout: 15000 }).catch(() => {});
await p2.click('.set-row:has-text("备份与恢复")');
await p2.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
await p2.setInputFiles('#file-import', tinyZip);
await p2.waitForSelector('.backup-modal', { timeout: 15000 }).catch(() => {});
const modal = await p2.$('.backup-modal');
if (modal) {
  await p2.click('.backup-modal .backup-btn.primary');
  await p2.waitForTimeout(6000);
}
const importOkAfter = (await diagLines(p2)).filter((l) => /IMPORT ok/.test(l)).length;
ok('R2 导入被拒（无 IMPORT ok 落地）', importOkAfter === importOkBefore,
  `before=${importOkBefore} after=${importOkAfter} modal=${!!modal}`);
// 字节零变化对账：镜像指纹 + 附件数与进入前逐值相等。
const mirrorAfter = await mirrorRead(p2);
const fpAfter = fullFingerprint(mirrorAfter);
ok('R2 库字节零变化（镜像指纹相等）', fpAfter === fpBefore, `before=${fpBefore} after=${fpAfter}`);
ok('R2 附件数零变化', mirrorAfter.attCount === 3, `atts=${mirrorAfter.attCount}`);

// ---------- R3 接管恢复 ----------
await p1.close();
let reloadBtn = null;
const tkDeadline = Date.now() + 90000;
while (Date.now() < tkDeadline) {
  reloadBtn = await p2.$('.storage-readonly-reload-btn');
  if (reloadBtn) break;
  await sleep(2000);
}
ok('R3 看守探得接管（重开钮出现）', !!reloadBtn);
ok('R3 Diag takeover available 行', await waitDiag(p2, /readonly takeover available/, 10000));
if (reloadBtn) {
  await reloadBtn.click();
  await p2.waitForSelector('.list-item', { timeout: 60000 });
  await p2.waitForTimeout(1500);
  ok('R3 重载后只读横幅缺席', (await p2.$('.storage-readonly-banner')) === null);
  ok('R3 重载后占用层缺席', (await p2.$('.storage-blocked')) === null);
  const off3 = (await diagLines(p2)).length;
  await p2.locator('.page-current .container .list-item, .page-current .container .img-card').first().click();
  await p2.waitForSelector('.editor-body [data-bid]', { timeout: 15000 });
  await p2.locator('.editor-body [data-bid]').first().click();
  await p2.keyboard.type('Z');
  const savedLines = await (async () => {
    const t = Date.now();
    while (Date.now() - t < 60000) {
      const ls = await diagLines(p2);
      if (ls.slice(off3).some((l) => /save_sync upserted=/.test(l))) return ls;
      await sleep(600);
    }
    return diagLines(p2);
  })();
  ok('R3 可写恢复（save_sync 成功）', savedLines.slice(off3).some((l) => /save_sync upserted=/.test(l)),
    savedLines.slice(off3).filter((l) => l.includes('save_sync')).join(' | ') || 'none');
}
ok('全程无 wasm trap', !pageErrors.some((e) => e.includes('unreachable')), pageErrors.join(' | ').slice(0, 200));

await ctx.close();
await browser.close();
L(fails === 0 ? 'ALL PASS' : `FAILURES: ${fails}`);
process.exit(fails === 0 ? 0 : 1);
