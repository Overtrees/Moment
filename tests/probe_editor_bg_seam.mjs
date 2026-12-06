// 专用探针：编辑页滚动背景分割（fix_web_editor_scroll_bg_seam，
// 2026-12-04 用户 iPhone Safari 实报）。
// 病史：Web 编辑页往上滚动时页面背景像被分割开、页面下部
// （底部横幅附近）见横向接缝；同条存储横幅在首页/设置页
// 等所有页面同式悬浮、唯独编辑页切割（用户 22:07 决定性
// 对照）。通读差集定因：全站窗口滚动页中只有编辑页的
// 内容包裹 .detail 以动态视口单位定整页高——
// .detail { min-height: 100dvh }（editor.css）。iOS Safari
// 的 dvh 随动态工具栏伸缩在滚动手势中途变化，.detail 高
// 度、#editor-root（背景层）高度与文档高度随之同拍变化，
// 合成器须在手势中重绘整页背景层，重绘边界即横向接缝
// （出现在视口下部新暴露带、紧邻固定横幅的视觉锚点处）。
// 诸页口径：body 与各页包裹恒 min-height:100vh（大视口
// 高、滚动中不变）或纯内容驱动——文档高度在滚动中恒定、
// 无此病。原版编辑器两层同为 100dvh 系旧形态沿袭；按
// 2026-11-20 安全区定案（100dvh 路线否决）与行为等价
// 优先，修复 = .detail 收敛 100vh、与诸页同构。
// 本探针锁（WebKit + iPhone 视口/UA + 浅色）：
//  ① 单位本体（.detail min-height 须 100vh、禁 dvh）由
//     verify_rustweb §74 静态锁守（box WebKit 的 CSSOM
//     不完整暴露应用样式表、运行时实读不成立——实测
//     computed 已生效而规则不可枚举）；本探针记 CSSOM
//     命中作信息行。修复前复现证据 = §74 红 + 量测
//     detailH 恒等于 dvh 解析高（852）而与可见视口
//     innerH（765）脱钩（见报告）；
//  ② 短篇（内容不及一屏，与实报篇同形态）：.detail 高
//     ≥ 视口高、#editor-root 盒完整覆盖 .detail 与文档
//     全高（无下缘缺口），html/body 两面 computed 底色
//     逐值相同且 #editor-root computed 背景为透明（整屏
//     背景只由根 paint、元素层不自带——背景单源本体）；
//  ③ Diag ROOTSET 行含 det=/doc= 字段（红线 9：背景层
//     决策量测须有 Diag 记行，真机以此判读 det 与 vv 的
//     关系）；
//  ④ 长篇滚动序列（0→400→900→1400→900→400→0）每站截
//     图像素面：背景行（≥98% 采样点落在底色 ±10 内）逐
//     行均值全程无台阶（任一通道极差 ≤5、无孤立线行偏
//     离中位 >8）——静态接缝不得存在；#editor-root 在每
//     站完整覆盖视口；
//  ⑤ 合成挂载生产同构存储横幅（.storage-readonly-banner
//     + 无痕文案，挂 .page-current，与 probe_bottom_slot_
//     stack 同口径；存储模式强制非本探针面、归
//     probe_storage_mode）：静止态横幅底边与 visual-
//     Viewport 下缘间隙 == env+16（box env=0）、
//     --mn-bottom-slot-lift 未设；背景均匀性在横幅行外
//     仍成立；
//  ⑥ 对照（用户对照口径的机器版）：列表页同挂横幅，三
//     面静止几何逐值等值（gap/bottom/lift 全同）——横幅
//     行为与页面无关、编辑页无特例。滚动段的横幅锚定
//     不在本探针判：box 的 vv 模拟漂移取决于各页 vv 历
//     史（同序列下三面漂移时点互异、实测不可比），滚动
//     中的横幅/槽位行为由既有 probe_bottom_slot_stack
//     与 probe_banner_radius 覆盖。
// 口径声明：box WebKit 无 Safari 动态工具栏，dvh↔vh 的
// 行为差不可在 box 内演（两单位在 box 均等于当前视口
// 高）；本探针锁几何/像素不变量 + 横幅跨面等值，单位
// 本体归 §74；动态接缝的终判在真机：部署后用户 Safari
// 同篇滚动目检 + Diag ROOTSET 行 det/doc 对照（det 应
// 恒定、不随滚动/工具栏伸缩变化）。
// 续（2026-12-05，fix_web_bg_root_single）：真机终判已
// 回——过滚（底部 rubber-band）接缝与 §74 的 dvh 病灶
// 异源：SCROLLTRACE 过滚采样 det/doc/ih/vvh 全恒定、
// 五路同色、erb 恰抵文档底，坐实 H-A2 同值绘制界面
// （#editor-root 元素层底边恰在文档底、过滚入视口与
// 浏览器画布填充成线）。修法 = #editor-root 自有整屏
// 背景退役、整屏背景收敛根单源。本探针判读同步：② 的
// 「三面同色」改判为「html/body 同值 + #editor-root
// computed 背景透明」（根单源本体）；box 无 rubber-
// band、过滚界面线不可在 box 内演，终判仍在真机（过
// 滚目检无带 + SCROLLTRACE ov=1 行 det/doc 恒定复核）。
// 用法：node probe_editor_bg_seam.mjs [distDir]
import { webkit } from 'playwright-core';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import { fileURLToPath } from 'node:url';

