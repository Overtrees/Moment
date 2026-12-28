// Rust Web 根治尾巴冒烟：本批次四项修复的覆盖——
// ① 音乐卡状态机（loading 骨架 / error / ready，不再是附件文件行）
// ② 编辑器背景系统（html/body 背景延伸 + body::before 顶部渐隐渐变认页面色即时应用，无 JS 按滚动改写）
// ③ 列表预览剥 Markdown 源码（原版 stripMarkdownForPreview 口径）
import { chromium } from 'playwright-core';
import { makeChecker } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
import { execSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
const checker = makeChecker('eq');
const { ok, L  } = checker;

// 夹具路径相对本文件解析（仓内 fixtures，各宿主通用）
const fixture = (name) => fileURLToPath(new URL('./fixtures/' + name, import.meta.url));

const url = process.argv[2] || 'http://localhost:8096/';

// 造一份「md 源段落位于文首」的备份 zip（测预览剥净形态）
execSync(`python3 - <<'PYEOF'
import json, zipfile, datetime
now = datetime.datetime.now().astimezone()
ts = now.isoformat()
def para(bid, text):
    return {"id": bid, "type": "paragraph", "children": [{"text": text}]}
memo = {"id": "pvstrip1", "title": "预览剥源测试", "pinned": False, "createdAt": ts, "updatedAt": ts,
        "doc": [para("pv1", "> [!NOTE]\\n> 标注正文甲。"),
                para("pv2", "\`\`\`\\nlet x = 1;\\n\`\`\`"),
                para("pv3", "- 无序甲\\n- 无序乙"),
                para("pv4", "1. 有序甲\\n2. 有序乙")]}
data = {"version": 2, "exportedAt": ts, "memos": [memo], "avatars": {}}
man = {"version": 1, "attachments": {}}
z = zipfile.ZipFile('/tmp/preview_strip.zip', 'w')
z.writestr('memos.json', json.dumps(data, ensure_ascii=False))
z.writestr('manifest.json', json.dumps(man))
z.close()
print('preview_strip.zip ready')
PYEOF`);

const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true, acceptDownloads: true });
const page = await ctx.newPage();
const errors = [];
page.on('pageerror', (e) => errors.push(String(e)));

async function openMemoByTitle(title) {
  await page.evaluate((t) => {
    const el = [...document.querySelectorAll('.img-card-title-text, .list-item .item-title-text')]
      .find((e) => e.textContent.includes(t));
    if (el) el.click();
  }, title);
  await page.waitForSelector('.detail', { timeout: 10000 });
}

async function importZip(zipPath, toastText) {
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 8000 });
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
  await page.setInputFiles('#file-import', zipPath);
  await page.waitForSelector('.backup-modal', { timeout: 8000 });
  await page.click('.backup-modal .backup-btn.danger:has-text("替换导入")');
  await page.waitForFunction(
    (t) => document.querySelector('.backup-toast')?.innerText.includes(t),
    toastText,
    { timeout: 15000 }
  );
  await page.click('.editor-fab.left');
  await page.waitForSelector('.set-g-general', { timeout: 8000 }); // .set-g-general 为设置主页独有（.seg-row 已入界面视觉二级页）：等它出现才证明备份页已关闭到位（出场 280ms；.page-content 在备份页自身已成立，不能作到位判据）
  await page.click('.editor-fab.left');
  await page.waitForSelector('.glass-search-trigger', { state: 'attached', timeout: 10000 }); // 列表独有标记：.list-item 在设置页（字号预览行）也存在，不能作回列表的到位判据；触发钮在列表滚动态表头下为 visibility:hidden，故只判在场（attached）
}

await page.goto(url, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });

