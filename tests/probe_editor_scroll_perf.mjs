// 探针：Web 编辑页长文混排滚动性能归因（体检线4，2026-12-11）。
// 背景：editor_full_audit_20261211 登记「200 段混排滚动 p95
// 83–133ms，逐面 backdrop-filter 主成本（headless 口径）」，
// 分面3 的 probe_scroll_perf 是首页列表探针且自坏（crc32 未
// 导入），编辑页无现成量测。本探针造 200/100 段混排 + 200 段
// 纯文本对照篇，定距定速滚动取 rAF 帧分布，并以注入 CSS 分面
// 开关对照归因（滤镜全关/仅面关/仅 chrome 关/阴影关/模糊半径
// 档/saturate 单项/contain/content-visibility/will-change）。
// 注入变体仅供归因量测、非产品形态；产品断言只锁：面在场、
// 滚动帧流成立、量测可复现（同变体两遍 p95 同量级）。
// 口径：headless Chromium 软件栅格，绝对值不冒充真机 Safari；
// 归因只认同机同篇相对差。
// 用法：node probe_editor_scroll_perf.mjs [dist|base] [variants]
//   variants 缺省 baseline；PERF_VARIANTS=all 跑全对照矩阵。
import { chromium } from 'playwright-core';
import { makeChecker, zipStore, serveArg, mobilePage } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';

const chk = makeChecker();
const ok = chk.ok;
const L = chk.L;
const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });

// 10 类循环混排：普通段/标题/引用(面)/代码(面)/callout(面)/
// 表格(面)/待办/列表/行内混排(chip 面)/公式(面)。
function mixedDoc(n, pfx) {
  const doc = [];
  for (let i = 0; i < n; i++) {
    const id = `${pfx}-${i}`;
    switch (i % 10) {
      case 0: doc.push(para(id, `普通段 ${i}：山川湖海与城市灯火交替出现，记录每一次出发和抵达时的心情变化，把沿途的风、雨和晚霞都收进这一页里，慢慢写。`)); break;
      case 1: doc.push({ id, type: 'heading', attrs: { level: 2 }, children: [{ text: `小节标题 ${i}` }] }); break;
      case 2: doc.push({ id, type: 'quote', children: [{ text: `引用 ${i}：被引用的文字内容，看看面底与引号标的呈现是否稳定。` }] }); break;
      case 3: doc.push(para(id, '```rust\nfn main() {\n    println!("hello ' + i + '");\n}\n```')); break;
      case 4: doc.push(para(id, `> [!NOTE]\n> 标注块 ${i} 正文，含图标 chip 与面底。`)); break;
      case 5: doc.push(para(id, `| 列甲 ${i} | 列乙 |\n| --- | --- |\n| 值一 | 值二 |\n| 值三 | 值四 |`)); break;
      case 6: doc.push({ id, type: 'todo', attrs: { checked: i % 20 === 6 }, children: [{ text: `待办事项 ${i}` }] }); break;
      case 7: doc.push(para(id, `- 无序项 ${i} 甲\n- 无序项 ${i} 乙`)); break;
      case 8: doc.push(para(id, `行内 ${i}：**粗** *斜* \`短代码\` ==高亮== #标签 普通文字收尾。`)); break;
      default: doc.push(para(id, `$$\nE_${i} = mc^2 + \\alpha\\beta\n$$`)); break;
    }
  }
  return doc;
}
const plainDoc = (n, pfx) => Array.from({ length: n }, (_, i) =>
  para(`${pfx}-${i}`, `纯文本段 ${i}：山川湖海与城市灯火交替出现，记录每一次出发和抵达时的心情变化，把沿途的风、雨和晚霞都收进这一页里。`));

const FIXTURE = [
  { id: 'perf-mix200', title: 'perf-mix200', pinned: false, createdAt: TS, updatedAt: TS, doc: mixedDoc(200, 'mx') },
  { id: 'perf-mix100', title: 'perf-mix100', pinned: false, createdAt: TS, updatedAt: TS, doc: mixedDoc(100, 'mh') },
  { id: 'perf-plain200', title: 'perf-plain200', pinned: false, createdAt: TS, updatedAt: TS, doc: plainDoc(200, 'pl') },
];
const zip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

const { base, server } = await serveArg();
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const { page, errors } = await mobilePage(browser, { init: ['hint'], pageerror: 'collect' });

await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
await page.setInputFiles('#file-import', { name: 'perf.zip', mimeType: 'application/zip', buffer: zip });
await page.waitForSelector('.backup-modal', { timeout: 15000 });
await page.$eval('.backup-modal .backup-btn.secondary', (e) => e.click());
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
ok('夹具导入成功', true);