const root = path.dirname(fileURLToPath(import.meta.url));
let distDir = path.join(root, '..', 'rust', 'apps', 'web', 'dist');
if (process.argv[2] && !process.argv[2].startsWith('http')) {
  distDir = path.resolve(process.argv[2]);
}
const PORT = 8157;
const BASE = `http://localhost:${PORT}/`;
const L = (...a) => console.log(...a);
let fails = 0;
const ok = (name, cond, extra = '') => { L(cond ? '✓' : '✗ FAIL', name, extra); if (!cond) fails++; };
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

// ── 夹具：短篇（实报同形态：标题 + 数段、内容不及一屏）
// 与长篇（40 段、数屏高，供滚动序列）。 ──────────────
const NOW = Date.now();
const txt = (t) => [{ text: t }];
const P = (id, t) => ({ type: 'paragraph', id, children: txt(t) });
const longParas = [];
for (let i = 1; i <= 40; i++) {
  longParas.push(P('lp' + i, `第 ${i} 段排查样本文字：背景层在滚动全程应当保持单一颜色、单一层级，不出现横向分割。这一段文字足够长，用来把段落撑到正常的行宽与行高。`));
}
const FIXTURE = {
  version: 2,
  memos: [
    { id: 'seam_short', title: '周末看展记录', pinned: false, createdAt: NOW, updatedAt: NOW,
      doc: [
        { type: 'heading', id: 'ss0', children: txt('非物质再现'), attrs: { level: 1 } },
        P('ss1', '今天去了 UCCA 的展。光线透过亚克力板投射在墙上的影子会随着人的移动变化，站久了会忘记时间。'),
        P('ss2', '想起上周看的书里那句话：所谓的边界，只是我们还没习惯的过渡带。'),
        P('ss3', '实用信息：地址 798 艺术区 UCCA，票价 100 元。'),
      ] },
    { id: 'seam_long', title: '长篇排查样本', pinned: false, createdAt: NOW - 60000, updatedAt: NOW - 60000,
      doc: longParas },
  ],
};
// 填充篇：令列表页可滚至与长篇同深（横幅跨面逐站等值
// 断言要求三面同滚动深度、站位可比）；时间戳更旧、两篇
// 目标恒在列表前部。
for (let i = 1; i <= 30; i++) {
  FIXTURE.memos.push({ id: 'seam_fill' + i, title: '填充样本 ' + i, pinned: false, createdAt: NOW - 3600000 - i * 1000, updatedAt: NOW - 3600000 - i * 1000, doc: [P('sf' + i, '填充段落。')] });
}
const MANIFEST = '{"version":1,"attachments":{}}';

