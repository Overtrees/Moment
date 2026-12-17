// 线 G Web 同病实测：卡片-only 笔记点下方空白新建行后光标行
// 是否自动上推至键盘顶缘之上（与 iOS kb-card-blank 同组合）。
// 键盘以视口收缩模拟（852→500，vv 顶缘即键盘顶缘，线 F 同法）。
// 判据：建行落定后 caretBottom ≤ vvBottom-12（令牌边距）且
// 未达标时须真抵滚动上限（scrollY==maxScroll），有余量未推
// 即钳制判定与实际落点脱钩。
// 用法: node probe_card_blank_kb.mjs [baseURL]
import { execSync } from 'node:child_process';
import { baseArg, makeChecker, launchBrowser, mobilePage } from './lib/harness.mjs';

const url = baseArg('https://canopies-moment.pages.dev/');

execSync(`python3 - <<'PYEOF'
import json, zipfile
def card(bid, text):
    return {"id": bid, "type": "callout", "calloutType": "note",
            "children": [{"text": text}]}
memos = [{
    "id": "cardblank-a", "title": "卡片空白建行",
    "doc": [card(f"cbc-{i}", f"卡片第{i}张正文，带面段落占位高度，模拟只有卡片的笔记正文区，下方空白点按新建一行。") for i in range(5)],
    "pinned": False,
    "createdAt": "2026-12-17T09:00:00+08:00",
    "updatedAt": "2026-12-17T09:00:00+08:00",
}]
z = zipfile.ZipFile('/tmp/cardblank_probe.zip', 'w')
z.writestr('memos.json', json.dumps({"version": 2, "memos": memos}, ensure_ascii=False))
z.writestr('manifest.json', json.dumps({"version": 1, "attachments": {}}, ensure_ascii=False))
z.close()
print('cardblank_probe.zip ready')
PYEOF`);

const browser = await launchBrowser();
const { page } = await mobilePage(browser, { ctx: { acceptDownloads: true } });
const { ok, done } = makeChecker('eq');
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function measure(tag) {
  const m = await page.evaluate(() => {
    const sel = window.getSelection();
    let caret = null;
    if (sel && sel.rangeCount) {
      const probe = document.createRange();
      probe.setStart(sel.focusNode, sel.focusOffset);
      probe.collapse(true);
      const rects = probe.getClientRects();
      const r = rects && rects.length ? rects[rects.length - 1] : probe.getBoundingClientRect();
      caret = { top: Math.round(r.top), bottom: Math.round(r.bottom), h: Math.round(r.height) };
    }
    const vv = window.visualViewport;
    const vvBottom = vv ? Math.round((vv.offsetTop || 0) + vv.height) : window.innerHeight;
    const maxScroll = Math.max(0, document.documentElement.scrollHeight - window.innerHeight);
    const anchor = sel && sel.focusNode
      ? (sel.focusNode.nodeType === 1 ? sel.focusNode : sel.focusNode.parentElement) : null;
    const bid = anchor && anchor.closest ? (anchor.closest('[data-bid]')?.dataset.bid || '') : '';
    return {
      caret, vvBottom, gap: caret ? vvBottom - caret.bottom : -999,
      scrollY: Math.round(window.scrollY), maxScroll: Math.round(maxScroll),
      innerH: window.innerHeight, bid,
    };
  });
  console.log(`cardblank ${tag}`, JSON.stringify(m));
  return m;
}

await page.goto(url, { waitUntil: 'domcontentloaded' });
await page.waitForSelector('h1.page-title', { timeout: 20000 });
await sleep(2500);
// 导入测试篇（备份与恢复）
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await sleep(800);
const fileInput = await page.$('input[type="file"]');
await fileInput.setInputFiles('/tmp/cardblank_probe.zip');
await sleep(2000);
await page.click('text=合并导入');
await sleep(2500);
console.log('cardblank after-import', (await page.evaluate(() => document.body.innerText.slice(0, 300))).replace(/\n/g, ' | '));
await page.goto(url, { waitUntil: 'domcontentloaded' });
await page.waitForSelector('h1.page-title', { timeout: 20000 });
await sleep(2500);
console.log('cardblank home', (await page.evaluate(() => document.body.innerText.slice(0, 400))).replace(/\n/g, ' | '));
const expand = await page.$('text=展开');
if (expand) { await expand.click(); await sleep(1200); }
await page.click('text=卡片空白建行');
await sleep(2500);

// 滚末卡入下半屏并真点末卡落焦
await page.evaluate(() => {
  const cards = document.querySelectorAll('[data-bid^="cbc-"]');
  const last = cards[cards.length - 1];
  if (last) {
    const r = last.getBoundingClientRect();
    window.scrollBy(0, r.bottom - 640);
  }
});
await sleep(600);
const cardBox = await page.evaluate(() => {
  const cards = document.querySelectorAll('[data-bid^="cbc-"]');
  const last = cards[cards.length - 1];
  const r = last.getBoundingClientRect();
  return { x: Math.round(r.left + 60), y: Math.round(r.top + r.height / 2), bottom: Math.round(r.bottom) };
});
console.log('cardblank cardbox', JSON.stringify(cardBox));
await page.touchscreen.tap(cardBox.x, cardBox.y);
await sleep(1200);
await measure('cardtap');
// 键盘收缩模拟
await page.setViewportSize({ width: 393, height: 500 });
await sleep(1200);
await measure('kb-shrink');
// 点末卡下方空白建行：先滚末卡底至 vvBottom-44（空白点
// kbTop-16 必落卡下热区、新行光标须真补推才达标）
await page.evaluate(() => {
  const cards = document.querySelectorAll('[data-bid^="cbc-"]');
  const last = cards[cards.length - 1];
  const r = last.getBoundingClientRect();
  window.scrollBy(0, r.bottom - (500 - 44));
});
await sleep(600);
const blankPt = await page.evaluate(() => {
  const cards = document.querySelectorAll('[data-bid^="cbc-"]');
  const last = cards[cards.length - 1];
  const r = last.getBoundingClientRect();
  return { x: Math.round(r.left + 60), y: 500 - 16, cardBottom: Math.round(r.bottom) };
});
console.log('cardblank blankpt', JSON.stringify(blankPt));
await page.touchscreen.tap(blankPt.x, blankPt.y);
await sleep(500);
await measure('blank-s1');
await sleep(800);
const fin = await measure('blank');
ok(fin.caret && fin.gap >= 10, 'blank-visible caretBottom<=vvBottom-12(+tol)', `gap=${fin.gap} caretBottom=${fin.caret?.bottom} vvBottom=${fin.vvBottom}`);
const atLimit = fin.scrollY >= fin.maxScroll - 1;
ok(fin.gap >= 10 || atLimit, 'blank-clampconsist 未达标须真抵滚动上限', `scrollY=${fin.scrollY} maxScroll=${fin.maxScroll} atLimit=${atLimit ? 1 : 0}`);
// 续打一字复量
await page.keyboard.type('续');
await sleep(1000);
const typed = await measure('typed');
ok(typed.caret && typed.gap >= 10, 'typed-visible', `gap=${typed.gap}`);
await page.screenshot({ path: '/tmp/cardblank-web.png' });
done('CARDBLANK');
await browser.close();
