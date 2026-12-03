// B-5/B-8 专项探针（tree Chromium 口径，fix_b5_b8）：
//  S-B5 占用镜像出口：同 context 双页——页1 正常加载持
//    锁，页2 出占用页：断言「导出数据副本」钮在阈值
//    （120s）前缺席、阈值后在场；点导出 → 下载落盘；解
//    包对账：导出 memos 篇数 == IDB memos 店篇数、zip
//    attachments 条目数 == IDB attachments 店条目数、
//    内容指纹（id|updatedAt|title 文档序 FNV-1a）两边相
//    等、Diag「EXPORT mirror ok」行 memos/atts 与两边一
//    致。页2 全程不出现列表（未被接管、未打开应用）。
//  S-B8 导入峰值：以 B8_ZIP 大附件夹具走 UI 导入全链，
//    导入期间 100ms 节拍采样 performance.memory.
//    usedJSHeapSize，报峰值增量（基线 = 选文件前静息
//    值）；导入后 Diag IMPORT ok 且篇数/附件数与夹具一
//    致（写→读回对账在应用面成立）。改前/改后各跑一次
//    对照，探针只量当前所指 dist。
// 用法：node probe_occupied_mirror_export.mjs <base> [b5|b8|all]
//   B8_ZIP 环境变量 = gen_b8_big_backup.py 产物路径。
import { chromium } from 'playwright-core';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { execSync } from 'node:child_process';

