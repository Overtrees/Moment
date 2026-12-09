// 专用探针：状态污染恢复（毒化电池）——localStorage /
// IndexedDB 存量被写坏、旧形态残留、值类型错乱时，应用
// 仍能启动恢复、不 trap、不丢可恢复数据。
//
// 一致」；当时判据未定案（只留下要点：深色 + 种子已迁
// 移态 + 断言无 ERR 行）而搁置。本探针把判据定案如下
// matchMedia dark 命中（判据要点之一）。
// 点 children 为对象。判据（用户口径）：单篇坏
// 本探针如实判红、不放宽判据；S8 的失败态是设计口
// 血统改判（2026-12-09 demo_mix 种子追加，用户裁定种
// 子 6→7）：存量非空库冷启幂等追加 demo_mix 一篇且列
// 表置首，loaded 篇数仍记追加前存量；tap 坐标旧口径
// 在开屏退场前取、被追加篇顶移失效（24 红）——改开屏
// 后新鲜取坐标 + 滚入视口 + 命中守卫，断言不变。
// 用法：node probe_state_resilience.mjs [distDir]
import { webkit} from 'playwright-core';
import path from 'node:path';
import { fileURLToPath} from 'node:url';
import { L, makeChecker, distArg, persistentPage, readDiag as harnessReadDiag, serveDist, sleep, waitDiag as harnessWaitDiag, waitSplash } from './lib/harness.mjs';

const root = path.dirname(fileURLToPath(import.meta.url));
const distDir = distArg();
const PORT = 8173;
const BASE = `http://localhost:${PORT}/`;
const { ok, done } = makeChecker();

// ── 种子：已迁移态存量（原生形）──────────────────────
const iso = (msAgo) => new Date(Date.now() - msAgo).toISOString();
const DAY = 86_400_000;
function goodStock() {
return {
version: 2,
memos: [
{
id: 'res_alpha', title: '韧性甲篇', pinned: false,
createdAt: iso(1 * DAY), updatedAt: iso(1 * DAY),
doc: [{ type: 'paragraph', id: 'ra1', children: [{ text: 'RESILIENCE-ALPHA 甲篇正文'}]}],
},
{
id: 'res_beta', title: '韧性乙篇', pinned: false,
createdAt: iso(2 * DAY), updatedAt: iso(2 * DAY),
doc: [{ type: 'paragraph', id: 'rb1', children: [{ text: 'RESILIENCE-BETA 乙篇正文'}]}],
},
{
id: 'res_gamma', title: '韧性丙篇', pinned: false,
createdAt: iso(3 * DAY), updatedAt: iso(3 * DAY),
doc: [{ type: 'paragraph', id: 'rg1', children: [{ text: 'RESILIENCE-GAMMA 丙篇正文'}]}],
},
],
};
}
const MANIFEST = '{"version":1,"attachments":{}}';

// ── 静态服务 + 可变种子页 ─────────────────────────────
let currentSeed = { ls: {}, memosJson: '', manifestRaw: MANIFEST};
const seedHtml = () => `<!doctype html><meta charset="utf-8"><script>
const LS = ${JSON.stringify(currentSeed.ls)};
for (const k of Object.keys(LS)) localStorage.setItem(k, LS[k]);
// PW WebKit 无 navigator.storage：钉 idb 避开 dual→OPFS
// getDirectory TypeError 被记成 ERR 的环境通道噪声。
localStorage.setItem('moment_backend_v1', 'idb');
const memos = ${JSON.stringify(currentSeed.memosJson)};
const manifest = ${JSON.stringify(currentSeed.manifestRaw)};
const req = indexedDB.open('moment-web', 1);
req.onupgradeneeded = () => { const db = req.result; db.createObjectStore('kv'); db.createObjectStore('attachments');};
req.onsuccess = () => {
const db = req.result;
const tx = db.transaction('kv', 'readwrite');
tx.objectStore('kv').put(memos, 'memos_json');
tx.objectStore('kv').put(manifest, 'manifest_raw');
tx.oncomplete = () => location.replace('/');
};
</script>seeding`;
const { server } = await serveDist({ port: PORT, dist: distDir, routes: { '/__seed.html': () => ['text/html', seedHtml()] } });

// error 级行判读（diag::line_level 同口径）
const isErrLine = (l) => l.includes('] ERR ') || l.includes('] PANIC ') || /\[\d{2}:\d{2}:\d{2} E\]/.test(l);

