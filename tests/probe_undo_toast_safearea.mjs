// 专用探针：底部浮动条进场行程的安全区锁（fix_web_popup_safearea）。
// 病史：.backup-toast（撤销/状态/导出三面共用）与外壳两条
// （#mn-swupd / #mn-rescue-bar，进场关键帧经 verify §13(v)
// 与 toast 逐值同体）的进场 translateY(24px) 超出其静止底
// 距的恒定保证间隙（bottom = env + 16px 中只有 16px 是恒
// 定值）：进场初帧条底边被推过安全带下界——env=0（标签
// 页形态）时出屏 -6.4px、52% 不透明度时距屏底仅 5.4px；
// env=34（standalone）时侵入安全带 6.4px——即「弹出时底
// 部实心栏」，与 2026-11-23 确认底表进场位移定案同型。
// 修复：行程 24px → 12px（时长/曲线/缩放/淡入不变），全程
// 底边间隙 ≥ env + 约 5px。
// 本探针锁机制（两档 inset × 三个面）：
//  ① 真实路径：CDP 触摸左滑删除种子篇 → 撤销 toast 出现；
//     外壳两条按外壳脚本同法合成挂载（样式取被测页的
//     index.html 内联 <style>，即真实级联）。
//  ② WAAPI 定格进场帧 t ∈ {0,10,20,30,45,60,90,130,180,
//     219}ms，逐帧量底边间隙 bottomGap：
//     (a) 全帧 bottomGap ≥ inset − 0.5（永不出屏/不跌破
//         安全带下界）；
//     (b) 不透明度 ≥ 0.3 的帧 bottomGap ≥ inset + 8（可见
//         期始终退出安全带并留设计间隙）。
//     修复前基线必红（负对照）：env=0 t=0 gap=−6.4 违 (a)、
//     t=30 gap=5.4 违 (b)；env=34 t=0 gap=27.6 违 (a)。
//  ③ env=34 档落定帧像素校验（差分量法）：显/隐 toast 两
//     截图在安全带内作差，toast 本体像素须为零——静止底距
//     若回归入带，此帧满不透明度下差分必抓。进场早期帧不
//     做像素判：侵入帧不透明度 ≈0.13、且背后常为近白卡片，
//     差分量级低于噪声阈（实测 worstΔ=0 误绿）——该面无阴
//     影、绘制严格限于 border-box，进场期以 (a)/(b) 的盒
//     几何为全真相，不用不可靠的像素量法充数。
//  ④ 落定态：bottomGap == inset + 16（±0.6）、computed
//     bottom == (inset+16)px、toast 文案/撤销钮在场。
// Chromium 口径（box），WebKit 终判留真机格（本案机制为
// 几何量、与引擎无关；box WebKit 无 inset 注入面）。
// 用法：node probe_undo_toast_safearea.mjs [base]
import { chromium } from 'playwright-core';
const base = process.argv[2] || 'http://localhost:8096/';
const exe = process.env.CHROME_EXE || process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const L = (...a) => console.log(...a);
let fails = 0;
const ok = (name, cond, extra = '') => { L(cond ? '✓' : '✗ FAIL', name, extra); if (!cond) fails++; };

const FRAMES = [0, 10, 20, 30, 45, 60, 90, 130, 180, 219];

async function frameGaps(page, selector) {
  return page.evaluate((args) => {
    const [sel, frames] = args;
    const el = document.querySelector(sel);
    if (!el) return null;
    const anims = el.getAnimations();
    const out = [];
    for (const t of frames) {
      for (const a of anims) { a.pause(); a.currentTime = t; }
      const r = el.getBoundingClientRect();
      const cs = getComputedStyle(el);
      out.push({ t, gap: Math.round((innerHeight - r.bottom) * 10) / 10, op: Math.round(parseFloat(cs.opacity) * 100) / 100 });
    }
    // 不 cancel：动画保持暂停态，后续像素检查还要定格
    // 早期帧、落定检查靠 finish() 跳终态。cancel 会摘除
    // 动画使元素回落自然样式（=落定态），定格即失效——
    // 首版探针在此误绿过一次（t=10 差分零像素实为落定帧）。
    return out;
  }, [selector, FRAMES]);
}

