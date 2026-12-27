// Web AI 连接面探针：hero 唯一入口/配对确认与
// 二维码同会话/四层勾选默认值/一次性密钥卡/
// 安全卡吊销/权限行与原地调整/未配对只读拒/
// 界面操控横幅一键停止。中继 HTTP 经路由 mock，
// 不依赖外网；证据层 Playwright 本地 dist，
// 非真机、非真中继联调。
import { launchBrowser, makeChecker, serveArg }
  from './lib/harness.mjs';

const chk = makeChecker('plain'); const ok = chk.ok;
const { base, server } = await serveArg();
const browser = await launchBrowser();
const ctx = await browser.newContext({
  viewport: { width: 900, height: 800 } });
const page = await ctx.newPage();
const errors = [];
page.on('pageerror', (e) => errors.push(String(e)));

// 中继 mock：pair/start→pending，confirm 记
// scopes 并翻 paired，status 回实授，revoke 确认。
let paired = false;
let confirmScopes = null;
let revokeSeen = false;
await page.route(
  'https://moment-bridge.overtrees.workers.dev/**',
  async (route) => {
    const url = new URL(route.request().url());
    const json = (obj, status = 200) => route.fulfill({
      status, contentType: 'application/json',
      body: JSON.stringify(obj) });
    if (url.pathname === '/pair/start')
      return json({ ok: true });
    if (url.pathname === '/pair/confirm') {
      const body = JSON.parse(
        route.request().postData() || '{}');
      confirmScopes = body.scopes;
      paired = true;
      return json({ clientKey: 'mb1.probe.key',
        scopes: body.scopes });
    }
    if (url.pathname === '/pair/status')
      return json(paired
        ? { state: 'paired', scopes: confirmScopes }
        : { state: 'pending' });
    if (url.pathname === '/pair/revoke') {
      revokeSeen = true;
      paired = false;
      return json({ state: 'revoked' });
    }
    return json({ error: 'not_found' }, 404);
  });

await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('h1.page-title, .list-item',
  { timeout: 30000 });
await page.$eval('h1.page-title', (e) => e.click())
  .catch(() => {});
await page.waitForSelector('.set-row', { timeout: 10000 });
await page.click('.set-row:has-text("Moment 扩展")');
await page.waitForSelector(
  '#mn-plugin-panel [data-role=connection]',
  { timeout: 10000 });
const connText = () => page.$eval(
  '#mn-plugin-panel [data-role=connection]',
  (e) => e.textContent);
const relayState = () => page.evaluate(
  () => window.MomentRelayClient.getState());

let text = await connText();
ok('hero unpaired guide present',
  text.includes('连接 AI 助手') && text.includes('未配对'));
ok('unpaired cap grid hidden',
  await page.$('#mn-plugin-panel [data-role=cap-grid]')
    === null);
ok('hero start pairing is sole entry',
  await page.$('#mn-plugin-panel [data-act=pair-start]')
    !== null);
ok('no recent activity row on home',
  !text.includes('最近调用') && !text.includes('最近动态'));
ok('permission line all ungranted unpaired',
  text.includes('查看 —') && text.includes('界面操控 —'));
let st = await relayState();
ok('unpaired effective scopes empty',
  st.scopes.length === 0 && st.enabled === false);

// 未配对只读工具拒（负对照：旧 read 恒授形态）
const readGate = await page.evaluate(async () => {
  const H = window.MomentPluginHost;
  const snap = { memos: [], md: {}, diag: [] };
  const d = H.makeDispatcher(snap,
    { read: false, write: false, ops: false, ui: false },
    {});
  let code = 'ran';
  try {
    await d.call({ id: 'p', tools: ['notes_list'] },
      'notes_list', {});
  } catch (e) { code = e.code; }
  return { code,
    effective: H.effectiveTools(
      { tools: ['notes_list'] }, { read: false }) };
});
ok('unpaired read tool scope_denied',
  readGate.code === 'scope_denied'
    && readGate.effective.length === 0);