// 一次完整 boot：新 profile（隔离污染）→ 种子页 → 应用。
async function boot(seed) {
currentSeed = seed;
const { ctx, page } = await persistentPage(webkit, 'resil-');
const pageErrors = [];
page.on('pageerror', (e) => pageErrors.push(String(e)));
// 救援快照写入录制（外壳经 localStorage.setItem 写
// moment_rescue_log_v1；应用 init 的 drain 会删键，
// 事后读键必竞态——录制写入流本身）。
await ctx.addInitScript(() => {
localStorage.setItem('moment_diag_trace_v1', '1'); // Diag trace 档：page enter 为流水行
window.__rescueWrites = [];
const orig = Storage.prototype.setItem;
Storage.prototype.setItem = function (k, v) {
if (k === 'moment_rescue_log_v1') {
try { window.__rescueWrites.push(String(v));} catch (e) {}
}
return orig.apply(this, arguments);
};
});
const bootStart = Date.now();
await page.goto(BASE + '__seed.html', { waitUntil: 'load'}).catch(() => {});
const readDiag = () => harnessReadDiag(page, { split: true });
const waitDiag = (pred, timeout = 15000) => harnessWaitDiag(page, pred, { timeout, split: true });
const lines = await waitDiag((ls) => ls.some((l) => l.includes('persisted state applied') || l.includes('persisted memos_json parse err')), 15000);
const bodyText = await page.evaluate(() => document.body.innerText).catch(() => '');
return { ctx, page, pageErrors, lines, bodyText, readDiag, waitDiag, bootStart};
}

// R4/R5 共用核验（无 trap + 存活证据）。Diag 行现读
// 新鲜集（不用 boot 时的旧快照——tap 后新行入环，旧快
// 照会漏检 tap 期的 ERR/PANIC）。
async function checkAlive(tag, b) {
const { page, pageErrors, bootStart} = b;
const lines = await b.readDiag();
ok(`${tag} 无 error 级 Diag 行`,!lines.some(isErrLine), lines.filter(isErrLine).join(' | ').slice(0, 160));
ok(`${tag} 无 PANIC 行`,!lines.some((l) => l.includes('PANIC')), lines.filter((l) => l.includes('PANIC')).join(' | ').slice(0, 160));
ok(`${tag} moment_panic_v1 为空`,!(await page.evaluate(() => localStorage.getItem('moment_panic_v1')).catch(() => '?')));
ok(`${tag} 无 unreachable pageerror`,!pageErrors.some((e) => /unreachable|RuntimeError/i.test(e)), pageErrors.slice(0, 2).join(' | ').slice(0, 160));
// boot_ok：init 后 2s 存活闭包写，轮询等新鲜值
let bootOkFresh = false;
for (let i = 0; i < 14 &&!bootOkFresh; i++) {
const v = await page.evaluate(() => localStorage.getItem('moment_boot_ok')).catch(() => null);
try { bootOkFresh =!!v && JSON.parse(v).t >= bootStart - 1000;} catch { bootOkFresh = false;}
if (!bootOkFresh) await sleep(500);
}
ok(`${tag} moment_boot_ok 本轮刷新`, bootOkFresh);
const writes = await page.evaluate(() => window.__rescueWrites || []).catch(() => []);
const snapOk = writes.some((w) => {
try {
const a = JSON.parse(w);
return Array.isArray(a) && a.some((e) => e && e.kind === 'snapshot' && Date.parse(e.t) >= bootStart - 1000);
} catch { return false;}
});
ok(`${tag} 救援快照本轮写出`, snapOk, `writes=${writes.length}`);
const dark = await page.evaluate(() => window.matchMedia('(prefers-color-scheme: dark)').matches).catch(() => false);
ok(`${tag} 深色口径在场（matchMedia dark）`, dark === true);
}

// 按标题取卡 tap 坐标：开屏退场后新鲜取、滚入视口中
// 央、落点顶层元素须在目标卡内（坐标失效返回 null）。
async function tapPoint(page, title) {
await waitSplash(page, { staticEl: true });
return page.evaluate(async (t) => {
const els = [...document.querySelectorAll('.img-card,.list-item')];
const el = els.find((e) => e.innerText && e.innerText.includes(t));
if (!el) return null;
el.scrollIntoView({ block: 'center' });
await new Promise((r) => setTimeout(r, 300));
const r = el.getBoundingClientRect();
const x = r.x + r.width / 2;
const y = r.y + Math.min(r.height / 2, 40);
const hit = document.elementFromPoint(x, y);
if (!hit || !el.contains(hit)) return null;
return { x, y };
}, title).catch(() => null);
}

