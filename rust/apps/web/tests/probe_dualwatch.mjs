// probe_dualwatch.mjs — SQLite 双写观察期计数（线D）多次冷启实跑断言。
//
// 口径：
//   boot1 导入夹具（save_all 双写整库 → 本会话 SESSION_ALIGNED，对账跳过、
//     不计数——断言 dw 缺失或 total=0、且 Diag 有 reconcile skipped 行）；
//   boot2..4 每次 reload 冷启：load_state 命中存量 → reconcile 全等 →
//     计数 total 与 equal 恰 +1，last=equal，epoch 与 worker 回报一致；
//   Diag 行 dualwatch total={} equal={} 与落盘 JSON 逐值一致；
//   救援层快照（?rescue=1 面板文本）dualwatch 段与上一启落盘逐值一致。
// 退出码：全过 0，任一断言失败 1。
import { chromium } from 'playwright-core';
import { execSync } from 'node:child_process';
import { mkdtempSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

const BASE = process.env.BASE || 'http://localhost:8109/';
const EXE = process.env.CHROME_EXE
  || (process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell');
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
let fails = 0;
const ok = (cond, msg) => { console.log((cond ? 'PASS ' : 'FAIL ') + msg); if (!cond) fails++; };

// —— 夹具：一篇备忘的备份 ZIP（与 probe_export_sync 同法） ——
const work = mkdtempSync(join(tmpdir(), 'dwprobe-'));
const memo = {
  id: 424242001, title: '双写计数探针篇', content: '双写观察期计数探针正文。',
  createdAt: 1764000000000, updatedAt: 1764000000000,
  pinned: false, deleted: false, blocks: [], attachments: [],
};
const backup = {
  app: 'mynote', version: 3, exportedAt: 1764000000000,
  memos: [memo], settings: {}, quarantine: [],
};
execSync(`mkdir -p ${work}/z && printf '%s' '${JSON.stringify(backup)}' > ${work}/z/backup.json && cd ${work}/z && zip -q ../fixture.zip backup.json`);
const fixture = `${work}/fixture.zip`;

const browser = await chromium.launch({ executablePath: EXE, args: ['--no-sandbox'] });
const ctx = await browser.newContext();
const page = await ctx.newPage();
page.on('pageerror', (e) => console.log('[pageerror]', String(e).slice(0, 200)));

async function readDw() {
  return page.evaluate(() => {
    const raw = localStorage.getItem('moment_dualwatch_v1');
    let diag = [];
    try {
      const arr = JSON.parse(localStorage.getItem('moment_diag_v1') || '[]');
      diag = arr.filter((l) => typeof l === 'string'
        && (l.includes('dualwatch') || l.includes('reconcile')));
    } catch {}
    return { raw, state: raw ? JSON.parse(raw) : null, diag };
  });
}

async function bootAndWaitReconcile(tag) {
  await page.goto(BASE, { waitUntil: 'commit', timeout: 120000 });
  // 等本启对账结局落 Diag（reconcile ok / skipped 皆为结局行）
  await page.waitForFunction(() => {
    try {
      const arr = JSON.parse(localStorage.getItem('moment_diag_v1') || '[]');
      return arr.some((l) => typeof l === 'string'
        && (l.includes('reconcile ok') || l.includes('reconcile skipped')
          || l.includes('reconcile drift') || l.includes('reconcile fail')));
    } catch { return false; }
  }, null, { timeout: 90000 }).catch(() => {});
  await sleep(1500);
  const r = await readDw();
  console.log(`${tag}: dw=${r.raw}`);
  return r;
}

// —— boot1：导入夹具 ——
await page.goto(BASE, { waitUntil: 'commit', timeout: 120000 });
await page.waitForSelector('.memo-row, .memo-card, [class*=memo]', { timeout: 60000 }).catch(() => {});
await sleep(2000);
const fi = page.locator('input[type="file"][accept*="zip"]').first();
await fi.setInputFiles(fixture);
await sleep(12000);
const b1 = await readDw();
console.log(`boot1(import): dw=${b1.raw}`);
ok(b1.state === null || b1.state.total === 0,
  'boot1 import session: no reconcile counted (aligned skip)');
ok(b1.diag.some((l) => l.includes('reconcile skipped')),
  'boot1: Diag carries reconcile skipped decision line');

// —— boot2..4：冷启对账计数递增 ——
let prev = b1.state;
for (let i = 2; i <= 4; i++) {
  const r = await bootAndWaitReconcile(`boot${i}`);
  const s = r.state;
  ok(!!s, `boot${i}: dualwatch state persisted`);
  if (!s) break;
  const pTotal = prev ? prev.total : 0;
  const pEqual = prev ? prev.equal : 0;
  ok(s.total === pTotal + 1, `boot${i}: total ${pTotal} -> ${s.total} (+1)`);
  ok(s.equal === pEqual + 1, `boot${i}: equal ${pEqual} -> ${s.equal} (+1)`);
  ok(s.drift === 0 && s.fail === 0, `boot${i}: drift=0 fail=0`);
  ok(s.last_result === 'equal', `boot${i}: last_result=equal`);
  ok(s.epoch === '1', `boot${i}: library_epoch recorded = ${s.epoch}`);
  ok(typeof s.last_at === 'number' && s.last_at > 0, `boot${i}: last_at stamped`);
  const line = r.diag.filter((l) => l.includes('dualwatch total=')).pop();
  ok(!!line && line.includes(`dualwatch total=${s.total} equal=${s.equal}`),
    `boot${i}: Diag line matches persisted state (${line || 'missing'})`);
  prev = s;
}

// —— 救援层快照面：?rescue=1 面板文本含 dualwatch 段且与落盘一致 ——
const snap = await page.evaluate(async () => {
  const st = JSON.parse(localStorage.getItem('moment_dualwatch_v1') || 'null');
  return st;
});
await page.goto(BASE + '?rescue=1', { waitUntil: 'commit', timeout: 120000 });
await sleep(3000);
const panelText = await page.evaluate(() => document.body.innerText || '');
const m = panelText.match(/dualwatch total=(\d+) equal=(\d+) drift=(\d+) fail=(\d+)/);
ok(!!m, 'rescue snapshot: dualwatch line present');
if (m && snap) {
  ok(Number(m[1]) === snap.total && Number(m[2]) === snap.equal
    && Number(m[3]) === snap.drift && Number(m[4]) === snap.fail,
    `rescue snapshot matches persisted (${m[0]})`);
  const exit = panelText.match(/exit ready=(yes|no) need (\d+) more equal, (\d+) more days/);
  ok(!!exit, 'rescue snapshot: exit status line present');
  if (exit) {
    const need = Math.max(0, 30 - snap.equal);
    ok(Number(exit[2]) === need, `exit need_equal=${exit[2]} matches 30-equal (${need})`);
  }
}

await browser.close();
console.log(fails === 0 ? 'PROBE_DUALWATCH ALL PASS' : `PROBE_DUALWATCH ${fails} FAILURES`);
process.exit(fails === 0 ? 0 : 1);
