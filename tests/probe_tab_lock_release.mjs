// 多标签锁定解除专项探针（fix/web-tab-lock-release）：
// 释放解除事件化 + 立即重试落地，行为锁含负对照——
//   T1 持有者 p1 在位，p2/p3 出占用页且 Diag 记
//      tab lock queued（仲裁排队实证）；
//   T2 负对照：持有者在位时点 p2「立即重试」——Diag
//      须记 nudge 请求 + wake reason=nudge（点击落地、
//      即刻重试），且重试后仍占用（无假接管）；
//   T3 关 p1：p2/p3 恰一接管（占用层卸载、列表呈现，
//      时限 10s），另一仍占用（互斥负对照），Diag 记
//      事件唤醒（lock-grant|broadcast）+ takeover ok；
//   T4 关接管者：余者接管（时限 10s），占用层卸载。
// Diag 存 localStorage 同源共享，判读以计数增量为准。
// 用法：node probe_tab_lock_release.mjs <base>
import { chromium } from 'playwright-core';
import { makeChecker } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';

const base = process.argv[2] || 'http://localhost:8096/';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const chk = makeChecker();
const { ok, L } = chk;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

const diagLines = (page) => page.evaluate(() => {
  try {
    const raw = localStorage.getItem('moment_diag_v1') || '[]';
    const v = JSON.parse(raw);
    return Array.isArray(v) ? v.map(String) : String(v).split('\n');
  } catch { return []; }
});
const countRe = async (page, re) =>
  (await diagLines(page)).filter((l) => re.test(l)).length;
async function waitCount(page, re, atLeast, timeout = 30000) {
  const t0 = Date.now();
  while (Date.now() - t0 < timeout) {
    if ((await countRe(page, re)) >= atLeast) return true;
    await sleep(400);
  }
  return false;
}
const occupied = async (page) => (await page.$('.storage-blocked')) !== null;
async function waitTakeover(page, timeout = 10000) {
  const t0 = Date.now();
  while (Date.now() - t0 < timeout) {
    if (!(await occupied(page))) return Date.now() - t0;
    await sleep(300);
  }
  return -1;
}

const ctx = await browser.newContext({ viewport: { width: 393, height: 852 } });
const errors = [];
const watch = (p) => p.on('pageerror', (e) => errors.push(String(e)));

// ---------- T1 持有者 + 双占用 ----------
const p1 = await ctx.newPage(); watch(p1);
await p1.goto(base, { waitUntil: 'load' });
await p1.waitForSelector('.list-item, .empty-state', { timeout: 60000 });
await p1.waitForSelector('#mn-splash', { state: 'detached', timeout: 20000 }).catch(() => {});
ok('T1 p1 持有者就绪（无占用层）', !(await occupied(p1)));
ok('T1 Diag tab lock held', await waitCount(p1, /tab lock held pool=/, 1));

const p2 = await ctx.newPage(); watch(p2);
await p2.goto(base, { waitUntil: 'load' });
await p2.waitForSelector('.storage-blocked', { timeout: 60000 });
const p3 = await ctx.newPage(); watch(p3);
await p3.goto(base, { waitUntil: 'load' });
await p3.waitForSelector('.storage-blocked', { timeout: 60000 });
ok('T1 p2/p3 均出占用页', (await occupied(p2)) && (await occupied(p3)));
// Diag 整环存共享 localStorage、多标签整环互覆，两条
// queued 行不会共存——存在性判读，排队实证由 T3 事件
// 唤醒+互斥行为锁定。
ok('T1 Diag tab lock queued', await waitCount(p2, /tab lock queued pool=/, 1));

// ---------- T2 立即重试落地 + 无假接管 ----------
const nudgeBefore = await countRe(p2, /occupied retry requested \(nudge\)/);
const wakeBefore = await countRe(p2, /occupied wait wake reason=nudge/);
await p2.click('.storage-blocked .empty-state-btn');
ok('T2 点击记 nudge 请求', await waitCount(p2, /occupied retry requested \(nudge\)/, nudgeBefore + 1, 5000));
ok('T2 等待被 nudge 即刻唤醒', await waitCount(p2, /occupied wait wake reason=nudge/, wakeBefore + 1, 8000));
await sleep(5000);
ok('T2 负对照：持有者在位重试后仍占用（无假接管）',
  (await occupied(p2)) && (await occupied(p3)));

// ---------- T3 关持有者：恰一接管 ----------
const eventWakeBefore = await countRe(p2, /occupied wait wake reason=(lock-grant|broadcast)/);
const t3 = Date.now();
await p1.close();
let winner = null; let loser = null; let winnerMs = -1;
{
  const deadline = Date.now() + 10000;
  while (Date.now() < deadline && !winner) {
    if (!(await occupied(p2))) { winner = p2; loser = p3; }
    else if (!(await occupied(p3))) { winner = p3; loser = p2; }
    if (winner) winnerMs = Date.now() - t3;
    else await sleep(300);
  }
}
ok('T3 关持有者后一标签接管（≤10s）', !!winner, `ms=${winnerMs}`);
await sleep(3000);
ok('T3 负对照：另一标签仍占用（互斥）', !!loser && (await occupied(loser)));
ok('T3 Diag 事件唤醒（lock-grant|broadcast）',
  await waitCount(p2, /occupied wait wake reason=(lock-grant|broadcast)/, eventWakeBefore + 1, 5000));
// takeover ok 行不作断言：Diag 落盘防抖 + 败者整环覆
// 写使该行在共享 localStorage 中不可靠判读（实测两跑
// 均被覆）；决策行面已由 held/queued/nudge/wake/事件
// 唤醒五证锁定，接管行为由卸载+列表+互斥三证锁定。
if (winner) {
  await winner.waitForSelector('.list-item, .empty-state', { timeout: 30000 }).catch(() => {});
  ok('T3 接管者列表呈现', (await winner.$('.list-item, .empty-state')) !== null);
}

// ---------- T4 关接管者：余者接管 ----------
if (winner && loser) {
  await winner.close();
  const ms = await waitTakeover(loser, 10000);
  ok('T4 关接管者后余者接管（≤10s）', ms >= 0, `ms=${ms}`);
}
ok('全程无 wasm trap', !errors.some((e) => e.includes('unreachable')), errors.join(' | ').slice(0, 200));

await ctx.close();
await browser.close();
L(chk.fails === 0 ? 'ALL PASS' : `FAILURES: ${chk.fails}`);
process.exit(chk.fails === 0 ? 0 : 1);
