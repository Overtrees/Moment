// 探针（Rust）：块拖拽排序验收——桌面直接拖动（栏内/跨
// 栏；文本族不拾起、卡块移动 ≥6px 拾
// 起）、落位帧差、双栏 layout 锚分界块数保持、撤销/重做
// 回退、落盘重开一致、触摸长按起拖与无拖柄元素（iOS 桌
// 面式长按拾起契约，2026-11-22 重构）。Chromium 口径。
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { L, baseArg, makeChecker, launchBrowser, mobilePage, waitSplash } from './lib/harness.mjs';
import { enableTruth, readTruth } from './lib/truth.mjs';
const url = baseArg('http://localhost:8214/');
const browser = await launchBrowser();
const { ok, done } = makeChecker();
const eq = (a, b) => JSON.stringify(a) === JSON.stringify(b);
const moved = (arr, bid, afterBid) => {
  const a = arr.slice();
  const from = a.indexOf(bid);
  a.splice(from, 1);
  const to = a.indexOf(afterBid);
  a.splice(to + 1, 0, bid);
  return a;
};

async function importZip(page, zip) {
  await page.goto(url, { waitUntil: 'load' });
  await page.waitForSelector('.list-item, .img-card', { timeout: 15000 });
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 8000 });
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
  const zipPath = path.isAbsolute(zip) ? zip : path.join(path.dirname(fileURLToPath(import.meta.url)), zip);
  await page.setInputFiles('#file-import', zipPath);
  await page.waitForSelector('.backup-modal', { timeout: 8000 });
  await page.click('.backup-modal .backup-btn.danger:has-text("替换导入")');
  await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
  await page.click('.editor-fab.left');
  // 到位判据与冒烟套件同口径：.set-g-general 为设置主页
  // 独有（.seg-row 已入界面视觉二级页，证明备
  // 份页已出场完毕）；.glass-search-trigger 为列表独有且滚动
  // 态可 hidden，故只判 attached。旧 .page-content/.list-item
  // 判据在出场动画（280ms）下会假到位、点空第二下返回。
  await page.waitForSelector('.set-g-general', { timeout: 8000 });
  await page.click('.editor-fab.left');
  await page.waitForSelector('.glass-search-trigger', { state: 'attached', timeout: 10000 });
  await page.waitForTimeout(400);
}
async function openMemo(page, title) {
  const pt = await page.evaluate((tt) => {
    const card = [...document.querySelectorAll('.list-item, .img-card')]
      .find((e) => (e.querySelector('.item-title-text, .img-card-title-text')?.textContent || '').trim() === tt);
    if (!card) return null;
    const el = card.querySelector('.item-title-text, .img-card-title-text') || card;
    el.scrollIntoView({ block: 'center' });
    const r = el.getBoundingClientRect();
    return { x: r.x + r.width / 2, y: r.y + r.height / 2 };
  }, title);
  if (!pt) throw new Error('card not found: ' + title);
  await page.mouse.click(pt.x, pt.y);
  await page.waitForSelector('.editor-body', { timeout: 10000 });
  // 就绪门（2026-12-06 普查补全，定因见
  // docs/reports/probe_drift_rootfix_20261206.md）：原固定
  // 1500ms 是首个按压（mouse.down / CDP touchStart 拖拽
  // 排序）前的唯一就绪等待，编辑根动画未落定时几何与命
  await waitSplash(page, { anim: true });
}
// 真值通道 __mnTruth（纯 SQLite 后 IDB 镜像停更，原组装读改判至此、断言不变）
const readMemo = async (page, title) => {
  const truth = await readTruth(page);
  const m = ((truth && truth.memos) || []).find((x) => x.title === title);
  return m ? { ids: m.doc.map((b) => b.id), layout: m.layout || null } : null;
};
// 落定轮询（与 probe_b_group 同口径，W-c 同步）：只认落定值，
// 固定 sleep 在负载下量到保存队列未落盘中间态。超时返回末值照常判红。
async function settle(read, pred, timeoutMs = 6000) {
  const t0 = Date.now();
  let v = await read();
  while (!pred(v) && Date.now() - t0 < timeoutMs) {
    await new Promise((r) => setTimeout(r, 150));
    v = await read();
  }
  return v;
}
const domUnits = (page) => page.evaluate(() => {
  const body = document.querySelector('.editor-body');
  const out = { left: [], right: [], all: [] };
  const bidsOf = (el) => {
    const multi = el.getAttribute('data-bids');
    if (multi) return multi.split(',').filter(Boolean);
    const own = el.getAttribute('data-bid') || el.getAttribute('data-wrapbid');
    if (own) return [own];
    const inner = el.querySelector('[data-bid]');
    return inner ? [inner.getAttribute('data-bid')] : null;
  };
  // 单元模型与桥 allUnits 同口径（S3 清探针债 ⑤）：.run-host
  // 本体不是单元、其直子展开为单元（宿主内非首成员段落同
  // 列）；bidsOf 分辨率与桥 unitBids 同序。
  const collect = (parent, arr) => {
    for (const child of parent.children) {
      if (child.classList?.contains('editor-column')) continue;
      if (child.classList?.contains('run-host')) {
        for (const p of child.children) { const b = bidsOf(p); if (b) { arr.push(...b); out.all.push(...b); } }
        continue;
      }
      const b = bidsOf(child);
      if (b) { arr.push(...b); out.all.push(...b); }
    }
  };
  const cols = body.querySelectorAll('.editor-column');
  if (cols.length === 2) { collect(cols[0], out.left); collect(cols[1], out.right); }
  else collect(body, out.left);
  return out;
});
const unitEl = (page, bid) => page.evaluateHandle((b) => {
  const body = document.querySelector('.editor-body');
  const units = [];
  const walk = (parent) => {
    for (const child of parent.children) {
      if (child.classList?.contains('editor-column')) { walk(child); continue; }
      // 桥 allUnits 同口径（债 ⑤）：游程宿主展开其直子为单元
      if (child.classList?.contains('run-host')) { for (const p of child.children) units.push(p); continue; }
      units.push(child);
    }
  };
  walk(body);
  return units.find((u) => {
    const multi = u.getAttribute('data-bids');
    if (multi) return multi.split(',').includes(b);
    const own = u.getAttribute('data-bid') || u.getAttribute('data-wrapbid');
    if (own) return own === b;
    return u.querySelector('[data-bid]')?.getAttribute('data-bid') === b;
  }) || null;
}, bid);
const unitRect = async (page, bid) => {
  const h = await unitEl(page, bid);
  if (!h) return null;
  return h.evaluate((el) => {
    const r = el.getBoundingClientRect();
    return { x: r.x, y: r.y, w: r.width, h: r.height, cx: r.x + r.width / 2, cy: r.y + r.height / 2, bottom: r.bottom, top: r.top };
  });
};
const scrollUnitIntoView = async (page, bid) => {
  const h = await unitEl(page, bid);
  if (h) await h.evaluate((el) => el.scrollIntoView({ block: 'center' }));
  await page.waitForTimeout(350);
};
const noHandleEl = (page) => page.evaluate(() => document.querySelector('.blk-drag-handle') === null);
const unitKindOf = async (page, bid) => {
  const h = await unitEl(page, bid);
  if (!h) return null;
  return h.evaluate((u) => {
    if (u.getAttribute('data-bids')) return 'text'; // MD 预览文本面（拖选归选区、不拾起）
    if (u.getAttribute('data-wrapbid')) return 'atomic';
    if (u.isContentEditable && u.getAttribute('data-bid')) return 'text';
    if (!u.querySelector('[data-bid]')) return 'atomic';
    return 'composite';
  });
};
async function mouseDrag(page, fromBid, toBid, toHalf /* 'top'|'bottom' */, sampleSettle = false) {
  await scrollUnitIntoView(page, toBid);
  await scrollUnitIntoView(page, fromBid);
  const from = await unitRect(page, fromBid);
  if (!from) return false;
  const kind = await unitKindOf(page, fromBid);
  const to = await unitRect(page, toBid);
  const targetY = toHalf === 'top' ? to.top + 3 : to.bottom - 3;
  // 目标内容坐标锚（线 AV）：rect 读取时刻的滚动总和，
  // 终段伺服据此把视口 Y 换算回同一内容位（见下方）。
  const scrollSumOf = () => page.evaluate((b) => {
    const body = document.querySelector('.editor-body');
    const el = body?.querySelector(`[data-bid="${b}"], [data-wrapbid="${b}"]`);
    const col = el?.closest('.editor-column');
    return window.scrollY + (body?.scrollTop || 0) + (col?.scrollTop || 0);
  }, toBid);
  const contentY = targetY + (await scrollSumOf());
  if (sampleSettle) {
    await page.evaluate((b) => {
      window.__ds = [];
      const t0 = performance.now();
      const find = () => {
        const body = document.querySelector('.editor-body');
        const units = [];
        const walk = (parent) => {
          for (const child of parent.children) {
            if (child.classList?.contains('editor-column')) { walk(child); continue; }
            if (child.classList?.contains('run-host')) { for (const p of child.children) units.push(p); continue; }
            units.push(child);
          }
        };
        walk(body);
        return units.find((u) => {
          const multi = u.getAttribute('data-bids');
          if (multi) return multi.split(',').includes(b);
          const own = u.getAttribute('data-bid') || u.getAttribute('data-wrapbid');
          if (own) return own === b;
          return u.querySelector('[data-bid]')?.getAttribute('data-bid') === b;
        }) || null;
      };
      const loop = () => {
        if (performance.now() - t0 > 6000) return;
        const el = find();
        if (el) {
          const r = el.getBoundingClientRect();
          const m = getComputedStyle(el).transform;
          const ls = m && m.startsWith('matrix') ? parseFloat(m.slice(7)) : 1;
          // 内容坐标：rect.top 是视口坐标，拖动自动滚动
          // 会平移它；落位跳变须在内容坐标比较（视口顶 +
          // 各滚动面 scrollTop），否则滚动量冒充帧差。
          const body = document.querySelector('.editor-body');
          const col = el.closest('.editor-column');
          const sc = window.scrollY + (body?.scrollTop || 0) + (col?.scrollTop || 0);
          window.__ds.push({ top: r.top, ctop: r.top + sc, lifted: el.classList.contains('mn-lifted'), ls });
        }
        requestAnimationFrame(loop);
      };
      loop();
    }, fromBid);
  }
  await page.mouse.move(from.cx, from.cy);
  await page.mouse.down();
  // 卡块桌面靠移动 ≥6px 拾起（步进首步即越阈）；文本族
  // 不拾起（mouseDrag 只用于卡块，kind 恒非 text）。
  const steps = 14;
  for (let i = 1; i <= steps; i++) {
    await page.mouse.move(from.cx + (to.cx - from.cx) * (i / steps), from.cy + (targetY - from.cy) * (i / steps));
    await page.waitForTimeout(30);
  }
  // 落点落定（线 AV 定因）：computeTarget 认拾起缓存 rect
  // + 累计滚动量，即落点槽位由指针的内容坐标决定。终点
  // 若落在边缘自动滚动带（64px）内，固定视口 Y 静止等
  // 待会让页面持续滚动、内容坐标下行、槽位前移一槽
  // （拖 A 实测 targetY=792/800，等待期滚动 228px 后落
  // tc05 后而非 tc04 后；FLIP 空档与落盘一致、产品自洽，
  // 属探针瞄准未锚定内容坐标）。故终段伺服：每帧按
  // 当前滚动总和把指针钉回目标内容坐标，滚动收敛后槽
  // 位即瞄准槽位，再松手。断言仍只认落盘序与瞄准槽位
  // 一致（锁行为），伺服只改驱动坐标系。
  for (let i = 0; i < 10; i++) {
    await page.mouse.move(to.cx, contentY - (await scrollSumOf()));
    await page.waitForTimeout(40);
  }
  await page.mouse.up();
  await page.waitForTimeout(900);
  if (sampleSettle) {
    // 采样须等到落定帧（落位弹簧 260ms，首个非拾起帧
    // 仍在弹簧行程中；认末两帧 top 稳定才读，高负载
    // 下 rAF 节流会使固定等待读不到落定帧）。
    await page.waitForFunction(() => {
      const ds = window.__ds || [];
      let lastLift = -1;
      ds.forEach((s, i) => { if (s.lifted) lastLift = i; });
      if (lastLift < 0) return false;
      const post = ds.slice(lastLift + 1).filter((s) => !s.lifted && s.top !== 0);
      return post.length >= 2 && Math.abs(post.at(-1).ctop - post.at(-2).ctop) < 0.05;
    }, { timeout: 8000 }).catch(() => {});
  }
  return true;
}

