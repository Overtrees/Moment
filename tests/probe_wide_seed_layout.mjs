// 宽屏种子笔记两列错位 + 分隔线压结尾段（云端实测缺陷）。
// 定因：①规范估高把表格/代码/公式等 MD 面全估成短段，
// 分界按假高平衡——种子混搭篇左栏实高 371、右栏 496，
// 且尾随空段压右栏顶、两栏顶差 35.5px；②.md-preview
// 首/末子 margin 清零吃掉 hr 的 0.85em，线下距结尾段
// 仅 4px。修复后锁行为：右栏以表格起头且与左栏顶对
// 齐、两栏实高差收敛、分隔线上下距 ≥12px（窄屏同
// 口径负对照：间距机制与栏数无关、不得只修宽屏）。
import { serveDist, distArg, launchBrowser, waitSplash, makeChecker } from './lib/harness.mjs';

const { ok, finish } = makeChecker('dash');
const dist = distArg();
const { server, base } = await serveDist({ dist });
const browser = await launchBrowser();
const shotDir = process.env.SHOT_DIR || '';

async function openSeed(vp, init) {
  const ctx = await browser.newContext({ viewport: vp });
  await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
  if (init) await ctx.addInitScript(init);
  const page = await ctx.newPage();
  page.on('pageerror', (e) => console.log('PAGEERROR', String(e).slice(0, 200)));
  await page.goto(base + '?open=demo_mix', { waitUntil: 'load' });
  await page.waitForSelector('.editor-body', { timeout: 20000 });
  await waitSplash(page, { anim: true });
  await page.waitForTimeout(1500);
  return { ctx, page };
}

const measure = () => {
  const body = document.querySelector('.editor-body');
  const cols = [...body.querySelectorAll(':scope > .editor-column')];
  const bidOf = (el) => el.getAttribute('data-bid') || el.querySelector('[data-bid]')?.getAttribute('data-bid');
  // 栏内可见内容跨度：首/末个有文本或媒体面的块（尾随
  // 空段不计入跨度，但其占位会把首个可见块顶下去，
  // 顶对齐断言正是对它的量测）。
  const colInfo = (col) => {
    const blocks = [...col.children].map((el) => {
      const r = el.getBoundingClientRect();
      const bid = el.getAttribute('data-bids')?.split(',')[0]
        || el.querySelector('[data-bids]')?.getAttribute('data-bids')?.split(',')[0]
        || el.getAttribute('data-bid')
        || el.querySelector('[data-bid]')?.getAttribute('data-bid');
      return { bid, top: r.top, bottom: r.bottom, text: (el.innerText || '').trim() };
    });
    const visible = blocks.filter((b) => b.text.length > 0);
    return {
      firstBid: visible[0]?.bid, firstChildBid: blocks[0]?.bid, firstTop: visible[0]?.top,
      span: visible.length ? Math.max(...visible.map((b) => b.bottom)) - visible[0].top : 0,
      bids: blocks.map((b) => b.bid),
    };
  };
  const hr = body.querySelector('hr');
  const hrR = hr?.getBoundingClientRect();
  const end = body.querySelector('[data-bids="mx13"]')?.getBoundingClientRect();
  const divEl = body.querySelector('[data-bids="mx12"]');
  const prev = divEl?.previousElementSibling?.getBoundingClientRect();
  return {
    cls: body.className,
    left: cols[0] ? colInfo(cols[0]) : null,
    right: cols[1] ? colInfo(cols[1]) : null,
    hrGapBelow: hrR && end ? end.top - hrR.bottom : null,
    hrGapAbove: hrR && prev ? hrR.top - prev.bottom : null,
    hrInRight: cols[1] ? !!cols[1].querySelector('hr') : null,
  };
};

for (const vp of [{ width: 1440, height: 900 }, { width: 1024, height: 768 }]) {
  const { ctx, page } = await openSeed(vp);
  const m = await page.evaluate(measure);
  console.log(`VP${vp.width}`, JSON.stringify(m));
  ok(`${vp.width} 流式双栏`, m.cls.includes('is-flow-columns') && !!m.left && !!m.right, m.cls);
  ok(`${vp.width} 右栏以表格 mx9 起头（尾随空段不压栏顶）`,
    m.right?.firstChildBid === 'mx9', `firstChild=${m.right?.firstChildBid} bids=${m.right?.bids.join(',')}`);
  ok(`${vp.width} 两栏首个可见块顶对齐 ≤2px`,
    Math.abs(m.left.firstTop - m.right.firstTop) <= 2,
    `leftTop=${m.left.firstTop?.toFixed(1)} rightTop=${m.right.firstTop?.toFixed(1)}`);
  ok(`${vp.width} 两栏可见跨度差 ≤110px（旧估高差 125px；种子后半表格/公式/代码集中，此为最优分界）`,
    Math.abs(m.left.span - m.right.span) <= 110,
    `leftSpan=${m.left.span.toFixed(1)} rightSpan=${m.right.span.toFixed(1)}`);
  ok(`${vp.width} 分隔线在右栏且下距结尾段 ≥12px（旧 4px）`,
    m.hrInRight && m.hrGapBelow >= 12, `gapBelow=${m.hrGapBelow?.toFixed(1)}`);
  ok(`${vp.width} 分隔线上距前块 ≥12px（旧 8px）`,
    m.hrGapAbove >= 12, `gapAbove=${m.hrGapAbove?.toFixed(1)}`);
  if (shotDir) await page.screenshot({ path: `${shotDir}/wide-seed-fixed-${vp.width}.png`, fullPage: true });
  await ctx.close();
}

// 独立滚动首开落锚同走规范分界：右栏同样以表格起头。
{
  const { ctx, page } = await openSeed({ width: 1440, height: 900 },
    () => localStorage.setItem('sj_editor_independent_scroll', '1'));
  const m = await page.evaluate(measure);
  console.log('INDEP', JSON.stringify(m));
  ok('独立模式右栏以表格 mx9 起头且顶对齐 ≤2px',
    m.cls.includes('is-independent-scroll') && m.right?.firstChildBid === 'mx9'
      && Math.abs(m.left.firstTop - m.right.firstTop) <= 2,
    `cls=${m.cls} firstChild=${m.right?.firstChildBid} dTop=${Math.abs(m.left.firstTop - m.right.firstTop).toFixed(1)}`);
  await ctx.close();
}

// 窄屏负对照：单栏下分隔线间距同口径（机制修复非宽屏特调）。
{
  const { ctx, page } = await openSeed({ width: 500, height: 800 });
  const m = await page.evaluate(measure);
  console.log('NARROW', JSON.stringify(m));
  ok('窄屏单栏分隔线下距结尾段 ≥12px',
    !m.left && m.hrGapBelow >= 12, `gapBelow=${m.hrGapBelow?.toFixed(1)}`);
  await ctx.close();
}

await browser.close();
server.close();
finish('WIDE-SEED FAILURES');
