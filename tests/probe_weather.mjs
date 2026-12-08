// 专用探针：新建卡天气行（审计 WL-W-3 补回）验证。
// 数据源 = 和风天气（部署注入 key，原版仓库 key 为空——
// 无 key 时与原版同行为：不渲染天气行）；呈现链路由缓存
// 路径验证（缓存与网络回填共用同一渲染面）：
// 用法：node probe_weather.mjs [base]
import { chromium } from 'playwright-core';
import { makeChecker } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
const base = process.argv[2] || 'http://localhost:8096/';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });

const chk = makeChecker();
const ok = chk.ok;
const L = chk.L;


const ctx = await browser.newContext({ viewport: { width: 393, height: 852 } });
const page = await ctx.newPage();
// 量法竞态修复（2026-12-08，dualwatch 同类）：Diag 行跨启
// 残留，③失败行会被①无缓存启的同名行短路假绿。落定
// 改锁本启行为：目标行计数相对重载前快照递增。
const diagCount = async (pred) => page.evaluate(() => {
  try { return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]'); } catch (e) { return []; }
}).then((ls) => ls.filter((l) => pred(String(l))).length).catch(() => 0);
const waitDiagInc = async (pred, before, tries) => {
  for (let i = 0; i < tries; i++) {
    if ((await diagCount(pred)) > before) return true;
    await page.waitForTimeout(500);
  }
  return false;
};
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 30000 });
await page.waitForTimeout(800);

// ① 无缓存：无天气行
ok('① 无缓存时无天气行', await page.locator('.newcard-weather').count() === 0);

// ② 新鲜缓存 → 天气行渲染（温度/城市英转中/状况）
await page.evaluate(() => {
  localStorage.setItem('weather_cache', JSON.stringify({
    temp: 23, city: 'Shanghai', condition: '晴', lat: 31.2, lng: 121.5,
    ts: Date.now(), v: 7, lang: 'zh-CN',
  }));
});
const hitBefore = await diagCount((l) => l.includes('WEATHER') && l.includes('cache hit'));
await page.reload({ waitUntil: 'load' });
await page.waitForSelector('.newcard-weather', { timeout: 15000 });
const temp = await page.locator('.weather-temp').innerText();
const city = await page.locator('.weather-city').innerText();
ok('② 温度渲染', temp.trim() === '23°', temp.trim());
ok('② 城市英转中 + 状况', city.includes('上海') && city.includes('晴'), city.trim());
// cache hit 结果行在挂载后 1500ms 的拉取里落 Diag，且
// Diag 落盘有 1s 节流：轮询等行（判据不变）。
ok('② Diag 本启新增 WEATHER cache hit 行', await waitDiagInc((l) => l.includes('WEATHER') && l.includes('cache hit'), hitBefore, 20));

// ③ 过期缓存 + 无 key：优雅失败、无天气行、列表正常
await page.evaluate(() => {
  localStorage.setItem('weather_cache', JSON.stringify({
    temp: 9, city: 'Beijing', condition: '阴', lat: 39.9, lng: 116.4,
    ts: Date.now() - 31 * 60 * 1000, v: 7, lang: 'zh-CN',
  }));
});
const failPred = (l) => l.includes('WEATHER') && (l.includes('no api key') || l.includes('locate failed'));
const failBefore = await diagCount(failPred);
await page.reload({ waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 30000 });
// 拉取链最坏耗时 = 1500ms 延迟 + 5s 定位竞速 + 4s IP 请求
// + Diag 1s 节流落盘：轮询等失败原因行落盘（判据不变）。
ok('③ Diag 本启新增 WEATHER 失败原因行', await waitDiagInc(failPred, failBefore, 40));
ok('③ 过期缓存不渲染天气行', await page.locator('.newcard-weather').count() === 0);

await browser.close();
L(chk.fails === 0 ? 'ALL PASS' : `${chk.fails} FAILURES`);
process.exit(chk.fails === 0 ? 0 : 1);
