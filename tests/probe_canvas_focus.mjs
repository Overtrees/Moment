// 专用探针：画布空白点按落焦（桥 canvasFocusRoute +
// focusBelowUnit）。守的行为：
//  ① 空备忘（单空段）：点 body 盒内任意尾部空白落首段、
//     打字落字、连点不堆积空段（below-mid 改判 2026-12-07
//     + iOS focusHotZone 防堆积同口径：末块已是空文本块
//     只聚焦它，见 fix_md_below_mid_parity_20261207）。
//  ② 内容备忘：文末空白 → 文末新建段行首（below-mid 改
//     判：块下方空白 → 下一单元行首、无下一单元 → 新建
//     段；旧期望「落文末块末尾」已废），打字落新段、原文
//     末块不变；块间空隙不劫持到文末、点已有块落该块、
//     跨段拖拽选区不被路由拽塌。
//  ②b 原子块结尾：文末已物化尾随空段，点其下方空白落
//     该空段且不堆积（同 ① 防堆积口径）。
//  ⑤ 手势主路：pointerup 同步落焦、合成 click 去重（below
//     决策行恰 +1）、触摸滚动 60px 不落焦（位移判据）。
//  ⑥ 落焦区域扩展（用户 2026-11-23 新规）：头部以下全屏
//     背景区同走 below 路由（决策行 via=detailbg）；头部
//     带不落焦；内容备忘末块下方背景区 → 新建段行首。
//  ③b 宽屏双栏：左栏空白落首段、空右栏回退落首段。
//  ⑦ 选中块无蓝框描边（用户 2026-11-24 裁定）。
// 血统：本探针曾因 below-mid 改判后期望未同步登记
// known-red（36 红，fix_wave2_l1_reds_20261207）；逐条
// 对齐时另定因两处真缺陷并已修产品码——below 的
// unitBids 与拖拽引擎同名覆盖致 fromBid 锚宿主首段、
// Web 缺空锚防堆积守卫。
import { chromium } from 'playwright-core';
import { exe } from './lib/launch.mjs';
import { execSync } from 'node:child_process';

const url = process.argv[2] || 'http://localhost:8096/';

execSync(`python3 - <<'PYEOF'
import base64, json, zipfile
def para(bid, text):
    return {"id": bid, "type": "paragraph", "children": [{"text": text}]}
def memo(mid, title, doc):
    return {"id": mid, "title": title, "doc": doc, "pinned": False,
            "createdAt": "2026-11-22T10:00:00+08:00", "updatedAt": "2026-11-22T10:00:00+08:00"}
PNG = base64.b64decode("iVBORw0KGgoAAAANSUhEUgAAAHgAAABaCAIAAAD8YgW4AAAA4UlEQVR4nO3QQRHAIADAMEDc5KAJqVOx8liioNf57DP43rod8BdGR4yOGB0xOmJ0xOiI0RGjI0ZHjI4YHTE6YnTE6IjREaMjRkeMjhgdMTpidMToiNERoyNGR4yOGB0xOmJ0xOiI0RGjI0ZHjI4YHTE6YnTE6IjREaMjRkeMjhgdMTpidMToiNERoyNGR4yOGB0xOmJ0xOiI0RGjI0ZHjI4YHTE6YnTE6IjREaMjL7VvAgj4EefpAAAAAElFTkSuQmCC")
# 夹具图 120x90（原 1x1 点图）：独立图片块按自然宽渲染
# （.atomic[data-type=image] > img width:auto），1x1 图在页
# 面上只有 1px、不可点按，⑦ 需点图片块开图片页故换可点尺寸；
# 其余小节只把该块当「原子块结尾」、不依赖其尺寸。
memos = [
    memo("canvas-a", "画布空白甲", [para("ca1", "")]),
    memo("canvas-b", "画布内容乙", [para("cb1", "第一段文字。"), para("cb2", "第二段文字。"), para("cb3", "第三段文字。")]),
    memo("canvas-c", "画布尾随丙", [para("cc1", "首段文字。"),
        {"id": "cc2", "type": "image", "attrs": {"fileId": "attimg1"}, "children": [{"text": ""}]}]),
]
z = zipfile.ZipFile('/tmp/canvas_probe.zip', 'w')
z.writestr('memos.json', json.dumps({"version": 2, "memos": memos}, ensure_ascii=False))
z.writestr('manifest.json', json.dumps({"version": 1, "attachments": {"attimg1": {"name": "dot.png", "type": "image/png", "size": len(PNG)}}}, ensure_ascii=False))
z.writestr('attachments/attimg1', PNG)
z.close()
print('canvas_probe.zip ready')
PYEOF`);