async function openMemo(id) {
  await page.goto(base + '?open=' + id, { waitUntil: 'load' });
  await page.waitForSelector('.editor-body [data-bid], .editor-body .md-hit', { timeout: 30000 });
  await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
  await page.waitForTimeout(1000);
}

// 面普查：computed backdrop-filter 非 none 的元素按类计数，
// 区分 editor-body 内（逐面）与外（chrome/浮层）；阴影同账。
const census = () => page.evaluate(() => {
  const body = document.querySelector('.editor-body');
  const tally = (root, pred) => {
    const m = {};
    let total = 0;
    for (const e of root.querySelectorAll('*')) {
      const cs = getComputedStyle(e);
      if (!pred(cs)) continue;
      total++;
      const k = (e.className && e.className.baseVal !== undefined ? '' : String(e.className)).split(' ')[0] || e.tagName;
      m[k] = (m[k] || 0) + 1;
    }
    return { total, byClass: m };
  };
  const hasFilter = (cs) => cs.backdropFilter && cs.backdropFilter !== 'none';
  const hasShadow = (cs) => cs.boxShadow && cs.boxShadow !== 'none';
  let scroller = null;
  for (let e = body; e && e !== document.documentElement; e = e.parentElement) {
    if (e.scrollHeight > e.clientHeight * 1.2 && e.clientHeight > 200) { scroller = e; break; }
  }
  scroller = scroller || document.scrollingElement;
  return {
    blocks: body ? body.querySelectorAll(':scope > *, :scope .editor-column > *, :scope .run-host > *').length : 0,
    domNodes: document.querySelectorAll('*').length,
    facesInBody: body ? tally(body, hasFilter) : null,
    facesAll: tally(document.body, hasFilter),
    shadowsInBody: body ? tally(body, hasShadow) : null,
    scroller: scroller === document.scrollingElement ? 'document' : (scroller.className || scroller.tagName),
    scrollHeight: scroller.scrollHeight, clientHeight: scroller.clientHeight,
    rootBg: getComputedStyle(document.body).backgroundColor,
  };
});

// 定距定速滚动一遍（下+上），rAF 帧间隔分布。
const driveOnce = () => page.evaluate(async () => {
  const body = document.querySelector('.editor-body');
  let best = null;
  for (let e = body; e && e !== document.documentElement; e = e.parentElement) {
    if (e.scrollHeight > e.clientHeight * 1.2 && e.clientHeight > 200) { best = e; break; }
  }
  best = best || document.scrollingElement;
  best.scrollTop = 0;
  await new Promise((r) => setTimeout(r, 250));
  const deltas = [];
  let last = performance.now();
  let running = true;
  const loop = (t) => { deltas.push(t - last); last = t; if (running) requestAnimationFrame(loop); };
  requestAnimationFrame(loop);
  const vel = 1500; // px/s
  const dist = Math.min(6000, Math.max(0, best.scrollHeight - best.clientHeight));
  const go = (dir) => new Promise((res) => {
    let moved = 0; let prev = performance.now();
    const tick = () => {
      const now = performance.now();
      const adv = vel * (now - prev) / 1000; prev = now;
      best.scrollTop += dir * adv; moved += adv;
      if (moved < dist) requestAnimationFrame(tick); else res();
    };
    requestAnimationFrame(tick);
  });
  await go(1);
  await go(-1);
  running = false;
  const d = deltas.slice(5).sort((a, b) => a - b);
  const q = (p) => d.length ? d[Math.min(d.length - 1, Math.floor(d.length * p))] : 0;
  return {
    frames: d.length, p50: +q(0.5).toFixed(1), p95: +q(0.95).toFixed(1),
    max: d.length ? +d[d.length - 1].toFixed(1) : 0,
    gt33: d.filter((x) => x > 33).length, gt50: d.filter((x) => x > 50).length,
    dist: Math.round(dist),
  };
});

