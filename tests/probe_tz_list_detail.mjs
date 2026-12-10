// 探针（fix_timezone_list_detail）：同一笔记列表时间与详情
// meta 时间同源一致——同一 updatedAt 在任意本地时区下两处
// 显示逐字相等、且为本地墙钟（UTC 负对照：非 UTC 时区下
// 不得等于 UTC 墙钟）；会话中途跨时区（CDP override、不
// 重载）后列表与详情仍一致并跟随新时区。行为锁，不锁代码
// 形态。用法：node probe_tz_list_detail.mjs [base]
import { baseArg, makeChecker, launchBrowser, mobilePage, waitSplash, zipStore } from './lib/harness.mjs';
const base = baseArg();
const browser = await launchBrowser();
const { ok, done } = makeChecker();

// updatedAt = 当刻：任何时区下恒「今天」分支、ago 为时刻形。
const ts = new Date().toISOString();
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: ts, memos: [
    { id: 'tz-note', title: '时区一致篇', pinned: false, createdAt: ts, updatedAt: ts,
      doc: [para('tz-1', '时区一致性探针正文')] },
  ], avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

async function importFixture(page) {
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 20000 });
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 8000 });
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
  await page.setInputFiles('#file-import', { name: 'tz.zip', mimeType: 'application/zip', buffer: fixtureZip });
  await page.waitForSelector('.backup-modal', { timeout: 8000 });
  await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
  await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 20000 });
  await waitSplash(page, { anim: true }).catch(() => {});
}

// 列表 ago：文本卡 .item-meta 首段（ago + 双空格 + 摘要）。
const readListAgo = (page) => page.evaluate(() => {
  const rows = [...document.querySelectorAll('.list-item')];
  const row = rows.find((r) => r.innerText.includes('时区一致篇'));
  if (!row) return null;
  const meta = row.querySelector('.item-meta span, .m span');
  const text = (meta ? meta.innerText : row.innerText).trim();
  const m = text.match(/^(上午|下午)?\s*\d{1,2}:\d{2}|^昨天|^\d{1,2}\/\d{1,2}/);
  return m ? m[0].replace(/\s+/, ' ') : text.slice(0, 20);
});

async function readDetailAgo(page) {
  await page.evaluate(() => {
    const e = [...document.querySelectorAll('*')]
      .find((x) => x.children.length === 0 && x.textContent.trim() === '时区一致篇');
    if (e) e.click();
  });
  await page.waitForSelector('.editor-title-meta', { timeout: 15000 });
  await page.waitForTimeout(600);
  return page.evaluate(() => {
    const t = document.querySelector('.editor-title-meta')?.innerText.trim() || '';
    return t.split('·')[0].trim();
  });
}

// 期望本地墙钟（与 time_ago 今日分支同口径：24h HH:MM、
// 否则上午/下午 h:MM），在页面时区内现算。
const expectedLocal = (page) => page.evaluate((iso) => {
  const d = new Date(iso);
  const dayOf = (x) => Math.floor(Date.UTC(x.getFullYear(), x.getMonth(), x.getDate()) / 86400000);
  const diff = dayOf(new Date()) - dayOf(d);
  if (diff === 1) return '昨天';
  if (diff > 1) return `${d.getMonth() + 1}/${d.getDate()}`;
  const is24 = !new Intl.DateTimeFormat(undefined, { hour: 'numeric' })
    .formatToParts(new Date(2024, 0, 1, 13)).some((p) => p.type === 'dayPeriod');
  const h = d.getHours(); const min = String(d.getMinutes()).padStart(2, '0');
  if (is24) return `${String(h).padStart(2, '0')}:${min}`;
  const ap = h < 12 ? '上午' : '下午';
  const h12 = h % 12 === 0 ? 12 : h % 12;
  return `${ap} ${h12}:${min}`;
}, ts);
const utcWall = () => {
  const d = new Date(ts);
  return `${String(d.getUTCHours()).padStart(2, '0')}:${String(d.getUTCMinutes()).padStart(2, '0')}`;
};

for (const tz of ['Asia/Shanghai', 'UTC', 'America/New_York']) {
  const { ctx, page } = await mobilePage(browser, {
    ctx: { timezoneId: tz, locale: 'zh-CN' },
    init: ['hint'], pageerror: 'log200',
  });
  await importFixture(page);
  const listAgo = await readListAgo(page);
  const exp = await expectedLocal(page);
  const detailAgo = await readDetailAgo(page);
  ok(`TZ ${tz} 列表=详情`, listAgo === detailAgo, `list=${listAgo} detail=${detailAgo}`);
  ok(`TZ ${tz} 两处=本地墙钟`, listAgo === exp && detailAgo === exp, `exp=${exp}`);
  if (tz !== 'UTC') {
    // UTC 负对照：非 UTC 时区下显示不得是 UTC 墙钟
    // （差时区偏移的旧形态在此红）。
    ok(`TZ ${tz} 非 UTC 墙钟（负对照）`, listAgo !== utcWall() && detailAgo !== utcWall(),
      `utc=${utcWall()}`);
  }
  await ctx.close();
}

// 会话中途跨时区（不重载）：上海起、CDP 切纽约，列表与
// 详情须同跟新时区（缓存键含时区偏移的回归锁）。
{
  const { ctx, page } = await mobilePage(browser, {
    ctx: { locale: 'zh-CN' },
    init: ['hint'], pageerror: 'log200',
  });
  const cdp = await ctx.newCDPSession(page);
  await cdp.send('Emulation.setTimezoneOverride', { timezoneId: 'Asia/Shanghai' });
  await importFixture(page);
  const before = await readListAgo(page);
  await cdp.send('Emulation.setTimezoneOverride', { timezoneId: '' });
  await cdp.send('Emulation.setTimezoneOverride', { timezoneId: 'America/New_York' });
  // 触发重渲染：进详情读 meta、返回读列表（全程不重载）。
  const detailAgo = await readDetailAgo(page);
  await page.click('.editor-fab.left');
  await page.waitForTimeout(1200);
  const listAgo = await readListAgo(page);
  const exp = await expectedLocal(page);
  // 返回列表触发关闭保存 bump updatedAt，跨分钟时列表可
  // 比详情新 1 分钟（保存时刻）——容差 1 分钟、方向只许
  // 列表不旧于详情；时区偏移量级差仍红。
  const toMin = (t) => { const m = t.match(/(\d{1,2}):(\d{2})/); return m ? (+m[1]) * 60 + (+m[2]) : null; };
  const lm = toMin(listAgo); const dm = toMin(detailAgo); const em = toMin(exp);
  const near = (a, b) => a !== null && b !== null && Math.abs(a - b) <= 1;
  ok('TZ 跨区后列表=详情（±1min 保存 bump 容差）',
    listAgo === detailAgo || (near(lm, dm) && lm >= dm),
    `list=${listAgo} detail=${detailAgo} before=${before}`);
  ok('TZ 跨区后跟随新时区本地墙钟',
    (listAgo === exp || near(lm, em)) && detailAgo === exp, `exp=${exp}`);
  ok('TZ 跨区后非旧时区墙钟（负对照）', listAgo !== before, `before=${before}`);
  await ctx.close();
}

await browser.close();
done('ALL PASS', (f) => `${f} FAILURES`);
