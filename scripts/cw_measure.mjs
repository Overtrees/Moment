// CW 宽屏异常量测：1920/1024 首页卡位、备份双栏、铬面右操作轴。
import { chromium } from 'playwright-core';
import { exe, launchOpts } from '../tests/lib/launch.mjs';

const base = process.argv[2] || 'http://localhost:8097/';
const px = process.env.https_proxy || process.env.HTTPS_PROXY;
let proxyOpt = {};
if (px && !base.includes('localhost')) {
  const u = new URL(px);
  proxyOpt = { proxy: { server: `${u.protocol}//${u.hostname}:${u.port}`, username: decodeURIComponent(u.username), password: decodeURIComponent(u.password) } };
}
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'], ...proxyOpt });

async function measure(w, h, label) {
  const ctx = await browser.newContext({ viewport: { width: w, height: h }, colorScheme: 'light' });
  const page = await ctx.newPage();
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 30000 });
  await page.waitForTimeout(1500);
  const home = await page.evaluate(() => {
    const c = document.querySelector('.container');
    const cs = getComputedStyle(c);
    const cr = c.getBoundingClientRect();
    const cards = [...document.querySelectorAll('.container .swipe-wrapper, .container .img-card')].map((el) => {
      const r = el.getBoundingClientRect();
      return { x: Math.round(r.left), y: Math.round(r.top), w: Math.round(r.width), h: Math.round(r.height), t: el.textContent.slice(0, 8) };
    });
    const headers = [...document.querySelectorAll('.container .section-header')].map((el) => {
      const r = el.getBoundingClientRect();
      const overlapsCard = cards.some((c) => r.top < c.y + c.h && c.y < r.bottom);
      return { x: Math.round(r.left), y: Math.round(r.top), w: Math.round(r.width), h: Math.round(r.height), overlapsCard, t: el.textContent.trim() };
    });
    const trig = document.querySelector('.glass-search-trigger');
    const tr = trig ? trig.getBoundingClientRect() : null;
    const title = document.querySelector('.page-title');
    const tcs = title ? getComputedStyle(title) : null;
    return {
      container: { x: Math.round(cr.left), right: Math.round(cr.right), w: Math.round(cr.width), cols: cs.gridTemplateColumns, display: cs.display },
      headers,
      cards,
      trigger: tr ? { x: Math.round(tr.left), right: Math.round(tr.right) } : null,
      titlePadL: tcs ? tcs.paddingLeft : null,
    };
  });
  console.log(`\n== ${label} ${w}x${h} HOME ==`);
  console.log(JSON.stringify(home, null, 1));
  await page.screenshot({ path: `/tmp/cw-${label}-home.jpg`, type: 'jpeg', quality: 80 });

  // 设置 -> 备份
  await page.click('h1.page-title');
  await page.waitForSelector('.page-content', { timeout: 15000 });
  await page.waitForTimeout(600);
  await page.evaluate(() => {
    const t = [...document.querySelectorAll('.set-row, .backup-row')].find((el) => el.textContent.includes('备份'));
    if (t) t.click();
  });
  await page.waitForTimeout(900);
  const backup = await page.evaluate(() => {
    const g = document.querySelector('.backup-groups');
    if (!g) return { found: false, body: document.body.textContent.slice(0, 120) };
    const cs = getComputedStyle(g);
    const kids = [...g.children].map((el) => {
      const r = el.getBoundingClientRect();
      return { cls: el.className.slice(0, 30), x: Math.round(r.left), y: Math.round(r.top), w: Math.round(r.width), h: Math.round(r.height) };
    });
    const pc = document.querySelector('.page-content');
    const pr = pc.getBoundingClientRect();
    return { found: true, cols: cs.columns, columnCount: cs.columnCount, page: { x: Math.round(pr.left), right: Math.round(pr.right) }, kids };
  });
  console.log(`== ${label} BACKUP ==`);
  console.log(JSON.stringify(backup, null, 1));
  await page.screenshot({ path: `/tmp/cw-${label}-backup.jpg`, type: 'jpeg', quality: 80 });

  // 返回设置 -> 回收页
  await page.click('.editor-fab.left').catch(() => {});
  await page.waitForTimeout(700);
  await page.evaluate(() => {
    const t = [...document.querySelectorAll('.set-row')].find((el) => el.textContent.includes('回收页'));
    if (t) t.click();
  });
  await page.waitForTimeout(900);
  const recycle = await page.evaluate(() => {
    // 轴线量测：克隆右槽钮探针元素读落位（种子回收为空时编辑钮不渲染）
    const rp = document.querySelector('.recycle-page');
    let probe = null;
    if (rp) {
      const b = document.createElement('button');
      b.className = 'editor-fab right';
      rp.appendChild(b);
      const r = b.getBoundingClientRect();
      probe = { x: Math.round(r.left), right: Math.round(r.right), csRight: getComputedStyle(b).right };
      b.remove();
    }
    const pc = document.querySelector('.page-content, .recycle-page');
    const pr = pc ? pc.getBoundingClientRect() : null;
    const back = document.querySelector('.editor-fab.left');
    const br = back ? back.getBoundingClientRect() : null;
    return { found: !!rp, page: pr ? { x: Math.round(pr.left), right: Math.round(pr.right) } : null, back: br ? { x: Math.round(br.left) } : null, probe, body: document.body.textContent.slice(0, 80) };
  });
  console.log(`== ${label} RECYCLE ==`);
  console.log(JSON.stringify(recycle, null, 1));
  await page.screenshot({ path: `/tmp/cw-${label}-recycle.jpg`, type: 'jpeg', quality: 80 });
  await ctx.close();
}

await measure(1920, 1080, 'w1920');
await measure(1024, 768, 'w1024');
await browser.close();
console.log('done');
