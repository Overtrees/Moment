// 专用探针：种子置顶改指使用指南（pin-guide）回归锁。
// 种子层：demo_guide「使用指南」改为种子置顶篇，原种子
// 置顶 demo_home「装修踩坑清单」改为不置顶。存量层：种子
// 只在首启写入、用户存量早已落盘，加载期 seed_pin_swap
// pinned 并写回收敛 + Diag 行；用户已自行改过置顶或任一
// 在 pin 互换之前把未被用户动过的存量 guide 原地刷新
// （完整性断言）、boot2 幂等不再互换；C 用户已自行取消
// 用法：node probe_pin_guide.mjs [distDir]
import { webkit } from 'playwright-core';
import { makeChecker } from './lib/harness.mjs';
import { enableTruth, readTruth } from './lib/truth.mjs';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import { fileURLToPath } from 'node:url';

const root = path.dirname(fileURLToPath(import.meta.url));
let distDir = path.join(root, '..', 'rust', 'apps', 'web', 'dist');
if (process.argv[2] && !process.argv[2].startsWith('http')) {
  distDir = path.resolve(process.argv[2]);
}
const FIXTURE = fs.readFileSync(path.join(root, 'fixtures', 'stock_seed_oldpin_persisted.json'), 'utf8');
const MANIFEST = '{"version":1,"attachments":{}}';
const PORT = 8167;
const BASE = `http://localhost:${PORT}/`;

const chk = makeChecker();
const ok = chk.ok;
const L = chk.L;

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

const MIME = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json', '.png': 'image/png', '.css': 'text/css' };
let currentFixture = null;
const SEED_HTML = `<!doctype html><meta charset="utf-8"><script>
fetch('/__fixture.json').then((r) => r.text()).then((memos) => {
  const req = indexedDB.open('moment-web', 1);
  req.onupgradeneeded = () => { const db = req.result; db.createObjectStore('kv'); db.createObjectStore('attachments'); };
  req.onsuccess = () => {
    const db = req.result;
    const tx = db.transaction('kv', 'readwrite');
    tx.objectStore('kv').put(memos, 'memos_json');
    tx.objectStore('kv').put(${JSON.stringify(MANIFEST)}, 'manifest_raw');
    tx.oncomplete = () => location.replace('/');
  };
});
</script>seeding`;
const server = http.createServer((req, res) => {
  let p = decodeURIComponent(new URL(req.url, 'http://x').pathname);
  res.setHeader('Cross-Origin-Opener-Policy', 'same-origin');
  res.setHeader('Cross-Origin-Embedder-Policy', 'require-corp');
  res.setHeader('Cross-Origin-Resource-Policy', 'same-origin');
  res.setHeader('Cache-Control', 'no-store');
  if (p === '/__seed.html') { res.writeHead(200, { 'Content-Type': 'text/html' }); res.end(SEED_HTML); return; }
  if (p === '/__fixture.json') { res.writeHead(200, { 'Content-Type': 'application/json' }); res.end(currentFixture || '{}'); return; }
  if (p === '/') p = '/index.html';
  const fp = path.join(distDir, p);
  if (!fp.startsWith(distDir) || !fs.existsSync(fp) || fs.statSync(fp).isDirectory()) { res.writeHead(404); res.end('nf'); return; }
  res.writeHead(200, { 'Content-Type': MIME[path.extname(fp)] || 'application/octet-stream' });
  fs.createReadStream(fp).pipe(res);
});
await new Promise((r) => server.listen(PORT, r));

