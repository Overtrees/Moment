// 专用探针：底部槽位让位协调（fix_web_swupd_frame）。
// 病史：底部同槽位（左右 max(16px, env)、底 env+16、圆角
// 28）四占用者——只读/会话横幅 .storage-readonly-banner
// （z 3900、常驻、0.5px 警告橙边框）、应用 toast
// .backup-toast（z 5000）、外壳更新条 #mn-swupd（z 6000）、
// 外壳救援条 #mn-rescue-bar（z 6001）——原本零叠放协调：
// 横幅两行高（65）大于 toast（50）/两条外壳条（58），同槽
// 叠加时其橙边框从上层条背后露出顶边与上圆角，呈一圈黄
// 框（2026-12-01 真机实报：更新条被黄框包裹，截图量测横
// 幅顶边高出更新条 7.3pt、底边/两侧重合；box 生产实测
// 7px 逐项吻合）。
// 修复：横幅恒让位——panels.css 横幅 bottom 末项消费
// --mn-bottom-slot-lift（缺省 0 = 原口径），index.html 外
// 壳槽位协调器实测在场上层占用者最大高度 + 8px 写入。
// 本探针锁机制（inset=34 一档，几何与引擎无关）：
//  ① 横幅独处：变量未设、落定间隙 == inset+16（原口径
//     逐值不变）；
//  ② 横幅 + 任一上层占用者（更新条/救援条/合成 toast/
//     更新条+toast 同场）：变量 == 最大高度+8、横幅底边
//     恰在最顶占用者顶边之上 8px（间隙 ∈ [7,9]）、横幅与
//     占用者零重叠；且占用者自身落定间隙仍 == inset+16
//     （上层三者行为逐值不动）；
//  ③ 像素面：更新条同场时，以其 border-box 外扩 3px 的
//     环带内扫描警告橙像素（#ff9500 族）须为零——黄框的
//     本体就是这圈像素，几何断言之外再锁绘制面；
//  ④ 占用者移除后变量清零、横幅回落 inset+16；
//  ⑤ 负对照：人为把横幅 bottom 内联压回旧公式（模拟修
//     复前），同一套重叠/像素检测必须转红（量法自检，
//     证断言咬得住缺陷本体），清除内联后复绿。
// 合成挂载口径：横幅/toast/两条外壳条均按生产代码同构
// 造（同 class/id/文案、挂进与生产相同的父节点），样式
// 取被测页真实级联——协调器的输入就是 DOM 在场与高度，
// 与生产渲染出的 DOM 无别；toast 的真实删除流路径由
// probe_undo_toast_safearea 守，不在此重复。
// Chromium 口径（box）；真机终判随部署后用户目检一格。
// 用法：node probe_bottom_slot_stack.mjs [base]
import { chromium } from 'playwright-core';
const base = process.argv[2] || 'http://localhost:8096/';
const exe = process.env.CHROME_EXE || process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const L = (...a) => console.log(...a);
let fails = 0;
const ok = (name, cond, extra = '') => { L(cond ? '✓' : '✗ FAIL', name, extra); if (!cond) fails++; };
const INSET = 34;

const ctx = await browser.newContext({
  viewport: { width: 393, height: 852 }, deviceScaleFactor: 3,
  hasTouch: true, isMobile: true,
  userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1',
});
const page = await ctx.newPage();
page.on('pageerror', (e) => L('PAGE_ERROR', String(e).slice(0, 160)));
const cdp = await ctx.newCDPSession(page);
await cdp.send('Emulation.setSafeAreaInsetsOverride', { insets: { top: 59, left: 0, bottom: INSET, right: 0 } });
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 30000 });
await page.waitForTimeout(1000);

const envB = await page.evaluate(() => {
  const d = document.createElement('div');
  d.style.cssText = 'position:fixed;top:0;left:0;visibility:hidden;padding-bottom:env(safe-area-inset-bottom)';
  document.body.appendChild(d);
  const v = parseFloat(getComputedStyle(d).paddingBottom);
  d.remove();
  return v;
});
ok('env 注入对账', envB === INSET, `env=${envB}`);

// ── 合成挂载（生产同构）────────────────────────────
await page.evaluate(() => {
  if (!document.querySelector('.storage-readonly-banner')) {
    const d = document.createElement('div');
    d.className = 'storage-readonly-banner';
    d.setAttribute('role', 'alert');
    const s = document.createElement('span');
    s.textContent = '无痕/临时会话：本地数据库在此模式下不可用，本次内容只保存在此窗口，关闭后即清除。';
    d.appendChild(s);
    document.querySelector('.page-current').appendChild(d);
  }
});
await page.waitForTimeout(300);

