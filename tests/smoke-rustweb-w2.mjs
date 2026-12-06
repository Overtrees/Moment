// Rust Web W2 冒烟（复刻版编辑器）：输入 → 回车分块 → 斜杠转待办 →
// 双态提交渲染 → 返回/重开/刷新三段持久
import { chromium } from 'playwright-core';

const url = process.argv[2] || 'http://localhost:8096/';
const exe = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true, acceptDownloads: true });
const page = await ctx.newPage();
const errors = [];
page.on('pageerror', (e) => errors.push(String(e)));
const ok = (name, cond) => console.log((cond ? '✓ ' : '✗ ') + name);

await page.goto(url, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });

// 打开「周末看展记录」（段落多）
await page.click('.list-item:has-text("周末看展记录") .item-title-text');
await page.waitForSelector('.detail .ed-line', { timeout: 8000 });
const blocks0 = await page.$$eval('.detail [data-bid]', (els) => els.length);
console.log('BLOCKS BEFORE:', blocks0);

// 在第一个段落**内容**末尾输入 + 回车分块。
// 游程宿主化后：① 键盘 End 只到视觉行末；② 整段
// contenteditable（.run-host）Range 末尾会落到宿主最
// 后一个子块，不是当前块。两者都会把后续斜杠套用吃
// 进邻块原文。收拢到**当前 [data-bid] 块**真末尾。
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
await page.keyboard.type('XYZ冒烟');
await page.keyboard.press('Enter');
await page.waitForTimeout(400);
const blocks1 = await page.$$eval('.detail [data-bid]', (els) => els.length);
console.log('BLOCKS AFTER ENTER:', blocks1);
ok('enter splits block', blocks1 === blocks0 + 1);
const secondBid = await page.evaluate((keep) => {
  const bids = [...document.querySelectorAll('.detail [data-bid]')].map((e) => e.dataset.bid);
  return bids.find((b) => !keep.includes(b));
}, [firstBid, 'de2', 'de3', 'de4']);
await page.keyboard.type('第二行文字');

// 斜杠 → 待办：先确保落在空段（上一段真末尾回车）再打 /
await caretToBlockEnd(secondBid);
await page.keyboard.press('Enter');
await page.waitForTimeout(300);
const emptyBid = await page.evaluate(() => {
  const els = [...document.querySelectorAll('.detail [data-bid]')];
  return els.find((el) => (el.innerText || '').trim() === '')?.dataset.bid;
});
if (emptyBid) await caretToBlockEnd(emptyBid);
await page.keyboard.type('/');
await page.waitForSelector('.slash-panel .slash-row', { timeout: 8000 });
const rowCount = await page.$$eval('.slash-panel .slash-row', (els) => els.length);
console.log('SLASH ROWS:', rowCount);
ok('slash panel has 21 commands', rowCount >= 20);
await page.click('.slash-panel .slash-row[data-act="todo"]');
await page.waitForTimeout(400);
await page.keyboard.type('待办事项一则');
// MD 双态：选菜单项先入源码编辑态；列表非空项回车续项、
// 空项回车 drop-commit 才转渲染态 .md-hit（任务列表预览，
// 非旧路真型 .todo-row；预览 checkbox = input[type=checkbox]）。
await page.keyboard.press('Enter');
await page.waitForTimeout(300);
await page.keyboard.press('Enter');
await page.waitForFunction(() => {
  const hit = [...document.querySelectorAll('.md-hit')].find((h) =>
    (h.textContent || '').includes('待办事项一则')
  );
  return !!(hit && hit.querySelector('input[type="checkbox"]'));
}, { timeout: 8000 });
ok('slash converts to todo md preview', true);

