// B-5 续项专项探针（Chromium 口径）：占用态只读打开
// 全链实证——数据面 2026-12-09 裁定改读 SQLite 真值
// （持有标签经 BroadcastChannel 供 load_all 快照，旧
// IDB 镜像只读路径退役）：
//   R0 负对照构造：页1 导入微型包（3 篇 3 附件）入
//      SQLite 持锁后，把 IDB 镜像毒化为 1 篇陈旧篇
//      （STALE-MIRROR）——镜像与 SQLite 真值不一致；
//   R1 进入：页2 占用页长等待阈值（120s）前「只读打
//   R2 零写负对照：只读态内两路写尝试——① 编辑器改字
// 用法：node probe_occupied_readonly.mjs <base>
import { chromium } from 'playwright-core';
import { makeChecker } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { execSync } from 'node:child_process';

const base = process.argv[2] || 'http://localhost:8096/';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });

const chk = makeChecker();
const ok = chk.ok;
const L = chk.L;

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
// IDB 镜像组装读（旧镜像口径，仅作毒化构造与零写指
// 纹面；产品已不读此面——另带 meta 原文供指纹，写路
// 径若偷改信封亦在指纹面内）。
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
// P-05 双钮随迁（2026-12-03 合流批二轮）：primary 已是「合并导入」，前置要整库替换夹具，改点「替换导入」副钮。
await p1.click('.backup-modal .backup-btn:has-text("替换导入")');
ok('前置 页1 导入完成', await waitDiag(p1, /IMPORT ok memos=/, 120000));
// R0 毒化旧镜像：纯 SQLite 默认下导入只落 SQLite +
// IDB 附件店，镜像备忘面本为空/陈旧；此处显式写入 1
// 篇陈旧篇冒充停更镜像——旧路径进入只读将呈现此篇、
// 设置统计记 1，新路径必须呈现 SQLite 真值 3 篇。
await p1.evaluate(() => new Promise((resolve) => {
  const req = indexedDB.open('moment-web', 2);
  req.onerror = () => resolve(false);
  req.onsuccess = () => {
    const db = req.result;
    const tx = db.transaction(['kv', 'memos'], 'readwrite');
    const stale = {
      id: 'stale-mirror-0', title: 'STALE-MIRROR 陈旧篇',
      createdAt: '2026-01-01T08:00:00.000Z',
      updatedAt: '2026-01-01T08:00:00.000Z',
      doc: [{ type: 'paragraph', children: [{ text: '陈旧正文' }] }],
    };
    tx.objectStore('memos').clear();
    tx.objectStore('memos').put(JSON.stringify(stale), stale.id);
    tx.objectStore('kv').put(
      JSON.stringify({ version: 2, seedDemoBackfilled: true }), 'backup_meta');
    tx.objectStore('kv').put(JSON.stringify([stale.id]), 'memos_order');
    tx.oncomplete = () => { db.close(); resolve(true); };
    tx.onerror = () => { db.close(); resolve(false); };
  };
}));
const mirror1 = await mirrorRead(p1);
ok('R0 旧镜像已毒化（1 篇陈旧 / 附件 3）',
  !!mirror1 && mirror1.count === 1 && mirror1.attCount === 3
    && mirror1.memos[0].title.includes('STALE-MIRROR'),
  mirror1 ? `memos=${mirror1.count} atts=${mirror1.attCount} title=${mirror1.memos[0]?.title}` : 'null');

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
ok('R1 只读打开钮占用即在场（无120s阈值）', (await p2.$('.storage-readonly-open-btn')) !== null);
const fpBefore = fullFingerprint(await mirrorRead(p2));
const btnDeadline = t0 + 30000;
let roBtn = null;
while (Date.now() < btnDeadline) {
  roBtn = await p2.$('.storage-readonly-open-btn');
  if (roBtn) break;
  await sleep(3000);
}
ok('R1 只读打开钮在场', !!roBtn, `shown_at≈${Date.now() - t0}ms`);
ok('R1 只读打开钮文案', !!roBtn && (await roBtn.innerText()).includes('只读打开'),
  roBtn ? (await roBtn.innerText()).trim() : 'none');
await roBtn.click();
await p2.waitForSelector('.storage-readonly-banner', { timeout: 30000 });
const bannerText = await p2.$eval('.storage-readonly-banner', (e) => e.innerText);
ok('R1 只读横幅为占用专属文案（明示只读）',
  bannerText.includes('只读模式') && bannerText.includes('修改不会保存'), bannerText.trim().slice(0, 60));
