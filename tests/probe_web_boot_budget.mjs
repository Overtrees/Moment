// 探针：Web 启动有界（fix_web_boot_slow_hang，用户
// 2026-12-11 实报加载 10 秒以上/卡死）。行为锁：
// ① 正常冷启首页可交互在预算内；② IDB open 永久挂起
// 注入（Safari 挂起面模拟）时启动仍有界到达首页
// （标记读 open 4s 超时封顶，不无限等）；③ 二启旧库
// 探针跳过标记在位（不再每启探开旧库）。
// ④⑤ fix_web_boot_under_3s（用户 2026-12-12 实报 fir
// 启动 6s+、预期含开屏 3s 内）：存量热启 Worker 预
// init+预载命中（Diag 行）且可交互 <3000ms 本机口径；
// 写后真值读不吃预载缓存（新建篇 __mnTruth 可见、
// 再启仍在）。
import { serveArg, makeChecker, launchBrowser, mobilePage, waitSplash, readDiag, sleep } from './lib/harness.mjs';

const { base, server } = await serveArg();
const browser = await launchBrowser();
const chk = makeChecker();
const ok = chk.ok;

// ① 正常冷启预算
{
  const { page } = await mobilePage(browser, { init: ['hint'] });
  const t0 = Date.now();
  await page.goto(base, { waitUntil: 'commit' });
  await page.waitForSelector('.list-item', { timeout: 30000 });
  await waitSplash(page).catch(() => {});
  await page.click('.glass-search-trigger', { timeout: 10000 });
  await page.waitForSelector('.glass-search-panel', { timeout: 10000 });
  const ms = Date.now() - t0;
  ok('① 冷启首页到达预算内 (<15000ms 本机负载口径)', ms < 15000, `ms=${ms}`);
  await waitSplash(page).catch(() => {});
  const flag = await page.evaluate(() => localStorage.getItem('moment_idb_legacy_checked_v1'));
  ok('③ 旧库定案标记已置', flag === '1', String(flag));
  await page.close();
}

// ② IDB open 挂起注入：moment-web 开库永不回事件
{
  const { page } = await mobilePage(browser, { init: ['hint'] });
  await page.addInitScript(() => {
    const orig = IDBFactory.prototype.open;
    IDBFactory.prototype.open = function (name, version) {
      if (name === 'moment-web' || name === 'mynote-web') {
        // 挂起面：返回真 request 但吞掉其事件——以永不
        // 触发的假 request 替代（onsuccess/onerror 赋值
        // 均被吸收）。
        return new Proxy({}, {
          get: (t, p) => (p === 'result' ? undefined : t[p]),
          set: () => true,
        });
      }
      return orig.call(this, name, version);
    };
  });
  const t0 = Date.now();
  await page.goto(base, { waitUntil: 'commit' });
  let reached = true;
  try {
    await page.waitForSelector('.list-item', { timeout: 25000 });
    await waitSplash(page);
    await page.click('.glass-search-trigger', { timeout: 10000 });
    await page.waitForSelector('.glass-search-panel', { timeout: 10000 });
  } catch { reached = false; }
  const ms = Date.now() - t0;
  ok('② IDB open 挂起时启动有界到达首页', reached && ms < 25000, `ms=${ms} reached=${reached}`);
  await page.close();
}

// ④⑤ 存量热启预载 + 写失效
{
  const { ctx, page } = await mobilePage(browser, { init: ['hint', () => localStorage.setItem('moment_truth_v1', '1')] });
  await page.goto(base, { waitUntil: 'commit' });
  await page.waitForSelector('.list-item', { timeout: 30000 });
  await waitSplash(page);
  await sleep(1000);
  const pool = await page.evaluate(() => localStorage.getItem('moment_pool_v1'));
  ok('④ 首启后池 id 已落存量键', !!pool, String(pool));
  const diagBefore = (await readDiag(page)).length;
  const t0 = Date.now();
  await page.reload({ waitUntil: 'commit' });
  await page.waitForSelector('.list-item', { timeout: 30000 });
  await waitSplash(page);
  await page.click('.glass-search-trigger', { timeout: 10000 });
  await page.waitForSelector('.glass-search-panel', { timeout: 10000 });
  const ms = Date.now() - t0;
  ok('④ 存量热启含开屏可交互 <3000ms 本机口径', ms < 3000, `ms=${ms}`);
  await page.keyboard.press('Escape');
  let diag = await readDiag(page);
  for (let i = 0; i < 20 && !diag.slice(diagBefore).some((l) => String(l).includes('preinit hit')); i++) {
    await sleep(500);
    diag = await readDiag(page);
  }
  ok('④ Worker 预 init 命中记行', diag.slice(diagBefore).some((l) => String(l).includes('preinit hit')), `lines=${diag.length - diagBefore}`);
  // ⑤ 写后真值不吃预载缓存：n 新建打字，落盘后
  // __mnTruth（load_all）须含新篇；再启仍含。
  await page.keyboard.press('n');
  await sleep(800);
  await page.keyboard.type('boot3s-marker');
  await sleep(1500);
  const truth1 = await page.evaluate(async () => {
    const t = await window.__mnTruth();
    return t ? (JSON.parse(t).memos_json || '') : '';
  }).catch(() => '');
  ok('⑤ 写后真值读含新篇（缓存已失效）', truth1.includes('boot3s-marker'), `len=${truth1.length}`);
  await page.reload({ waitUntil: 'commit' });
  await page.waitForSelector('.list-item', { timeout: 30000 });
  await waitSplash(page);
  const truth2 = await page.evaluate(async () => {
    const t = await window.__mnTruth();
    return t ? (JSON.parse(t).memos_json || '') : '';
  }).catch(() => '');
  ok('⑤ 再启真值仍含新篇', truth2.includes('boot3s-marker'), `len=${truth2.length}`);
  await ctx.close();
}

await browser.close();
if (server) server.close();
chk.finish();