// —— ① 音乐卡状态机（种子「最近在听的歌」：4 张 loading 音乐卡） ——
await openMemoByTitle('最近在听的歌');
await page.waitForTimeout(600);
// 轮询捕捉骨架（hydrate 拉取可能很快把它转成 ready/error）
let sawSkel = 0;
let sawLines = 0;
let sawCover = false;
for (let i = 0; i < 25; i++) {
  const s = await page.evaluate(() => ({
    skel: document.querySelectorAll('.detail .link-card-skeleton').length,
    lines: document.querySelectorAll('.detail .link-card-skeleton-line').length,
    cover: !!document.querySelector('.detail .link-card-skeleton-cover'),
  }));
  if (s.skel > 0) {
    sawSkel = s.skel;
    sawLines = s.lines;
    sawCover = s.cover;
    break;
  }
  await page.waitForTimeout(400);
}
await page.waitForTimeout(1500); // 等 hydrate 落定（成功→ready / 失败→error）
const musicFinal = await page.evaluate(() => ({
  skel: document.querySelectorAll('.detail .link-card-skeleton').length,
  err: document.querySelectorAll('.detail .music-card-error').length,
  ready: document.querySelectorAll('.detail .music-card-link').length,
  attFile: document.querySelectorAll('.detail .attachment-file').length,
}));
console.log('MUSIC STATE:', JSON.stringify({ sawSkel, sawLines, sawCover, ...musicFinal }));
ok('music cards no longer render as attachment-file rows', musicFinal.attFile === 0, musicFinal.attFile);
ok(
  'music loading skeleton (cover + >=3 lines) or resolved ready/error',
  (sawSkel > 0 && sawLines >= 3 && sawCover) || musicFinal.skel > 0 || musicFinal.err > 0 || musicFinal.ready > 0
);

// —— ② 背景系统（同一编辑器会话内测） ——
await page.evaluate(() => window.scrollTo(0, 0));
await page.waitForTimeout(600);
const bgTop = await page.evaluate(() => {
  // 锁行为不锁色值：html/body 延伸底 == 编辑器底令牌
  // --color-editor-bg 现值（浅色 2026-11-28 改判 #DAE3F0，
  // 旧断言硬编码 #FAFAFA 已漂移）。
  const probe = document.createElement('div');
  probe.style.background = 'var(--color-editor-bg)';
  document.body.appendChild(probe);
  const token = getComputedStyle(probe).backgroundColor;
  probe.remove();
  return {
    body: getComputedStyle(document.body).backgroundColor,
    html: getComputedStyle(document.documentElement).backgroundColor,
    before: getComputedStyle(document.body, '::before').backgroundImage,
    beforeZ: Number(getComputedStyle(document.body, '::before').zIndex),
    capsuleZ: Number(getComputedStyle(document.documentElement).getPropertyValue('--z-capsule')),
    splashZ: Number(getComputedStyle(document.documentElement).getPropertyValue('--z-splash')),
    token,
  };
});
console.log('BG AT TOP:', JSON.stringify(bgTop));
ok('editor extends bg to html/body (== --color-editor-bg)', bgTop.body === bgTop.token && bgTop.html === bgTop.token);
// 渐隐停靠色 == 页面色（编辑器底令牌现值）只改 alpha：
// 相对色 computed 序列化认 rgba(r,g,b,a) 与 color(srgb …/a)
// 两形，通道归一后与令牌逐值对账，不锁色值字面。
const fadeStops = [...bgTop.before.matchAll(/rgba?\(([\d.,\s/]+)\)|color\(srgb ([\d.\s/]+)\)/g)]
  .map((m) => (m[1] || m[2]).split(/[\s,/]+/).filter(Boolean).map(Number))
  .map(([r, g, b, a]) => [r > 1 ? r : Math.round(r * 255), g > 1 ? g : Math.round(g * 255), b > 1 ? b : Math.round(b * 255), a]);
const tokenRgb = bgTop.token.match(/\d+/g).slice(0, 3).map(Number);
ok('body::before fade gradient follows page color (alpha 0.82 -> 0.6 -> 0)', bgTop.before.includes('linear-gradient') && fadeStops.length === 3 && fadeStops.every(([r, g, b], i) => r === tokenRgb[0] && g === tokenRgb[1] && b === tokenRgb[2] && [0.82, 0.6, 0][i] === fadeStops[i][3]), JSON.stringify(fadeStops));
ok('body::before status fade below splash (no white gradient over PWA splash)', bgTop.beforeZ > bgTop.capsuleZ && bgTop.beforeZ < bgTop.splashZ, `${bgTop.capsuleZ}<${bgTop.beforeZ}<${bgTop.splashZ}`);
await page.evaluate(() => window.scrollTo(0, 150));
await page.waitForTimeout(800);
const bgScrolled = await page.evaluate(() => getComputedStyle(document.body, '::before').backgroundImage);
console.log('BG SCROLLED ::before:', bgScrolled.slice(0, 90));
ok(
  'body::before unchanged after scroll (static gradient, no JS rewrite)',
  bgScrolled === bgTop.before && bgScrolled.includes('linear-gradient'),
  bgScrolled.slice(0, 60)
);
await page.evaluate(() => window.scrollTo(0, 0));
await page.waitForTimeout(400);
await page.click('.editor-fab.left');
await page.waitForSelector('.list-item', { timeout: 10000 });