// 开始配对：pending 呈现四层勾选默认关 + QR
await page.click('#mn-plugin-panel [data-act=pair-start]');
await page.waitForSelector(
  '#mn-plugin-panel [data-act=pair-confirm]',
  { timeout: 10000 });
text = await connText();
ok('pending fingerprint and grant title',
  text.includes('设备指纹') && text.includes('授予能力'));
const checks = await page.$$eval(
  '#mn-plugin-panel [data-grant]',
  (els) => els.map((e) => [e.dataset.grant,
    e.checked, e.disabled]));
ok('four layers read locked others default off',
  JSON.stringify(checks) === JSON.stringify([
    ['read', true, true], ['write', false, false],
    ['ops', false, false], ['ui', false, false]]));
ok('qr same session rendered wide',
  await page.$('#mn-plugin-panel [data-role=pair-qr] svg')
    !== null && text.includes('同一会话'));
st = await relayState();
ok('pairing auto-enables extensions',
  st.enabled === true && !!st.pending);

// 勾修改+界面操控后确认：scopes 逐字、密钥卡
await page.check(
  '#mn-plugin-panel [data-grant="write"]');
await page.check('#mn-plugin-panel [data-grant="ui"]');
await page.click('#mn-plugin-panel [data-act=pair-confirm]');
await page.waitForSelector(
  '#mn-plugin-panel [data-role=client-key]',
  { timeout: 10000 });
ok('confirm scopes exact read+write+ui',
  JSON.stringify(confirmScopes)
    === JSON.stringify(['read', 'write', 'ui']));
text = await connText();
ok('one-time client key shown once card',
  text.includes('mb1.probe.key')
    && text.includes('只显示这一次'));
// 四段差项：连接槽无权限摘要重复行，授权
// 只认主页 2×2 格已授予/未授予。
ok('permission grid reflects granted set, no dup line',
  await page.$('#mn-plugin-panel [data-role=permission-line]')
    === null
  && await page.$eval('#mn-plugin-panel [data-cap="write"]',
    (e) => e.textContent.includes('已授予'))
  && await page.$eval('#mn-plugin-panel [data-cap="ops"]',
    (e) => e.textContent.includes('未授予')));
st = await relayState();
ok('paired effective scopes from pairing',
  st.paired && JSON.stringify(st.scopes)
    === JSON.stringify(['read', 'write', 'ui']));
await page.click('#mn-plugin-panel [data-act=key-saved]');
ok('key dismissed after saved',
  await page.$('#mn-plugin-panel [data-role=client-key]')
    === null);

// 原地调整认卡内调整行：非调整态格不可点，
// 点调整进调整态后 2×2 点格收回界面操控、
// 补维护超配对上限不生效（有效集交集）。
ok('cap cells locked until adjust',
  await page.$eval('#mn-plugin-panel [data-cap="ui"]',
    (e) => e.disabled)
  && await page.$eval(
    '#mn-plugin-panel [data-act=cap-adjust]',
    (e) => e.textContent.includes('调整')));
await page.click('#mn-plugin-panel [data-act=cap-adjust]');
ok('cap adjust mode shows collapse label',
  await page.$eval('#mn-plugin-panel [data-cap="ui"]',
    (e) => !e.disabled)
  && await page.$eval(
    '#mn-plugin-panel [data-act=cap-adjust]',
    (e) => e.textContent.includes('收起')));
await page.click('#mn-plugin-panel [data-cap="ui"]');
await page.click('#mn-plugin-panel [data-cap="ops"]');
st = await relayState();
ok('scope adjust effective is desired intersect cap',
  JSON.stringify(st.scopes)
    === JSON.stringify(['read', 'write'])
    && JSON.stringify(st.desiredScopes)
      === JSON.stringify(['read', 'write', 'ops']));
await page.click('#mn-plugin-panel [data-act=cap-adjust]');
ok('cap adjust collapse relocks cells',
  await page.$eval('#mn-plugin-panel [data-cap="ui"]',
    (e) => e.disabled)
  && await page.$eval(
    '#mn-plugin-panel [data-act=cap-adjust]',
    (e) => e.textContent.includes('调整')));

