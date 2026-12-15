// 云端拼音组词注入验证探针（WORKFLOW §8.17）。
// 云端浏览器无输入法插件：scripts/cloud-ime-inject.js
// 在页面内模拟 Safari 组字事件序与 marked text 下划线
// 形态。本探针双引擎锁注入机制本身（事件序/光标几何/
// 上屏/取消/九宫格按键映射）；MN_CLOUD_IME_PROD=1 时
// 另对生产域 WebKit 真页面实跑长拼音折行并截图。
// 证据层级：注入模拟 ≠ 真 IME，真九宫格终判归真机。
import { webkit, chromium } from 'playwright-core';
import { exe } from './lib/launch.mjs';
import fs from 'fs';
const inject = fs.readFileSync(
  new URL('../scripts/cloud-ime-inject.js', import.meta.url).pathname, 'utf8');
const fails = [];
const ok = (name, cond, extra = '') => {
  console.log(cond ? '✓' : '✗ FAIL', name, extra);
  if (!cond) fails.push(name);
};
const html = `<!doctype html><meta charset=utf8><style>
body{margin:0;font-family:-apple-system,sans-serif}
.host{width:361px;box-sizing:border-box;padding:0 16px;font-size:17px;
line-height:1.625;outline:none;caret-color:#0a84ff}
.mn-atom{background:#eef;border-radius:8px;padding:2px 8px}
</style><div class="host" contenteditable id="h">你定你的<span class="mn-atom" contenteditable="false">“ hey</span>​</div>`;
async function runFixture(engine) {
  const browser = engine === 'chromium'
    ? await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] })
    : await webkit.launch();
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 } });
  const page = await ctx.newPage();
  await page.setContent(html);
  await page.evaluate(() => {
    const h = document.getElementById('h');
    h.focus();
    const last = h.lastChild;
    const r = document.createRange();
    r.setStart(last, 0); r.collapse(true);
    const sel = getSelection();
    sel.removeAllRanges(); sel.addRange(r);
  });
  await page.evaluate(inject);
  const keys = await page.evaluate(() =>
    window.__mnCloudIme.pinyinToKeys('ji jing min'));
  ok(engine + ' 九宫格按键映射 ji jing min→54054640646',
    keys === '54054640646', keys);
  const prev = await page.evaluate(async () => {
    const api = window.__mnCloudIme;
    return api.compose(api.LONG_PINYIN_STEPS, api.LONG_COMMIT,
      { keepPreview: true });
  });
  ok(engine + ' 长拼音预览 marked 全串',
    prev.preview.markedText === 'ji jing de ge ge gei de heng ming min',
    prev.preview.markedText);
  ok(engine + ' 预览光标贴末字右缘不压字',
    prev.preview.caretAtMarkedEnd, JSON.stringify(prev.preview));
  ok(engine + ' 逐拍光标恒贴末字',
    prev.steps.every((s) => s.caretAtMarkedEnd),
    JSON.stringify(prev.steps.map((s) => s.caretAtMarkedEnd)));
  const order = prev.preview.log.map((l) => l.split(':')[0]);
  ok(engine + ' 事件序 start→(update→beforeinput→input)*',
    order[0] === 'compositionstart'
      && order.slice(1).every((t, i) =>
        t === ['compositionupdate', 'beforeinput', 'input'][i % 3]),
    order.join(','));
  const done = await page.evaluate(() =>
    window.__mnCloudIme.commit(window.__mnCloudIme.LONG_COMMIT));
  ok(engine + ' 选词上屏保真且 marked span 已整替',
    done.hostText.includes('基金的哥哥给的很命名')
      && !done.hostText.includes('ji jing'), done.hostText);
  ok(engine + ' 上屏事件序 beforeinput→input→compositionend',
    done.log.slice(-3).map((l) => l.split(':')[0]).join(',')
      === 'beforeinput,input,compositionend', done.log.slice(-3).join(' | '));
  // 取消组字：预览后 cancel，文本回原样。
  const cancelled = await page.evaluate(async () => {
    const api = window.__mnCloudIme;
    await api.compose(['ji', 'ji jing'], '', { keepPreview: true });
    return api.cancel();
  });
  ok(engine + ' 取消组字无残留',
    !cancelled.hostText.includes('ji jing')
      && cancelled.hostText.includes('基金的哥哥给的很命名'),
    cancelled.hostText);
  await browser.close();
}
await runFixture('chromium');
await runFixture('webkit');

if (process.env.MN_CLOUD_IME_PROD === '1') {
  const shotDir = process.env.HOME + '/workspace/your_files/cloud-ime';
  fs.mkdirSync(shotDir, { recursive: true });
  const browser = await webkit.launch();
  const ctx = await browser.newContext(
    { viewport: { width: 393, height: 852 }, hasTouch: true });
  await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
  const page = await ctx.newPage();
  page.setDefaultTimeout(30000);
  await page.goto('https://canopies-moment.pages.dev/',
    { waitUntil: 'load', timeout: 60000 });
  await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
  await page.waitForTimeout(2500);
  await page.getByText('新建笔记').first().click();
  await page.waitForTimeout(1200);
  const eb = await page.locator('.editor-body').boundingBox();
  await page.mouse.click(eb.x + 60, eb.y + 30);
  await page.waitForTimeout(600);
  await page.keyboard.type('/');
  await page.waitForTimeout(700);
  await page.locator('#slash-panel .slash-row[data-act="quote"]').click();
  await page.waitForTimeout(900);
  await page.keyboard.press('Control+a');
  await page.keyboard.type('hey');
  await page.keyboard.press('Enter');
  await page.waitForTimeout(900);
  await page.evaluate(inject);
  const prev = await page.evaluate(async () => {
    const api = window.__mnCloudIme;
    return api.compose(api.LONG_PINYIN_STEPS, api.LONG_COMMIT,
      { keepPreview: true, delay: 120 });
  });
  await page.waitForTimeout(400);
  await page.screenshot({ path: shotDir + '/prod-cloud-ime-preview.png' });
  ok('prod 长拼音预览光标贴末字右缘不压字',
    prev.preview.caretAtMarkedEnd, JSON.stringify(prev.preview));
  const done = await page.evaluate(() =>
    window.__mnCloudIme.commit(window.__mnCloudIme.LONG_COMMIT));
  await page.waitForTimeout(800);
  await page.screenshot({ path: shotDir + '/prod-cloud-ime-commit.png' });
  const body = await page.evaluate(() =>
    document.querySelector('.editor-body')?.textContent || '');
  ok('prod 选词上屏进正文', body.includes('基金的哥哥给的很命名'),
    body.slice(0, 120));
  console.log('prod screenshots:', shotDir);
  await browser.close();
}
if (fails.length) { console.error('FAIL cloud ime inject', fails.join('; ')); process.exitCode = 1; }
else console.log('PASS cloud ime inject: event order + caret at marked end, both engines');
