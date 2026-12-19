// 探针：多行直送填充行数完整性（线 AU 2026-12-20）。
// 定因：insertText 多行不经 paste 事件，浏览器把游程段
// 元素逐行克隆成同 data-bid 多元素，bid 键同步只取首
// 段 → 其余行静默丢失（生产域 56 行填充缺 09–15 同族）。
// 锁行为（不锁实现）：①整段多行 insertText 56 行 →
// 盘上 56 块全行在位、DOM bid 唯一；②逐行打字中途
// 追加多行 insertText 批次 → 全行不丢不串；③重载后
// 全行仍在（盘上真值，非 DOM 假象）。自服务 dist。
import { makeChecker, launchBrowser, serveDist, distArg, sleep } from './lib/harness.mjs';
import { enableTruth, settleTruth } from './lib/truth.mjs';

const { base, server } = await serveDist({ dist: distArg() });
const browser = await launchBrowser();
const chk = makeChecker();
const ctx = await browser.newContext({ viewport: { width: 1440, height: 900 } });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
await enableTruth(ctx);
const page = await ctx.newPage();
page.on('pageerror', (e) => console.log('PAGEERROR', String(e).slice(0, 160)));

const pad = (i) => String(i).padStart(2, '0');
const line = (i) => `LINE-${pad(i)} 编号文本填充行`;
const ALL = Array.from({ length: 56 }, (_, k) => k + 1);

async function newNote() {
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item, .empty-state', { timeout: 20000 });
  await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 15000 }).catch(() => {});
  await sleep(400);
  await page.keyboard.press('n');
  await page.waitForSelector('.editor-body', { timeout: 15000 });
  await sleep(700);
  await page.locator('.blk-p.ed-line, .editor-body [data-bid]').first().click();
  await sleep(250);
}

async function measure(tag) {
  const dom = await page.evaluate(() => {
    const body = document.querySelector('.editor-body');
    const els = Array.from(body.querySelectorAll('[data-bid]'));
    const bids = els.map((e) => e.getAttribute('data-bid'));
    const t = body.innerText || '';
    const found = [];
    for (let i = 1; i <= 56; i++) if (t.includes('LINE-' + String(i).padStart(2, '0'))) found.push(i);
    return { bids: bids.length, uniq: new Set(bids).size, found };
  });
  const truth = await settleTruth(page, (t) => t && t.memos
    && t.memos.some((m) => JSON.stringify(m.doc || []).includes('LINE-56')), 8000);
  let disk = { blocks: 0, found: [] };
  if (truth && truth.memos) {
    const memo = truth.memos.find((m) => JSON.stringify(m.doc || []).includes('LINE-01'));
    if (memo) {
      const all = JSON.stringify(memo.doc || []);
      disk = {
        blocks: (memo.doc || []).length,
        found: ALL.filter((i) => all.includes(`LINE-${pad(i)}`)),
      };
    }
  }
  chk.ok(`${tag} DOM bid 唯一（无克隆段）`, dom.bids === dom.uniq, `bids=${dom.bids} uniq=${dom.uniq}`);
  chk.ok(`${tag} DOM 全行在位`, dom.found.length === 56,
    `found=${dom.found.length} missing=${ALL.filter((i) => !dom.found.includes(i)).join(',')}`);
  chk.ok(`${tag} 盘上全行在位`, disk.found.length === 56,
    `blocks=${disk.blocks} found=${disk.found.length} missing=${ALL.filter((i) => !disk.found.includes(i)).join(',')}`);
  return { dom, disk };
}

// A 整段多行 insertText
await newNote();
await page.keyboard.insertText(ALL.map(line).join('\n'));
await sleep(1500);
await measure('A 整段填充');

// B 逐行打字 + 中途追加多行批次（生产域 09–15 缺口形态）
await newNote();
for (let i = 1; i <= 8; i++) {
  await page.keyboard.type(line(i));
  await page.keyboard.press('Enter');
  await sleep(40);
}
await page.keyboard.insertText([9, 10, 11, 12, 13, 14, 15, 16].map(line).join('\n'));
await sleep(600);
await page.keyboard.press('Enter');
await sleep(200);
for (let i = 17; i <= 56; i++) {
  await page.keyboard.type(line(i));
  if (i < 56) { await page.keyboard.press('Enter'); await sleep(20); }
}
await sleep(1500);
await measure('B 追加批次');

// C 重载后盘上真值仍全行（非 DOM 假象）
const truthC = await settleTruth(page, (t) => t && t.memos
  && t.memos.some((m) => JSON.stringify(m.doc || []).includes('LINE-56')), 8000);
const memoC = truthC && truthC.memos.find((m) => JSON.stringify(m.doc || []).includes('LINE-56'));
await page.reload({ waitUntil: 'load' });
await page.waitForSelector('.list-item, .empty-state, .editor-body', { timeout: 20000 });
await sleep(800);
if (!(await page.locator('.editor-body').count())) {
  await page.goto(base + '?open=' + memoC.id, { waitUntil: 'load' });
  await page.waitForSelector('.editor-body', { timeout: 15000 });
  await sleep(700);
}
await measure('C 重载');

await browser.close();
server.close();
chk.finish();
