// 网格左滑圆钮动态尺寸探针（线 AJ，2026-12-19）：
// 四档视口（手机横屏 874×393 三列、Duo 展开竖
// 669×951 三列、1280 四列、1700 五列）真应用
// 左滑揭示：断言圆钮径∈[50,66]、圆度 |w−h|≤1.5、
// 揭示宽=钮径+18（±2.5）、占卡宽比 ≤0.42、竖排
// 置顶上/删除下、钮径公式、点按置顶收起；叠卡
// 幽灵随卡同移：多选态 ::before left=32px、左滑
// 态 transform tx=卡位移（--swipe-off 单源）。
// 自服务：node tests/probe_grid_swipe_btn.mjs [dist|http]
import { mkdirSync } from 'node:fs';
import path from 'node:path';
import { chromium } from 'playwright-core';
import { makeChecker, serveArg, sleep } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';

const SHOT = process.env.SHOT_DIR || '/tmp/gridbtn-shots';
mkdirSync(SHOT, { recursive: true });
const chk = makeChecker();
const ok = chk.ok;

const tiers = [
  { name: 'phone-land', w: 874, h: 393 },
  { name: 'duo-unfold-port', w: 669, h: 951 },
  { name: 'wide1280', w: 1280, h: 800 },
  { name: 'wide1700', w: 1700, h: 1000 },
];

const { base, server } = await serveArg();
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });

async function openPage(w, h) {
  const ctx = await browser.newContext({ viewport: { width: w, height: h } });
  const page = await ctx.newPage();
  page.on('pageerror', (e) => console.log('PAGE_ERROR', String(e).slice(0, 200)));
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.swipe-wrapper', { timeout: 30000 });
  await page.waitForFunction(
    () => {
      const r = document.querySelector('#editor-root');
      return !document.getElementById('mn-splash') && (!r || r.getAnimations().length === 0);
    },
    null,
    { timeout: 15000, polling: 100 }
  ).catch(() => {});
  await sleep(600);
  return { ctx, page };
}

async function measure(page, sel) {
  return page.evaluate((s) => {
    const w = document.querySelector(s);
    if (!w) return null;
    const card = w.querySelector('.list-item,.img-card');
    const acts = w.querySelector('.swipe-actions');
    const pin = w.querySelector('.swipe-action-btn.act-pin');
    const del = w.querySelector('.swipe-action-btn.act-del');
    const r = (el) => { const b = el.getBoundingClientRect(); return { x: b.x, y: b.y, w: b.width, h: b.height }; };
    const ghost = getComputedStyle(w, '::before');
    return {
      card: r(card), acts: r(acts), pin: r(pin), del: r(del),
      ghostLeft: ghost.left, ghostTransform: ghost.transform,
      offVar: w.style.getPropertyValue('--swipe-off'),
      cardTransform: getComputedStyle(card).transform,
      multi: w.classList.contains('multi-active'),
    };
  }, sel);
}

async function dragLeft(page, cx, cy, dist = 260) {
  await page.mouse.move(cx, cy);
  await page.mouse.down();
  const steps = 10;
  for (let i = 1; i <= steps; i++) {
    await page.mouse.move(cx - (dist * i) / steps, cy);
    await sleep(30);
  }
  await page.mouse.up();
  await sleep(600);
}

