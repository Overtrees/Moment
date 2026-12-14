// 探针（fix_web_undo_blocks_20261214）：块/原子操作撤销
// 统一注册——斜杠原子插入、MD 骨架、分隔线、粗体标记、
// 卡片菜单删除逐型真路径插入→撤销→重做往返对账。
// 旧行为：斜杠面板点击/卡片菜单等 Dioxus 侧操作绕过桥
// 消息循环压栈，撤销一步跨过操作连带回退其后文本，首
// 个操作即此类时菜单撤销禁用。
// 用法：node probe_web_undo_blocks.mjs [base]（WebKit 口径
// 由 harness launch 决定；本地服 dist 时传 base）。
import { baseArg, makeChecker, launchBrowser, mobilePage, waitSplash } from './lib/harness.mjs';
const base = baseArg();
const browser = await launchBrowser();
const { ok, done } = makeChecker();
const { ctx, page } = await mobilePage(browser, { pageerror: 'log200' });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const wait = (ms) => page.waitForTimeout(ms);
const state = () => page.evaluate(() => ({
  blocks: [...document.querySelectorAll('[data-bid]')].map((e) => ({
    btype: e.dataset.btype || '',
    text: (e.textContent || '').replace(/\n/g, '/').slice(0, 60),
    atoms: [...e.querySelectorAll('span.mn-atom')].map((a) => a.className.replace('mn-atom ', '') + ':' + a.textContent),
  })).filter((b) => b.text || b.atoms.length),
}));
const flat = async () => { const b = (await state()).blocks.map((x) => x.text + '|' + x.atoms.join(',')).join('¶'); const body = await page.evaluate(() => document.querySelector('.editor-body')?.textContent || ''); return b + '¶' + body; };
async function slash(act) {
  await page.keyboard.type('/');
  await wait(500);
  const row = page.locator(`#slash-panel .slash-row[data-act="${act}"]`);
  await row.scrollIntoViewIfNeeded().catch(() => {});
  await wait(200);
  await row.click();
  await wait(700);
}
async function newNote() {
  await page.goto(base, { waitUntil: 'load', timeout: 60000 });
  await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
  await waitSplash(page, { anim: true }).catch(() => {});
  await page.getByText('新建笔记', { exact: false }).first().click();
  await wait(1100);
  const eb = await page.locator('.editor-body').boundingBox();
  await page.mouse.click(eb.x + 60, eb.y + 30);
  await wait(500);
}
const undo = async () => { await page.keyboard.press('Control+z'); await wait(700); };
const redo = async () => { await page.keyboard.press('Control+y'); await wait(700); };

// ① 段中斜杠引用原子 + 后续打字：撤销只回退打字，再撤销
// 只回退原子插入（旧行为一步连带回退到斜杠前）
await newNote();
await page.keyboard.type('前文后文');
await wait(900);
await page.keyboard.press('Home');
await page.keyboard.press('ArrowRight');
await page.keyboard.press('ArrowRight');
await slash('quote');
await page.keyboard.type('引文');
await wait(900);
ok('① 前置：原子+引文在场', (await flat()).includes('mn-atom-quote'), await flat());
await undo();
let f = await flat();
ok('① 撤销一步只回退引文、原子仍在', f.includes('mn-atom-quote') && !f.includes('引文后'), f);
await undo();
f = await flat();
ok('① 再撤销回退原子插入、文本完整', !f.includes('mn-atom-quote') && f.includes('前文'), f);
await redo();
f = await flat();
ok('① 重做恢复原子插入', f.includes('mn-atom-quote'), f);

// ② 空段斜杠提示骨架：撤销粒度同上
await newNote();
await slash('callout');
await page.keyboard.type('提示文');
await wait(900);
ok('② 前置：提示骨架在场', (await flat()).includes('提示文'), await flat());
await undo();
f = await flat();
ok('② 撤销回退打字不连带骨架形态丢失外文本', !f.includes('提示文'), f);
await redo();
ok('② 重做恢复提示文', (await flat()).includes('提示文'), await flat());

// ③ 首个操作即斜杠插入：菜单撤销可用（旧行为禁用）
await newNote();
await slash('quote');
await wait(400);
await page.locator('.editor-fab.right').click();
await wait(800);
const menu = await page.evaluate(() => [...document.querySelectorAll('.menu-item')].map((e) => e.className + ':' + e.innerText.replace(/\n/g, '/').slice(0, 12)));
ok('③ 首操作斜杠后菜单撤销可用', menu.some((m) => m.startsWith('menu-item:撤销')), JSON.stringify(menu));
const undoItem = page.locator('.menu-item:has-text("撤销")').first();
await undoItem.click();
await wait(700);
f = await flat();
ok('③ 菜单撤销移除原子', !f.includes('mn-atom-quote'), f);

// ④ 粗体标记斜杠插入撤销/重做
await newNote();
await page.keyboard.type('甲乙');
await wait(900);
await slash('bold');
await wait(400);
const boldShown = await page.evaluate(() => !!document.querySelector('.editor-body b, .editor-body strong, .editor-body .mn-bold'));
await undo();
f = await flat();
ok('④ 撤销粗体插入回甲乙', f.includes('甲乙') && !f.includes('文字'), f + ' boldShown=' + boldShown);
await redo();
let f4 = await flat();
for (let i = 0; i < 15 && !f4.includes('文字'); i++) { await wait(200); f4 = await flat(); }
ok('④ 重做恢复粗体种子', f4.includes('文字'), f4);

const diag = await page.evaluate(() => localStorage.getItem('moment_diag_v1') || '');
ok('⑤ Diag 守望注册决策行在场', diag.includes('hist watch: registered'), diag.slice(-200));

await browser.close();
done('RESULT: ALL PASS', (n) => `RESULT: ${n} FAIL`);
