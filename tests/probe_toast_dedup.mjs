// 专用探针（尾巴1，L2/nightly/behavior）：toast 失败面
// 顶替/计时/全局错误 + 附件去重并发与键面行为锁。
// 与 probe_attachment_failures 分工：彼锁单发失败文案/
// 整批一次/顺序去重/无上限；本支锁彼未覆面——
//  ① 新失败顶替旧条后旧消失计时不误关新条（同值校验）；
//  ② 同文重复失败重置计时（seq 推进）；
//  ③ 全局 error/rejection 投 toast、同文错误每会话只投
//     一次、异文顶替；超长错误文案不撑爆呈现面；
//  ④ 并发同文件双添加（双 spawn 漏斗竞态）仍去重为
//     一份字节一登记；
//  ⑤ 去重键面：异名同字节各存、异型同名同字节各存；
//  ⑥ 存量无 hash 条目命中复用并回填指纹；
//  ⑦ 清单指纹命中但字节漂移（碰撞形）逐字节复核不
//     误认、新存且旧字节不动；
//  ⑧ 媒体路同图二次添加画廊两项共引同一 fid。
// 断言落 DOM toast（文案+data-seq）/存储真值回读
// （__mnTruth + IDB attachments 字节），不锁代码。
// 失败注入同 probe_attachment_failures：Blob.stream
// 按名拒、IDB attachments put 按开关抛 QuotaExceeded。
// 用法：node probe_toast_dedup.mjs [baseURL|distDir]
import { chromium } from 'playwright-core';
import { makeChecker, zipStore, serveArg, L } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
import { enableTruth, readTruth, settleTruth } from './lib/truth.mjs';

const checker = makeChecker('fail');
const { ok } = checker;
const { base, server } = await serveArg({ port: 8191, host: '127.0.0.1' });
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const PNG = Buffer.from('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==', 'base64');
// fnv1a_64 十六进制（core content_hash 同口径，碰撞夹具用）
const fnv = (buf) => {
  let h = 0xcbf29ce484222325n;
  for (const b of buf) { h ^= BigInt(b); h = (h * 0x100000001b3n) & 0xffffffffffffffffn; }
  return h.toString(16).padStart(16, '0');
};
const COLL_NEW = Buffer.from('collision-new!');
const ts = new Date().toISOString();
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: ts, memos: [
    { id: 'td-memo', title: 'toast去重探针', pinned: false, createdAt: ts, updatedAt: ts, doc: [
      para('td-p1', '首段'), { id: 'td-gal', type: 'gallery', attrs: { items: [] }, children: [] },
      // 存量/碰撞夹具须被 doc 引用，否则导入/冷启孤儿回收摘除（产品口径）
      { id: 'td-legacy', type: 'attachment', attrs: { fileId: 'att-legacy' }, name: 'legacy.txt', status: 'done', image: false, children: [] },
      { id: 'td-coll', type: 'attachment', attrs: { fileId: 'att-coll' }, name: 'coll.txt', status: 'done', image: false, children: [] },
      para('td-p2', '尾段')] }] }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {
    'att-legacy': { name: 'legacy.txt', type: 'text/plain' },
    'att-coll': { name: 'coll.txt', type: 'text/plain', hash: fnv(COLL_NEW), size: COLL_NEW.length },
  } }) },
  { name: 'attachments/att-legacy', data: Buffer.from('legacy-bytes') },
  { name: 'attachments/att-coll', data: Buffer.from('collision-old!') },
]);
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true, isMobile: true });
await enableTruth(ctx);
await ctx.addInitScript(() => {
  localStorage.setItem('moment_hint_editor_v1', '1');
  const origStream = Blob.prototype.stream;
  Blob.prototype.stream = function () {
    if (this.name && this.name.includes('conc')) {
      // 并发竞态窗放大：首块延迟 900ms，双 spawn 均在
      // 任一登记前读 manifest 快照（真实大文件指纹窗同形）
      const inner = origStream.call(this).getReader();
      let first = true;
      return new ReadableStream({ async pull(c) {
        if (first) { first = false; await new Promise((r) => setTimeout(r, 900)); }
        const { done, value } = await inner.read();
        if (done) c.close(); else c.enqueue(value);
      } });
    }
    if (this.name && this.name.includes('readfail')) {
      return new ReadableStream({ pull(c) { c.error(new Error('probe read fail')); } });
    }
    return origStream.call(this);
  };
  const origPut = IDBObjectStore.prototype.put;
  IDBObjectStore.prototype.put = function (...a) {
    if (window.__failAttPut && this.name === 'attachments') throw new DOMException('probe quota', 'QuotaExceededError');
    return origPut.apply(this, a);
  };
});
const page = await ctx.newPage();
const pageErrors = [];
page.on('pageerror', (e) => pageErrors.push(String(e).slice(0, 200)));
const cdp = await ctx.newCDPSession(page);
const touch = (type, x, y) => cdp.send('Input.dispatchTouchEvent', { type, touchPoints: type === 'touchEnd' || type === 'touchCancel' ? [] : [{ x, y, id: 1 }] });
const toastState = () => page.evaluate(() => {
  const els = document.querySelectorAll('.fail-toast');
  const el = els[0];
  return { count: els.length, seq: el ? parseInt(el.dataset.seq, 10) || 0 : 0,
           text: el ? el.textContent.trim() : '',
           height: el ? el.getBoundingClientRect().height : 0 };
});
const waitToastSeq = (seq, want) => page.waitForFunction(([s, w]) => {
  const el = document.querySelector('.fail-toast');
  return !!el && (parseInt(el.dataset.seq, 10) || 0) === s && el.textContent.includes(w);
}, [seq, want], { timeout: 10000, polling: 100 }).then(() => true).catch(() => false);
const waitToastGone = (timeout = 9000) => page.waitForFunction(
  () => !document.querySelector('.fail-toast'),
  null, { timeout, polling: 150 }).then(() => true).catch(() => false);