const VARIANTS = {
  baseline: '',
  'no-filter-all': '*{backdrop-filter:none!important;-webkit-backdrop-filter:none!important}',
  'no-filter-faces': '.editor-body *{backdrop-filter:none!important;-webkit-backdrop-filter:none!important}',
  'no-filter-chrome': 'body *:not(.editor-body):not(.editor-body *){backdrop-filter:none!important;-webkit-backdrop-filter:none!important}',
  'no-shadow': '*{box-shadow:none!important}',
  'blur12': ':root{--glass-content-filter:blur(12px) saturate(1.7);--glass-control-filter:blur(6px) saturate(1.5)}',
  'blur6': ':root{--glass-content-filter:blur(6px) saturate(1.7);--glass-control-filter:blur(3px) saturate(1.5)}',
  'blur-only': ':root{--glass-content-filter:blur(24px);--glass-control-filter:blur(12px)}',
  'saturate-only': ':root{--glass-content-filter:saturate(1.7);--glass-control-filter:saturate(1.5)}',
  'contain-blocks': '.editor-body>*{contain:layout paint}',
  'content-visibility': '.editor-body>*{content-visibility:auto;contain-intrinsic-size:auto 64px}',
  'will-change-faces': '.editor-body .blk-quote,.editor-body pre,.editor-body .md-table-wrap,.editor-body .callout{will-change:transform}',
  'faces-hidden': '.editor-body .blk-quote,.editor-body pre,.editor-body .callout-icon,.editor-body .math-block{visibility:hidden}',
  'body-hidden': '.editor-body{visibility:hidden}',
  'translatez-faces': '.editor-body .blk-quote,.editor-body pre,.editor-body .md-table-wrap,.editor-body .callout{transform:translateZ(0)}',
};

async function measure(memoId, variantNames) {
  await openMemo(memoId);
  const c = await census();
  L(`CENSUS ${memoId}`, JSON.stringify(c));
  const out = {};
  for (const name of variantNames) {
    await page.evaluate((css) => {
      document.getElementById('perf-variant')?.remove();
      if (css) {
        const s = document.createElement('style');
        s.id = 'perf-variant'; s.textContent = css;
        document.head.appendChild(s);
      }
    }, VARIANTS[name]);
    await page.waitForTimeout(400);
    const runs = [];
    for (let r = 0; r < 2; r++) runs.push(await driveOnce());
    const p95s = runs.map((x) => x.p95).sort((a, b) => a - b);
    out[name] = { runs, p95med: p95s[Math.floor(p95s.length / 2)] };
    L(`PERF ${memoId} ${name}`, JSON.stringify(out[name]));
  }
  await page.evaluate(() => document.getElementById('perf-variant')?.remove());
  return { census: c, out };
}

const all = process.env.PERF_VARIANTS === 'all';
const mixVariants = process.env.PERF_ONLY ? process.env.PERF_ONLY.split(',') : all ? [...Object.keys(VARIANTS), 'baseline'] : ['baseline'];
const mix200 = await measure('perf-mix200', mixVariants);
ok('200段混排面在场（旧版80面/实色化后仅callout图标20）', mix200.census.facesInBody.total >= 20, `faces=${mix200.census.facesInBody.total}`);
ok('200段混排滚动帧流成立', mix200.out.baseline.runs.every((r) => r.frames > 30),
  JSON.stringify(mix200.out.baseline.runs));
const [r1, r2] = mix200.out.baseline.runs;
ok('基线两遍 p95 同量级（量测可复现）',
  Math.max(r1.p95, r2.p95) <= Math.max(50, Math.min(r1.p95, r2.p95) * 2),
  `p95=${r1.p95}/${r2.p95}`);