const base = process.argv[2] || 'http://localhost:8096/';
const mode = process.argv[3] || 'all';
const exe = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
const browser = await chromium.launch({
  executablePath: exe,
  args: ['--no-sandbox', '--enable-precise-memory-info'],
});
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
const diagHas = async (page, re) => (await diagLines(page)).some((l) => re.test(l));
async function waitDiag(page, re, timeout = 60000) {
  const t0 = Date.now();
  while (Date.now() - t0 < timeout) {
    if (await diagHas(page, re)) return true;
    await sleep(600);
  }
  return false;
}
// IDB 镜像组装读（与 idb::load_mirror_state 同口径：
// backup_meta + memos_order 序 + memos 店；顺序外条目按
// id 序附后）。回 {count, memos:[{id,updatedAt,title}],
// attCount}。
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
          if (out.byId[id] !== undefined) {
            memos.push(JSON.parse(out.byId[id]));
            seen.add(id);
          }
        }
        Object.keys(out.byId).filter((k) => !seen.has(k)).sort()
          .forEach((k) => memos.push(JSON.parse(out.byId[k])));
        db.close();
        resolve({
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
const fingerprint = (memos) => fnv1a(memos.map((m) => `${m.id}|${m.updatedAt}|${m.title}`).join('\n'));

// ---------------- S-B5 ----------------
if (mode === 'b5' || mode === 'all') {
  // 前置：页1 先导入微型包（3 篇 3 附件）——导入经
  // save_all 的镜像段把 IDB 镜像写满（dual 形态下镜像
  // 在编辑/导入保存点收敛，新装种子态镜像为空、出口会
  // 回「暂无可导出的副本」，那条路径由 Diag 行与钮态单
  // 独留证、不在本场景内）。导入后轮询镜像至计数落定。
  const tinyZip = path.join(os.tmpdir(), 'b5_tiny_backup.zip');
  execSync(`python3 "${path.join(path.dirname(new URL(import.meta.url).pathname), 'gen_b8_big_backup.py')}" ${tinyZip} 3 0`);
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, acceptDownloads: true });
  const p1 = await ctx.newPage();
  await p1.goto(base, { waitUntil: 'load' });
  await p1.waitForSelector('.list-item, .empty-state', { timeout: 60000 });
  await p1.$eval('h1.page-title', (e) => e.click()).catch(() => {});
  await p1.waitForSelector('.page-content', { timeout: 15000 }).catch(() => {});
  await p1.click('.set-row:has-text("备份与恢复")');
  await p1.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
  await p1.setInputFiles('#file-import', tinyZip);
  await p1.waitForSelector('.backup-modal', { timeout: 15000 });
  await p1.click('.backup-modal .backup-btn.primary');
  ok('B5 页1 导入完成', await waitDiag(p1, /IMPORT ok memos=/, 120000));
  let mirror = null;
  for (let i = 0; i < 40; i++) {
    mirror = await mirrorRead(p1);
    if (mirror && mirror.count === 3 && mirror.attCount === 3) break;
    await sleep(1500);
  }
  ok('B5 页1 镜像已收敛（导入落镜像）', !!mirror && mirror.count === 3 && mirror.attCount === 3,
    mirror ? `memos=${mirror.count} atts=${mirror.attCount}` : 'null');

  const p2 = await ctx.newPage();
  const t0 = Date.now();
  await p2.goto(base, { waitUntil: 'load' });
  await p2.waitForSelector('.storage-blocked', { timeout: 60000 });
  ok('B5 页2 出占用页', true, `after=${Date.now() - t0}ms`);
  await p2.waitForTimeout(4000);
  ok('B5 阈值前出口钮缺席', (await p2.$('.storage-mirror-export-btn')) === null);
  // 「未打开应用」的量法 = 视口中心命中链落在占用层内
  // （覆盖层是 page-current 内的覆盖形态，列表 DOM 可
  // 以在树里存在——存在不等于可达；命中判定才算数。
  // 首跑曾以 .list-item DOM 缺席断言、被覆盖形态证伪，
  // 已改判此量法。）
  const hitChain = await p2.evaluate(() => {
    const el = document.elementFromPoint(innerWidth / 2, innerHeight / 2);
    const chain = [];
    let n = el;
    while (n && chain.length < 6) { chain.push(String(n.className || '')); n = n.parentElement; }
    return chain.join(' < ');
  });
  ok('B5 页2 未打开应用（中心命中在占用层内）', hitChain.includes('storage-blocked'), hitChain);

  const btnDeadline = t0 + 185000;
  let btn = null;
  while (Date.now() < btnDeadline) {
    btn = await p2.$('.storage-mirror-export-btn');
    if (btn) break;
    await sleep(3000);
  }
  const shownAt = Date.now() - t0;
  ok('B5 阈值后出口钮在场', !!btn, `shown_at≈${shownAt}ms`);
  ok('B5 出口钮文案为导出副本', !!btn && (await btn.innerText()).includes('导出数据副本'),
    btn ? (await btn.innerText()).trim() : 'none');

  const dlPromise = p2.waitForEvent('download', { timeout: 60000 });
  await btn.click();
  const dl = await dlPromise;
  const zipPath = path.join(fs.mkdtempSync(path.join(os.tmpdir(), 'mn-b5-')), 'mirror.zip');
  await dl.saveAs(zipPath);
  ok('B5 下载落盘', fs.existsSync(zipPath) && fs.statSync(zipPath).size > 0, `${fs.statSync(zipPath).size}B`);
  ok('B5 Diag mirror ok 行', await waitDiag(p2, /EXPORT mirror ok/, 30000));
  const okLine = (await diagLines(p2)).filter((l) => l.includes('EXPORT mirror ok')).pop() || '';
  const mDiag = okLine.match(/memos=(\d+) atts=(\d+)/);

  const unz = fs.mkdtempSync(path.join(os.tmpdir(), 'mn-b5-unz-'));
  execSync(`python3 -c "import zipfile,sys; zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])" ${zipPath} ${unz}`);
  const exported = JSON.parse(fs.readFileSync(path.join(unz, 'memos.json'), 'utf8'));
  const attEntries = fs.existsSync(path.join(unz, 'attachments'))
    ? fs.readdirSync(path.join(unz, 'attachments')).length : 0;
  const expMemos = exported.memos.map((m) => ({ id: String(m.id), updatedAt: String(m.updatedAt || ''), title: String(m.title || '') }));
  ok('B5 篇数对账（导出 == 镜像）', expMemos.length === mirror.count, `exp=${expMemos.length} mirror=${mirror.count}`);
  ok('B5 附件数对账（导出 == 镜像）', attEntries === mirror.attCount, `exp=${attEntries} mirror=${mirror.attCount}`);
  ok('B5 内容指纹对账', fingerprint(expMemos) === fingerprint(mirror.memos),
    `exp=${fingerprint(expMemos)} mirror=${fingerprint(mirror.memos)}`);
  ok('B5 Diag 计数与镜像一致', !!mDiag && Number(mDiag[1]) === mirror.count && Number(mDiag[2]) === mirror.attCount,
    okLine.trim());
  const hitChain2 = await p2.evaluate(() => {
    const el = document.elementFromPoint(innerWidth / 2, innerHeight / 2);
    const chain = [];
    let n = el;
    while (n && chain.length < 6) { chain.push(String(n.className || '')); n = n.parentElement; }
    return chain.join(' < ');
  });
  ok('B5 导出后页2 仍在占用页', (await p2.$('.storage-blocked')) !== null && hitChain2.includes('storage-blocked'), hitChain2);
  await ctx.close();
}

