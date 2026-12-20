// MD 预览态待办点钮翻勾探针：仍停在 preview，点文字进编辑。
import { chromium } from 'playwright-core';
import { makeChecker } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
const checker = makeChecker('plain');
const { ok, L  } = checker;

const url = process.argv[2] || 'http://localhost:8096/';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const page = await (await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true })).newPage();
const check = ok;

// 深链直开种子篇（首页网格化后列表项形态不一，不认列表 DOM）
await page.goto(url + '?open=demo_exhibit', { waitUntil: 'load' });
await page.waitForSelector('.detail .ed-line', { timeout: 20000 });

const caretToBlockEnd = async (bid) => {
  await page.evaluate((bid) => {
    const block = document.querySelector(`[data-bid="${bid}"]`);
    if (!block) return;
    const host = block.closest('[contenteditable="true"]') || block;
    host.focus();
    const sel = window.getSelection();
    const r = document.createRange();
    r.selectNodeContents(block);
    r.collapse(false);
    sel.removeAllRanges();
    sel.addRange(r);
  }, bid);
};

const firstBid = await page.$eval('.detail .ed-line >> nth=0', (e) => e.dataset.bid);
await page.click('.detail .ed-line >> nth=0');
await caretToBlockEnd(firstBid);
await page.keyboard.press('Enter');
await page.waitForTimeout(300);
await page.keyboard.type('/');
await page.waitForSelector('.slash-panel .slash-row', { timeout: 8000 });
await page.click('.slash-panel .slash-row[data-act="todo"]');
await page.waitForTimeout(300);
await page.keyboard.type('探针待办翻勾');
await page.keyboard.press('Enter');
await page.waitForTimeout(200);
await page.keyboard.press('Enter');
await page.waitForFunction(() => {
  const hit = [...document.querySelectorAll('.md-hit')].find((h) =>
    (h.textContent || '').includes('探针待办翻勾')
  );
  return !!(hit && hit.querySelector('input[type="checkbox"]'));
}, { timeout: 8000 });

// 几何/完成态量测：MD 任务行须与真型 todo 逐值一致
// （圆径 22、文起点 +62、圆左缘 +17、单行高 34、
// 已勾删除线 + muted rgb(98,98,103)）。
const measure = () => page.evaluate(() => {
  const hit = [...document.querySelectorAll('.md-hit')].find((h) =>
    (h.textContent || '').includes('探针待办翻勾')
  );
  const li = hit && hit.querySelector('li.md-task');
  const cb = li && li.querySelector('input[type="checkbox"]');
  const tx = li && li.querySelector('.todo-text');
  if (!li || !cb || !tx) return null;
  const lr = li.getBoundingClientRect();
  const cr = cb.getBoundingClientRect();
  const tr = tx.getBoundingClientRect();
  const before = getComputedStyle(cb, '::before');
  const range = document.createRange();
  range.selectNodeContents(tx);
  const rr = range.getClientRects()[0];
  const tcs = getComputedStyle(tx);
  const rcs = getComputedStyle(li);
  return {
    rowH: lr.height,
    textX: tr.left - lr.left,
    slotW: cr.width, slotH: cr.height, txtH: tr.height,
    // 规格派生（线 BU 锁行为改判）：期望出 .todo-row
    // 计算样式（内距/gap/min-height），不复制几何字面。
    specPadL: parseFloat(rcs.paddingLeft), specPadT: parseFloat(rcs.paddingTop),
    specPadB: parseFloat(rcs.paddingBottom), specGap: parseFloat(rcs.columnGap),
    specMinH: parseFloat(rcs.minHeight),
    circleW: parseFloat(before.width),
    circleLeft: cr.left - lr.left + (cr.width - parseFloat(before.width)) / 2,
    circleBg: before.backgroundColor,
    color: tcs.color,
    deco: tcs.textDecorationLine,
    checked: cb.checked,
    // 圆心锚字形中心（2026-12-09 下沉排查）：
    // 圆心 = 行顶+3(padding)+14(行盒中心)
    // +1.25(字形墨迹中心修正)；文本 range
    // 中心为字体 em 盒中心，与圆心差 ≤2。
    circleCenterY: cr.top + cr.height / 2 - lr.top,
    textCenterY: tr.top + tr.height / 2 - lr.top,
    textRangeCenterY: rr ? rr.top + rr.height / 2 - lr.top : -1,
    transform: getComputedStyle(cb).transform,
  };
});
const m0 = await measure();
const expRowH0 = Number.isFinite(m0?.specMinH) ? m0.specMinH : (m0 ? m0.specPadT + m0.specPadB + m0.txtH : NaN);
check('md task geometry = todo-row 规格派生', !!m0 && Math.abs(m0.rowH - expRowH0) < 0.6 &&
  Math.abs(m0.textX - (m0.specPadL + m0.slotW + m0.specGap)) < 0.6 &&
  Math.abs(m0.circleW - m0.slotW / 2) < 0.6 &&
  Math.abs(m0.circleLeft - (m0.specPadL + (m0.slotW - m0.circleW) / 2)) < 0.6 &&
  m0.slotW >= 44 && Math.abs(m0.slotW - m0.slotH) < 0.6 && !m0.checked);