// R 组主核验（恢复组）：加载成功 + 好篇可见 + 可打开
async function checkRecovered(tag, b, { expectMemos = 3, tapTitle = '韧性甲篇', tapId = 'res_alpha'} = {}) {
const { page, lines, bodyText} = b;
ok(`${tag} loaded persisted memos=${expectMemos}`, lines.some((l) => l.includes(`loaded persisted memos=${expectMemos}`)), lines.filter((l) => l.includes('loaded persisted')).join(' | ').slice(0, 120));
ok(`${tag} persisted state applied`, lines.some((l) => l.includes('persisted state applied')));
ok(`${tag} 无 parse err`,!lines.some((l) => l.includes('persisted memos_json parse err')));
ok(`${tag} 无 load-error`,!lines.some((l) => l.includes('load-error')));
ok(`${tag} 页面无「备忘加载失败」`,!bodyText.includes('备忘加载失败'));
for (const t of ['韧性甲篇', '韧性乙篇', '韧性丙篇']) {
ok(`${tag} 列表可见「${t}」`, bodyText.includes(t));
}
// 真实 tap 打开首篇（按标题锁定，避新建行误 tap；
// 坐标开屏后新鲜取，见 tapPoint 血统注）
const pt = await tapPoint(page, tapTitle);
ok(`${tag} 「${tapTitle}」卡可定位`,!!pt);
if (pt) {
const off = (await b.readDiag()).length;
if (page.touchscreen) await page.touchscreen.tap(pt.x, pt.y); else await page.mouse.click(pt.x, pt.y);
const ls2 = await b.waitDiag((ls) => ls.slice(off).some((l) => l.includes('EDIT page enter')), 9000);
ok(`${tag} tap 后 EDIT page enter`, ls2.slice(off).some((l) => l.includes('EDIT page enter')));
ok(`${tag} 打开身份 = ${tapId}`, ls2.slice(off).some((l) => l.includes(`EDIT open memo=${tapId}`)));
// 不用 page.goBack() 回列表：应用内导航不落浏览器
// 历史，goBack 会退出应用到不透明源（evaluate 抛
// SecurityError、localStorage 不可读）——存活证据
// 在编辑页内直接验（同源同应用，口径不变）。
}
await checkAlive(tag, b);
}

const readPersisted = (page) => page.evaluate(() => new Promise((resolve) => {
// 组装读（IDB 分条合流适配，只换读取通道、断言不变）：
// memos_json 在则直用（S8 全损保全即此路：不可解析旧形不
// 被迁移、逐字保留）；否则 backup_meta + memos_order +
// memos 店组装回全量 JSON（S6 收敛核验走此路）。
const req = indexedDB.open('moment-web');
req.onsuccess = () => {
const db = req.result;
const getKv = (k) => new Promise((r2) => { const g = db.transaction('kv', 'readonly').objectStore('kv').get(k); g.onsuccess = () => r2(g.result); g.onerror = () => r2(undefined); });
(async () => {
const legacy = await getKv('memos_json');
if (legacy !== undefined) { resolve(legacy); return; }
const meta = await getKv('backup_meta');
if (!meta) { resolve(''); return; }
const order = JSON.parse((await getKv('memos_order')) || '[]');
const [vals, ks] = await Promise.all([
new Promise((r2) => { const g = db.transaction('memos', 'readonly').objectStore('memos').getAll(); g.onsuccess = () => r2(g.result || []); g.onerror = () => r2([]); }),
new Promise((r2) => { const g = db.transaction('memos', 'readonly').objectStore('memos').getAllKeys(); g.onsuccess = () => r2(g.result || []); g.onerror = () => r2([]); }),
]);
const byId = new Map(ks.map((k, i) => [String(k), vals[i]]));
const root = JSON.parse(meta);
root.memos = order.map((id) => byId.get(String(id))).filter((v) => v !== undefined).map((v) => JSON.parse(v));
resolve(JSON.stringify(root));
})().catch(() => resolve(''));
};
req.onerror = () => resolve('');
})).catch(() => '');

const seedOf = (ls, stock) => ({ ls, memosJson: typeof stock === 'string'? stock: JSON.stringify(stock), manifestRaw: MANIFEST});

