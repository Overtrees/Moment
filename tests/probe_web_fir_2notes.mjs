// 专用探针：fir 正常模式只显 2 篇（2026-12-12 实报，
// fix_web_fir_normal_2notes）。锁行为：
//  A fresh 种子样本整集落盘：新建一篇后冷启，种子集
//    不消失（旧形态样本不落盘、单篇 delta 造部分库，
//    冷启只剩被触篇）；
//  B 存量库（IDB 夹具 6 篇）冷启追加 mix/studio 后
//    LS+IDB 分家清除、OPFS 存量仍在：指纹铸造不得
//    孤儿化默认池，冷启恢复存量集（旧形态铸指纹开
//    空池、只见种子样本）；
//  C 部分库恢复合并：指纹池已有部分库、默认池有完
//    整存量时缺失篇并回（B 的续启即此态的幂等面）。
// 用法：node probe_web_fir_2notes.mjs [distDir]
import { chromium } from 'playwright-core';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { makeChecker, distArg, persistentPage, serveDist, sleep, waitSplash, readDiag } from './lib/harness.mjs';

const root = path.dirname(fileURLToPath(import.meta.url));
const distDir = distArg();
const FIXTURE = fs.readFileSync(path.join(root, 'fixtures', 'stock_oldform_persisted.json'), 'utf8');
const { ok, finish } = makeChecker();
const SEED_HTML = `<!doctype html><meta charset="utf-8"><script>
const memos = ${JSON.stringify(FIXTURE)};
const req = indexedDB.open('moment-web', 1);
req.onupgradeneeded = () => { const db = req.result; db.createObjectStore('kv'); db.createObjectStore('attachments'); };
req.onsuccess = () => { const db = req.result; const tx = db.transaction('kv','readwrite');
  tx.objectStore('kv').put(memos,'memos_json');
  tx.objectStore('kv').put('{"version":1,"attachments":{}}','manifest_raw');
  tx.oncomplete = () => location.replace('/'); };
</script>seeding`;
const { server, base } = await serveDist({ dist: distDir, routes: { '/__seed.html': SEED_HTML, '/__blank.html': '<!doctype html>blank' } });
const boot = async (page, url = base) => { await page.goto(url, { waitUntil: 'load' }).catch(() => {}); await waitSplash(page).catch(() => {}); await sleep(2200); };
const diagText = async (page) => (await readDiag(page)).map(String).join('\n');
const bodyText = (page) => page.evaluate(() => document.body.innerText).catch(() => '');

// A fresh 样本落盘
{
  const { ctx, page } = await persistentPage(chromium, 'fir2a-', { exePath: true });
  await boot(page);
  ok('A fresh 种子样本整集落盘 Diag', (await diagText(page)).includes('seed sample persisted memos=8'));
  await page.keyboard.press('n');
  await sleep(1200);
  await page.keyboard.type('firtestnote');
  await sleep(1800);
  await boot(page);
  const d = await diagText(page);
  ok('A 新建后冷启 loaded memos=9（8 种子+新篇）', d.includes('loaded persisted memos=9'), d.split('\n').filter(l => l.includes('loaded persisted')).pop());
  const t = await bodyText(page);
  ok('A 冷启新篇在场且种子集未丢（memos=9 真值）', t.includes('firtestnote') && d.includes('loaded persisted memos=9'));
  await ctx.close();
}
// B 存量分家恢复 + C 幂等
{
  const { ctx, page } = await persistentPage(chromium, 'fir2b-', { exePath: true });
  await boot(page, base + '__seed.html');
  await boot(page);
  const d0 = await diagText(page);
  ok('B 存量冷启追加 mix/studio', /seed (mix|studio) append changed=true/.test(d0), d0.split('\n').filter(l => /seed|loaded persisted/.test(l)).pop());
  await boot(page);
  ok('B 追加写回后冷启 loaded memos=8', (await diagText(page)).includes('loaded persisted memos=8'));
  await boot(page, base + '__blank.html');
  await page.evaluate(() => localStorage.clear());
  await page.evaluate(() => new Promise(r => { const q = indexedDB.deleteDatabase('moment-web'); q.onsuccess = q.onerror = q.onblocked = () => r(1); setTimeout(() => r(0), 3000); }));
  await boot(page);
  const d = await diagText(page);
  ok('B LS+IDB 分家后恢复存量 loaded memos=8', d.includes('loaded persisted memos=8'), d.split('\n').filter(l => /loaded persisted|pool renamed|load decision/.test(l)).pop());
  ok('B 恢复走池搬运/合并 Diag', d.includes('pool renamed:'));
  const t = await bodyText(page);
  ok('B 存量篇在场（装修踩坑清单）', t.includes('装修踩坑清单'));
  await boot(page);
  ok('C 恢复后冷启幂等 loaded memos=8', (await diagText(page)).includes('loaded persisted memos=8'));
  await ctx.close();
}
server.close();
finish();