// ---------------- S-B8 ----------------
if (mode === 'b8' || mode === 'all') {
  const zip = process.env.B8_ZIP;
  if (!zip || !fs.existsSync(zip)) {
    L('✗ FAIL B8_ZIP 未提供或不存在，S-B8 跳过');
    fails++;
  } else {
    const attTotalMiB = Number(process.env.B8_ATT_MIB || 64);
    const ctx = await browser.newContext({ viewport: { width: 393, height: 852 } });
    const page = await ctx.newPage();
    await page.goto(base, { waitUntil: 'load' });
    await page.waitForSelector('.list-item, .empty-state', { timeout: 60000 });
    await page.waitForTimeout(1500);
    const heap = () => page.evaluate(() => (performance.memory ? performance.memory.usedJSHeapSize : 0));
    const baseHeap = await heap();
    // 导航到备份页并选夹具（doImport 同口径）。
    await page.$eval('h1.page-title', (e) => e.click()).catch(() => {});
    await page.waitForSelector('.page-content', { timeout: 15000 }).catch(() => {});
    await page.click('.set-row:has-text("备份与恢复")');
    await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
    await page.setInputFiles('#file-import', zip);
    await page.waitForSelector('.backup-modal', { timeout: 15000 });
    let peak = baseHeap;
    let sampling = true;
    const sampler = (async () => {
      while (sampling) {
        const v = await heap().catch(() => 0);
        if (v > peak) peak = v;
        await sleep(100);
      }
    })();
    await page.click('.backup-modal .backup-btn.primary');
    const imported = await waitDiag(page, /IMPORT ok memos=/, 300000);
    sampling = false;
    await sampler;
    ok('B8 导入完成（Diag IMPORT ok）', imported,
      (await diagLines(page)).filter((l) => l.includes('IMPORT')).pop() || 'none');
    const okLine = (await diagLines(page)).filter((l) => l.includes('IMPORT ok')).pop() || '';
    const mImp = okLine.match(/memos=(\d+) atts=(\d+)/);
    ok('B8 导入计数与夹具一致', !!mImp && Number(mImp[1]) === 4 && Number(mImp[2]) === 4, okLine.trim());
    const deltaMiB = (peak - baseHeap) / 1048576;
    L(`B8 heap base=${(baseHeap / 1048576).toFixed(1)}MiB peak=${(peak / 1048576).toFixed(1)}MiB delta=${deltaMiB.toFixed(1)}MiB attTotal=${attTotalMiB}MiB`);
    // 判据：峰值增量不得达到「附件总量 × 2」（旧形态整份
    // 克隆的下限特征 = 解析驻留一份 + 克隆一份，仅附件部
    // 分即 2 倍）。留工作集余量：阈值 = 附件总量 × 1.8。
    ok('B8 峰值增量 < 附件总量×1.8（无整份第二拷贝）', deltaMiB < attTotalMiB * 1.8,
      `delta=${deltaMiB.toFixed(1)}MiB threshold=${(attTotalMiB * 1.8).toFixed(1)}MiB`);
    await ctx.close();
  }
}

await browser.close();
L(fails === 0 ? 'ALL PASS' : `FAILURES: ${fails}`);
process.exit(fails === 0 ? 0 : 1);
