// 特征探针（Phase 0 线 B）：MD 双态进出全路径——状态机本体面。
// probe_md_bistate 只锁呈现面 + 套用面，文件头明示「状态机
// 本体（回车生效/失焦不提交）不在本探针断言面」；本探针补
// 该缺口：通用回车提交、AL-5 失焦不提交 + 点回续编、MdEdit
// 单槽移交、Shift+Enter 软换行、骨架删尽提交回 Plain、
// AL-3 代码回车分界（非空行续行/空行提交）、AL-4 列表回车
// 分界（无序/待办/有序续项与空项删行提交）、P0-2 打字
// `---` 成分割线（audit_md_interaction_chain_20261207 登记
// 段被清空；现行生产构建复核）。
// 口径仿 probe_md_bistate：ZIP 夹具导入 → ?open= 打开 →
// 真实点击/键盘；光标定位个别处用程序化选区（mdsrc 内行
// 定位无真实点按等价物时），动作键恒真实键盘。
// 用法：node probe_char_md_transitions.mjs [base]
import { chromium } from 'playwright-core';

const base = process.argv[2] || 'http://localhost:8096/';
const exe = process.env.CHROME || (process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell');
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const L = (...a) => console.log(...a);
let fails = 0;
const ok = (name, cond, extra = '') => { L(cond ? '✓' : '✗ FAIL', name, extra); if (!cond) fails++; };

const crcTable = (() => { const t = []; for (let n = 0; n < 256; n++) { let c = n; for (let k = 0; k < 8; k++) c = c & 1 ? 0xEDB88320 ^ (c >>> 1) : c >>> 1; t[n] = c >>> 0; } return t; })();
function crc32(buf) { let c = 0xFFFFFFFF; for (const b of buf) c = crcTable[(c ^ b) & 0xFF] ^ (c >>> 8); return (c ^ 0xFFFFFFFF) >>> 0; }
function zipStore(files) {
  const enc = new TextEncoder(); const chunks = []; const central = []; let offset = 0;
  for (const f of files) {
    const name = enc.encode(f.name); const data = typeof f.data === 'string' ? enc.encode(f.data) : f.data;
    const crc = crc32(data); const size = data.length;
    const lh = new DataView(new ArrayBuffer(30));
    lh.setUint32(0, 0x04034b50, true); lh.setUint16(4, 20, true); lh.setUint16(6, 0x0800, true);
    lh.setUint32(14, crc, true); lh.setUint32(18, size, true); lh.setUint32(22, size, true); lh.setUint16(26, name.length, true);
    chunks.push(Buffer.from(lh.buffer), Buffer.from(name), Buffer.from(data));
    const ch = new DataView(new ArrayBuffer(46));
    ch.setUint32(0, 0x02014b50, true); ch.setUint16(4, 20, true); ch.setUint16(6, 20, true); ch.setUint16(8, 0x0800, true);
    ch.setUint32(16, crc, true); ch.setUint32(20, size, true); ch.setUint32(24, size, true); ch.setUint16(28, name.length, true); ch.setUint32(42, offset, true);
    central.push(Buffer.from(ch.buffer), Buffer.from(name)); offset += 30 + name.length + size;
  }
  const cdSize = central.reduce((a, c) => a + c.length, 0);
  const end = new DataView(new ArrayBuffer(22));
  end.setUint32(0, 0x06054b50, true); end.setUint16(8, files.length, true); end.setUint16(10, files.length, true);
  end.setUint32(12, cdSize, true); end.setUint32(16, offset, true);
  return Buffer.concat([...chunks, ...central, Buffer.from(end.buffer)]);
}

const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
// 夹具多篇隔离：每场景一篇、目标 MD 块之后只跟普通段。
// 原因（2026-12-07 实测，现行生产构建）：mdsrc 内打字后
// 光标会跳到文档中下一个 MD 渲染块（普通段分隔不阻断，
// 后续击键被吞/落他块），单篇多 MD 场景互相污染。该现象
// 由末节 ct-jump 篇单独钉住（期望行为断言，现行红，登记
// 真缺陷待修）；其余场景隔离后锁状态机本体行为。
const memoOf = (id, title, doc) => ({ id, title, pinned: false, createdAt: TS, updatedAt: TS, doc });
const FIXTURE = [
  memoOf('ct-commit', '提交篇', [para('ct-h', '# 标题甲'), para('ct-p1', '普通段落甲'), para('ct-tail', '')]),
  memoOf('ct-al5', '失焦篇', [para('ct-h2', '## 标题乙'), para('ct-p2', '普通段落乙'), para('ct-tail2', '')]),
  memoOf('ct-slot', '单槽篇', [para('ct-q', '> 引用甲'), para('ct-h3', '# 标题丙'), para('ct-p3', '普通段落丙'), para('ct-tail3', '')]),
  memoOf('ct-shift', '软换行篇', [para('ct-q3', '> 引用丙'), para('ct-p12', '普通段落丑'), para('ct-tail11', '')]),
  memoOf('ct-plain', '脱骨架篇', [para('ct-q2', '> 引用乙'), para('ct-p4', '普通段落丁'), para('ct-tail4', '')]),
  memoOf('ct-code-m', '代码篇', [para('ct-code', '```\nlet a = 1;\nlet b = 2;\n```'), para('ct-p5', '普通段落戊'), para('ct-tail5', '')]),
  memoOf('ct-list-m', '无序篇', [para('ct-l1', '- 清单甲'), para('ct-l2', '- 清单乙'), para('ct-p6', '普通段落己'), para('ct-tail6', '')]),
  memoOf('ct-todo-m', '待办篇', [para('ct-t1', '- [ ] 待办甲'), para('ct-t2', '- [ ] 待办乙'), para('ct-p7', '普通段落庚'), para('ct-tail7', '')]),
  memoOf('ct-num-m', '有序篇', [para('ct-n1', '1. 序号甲'), para('ct-n2', '2. 序号乙'), para('ct-p8', '普通段落辛'), para('ct-tail8', '')]),
  memoOf('ct-div-m', '分割线篇', [para('ct-p9', '普通段落壬'), para('ct-p10', '普通段落癸'), para('ct-tail9', '')]),
  memoOf('ct-jump', '跳焦篇', [para('ct-j1', '# 跳焦标题甲'), para('ct-j2', '## 跳焦标题乙'), para('ct-p11', '普通段落子'), para('ct-tail10', '')]),
];
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 160)));
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
await page.setInputFiles('#file-import', { name: 'char_md_transitions.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 15000 });
await page.click('.backup-modal .backup-btn.secondary');
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
ok('夹具导入成功', true);

const openMemo = async (id) => {
  await page.goto(base + '?open=' + id, { waitUntil: 'load' });
  await page.waitForSelector('.editor-body [data-bid], .editor-body .md-hit', { timeout: 30000 });
  await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
  await page.waitForTimeout(700);
};
const hitOf = (bid) => page.evaluate((b) => {
  const h = [...document.querySelectorAll('.editor-body .md-hit')]
    .find((e) => (e.dataset.bids || '').split(',').includes(b));
  return h ? { bids: h.dataset.bids, state: h.dataset.mdstate, text: h.textContent } : null;
}, bid);
const waitHit = (bid) => page.waitForFunction((b) =>
  [...document.querySelectorAll('.editor-body .md-hit')]
    .some((e) => (e.dataset.bids || '').split(',').includes(b)),
  bid, { timeout: 10000 }).catch(() => {});
const editState = () => page.evaluate(() => {
  const el = document.querySelector('.editor-body [data-btype="mdsrc"]');
  return el ? { bid: el.dataset.bid, state: el.dataset.mdstate, text: el.innerText.replace(/\u00a0/g, ' ') } : null;
});
const caretBid = () => page.evaluate(() => {
  const s = getSelection();
  const n = s && s.rangeCount ? s.anchorNode : null;
  const el = n && n.nodeType === 1 ? n : n?.parentElement;
  return el?.closest?.('[data-bid]')?.dataset.bid || null;
});
// 程序化把光标放到 mdsrc 内 innerText 偏移处（<br> 计 1）。
const setCaretInSrc = (bid, off) => page.evaluate(([b, target]) => {
  const el = document.querySelector(`[data-bid="${b}"]`);
  if (!el) return false;
  el.scrollIntoView({ block: 'center' });
  const host = el.closest('[contenteditable="true"]') || el;
  host.focus();
  let acc = 0; let placed = false;
  const walk = (node) => {
    if (placed) return;
    for (const c of node.childNodes) {
      if (placed) return;
      if (c.nodeType === 3) {
        if (acc + c.textContent.length >= target) {
          const r = document.createRange();
          r.setStart(c, target - acc); r.collapse(true);
          const s = getSelection(); s.removeAllRanges(); s.addRange(r);
          placed = true; return;
        }
        acc += c.textContent.length;
      } else if (c.nodeName === 'BR') {
        if (acc + 1 >= target) {
          const r = document.createRange();
          r.setStartAfter(c); r.collapse(true);
          const s = getSelection(); s.removeAllRanges(); s.addRange(r);
          placed = true; return;
        }
        acc += 1;
      } else walk(c);
    }
  };
  walk(el);
  return placed;
}, [bid, off]);
const enterEdit = async (bid) => {
  const box = await page.evaluate((b) => {
    const h = [...document.querySelectorAll('.editor-body .md-hit')]
      .find((e) => (e.dataset.bids || '').split(',').includes(b));
    if (!h) return null;
    h.scrollIntoView({ block: 'center' });
    const r = h.getBoundingClientRect();
    return { x: r.left + Math.min(60, r.width / 2), y: r.top + r.height * 0.3 };
  }, bid);
  if (!box) { ok('enterEdit 目标渲染态在位 ' + bid, false); return; }
  await page.waitForTimeout(250);
  await page.mouse.click(box.x, box.y);
  await page.waitForFunction((b) => document.querySelector('[data-btype="mdsrc"]')?.dataset.bid === b,
    bid, { timeout: 10000 }).catch(() => {});
  await page.waitForTimeout(400);
};

// ---------- 通用提交：Render → Edit → 改字 → Enter → Render ----------
await openMemo('ct-commit');
await enterEdit('ct-h');
let es = await editState();
ok('前置：点标题渲染态进编辑态', es?.bid === 'ct-h' && es.text === '# 标题甲', JSON.stringify(es));
await page.keyboard.type('改');
await page.waitForTimeout(500);
await page.keyboard.press('Enter');
await waitHit('ct-h');
let hit = await hitOf('ct-h');
ok('通用回车提交：标题回渲染态且新字在位、无骨架字面',
  !!hit && hit.state === 'render' && hit.text === '标题甲改', JSON.stringify(hit));

// ---------- AL-5：失焦不提交 + 点回续编 ----------
await openMemo('ct-al5');
await enterEdit('ct-h2');
await page.keyboard.type('X');
await page.waitForTimeout(500);
await page.click('[data-bid="ct-p2"]');
await page.waitForTimeout(700);
es = await editState();
hit = await hitOf('ct-h2');
ok('AL-5 失焦不提交：点他段后仍为源码编辑态（未转渲染）',
  es?.bid === 'ct-h2' && es.text.includes('标题乙X') && hit === null,
  JSON.stringify({ es, hit }));
await page.click('[data-bid="ct-h2"]');
await page.waitForTimeout(600);
ok('AL-5 点回编辑态续编（光标回该块）', (await caretBid()) === 'ct-h2');
await page.keyboard.press('End');
await page.waitForTimeout(300);
await page.keyboard.press('Enter');
await waitHit('ct-h2');
hit = await hitOf('ct-h2');
ok('AL-5 续编后回车提交：渲染态含失焦前改字', !!hit && hit.text === '标题乙X', JSON.stringify(hit));

// ---------- MdEdit 单槽移交 + Shift+Enter 软换行 ----------
await openMemo('ct-slot');
await enterEdit('ct-q');
es = await editState();
ok('前置：引用进编辑态', es?.bid === 'ct-q', JSON.stringify(es));
await enterEdit('ct-h3');
es = await editState();
hit = await hitOf('ct-q');
ok('单槽移交：标题进编辑、引用回渲染且正文不丢',
  es?.bid === 'ct-h3' && !!hit && hit.text.includes('引用甲'),
  JSON.stringify({ es: es?.bid, hit }));
await page.keyboard.press('Enter');
await waitHit('ct-h3');
hit = await hitOf('ct-h3');
ok('单槽移交后标题回车提交回渲染态', !!hit && hit.text === '标题丙', JSON.stringify(hit));

// ---------- Shift+Enter 软换行（引用 kind） ----------
// 标题单行 Shift+Enter 现行无动作，见报告观察项。
await openMemo('ct-shift');
await enterEdit('ct-q3');
await page.keyboard.press('Shift+Enter');
await page.waitForTimeout(700);
es = await editState();
ok('Shift+Enter 软换行：仍在编辑态且源码多一行',
  es?.bid === 'ct-q3' && es.text.split('\n').length >= 2, JSON.stringify(es));
await page.keyboard.press('Backspace');
await page.waitForTimeout(500);
await page.keyboard.press('Enter');
await waitHit('ct-q3');
hit = await hitOf('ct-q3');
ok('软换行撤销后回车提交回渲染态', !!hit && hit.text.includes('引用丙'), JSON.stringify(hit));

// ---------- 骨架删尽提交 → Plain（不分类不渲染） ----------
await openMemo('ct-plain');
await enterEdit('ct-q2');
await page.evaluate(() => {
  const el = document.querySelector('[data-bid="ct-q2"]');
  const host = el.closest('[contenteditable="true"]') || el;
  host.focus();
  const r = document.createRange();
  r.selectNodeContents(el);
  const s = getSelection(); s.removeAllRanges(); s.addRange(r);
});
await page.keyboard.type('纯文本段');
await page.waitForTimeout(600);
await page.keyboard.press('Enter');
await page.waitForTimeout(900);
const plain = await page.evaluate(() => {
  const el = document.querySelector('[data-bid="ct-q2"]');
  return el ? { btype: el.dataset.btype, text: el.textContent } : null;
});
hit = await hitOf('ct-q2');
ok('骨架删尽回车提交 → 普通段（无渲染态、正文逐字）',
  plain?.btype === 'paragraph' && plain.text === '纯文本段' && hit === null,
  JSON.stringify({ plain, hit }));

// ---------- AL-3 代码：非空行回车续行（负对照不提交）、空行回车提交 ----------
await openMemo('ct-code-m');
await enterEdit('ct-code');
es = await editState();
ok('前置：代码进编辑态多行源码完整',
  es?.bid === 'ct-code' && es.text === '```\nlet a = 1;\nlet b = 2;\n```', JSON.stringify(es?.text));
await setCaretInSrc('ct-code', 14); // 'let a = 1;' 行尾
await page.keyboard.press('Enter');
await page.waitForTimeout(700);
es = await editState();
ok('AL-3 非空行回车 = 代码内续行（仍编辑态、多一空行）',
  es?.bid === 'ct-code' && es.text === '```\nlet a = 1;\n\nlet b = 2;\n```', JSON.stringify(es?.text));
await page.keyboard.type('let c = 3;');
await page.waitForTimeout(600);
await page.keyboard.press('Enter');
await page.waitForTimeout(700);
es = await editState();
ok('AL-3 新行非空回车仍续行不提交',
  es?.bid === 'ct-code' && es.text.includes('let c = 3;\n'), JSON.stringify(es?.text));
await page.keyboard.press('Enter');
await waitHit('ct-code');
hit = await hitOf('ct-code');
ok('AL-3 空行回车提交：回渲染态且三行代码在位',
  !!hit && hit.state === 'render' && hit.text.includes('let a = 1;')
    && hit.text.includes('let c = 3;') && hit.text.includes('let b = 2;'),
  JSON.stringify(hit));

// ---------- AL-4 无序列表：续项 + 空项删行提交 ----------
await openMemo('ct-list-m');
await enterEdit('ct-l1');
es = await editState();
ok('前置：列表组合并进编辑态', es?.bid === 'ct-l1' && es.text === '- 清单甲\n- 清单乙', JSON.stringify(es?.text));
await setCaretInSrc('ct-l1', es.text.length);
await page.keyboard.press('Enter');
await page.waitForTimeout(700);
es = await editState();
ok('AL-4 非空项回车续同型骨架（仍编辑态）',
  es?.bid === 'ct-l1' && es.text === '- 清单甲\n- 清单乙\n- ', JSON.stringify(es?.text));
await page.keyboard.type('清单丙');
await page.waitForTimeout(500);
await page.keyboard.press('Enter');
await page.waitForTimeout(600);
await page.keyboard.press('Enter');
await waitHit('ct-l1');
hit = await hitOf('ct-l1');
ok('AL-4 空项回车删空项并提交：渲染态甲乙丙在位且无空项残留',
  !!hit && hit.text.includes('清单甲') && hit.text.includes('清单乙') && hit.text.includes('清单丙')
    && !hit.text.includes('-'),
  JSON.stringify(hit));

// ---------- AL-4 待办列表：续项骨架 - [ ] ----------
await openMemo('ct-todo-m');
await enterEdit('ct-t1');
es = await editState();
ok('前置：待办组合并进编辑态', es?.bid === 'ct-t1' && es.text === '- [ ] 待办甲\n- [ ] 待办乙', JSON.stringify(es?.text));
await setCaretInSrc('ct-t1', es.text.length);
await page.keyboard.press('Enter');
await page.waitForTimeout(700);
es = await editState();
ok('AL-4 待办非空项回车续 - [ ] 骨架',
  es?.bid === 'ct-t1' && es.text === '- [ ] 待办甲\n- [ ] 待办乙\n- [ ] ', JSON.stringify(es?.text));
await page.keyboard.type('待办丙');
await page.waitForTimeout(500);
await page.keyboard.press('Enter');
await page.waitForTimeout(600);
await page.keyboard.press('Enter');
await waitHit('ct-t1');
hit = await hitOf('ct-t1');
ok('AL-4 待办空项回车提交：渲染态甲乙丙在位',
  !!hit && hit.text.includes('待办甲') && hit.text.includes('待办丙'), JSON.stringify(hit));

// ---------- AL-4 有序列表：续项序号自增 ----------
await openMemo('ct-num-m');
await enterEdit('ct-n1');
es = await editState();
ok('前置：有序组合并进编辑态', es?.bid === 'ct-n1' && es.text === '1. 序号甲\n2. 序号乙', JSON.stringify(es?.text));
if (es?.bid === 'ct-n1') {
  await setCaretInSrc('ct-n1', es.text.length);
  await page.keyboard.press('Enter');
  await page.waitForTimeout(700);
  es = await editState();
  ok('AL-4 有序非空项回车续项序号自增（3. ）',
    es?.bid === 'ct-n1' && es.text === '1. 序号甲\n2. 序号乙\n3. ', JSON.stringify(es?.text));
  await page.keyboard.press('Enter');
  await waitHit('ct-n1');
  hit = await hitOf('ct-n1');
  ok('AL-4 有序空项回车删空项并提交：渲染态在位且无空项残留',
    !!hit && hit.text.includes('序号甲') && !hit.text.includes('3.'), JSON.stringify(hit));
}

// ---------- P0-2：空段打字 --- 成分割线（不丢段、不吞邻段） ----------
await openMemo('ct-div-m');
{
  const hrBefore = await page.evaluate(() => document.querySelectorAll('.editor-body hr').length);
  await page.click('[data-bid="ct-p9"]');
  await page.waitForTimeout(500);
  await page.keyboard.press('End');
  await page.keyboard.press('Enter');
  await page.waitForTimeout(700);
  await page.keyboard.type('---');
  await page.waitForTimeout(1000);
  const after = await page.evaluate(() => ({
    hr: document.querySelectorAll('.editor-body hr').length,
    wraps: [...document.querySelectorAll('[data-wrapbid]')].map((e) => e.dataset.wtype),
    p9: document.querySelector('[data-bid="ct-p9"]')?.textContent,
    p10: document.querySelector('[data-bid="ct-p10"]')?.textContent,
  }));
  ok('P0-2 打字 --- 产出分割线节点且邻段不丢',
    after.hr === hrBefore + 1 && after.wraps.includes('divider')
      && after.p9 === '普通段落壬' && after.p10 === '普通段落癸',
    JSON.stringify({ hrBefore, after }));
}

// ---------- 缺陷钉：连续 MD 块时 mdsrc 打字不跳焦 ----------
// 期望：三字全落本块源码、光标留本块、回车提交回渲染。
// 现行生产构建实测：首字后光标跳下一 MD 块、余字被吞。
await openMemo('ct-jump');
await enterEdit('ct-j1');
await page.keyboard.type('xyz');
await page.waitForTimeout(900);
es = await editState();
const jumpCaret = await caretBid();
ok('缺陷钉：mdsrc 连打三字全落本块且光标留本块',
  es?.bid === 'ct-j1' && es.text === '# 跳焦标题甲xyz' && jumpCaret === 'ct-j1',
  JSON.stringify({ es, jumpCaret }));

await browser.close();
L(fails === 0 ? 'ALL PASS' : `PROBE FAILURES: ${fails}`);
process.exit(fails === 0 ? 0 : 1);