const newCtx = async () => {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'pinguide-'));
  const ctx = await webkit.launchPersistentContext(dir, {
    viewport: { width: 393, height: 852 },
    colorScheme: 'dark',
    hasTouch: true,
    userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Mobile/15E148 Safari/604.1',
  });
  await enableTruth(ctx);
  const page = ctx.pages()[0] || (await ctx.newPage());
  return { ctx, page };
};
const readDiag = async (page) => page.evaluate(() => localStorage.getItem('moment_diag_v1') || '').then((s) => {
  try { const v = JSON.parse(s); return Array.isArray(v) ? v : String(s).split('\n'); } catch { return String(s).split('\n'); }
}).catch(() => []);
const waitDiag = async (page, pred, timeout = 15000) => {
  const t0 = Date.now();
  let lines = [];
  while (Date.now() - t0 < timeout) {
    lines = await readDiag(page);
    if (pred(lines)) return lines;
    await sleep(600);
  }
  return lines;
};
// 落盘真值回读（__mnTruth）：返回形状同旧组装读
// （全量 BackupFile JSON 原文，无存量回 ''）。
const readPersisted = async (page) => (await readTruth(page))?.memos_json || '';
const readGroups = (page) => page.evaluate(() => [...document.querySelectorAll('.section-header')].map((h) => {
  const box = h.parentElement;
  return {
    label: h.innerText.trim(),
    titles: [...box.querySelectorAll('.item-title-text')].map((e) => e.innerText.trim()),
  };
})).catch(() => []);
const waitGroups = async (page, timeout = 15000) => {
  const t0 = Date.now();
  let groups = [];
  while (Date.now() - t0 < timeout) {
    groups = await readGroups(page);
    if (groups.length > 0) return groups;
    await sleep(500);
  }
  return groups;
};
// 规范化深比较（键序无关）：盘上重序列化与夹具原文键序
// 应同源，但比较口径不押在键序上。另把「值为 null 的键」
// 与「键缺席」视为等价：Node.meta 是 Option<Value>，种子
// 构造写的 Some(Null) 序列化为 "meta": null、解析回 None
const canon = (v) => {
  if (Array.isArray(v)) return v.map(canon);
  if (v && typeof v === 'object') {
    return Object.fromEntries(
      Object.keys(v).sort().filter((k) => v[k] !== null).map((k) => [k, canon(v[k])]),
    );
  }
  return v;
};
const deepEq = (a, b) => JSON.stringify(canon(a)) === JSON.stringify(canon(b));
const pinOf = (backup, id) => (backup.memos.find((m) => m.id === id) || {}).pinned;

// ── 场景 A：新种子首启（无存量） ─────────────────────
{
  const { ctx, page } = await newCtx();
  await page.goto(BASE, { waitUntil: 'load' }).catch(() => {});
  const groups = await waitGroups(page);
  const pinnedGroup = groups.find((g) => g.label === '置顶');
  ok('A 首启出现置顶组', !!pinnedGroup, JSON.stringify(groups.map((g) => g.label)));
  ok('A 置顶组含使用指南', !!pinnedGroup && pinnedGroup.titles.includes('使用指南'), pinnedGroup ? pinnedGroup.titles.join(',') : '');
  ok('A 置顶组不含装修踩坑清单', !!pinnedGroup && !pinnedGroup.titles.includes('装修踩坑清单'));
  ok('A 使用指南只在置顶组出现', groups.filter((g) => g.titles.includes('使用指南')).length === 1);
  ok('A 装修踩坑清单在普通组', groups.some((g) => g.label !== '置顶' && g.titles.includes('装修踩坑清单')));
  await ctx.close();
}