// ---------- 桌面：双栏拖动 ----------
const { ctx, page } = await mobilePage(browser, { ctx: { viewport: { width: 1280, height: 800 } }, init: ['hint'], pageerror: 'log200' });
await enableTruth(ctx);
await importZip(page, 'fixtures/twocol-mix.zip');
await openMemo(page, '双栏混排');
const dom0 = await domUnits(page);
const order0 = dom0.all;
ok('初始 DOM 全序含 tc01..tc15 相对序', eq(order0.filter((x) => x.startsWith('tc')), ['tc01', 'tc02', 'tc03', 'tc04', 'tc05', 'tc06', 'tc07', 'tc08', 'tc09', 'tc10', 'tc11', 'tc12', 'tc13', 'tc14', 'tc15']), order0.join(','));
ok('初始左栏 = 全序前 5 块', eq(dom0.left, order0.slice(0, 5)), dom0.left.join(','));

// 拖 A：tc01（音乐卡）拖到 tc04 之后（栏内），并采样落位帧
const expA = moved(order0, 'tc01', 'tc04');
const fromA = await unitRect(page, 'tc01');
ok('拖A 执行', await mouseDrag(page, 'tc01', 'tc04', 'bottom', true));
const dsA = await page.evaluate(() => window.__ds || []);
let lastLiftA = -1;
dsA.forEach((s, i) => { if (s.lifted) lastLiftA = i; });
// 落位帧认落定帧（采样窗末帧）：首个非拾起帧可能落在
// 落位动画中途，帧差随采样密度漂移。拾起帧 rect 含
// scale(ls) 变换（drag.js 拾起缩放绕抓取点补偿）：
// rect.top = 布局 top + 抓取点偏移×(1-ls)，比较前须
// 扣除该设计内位移，否则锁的是缩放量而非落位跳变
// （8816aba79c 实测 2.1–2.3px 假红）。抓取点在单元
// 中心（mouseDrag 以 from.cy 起拖）。
const afterA = lastLiftA >= 0 ? dsA.slice(lastLiftA + 1).filter((s) => !s.lifted && s.top !== 0).at(-1) : null;
const liftAdjA = lastLiftA >= 0 ? dsA[lastLiftA].ctop - (fromA.h / 2) * (1 - (dsA[lastLiftA].ls ?? 1)) : null;
ok('拖A 落位帧差 ≤2px', lastLiftA >= 0 && !!afterA && Math.abs(liftAdjA - afterA.ctop) <= 2,
  lastLiftA >= 0 && afterA ? `lift=${dsA[lastLiftA].ctop.toFixed(1)} adj=${liftAdjA.toFixed(1)} post=${afterA.ctop.toFixed(1)}` : `samples=${dsA.length} lastLift=${lastLiftA}`);