const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true, acceptDownloads: true });
// Diag trace 档（波次2分级）：below 决策行为 js note，探针显式开 trace 断言
await ctx.addInitScript(() => localStorage.setItem('moment_diag_trace_v1', '1'));
const page = await ctx.newPage();
const errors = [];
page.on('pageerror', (e) => errors.push(String(e)));
let fails = 0;
const ok = (name, cond, val) => { if (!cond) fails++; console.log((cond ? '✓ ' : '✗ ') + name + (val !== undefined ? ' = ' + val : '')); };

// Diag 落盘为 1s 节流合并写（批10 T-F）：动作后固定短等再读
// localStorage 会落在节流窗内假红/假过。正向计数改轮询等目
// 标行落盘（200ms 步进、上限约 6s）后仍按原判据断言；缺席
// /+0 断言先等落盘静默（连续两次读间隔 ≥1.2s 内容不变）再
// 读。只改读取时序，不放宽判据。
const diagRawText = () => page.evaluate(() => { try { return localStorage.getItem('moment_diag_v1') || ''; } catch (e) { return ''; } });
async function waitDiagVal(readVal, target, timeoutMs = 6000) {
  const t0 = Date.now();
  let v = await readVal();
  while (v < target && Date.now() - t0 < timeoutMs) {
    await page.waitForTimeout(200);
    v = await readVal();
  }
  return v;
}
async function waitDiagBg(readBg, targetBg, timeoutMs = 6000) {
  const t0 = Date.now();
  let r = await readBg();
  while (r.bg < targetBg && Date.now() - t0 < timeoutMs) {
    await page.waitForTimeout(200);
    r = await readBg();
  }
  return r;
}
async function waitDiagSettled(timeoutMs = 6000) {
  const t0 = Date.now();
  let prev = await diagRawText();
  while (Date.now() - t0 < timeoutMs) {
    await page.waitForTimeout(1200);
    const cur = await diagRawText();
    if (cur === prev) return;
    prev = cur;
  }
}

async function importZip(zipPath) {
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 8000 });
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
  await page.setInputFiles('#file-import', zipPath);
  await page.waitForSelector('.backup-modal', { timeout: 8000 });
  await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
  await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
  await page.click('.editor-fab.left');
  await page.waitForSelector('.seg-row', { timeout: 8000 });
  await page.click('.editor-fab.left');
  await page.waitForSelector('.glass-search-trigger', { state: 'attached', timeout: 10000 });
}
async function openMemoByTitle(title) {
  await page.waitForFunction((t) => [...document.querySelectorAll('.img-card-title-text, .list-item .item-title-text')]
    .some((e) => e.textContent.includes(t)), title, { timeout: 10000 });
  for (let attempt = 0; attempt < 2; attempt++) {
    await page.evaluate((t) => {
      const el = [...document.querySelectorAll('.img-card-title-text, .list-item .item-title-text')]
        .find((e) => e.textContent.includes(t));
      if (el) el.click();
    }, title);
    try {
      await page.waitForSelector('.detail', { timeout: 6000 });
      break;
    } catch (e) {
      if (attempt === 1) throw e;
    }
  }
  await page.waitForTimeout(1000);
}
const goBack = async () => { await page.click('.editor-fab.left'); await page.waitForTimeout(900); };
const geom = () => page.evaluate(() => {
  const body = document.querySelector('.editor-body');
  const br = body.getBoundingClientRect();
  const units = [...body.querySelectorAll('[data-bid]')].map((el) => {
    const r = el.getBoundingClientRect();
    return { bid: el.dataset.bid, top: Math.round(r.top), bottom: Math.round(r.bottom), h: Math.round(r.height), text: (el.innerText || '').replace(/\n/g, '') };
  });
  return { body: { top: Math.round(br.top), bottom: Math.round(br.bottom), left: Math.round(br.left), width: Math.round(br.width) }, units };
});
const selBid = () => page.evaluate(() => {
  const s = getSelection();
  const el = s.anchorNode?.nodeType === 1 ? s.anchorNode : s.anchorNode?.parentElement;
  return el?.closest?.('[data-bid]')?.dataset?.bid || '';
});
const blurAll = () => page.evaluate(() => {
  getSelection().removeAllRanges();
  if (document.activeElement && document.activeElement.blur) document.activeElement.blur();
});
// [data-bid] 单元数：below 新建段/防堆积的行为账（段数增减
// 即落点裁定的直接证据，不锁 bid 形态）。
const unitCount = () => page.evaluate(() =>
  document.querySelectorAll('.editor-body [data-bid]').length);
