// 专用探针：新版「备忘加载失败」故障（2026-11-24 生产
// 故障，57f59539a3）回归锁。
// 故障形态（用户真机诊断 proven）：盘上 memos_json 仍含旧
// 形值（数字 id / 毫秒数值时间戳）时，新构建启动落
// 血统改判（2026-12-09 demo_mix 种子追加，用户裁定种
// 子 6→7）：夹具存量冷启幂等追加 demo_mix 一篇（时间
// 戳取追加时刻、列表置首）。boot1 loaded/MIGRATE 篇数
// 记追加前存量（6），盘上收敛集 = 夹具集 + demo_mix，
// boot2 loaded = 夹具 + 1；tap 坐标须在开屏退场、追加
// 篇入列落定后新鲜取（旧坐标被置首的追加篇顶移）。
// 用法：node probe_load_stock.mjs [distDir]
import { webkit } from 'playwright-core';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { L, makeChecker, distArg, persistentPage, readDiag as harnessReadDiag, serveDist, sleep, waitDiag as harnessWaitDiag, waitSplash } from './lib/harness.mjs';

const root = path.dirname(fileURLToPath(import.meta.url));
const distDir = distArg();
const FIXTURE = fs.readFileSync(path.join(root, 'fixtures', 'stock_oldform_persisted.json'), 'utf8');
const MANIFEST = '{"version":1,"attachments":{}}';
const PORT = 8159;
const BASE = `http://localhost:${PORT}/`;
const { ok, done } = makeChecker();

// MIGRATE 摘要现行键集（core::migrate summary() 口径，
// 2026-11-25）：断言按键存在性/键值、不锁全串顺序。
const MIGRATE_KEYS = ['memos', 'nodes', 'num_id', 'millis_ts', 'fileid_move', 'fileid_clear',
  'gal_str', 'gal_kids', 'gal_rm', 'gal_drop', 'level_move', 'level_clear',
  'checked_move', 'checked_clear', 'music', 'code', 'strike',
  'callout_move', 'callout_clear', 'mform', 'mdrop', 'mfield', 'fields_norm', 'layout_norm', 'quarantined', 'changed'];
const parseSummary = (line) => {
  const m = {};
  for (const mm of String(line || '').matchAll(/([a-z_]+)=(\d+)/g)) m[mm[1]] = Number(mm[2]);
  return m;
};

const SEED_HTML = `<!doctype html><meta charset="utf-8"><script>
// PW WebKit 无 navigator.storage：钉 idb 避开 dual→OPFS getDirectory 环境通道噪声。
localStorage.setItem('moment_backend_v1', 'idb');
localStorage.setItem('moment_stock_mig_v1', '1');
const memos = ${JSON.stringify(FIXTURE)};
const manifest = ${JSON.stringify(MANIFEST)};
const req = indexedDB.open('moment-web', 1);
req.onupgradeneeded = () => { const db = req.result; db.createObjectStore('kv'); db.createObjectStore('attachments'); };
req.onsuccess = () => {
  const db = req.result;
  const tx = db.transaction('kv', 'readwrite');
  tx.objectStore('kv').put(memos, 'memos_json');
  tx.objectStore('kv').put(manifest, 'manifest_raw');
  tx.oncomplete = () => location.replace('/');
};
</script>seeding`;
const { server } = await serveDist({ port: PORT, dist: distDir, routes: { '/__seed.html': SEED_HTML } });