ok('R1 占用层已卸载', (await p2.$('.storage-blocked')) === null);
await p2.waitForSelector('.list-item', { timeout: 30000 });
// 篇目量法（2026-12-03 两跑改判）：首页按日期组折叠——
// 3 篇夹具同日（6/1）只呈 1 张卡 + 「展开 3 条」，直数
// .list-item 恒为 1、非呈现缺失；折叠切换钮的命中不在
// 文本叶节点上、程序化展开不可靠。故量法 = 呈现文本
const listText0 = await p2.$eval('.page-current', (e) => e.innerText);
ok('R1 列表呈现 SQLite 真值篇目（标题+组计数对账）',
  listText0.includes('B8 量测篇 0') && /展开\s*3\s*条/.test(listText0),
  listText0.replace(/\n/g, ' ').slice(0, 120));
ok('R1 负对照：陈旧镜像篇不呈现', !listText0.includes('STALE-MIRROR'),
  listText0.replace(/\n/g, ' ').slice(0, 120));
ok('R1 Diag enter_readonly 行（via=holder-sqlite）',
  await waitDiag(p2, /enter_readonly source=occupied memos=3 fnv=[0-9a-f]{16} via=holder-sqlite/, 30000),
  (await diagLines(p2)).filter((l) => l.includes('enter_readonly')).pop() || 'none');

// ---------- R2 零写负对照 ----------
// 写尝试①：编辑器改字保存（delta 面）。判据双证：
// write_blocked 是 log_once 去重行（加载期归一写回若先
// 被拒会先行消费该行），故以「本笔必记的 EDIT save err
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
// 设置页占用统计口径：备份页篇数统计须为 SQLite 真值
// 3（毒镜像为 1）——占用统计改读真值的呈现面断言。
const backupText = await p2.$eval('.page-current', (e) => e.innerText);
// 量法注：R2 编辑尝试在只读内存面可能新增 1 篇未保存
// 篇（写门拒落盘），统计可为 4——判据锁行为不变量：
// 篇数 >= SQLite 真值 3 且绝不等于毒镜像 1。
const statCount = Number((backupText.match(/(\d+) 条笔记/) || [])[1]);
ok('R1 设置统计为 SQLite 真值（>=3 条笔记，非毒镜像 1）',
  statCount >= 3 && statCount !== 1,
  `count=${statCount} ` + backupText.replace(/\n/g, ' ').slice(0, 120));
await p2.setInputFiles('#file-import', tinyZip);
await p2.waitForSelector('.backup-modal', { timeout: 15000 }).catch(() => {});
const modal = await p2.$('.backup-modal');
if (modal) {
  await p2.click('.backup-modal .backup-btn:has-text("替换导入")'); // P-05 双钮随迁：写尝试口径与前置同（替换导入面）
  await p2.waitForTimeout(6000);
}
const importOkAfter = (await diagLines(p2)).filter((l) => /IMPORT ok/.test(l)).length;
ok('R2 导入被拒（无 IMPORT ok 落地）', importOkAfter === importOkBefore,
  `before=${importOkBefore} after=${importOkAfter} modal=${!!modal}`);
// 字节零变化对账：镜像指纹 + 附件数与进入前逐值相等。
const mirrorAfter = await mirrorRead(p2);
const fpAfter = fullFingerprint(mirrorAfter);
ok('R2 库字节零变化（毒镜像指纹相等、未被读改）', fpAfter === fpBefore, `before=${fpBefore} after=${fpAfter}`);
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
      if (ls.slice(off3).some((l) => /save_memo upserted=/.test(l))) return ls;
      await sleep(600);
    }
    return diagLines(p2);
  })();
  ok('R3 可写恢复（save_memo 成功）', savedLines.slice(off3).some((l) => /save_memo upserted=/.test(l)),
    savedLines.slice(off3).filter((l) => l.includes('save_memo')).join(' | ') || 'none');
}
ok('全程无 wasm trap', !pageErrors.some((e) => e.includes('unreachable')), pageErrors.join(' | ').slice(0, 200));

await ctx.close();
await browser.close();
L(chk.fails === 0 ? 'ALL PASS' : `FAILURES: ${chk.fails}`);
process.exit(chk.fails === 0 ? 0 : 1);