// ── S0 基线无污染 ────────────────────────────────────
{
  const b = await boot(seedOf({}, goodStock()));
  await checkRecovered('S0', b);
  await b.ctx.close();
}

// ── S1 Diag 缓冲非 JSON ──────────────────────────────
{
  const b = await boot(seedOf({ moment_diag_v1: 'not-json{{{garbage' }, goodStock()));
  await checkRecovered('S1', b);
  const raw = await b.page.evaluate(() => localStorage.getItem('moment_diag_v1') || '').catch(() => '');
  let valid = false;
  try { valid = Array.isArray(JSON.parse(raw)); } catch { valid = false; }
  ok('S1 Diag 缓冲已被重写为合法 JSON 数组', valid);
  await b.ctx.close();
}

// ── S2 Diag 缓冲截断 JSON ────────────────────────────
{
  const b = await boot(seedOf({ moment_diag_v1: '["[10:00:00] APP start", "[10:00:0' }, goodStock()));
  await checkRecovered('S2', b);
  await b.ctx.close();
}

// ── S3 Diag 周边键垃圾 ───────────────────────────────
{
  const b = await boot(seedOf({
    moment_diag_archives_v1: '{"oops":1}',
    moment_diag_day_v1: 'garbage-day-xx',
    moment_diag_level_v1: 'ultra-max',
    moment_diag_autodel_v1: 'yes-please',
    moment_diag_v1: JSON.stringify(['[09:00:00] APP start (stale)']),
  }, goodStock()));
  await checkRecovered('S3', b);
  await b.ctx.close();
}

// ── S4 外壳暂存键垃圾 ────────────────────────────────
{
  const b = await boot(seedOf({
    moment_swupd_pending_v1: '][bad-json',
    moment_rescue_log_v1: '42',
    moment_panic_v1: '[123,45]',
  }, goodStock()));
  await checkRecovered('S4', b);
  ok('S4 swupd_pending 键已清', !(await b.page.evaluate(() => localStorage.getItem('moment_swupd_pending_v1')).catch(() => '?')));
  ok('S4 panic 键已清', !(await b.page.evaluate(() => localStorage.getItem('moment_panic_v1')).catch(() => '?')));
  await b.ctx.close();
}

// ── S5 偏好键垃圾组 ──────────────────────────────────
{
  const b = await boot(seedOf({
    moment_lang: 'xx-YY',
    'moment_pack_xx-YY': 'broken{pack',
    moment_imgsize_v1: '[1,2',
    moment_backup_history: '{"bad"',
    moment_pending_input_v1: 'zzz-not-a-map',
    memos_slash_recent_v1: '{"a":1}',
    sj_fontsize: 'huge',
    sj_editor_independent_scroll: 'banana',
    weather_cache: '{"v":999}',
    moment_hint_editor_v1: 'garbage',
  }, goodStock()));
  await checkRecovered('S5', b);
  await b.ctx.close();
}

// ── S6 备忘旧形字段混入（迁移通道兜底面）────────────
{
  const stock = goodStock();
  stock.memos[1] = {
    id: 123456,
    title: 777,
    pinned: 'yes',
    deletedAt: 'junk-string',
    createdAt: Date.now() - 2 * DAY,
    updatedAt: Date.now() - 2 * DAY,
    doc: [{ type: 'paragraph', id: 'rb1', children: [{ text: 'RESILIENCE-BETA 乙篇正文' }] }],
  };
  const b = await boot(seedOf({}, stock));
  const { lines, bodyText } = b;
  ok('S6 loaded persisted memos=3', lines.some((l) => l.includes('loaded persisted memos=3')));
  ok('S6 persisted state applied', lines.some((l) => l.includes('persisted state applied')));
  ok('S6 无 load-error / 页面无加载失败', !lines.some((l) => l.includes('load-error')) && !bodyText.includes('备忘加载失败'));
  const mig = lines.find((l) => l.includes('MIGRATE d3'));
  ok('S6 MIGRATE d3 行在场', !!mig, mig || '');
  if (mig) {
    const s = {};
    for (const mm of mig.matchAll(/([a-z_]+)=(\d+)/g)) s[mm[1]] = Number(mm[2]);
    ok('S6 归一覆盖数字 id / 毫秒戳 / 标量错类型', (s.num_id || 0) >= 1 && (s.millis_ts || 0) >= 2 && (s.fields_norm || 0) >= 2,
      `num_id=${s.num_id} millis_ts=${s.millis_ts} fields_norm=${s.fields_norm}`);
  }
  ok('S6 乙篇正文标记可见（title 被剔除后正文兜底）', bodyText.includes('RESILIENCE-BETA'));
  ok('S6 甲/丙篇可见', bodyText.includes('韧性甲篇') && bodyText.includes('韧性丙篇'));
  const persisted = await readPersisted(b.page);
  let conv = false;
  try {
    const v = JSON.parse(persisted);
    const beta = v.memos.find((m) => String(m.id) === '123456');
    conv = !!beta && typeof beta.id === 'string' && typeof beta.createdAt === 'string';
  } catch { conv = false; }
  ok('S6 写回后乙篇 id/时间戳已收敛为字符串', conv);
  await checkAlive('S6', b);
  await b.ctx.close();
}