const mA = await settle(() => readMemo(page, '双栏混排'), (v) => eq(v?.ids, expA)); // 探针债⑤：镜像收敛轮询，断言不变
ok('拖A 后落盘序', eq(mA.ids, expA), mA.ids.join(','));
// Diag 落盘为 1s 节流合并写（批10 T-F）：落位后 900ms 固定
// 等再读会落在节流窗内假红，改轮询等目标行落盘（200ms 步
// 进、上限约 6s）后仍按原判据断言。只改读取时序。
let diagA = await page.evaluate(() => (localStorage.getItem('moment_diag_v1') || ''));
for (let i = 0; !diagA.includes('move block tc01') && i < 30; i++) {
  await page.waitForTimeout(200);
  diagA = await page.evaluate(() => (localStorage.getItem('moment_diag_v1') || ''));
}
ok('Diag 有 move block tc02', diagA.includes('move block tc01'));

// 拖 B：tc05（图片，左栏末）跨栏拖到 tc07 之后
const expB = moved(expA, 'tc05', 'tc07');
ok('拖B 执行', await mouseDrag(page, 'tc05', 'tc07', 'bottom'));
const mB = await settle(() => readMemo(page, '双栏混排'), (v) => eq(v?.ids, expB));
ok('拖B 后落盘序', eq(mB.ids, expB), mB.ids.join(','));
const domB = await domUnits(page);
ok('拖B 后 DOM 全序 == 落盘序', eq(domB.all, mB.ids), domB.all.join(','));