const attBlocks = async () => {
  const truth = await readTruth(page);
  const m = ((truth && truth.memos) || []).find((x) => x.id === 'td-memo');
  return { doc: m ? m.doc : [], manifest: (truth && truth.manifest && truth.manifest.attachments) || {} };
};
const blocksNamed = async (name) => (await attBlocks()).doc.filter((b) => b.type === 'attachment' && b.name === name);
const attText = (fid) => page.evaluate(async (f) => {
  const db = await new Promise((res, rej) => { const r = indexedDB.open('moment-web'); r.onsuccess = () => res(r.result); r.onerror = () => rej(r.error); });
  const v = await new Promise((res) => { const rq = db.transaction('attachments', 'readonly').objectStore('attachments').get(f); rq.onsuccess = () => res(rq.result); rq.onerror = () => res(undefined); });
  if (!v) return null;
  if (v instanceof Blob) return await v.text();
  return new TextDecoder().decode(v instanceof ArrayBuffer ? v : new Uint8Array(v));
}, fid);
const attKeys = () => page.evaluate(async () => {
  const db = await new Promise((res, rej) => { const r = indexedDB.open('moment-web'); r.onsuccess = () => res(r.result); r.onerror = () => rej(r.error); });
  return new Promise((res) => { const rq = db.transaction('attachments', 'readonly').objectStore('attachments').getAllKeys(); rq.onsuccess = () => res(rq.result.map(String)); rq.onerror = () => res([]); });
});
const txt = (name, body) => ({ name, mimeType: 'text/plain', buffer: Buffer.from(body) });
async function enterEditing() {
  const cls = await page.evaluate(() => document.querySelector('[data-wrapbid="td-gal"]')?.className || '');
  if (cls.includes('card-editing')) return;
  const r = await page.evaluate(() => { const w = document.querySelector('[data-wrapbid="td-gal"]'); w.scrollIntoView({ block: 'center' }); const b = w.getBoundingClientRect(); return { cx: b.x + b.width / 2, cy: b.y + b.height / 2 }; });
  await touch('touchStart', r.cx, r.cy); await page.waitForTimeout(750);
  const editPt = await page.evaluate(() => { const b = [...document.querySelectorAll('.card-menu-panel .menu-item')].find((x) => !x.classList.contains('danger')); if (!b) return null; const q = b.getBoundingClientRect(); return { x: q.x + q.width / 2, y: q.y + q.height / 2 }; });
  await touch('touchEnd'); await page.waitForTimeout(650);
  if (editPt) await page.touchscreen.tap(editPt.x, editPt.y);
  await page.waitForTimeout(500);
}
async function pickMedia(files) {
  await enterEditing();
  const fcP = page.waitForEvent('filechooser', { timeout: 8000 }).catch(() => null);
  const pt = await page.evaluate(() => { const el = document.querySelector('[data-wrapbid="td-gal"] .gallery-empty-tile, [data-wrapbid="td-gal"] .gallery-add-bar'); if (!el) return null; el.scrollIntoView({ block: 'center' }); const r = el.getBoundingClientRect(); return { x: r.x + r.width / 2, y: r.y + r.height / 2 }; });
  if (pt) await page.touchscreen.tap(pt.x, pt.y);
  const fc = await fcP;
  if (fc) await fc.setFiles(files);
  return !!fc;
}