const { ctx, page } = await persistentPage(webkit, 'loadstock-', { trace: true }); // Diag trace 档：page enter 流水行
const readDiag = () => harnessReadDiag(page, { split: true });
const waitDiag = (pred, timeout = 12000) => harnessWaitDiag(page, pred, { timeout, step: 600, split: true });
// 盘上存量读回（分条存储形态 IDB v2）：kv 的 backup_meta
// 信封 + memos_order 顺序 + memos 店逐篇条目，在探针侧组
// 装回全量 JSON 再断言（应用侧 load_state 同口径）。旧全
// 量键 memos_json 在拆条迁移后应已删除，组装读不到信封
const readPersisted = () => page.evaluate(() => new Promise((resolve) => {
  const req = indexedDB.open('moment-web');
  req.onsuccess = () => {
    const db = req.result;
    try {
      const tx = db.transaction(['kv', 'memos'], 'readonly');
      const getKv = (key) => new Promise((r2) => { const g = tx.objectStore('kv').get(key); g.onsuccess = () => r2(g.result); g.onerror = () => r2(undefined); });
      const getAll = new Promise((r2) => { const g = tx.objectStore('memos').getAll(); g.onsuccess = () => r2(g.result || []); g.onerror = () => r2([]); });
      const getKeys = new Promise((r2) => { const g = tx.objectStore('memos').getAllKeys(); g.onsuccess = () => r2(g.result || []); g.onerror = () => r2([]); });
      Promise.all([getKv('backup_meta'), getKv('memos_order'), getAll, getKeys]).then(([meta, orderRaw, vals, ks]) => {
        if (!meta) { resolve(''); return; }
        const order = JSON.parse(orderRaw || '[]');
        const byId = new Map(ks.map((k, i) => [String(k), vals[i]]));
        const root = JSON.parse(meta);
        root.memos = order.map((id) => byId.get(String(id))).filter((v) => v !== undefined).map((v) => JSON.parse(v));
        resolve(JSON.stringify(root));
      }).catch(() => resolve(''));
    } catch { resolve(''); }
  };
  req.onerror = () => resolve('');
})).catch(() => '');

// ── boot1：标记已置位 + 旧形存量 ─────────────────────
await page.goto(BASE + '__seed.html', { waitUntil: 'load' }).catch(() => {});
// 等待窗 45s 有界（2026-12-28 L1 红定因：verify_live 并行
// 抢 CPU 时 15s 窗内 boot 未落定、切段读到上一轮行判红，
// 产品链串行复跑全绿；条件等待认 loaded+applied 双行落定，
// 不睡后断言、不放宽期望值）。
let lines = await waitDiag((ls) => ls.some((l) => l.includes('parse err'))
  || (ls.some((l) => l.includes('loaded persisted memos=')) && ls.some((l) => l.includes('persisted state applied'))), 45000);
ok('boot1 loaded persisted memos=6', lines.some((l) => l.includes('loaded persisted memos=6')));
ok('boot1 persisted state applied', lines.some((l) => l.includes('persisted state applied')));
ok('boot1 无 parse err', !lines.some((l) => l.includes('persisted memos_json parse err')));
ok('boot1 无 load-error', !lines.some((l) => l.includes('load-error')));
const mig = lines.find((l) => l.includes('MIGRATE d3 memos='));
ok('boot1 MIGRATE d3 在场（标记已置位仍归一）', !!mig, mig || '');
if (mig) {
  const s = parseSummary(mig);
  const missing = MIGRATE_KEYS.filter((k) => !(k in s));
  ok('boot1 MIGRATE 摘要键集与现行口径一致（全键在场、不锁键序）', missing.length === 0, missing.length ? `缺键 ${missing.join(',')}` : '');
  ok('boot1 归一覆盖数字 id 与毫秒时间戳', (s.num_id || 0) >= 1 && (s.millis_ts || 0) >= 12, `num_id=${s.num_id} millis_ts=${s.millis_ts}`);
}
const bodyText = await page.evaluate(() => document.body.innerText).catch(() => '');
ok('boot1 页面无「备忘加载失败」', !bodyText.includes('笔记加载失败'));
ok('boot1 无 PANIC / ERR 行', !lines.some((l) => l.includes('PANIC') || l.includes('] ERR ')), lines.filter((l) => l.includes('PANIC') || l.includes('] ERR ')).join(' | ').slice(0, 160));
ok('boot1 moment_panic_v1 为空', !(await page.evaluate(() => localStorage.getItem('moment_panic_v1')).catch(() => '?')));

// ── 收敛写回：盘上 memos_json 全部字符串形 ───────────
const persisted = await readPersisted();
const fixtureIds = JSON.parse(FIXTURE).memos.map((m) => String(m.id));
let converged = false;
try {
  const v = JSON.parse(persisted);
  converged = Array.isArray(v.memos)
    && JSON.stringify(v.memos.map((m) => String(m.id)).sort())
      === JSON.stringify([...fixtureIds, 'demo_mix', 'demo_studio'].sort())
    && v.memos.every((m) =>
      typeof m.id === 'string' && typeof m.createdAt === 'string' && typeof m.updatedAt === 'string');
} catch { converged = false; }
ok('boot1 后盘上存量已收敛（id/时间戳全字符串、篇集 = 夹具 + demo_mix 追加篇）', converged);

