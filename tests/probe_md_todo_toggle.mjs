// MD 预览态待办点钮翻勾探针：仍停在 preview，点文字进编辑。
import { chromium } from 'playwright-core';

const url = process.argv[2] || 'http://localhost:8096/';
const exe = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const page = await (await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true })).newPage();
const ok = (name, cond) => console.log((cond ? '✓ ' : '✗ ') + name);
let failed = 0;
const check = (name, cond) => { ok(name, cond); if (!cond) failed++; };

await page.goto(url, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
await page.click('.list-item:has-text("周末看展记录") .item-title-text');
await page.waitForSelector('.detail .ed-line', { timeout: 8000 });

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

console.log(failed ? `FAIL ${failed}` : 'ALL PASS');
await browser.close();
process.exit(failed ? 1 : 0);
