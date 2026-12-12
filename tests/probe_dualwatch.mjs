// 双写观察期计数面探针（impl_sqlite_dualwrite_counter_20261203）：
// 同 profile 多次冷启（整页 reload = 新 JS 上下文冷启），
// 每启后等对账落账，断言 localStorage moment_dualwatch_v1
// 计数递增且与 Diag 的 dualwatch 行逐值一致（落盘真值）：
// 用法: node probe_dualwatch.mjs <baseUrl> [boots=5]
import { baseArg, makeChecker, launchBrowser, mobilePage, sleep } from './lib/harness.mjs';

const base = baseArg();
const boots = parseInt(process.argv[3] || '5', 10);

const { ok, done } = makeChecker('eq');

async function readWatch(page) {
  return page.evaluate(() => {
    let raw = null, diag = [];
    try { raw = localStorage.getItem('moment_dualwatch_v1'); } catch {}
    try {
      const arr = JSON.parse(localStorage.getItem('moment_diag_v1') || '[]');
      if (Array.isArray(arr)) diag = arr.filter((l) => typeof l === 'string' && l.includes('dualwatch total='));
    } catch {}
    return { raw, state: raw ? JSON.parse(raw) : null, diagLines: diag };
  });
}

async function bootAndSettle(page, url, expectIncrement = true) {
  // 量法竞态修复（2026-12-08）：moment_boot_ok 与旧
  // dualwatch Diag 行跨启残留在 localStorage，以「任一
  // 存在」为落定信号会被上一启旧值短路，读在对账
  // 落账前（整档 2 红/单跑 7 红同因）。落定信号改
  // 锁行为：本启计数 total 相对导航前快照恰递增，
  // 且 Diag 行与落盘同 total（第二面同步）。
  const before = await page.evaluate(() => {
    try {
      const raw = localStorage.getItem('moment_dualwatch_v1');
      const arr = JSON.parse(localStorage.getItem('moment_diag_v1') || '[]');
      return {
        total: raw ? JSON.parse(raw).total : 0,
        skipped: Array.isArray(arr) ? arr.filter((l) => typeof l === 'string' && l.includes('reconcile skipped')).length : 0,
      };
    } catch { return { total: 0, skipped: 0 }; }
  }).catch(() => ({ total: 0, skipped: 0 }));
  await page.goto(url, { waitUntil: 'commit', timeout: 120000 });
  // 启动落定：开屏消失且 #main 有子节点（boot_ok 跨启
  // 残留不作信号）。
  const deadline = Date.now() + 120000;
  while (Date.now() < deadline) {
    const st = await page.evaluate(() => ({
      splash: !!document.querySelector('#mn-splash'),
      kids: document.querySelector('#main')?.childElementCount || 0,
    })).catch(() => null);
    if (st && !st.splash && st.kids > 0) break;
    await sleep(200);
  }
  if (!expectIncrement) return;
  // 对账是首绘后 spawn 的异步链：等本启 total 递增且
  // Diag 同 total 行落盘（Diag 1s 节流合并写），或
  // 新增 reconcile skipped 行（跳过形态，断言面定性），
  // 最长 60s。
  const d2 = Date.now() + 60000;
  while (Date.now() < d2) {
    const done = await page.evaluate((b) => {
      try {
        const raw = localStorage.getItem('moment_dualwatch_v1');
        const total = raw ? JSON.parse(raw).total : 0;
        const arr = JSON.parse(localStorage.getItem('moment_diag_v1') || '[]');
        if (!Array.isArray(arr)) return false;
        const skipped = arr.filter((l) => typeof l === 'string' && l.includes('reconcile skipped')).length;
        if (skipped > b.skipped) return true;
        return total > b.total && arr.some((l) => typeof l === 'string' && l.includes(`dualwatch total=${total} `));
      } catch { return false; }
    }, before).catch(() => false);
    if (done) break;
    await sleep(250);
  }
  await sleep(300);
}

const browser = await launchBrowser();
// 血统改判（2026-12-08）：救援快照启动时被 diag::init
// 折入 Diag 并清除，事后直读恒空；改在写入面捕获快照
// 条目（锁「快照写出且含 dualwatch 段」行为）。
const { ctx, page } = await mobilePage(browser, { bare: true, init: [() => {
  // 血统改判（2026-12-08 纯 SQLite 默认）：计数面只属 dual 显式形态，钉 stored=dual。
  try { localStorage.setItem('moment_backend_v1', 'dual'); } catch {}
  const orig = Storage.prototype.setItem;
  Storage.prototype.setItem = function (k, v) {
    if (k === 'moment_rescue_log_v1') {
      try {
        const arr = JSON.parse(v);
        const snaps = arr.filter((e) => e && e.kind === 'snapshot');
        if (snaps.length) {
          const prev = JSON.parse(sessionStorage.getItem('__dw_snaps') || '[]');
          prev.push(snaps[snaps.length - 1]);
          sessionStorage.setItem('__dw_snaps', JSON.stringify(prev));
        }
      } catch {}
    }
    return orig.call(this, k, v);
  };
}], pageerror: (e) => console.log('  [pageerror] ' + String(e).slice(0, 200)) });