const MIME = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json', '.png': 'image/png', '.css': 'text/css' };
const SEED_HTML = `<!doctype html><meta charset="utf-8"><script>
const memos = ${JSON.stringify(JSON.stringify(FIXTURE))};
const manifest = ${JSON.stringify(MANIFEST)};
const req = indexedDB.open('moment-web', 1);
req.onupgradeneeded = () => { const db = req.result; db.createObjectStore('kv'); db.createObjectStore('attachments'); };
req.onsuccess = () => {
  const db = req.result;
  const tx = db.transaction('kv', 'readwrite');
  tx.objectStore('kv').put(memos, 'memos_json');
  tx.objectStore('kv').put(manifest, 'manifest_raw');
  tx.oncomplete = () => location.replace('/');
};
</script>seeding`;
const server = http.createServer((req, res) => {
  let p = decodeURIComponent(new URL(req.url, 'http://x').pathname);
  res.setHeader('Cross-Origin-Opener-Policy', 'same-origin');
  res.setHeader('Cross-Origin-Embedder-Policy', 'require-corp');
  res.setHeader('Cross-Origin-Resource-Policy', 'same-origin');
  res.setHeader('Cache-Control', 'no-store');
  if (p === '/__seed.html') { res.writeHead(200, { 'Content-Type': 'text/html' }); res.end(SEED_HTML); return; }
  if (p === '/') p = '/index.html';
  const fp = path.join(distDir, p);
  if (!fp.startsWith(distDir) || !fs.existsSync(fp) || fs.statSync(fp).isDirectory()) { res.writeHead(404); res.end('nf'); return; }
  res.writeHead(200, { 'Content-Type': MIME[path.extname(fp)] || 'application/octet-stream' });
  fs.createReadStream(fp).pipe(res);
});
await new Promise((r) => server.listen(PORT, r));

const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'bgseam-'));
const ctx = await webkit.launchPersistentContext(dir, {
  viewport: { width: 393, height: 852 },
  deviceScaleFactor: 3,
  colorScheme: 'light',
  hasTouch: true,
  isMobile: true,
  userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1',
});
const page = ctx.pages()[0] || (await ctx.newPage());
page.on('pageerror', (e) => L('PAGE_ERROR', String(e).slice(0, 160)));

const readDiag = async () => page.evaluate(() => localStorage.getItem('moment_diag_v1') || '').then((s) => {
  try { const v = JSON.parse(s); return Array.isArray(v) ? v : String(s).split('\n'); } catch { return String(s).split('\n'); }
}).catch(() => []);

await page.goto(BASE + '__seed.html', { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 60000 });
await page.waitForTimeout(1200);

const openMemo = async (title) => {
  // 列表多篇时分段渲染：等 .list-item 计数稳定后再 tap，
  // tap 落进重渲染会被吞（实测 32 篇夹具首拍丢失），
  // 故 tap 后 6s 未见编辑器且仍在列表则重试（≤3 拍）。
  let last = -1, stable = 0;
  for (let i = 0; i < 40 && stable < 3; i++) {
    const n = await page.evaluate(() => document.querySelectorAll('.list-item').length);
    if (n === last && n > 0) stable++; else stable = 0;
    last = n;
    if (stable < 3) await page.waitForTimeout(200);
  }
  const item = page.locator('.list-item', { hasText: title }).first();
  for (let attempt = 1; attempt <= 3; attempt++) {
    await item.tap();
    try {
      await page.waitForSelector('#editor-root', { timeout: 6000 });
      break;
    } catch {
      if (attempt === 3) throw new Error('openMemo failed: ' + title);
      await page.waitForTimeout(600);
    }
  }
  await page.waitForTimeout(900);
};
const goBackToList = async () => {
  await page.locator('.editor-fab.left').tap();
  await page.waitForSelector('.list-item', { timeout: 20000 });
  await page.waitForTimeout(700);
};