try {
  // ---- 导入夹具并打开 ----
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item, .img-card', { timeout: 30000 });
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 10000 });
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import', { state: 'attached', timeout: 10000 });
  await page.setInputFiles('#file-import', { name: 'toast_dedup.zip', mimeType: 'application/zip', buffer: fixtureZip });
  await page.waitForSelector('.backup-modal', { timeout: 10000 });
  await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
  await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 20000 });
  await page.goto(base + '?open=td-memo', { waitUntil: 'load' });
  await page.waitForSelector('.editor-body [data-wrapbid="td-gal"]', { timeout: 20000 });
  await page.waitForFunction(() => !document.getElementById('mn-splash'), null, { timeout: 20000, polling: 100 }).catch(() => {});
  await page.waitForSelector('#file-attach', { state: 'attached', timeout: 10000 }).catch(async () => {
    await page.click('.editor-fab.right');
    await page.waitForSelector('#file-attach', { state: 'attached', timeout: 10000 });
  });
  ok('基线：无失败 toast', (await toastState()).count === 0, JSON.stringify(await toastState()));

  // ---- ① 顶替计时：A 存储不足，2.5s 后 B 读失败顶替，
  // A 计时到点（A+4.6s）B 仍在，B 自身 4s 后消失 ----
  await page.evaluate(() => { window.__failAttPut = true; });
  const tA = Date.now();
  await page.setInputFiles('#file-attach', txt('t1.txt', 'toast-one'));
  ok('① A 存储不足 toast seq=1', await waitToastSeq(1, '存储空间不足'), JSON.stringify(await toastState()));
  await page.evaluate(() => { window.__failAttPut = false; });
  await page.waitForTimeout(Math.max(0, 2500 - (Date.now() - tA)));
  const tB = Date.now();
  await page.setInputFiles('#file-attach', txt('readfail-b.txt', 'toast-two'));
  ok('① B 读失败顶替 seq=2 单槽', await waitToastSeq(2, '附件保存失败')
    && (await toastState()).count === 1, JSON.stringify(await toastState()));
  await page.waitForTimeout(Math.max(0, 4700 - (Date.now() - tA)));
  const atAExpiry = await toastState();
  ok('① A 计时到点不误关 B（旧计时弃置）', atAExpiry.count === 1 && atAExpiry.seq === 2,
    JSON.stringify(atAExpiry));
  ok('① B 自身约 4s 后消失', await waitToastGone(Math.max(1000, 5200 - (Date.now() - tB))));

  // ---- ② 同文重复重置计时 ----
  await page.evaluate(() => { window.__failAttPut = true; });
  const tC = Date.now();
  await page.setInputFiles('#file-attach', txt('t2.txt', 'toast-three'));
  ok('② C 存储不足 seq=3', await waitToastSeq(3, '存储空间不足'), JSON.stringify(await toastState()));
  await page.waitForTimeout(Math.max(0, 2500 - (Date.now() - tC)));
  await page.setInputFiles('#file-attach', txt('t3.txt', 'toast-four'));
  ok('② 同文再投 seq=4（重置）', await waitToastSeq(4, '存储空间不足'), JSON.stringify(await toastState()));
  await page.waitForTimeout(Math.max(0, 4700 - (Date.now() - tC)));
  ok('② 首投计时到点条仍在（同文重置生效）', (await toastState()).seq === 4,
    JSON.stringify(await toastState()));
  await page.evaluate(() => { window.__failAttPut = false; });
  ok('② 条最终自动消失', await waitToastGone());

  // ---- ③ 全局错误：error 投递/同文只投一次/rejection 顶替/超长截断 ----
  await page.evaluate(() => window.dispatchEvent(new ErrorEvent('error', { message: 'probe-render-boom' })));
  ok('③ window error 投 toast seq=5', await waitToastSeq(5, 'probe-render-boom'),
    JSON.stringify(await toastState()));
  await page.evaluate(() => window.dispatchEvent(new ErrorEvent('error', { message: 'probe-render-boom' })));
  await page.waitForTimeout(700);
  ok('③ 同文错误每会话只投一次（seq 不推进）', (await toastState()).seq === 5,
    JSON.stringify(await toastState()));
  await page.evaluate(() => { Promise.reject(new Error('probe-promise-boom')); });
  ok('③ unhandledrejection 顶替 seq=6', await waitToastSeq(6, 'probe-promise-boom'),
    JSON.stringify(await toastState()));
  ok('③ 全局错误条自动消失', await waitToastGone());
  await page.evaluate(() => window.dispatchEvent(new ErrorEvent('error', { message: 'boom '.repeat(400) })));
  await page.waitForFunction(() => !!document.querySelector('.fail-toast'), null, { timeout: 8000 }).catch(() => {});
  const longToast = await toastState();
  ok('③ 超长错误文案呈现面有界（条高 <200px）', longToast.count === 1 && longToast.height < 200,
    `height=${longToast.height} textLen=${longToast.text.length}`);
  ok('③ 超长条自动消失', await waitToastGone());

  // ---- ④ 并发同文件双添加去重 ----
  // 真实竞态形：首发 change 后 handler spawn 快照+复位
  // input（须等其跑过，同步双 dispatch 会让第二发覆盖
  // input.files、首发快照后复位致第二发读空——非产品
  // 路径），指纹窗（stream 首块 900ms 延迟注入放大，
  // 真实大文件同形）内二次选同文件再发 change，双
  // store_attachment 并发在途。
  const dispatchConc = () => page.evaluate(() => {
    const input = document.getElementById('file-attach');
    const dt = new DataTransfer();
    dt.items.add(new File([new Uint8Array(4 * 1024 * 1024).fill(0x5a)], 'conc.txt', { type: 'text/plain' }));
    input.files = dt.files;
    input.dispatchEvent(new Event('change', { bubbles: true }));
  });
  await dispatchConc();
  await page.waitForTimeout(300);
  await dispatchConc();
  await settleTruth(page, (t) => {
    const m = (t.memos || []).find((x) => x.id === 'td-memo');
    return (m?.doc || []).filter((b) => b.type === 'attachment' && b.name === 'conc.txt').length === 2;
  }, 30000);
  await page.waitForTimeout(800);
  const concBlocks = await blocksNamed('conc.txt');
  const concFids = concBlocks.map((b) => b.attrs && b.attrs.fileId);
  ok('④ 并发同文件两块落盘', concBlocks.length === 2, JSON.stringify(concFids));
  ok('④ 并发同文件共引同一 fid（漏斗竞态不双存）',
    concFids.length === 2 && concFids[0] && concFids[0] === concFids[1], JSON.stringify(concFids));
  const { manifest: man4 } = await attBlocks();
  const concEntries = Object.entries(man4).filter(([, e]) => e.name === 'conc.txt');
  ok('④ manifest 只登记一份', concEntries.length === 1, JSON.stringify(concEntries.map(([k]) => k)));

  // ---- ⑤ 键面：异名同字节 / 异型同名同字节 各存 ----
  await page.setInputFiles('#file-attach', txt('name-a.txt', 'same-bytes'));
  await page.waitForFunction(() => [...document.querySelectorAll('#editor-root .attachment-file')].some((r) => r.innerText.includes('name-a.txt')), null, { timeout: 10000 }).catch(() => {});
  await page.setInputFiles('#file-attach', txt('name-b.txt', 'same-bytes'));
  await page.waitForFunction(() => [...document.querySelectorAll('#editor-root .attachment-file')].some((r) => r.innerText.includes('name-b.txt')), null, { timeout: 10000 }).catch(() => {});
  await page.waitForTimeout(600);
  const fidA = (await blocksNamed('name-a.txt'))[0]?.attrs?.fileId;
  const fidB = (await blocksNamed('name-b.txt'))[0]?.attrs?.fileId;
  ok('⑤ 异名同字节各存（fid 相异、字节各完整）',
    !!fidA && !!fidB && fidA !== fidB
    && (await attText(fidA)) === 'same-bytes' && (await attText(fidB)) === 'same-bytes',
    `${fidA} vs ${fidB}`);
  await page.setInputFiles('#file-attach', txt('typed.txt', 'typed-bytes'));
  await settleTruth(page, (t) => (t.memos.find((x) => x.id === 'td-memo')?.doc || [])
    .filter((b) => b.type === 'attachment' && b.name === 'typed.txt').length === 1, 20000);
  await page.setInputFiles('#file-attach', { name: 'typed.txt', mimeType: 'application/pdf', buffer: Buffer.from('typed-bytes') });
  await settleTruth(page, (t) => (t.memos.find((x) => x.id === 'td-memo')?.doc || [])
    .filter((b) => b.type === 'attachment' && b.name === 'typed.txt').length === 2, 20000);
  const typedFids = (await blocksNamed('typed.txt')).map((b) => b.attrs && b.attrs.fileId);
  ok('⑤ 异型同名同字节各存（fid 相异）',
    typedFids.length === 2 && typedFids[0] !== typedFids[1], JSON.stringify(typedFids));

  // ---- ⑥ 存量无 hash 复用 + 回填 ----
  await page.setInputFiles('#file-attach', txt('legacy.txt', 'legacy-bytes'));
  await settleTruth(page, (t) => (t.memos.find((x) => x.id === 'td-memo')?.doc || [])
    .filter((b) => b.type === 'attachment' && b.name === 'legacy.txt').length === 2, 20000);
  const legacyBlocks = await blocksNamed('legacy.txt');
  ok('⑥ 存量条目命中复用既有 fid（夹具块+新块共引）', legacyBlocks.length === 2
    && legacyBlocks.every((b) => b.attrs?.fileId === 'att-legacy'), JSON.stringify(legacyBlocks.map((b) => b.attrs?.fileId)));
  const { manifest: man6 } = await attBlocks();
  ok('⑥ 回填指纹 hash/size 入清单',
    man6['att-legacy']?.hash === fnv(Buffer.from('legacy-bytes')) && man6['att-legacy']?.size === 12,
    JSON.stringify(man6['att-legacy']));

  // ---- ⑦ 指纹命中字节漂移不误认 ----
  await page.setInputFiles('#file-attach', { name: 'coll.txt', mimeType: 'text/plain', buffer: COLL_NEW });
  await settleTruth(page, (t) => (t.memos.find((x) => x.id === 'td-memo')?.doc || [])
    .filter((b) => b.type === 'attachment' && b.name === 'coll.txt').length === 2, 20000);
  const collBlocks = await blocksNamed('coll.txt');
  const collFid = collBlocks.map((b) => b.attrs?.fileId).find((f) => f && f !== 'att-coll');
  ok('⑦ 碰撞形新存（新块 fid 非 att-coll）', collBlocks.length === 2 && !!collFid,
    JSON.stringify(collBlocks.map((b) => b.attrs?.fileId)));
  ok('⑦ 旧字节不动、新字节完整',
    (await attText('att-coll')) === 'collision-old!' && (await attText(collFid)) === 'collision-new!');

  // ---- ⑧ 媒体路同图二次添加 ----
  ok('⑧ 选图器调起', await pickMedia([{ name: 'dup.png', mimeType: 'image/png', buffer: PNG }]));
  await settleTruth(page, (t) => {
    const m = (t.memos || []).find((x) => x.id === 'td-memo');
    const g = (m?.doc || []).find((b) => b.id === 'td-gal');
    return (g?.attrs?.items || []).length === 1;
  }, 20000);
  ok('⑧ 二次选图器调起', await pickMedia([{ name: 'dup.png', mimeType: 'image/png', buffer: PNG }]));
  const galTruth = await settleTruth(page, (t) => {
    const m = (t.memos || []).find((x) => x.id === 'td-memo');
    const g = (m?.doc || []).find((b) => b.id === 'td-gal');
    return (g?.attrs?.items || []).length === 2;
  }, 20000);
  const gal = (galTruth.memos.find((x) => x.id === 'td-memo').doc).find((b) => b.id === 'td-gal');
  const galFids = (gal.attrs.items || []).map((it) => (typeof it === 'string' ? it : it.fileId));
  ok('⑧ 画廊两项共引同一 fid（媒体路同漏斗去重）',
    galFids.length === 2 && galFids[0] && galFids[0] === galFids[1], JSON.stringify(galFids));
  ok('⑧ 全程成功路不投失败 toast', (await toastState()).count === 0,
    JSON.stringify(await toastState()));

  // ---- Diag 决策行 ----
  const diagText = await page.evaluate(() => localStorage.getItem('moment_diag_v1') || '');
  ok('Diag 记 FAILTOAST 投递行', diagText.includes('FAILTOAST show'));
  ok('Diag 记去重命中行', diagText.includes('attach dedup hit'));
  ok('Diag 记并发排队行（漏斗串行门决策）', diagText.includes('attach funnel queued'));
  ok('Diag 记碰撞复核不等行', diagText.includes('bytes differ'));
  const keys = await attKeys();
  L('attachment keys:', keys.join(','));
  // probe 自造 rejection/error 是注入面，不计 pageerror 红；
  // 其余 pageerror（wasm trap 等）仍判红。
  const realErrors = pageErrors.filter((e) => !e.includes('probe-promise-boom'));
  ok('无非注入 pageerror', realErrors.length === 0, realErrors.join(' | ').slice(0, 200));
} finally {
  await ctx.close().catch(() => {});
  await browser.close().catch(() => {});
  if (server) server.close();
}
L(`probe_toast_dedup: ${checker.total - checker.fails}/${checker.total} pass`);
L(checker.fails === 0 ? 'ALL PASS' : `${checker.fails} FAIL`);
process.exit(checker.fails === 0 ? 0 : 1);
