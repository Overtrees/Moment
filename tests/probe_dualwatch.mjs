// 双写观察期计数面探针（impl_sqlite_dualwrite_counter_20261203）：
// 同 profile 多次冷启（整页 reload = 新 JS 上下文冷启），
// 每启后等对账落账，断言 localStorage moment_dualwatch_v1
// 计数递增且与 Diag 的 dualwatch 行逐值一致（落盘真值）：
//   启1（首启，种子落盘置 SESSION_ALIGNED）→ 对账跳过、
//     计数键应尚不存在或 total=0（不预设，记录基线）；
//   启2..N（无迁移/导入的常规冷启）→ 每启 total 与
//     equal 恰 +1（本夹具两库同态，必 equal），last=equal；
//   救援快照（moment_rescue_log_v1 的 snapshot 条目）含
//     dualwatch 段且数值与落盘一致（救援层直读面）。
// 用法: node probe_dualwatch.mjs <baseUrl> [boots=5]
// 需 baseUrl 为带 sqlite-backend 的构建（生产口径 dist）。
import { chromium } from 'playwright-core';

const base = process.argv[2] || 'http://localhost:8096/';
const boots = parseInt(process.argv[3] || '5', 10);
const exe = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';

let failures = 0;
const ok = (name, cond, val) => {
  if (!cond) failures++;
  console.log((cond ? '✓ ' : '✗ ') + name + (val !== undefined ? ' = ' + val : ''));
};
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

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

async function bootAndSettle(page, url) {
  await page.goto(url, { waitUntil: 'commit', timeout: 120000 });
  // 启动落定：boot_ok 出现或开屏消失且 #main 有子节点（boot_probe 同口径）。
  const deadline = Date.now() + 120000;
  while (Date.now() < deadline) {
    const st = await page.evaluate(() => {
      let okv = null;
      try { okv = localStorage.getItem('moment_boot_ok'); } catch {}
      return { okv, splash: !!document.querySelector('#mn-splash'), kids: document.querySelector('#main')?.childElementCount || 0 };
    }).catch(() => null);
    if (st && (st.okv || (!st.splash && st.kids > 0))) break;
    await sleep(200);
  }
  // 对账是首绘后 spawn 的异步链：等 dualwatch 行出现或
  // reconcile skipped 行出现（跳过形态），最长 30s。
  const d2 = Date.now() + 30000;
  while (Date.now() < d2) {
    const done = await page.evaluate(() => {
      try {
        const arr = JSON.parse(localStorage.getItem('moment_diag_v1') || '[]');
        if (!Array.isArray(arr)) return false;
        return arr.some((l) => typeof l === 'string' && (l.includes('dualwatch total=') || l.includes('reconcile skipped')));
      } catch { return false; }
    }).catch(() => false);
    if (done) break;
    await sleep(250);
  }
  await sleep(500);
}

const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const ctx = await browser.newContext();
const page = await ctx.newPage();
page.on('pageerror', (e) => console.log('  [pageerror] ' + String(e).slice(0, 200)));

let prev = null;
for (let i = 1; i <= boots; i++) {
  await bootAndSettle(page, base);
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
const snapCheck = await page.evaluate(() => {
  try {
    const log = JSON.parse(localStorage.getItem('moment_rescue_log_v1') || '[]');
    const snaps = log.filter((e) => e && e.kind === 'snapshot');
    const last = snaps[snaps.length - 1];
    return { found: !!last, dw: last ? last.dualwatch : undefined };
  } catch { return { found: false }; }
});
ok('救援快照含 dualwatch 段', snapCheck.found && !!snapCheck.dw, JSON.stringify(snapCheck.dw));
if (snapCheck.dw && prev) {
  ok('救援快照数值与上一启落盘一致', snapCheck.dw.total === prev.total && snapCheck.dw.equal === prev.equal && snapCheck.dw.remaining === Math.max(0, 30 - prev.equal));
}

await browser.close();
console.log(failures === 0 ? 'ALL PASS' : `FAILURES: ${failures}`);
process.exit(failures === 0 ? 0 : 1);