// —— ③ 预览剥 md（自定义文首 md 备份：完全剥净形态） ——
await importZip('/tmp/preview_strip.zip', '已导入');
const customPreview = await page.evaluate(() => {
  const t = [...document.querySelectorAll('.item-title-text')].find((e) => e.textContent.includes('预览剥源测试'));
  const card = t && t.closest('.list-item');
  const meta = card && card.querySelector('.item-meta');
  return meta ? meta.textContent : '';
});
console.log('CUSTOM PREVIEW:', customPreview);
ok('preview keeps callout body text', customPreview.includes('标注正文甲'));
ok('preview has no > [!NOTE] remnant', !customPreview.includes('> [!NOTE]'));
ok('preview fence becomes 代码块 placeholder', customPreview.includes('代码块') && !customPreview.includes('```') && !customPreview.includes('let x'));
// 注意：段首项的「- 」「1. 」在原版里同样保留——summarizeMemoDoc 先以
// 空格 join 各段再整体 strip，行首锚点对 join 后的段首项不生效（已用
// 同一 zip 在原版实测比对，输出逐字一致）；能判别的是后续行前缀被剥。
ok('preview strips bullet/number prefixes (inner lines)', !customPreview.includes('- 无序乙') && !customPreview.includes('2. 有序') && customPreview.includes('无序乙') && customPreview.includes('有序乙'));

// —— ③′ 预览剥 md（allblocks 夹具卡：与原版 join+strip 口径一致） ——
await importZip(fixture('allblocks.zip'), '已导入');
const fixturePreview = await page.evaluate(() => {
  const t = [...document.querySelectorAll('.img-card-title-text, .item-title-text')].find((e) => e.textContent.includes('全块渲染测试'));
  const card = t && t.closest('.list-item, .img-card');
  const meta = card && card.querySelector('.item-meta, .glass-label');
  return meta ? meta.textContent : '';
});
console.log('FIXTURE PREVIEW:', fixturePreview);
ok('fixture preview starts with first paragraph text', fixturePreview.includes('普通段落：行内样式混合'));
ok('fixture preview shows callout body as plain text', fixturePreview.includes('注释类标注块正文'));
ok('fixture preview has no fence backticks or code text', !fixturePreview.includes('```') && !fixturePreview.includes('fn main()'));
ok('fixture preview strips inner-line quote markers', !fixturePreview.includes('> 注释') && !fixturePreview.includes('> 警告') && !fixturePreview.includes('> 提示'));

// —— ④ 标题编辑（全块渲染测试编辑器内） ——
await openMemoByTitle('全块渲染测试');
await page.waitForSelector('#editor-title-text', { timeout: 8000 });
const titleInit = await page.$eval('#editor-title-text', (e) => e.value);
ok('title shows memo title initially', titleInit === '全块渲染测试', titleInit);

const LONG_TITLE = '这是一个非常长的标题用来测试截断';
await page.click('#editor-title-text');
await page.waitForTimeout(300);
const focused = await page.evaluate(() => document.activeElement && document.activeElement.id === 'editor-title-text');
if (!focused) await page.$eval('#editor-title-text', (e) => e.focus());
await page.keyboard.press('Control+a');
await page.keyboard.type(LONG_TITLE);
await page.waitForTimeout(400);
await page.click('.detail .ed-line >> nth=0'); // 失焦提交
await page.waitForTimeout(600);
const titleShown = await page.$eval('#editor-title-text', (e) => e.value);
const expectTrunc = LONG_TITLE.slice(0, 10) + '…';
console.log('TITLE AFTER BLUR:', titleShown, '| expect:', expectTrunc);
ok('long title truncates to 10 chars + … on blur', titleShown === expectTrunc, titleShown);

await page.click('#editor-title-text');
await page.waitForTimeout(300);
await page.keyboard.press('Control+a');
await page.keyboard.press('Backspace');
await page.waitForTimeout(200);
await page.click('.detail .ed-line >> nth=0'); // 失焦提交
await page.waitForTimeout(600);
const titleCleared = await page.$eval('#editor-title-text', (e) => e.value);
ok('cleared title falls back to 无标题 on blur', titleCleared === '无标题', titleCleared);

console.log('ERRORS:', errors.length ? errors.join(' | ') : 'none');
await browser.close();
