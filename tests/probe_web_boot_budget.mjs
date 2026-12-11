// 探针：Web 启动有界（fix_web_boot_slow_hang，用户
// 2026-12-11 实报加载 10 秒以上/卡死）。行为锁：
// ① 正常冷启首页可交互在预算内；② IDB open 永久挂起
// 注入（Safari 挂起面模拟）时启动仍有界到达首页
// （标记读 open 4s 超时封顶，不无限等）；③ 二启旧库
// 探针跳过标记在位（不再每启探开旧库）。
import { serveArg, makeChecker, launchBrowser, mobilePage, waitSplash } from './lib/harness.mjs';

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

await browser.close();
if (server) server.close();
chk.finish();