function checkFrames(tag, inset, gaps) {
  ok(`${tag} 进场帧已采`, Array.isArray(gaps) && gaps.length === FRAMES.length, gaps ? `${gaps.length} 帧` : '无元素');
  if (!gaps) return;
  const minGap = Math.min(...gaps.map((g) => g.gap));
  ok(`${tag} (a) 全帧底边间隙 ≥ inset−0.5`, minGap >= inset - 0.5, `min=${minGap} inset=${inset}`);
  const vis = gaps.filter((g) => g.op >= 0.3);
  const minVis = Math.min(...vis.map((g) => g.gap));
  ok(`${tag} (b) 可见帧间隙 ≥ inset+8`, minVis >= inset + 8, `minVis=${minVis} @op≥0.3`);
}

async function bandPixels(page, tag, inset) {
  // 差分量法：同一帧（动画已定格/落定）下显/隐 toast 各截
  // 一张，两图在安全带内逐像素作差——差值即 toast 本体在
  // 带内画的像素（页面内容两帧相同、不入差分）。带内须
  // 零差分像素。直接比根底色会被带内页面内容（卡片/标题
  // 本就流过安全带）误红，故不用绝对值口径。
  const sel = '.backup-toast.has-action';
  const shotA = await page.screenshot({ type: 'png' });
  await page.evaluate((s) => { document.querySelector(s).style.visibility = 'hidden'; }, sel);
  const shotB = await page.screenshot({ type: 'png' });
  await page.evaluate((s) => { document.querySelector(s).style.visibility = ''; }, sel);
  const res = await page.evaluate(async (args) => {
    const [a64, b64, inset] = args;
    const load = (b64) => new Promise((res2, rej) => {
      const img = new Image();
      img.onload = () => res2(img); img.onerror = rej;
      img.src = 'data:image/png;base64,' + b64;
    });
    const [ia, ib] = [await load(a64), await load(b64)];
    const cv = document.createElement('canvas');
    cv.width = ia.width; cv.height = ia.height;
    const g = cv.getContext('2d', { willReadFrequently: true });
    g.drawImage(ia, 0, 0);
    const da = g.getImageData(0, 0, ia.width, ia.height).data;
    g.clearRect(0, 0, ia.width, ia.height);
    g.drawImage(ib, 0, 0);
    const db = g.getImageData(0, 0, ib.width, ib.height).data;
    const W = ia.width, dsf = W / innerWidth;
    let diffPx = 0, worst = 0;
    // 带内（距底 2..inset−2）× toast 横向跨度（16..377，
    // 内缩 4px 避开圆角边缘的抗锯齿差分噪声）
    for (let fb = 2; fb <= inset - 2; fb += 2) {
      const y = Math.round((innerHeight - fb) * dsf);
      for (let x = Math.round(20 * dsf); x < Math.round(373 * dsf); x += Math.round(2 * dsf)) {
        const i = (y * W + x) * 4;
        const delta = Math.max(Math.abs(da[i] - db[i]), Math.abs(da[i + 1] - db[i + 1]), Math.abs(da[i + 2] - db[i + 2]));
        if (delta > worst) worst = delta;
        if (delta > 8) diffPx++;
      }
    }
    return { diffPx, worst };
  }, [shotA.toString('base64'), shotB.toString('base64'), inset]);
  ok(`${tag} 安全带内 toast 本体零像素（差分）`, res.diffPx === 0, `diffPx=${res.diffPx} worstΔ=${res.worst}`);
}