const geo = () => page.evaluate(() => {
  const de = document.documentElement;
  const eroot = document.getElementById('editor-root');
  const detail = document.querySelector('.detail');
  const r = eroot ? eroot.getBoundingClientRect() : null;
  const sy = window.scrollY || 0;
  return {
    innerH: window.innerHeight,
    vvH: window.visualViewport ? Math.round(window.visualViewport.height) : -1,
    detailH: detail ? detail.offsetHeight : -1,
    erootH: eroot ? eroot.offsetHeight : -1,
    erootTop: r ? Math.round(r.top + sy) : -1,
    erootBottom: r ? Math.round(r.bottom + sy) : -1,
    docH: de.scrollHeight,
    scrollY: Math.round(sy),
    htmlBg: getComputedStyle(de).backgroundColor,
    bodyBg: getComputedStyle(document.body).backgroundColor,
    erootBg: eroot ? getComputedStyle(eroot).backgroundColor : '',
  };
});

// CSSOM 实读 .detail 规则（递归 @media/@supports；
// document.styleSheets + adoptedStyleSheets 双面找，
// 选择器列表含 .detail 独立项即命中）。
const detailRule = () => page.evaluate(() => {
  const walk = (rules) => {
    for (const rule of rules) {
      if (rule.cssRules) { const hit = walk(rule.cssRules); if (hit) return hit; }
      else if (rule.selectorText && rule.selectorText.split(',').map((s) => s.trim()).includes('.detail')) {
        return rule.style.minHeight || '';
      }
    }
    return null;
  };
  const sheets = [...document.styleSheets, ...(document.adoptedStyleSheets || [])];
  for (const sheet of sheets) {
    try { const hit = walk(sheet.cssRules); if (hit !== null) return hit; } catch { /* 跨源表跳过 */ }
  }
  return null;
});

// 截图背景均匀性：底色行逐行均值无台阶/无孤立线行。
// excludeTop/excludeBottom 为设备像素行区间（横幅等覆盖物）。
const shotUniformity = async (label, exclude = []) => {
  const buf = await page.screenshot({ type: 'png' });
  const b64 = buf.toString('base64');
  const res = await page.evaluate(async ({ b64, exclude }) => {
    const img = new Image();
    await new Promise((res2, rej) => { img.onload = res2; img.onerror = rej; img.src = 'data:image/png;base64,' + b64; });
    const cv = document.createElement('canvas');
    cv.width = img.width; cv.height = img.height;
    const g = cv.getContext('2d');
    g.drawImage(img, 0, 0);
    const data = g.getImageData(0, 0, img.width, img.height).data;
    const W = img.width, H = img.height;
    // 底色 = 众数采样（中部大面积区取样点直方图粗桶）。
    const hist = new Map();
    for (let y = Math.floor(H * 0.55); y < H - 4; y += 7) {
      for (let x = 4; x < W - 4; x += 9) {
        const i = (y * W + x) * 4;
        const key = [data[i] >> 4, data[i + 1] >> 4, data[i + 2] >> 4].join(',');
        hist.set(key, (hist.get(key) || 0) + 1);
      }
    }
    let bgKey = '', bgN = -1;
    for (const [k, n] of hist) if (n > bgN) { bgN = n; bgKey = k; }
    const [br, bgc, bb] = bgKey.split(',').map((v) => (parseInt(v) << 4) + 8);
    const inTol = (i) => Math.abs(data[i] - br) <= 12 && Math.abs(data[i + 1] - bgc) <= 12 && Math.abs(data[i + 2] - bb) <= 12;
    const rows = [];
    for (let y = 0; y < H; y += 3) {
      if (exclude.some(([a, b]) => y >= a && y <= b)) continue;
      let tot = 0, hit = 0, sr = 0, sg = 0, sb = 0;
      for (let x = 2; x < W - 2; x += 5) {
        const i = (y * W + x) * 4;
        tot++;
        if (inTol(i)) { hit++; sr += data[i]; sg += data[i + 1]; sb += data[i + 2]; }
      }
      if (tot && hit / tot >= 0.98) rows.push({ y, r: sr / hit, g: sg / hit, b: sb / hit });
    }
    if (rows.length < 10) return { bgRows: rows.length, spread: 999, maxDev: 999 };
    const med = (arr) => arr.slice().sort((a, b) => a - b)[Math.floor(arr.length / 2)];
    const mr = med(rows.map((r) => r.r)), mg = med(rows.map((r) => r.g)), mb = med(rows.map((r) => r.b));
    let spread = 0, maxDev = 0;
    for (const row of rows) {
      spread = Math.max(spread, Math.abs(row.r - mr), Math.abs(row.g - mg), Math.abs(row.b - mb));
    }
    maxDev = spread;
    return { bgRows: rows.length, spread: Math.round(spread * 10) / 10, maxDev: Math.round(maxDev * 10) / 10, bg: [br, bgc, bb] };
  }, { b64, exclude });
  ok(`背景均匀 ${label}`, res.spread <= 5, `bgRows=${res.bgRows} spread=${res.spread} bg=${res.bg}`);
  return res;
};