// ── boot1 可用性：真实 tap 夹具卡进编辑器 ────────────
// 定位按标题文本锁定 demo_exhibit 卡并核身份（列表首个
// .list-item 是新建行，笼统选首卡会误 tap 新建——实测教
// 训；开篇后以 Diag 的 EDIT open memo=demo_exhibit 复核）。
// 开屏就绪门 + 展开落定后再取坐标（splash 覆层吞 tap、
// 追加篇置首顶移旧坐标，均为存量红因）。
await waitSplash(page, { staticEl: true });
await page.evaluate(() => {
  document.querySelectorAll('.card-expand-wrapper .expand-btn').forEach((b) => {
    if (b.innerText && b.innerText.includes('展开')) b.click();
  });
});
await sleep(600);
const pt = await page.evaluate(async () => {
  const els = [...document.querySelectorAll('.img-card, .list-item')];
  const el = els.find((e) => e.innerText && e.innerText.includes('周末看展记录'));
  if (!el) return null;
  el.scrollIntoView({ block: 'center' });
  await new Promise((r) => setTimeout(r, 300));
  const r = el.getBoundingClientRect();
  const x = r.x + r.width / 2;
  const y = r.y + Math.min(r.height / 2, 40);
  // 命中守卫：落点顶层元素须在目标卡内，否则坐标已失效。
  const hit = document.elementFromPoint(x, y);
  if (!hit || !el.contains(hit)) return null;
  return { x, y };
});
ok('boot1 demo_exhibit 卡可定位', !!pt);
if (pt) {
  const off = (await readDiag()).length;
  if (page.touchscreen) await page.touchscreen.tap(pt.x, pt.y); else await page.mouse.click(pt.x, pt.y);
  lines = await waitDiag((ls) => ls.slice(off).some((l) => l.includes('EDIT page enter')), 9000);
  ok('boot1 tap 后 EDIT page enter 出现', lines.slice(off).some((l) => l.includes('EDIT page enter')));
  ok('boot1 打开的是 demo_exhibit', lines.slice(off).some((l) => l.includes('EDIT open memo=demo_exhibit')));
  await page.goBack().catch(() => {});
  await sleep(800);
}

// ── boot2：收敛后重载（标记仍在）幂等 ────────────────
// 分段按最后一个 APP start 切（Diag 为 300 行环形存储，
// 下标偏移分段在环旋转时会把上一轮的行切进本段——量测
// 伪影，禁用；本轮行恒为最新、旋转只丢最旧行）。
await page.goto(BASE, { waitUntil: 'load' }).catch(() => {});
lines = await waitDiag((ls) => {
  const starts = ls.map((l, i) => (l.includes('APP start') ? i : -1)).filter((i) => i >= 0);
  if (starts.length < 2) return false;
  const seg = ls.slice(starts[starts.length - 1]);
  return seg.some((l) => l.includes('parse err'))
    || (seg.some((l) => l.includes('loaded persisted memos=')) && seg.some((l) => l.includes('persisted state applied')));
}, 45000);
const startIdx = lines.map((l, i) => (l.includes('APP start') ? i : -1)).filter((i) => i >= 0);
const seg2 = lines.slice(startIdx[startIdx.length - 1] ?? 0);
ok(`boot2 loaded persisted memos=${fixtureIds.length + 2}（追加已落盘、不重追加）`,
  seg2.some((l) => l.includes(`loaded persisted memos=${fixtureIds.length + 2}`)),
  seg2.filter((l) => l.includes('loaded persisted')).join(' | '));
ok('boot2 persisted state applied', seg2.some((l) => l.includes('persisted state applied')));
ok('boot2 无 parse err', !seg2.some((l) => l.includes('persisted memos_json parse err')));
ok('boot2 无 load-error', !seg2.some((l) => l.includes('load-error')));
ok('boot2 不再产生 MIGRATE 行（已收敛）', !seg2.some((l) => l.includes('MIGRATE d3')), seg2.find((l) => l.includes('MIGRATE d3')) || '');
ok('boot2 无 PANIC / ERR 行', !seg2.some((l) => l.includes('PANIC') || l.includes('] ERR ')), seg2.filter((l) => l.includes('PANIC') || l.includes('] ERR ')).join(' | ').slice(0, 160));
ok('boot2 moment_panic_v1 为空', !(await page.evaluate(() => localStorage.getItem('moment_panic_v1')).catch(() => '?')));

await ctx.close();
server.close();
done('ALL PASS', (f) => `FAILED ${f}`);