const state = () => page.evaluate(() => {
  const info = (sel) => {
    const el = document.querySelector(sel);
    if (!el) return null;
    const r = el.getBoundingClientRect();
    return { top: r.top, bottom: r.bottom, h: el.offsetHeight, gap: innerHeight - r.bottom };
  };
  return {
    lift: document.documentElement.style.getPropertyValue('--mn-bottom-slot-lift'),
    liftCs: getComputedStyle(document.documentElement).getPropertyValue('--mn-bottom-slot-lift').trim(),
    banner: info('.storage-readonly-banner'),
    swupd: info('#mn-swupd'),
    rescue: info('#mn-rescue-bar'),
    toast: info('.backup-toast'),
  };
});
const settleAnims = () => page.evaluate(() => {
  for (const sel of ['#mn-swupd', '#mn-rescue-bar', '.backup-toast']) {
    const el = document.querySelector(sel);
    if (el) for (const a of el.getAnimations()) a.finish();
  }
});
const mountShellBar = (id) => page.evaluate((id) => {
  const old = document.getElementById(id); if (old) old.remove();
  const bar = document.createElement('div');
  bar.id = id;
  if (id === 'mn-swupd') {
    bar.setAttribute('role', 'status');
    bar.innerHTML = '<span class="mn-swupd-text">新版本可用</span><button class="mn-swupd-btn">点击更新</button><button class="mn-swupd-close">×</button>';
  } else {
    bar.setAttribute('role', 'alert');
    bar.innerHTML = '<span class="mn-rescue-bar-text">应用似乎没有响应</span><button class="mn-rescue-bar-btn">点此修复</button><button class="mn-rescue-bar-close">×</button>';
  }
  document.body.appendChild(bar);
}, id);
const unmount = (sel) => page.evaluate((s) => { const el = document.querySelector(s); if (el) el.remove(); }, sel);

// 环带橙像素扫描：目标元素 border-box 外扩 3px、挖去本
// 体（含 1px 容差）的环带内，#ff9500 族像素计数。
async function ringOrange(sel) {
  const shot = await page.screenshot({ type: 'png' });
  return page.evaluate(async (args) => {
    const [b64, sel] = args;
    const img = await new Promise((res, rej) => {
      const i = new Image();
      i.onload = () => res(i); i.onerror = rej;
      i.src = 'data:image/png;base64,' + b64;
    });
    const cv = document.createElement('canvas');
    cv.width = img.width; cv.height = img.height;
    const g = cv.getContext('2d', { willReadFrequently: true });
    g.drawImage(img, 0, 0);
    const data = g.getImageData(0, 0, img.width, img.height).data;
    const el = document.querySelector(sel);
    const r = el.getBoundingClientRect();
    const dsf = img.width / innerWidth;
    const x0 = Math.max(0, Math.floor((r.left - 3) * dsf)), x1 = Math.min(img.width - 1, Math.ceil((r.right + 3) * dsf));
    const y0 = Math.max(0, Math.floor((r.top - 3) * dsf)), y1 = Math.min(img.height - 1, Math.ceil((r.bottom + 3) * dsf));
    const ix0 = Math.ceil((r.left + 1) * dsf), ix1 = Math.floor((r.right - 1) * dsf);
    const iy0 = Math.ceil((r.top + 1) * dsf), iy1 = Math.floor((r.bottom - 1) * dsf);
    let n = 0;
    for (let y = y0; y <= y1; y++) {
      for (let x = x0; x <= x1; x++) {
        if (x >= ix0 && x <= ix1 && y >= iy0 && y <= iy1) continue;
        const i = (y * img.width + x) * 4;
        const R = data[i], G = data[i + 1], B = data[i + 2];
        if (R > 200 && G > 95 && G < 195 && B < 115 && R - B > 110) n++;
      }
    }
    return n;
  }, [shot.toString('base64'), sel]);
}

// ① 横幅独处
let st = await state();
ok('① 横幅在场', !!st.banner, st.banner ? `h=${st.banner.h}` : '缺失');
ok('① 独处时让位变量未设', st.lift === '', `lift="${st.lift}"`);
ok('① 独处落定间隙 == inset+16', st.banner && Math.abs(st.banner.gap - (INSET + 16)) <= 0.6, `gap=${st.banner && st.banner.gap}`);