if (all) {
  const mix100 = await measure('perf-mix100', ['baseline', 'no-filter-faces']);
  const plain200 = await measure('perf-plain200', ['baseline', 'no-filter-all']);
  L('PERF summary', JSON.stringify({
    mix200: Object.fromEntries(Object.entries(mix200.out).map(([k, v]) => [k, v.p95med])),
    mix100: Object.fromEntries(Object.entries(mix100.out).map(([k, v]) => [k, v.p95med])),
    plain200: Object.fromEntries(Object.entries(plain200.out).map(([k, v]) => [k, v.p95med])),
  }));
}
// ── 产品断言（fix_editor_scroll_perf 落地口径）──
// 仅当 PERF_PRODUCT=1（新 dist）时跑；旧 dist 归因模式跳过。
if (process.env.PERF_PRODUCT === '1') {
  await openMemo('perf-mix200');
  const prod = await page.evaluate(() => {
    const q = (sel) => document.querySelector(sel);
    const info = (e) => e ? {
      filter: getComputedStyle(e).backdropFilter,
      bg: getComputedStyle(e).backgroundColor,
    } : null;
    return {
      quote: info(q('.editor-body .blk-quote')),
      pre: info(q('.editor-body pre')),
      math: info(q('.editor-body .math-block')),
      icon: info(q('.editor-body .callout-icon')),
      capsule: info(q('.editor-title-capsule')),
      dockScrolled0: !!q('.editor-title-dock.scrolled'),
    };
  });
  L('PRODUCT census', JSON.stringify(prod));
  for (const k of ['quote', 'pre', 'math']) {
    ok(`内容面 ${k} 无逐面滤镜`, prod[k] && prod[k].filter === 'none', JSON.stringify(prod[k]));
    ok(`内容面 ${k} 面色不透明`, prod[k] && !/rgba\([^)]*,\s*0\./.test(prod[k].bg), prod[k]?.bg);
  }
  ok('chrome 胶囊保留真玻璃滤镜', prod.capsule && prod.capsule.filter !== 'none', JSON.stringify(prod.capsule));
  // scrolled 翻转行为等价：滚过 30 挂 .scrolled、回顶摘除
  await page.evaluate(() => window.scrollTo(0, 400));
  await page.waitForFunction(() => !!document.querySelector('.editor-title-dock.scrolled'), null, { timeout: 5000 }).catch(() => {});
  const scrolledOn = await page.evaluate(() => !!document.querySelector('.editor-title-dock.scrolled'));
  await page.evaluate(() => window.scrollTo(0, 0));
  await page.waitForFunction(() => !document.querySelector('.editor-title-dock.scrolled'), null, { timeout: 5000 }).catch(() => {});
  const scrolledOff = await page.evaluate(() => !document.querySelector('.editor-title-dock.scrolled'));
  ok('scrolled 翻转（>30 挂、回顶摘）', scrolledOn && scrolledOff, `on=${scrolledOn} off=${scrolledOff}`);

  // 像素等价：旧玻璃面 vs 新实色令牌面，同背板并排采样。
  async function pixelPair(rootColor, scheme) {
    await page.emulateMedia({ colorScheme: scheme });
    await page.evaluate((root) => {
      document.documentElement.style.setProperty('--mn-root-bg', root);
      document.body.style.backgroundColor = root;
      document.getElementById('perf-px')?.remove();
      const wrap = document.createElement('div');
      wrap.id = 'perf-px';
      wrap.style.cssText = 'position:fixed;left:0;top:0;z-index:99999;display:flex;background:' + root;
      const old = document.createElement('div');
      const dark = matchMedia('(prefers-color-scheme: dark)').matches;
      old.style.cssText = 'width:60px;height:60px;background:' +
        (dark ? 'rgba(32,32,36,0.84)' : 'rgba(255,255,255,0.84)') +
        ';backdrop-filter:blur(24px) saturate(' + (dark ? '1.35' : '1.7') + ')';
      const neu = document.createElement('div');
      neu.style.cssText = 'width:60px;height:60px;background:var(--glass-content-bg)';
      wrap.append(old, neu);
      document.body.appendChild(wrap);
    }, rootColor);
    await page.waitForTimeout(350);
    const shot = await page.screenshot({ clip: { x: 0, y: 0, width: 120, height: 60 } });
    const px = await page.evaluate(async (b64) => {
      const img = new Image();
      await new Promise((res, rej) => { img.onload = res; img.onerror = rej; img.src = 'data:image/png;base64,' + b64; });
      const c = document.createElement('canvas'); c.width = img.width; c.height = img.height;
      const g = c.getContext('2d'); g.drawImage(img, 0, 0);
      const at = (x, y) => [...g.getImageData(x, y, 1, 1).data.slice(0, 3)];
      return { old: at(30, 30), neu: at(90, 30), scale: img.width / 120 };
    }, shot.toString('base64'));
    await page.evaluate(() => {
      document.getElementById('perf-px')?.remove();
      document.documentElement.style.removeProperty('--mn-root-bg');
      document.body.style.backgroundColor = '';
    });
    return px;
  }
  for (const [root, scheme, label] of [
    ['rgb(218, 227, 240)', 'light', '浅色默认根'],
    ['rgb(200, 80, 40)', 'light', '浅色饱和根（clamp 路径）'],
    ['rgb(0, 0, 0)', 'dark', '深色默认根'],
    ['rgb(40, 60, 120)', 'dark', '深色彩根'],
  ]) {
    const px = await pixelPair(root, scheme);
    const d = px.old.map((v, i) => Math.abs(v - px.neu[i]));
    ok(`像素等价 ${label}`, Math.max(...d) <= 1, `old=${px.old} new=${px.neu} Δ=${d}`);
  }
  await page.emulateMedia({ colorScheme: 'light' });
}

ok('无 pageerror', errors.length === 0, errors.join(' | ').slice(0, 200));
await browser.close();
if (server) server.close();
process.exit(chk.fails ? 1 : 0);