let prev = null;
for (let i = 1; i <= boots; i++) {
  await bootAndSettle(page, base, i > 1);
  if (i === 1) {
    // 血统改判（2026-12-08）：全新 profile 种子态未落盘，
    // 双库皆空走 seed path 不对账、不计数（产品口径）；
    // 探针须先真实编辑落盘造持久态，后续冷启才计 dualwatch。
    await page.waitForSelector('.list-item, .img-card', { timeout: 30000 });
    await page.click('.list-item, .img-card');
    await page.waitForSelector('.editor-body [data-bid]', { timeout: 30000 });
    await page.click('.editor-body [data-bid]');
    await page.keyboard.type('双写观察探针落盘');
    // 量法竞态修复（2026-12-12）：首个 save_memo Diag
    // 行是建篇笔（空正文），打字笔排在其后（保险丝 +
    // C2 队列 + Worker RPC）；以任一 save 行为落定信号
    // 会在打字笔镜像落盘前导航卸载，SQLite 已落打字
    // 内容、IDB 镜像被截断，boot2 对账真 drift put=1
    // （高负载整档确定性红、低负载单跑绿同因；内容
    // 实证 IDB 空正文 vs SQLite 打字正文）。落定信号
    // 改锁行为：镜像 memos 店含打字内容（双写两面
    // 皆落盘）才冷启，断言 settled 态全等不变。
    const d3 = Date.now() + 30000;
    while (Date.now() < d3) {
      const mirrored = await page.evaluate(async () => {
        try {
          const db = await new Promise((resolve) => {
            const q = indexedDB.open('moment-web');
            q.onsuccess = () => resolve(q.result);
            q.onerror = () => resolve(null);
          });
          if (!db) return false;
          const vals = await new Promise((resolve) => {
            const q = db.transaction('memos', 'readonly').objectStore('memos').getAll();
            q.onsuccess = () => resolve(q.result);
            q.onerror = () => resolve([]);
          });
          db.close();
          return vals.some((v) => String(v).includes('双写观察探针落盘'));
        } catch { return false; }
      }).catch(() => false);
      if (mirrored) break;
      await sleep(300);
    }
    await page.goto(base, { waitUntil: 'commit', timeout: 120000 });
    await sleep(1000);
    continue;
  }
  const { raw, state, diagLines } = await readWatch(page);
  console.log(`-- boot ${i}: state=${raw} diagDualwatch=${diagLines.length ? diagLines[diagLines.length - 1] : '(none)'}`);
  if (i === 1) {
    ok('boot1 基线可读（计数缺失或 total=0）', !state || state.total === 0, state ? state.total : 'absent');
  } else if (state && prev) {
    ok(`boot${i} total 恰 +1`, state.total === prev.total + 1, `${prev.total} -> ${state.total}`);
    ok(`boot${i} equal 恰 +1（两库同态必全等）`, state.equal === prev.equal + 1, `${prev.equal} -> ${state.equal}`);
    ok(`boot${i} last=equal 且 drift/fail 皆 0`, state.last_result === 'equal' && state.drift === 0 && state.fail === 0);
    ok(`boot${i} epoch 落账`, state.epoch === '1', state.epoch);
    // Diag 行与落盘逐值一致（Diag 是同一笔的第二面）。
    const last = diagLines[diagLines.length - 1] || '';
    ok(`boot${i} Diag 行与落盘一致`, last.includes(`dualwatch total=${state.total} equal=${state.equal}`), last.slice(-120));
  } else {
    ok(`boot${i} 计数在位`, !!state, raw);
  }
  if (state) prev = state;
}

// 救援层直读面：快照在每次加载由 index.html 内联层写入
// moment_rescue_log_v1；快照采集在加载初、本启对账落账
// 在其后，故再刷一启：新启快照须反映上一启落盘真值。
await bootAndSettle(page, base);
const afterExtra = await readWatch(page);
ok('额外启 total 再 +1', !!afterExtra.state && !!prev && afterExtra.state.total === prev.total + 1, afterExtra.state && afterExtra.state.total);
// 救援快照异步采集（SW/IDB jobs 后落盘）：轮询等含
// dualwatch 段的快照出现（量法时序，非固定睡眠）。
for (let w = 0; w < 50; w++) {
  const ready = await page.evaluate((want) => {
    try {
      const snaps = JSON.parse(sessionStorage.getItem('__dw_snaps') || '[]');
      const last = snaps[snaps.length - 1];
      return !!(last && last.dualwatch && last.dualwatch.total === want);
    } catch { return false; }
  }, prev ? prev.total : -1).catch(() => false);
  if (ready) break;
  await sleep(300);
}
const snapCheck = await page.evaluate(() => {
  try {
    const snaps = JSON.parse(sessionStorage.getItem('__dw_snaps') || '[]');
    const last = snaps[snaps.length - 1];
    return { found: !!last, dw: last ? last.dualwatch : undefined };
  } catch { return { found: false }; }
});
ok('救援快照含 dualwatch 段', snapCheck.found && !!snapCheck.dw, JSON.stringify(snapCheck));
if (snapCheck.dw && prev) {
  ok('救援快照数值与上一启落盘一致', snapCheck.dw.total === prev.total && snapCheck.dw.equal === prev.equal && snapCheck.dw.remaining === Math.max(0, 30 - prev.equal));
}

await browser.close();
done('ALL PASS', (f) => `FAILURES: ${f}`);