// 启用开关关：状态合成句已配对未开启
await page.uncheck(
  '#mn-plugin-panel [data-act=enable-toggle]');
await page.waitForFunction(() => document.querySelector(
  '#mn-plugin-panel [data-role=status-text]')
  ?.textContent.includes('未开启'));
ok('enable toggle off status sentence', true);
await page.check('#mn-plugin-panel [data-act=enable-toggle]');

// 界面操控横幅 + 一键停止（负对照：停止后 tap 拒）
const uiDrive = await page.evaluate(async () => {
  const H = window.MomentPluginHost;
  const pkg = {
    manifest: { id: 'probe.ui', name: 'ProbeUI',
      tools: [], uiDrive: ['tap'] },
    body: `(function () {
      const out = [];
      out.push(moment.ui.tap(10, 10).ok);
      moment.confirm('t', 'm');
      try { moment.ui.tap(10, 10); out.push('ran'); }
      catch (e) { out.push(e.code); }
      return out;
    })()`,
  };
  let taps = 0;
  const out = await H.runPlugin(pkg,
    { memos: [], md: {}, diag: [] },
    { read: true, ui: true },
    { uiDrive: async () => { taps++; return { ok: true }; },
      uiBannerText: '插件「{name}」正在操控界面',
      uiStopText: '停止',
      confirm: async () => {
        const banner = document.getElementById(
          'mn-uidrive-banner');
        window.__bannerSeen = !!banner
          && banner.dataset.momentSafety === 'uidrive-banner'
          && banner.textContent.includes('ProbeUI');
        banner.querySelector('[data-act=uidrive-stop]')
          .click();
        return true;
      },
      log: () => {} });
  return { result: out.result, taps,
    bannerSeen: window.__bannerSeen,
    bannerGone: !document.getElementById(
      'mn-uidrive-banner') };
});
ok('uidrive banner present with safety marker',
  uiDrive.bannerSeen === true);
ok('uidrive stop rejects subsequent tap',
  uiDrive.taps === 1
    && JSON.stringify(uiDrive.result)
      === JSON.stringify([true, 'ui_drive_stopped']));
ok('uidrive banner removed after run',
  uiDrive.bannerGone === true);

// 安全卡断开吊销两段确认 + 回执 + 重配可再选
text = await connText();
ok('security card fingerprint and disconnect',
  text.includes('设备指纹') && text.includes('断开连接'));
await page.click('#mn-plugin-panel [data-act=revoke]');
await page.waitForSelector(
  '#mn-plugin-panel [data-act=revoke]');
text = await connText();
ok('revoke requires second confirm',
  text.includes('确认断开并吊销'));
await page.click('#mn-plugin-panel [data-act=revoke]');
await page.waitForFunction(() => document.querySelector(
  '#mn-plugin-panel [data-role=connection]')
  ?.textContent.includes('已断开'));
st = await relayState();
ok('revoke clears pairing and scopes',
  revokeSeen && !st.paired && st.scopes.length === 0);
ok('legacy grants ledger removed',
  await page.evaluate(() => localStorage.getItem(
    'moment_web_plugin_grants_v1')) === null);
await page.click('#mn-plugin-panel [data-act=pair-start]');
await page.waitForSelector(
  '#mn-plugin-panel [data-act=pair-confirm]');
const rechecks = await page.$$eval(
  '#mn-plugin-panel [data-grant]',
  (els) => els.map((e) => e.checked));
ok('re-pair after revoke reselects from default off',
  JSON.stringify(rechecks)
    === JSON.stringify([true, false, false, false]));
await page.click('#mn-plugin-panel [data-act=pair-cancel]');
await page.waitForSelector(
  '#mn-plugin-panel [data-act=pair-start]');
ok('pair cancel returns to unpaired guide', true);

ok('no page errors', errors.length === 0);
await browser.close();
server?.close();
console.log(
  `WEB-AI-CONNECTION PROBE ${chk.pass}/${chk.total} PASS`);
process.exit(chk.fails ? 1 : 0);
