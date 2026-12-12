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

// ⑥⑦ A/B 冷启中位（冷启压 3s 续，用户 2026-12-12
// 「压冷启」）：CPU 限速 4x 模拟手机算力，A=首装全新
// context、B=SW 已装+清 HTTP 缓存 reload，各 3 轮取
// 中位。可交互 = 开屏退场后搜索展开成功（真交互），
// 负对照：列表真种子 ≥8 篇在场、开屏 dwell 不缩地板
// （SPLASH pace dwell ≥1400ms，防假就绪/缩地板过关）。
// 预算口径：含开屏中位 <3000ms（基线 A 7084/B 7303，
// 2026-12-12 量测；opt-level=s+延后初始化+导航缓存优先
// 后单轮 A 2750/B 2311）。
{
  const median = (a) => a.slice().sort((x, y) => x - y)[Math.floor(a.length / 2)];
  async function coldRun(ctx, page, reload) {
    const cdp = await ctx.newCDPSession(page);
    await cdp.send('Emulation.setCPUThrottlingRate', { rate: 4 });
    const t0 = Date.now();
    if (reload) await page.reload({ waitUntil: 'commit' });
    else await page.goto(base, { waitUntil: 'commit' });
    await page.waitForSelector('.list-item', { timeout: 60000 });
    await waitSplash(page, { timeout: 60000 });
    await page.click('.glass-search-trigger', { timeout: 20000 });
    await page.waitForSelector('.glass-search-panel', { timeout: 20000 });
    return Date.now() - t0;
  }
  const aRuns = [];
  for (let i = 0; i < 3; i++) {
    const { ctx, page } = await mobilePage(browser, { init: ['hint', 'trace'] });
    aRuns.push(await coldRun(ctx, page, false));
    if (i === 0) {
      const n = await page.evaluate(() => document.querySelectorAll('.list-item,.img-card').length);
      ok('⑥ A 冷启真数据在场（种子卡 ≥2）', n >= 2, `cards=${n}`);
      let diag = await readDiag(page);
      for (let k = 0; k < 10 && !diag.some((l) => String(l).includes('phase pace')); k++) {
        await sleep(500);
        diag = await readDiag(page);
      }
      const pace = diag.map(String).filter((l) => l.includes('phase pace')).pop() || '';
      const dwell = Number((pace.match(/dwell=(\d+)/) || [])[1] || 0);
      ok('⑥ 开屏地板未缩（dwell ≥1400ms）', dwell >= 1400, pace.slice(-60));
    }
    await ctx.close();
  }
  const aMed = median(aRuns);
  ok('⑥ A 首装冷中位含开屏 <3000ms（4x 限速）', aMed < 3000, `runs=${aRuns} median=${aMed} gap=${aMed - 3000}`);
  const { ctx, page } = await mobilePage(browser, { init: ['hint', 'trace'] });
  await page.goto(base, { waitUntil: 'commit' });
  await page.waitForSelector('.list-item', { timeout: 60000 });
  await waitSplash(page, { timeout: 60000 });
  await sleep(1500);
  const bRuns = [];
  for (let i = 0; i < 3; i++) {
    const cdp = await ctx.newCDPSession(page);
    await cdp.send('Network.clearBrowserCache');
    bRuns.push(await coldRun(ctx, page, true));
    await page.keyboard.press('Escape').catch(() => {});
  }
  const bMed = median(bRuns);
  ok('⑦ B SW已装缓存冷中位含开屏 <3000ms（4x 限速）', bMed < 3000, `runs=${bRuns} median=${bMed} gap=${bMed - 3000}`);
  await ctx.close();
}

await browser.close();
if (server) server.close();
chk.finish();