async function runRegime(inset) {
  const ctx = await browser.newContext({
    viewport: { width: 393, height: 852 }, deviceScaleFactor: 3,
    hasTouch: true, isMobile: true,
    userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1',
  });
  const page = await ctx.newPage();
  const cdp = await ctx.newCDPSession(page);
  await cdp.send('Emulation.setSafeAreaInsetsOverride', { insets: { top: 59, left: 0, bottom: inset, right: 0 } });
  const touch = (type, x, y) => cdp.send('Input.dispatchTouchEvent', {
    type, touchPoints: type === 'touchEnd' || type === 'touchCancel' ? [] : [{ x, y, id: 1 }],
  });
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 30000 });
  // 就绪门（2026-12-06 普查补全，定因见
  // docs/reports/probe_drift_rootfix_20261206.md）：原固定
  // 1000ms 后即以 CDP 触摸串左滑删除，落在 #mn-splash
  // 覆盖窗内时触点被覆盖层吞（与 delete_undo 同型）。整
  // 替为等覆盖退场（条件轮询、上限 15s；列表页无
  // #editor-root、该条为空安全）。toast 几何量测在删除
  // 流之后、与本门无涉。
  await page.waitForFunction(
    () => {
      const r = document.querySelector('#editor-root');
      return !document.getElementById('mn-splash') && (!r || r.getAnimations().length === 0);
    },
    null,
    { timeout: 15000, polling: 100 }
  ).catch(() => {});
  // env 注入对账（注入未生效则本档量测无意义，先红）
  const envB = await page.evaluate(() => {
    const d = document.createElement('div');
    d.style.cssText = 'position:fixed;top:0;left:0;visibility:hidden;padding-bottom:env(safe-area-inset-bottom)';
    document.body.appendChild(d);
    const v = parseFloat(getComputedStyle(d).paddingBottom);
    d.remove();
    return v;
  });
  ok(`inset=${inset} env 注入对账`, envB === inset, `env=${envB}`);

  // ① 真实删除流 → 撤销 toast
  const row = page.locator('.swipe-wrapper', { hasText: '装修踩坑清单' }).first();
  const card = row.locator('.list-item,.img-card').first();
  const box = await card.boundingBox();
  const cy = box.y + box.height / 2, sx = box.x + box.width - 40;
  await touch('touchStart', sx, cy);
  for (let dx = -20; dx >= -150; dx -= 15) { await touch('touchMove', sx + dx, cy); await page.waitForTimeout(30); }
  await touch('touchEnd', sx - 150, cy);
  await page.waitForTimeout(400);
  await row.locator('.act-del').click();
  let appeared = false;
  for (let i = 0; i < 60; i++) {
    if (await page.locator('.backup-toast.has-action').count()) { appeared = true; break; }
    await page.waitForTimeout(8);
  }
  ok(`inset=${inset} 撤销 toast 出现`, appeared);
  if (appeared) {
    const gaps = await frameGaps(page, '.backup-toast.has-action');
    checkFrames(`inset=${inset} toast`, inset, gaps);
    if (inset === 34) {
      await page.evaluate(() => {
        const el = document.querySelector('.backup-toast.has-action');
        for (const a of el.getAnimations()) a.finish();
      });
    }
    await page.waitForTimeout(500);
    const settled = await page.evaluate(() => {
      const el = document.querySelector('.backup-toast.has-action');
      const r = el.getBoundingClientRect();
      const cs = getComputedStyle(el);
      return { gap: Math.round((innerHeight - r.bottom) * 10) / 10, bottom: cs.bottom, text: el.innerText };
    });
    ok(`inset=${inset} toast 落定间隙 == inset+16`, Math.abs(settled.gap - (inset + 16)) <= 0.6, `gap=${settled.gap}`);
    ok(`inset=${inset} toast computed bottom`, settled.bottom === `${inset + 16}px`, settled.bottom);
    ok(`inset=${inset} toast 文案+撤销钮`, settled.text.includes('备忘已删除') && settled.text.includes('撤销'), settled.text.replace(/\n/g, ' '));
    if (inset === 34) await bandPixels(page, `inset=34 toast 落定`, 34);
  }

  // 外壳两条：按外壳脚本同法合成挂载（先清可能已在场的）
  await page.evaluate(() => {
    for (const id of ['mn-swupd', 'mn-rescue-bar']) {
      const old = document.getElementById(id);
      if (old) old.remove();
    }
    const mk = (id, cls, text) => {
      const bar = document.createElement('div');
      bar.id = id;
      const s = document.createElement('span');
      s.className = cls;
      s.textContent = text;
      bar.appendChild(s);
      document.body.appendChild(bar);
    };
    mk('mn-swupd', 'mn-swupd-text', '新版本可用');
    mk('mn-rescue-bar', 'mn-rescue-bar-text', '应用似乎没有响应');
  });
  await page.waitForTimeout(30);
  for (const id of ['mn-swupd', 'mn-rescue-bar']) {
    const gaps = await frameGaps(page, '#' + id);
    checkFrames(`inset=${inset} #${id}`, inset, gaps);
    const settled = await page.evaluate((sel) => {
      const el = document.querySelector(sel);
      for (const a of el.getAnimations()) a.finish();
      const r = el.getBoundingClientRect();
      return { gap: Math.round((innerHeight - r.bottom) * 10) / 10 };
    }, '#' + id);
    ok(`inset=${inset} #${id} 落定间隙 == inset+16`, Math.abs(settled.gap - (inset + 16)) <= 0.6, `gap=${settled.gap}`);
  }
  await ctx.close();
}

await runRegime(34);
await runRegime(0);
await browser.close();
L(fails === 0 ? 'ALL PASS' : `${fails} FAILURES`);
process.exit(fails === 0 ? 0 : 1);