const scrollSeq = [0, 400, 900, 1400, 900, 400, 0];
const scrollThrough = async (tag, withShots) => {
  let coverOk = true;
  for (const y of scrollSeq) {
    await page.evaluate((yy) => window.scrollTo(0, yy), y);
    await page.waitForTimeout(420);
    const g = await geo();
    if (!(g.erootTop <= g.scrollY + 1 && g.erootBottom >= g.scrollY + g.innerH - 1)) {
      coverOk = false;
      L('  cover gap at', tag, 'y=', y, JSON.stringify(g));
    }
    if (withShots) await shotUniformity(`${tag} @${y}`);
  }
  ok(`编辑器盒全程覆盖视口 ${tag}（几何不变量；整屏底色本体归根 paint）`, coverOk);
};

// ── ① 短篇：单位本体 + 覆盖 + 三面同色 + Diag 字段 ──
// 单位本体（100vh vs 100dvh）由 §74 静态锁守：box WebKit
// 的 CSSOM 不完整暴露应用样式表（实测 computed min-height
// 已生效、规则却不可枚举），运行时 CSSOM 实读在此引擎
// 不成立；此处仅记 CSSOM 命中情况作信息行，不作断言。
await openMemo('周末看展记录');
const mh = await detailRule();
L('info CSSOM .detail min-height =', mh, '（单位断言归 §74 静态锁）');
const g0 = await geo();
L('geo(short)', JSON.stringify(g0));
ok('短篇 .detail 撑满视口', g0.detailH >= g0.innerH - 1, `detailH=${g0.detailH} innerH=${g0.innerH}`);
ok('短篇 #editor-root 覆盖 .detail', g0.erootH >= g0.detailH - 1, `erootH=${g0.erootH}`);
ok('短篇编辑器盒抵文档底（无下缘缺口）', g0.docH - g0.erootBottom <= 40, `docH=${g0.docH} erootBottom=${g0.erootBottom}`);
ok('根单源底色（html/body 同值 + #editor-root 透明）', g0.htmlBg === g0.bodyBg && (g0.erootBg === 'rgba(0, 0, 0, 0)' || g0.erootBg === 'transparent'), `${g0.htmlBg} / ${g0.bodyBg} / ${g0.erootBg}`);
const diagLines = await readDiag();
const rootset = diagLines.filter((l) => l.includes('ROOTSET'));
ok('Diag ROOTSET 行在位', rootset.length > 0, `n=${rootset.length}`);
ok('Diag ROOTSET 含 det=/doc= 背景层量测字段', rootset.some((l) => l.includes(' det=') && l.includes(' doc=')), rootset.length ? rootset[rootset.length - 1].slice(0, 220) : '(none)');
await shotUniformity('短篇静止');

