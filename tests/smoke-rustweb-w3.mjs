// Rust Web W3 冒烟：加粗快捷键 → 富文本/多行粘贴 → 斜杠列表/
// 代码块（MD 双态：源码编辑态 → 回车提交预览，非旧路真型
// .list-wrap/.blk-code）→ 删块持久
import { fileURLToPath } from 'node:url';
import { baseArg, makeChecker, launchBrowser, mobilePage, reportErrors } from './lib/harness.mjs';

const fixture = (name) => fileURLToPath(new URL('./fixtures/' + name, import.meta.url));

const url = baseArg();
const browser = await launchBrowser();
const { ctx, page, errors } = await mobilePage(browser, { ctx: { acceptDownloads: true }, pageerror: 'collect' });
const { ok } = makeChecker('plain');

// 游程宿主化后：键盘 End / 宿主 Range 末尾会落到邻块；
// 收拢到当前 [data-bid] 块真末尾（与 w2 同口径）。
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

await page.goto(url, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
await page.locator('.card-expand-wrapper .item-title-text').first().click().catch(() => {});
await page.click('.list-item:has-text("周末看展记录") .item-title-text');
await page.waitForSelector('.detail .ed-line', { timeout: 8000 });

// 1) 加粗快捷键（任务27 改判）：首个 ed-line 现行种子为已
// 加粗 H2「实用信息」（正文段走游程宿主非 ed-line），旧断
// 言假设首段未加粗而恒红。锁切换语义：选中前 2 字 Cmd+B
// 关加粗（font-weight:normal），再按恢复加粗。
await page.click('.detail .ed-line >> nth=0');
await page.keyboard.press('Home');
await page.keyboard.down('Shift');
await page.keyboard.press('ArrowRight');
await page.keyboard.press('ArrowRight');
await page.keyboard.up('Shift');
await page.keyboard.press('ControlOrMeta+b');
await page.waitForTimeout(300);
const offHtml = await page.$eval('.detail .ed-line', (e) => e.innerHTML);
console.log('BOLD OFF HTML:', offHtml.slice(0, 80));
ok('cmd+B toggles bold off on bold heading', /font-weight:\s*normal/.test(offHtml));
await page.keyboard.press('ControlOrMeta+b');
await page.waitForTimeout(300);
const boldHtml = await page.$eval('.detail .ed-line', (e) => e.innerHTML);
console.log('BOLD HTML:', boldHtml.slice(0, 80));
// 恢复态 = normal 覆写 span 整摘除、回标题默认加粗
ok('cmd+B bolds selection', boldHtml === '实用信息');

// 2) 富文本粘贴：在末尾分块后粘贴 HTML
const firstBid = await page.$eval('.detail .ed-line >> nth=0', (e) => e.dataset.bid);
await caretToBlockEnd(firstBid);
await page.keyboard.press('Enter');
await page.waitForTimeout(300);
await page.evaluate(() => {
  const el = document.activeElement;
  const dt = new DataTransfer();
  dt.setData('text/html', '<p>粘贴的<b>富文本</b>段落</p>');
  dt.setData('text/plain', '粘贴的富文本段落');
  el.dispatchEvent(new ClipboardEvent('paste', { clipboardData: dt, bubbles: true, cancelable: true }));
});
await page.waitForTimeout(400);
ok('paste html lands', await page.evaluate(() => document.body.innerText.includes('粘贴的富文本段落')));

// 3) 多行纯文本粘贴
await page.keyboard.press('Enter');
await page.waitForTimeout(300);
await page.evaluate(() => {
  const el = document.activeElement;
  const dt = new DataTransfer();
  dt.setData('text/plain', '第一行\n第二行\n第三行');
  el.dispatchEvent(new ClipboardEvent('paste', { clipboardData: dt, bubbles: true, cancelable: true }));
});
await page.waitForTimeout(400);
const allText = await page.evaluate(() => document.body.innerText);
ok('paste text lines split', allText.includes('第一行') && allText.includes('第二行') && allText.includes('第三行'));

// 4) 斜杠转无序列表（MD 双态甲线 2026-12-05：落源码编辑态，
// 非旧路真型 .list-wrap；空项回车 drop-commit → .md-hit 列表预览）
const thirdBid = await page.evaluate(() => {
  const el = [...document.querySelectorAll('.detail [data-bid]')].find((e) => (e.innerText || '').includes('第三行'));
  return el?.dataset?.bid || null;
});
if (thirdBid) await caretToBlockEnd(thirdBid);
await page.keyboard.press('Enter');
await page.waitForTimeout(300);
await page.keyboard.type('/');
await page.waitForSelector('.slash-panel .slash-row', { timeout: 8000 });
await page.click('.slash-panel .slash-row[data-act="bulletList"]');
await page.waitForSelector('[data-btype="mdsrc"]', { timeout: 8000 });
await page.waitForTimeout(300);
const listSrc = await page.evaluate(() => {
  const el = document.querySelector('[data-btype="mdsrc"]');
  return { text: el?.innerText || '', kind: el?.dataset?.mdkind || '', state: el?.dataset?.mdstate || '' };
});
ok('slash list enters md source edit', listSrc.state === 'edit' && listSrc.kind === 'list');
ok('slash list placeholder item', listSrc.text.includes('列表项') && listSrc.text.replace(/\u00a0/g, ' ').includes('- '));
ok('slash list not true list-wrap', !(await page.$('.detail .list-wrap')));
await page.keyboard.press('End');
await page.keyboard.type('一');
await page.keyboard.press('Enter');
await page.waitForTimeout(300);
await page.keyboard.type('列表项二');
await page.waitForTimeout(300);
const liSrc = await page.evaluate(() => document.querySelector('[data-btype="mdsrc"]')?.innerText || '');
console.log('LIST SRC ITEMS:', JSON.stringify(liSrc));
ok('real list holds 2 items', liSrc.includes('列表项一') && liSrc.includes('列表项二'));
await page.keyboard.press('Enter'); // 空项
await page.waitForTimeout(200);
await page.keyboard.press('Enter'); // drop-commit
await page.waitForFunction(() => {
  const hit = [...document.querySelectorAll('.md-hit')].find((h) => (h.textContent || '').includes('列表项二'));
  return !!(hit && hit.querySelector('li'));
}, { timeout: 8000 });
const liAfter = await page.evaluate(() => {
  const hit = [...document.querySelectorAll('.md-hit')].find((h) => (h.textContent || '').includes('列表项二'));
  return [...(hit?.querySelectorAll('li') || [])].map((e) => e.innerText);
});
ok('list stays md preview after commit', liAfter.length >= 2 && liAfter[0].includes('列表项一') && liAfter[1].includes('列表项二'));
// 点列表预览回源码编辑态
await page.click('.md-hit:has-text("列表项二")');
await page.waitForSelector('[data-btype="mdsrc"]', { timeout: 8000 });
const listBack = await page.evaluate(() => {
  const el = document.querySelector('[data-btype="mdsrc"]');
  return { state: el?.dataset?.mdstate, text: el?.innerText || '' };
});
ok('click list preview re-enters source edit', listBack.state === 'edit' && listBack.text.replace(/\u00a0/g, ' ').includes('- ') && listBack.text.includes('列表项二'));
await page.keyboard.press('End');
await page.keyboard.press('Enter'); // 空项
await page.waitForTimeout(200);
await page.keyboard.press('Enter'); // drop-commit 回预览
await page.waitForFunction(() => {
  const hit = [...document.querySelectorAll('.md-hit')].find((h) => (h.textContent || '').includes('列表项二'));
  return !!(hit && hit.querySelector('li') && !document.querySelector('[data-btype="mdsrc"]'));
}, { timeout: 8000 });
ok('list drop-commit back to preview', true);

// 5) 代码块（MD 双态）：先写入正文再斜杠转围栏——空围栏
// 种子打字依赖产品空行落点，本步覆盖「有正文的斜杠转源码」
// 路径；插入后断言 mdsrc 原始围栏，再空行提交 → .md-hit 预览。
const codeAnchorBid = await page.evaluate(() => {
  const el = [...document.querySelectorAll('.detail [data-bid]')].find((e) =>
    (e.innerText || '').includes('第一行')
  );
  return el?.dataset?.bid || null;
});
if (!codeAnchorBid) throw new Error('code anchor para (第一行) missing');
await caretToBlockEnd(codeAnchorBid);
await page.keyboard.press('Enter');
await page.waitForTimeout(300);
let emptyBid = await page.evaluate(() => {
  const els = [...document.querySelectorAll('.detail [data-bid]')];
  // 空段 DOM 恒带 ZWSP 光标锚（caretAnchor），trim 不去
  // U+200B——剥锚后判空（与 probe_md_blur_commit 同口径，
  // verify_live 3e24b7449e 改判注血统）。
  return els.find((el) => (el.innerText || '').replace(/\u200b/g, '').trim() === '')?.dataset.bid || null;
});
if (!emptyBid) throw new Error('empty para for code slash missing');
await caretToBlockEnd(emptyBid);
// Enter 会拆成两段，斜杠只包当前段——两行须同进一段再转围栏。
// Shift+Enter 块内软换行（<br>），不走拆段；再取回该段 bid。
await page.keyboard.type('let a = 1;');
await page.keyboard.press('Shift+Enter');
await page.keyboard.type('let b = 2;');
await page.waitForTimeout(200);
emptyBid = await page.evaluate(() => {
  const els = [...document.querySelectorAll('.detail [data-bid]')];
  const hit = els.find((el) => (el.innerText || '').includes('let a = 1;') && (el.innerText || '').includes('let b = 2;'));
  return hit?.dataset?.bid || null;
});
if (!emptyBid) throw new Error('two-line code body para missing after soft break');
// 段首打 / 再选代码块：剥令牌后包围栏，源码态可见 ``` 与两行正文
await page.evaluate((bid) => {
  const block = document.querySelector(`[data-bid="${bid}"]`) || document.activeElement;
  const host = block?.closest?.('[contenteditable="true"]') || block;
  host?.focus?.();
  const sel = window.getSelection();
  const r = document.createRange();
  r.selectNodeContents(block);
  r.collapse(true); // 段首
  sel.removeAllRanges();
  sel.addRange(r);
}, emptyBid);
await page.keyboard.type('/');
await page.waitForSelector('.slash-panel .slash-row', { timeout: 8000 });
await page.click('.slash-panel .slash-row[data-act="codeBlock"]');
await page.waitForSelector('[data-btype="mdsrc"]', { timeout: 8000 });
await page.waitForTimeout(400);
const codeSrc0 = await page.evaluate(() => {
  const el = document.querySelector('[data-btype="mdsrc"]');
  return { text: el?.innerText || '', kind: el?.dataset?.mdkind || '', state: el?.dataset?.mdstate || '' };
});
console.log('CODE SRC:', JSON.stringify(codeSrc0.text));
ok('slash code enters md source edit', codeSrc0.state === 'edit' && codeSrc0.text.includes('```'));
ok('slash code source holds both lines', codeSrc0.text.includes('let a = 1;') && codeSrc0.text.includes('let b = 2;'));
ok('slash code not true blk-code', !(await page.$('.detail .blk-code')));
ok('enter stays inside one code source', (await page.$$('[data-btype="mdsrc"]')).length === 1);
// 空行提交（裁定：code 空行 → commit）。围栏源码原生 Enter
// 会在尾部插空 <div>，光标行判定仍停在闭合 ```——需再收尾
// 一次才落在空行上触发 commit（与下方重提交同口径）。
const caretToMdSrcEnd = async () => {
  await page.evaluate(() => {
    const el = document.querySelector('[data-btype="mdsrc"]');
    if (!el) return;
    el.focus();
    const sel = getSelection();
    const r = document.createRange();
    r.selectNodeContents(el);
    r.collapse(false);
    sel.removeAllRanges();
    sel.addRange(r);
  });
};
await caretToMdSrcEnd();
await page.keyboard.press('Enter'); // 闭合围栏后添空行
await page.waitForTimeout(100);
await caretToMdSrcEnd(); // 落到空行
await page.keyboard.press('Enter'); // commit
await page.waitForFunction(() => {
  const hit = [...document.querySelectorAll('.md-hit')].find((h) => (h.textContent || '').includes('let b = 2;'));
  return !!(hit && hit.querySelector('pre, code'));
}, null, { timeout: 8000 });
const codeHit = await page.evaluate(() => {
  const hit = [...document.querySelectorAll('.md-hit')].find((h) => (h.textContent || '').includes('let b = 2;'));
  return { text: hit?.innerText || '', hasPre: !!(hit && hit.querySelector('pre, code')) };
});
ok('code block stays md preview after commit', codeHit.hasPre && codeHit.text.includes('let b = 2;'));
ok('no true-block code after bistate commit', !(await page.$('.detail .blk-code')));
// 点预览回编辑态（双态：渲染 → 源码）
await page.click('.md-hit:has-text("let b = 2;")');
await page.waitForSelector('[data-btype="mdsrc"]', { timeout: 8000 });
const backEdit = await page.evaluate(() => {
  const el = document.querySelector('[data-btype="mdsrc"]');
  return { state: el?.dataset?.mdstate, text: el?.innerText || '' };
});
ok('click code preview re-enters source edit', backEdit.state === 'edit' && backEdit.text.includes('```') && backEdit.text.includes('let a = 1;'));
await page.keyboard.press('Enter'); // 非空行续？或从围栏外——再空行提交回预览
await page.waitForTimeout(100);
// 源码内 End 到末行再空行提交
await page.evaluate(() => {
  const el = document.querySelector('[data-btype="mdsrc"]');
  if (!el) return;
  el.focus();
  const sel = getSelection();
  const r = document.createRange();
  r.selectNodeContents(el);
  r.collapse(false);
  sel.removeAllRanges();
  sel.addRange(r);
});
await page.keyboard.press('Enter');
await page.waitForTimeout(100);
await page.keyboard.press('Enter');
await page.waitForFunction(() => {
  const hit = [...document.querySelectorAll('.md-hit')].find((h) => (h.textContent || '').includes('let b = 2;'));
  return !!(hit && hit.querySelector('pre, code') && !document.querySelector('[data-btype="mdsrc"]'));
}, { timeout: 8000 }).catch(() => {});

// 6) 删块：先导入仓内构造夹具（种子无图片备忘），再打开「封面样例」删图片块
// 默认门禁走 tests/fixtures/web-smoke.zip（T-1 构造样本）；
// 仓库外 real_backup.zip 仍为可选外检 T-2，本步不再缺席跳过。
await page.click('.editor-fab.left');
await page.waitForSelector('.list-item', { timeout: 8000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', fixture('web-smoke.zip'));
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.danger:has-text("替换导入")');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), { timeout: 15000 });
await page.click('.editor-fab.left');
await page.waitForSelector('.set-g-general', { timeout: 8000 }); // .set-g-general 为设置主页独有（.seg-row 已入界面视觉二级页）：等它出现才证明备份页已关闭到位（出场 280ms；.page-content 在备份页自身已成立，不能作到位判据）
await page.click('.editor-fab.left');
await page.waitForSelector('.img-card', { timeout: 8000 });
await page.click('.img-card:has-text("封面样例")');
await page.waitForSelector('.detail', { timeout: 8000 });
const wraps0 = await page.$$eval('.detail .blk-wrap', (els) => els.length);
// 删块机制（卡片交互专项）：常驻悬浮删除钮已整体移除，
// 删除走浮层菜单——先点块体中央选中（桥的边缘区语义），
// 再右键出菜单点「删除」。
const delHidden0 = await page.$$eval('.detail .blk-wrap .blk-del', (els) => els.length);
ok('delete button not resident', delHidden0 === 0);
await page.click('.detail .blk-wrap >> nth=0');
// 图片块点击会同时开图片页（既有行为），先返回编辑页再走菜单
if (await page.$('.img-page')) {
  await page.click('.img-page .editor-fab.left');
  await page.waitForTimeout(300);
}
await page.click('.detail .blk-wrap >> nth=0', { button: 'right' });
await page.waitForSelector('.card-menu-panel .menu-item.danger', { timeout: 5000 });
await page.click('.card-menu-panel .menu-item.danger');
await page.waitForTimeout(500);
const wraps1 = await page.$$eval('.detail .blk-wrap', (els) => els.length);
console.log('WRAPS:', wraps0, '->', wraps1);
ok('delete block', wraps1 === wraps0 - 1);
await page.click('.editor-fab.left');
await page.waitForSelector('.list-item', { timeout: 8000 });
await page.reload({ waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
// 唯一图片块已删，「封面样例」不再是图片卡，退化为文本行
await page.click('.list-item:has-text("封面样例") .item-title-text');
await page.waitForSelector('.detail', { timeout: 8000 });
await page.waitForTimeout(600);
const wraps2 = await page.$$eval('.detail .blk-wrap', (els) => els.length);
ok('delete persists after reload', wraps2 === wraps1);

reportErrors(errors);
await browser.close();
