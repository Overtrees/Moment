// 探针：子页大屏适配（fix_subpages_bigscreen_web，
// 2026-12-09 用户裁定全面适配）。锁行为不锁代码：
// 逐子页在多档视口量内容列宽/居中/控件尺寸/横溢，
// 断言档位语义（窄档手机框逐值、大屏档限宽居中、
// 控件随 chrome 倍率、页头钮与列同轴），不锁类名
// 常数文本。负对照：窄档（393）列宽须满宽贴边、
// 控件须基准尺寸——大屏规则若误伤手机档即红。
// 用法：node probe_subpages_bigscreen.mjs [base]
import { makeChecker, baseArg, launchBrowser, sleep } from './lib/harness.mjs';
const base = baseArg();
const chk = makeChecker();
const ok = chk.ok;
const browser = await launchBrowser();

const TIERS = [
  { w: 344, h: 882, col: 344, scale: 1 },
  { w: 393, h: 852, col: 393, scale: 1 },
  { w: 768, h: 1024, col: 720, scale: 1.18 },
  { w: 1024, h: 1366, col: 800, scale: 1.3 },
  { w: 1440, h: 900, col: 800, scale: 1.3 },
  { w: 2560, h: 1440, col: 800, scale: 1.3 },
];
const near = (a, b, tol = 2) => Math.abs(a - b) <= tol;

async function snap(page) {
  await sleep(650);
  return page.evaluate(() => {
    const r = (s) => {
      const e = document.querySelector(s);
      if (!e) return null;
      const b = e.getBoundingClientRect();
      return { x: b.x, w: b.width, h: b.height };
    };
    return {
      vw: innerWidth,
      overflow: document.documentElement.scrollWidth - innerWidth,
      content: r('.page-content'),
      card: r('.backup-card'),
      fab: r('.editor-fab.left'),
      seg: r('.seg-btn'),
      scale: parseFloat(getComputedStyle(document.documentElement)
        .getPropertyValue('--chrome-scale')) || 1,
      diag: (() => { try { return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]'); } catch { return []; } })(),
    };
  });
}

for (const t of TIERS) {
  const ctx = await browser.newContext({ viewport: { width: t.w, height: t.h } });
  const page = await ctx.newPage();
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 30000 });
  await sleep(700);
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 15000 });
  const s = await snap(page);
  ok(near(s.content.w, t.col), `settings@${t.w} 内容列宽=${t.col}`, `实测 ${Math.round(s.content.w)}`);
  ok(near(s.content.x, (t.w - t.col) / 2), `settings@${t.w} 内容列居中`, `x=${Math.round(s.content.x)}`);
  ok(s.overflow <= 0, `settings@${t.w} 无横溢`, `overflow=${s.overflow}`);
  ok(near(s.scale, t.scale, 0.01), `settings@${t.w} chrome 倍率=${t.scale}`, `实测 ${s.scale}`);
  if (s.seg) ok(near(s.seg.h, 32 * t.scale, 1.5), `settings@${t.w} 分段钮高随档`, `实测 ${s.seg.h.toFixed(1)}`);
  if (t.w >= 1000) {
    ok(s.fab && near(s.fab.x, s.content.x + 36, 3),
      `settings@${t.w} 返回钮与内容列同轴`, `fab.x=${s.fab && Math.round(s.fab.x)} col.x=${Math.round(s.content.x)}`);
  }
  // 逐子页：列宽语义一致（回收为宽列档）
  const go = async (text, name, col) => {
    await page.locator('.set-row, .list-item', { hasText: text }).first().click();
    const m = await snap(page);
    ok(near(m.content.w, col), `${name}@${t.w} 内容列宽=${col}`, `实测 ${Math.round(m.content.w)}`);
    ok(m.overflow <= 0, `${name}@${t.w} 无横溢`, `overflow=${m.overflow}`);
    await page.locator('.editor-fab.left').first().click();
    await sleep(600);
  };
  const wide = t.w < 700 ? t.w : t.w < 1000 ? 880 : 1040;
  await go('语言', 'language', t.col);
  await go('备份与恢复', 'backup', t.col);
  await go('回收页', 'recycle', Math.min(wide, t.w));
  await go('手势速览', 'gestures', t.col);
  await page.locator('.set-row', { hasText: '高级' }).first().click();
  const adv = await snap(page);
  ok(near(adv.content.w, t.col), `advanced@${t.w} 内容列宽=${t.col}`, `实测 ${Math.round(adv.content.w)}`);
  await page.locator('.set-row', { hasText: '诊断日志' }).first().click();
  const dg = await snap(page);
  ok(near(dg.content.w, t.col), `diag@${t.w} 内容列宽=${t.col}`, `实测 ${Math.round(dg.content.w)}`);
  ok(dg.diag.some((l) => l.includes('subpage layout tier=')),
    `diag@${t.w} 布局档位决策入 Diag`, dg.diag.filter((l) => l.includes('subpage')).slice(-1)[0] || '无');
  await ctx.close();
}
await browser.close();
chk.finish();