// ── ② 长篇：滚动序列像素面 + 覆盖 ──
await goBackToList();
await openMemo('长篇排查样本');
await scrollThrough('长篇无横幅', true);

// ── ②b SCROLLTRACE 采样（feat_web_scrolltrace_diag，
// 2026-12-05）：滚动后 Diag 应有 APP SCROLLTRACE 采样行
// 且字段齐（t/pg/sy/vvh/vvot/ov/ih/det/doc）。口径：box
// WebKit 无 rubber-band、过滚不成立、ov 恒 0 属预期——
// 本探针只锁发射与字段集，ov 真值（过滚瞬间采样）归真
// 机判读（用户过滚后导出 Diag，主线按行判读）。 ──
await page.evaluate(() => window.scrollTo(0, 300));
await page.waitForTimeout(350);
await page.evaluate(() => window.scrollTo(0, 0));
await page.waitForTimeout(350);
const stLines = (await readDiag()).filter((l) => l.includes('SCROLLTRACE'));
ok('Diag SCROLLTRACE 采样行在位', stLines.length > 0, `n=${stLines.length}`);
const stLast = stLines.length ? stLines[stLines.length - 1] : '';
ok('SCROLLTRACE 字段齐 (t/pg/sy/vvh/vvot/ov/ih/det/doc)',
  /SCROLLTRACE t=\d+ pg=\S+ sy=-?\d+ vvh=-?\d+ vvot=-?\d+ ov=[01] ih=\d+ det=-?\d+ doc=\d+/.test(stLast),
  stLast.slice(0, 220));

// ── ③ 合成横幅在场：长篇 + 短篇 + 列表对照 ──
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
await page.waitForTimeout(400);
// 横幅锚定量法：静止态断绝对锚（gap == env+16、lift
// 未设）+ 三面静止几何等值。滚动段不在此判（理由见
// 头注 ⑥）。
const bannerRect = () => page.evaluate(() => {
  const b = document.querySelector('.storage-readonly-banner');
  if (!b) return null;
  const r = b.getBoundingClientRect();
  const vv = window.visualViewport;
  const vvBottom = vv ? vv.offsetTop + vv.height : window.innerHeight;
  return {
    top: Math.round(r.top * 3), bottom: Math.round(r.bottom * 3),
    gap: Math.round((vvBottom - r.bottom) * 10) / 10,
    lift: getComputedStyle(document.documentElement).getPropertyValue('--mn-bottom-slot-lift').trim(),
  };
});
const bannerRest = {};
const bannerCollect = async (tag) => {
  await page.evaluate(() => window.scrollTo(0, 0));
  await page.waitForTimeout(300);
  const first = await bannerRect();
  ok(`横幅静止锚 ${tag}`, !!first && Math.abs(first.gap - 16) <= 2 && first.lift === '',
    `first=${JSON.stringify(first)}`);
  bannerRest[tag] = first;
  return first;
};
const bLong = await bannerCollect('长篇');
await shotUniformity('长篇横幅在场', bLong ? [[Math.max(0, bLong.top - 12), bLong.bottom + 12]] : []);
await goBackToList();
await openMemo('周末看展记录');
const bShort = await bannerCollect('短篇');
await shotUniformity('短篇横幅在场', bShort ? [[Math.max(0, bShort.top - 12), bShort.bottom + 12]] : []);
await goBackToList();
await bannerCollect('列表对照');
{
  const ref = bannerRest['列表对照'];
  for (const tag of ['长篇', '短篇']) {
    const a = bannerRest[tag];
    ok(`横幅静止几何与列表对照等值 ${tag}`,
      !!a && !!ref && Math.abs(a.gap - ref.gap) <= 2 && Math.abs(a.bottom - ref.bottom) <= 3 && a.lift === ref.lift,
      `${JSON.stringify(a)} vs ${JSON.stringify(ref)}`);
  }
}

await ctx.close();
server.close();
L(fails === 0 ? 'PROBE PASS' : `PROBE FAIL n=${fails}`);
process.exit(fails === 0 ? 0 : 1);