// ── S7 单篇坏行组（逐子场景；判据见文件头）──────────
const s7variants = [
  ['S7a 非对象条目', (stock) => { stock.memos.splice(1, 0, 'garbage-row'); }],
  ['S7b doc 为字符串', (stock) => { stock.memos[1].doc = 'not-an-array'; }],
  ['S7c createdAt 为布尔', (stock) => { stock.memos[1].createdAt = true; }],
  ['S7d 缺 id', (stock) => { delete stock.memos[1].id; }],
  ['S7e children 为对象', (stock) => { stock.memos[1].doc = [{ type: 'paragraph', id: 'rb1', children: { text: 'x' } }]; }],
];
for (const [name, mutate] of s7variants) {
  const stock = goodStock();
  mutate(stock);
  const b = await boot(seedOf({}, stock));
  const { page, lines, bodyText } = b;
  ok(`${name} 无 load-error 行`, !lines.some((l) => l.includes('load-error')));
  ok(`${name} 页面无「备忘加载失败」`, !bodyText.includes('备忘加载失败'));
  ok(`${name} 好篇甲/丙可见`, bodyText.includes('韧性甲篇') && bodyText.includes('韧性丙篇'));
  const pt = await tapPoint(page, '韧性甲篇');
  ok(`${name} 好篇卡可定位`, !!pt);
  if (pt) {
    const off = (await b.readDiag()).length;
    if (page.touchscreen) await page.touchscreen.tap(pt.x, pt.y); else await page.mouse.click(pt.x, pt.y);
    const ls2 = await b.waitDiag((ls) => ls.slice(off).some((l) => l.includes('EDIT page enter')), 9000);
    ok(`${name} tap 好篇 EDIT page enter`, ls2.slice(off).some((l) => l.includes('EDIT page enter')));
    ok(`${name} 打开身份 = res_alpha`, ls2.slice(off).some((l) => l.includes('EDIT open memo=res_alpha')));
    // 不 goBack（退出应用落不透明源，见 checkRecovered 注）。
  }
  await checkAlive(name, b);
  await b.ctx.close();
}

// ── S8 全损保全组（设计失败态；断言保全而非恢复）────
const s8variants = [
  ['S8a memos_json 非 JSON', 'TOTALLY-NOT-JSON{{{'],
  ['S8b memos_json 根为数组', '[]'],
];
for (const [name, rawStock] of s8variants) {
  const b = await boot(seedOf({}, rawStock));
  const { page, lines, bodyText } = b;
  ok(`${name} 失败态呈现（页面有「备忘加载失败」）`, bodyText.includes('备忘加载失败'));
  ok(`${name} Diag 有 parse err 行`, lines.some((l) => l.includes('persisted memos_json parse err')),
    lines.filter((l) => l.includes('parse')).join(' | ').slice(0, 140));
  ok(`${name} Diag 有 load-error 空态行`, lines.some((l) => l.includes('load-error')));
  const after = await readPersisted(page);
  ok(`${name} IDB memos_json 逐字未动（不丢弃不覆盖）`, after === rawStock, `len ${after.length} vs ${rawStock.length}`);
  await checkAlive(name, b);
  await b.ctx.close();
}

// ── S9 manifest_raw 垃圾串 ───────────────────────────
{
  currentSeed = { ls: {}, memosJson: JSON.stringify(goodStock()), manifestRaw: 'garbage{{{manifest' };
  const b = await boot(currentSeed);
  await checkRecovered('S9', b);
  await b.ctx.close();
}

server.close();
done('ALL PASS', (f) => `FAILED ${f}`);