// ②a 横幅 + 更新条
await mountShellBar('mn-swupd');
await page.waitForTimeout(350);
await settleAnims();
st = await state();
ok('②a 更新条在场', !!st.swupd, st.swupd ? `h=${st.swupd.h}` : '缺失');
ok('②a 更新条落定间隙仍 == inset+16（行为不动）', st.swupd && Math.abs(st.swupd.gap - (INSET + 16)) <= 0.6, `gap=${st.swupd && st.swupd.gap}`);
ok('②a 让位变量 == 更新条高+8', st.lift === `${st.swupd.h + 8}px`, `lift=${st.lift} swupdH=${st.swupd.h}`);
{
  const clearance = st.swupd.top - st.banner.bottom;
  ok('②a 横幅底边在更新条顶之上 8px（零重叠）', clearance >= 7 && clearance <= 9.5, `clearance=${clearance.toFixed(1)}`);
}
const ringA = await ringOrange('#mn-swupd');
ok('③ 更新条外环带警告橙像素为零（无黄框）', ringA === 0, `orangePx=${ringA}`);
await page.screenshot({ path: '/tmp/slot_banner_swupd.png' });

// ⑤ 负对照：横幅 bottom 内联压回旧公式 → 检测必须转红
await page.evaluate(() => {
  document.querySelector('.storage-readonly-banner').style.bottom = 'calc(env(safe-area-inset-bottom) + 16px)';
});
await page.waitForTimeout(300);
st = await state();
{
  const clearance = st.swupd.top - st.banner.bottom;
  ok('⑤ 负对照：压回旧公式后横幅与更新条重叠（检测咬住）', clearance < 0, `clearance=${clearance.toFixed(1)}`);
}
const ringNeg = await ringOrange('#mn-swupd');
ok('⑤ 负对照：环带出现警告橙像素（黄框复现）', ringNeg > 0, `orangePx=${ringNeg}`);
await page.screenshot({ path: '/tmp/slot_negative.png' });
await page.evaluate(() => {
  document.querySelector('.storage-readonly-banner').style.bottom = '';
});
await page.waitForTimeout(300);
st = await state();
{
  const clearance = st.swupd.top - st.banner.bottom;
  ok('⑤ 清除内联后让位复位（间隙 8px）', clearance >= 7 && clearance <= 9.5, `clearance=${clearance.toFixed(1)}`);
}

// ④ 移除更新条 → 回落
await unmount('#mn-swupd');
await page.waitForTimeout(300);
st = await state();
ok('④ 更新条移除后变量清零', st.lift === '', `lift="${st.lift}"`);
ok('④ 横幅回落间隙 == inset+16', st.banner && Math.abs(st.banner.gap - (INSET + 16)) <= 0.6, `gap=${st.banner && st.banner.gap}`);

// ②b 横幅 + 救援条
await mountShellBar('mn-rescue-bar');
await page.waitForTimeout(350);
await settleAnims();
st = await state();
ok('②b 让位变量 == 救援条高+8', st.lift === `${st.rescue.h + 8}px`, `lift=${st.lift} rescueH=${st.rescue.h}`);
{
  const clearance = st.rescue.top - st.banner.bottom;
  ok('②b 横幅底边在救援条顶之上 8px', clearance >= 7 && clearance <= 9.5, `clearance=${clearance.toFixed(1)}`);
}
await unmount('#mn-rescue-bar');
await page.waitForTimeout(300);

// ②c 横幅 + toast，且与更新条同场（取最大高）
await page.evaluate(() => {
  const t = document.createElement('div');
  t.className = 'backup-toast has-action';
  t.innerHTML = '<span class="backup-toast-text">备忘已删除</span><button class="undo-toast-btn">撤销</button>';
  document.body.appendChild(t);
});
await mountShellBar('mn-swupd');
await page.waitForTimeout(350);
await settleAnims();
st = await state();
{
  const maxH = Math.max(st.toast.h, st.swupd.h);
  ok('②c 让位变量 == max(toast, 更新条)+8', st.lift === `${maxH + 8}px`, `lift=${st.lift} toastH=${st.toast.h} swupdH=${st.swupd.h}`);
  const topMost = Math.min(st.toast.top, st.swupd.top);
  const clearance = topMost - st.banner.bottom;
  ok('②c 横幅底边在最顶占用者之上 8px', clearance >= 7 && clearance <= 9.5, `clearance=${clearance.toFixed(1)}`);
}
await unmount('.backup-toast');
await unmount('#mn-swupd');
await page.waitForTimeout(300);
st = await state();
ok('②c 全部移除后变量清零、横幅回落', st.lift === '' && st.banner && Math.abs(st.banner.gap - (INSET + 16)) <= 0.6, `lift="${st.lift}" gap=${st.banner && st.banner.gap}`);

await ctx.close();
await browser.close();
L(fails === 0 ? 'ALL PASS' : `${fails} FAILURES`);
process.exit(fails === 0 ? 0 : 1);