// ── 场景 B：旧存量启动 → 一次性互换 + 完整性 + 幂等 ──
{
  const { ctx, page } = await newCtx();
  currentFixture = FIXTURE;
  await page.goto(BASE + '__seed.html', { waitUntil: 'load' }).catch(() => {});
  let lines = await waitDiag(page, (ls) => ls.some((l) => l.includes('persisted state applied') || l.includes('parse err')));
  ok('B 存量加载成功', lines.some((l) => l.includes('loaded persisted memos=6')) && lines.some((l) => l.includes('persisted state applied')));
  ok('B Diag 指南刷新行在场（guide refresh 先行）', lines.some((l) => l.includes('seed guide text refreshed (recycle bin model)')), lines.filter((l) => l.includes('seed guide')).join(' | '));
  ok('B Diag 互换行在场', lines.some((l) => l.includes('seed pin retargeted: demo_guide pinned, demo_home unpinned')), lines.filter((l) => l.includes('seed pin')).join(' | '));
  ok('B 无 parse err / PANIC', !lines.some((l) => l.includes('parse err') || l.includes('PANIC')));
  const groups = await waitGroups(page);
  const pinnedGroup = groups.find((g) => g.label === '置顶');
  ok('B 置顶组为使用指南', !!pinnedGroup && pinnedGroup.titles.includes('使用指南') && !pinnedGroup.titles.includes('装修踩坑清单'), JSON.stringify(groups.map((g) => [g.label, g.titles])));
  const persisted = await readPersisted(page);
  let after = null;
  try { after = JSON.parse(persisted); } catch { after = null; }
  // 篇数：夹具 6 篇 + 存量追加 demo_mix/demo_studio
  // 两篇（seed_mix_append/seed_studio_append 一次性
  // 追加，2026-12-09/11 入种子集）= 8；追加篇在场
  // 且标题为种子标题，存量六篇完整性另行对账。
  const fixtureIds = new Set(JSON.parse(FIXTURE).memos.map((m) => m.id));
  const appended = !!after ? after.memos.filter((m) => !fixtureIds.has(m.id)) : [];
  ok('B 盘上可解析且篇数守恒', !!after && after.memos.length === 8
    && appended.length === 2
    && appended.some((m) => m.id === 'demo_mix' && m.title === '周末小旅行计划')
    && appended.some((m) => m.id === 'demo_studio'),
    `n=${after?.memos.length} appended=${appended.map((m) => m.id).join(',')}`);
  if (after) {
    ok('B 盘上 guide 已置顶 / home 已取消置顶', pinOf(after, 'demo_guide') === true && pinOf(after, 'demo_home') === false,
      `guide=${pinOf(after, 'demo_guide')} home=${pinOf(after, 'demo_home')}`);
    // 完整性：期望 = 夹具翻两处 pinned + guide 整 doc 换
    // 现行种子原形（小节 bold_p 段、正文段 bold、dg3
    // 新文案、dg6/dg13 MD 源码段）+ 信封盖戳，其余
    // 存量篇逐值不变；追加两篇不入本对账（上行单独
    // 断言在场）。memos 数组序不入对账（按 id 对齐；
    // 顺序另由列表分组断言）。
    const expected = JSON.parse(FIXTURE);
    expected.seedDemoBackfilled = true;
    expected.seedMixAppended = true;
    expected.seedStudioAppended = true;
    for (const m of expected.memos) {
      if (m.id === 'demo_guide') {
        m.pinned = true;
        for (const n of m.doc) {
          if (['dg2', 'dg4', 'dg7', 'dg9', 'dg11'].includes(n.id)) {
            n.type = 'paragraph';
            delete n.attrs;
            n.children[0].bold = true;
          } else if (n.id === 'dg6') {
            n.type = 'paragraph';
            delete n.attrs;
            n.children[0].text = '- [ ] ' + n.children[0].text;
          } else {
            n.children[0].bold = true;
          }
          if (n.id === 'dg3') {
            n.children[0].text = '在备忘列表里左滑任意一行，可以置顶或删除。删除的备忘会进入设置页的回收页：点底部提示里的「撤销」可马上恢复，之后也能在回收页里恢复或彻底删除。';
          }
        }
        if (!m.doc.some((n) => n.id === 'dg13')) {
          m.doc.push({
            id: 'dg13', type: 'paragraph',
            children: [{ text: '- [ ] 试一试：长按列表里任意一篇备忘进入多选，勾选几篇一起导出或删除' }],
          });
        }
      }
      if (m.id === 'demo_home') m.pinned = false;
      // demo 五篇同启刷新：常规粗体（段落子项 bold）
      // + 待办 MD 源形（todo 节点 -> "- [x] "/"- [ ] "
      // 段落），与 seed_demo_bold_refresh /
      // seed_todo_md_refresh 同口径。
      if (['demo_exhibit', 'demo_home', 'demo_tools', 'demo_book', 'demo_music'].includes(m.id)) {
        for (const n of m.doc) {
          if (n.type === 'todo') {
            n.type = 'paragraph';
            n.children[0].text = (n.attrs?.checked ? '- [x] ' : '- [ ] ') + n.children[0].text;
            delete n.attrs;
          } else if (n.type === 'paragraph') {
            for (const c of n.children ?? []) c.bold = true;
          }
        }
      }
    }
    const byIdOrder = (b) => ({
      ...b,
      memos: [...b.memos].sort((x, y) => (x.id < y.id ? -1 : 1)),
    });
    const afterStock = { ...after, memos: after.memos.filter((m) => fixtureIds.has(m.id)) };
    const eq = deepEq(byIdOrder(afterStock), byIdOrder(expected));
    if (!eq) {
      const a = byIdOrder(afterStock); const e = byIdOrder(expected);
      for (const k of new Set([...Object.keys(a), ...Object.keys(e)])) {
        if (k !== 'memos' && !deepEq(a[k], e[k])) console.log('DIFF envelope', k, JSON.stringify(a[k]), '!=', JSON.stringify(e[k]));
      }
      for (let i = 0; i < e.memos.length; i++) {
        if (!deepEq(a.memos[i], e.memos[i])) {
          console.log('DIFF memo', e.memos[i].id);
          console.log(' after   ', JSON.stringify(a.memos[i]).slice(0, 600));
          console.log(' expected', JSON.stringify(e.memos[i]).slice(0, 600));
        }
      }
    }
    ok('B 盘上相对夹具仅 pin 互换 + guide 整 doc 刷新 + 盖戳', eq);
  }
  // boot2：同 context 重载，互换不得再发生。
  await page.goto(BASE, { waitUntil: 'load' }).catch(() => {});
  lines = await waitDiag(page, (ls) => {
    const starts = ls.map((l, i) => (l.includes('APP start') ? i : -1)).filter((i) => i >= 0);
    if (starts.length < 2) return false;
    return ls.slice(starts[starts.length - 1]).some((l) => l.includes('persisted state applied') || l.includes('parse err'));
  });
  const startIdx = lines.map((l, i) => (l.includes('APP start') ? i : -1)).filter((i) => i >= 0);
  const seg2 = lines.slice(startIdx[startIdx.length - 1] ?? 0);
  ok('B boot2 加载成功', seg2.some((l) => l.includes('persisted state applied')));
  ok('B boot2 不再互换（幂等）', !seg2.some((l) => l.includes('seed pin retargeted')));
  ok('B boot2 不再刷新指南（幂等）', !seg2.some((l) => l.includes('seed guide text refreshed')));
  const persisted2 = await readPersisted(page);
  let after2 = null;
  try { after2 = JSON.parse(persisted2); } catch { after2 = null; }
  ok('B boot2 盘上 pins 保持', !!after2 && pinOf(after2, 'demo_guide') === true && pinOf(after2, 'demo_home') === false);
  await ctx.close();
}