for (const t of tiers) {
  const { ctx, page } = await openPage(t.w, t.h);
  const sel = await page.evaluate(() => {
    const ws = [...document.querySelectorAll('.swipe-wrapper[data-mid]')];
    const g = ws.find((w) => {
      const c = w.querySelector('.list-item,.img-card');
      if (!c) return false;
      const b = c.getBoundingClientRect();
      return Math.abs(b.height - b.width) < 3 && b.width > 100;
    });
    if (!g) return null;
    g.scrollIntoView({ block: 'center' });
    return `[data-mid="${g.dataset.mid}"]`;
  });
  ok(`${t.name} 网格方卡在位`, !!sel, sel || 'none');
  if (!sel) { await ctx.close(); continue; }
  await sleep(500);
  const m0 = await measure(page, sel);
  await dragLeft(page, m0.card.x + m0.card.w * 0.6, m0.card.y + m0.card.h / 2);
  const m = await measure(page, sel);
  const d = m.pin.w;
  ok(`${t.name} 钮径∈[50,66]`, d >= 49 && d <= 67, `d=${d.toFixed(1)}`);
  ok(`${t.name} 圆度`, Math.abs(m.pin.w - m.pin.h) <= 1.5 && Math.abs(m.del.w - m.del.h) <= 1.5,
    `pin=${m.pin.w.toFixed(1)}x${m.pin.h.toFixed(1)} del=${m.del.w.toFixed(1)}x${m.del.h.toFixed(1)}`);
  ok(`${t.name} 揭示=钮径+18`, Math.abs(m.acts.w - (d + 18)) <= 2.5, `acts=${m.acts.w.toFixed(1)} d=${d.toFixed(1)}`);
  const ratio = m.acts.w / m.card.w;
  ok(`${t.name} 占宽比≤0.42`, ratio <= 0.42, `ratio=${ratio.toFixed(3)} card=${m.card.w.toFixed(0)}`);
  ok(`${t.name} 竖排置顶上删除下`, m.pin.y + m.pin.h <= m.del.y + 1, `pinY=${m.pin.y.toFixed(0)} delY=${m.del.y.toFixed(0)}`);
  const expectD = Math.min(66, Math.max(50, m.card.w * 0.29));
  ok(`${t.name} 钮径公式`, Math.abs(d - expectD) <= 2, `d=${d.toFixed(1)} expect=${expectD.toFixed(1)}`);
  await page.screenshot({ path: path.join(SHOT, `${t.name}-revealed.png`) });
  await page.mouse.click(m.pin.x + m.pin.w / 2, m.pin.y + m.pin.h / 2);
  await sleep(600);
  const m2 = await measure(page, sel);
  ok(`${t.name} 点按置顶收起`, (m2.offVar || '').trim().startsWith('0'), `off=${m2.offVar}`);
  await ctx.close();
}

// 叠卡幽灵同移（874×393）
{
  const { ctx, page } = await openPage(874, 393);
  const sel = await page.evaluate(() => {
    const w = document.querySelector('.card-expand-wrapper .swipe-wrapper[data-mid]');
    if (!w) return null;
    w.scrollIntoView({ block: 'center' });
    return `[data-mid="${w.dataset.mid}"]`;
  });
  ok('ghost 叠卡在位', !!sel, sel || 'none');
  await sleep(500);
  if (sel) {
    const m0 = await measure(page, sel);
    const cx = m0.card.x + m0.card.w / 2;
    const cy = m0.card.y + m0.card.h / 2;
    await page.mouse.move(cx, cy);
    await page.mouse.down();
    await sleep(800);
    await page.mouse.up();
    await sleep(600);
    const mm = await measure(page, sel);
    ok('ghost 多选态在位', mm.multi, `multi=${mm.multi}`);
    ok('ghost 多选 left=32px', mm.ghostLeft === '32px', `left=${mm.ghostLeft}`);
    await page.screenshot({ path: path.join(SHOT, 'ghost-multi.png') });
    await page.locator('.multi-bar-btn').first().click();
    await sleep(500);
    const m1 = await measure(page, sel);
    ok('ghost 退出多选', !m1.multi, `multi=${m1.multi}`);
    await dragLeft(page, m1.card.x + m1.card.w * 0.6, m1.card.y + m1.card.h / 2);
    const ms = await measure(page, sel);
    const txOf = (tr) => { const mm2 = /matrix\(([^)]+)\)/.exec(tr || ''); return mm2 ? parseFloat(mm2[1].split(',')[4]) : 0; };
    const ghostTx = txOf(ms.ghostTransform);
    const cardTx = txOf(ms.cardTransform);
    ok('ghost 左滑 tx 随卡', Math.abs(ghostTx - cardTx) <= 2 && cardTx < -40,
      `ghostTx=${ghostTx.toFixed(1)} cardTx=${cardTx.toFixed(1)}`);
    await page.screenshot({ path: path.join(SHOT, 'ghost-swipe.png') });
  }
  await ctx.close();
}

await browser.close();
if (server) server.close();
chk.finish();