// 撤销回退拖 B（先点入文本块保证桥的撤销快捷键有焦点宿主）
const uPt = await unitRect(page, 'tc03');
await page.mouse.click(uPt.cx, uPt.cy);
await page.waitForTimeout(300);
await page.keyboard.press('Control+z');
const mU = await settle(() => readMemo(page, '双栏混排'), (v) => eq(v?.ids, expA));
ok('撤销后顺序回到拖A后', eq(mU.ids, expA), mU.ids.join(','));
// 重做恢复拖 B（后续布局断言以拖B后状态为基线）
await page.keyboard.press('Control+y');
const mR = await settle(() => readMemo(page, '双栏混排'), (v) => eq(v?.ids, expB));
ok('重做后顺序回到拖B后', eq(mR.ids, expB), mR.ids.join(','));

// 开启独立双栏（菜单开关，既有探针的 $eval 点法）→ 落锚；拖 C 跨栏后左栏块数保持
// fab 已改 onpointerdown 触发（批 6 E-9），e.click() 不再
// 触发，改真实指针派发（与 probe_pages_editor_rust 同法）
await page.$eval('.editor-fab.right', (e) => {
  const r = e.getBoundingClientRect();
  const opts = { bubbles: true, clientX: r.x + r.width / 2, clientY: r.y + r.height / 2 };
  e.dispatchEvent(new PointerEvent('pointerdown', opts));
  e.dispatchEvent(new PointerEvent('pointerup', opts));
});
await page.waitForSelector('.editor-menu-panel', { timeout: 8000 });
await page.$eval('.editor-column-mode-toggle', (e) => e.click());
await page.waitForTimeout(900);
const mT = await settle(() => readMemo(page, '双栏混排'), (v) => !!v?.layout);
ok('开双栏后 layout 锚存在', !!mT.layout, JSON.stringify(mT.layout).slice(0, 80));
const leftCount = mT.layout ? mT.layout.left.length : -1;
const domT = await domUnits(page);
ok('锚 left 与 DOM 左栏一致', mT.layout && eq(mT.layout.left, domT.left), (mT.layout?.left || []).join(',') + ' vs ' + domT.left.join(','));
// 关菜单再拖（第六批集成定罪）：双栏开关是 switch 行，点击后
// 菜单按设计保持打开、遮罩在场，此时拖拽无从命中块——探针须
// 先点遮罩关菜单（真实用户同理）。早期拼合树上菜单恰已关闭
// 故未暴露；最终树上为确定性失败，属探针步骤缺失、非应用缺陷
await page.mouse.click(640, 760);
await page.waitForFunction(() => !document.querySelector('.editor-menu-panel'), null, { timeout: 5000 }).catch(() => {});
await page.waitForTimeout(300);
// 拖 C：右栏首块拖到左栏 tc01 之后
const rightFirst = domT.right.find((b) => ['tc01','tc05','tc07','tc13','tc15'].includes(b)) || domT.right[0];
ok('拖C 执行', await mouseDrag(page, rightFirst, 'tc01', 'bottom'));
const mC = await settle(() => readMemo(page, '双栏混排'), (v) => !!v?.layout && v.layout.left.length === leftCount && v.layout.left.includes(rightFirst));
ok('拖C 后 layout 左栏块数保持', mC.layout && mC.layout.left.length === leftCount, `left=${mC.layout?.left.length} want ${leftCount}`);
const domC = await domUnits(page);
ok('拖C 后 DOM 左栏 == layout.left', mC.layout && eq(domC.left, mC.layout.left), domC.left.join(','));
ok('拖C 后被拖块进了左栏', domC.left.includes(rightFirst));