// 等选区落到既有 bid 集合之外的新建段（insertPara 经 Rust
// focus_req 异步落焦，固定短等会假红）；超时返回当前 sel
// 交断言判红，不吞失败。
const waitNewSel = async (knownBids) => {
  await page.waitForFunction((known) => {
    const s = getSelection();
    const el = s.anchorNode?.nodeType === 1 ? s.anchorNode : s.anchorNode?.parentElement;
    const bid = el?.closest?.('[data-bid]')?.dataset?.bid || '';
    return bid !== '' && !known.includes(bid);
  }, knownBids, { timeout: 4000 }).catch(() => {});
  return selBid();
};
const selOffset = () => page.evaluate(() => getSelection().anchorOffset);

await page.goto(url, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
await importZip('/tmp/canvas_probe.zip');

// ── ① 空备忘：多点位 × 两轮 ──
await openMemoByTitle('画布空白甲');
for (let round = 1; round <= 2; round++) {
  const g = await geom();
  const first = g.units[0];
  const cx = g.body.left + g.body.width / 2;
  const points = [
    { name: `R${round} 首行下方40px`, y: first.bottom + 40 },
    { name: `R${round} 首行下方100px`, y: first.bottom + 100 },
    { name: `R${round} body底边`, y: g.body.bottom - 8 },
  ];
  for (const p of points) {
    await blurAll();
    await page.waitForTimeout(200);
    await page.mouse.click(cx, p.y);
    await page.waitForTimeout(300);
    ok(`空备忘 ${p.name} 落首段`, (await selBid()) === first.bid, await selBid());
    await page.keyboard.insertText('Z');
    await page.waitForTimeout(250);
    const txt = await page.evaluate((bid) => document.querySelector(`[data-bid="${bid}"]`)?.innerText || '', first.bid);
    ok(`空备忘 ${p.name} 打字落字`, txt.includes('Z'), txt);
    await page.keyboard.press('Backspace');
    await page.waitForTimeout(200);
  }
}
// 防堆积账：两轮六次尾部空白点按后仍只有首段一段
// （below-mid + 空锚守卫；无守卫时每次点按新建一空段）。
ok('空备忘 连点尾部空白不堆积空段（段数=1）', (await unitCount()) === 1, String(await unitCount()));
// 块上点按基线：点首行本身仍落焦（盒外区域断言移入 ⑥：
// 原「body 盒外不落焦」已被用户 2026-11-23 新规覆盖）
{
  const g = await geom();
  const cx = g.body.left + g.body.width / 2;
  const first = g.units[0];
  await page.mouse.click(cx, first.top + Math.max(2, first.h / 2));
  await page.waitForTimeout(300);
  ok('空备忘 点首行本身落焦（基线）', (await selBid()) === first.bid, await selBid());
}
await goBack();

// ── ② 内容备忘：文末空白 → 文末新建段行首 ──
// below-mid 改判（2026-12-07，fix_md_below_mid_parity）：
// 块下方空白落下一单元行首、无下一单元新建段；旧期望
// 「落文末块末尾」废止。锚点须为文末块（fromBid 取宿主
// 末 bid），锚首段会把焦点打回已存在的第二段（同名
// unitBids 覆盖缺陷，本批已修 gapUnitBids）。
await openMemoByTitle('画布内容乙');
{
  const g = await geom();
  const cx = g.body.left + g.body.width / 2;
  const last = g.units[g.units.length - 1];
  const knownBids = g.units.map((u) => u.bid);
  await blurAll();
  await page.waitForTimeout(200);
  await page.mouse.click(cx, Math.min(last.bottom + 40, g.body.bottom - 6));
  const newBid = await waitNewSel(knownBids);
  ok('内容备忘 文末空白新建段落焦（非既有段）', newBid !== '' && !knownBids.includes(newBid), newBid);
  ok('内容备忘 新建段光标在行首', (await selOffset()) === 0, String(await selOffset()));
  ok('内容备忘 新建后段数 +1', (await unitCount()) === knownBids.length + 1, String(await unitCount()));
  await page.keyboard.insertText('Z');
  await page.waitForTimeout(250);
  const txtNew = await page.evaluate((bid) => document.querySelector(`[data-bid="${bid}"]`)?.innerText || '', newBid);
  ok('内容备忘 打字落新建段', txtNew.includes('Z'), txtNew);
  const txtLast = await page.evaluate((bid) => document.querySelector(`[data-bid="${bid}"]`)?.innerText || '', last.bid);
  ok('内容备忘 原文末块不变', txtLast.replace(/\n/g, '') === last.text, txtLast);
  // 清理新建段恢复夹具：退格删 Z，再退格在空段行首合并
  // 回文末块（段数复原，后续小节几何/拖拽口径不变）。
  await page.keyboard.press('Backspace');
  await page.waitForTimeout(200);
  await page.keyboard.press('Backspace');
  await page.waitForTimeout(300);
  ok('内容备忘 清理新建段后段数复原', (await unitCount()) === knownBids.length, String(await unitCount()));
  const txtBack = await page.evaluate((bid) => document.querySelector(`[data-bid="${bid}"]`)?.innerText || '', last.bid);
  ok('内容备忘 退格后文末块复原', txtBack.replace(/\n/g, '') === last.text, txtBack);
  // ③ 块间空隙：点第一/二段之间空隙落第二段行首
  // （below-mid 同向；同宿主内空隙由宿主原生落点承担，
  // 不得劫持到文末/新建段）
  const g2 = await geom();
  const u1 = g2.units[0], u2 = g2.units[1];
  await blurAll();
  await page.waitForTimeout(200);
  await page.mouse.click(cx, Math.round((u1.bottom + u2.top) / 2));
  await page.waitForTimeout(300);
  const gapSel = await selBid();
  ok('内容备忘 块间空隙落下一段（不劫持文末）', gapSel === u2.bid, gapSel);
  ok('内容备忘 块间空隙不新建段', (await unitCount()) === knownBids.length, String(await unitCount()));
  // ③ 点已有块仍落该块
  await page.mouse.click(cx, u2.top + Math.max(2, u2.h / 2));
  await page.waitForTimeout(300);
  ok('内容备忘 点第二段落该段（基线）', (await selBid()) === u2.bid, await selBid());
  // ③ 跨段拖拽选区不被画布路由拽塌：拖拽收尾的 click
  // target 是共同祖先 body，与空白点按同形——守卫（手势
  // 起点在块内 + 原生选区未收拢）必须拦下，选区保持
  // （B-8 同源回归）。
  const pt = async (bid, off) => page.evaluate(([b, o]) => {
    const el = document.querySelector(`[data-bid="${b}"]`);
    const walker = document.createTreeWalker(el, NodeFilter.SHOW_TEXT);
    let n = walker.nextNode(); let acc = 0;
    while (n) { const len = n.textContent.length; if (acc + len >= o) {
      const r = document.createRange(); r.setStart(n, o - acc); r.collapse(true);
      const rect = r.getBoundingClientRect(); return { x: rect.left + 1, y: rect.top + rect.height / 2 };
    } acc += len; n = walker.nextNode(); }
    return null;
  }, [bid, off]);
  const p0 = await pt(u1.bid, 2); const p1 = await pt(last.bid, 2);
  await page.mouse.move(p0.x, p0.y); await page.mouse.down();
  await page.mouse.move(p1.x, p1.y, { steps: 12 }); await page.waitForTimeout(150); await page.mouse.up();
  await page.waitForTimeout(350);
  const dragState = await page.evaluate(() => {
    const s = getSelection();
    const el = s.anchorNode?.nodeType === 1 ? s.anchorNode : s.anchorNode?.parentElement;
    return { anchor: el?.closest?.('[data-bid]')?.dataset?.bid || '', collapsed: s.isCollapsed, len: s.toString().length };
  });
  ok('内容备忘 跨段拖拽选区不被画布路由拽塌', dragState.anchor === u1.bid && !dragState.collapsed && dragState.len > 0, JSON.stringify(dragState));
}
await goBack();

// ── ②b 原子块结尾备忘：文末空白落物化的尾随空段 ──
// below-mid + 空锚防堆积：尾随空段已是可写落点，点其
// 下方只聚焦它、不再新建空段（旧行为每次点按多一段）。
await openMemoByTitle('画布尾随丙');
{
  const g = await geom();
  const cx = g.body.left + g.body.width / 2;
  const last = g.units[g.units.length - 1];
  const countBefore = await unitCount();
  ok('尾随丙 文末已物化尾随空段', last.bid !== 'cc1' && last.bid !== 'cc2' && last.text === '', last.bid);
  await blurAll();
  await page.waitForTimeout(200);
  await page.mouse.click(cx, Math.min(last.bottom + 40, g.body.bottom - 6));
  await page.waitForTimeout(300);
  ok('尾随丙 文末空白落尾随空段', (await selBid()) === last.bid, await selBid());
  ok('尾随丙 点文末空白不堆积空段（段数不变）', (await unitCount()) === countBefore, String(await unitCount()));
  await page.keyboard.insertText('Z');
  await page.waitForTimeout(250);
  const txt = await page.evaluate((bid) => document.querySelector(`[data-bid="${bid}"]`)?.innerText || '', last.bid);
  ok('尾随丙 打字落尾随空段', txt.includes('Z'), txt);
  await page.keyboard.press('Backspace');
  await page.waitForTimeout(200);
}
// ── ⑦ 点图片块选中后无蓝框描边（用户 2026-11-24 裁定）──
// 点图片 = 开图片页 + 块进选中态（桥既有口径）；关图片页
// 回编辑页后选中态留存（真机「蓝框」截图正是此路径），
// 断言 .blk-wrap.sel 在场（状态机保留）且 computed
{
  // 原子块的 .blk-wrap 不带 data-bid（geom 的 [data-bid] 单元
  // 表只含文本块），图片块按 wtype 定位、取其实测 rect 点按。
  // 图片经 IDB blob 异步加载，未落定前 wrap 高 ≈1px、点按落
  // 空——先等 wrap 高落定（>50px）再量 rect（量测纪律：只认
  await page.waitForFunction(() => {
    const w = document.querySelector('.blk-wrap[data-wtype="image"]');
    return !!w && w.getBoundingClientRect().height > 50;
  }, null, { timeout: 8000 });
  const g = await geom();
  const cx = g.body.left + g.body.width / 2;
  const imgRect = await page.evaluate(() => {
    const w = document.querySelector('.blk-wrap[data-wtype="image"]');
    if (!w) return null;
    const r = w.getBoundingClientRect();
    return { top: Math.round(r.top), h: Math.round(r.height) };
  });
  ok('⑦ 图片块在场（.blk-wrap[data-wtype=image]）', !!imgRect, JSON.stringify(imgRect));
  await page.mouse.click(cx, imgRect.top + Math.max(2, imgRect.h / 2));
  await page.waitForTimeout(600);
  const pgOpen = await page.evaluate(() => !!document.querySelector('.img-page'));
  ok('⑦ 点图片块开图片页（选中路径前置成立）', pgOpen, String(pgOpen));
  // 点页内返回钮关页：sel 留存路径（回编辑页后断言）
  await page.click('.img-page .editor-fab.left');
  await page.waitForTimeout(350);
  const pgClosed = await page.evaluate(() => !document.querySelector('.img-page'));
  ok('⑦ 点返回关图片页回到编辑页', pgClosed, String(pgClosed));
  const ol = await page.evaluate(() => {
    const w = document.querySelector('.blk-wrap.sel');
    if (!w) return null;
    const cs = getComputedStyle(w);
    return { wtype: w.dataset.wtype, style: cs.outlineStyle, width: cs.outlineWidth };
  });
  ok('⑦ 关图片页后图片块选中态留存（状态机保留）', !!ol && ol.wtype === 'image', JSON.stringify(ol));
  ok('⑦ 选中块无蓝框描边（computed outline none）', !!ol && ol.style === 'none', JSON.stringify(ol));
}
await goBack();

// ── ⑤ 手势主路：pointerup 同步落焦 + click 去重 + 位移判据 ──
await openMemoByTitle('画布空白甲');
{
  const diagCount = () => page.evaluate(() => {
    try {
      const raw = localStorage.getItem('moment_diag_v1') || '';
      return (raw.match(/md below /g) || []).length;
    } catch (e) { return -1; }
  });
  const g = await geom();
  const first = g.units[0];
  const cx = g.body.left + g.body.width / 2;
  const ty = first.bottom + 60;
  const cdp = await ctx.newCDPSession(page);
  // ⑤a CDP 触摸点按：主路落焦、Diag 恰 +1、打字落字
  await blurAll();
  await page.waitForTimeout(200);
  const d0 = await diagCount();
  await cdp.send('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [{ x: cx, y: ty, id: 1 }] });
  await cdp.send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
  await page.waitForTimeout(400);
  ok('⑤a 触摸点按尾部空白落首段（pointerup 主路）', (await selBid()) === first.bid, await selBid());
  const dA = (await waitDiagVal(diagCount, d0 + 1)) - d0;
  ok('⑤a Diag below 决策恰 +1（合成 click 已去重）', dA === 1, String(dA));
  await page.keyboard.insertText('Z');
  await page.waitForTimeout(250);
  const txtA = await page.evaluate((bid) => document.querySelector(`[data-bid="${bid}"]`)?.innerText || '', first.bid);
  ok('⑤a 触摸点按后打字落字', txtA.includes('Z'), txtA);
  await page.keyboard.press('Backspace');
  await page.waitForTimeout(200);
  // ⑤b 合成 PointerEvent 单独驱动（不派 click）：主路不依赖 click
  await blurAll();
  await page.waitForTimeout(200);
  const d1 = await diagCount();
  await page.evaluate(([x, y]) => {
    const body = document.querySelector('.editor-body');
    const opts = { bubbles: true, composed: true, pointerId: 9, pointerType: 'touch', isPrimary: true, clientX: x, clientY: y };
    body.dispatchEvent(new PointerEvent('pointerdown', opts));
    body.dispatchEvent(new PointerEvent('pointerup', opts));
  }, [cx, ty]);
  await page.waitForTimeout(300);
  ok('⑤b 合成 PointerEvent 单独驱动主路落焦', (await selBid()) === first.bid, await selBid());
  const dB = (await waitDiagVal(diagCount, d1 + 1)) - d1;
  ok('⑤b Diag below 决策 +1', dB === 1, String(dB));
  // ⑤c CDP 触摸纵向滚动 60px：位移判据拦下、不落焦
  await blurAll();
  await page.waitForTimeout(200);
  const d2 = await diagCount();
  await cdp.send('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [{ x: cx, y: ty, id: 1 }] });
  for (let i = 1; i <= 4; i++) {
    await cdp.send('Input.dispatchTouchEvent', { type: 'touchMove', touchPoints: [{ x: cx, y: ty - i * 15, id: 1 }] });
    await page.waitForTimeout(40);
  }
  await cdp.send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
  await page.waitForTimeout(400);
  ok('⑤c 触摸滚动 60px 不落焦', (await selBid()) === '', await selBid());
  await waitDiagSettled();
  const dC = (await diagCount()) - d2;
  ok('⑤c Diag below 决策 +0', dC === 0, String(dC));
  await cdp.detach();
}

// ── ⑥ 落焦区域扩展（用户 2026-11-23 新规）：头部以下全屏 ──
// ⑥a 空备忘旧盒外背景区落首段（鼠标 y=500/700 + 触摸 y=600）
{
  const diagBg = () => page.evaluate(() => {
    try {
      const raw = localStorage.getItem('moment_diag_v1') || '';
      // bg 逐条计数：Diag 是单行 JSON 串，对原文用带 .* 的 /g 正则会被
      // 贪婪匹配把 N 次出现吞成 1 个，故解析数组后逐条 test（all 的无 .*
      // 子串计数无此病、保持原文计数）。
      const lines = JSON.parse(raw || '[]');
      return {
        all: (raw.match(/md below /g) || []).length,
        bg: lines.filter((l) => /md below .*via=detailbg/.test(l)).length,
      };
    } catch (e) { return { all: -1, bg: -1 }; }
  });
  const g = await geom();
  const first = g.units[0];
  const cx = g.body.left + g.body.width / 2;
  const hitBg = (y) => page.evaluate((yy) => {
    const el = document.elementFromPoint(innerWidth / 2, yy);
    return !!el && !!el.closest('.detail') && !el.closest('.editor-body') && !el.closest('[data-bid]');
  }, y);
  ok('⑥a 前提 y=500 落点为 detail 背景（body 盒外）', await hitBg(500));
  ok('⑥a 前提 y=700 落点为 detail 背景（body 盒外）', await hitBg(700));
  for (const y of [500, 700]) {
    await blurAll();
    await page.waitForTimeout(200);
    const d0 = await diagBg();
    await page.mouse.click(cx, y);
    await page.waitForTimeout(300);
    ok(`⑥a 空备忘 背景区 y=${y} 落首段`, (await selBid()) === first.bid, await selBid());
    const d1 = await waitDiagBg(diagBg, d0.bg + 1);
    ok(`⑥a y=${y} Diag detailbg +1（且总行 +1）`, d1.bg - d0.bg === 1 && d1.all - d0.all === 1, `${d0.bg}->${d1.bg}`);
    await page.keyboard.insertText('Z');
    await page.waitForTimeout(250);
    const txt = await page.evaluate((bid) => document.querySelector(`[data-bid="${bid}"]`)?.innerText || '', first.bid);
    ok(`⑥a y=${y} 打字落字`, txt.includes('Z'), txt);
    await page.keyboard.press('Backspace');
    await page.waitForTimeout(200);
  }
  // CDP 触摸点背景区：pointerup 主路 + 回声纪律（Diag 恰 +1）
  const cdp = await ctx.newCDPSession(page);
  await blurAll();
  await page.waitForTimeout(200);
  const d0 = await diagBg();
  await cdp.send('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [{ x: cx, y: 600, id: 1 }] });
  await cdp.send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
  await page.waitForTimeout(400);
  ok('⑥a 触摸 背景区 y=600 落首段（pointerup 主路）', (await selBid()) === first.bid, await selBid());
  const d1 = await waitDiagBg(diagBg, d0.bg + 1);
  ok('⑥a 触摸 Diag detailbg 恰 +1', d1.bg - d0.bg === 1 && d1.all - d0.all === 1, `${d0.bg}->${d1.bg}`);
  await cdp.detach();
  // ⑥c 头部带（坞穿透区、坞下缘之上）不落焦正文：坞
  // pointer-events:none，落点穿透到 .editor-pad——须由几
  // 何边界（坞下缘）拦下。点位取坞水平范围内左侧（避开
  // 居中头像与左 fab），前提自检落点确为 detail 背景。
  const dock = await page.evaluate(() => {
    const r = document.querySelector('.editor-title-dock').getBoundingClientRect();
    return { left: Math.round(r.left), top: Math.round(r.top), bottom: Math.round(r.bottom) };
  });
  const hx = dock.left + 30;
  const hy = dock.top + 15;
  const hitHead = await page.evaluate(([x, y]) => {
    const el = document.elementFromPoint(x, y);
    return !!el && !!el.closest('.detail') && !el.closest('.editor-body') && !el.closest('[data-bid]')
      && !el.closest('button, a, input, label');
  }, [hx, hy]);
  ok('⑥c 前提 头部带落点为 detail 背景（坞穿透区）', hitHead, `${hx},${hy} dockBottom=${dock.bottom}`);
  await blurAll();
  await page.waitForTimeout(200);
  const h0 = await diagBg();
  await page.mouse.click(hx, hy);
  await page.waitForTimeout(300);
  ok('⑥c 头部带点按不落焦正文', (await selBid()) === '', await selBid());
  await waitDiagSettled();
  const h1 = await diagBg();
  ok('⑥c Diag below 决策 +0', h1.all - h0.all === 0, `${h0.all}->${h1.all}`);
}
await goBack();

// ⑥b 有内容备忘：末块下方背景区 → 新建段行首
// （below-mid 改判同 ②；背景区来源记 via=detailbg）
await openMemoByTitle('画布内容乙');
{
  const diagBg = () => page.evaluate(() => {
    try {
      const raw = localStorage.getItem('moment_diag_v1') || '';
      // bg 逐条计数：Diag 是单行 JSON 串，对原文用带 .* 的 /g 正则会被
      // 贪婪匹配把 N 次出现吞成 1 个，故解析数组后逐条 test（all 的无 .*
      // 子串计数无此病、保持原文计数）。
      const lines = JSON.parse(raw || '[]');
      return {
        all: (raw.match(/md below /g) || []).length,
        bg: lines.filter((l) => /md below .*via=detailbg/.test(l)).length,
      };
    } catch (e) { return { all: -1, bg: -1 }; }
  });
  const g = await geom();
  const cx = g.body.left + g.body.width / 2;
  const last = g.units[g.units.length - 1];
  const y = Math.min(last.bottom + 160, 820);
  const hitBg = await page.evaluate((yy) => {
    const el = document.elementFromPoint(innerWidth / 2, yy);
    return !!el && !!el.closest('.detail') && !el.closest('.editor-body') && !el.closest('[data-bid]');
  }, y);
  ok('⑥b 前提 落点为 detail 背景（末块下方）', hitBg, `y=${y}`);
  await blurAll();
  await page.waitForTimeout(200);
  const knownBids = g.units.map((u) => u.bid);
  const d0 = await diagBg();
  await page.mouse.click(cx, y);
  const newBid = await waitNewSel(knownBids);
  ok('⑥b 内容备忘 末块下方背景区新建段落焦', newBid !== '' && !knownBids.includes(newBid), newBid);
  ok('⑥b 新建段光标在行首', (await selOffset()) === 0, String(await selOffset()));
  const d1 = await waitDiagBg(diagBg, d0.bg + 1);
  ok('⑥b Diag detailbg +1', d1.bg - d0.bg === 1 && d1.all - d0.all === 1, `${d0.bg}->${d1.bg}`);
  await page.keyboard.insertText('Z');
  await page.waitForTimeout(250);
  const txtNew = await page.evaluate((bid) => document.querySelector(`[data-bid="${bid}"]`)?.innerText || '', newBid);
  ok('⑥b 打字落新建段', txtNew.includes('Z'), txtNew);
  const txtLast = await page.evaluate((bid) => document.querySelector(`[data-bid="${bid}"]`)?.innerText || '', last.bid);
  ok('⑥b 原文末块不变', txtLast.replace(/\n/g, '') === last.text, txtLast);
  // 清理新建段恢复夹具（同 ②：删 Z 后行首退格合并）
  await page.keyboard.press('Backspace');
  await page.waitForTimeout(200);
  await page.keyboard.press('Backspace');
  await page.waitForTimeout(300);
  ok('⑥b 清理新建段后段数复原', (await unitCount()) === knownBids.length, String(await unitCount()));
}
await goBack();

// ── ③b 宽屏双栏：栏解析与空栏回退 ──
{
  const ctx2 = await browser.newContext({ viewport: { width: 1280, height: 900 }, acceptDownloads: true });
  await ctx2.addInitScript(() => localStorage.setItem('moment_diag_trace_v1', '1'));
  const page2 = await ctx2.newPage();
  page2.on('pageerror', (e) => errors.push(String(e)));
  await page2.goto(url, { waitUntil: 'load' });
  await page2.waitForSelector('.list-item', { timeout: 20000 });
  await page2.$eval('h1.page-title', (e) => e.click());
  await page2.waitForSelector('.page-content', { timeout: 8000 });
  await page2.click('.set-row:has-text("备份与恢复")');
  await page2.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
  await page2.setInputFiles('#file-import', '/tmp/canvas_probe.zip');
  await page2.waitForSelector('.backup-modal', { timeout: 8000 });
  await page2.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
  await page2.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
  await page2.click('.editor-fab.left');
  await page2.waitForSelector('.seg-row', { timeout: 8000 });
  await page2.click('.editor-fab.left');
  await page2.waitForSelector('.glass-search-trigger', { state: 'attached', timeout: 10000 });
  await page2.evaluate((t) => {
    const el = [...document.querySelectorAll('.img-card-title-text, .list-item .item-title-text')]
      .find((e) => e.textContent.includes(t));
    if (el) el.click();
  }, '画布空白甲');
  await page2.waitForSelector('.detail', { timeout: 10000 });
  await page2.waitForTimeout(1000);
  const w = await page2.evaluate(() => {
    const body = document.querySelector('.editor-body');
    const cols = [...body.querySelectorAll(':scope > .editor-column')].map((c) => {
      const r = c.getBoundingClientRect();
      return { name: c.getAttribute('data-editor-column'), left: Math.round(r.left), right: Math.round(r.right), top: Math.round(r.top), bottom: Math.round(r.bottom) };
    });
    const first = body.querySelector('[data-bid]');
    const fr = first?.getBoundingClientRect();
    return { cols, firstBid: first?.dataset?.bid || '', firstBottom: fr ? Math.round(fr.bottom) : 0 };
  });
  ok('宽屏 双栏在场', w.cols.length === 2, JSON.stringify(w.cols.map((c) => c.name)));
  const selBid2 = () => page2.evaluate(() => {
    const s = getSelection();
    const el = s.anchorNode?.nodeType === 1 ? s.anchorNode : s.anchorNode?.parentElement;
    return el?.closest?.('[data-bid]')?.dataset?.bid || '';
  });
  const blur2 = () => page2.evaluate(() => {
    getSelection().removeAllRanges();
    if (document.activeElement && document.activeElement.blur) document.activeElement.blur();
  });
  if (w.cols.length === 2) {
    const [lc, rc] = w.cols;
    await blur2();
    await page2.waitForTimeout(200);
    await page2.mouse.click((lc.left + lc.right) / 2, w.firstBottom + 80);
    await page2.waitForTimeout(300);
    ok('宽屏 左栏首段下方空白落首段', (await selBid2()) === w.firstBid, await selBid2());
    await blur2();
    await page2.waitForTimeout(200);
    await page2.mouse.click((rc.left + rc.right) / 2, rc.top + 120);
    await page2.waitForTimeout(300);
    ok('宽屏 空右栏点按回退落首段', (await selBid2()) === w.firstBid, await selBid2());
  }
  await ctx2.close();
}

// ── ④ Diag ──
const diagHas = await page.evaluate(() => {
  try {
    const raw = localStorage.getItem('moment_diag_v1') || '';
    return raw.includes('md below ');
  } catch (e) { return false; }
});
ok('Diag 落 below 决策行', diagHas);
ok('无 pageerror', errors.length === 0, errors[0] || '');

await browser.close();
console.log(fails === 0 ? 'ALL PASS' : `FAILURES: ${fails}`);
process.exit(fails === 0 ? 0 : 1);