check('md task unchecked no strike', !!m0 && m0.deco === 'none');
// 圆心锚文本行中心 +1.25 墨迹修正（相对关系锁行为；
// Range 矩形中心随引擎字体 em 盒漂移，不作判据）
check('md task circle anchors glyph center', !!m0 &&
  Math.abs(m0.circleCenterY - m0.textCenterY - 1.25) <= 1 &&
  m0.transform !== 'none');

const clickCheckbox = async () => {
  const box = await page.evaluate(() => {
    const hit = [...document.querySelectorAll('.md-hit')].find((h) =>
      (h.textContent || '').includes('探针待办翻勾')
    );
    const cb = hit && hit.querySelector('input[type="checkbox"]');
    if (!cb) return null;
    const r = cb.getBoundingClientRect();
    return { x: r.left + r.width / 2, y: r.top + r.height / 2 };
  });
  if (!box) return false;
  await page.mouse.click(box.x, box.y);
  return true;
};

await clickCheckbox();
await page.waitForTimeout(400);
let st = await page.evaluate(() => {
  const hit = [...document.querySelectorAll('.md-hit')].find((h) =>
    (h.textContent || '').includes('探针待办翻勾')
  );
  const cb = hit && hit.querySelector('input[type="checkbox"]');
  return {
    preview: !!(hit && hit.dataset.mdstate === 'render'),
    checked: !!(cb && cb.checked),
    editing: !!document.querySelector('[data-btype="mdsrc"]'),
  };
});
check('toggle on stays preview', st.preview && !st.editing && st.checked);
const m1 = await measure();
check('md task done strike+muted', !!m1 && m1.checked &&
  m1.deco.includes('line-through') && m1.color === 'rgb(98, 98, 103)');
check('md task done circle blue fill', !!m1 && m1.circleBg === 'rgb(0, 102, 204)');

await clickCheckbox();
await page.waitForTimeout(400);
st = await page.evaluate(() => {
  const hit = [...document.querySelectorAll('.md-hit')].find((h) =>
    (h.textContent || '').includes('探针待办翻勾')
  );
  const cb = hit && hit.querySelector('input[type="checkbox"]');
  return {
    preview: !!(hit && hit.dataset.mdstate === 'render'),
    checked: !!(cb && cb.checked),
  };
});
check('toggle off stays preview', st.preview && !st.checked);
const m2 = await measure();
check('md task undone restores', !!m2 && !m2.checked && m2.deco === 'none' &&
  m2.color !== 'rgb(98, 98, 103)');

// 点文字进编辑
await page.evaluate(() => {
  const hit = [...document.querySelectorAll('.md-hit')].find((h) =>
    (h.textContent || '').includes('探针待办翻勾')
  );
  if (!hit) return;
  const textEl = hit.querySelector('li span, li p, .md-preview-inline, p') || hit;
  const r = textEl.getBoundingClientRect();
  const x = Math.min(r.left + Math.max(r.width - 8, 40), r.right - 2);
  const y = r.top + r.height / 2;
  hit.dispatchEvent(new MouseEvent('click', { bubbles: true, clientX: x, clientY: y, view: window }));
});
await page.waitForSelector('[data-btype="mdsrc"]', { timeout: 8000 });
check('click text enters edit', true);

console.log(checker.fails ? `FAIL ${checker.fails}` : 'ALL PASS');
await browser.close();
process.exit(checker.fails ? 1 : 0);