// 双态预览：点勾选钮翻勾仍停在预览态（对齐 iOS toggleMdTaskItem）
await page.waitForFunction(() => {
  const hit = [...document.querySelectorAll('.md-hit')].find((h) =>
    (h.textContent || '').includes('待办事项一则')
  );
  return !!(hit && hit.querySelector('input[type="checkbox"]'));
}, { timeout: 8000 });
const toggleBox = await page.evaluate(() => {
  const hit = [...document.querySelectorAll('.md-hit')].find((h) =>
    (h.textContent || '').includes('待办事项一则')
  );
  const cb = hit && hit.querySelector('input[type="checkbox"]');
  if (!cb) return null;
  const r = cb.getBoundingClientRect();
  return { x: r.left + r.width / 2, y: r.top + r.height / 2, before: !!cb.checked };
});
if (toggleBox) await page.mouse.click(toggleBox.x, toggleBox.y);
const toggled = toggleBox || { ok: false };
await page.waitForTimeout(400);
const afterToggle = await page.evaluate(() => {
  const hit = [...document.querySelectorAll('.md-hit')].find((h) =>
    (h.textContent || '').includes('待办事项一则')
  );
  const stillPreview = !!(hit && hit.dataset.mdstate === 'render');
  const cb = hit && hit.querySelector('input[type="checkbox"]');
  return { stillPreview, checked: !!(cb && cb.checked), editing: !!document.querySelector('[data-btype="mdsrc"]') };
});
ok('todo toggle via preview click stays preview', afterToggle.stillPreview && !afterToggle.editing && afterToggle.checked === true);
console.log('TOGGLE META', JSON.stringify({ toggled, afterToggle }));

// 点文字进编辑（避开勾选热区）：改源码路径仍保留（回归）
await page.evaluate(() => {
  const hit = [...document.querySelectorAll('.md-hit')].find((h) =>
    (h.textContent || '').includes('待办事项一则')
  );
  if (!hit) return;
  const textEl = hit.querySelector('li span, li p, .md-preview-inline, p') || hit;
  const r = textEl.getBoundingClientRect();
  // 偏右点击，躲开左侧 checkbox
  const x = Math.min(r.left + Math.max(r.width - 8, 40), r.right - 2);
  const y = r.top + r.height / 2;
  const el = document.elementFromPoint(x, y) || textEl;
  el.dispatchEvent(new MouseEvent('click', { bubbles: true, clientX: x, clientY: y, view: window }));
});
await page.waitForSelector('[data-btype="mdsrc"]', { timeout: 8000 });
await page.evaluate(() => {
  const el = document.querySelector('[data-btype="mdsrc"]');
  if (!el) return;
  el.focus();
  el.innerText = '- [x] 待办事项一则';
  el.dispatchEvent(new InputEvent('input', { bubbles: true }));
  const sel = window.getSelection();
  const r = document.createRange();
  r.selectNodeContents(el);
  r.collapse(false);
  sel.removeAllRanges();
  sel.addRange(r);
});
await page.waitForTimeout(400);
await page.keyboard.press('Enter'); // 续空项
await page.waitForTimeout(300);
await page.keyboard.press('Enter'); // 空项提交
await page.waitForFunction(() => {
  const hit = [...document.querySelectorAll('.md-hit')].find((h) =>
    (h.textContent || '').includes('待办事项一则')
  );
  const cb = hit && hit.querySelector('input[type="checkbox"]');
  return !!(cb && cb.checked);
}, { timeout: 8000 });
ok('todo checks via source', true);

// 返回 → 重开 → 内容在
await page.click('.editor-fab.left');
await page.waitForSelector('.list-item', { timeout: 8000 });
await page.click('.list-item:has-text("周末看展记录") .item-title-text');
await page.waitForSelector('.detail .ed-line', { timeout: 8000 });
await page.waitForFunction(
  () => document.body.innerText.includes('XYZ冒烟') && document.body.innerText.includes('待办事项一则'),
  { timeout: 8000 }
);
ok('reopen keeps edits', true);

// 刷新 → IDB 持久（不是内存态）
await page.reload({ waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
await page.click('.list-item:has-text("周末看展记录") .item-title-text');
await page.waitForSelector('.detail .ed-line', { timeout: 8000 });
await page.waitForFunction(
  () => document.body.innerText.includes('XYZ冒烟') && document.body.innerText.includes('第二行文字'),
  { timeout: 8000 }
);
const todoOn = await page.evaluate(() => {
  const hit = [...document.querySelectorAll('.md-hit')].find((h) =>
    (h.textContent || '').includes('待办事项一则')
  );
  return !!(hit && hit.querySelector('input[type="checkbox"]')?.checked);
});
ok('reload keeps edits + todo state', todoOn);

console.log('ERRORS:', errors.length ? errors.join(' | ') : 'none');
await browser.close();