// 落盘重开一致
await page.click('.editor-fab.left');
await page.waitForTimeout(1200);
await openMemo(page, '双栏混排');
const mRe = await readMemo(page, '双栏混排');
ok('重开顺序一致', eq(mRe.ids, mC.ids), mRe.ids.join(','));
await ctx.close();

// ---------- 触摸：长按原子块 + 拖柄拖文本 ----------
const { ctx: ctx2, page: p2 } = await mobilePage(browser, { ctx: { isMobile: true }, init: ['hint'], pageerror: (e) => console.log('PAGEERROR(m)', String(e).slice(0, 200)) });
await enableTruth(ctx2);
await importZip(p2, 'fixtures/twocol-mix.zip');
await openMemo(p2, '双栏混排');
const cdp = await ctx2.newCDPSession(p2);
const touchDrag = async (x0, y0, x1, y1, holdMs) => {
  await cdp.send('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [{ x: x0, y: y0, id: 1 }] });
  await p2.waitForTimeout(holdMs);
  const steps = 12;
  for (let i = 1; i <= steps; i++) {
    await cdp.send('Input.dispatchTouchEvent', { type: 'touchMove', touchPoints: [{ x: x0 + (x1 - x0) * (i / steps), y: y0 + (y1 - y0) * (i / steps), id: 1 }] });
    await p2.waitForTimeout(40);
  }
  await cdp.send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
  await p2.waitForTimeout(700);
};
// 文本块：点按后无拖柄元素；长按拖 tc02 到 tc03 之后
// 不拾起不重排（文本族拾起全删）
await scrollUnitIntoView(p2, 'tc02');
const t2 = await unitRect(p2, 'tc02');
await cdp.send('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [{ x: t2.cx, y: t2.cy, id: 1 }] });
await cdp.send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
await p2.waitForTimeout(800);
ok('触摸点按后无拖柄元素', await noHandleEl(p2));
// 点按 tc03 移光标（与旧武装前置同驱动、断言改判不重排）
const t3tap = await unitRect(p2, 'tc03');
await cdp.send('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [{ x: t3tap.cx, y: t3tap.cy, id: 1 }] });
await cdp.send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
await p2.waitForTimeout(500);
await scrollUnitIntoView(p2, 'tc02');
const t2b2 = await unitRect(p2, 'tc02');
const t3 = await unitRect(p2, 'tc03');
await touchDrag(t2b2.cx, t2b2.cy, t3.cx, t3.bottom - 3, 750);
const dragClsT = await p2.evaluate(() => !!document.querySelector('.mn-lifted'));
ok('文本块长按拖后无残留拾起态', !dragClsT);
const mm1 = await readMemo(p2, '双栏混排');
ok('触摸长按拖文本不重排', eq(mm1.ids.filter((x) => x.startsWith('tc')).slice(0, 4), ['tc01', 'tc02', 'tc03', 'tc04']), mm1.ids.join(','));
// 原子块：长按音乐卡 tc01 → 拾起（.mn-lifted）→ 短距离拖到 tc02 之后
await scrollUnitIntoView(p2, 'tc01');
const t1 = await unitRect(p2, 'tc01');
const t2b = await unitRect(p2, 'tc02');
await cdp.send('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [{ x: t1.cx, y: t1.cy, id: 1 }] });
await p2.waitForTimeout(750);
const draggingCls = await p2.evaluate(() => document.querySelector('.mn-lifted')?.getAttribute('data-wrapbid') || document.querySelector('.mn-lifted')?.getAttribute('data-bid') || null);
ok('长按后进入拾起态', draggingCls === 'tc01', String(draggingCls));
for (let i = 1; i <= 12; i++) {
  await cdp.send('Input.dispatchTouchEvent', { type: 'touchMove', touchPoints: [{ x: t1.cx + (t2b.cx - t1.cx) * (i / 12), y: t1.cy + (t2b.bottom - 3 - t1.cy) * (i / 12), id: 1 }] });
  await p2.waitForTimeout(40);
}
await cdp.send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
await p2.waitForTimeout(800);
const mm2 = await readMemo(p2, '双栏混排');
ok('长按拖音乐卡后顺序', eq(mm2.ids.filter((x) => x.startsWith('tc')).slice(0, 5), ['tc02', 'tc01', 'tc03', 'tc04', 'tc05']), mm2.ids.join(','));
await ctx2.close();

await browser.close();
done('DRAG SORT ALL PASS', (f) => `DRAG SORT ${f} FAILURES`);