// ── 场景 C：用户已自行取消 home 置顶 → 不干预 ────────
{
  const { ctx, page } = await newCtx();
  const variant = JSON.parse(FIXTURE);
  for (const m of variant.memos) if (m.id === 'demo_home') m.pinned = false;
  currentFixture = JSON.stringify(variant);
  await page.goto(BASE + '__seed.html', { waitUntil: 'load' }).catch(() => {});
  const lines = await waitDiag(page, (ls) => ls.some((l) => l.includes('persisted state applied') || l.includes('parse err')));
  ok('C 存量加载成功', lines.some((l) => l.includes('persisted state applied')));
  ok('C 无互换行（不干预）', !lines.some((l) => l.includes('seed pin retargeted')));
  const persisted = await readPersisted(page);
  let after = null;
  try { after = JSON.parse(persisted); } catch { after = null; }
  ok('C 盘上 pins 保持用户安排', !!after && pinOf(after, 'demo_guide') === false && pinOf(after, 'demo_home') === false,
    after ? `guide=${pinOf(after, 'demo_guide')} home=${pinOf(after, 'demo_home')}` : 'unparsed');
  const groups = await waitGroups(page);
  ok('C 无置顶组', !groups.some((g) => g.label === '置顶'), JSON.stringify(groups.map((g) => g.label)));
  await ctx.close();
}

server.close();
L(chk.fails === 0 ? 'ALL PASS' : `FAILED ${chk.fails}`);
process.exit(chk.fails === 0 ? 0 : 1);
