// 探针：Web 卡片/按钮边缘定界（用户 2026-12-11
// 实报边缘发糊）。行为锁：浅/深两态首页卡片与
// 搜索触发钮 computed box-shadow 含顶缘高光 inset、
// 内描边 inset 与卡影（非 none），border 0.5px 在位；
// 旧恒 none 负对照由断言本身承载。
import fs from 'node:fs';
import { serveArg, makeChecker, launchBrowser, mobilePage, waitSplash } from './lib/harness.mjs';

const { base, server } = await serveArg();
const browser = await launchBrowser();
const chk = makeChecker();
const ok = chk.ok;

for (const scheme of ['light', 'dark']) {
  const { page } = await mobilePage(browser, { init: ['hint'] });
  await page.emulateMedia({ colorScheme: scheme });
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 30000 });
  await waitSplash(page).catch(() => {});
  await page.waitForTimeout(600);
  const m = await page.evaluate(() => {
    const pick = (sel) => {
      const el = document.querySelector(sel);
      if (!el) return null;
      const cs = getComputedStyle(el);
      return { shadow: cs.boxShadow, border: cs.borderTopWidth + ' ' + cs.borderTopColor, bg: cs.backgroundColor, filter: cs.backdropFilter };
    };
    return { card: pick('.list-item'), trigger: pick('.glass-search-trigger') };
  });
  for (const [label, v] of [['卡片', m.card], ['搜索钮', m.trigger]]) {
    // 三件套 = 顶缘高光 inset + 内描边 inset + 卡影（外投影层）；
    // 令牌 --inset-glass 单源即 2 inset（线 AF 期望对齐令牌）。
    const insets = v ? (v.shadow.match(/inset/g) || []).length : 0;
    const hasOuter = !!v && v.shadow.split(',').some((s) => !s.includes('inset') && s.trim() !== 'none');
    ok(`${scheme} ${label} 边缘三件套在位`, !!v && v.shadow !== 'none' && insets >= 2 && hasOuter, JSON.stringify(v));
    ok(`${scheme} ${label} 描边在位(0.5px 计算取整≤1px)`, !!v && parseFloat(v.border) <= 1 && parseFloat(v.border) > 0, JSON.stringify(v));
  }
  if (process.env.MOMENT_SHOT_DIR) {
    fs.mkdirSync(process.env.MOMENT_SHOT_DIR, { recursive: true });
    await page.screenshot({ path: `${process.env.MOMENT_SHOT_DIR}/web-edge-${scheme}.png` });
  }
  await page.close();
}
await browser.close();
if (server) server.close();
console.log(chk.fails === 0 ? 'ALL PASS' : `WEBEDGE FAIL ${chk.fails}`);
process.exit(chk.fails ? 1 : 0);
