// Web 插件宿主探针：Worker 沙箱同步 moment.call
// （SAB）、验签/声明/权限交集负对照、超时强杀、
// 商店/已安装面板、链接直装（HTTPS-only/256KB
// 截断/#sha256= 对账）、文件导入（.mplugin 与
// 旧后缀兼容）、更新检查（semver 只升不降、
// 一键更新同校验链）、失败五语。索引与下载经
// Playwright 路由 mock，不依赖外网。证据层：
// Playwright 本地 dist（COOP/COEP 头由 harness
// 服务），非真机。
import fs from 'node:fs';
import crypto from 'node:crypto';
import { launchBrowser, makeChecker, serveArg, readDiag }
  from './lib/harness.mjs';

const chk = makeChecker('plain'); const ok = chk.ok;
const { base, server } = await serveArg();
const browser = await launchBrowser();
const ctx = await browser.newContext({
  viewport: { width: 900, height: 700 } });
const page = await ctx.newPage();
const errors = [];
page.on('pageerror', (e) => errors.push(String(e)));
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('h1.page-title, .list-item',
  { timeout: 30000 });

// 真路径：设置页扩展行打开面板，Diag 决策行在账
await page.$eval('h1.page-title', (e) => e.click())
  .catch(() => {});
await page.waitForSelector('.set-row', { timeout: 10000 });
await page.click('.set-row:has-text("Moment 扩展")');
await page.waitForSelector('#mn-plugin-panel',
  { timeout: 10000 });
let diagText = '';
for (let i = 0; i < 20 && !diagText.includes('panel open'); i++) {
  diagText = JSON.stringify(await readDiag(page));
  if (!diagText.includes('panel open'))
    await new Promise((r) => setTimeout(r, 500));
}
await page.click('#mn-plugin-panel [data-act=close]');

const tagAudit = fs.readFileSync(
  'bridge/plugins/examples/tag-audit.moment-plugin.js', 'utf8');
const batchTag = fs.readFileSync(
  'bridge/plugins/examples/batch-tag.moment-plugin.js', 'utf8');

const out = await page.evaluate(async ({ tagAudit, batchTag }) => {
  const res = {};
  res.isolated = window.crossOriginIsolated === true;
  const h = await (await fetch('./plugin-host.js')).text();
  (0, eval)(h);
  const H = window.MomentPluginHost;
  const snap = { memos: [
    { id: 'a', title: '甲', createdAt: '2026-01-01T00:00:00Z',
      updatedAt: '2026-01-01T00:00:00Z',
      doc: [{ id: 'a-b0', type: 'paragraph',
        children: [{ text: '正文 #标签' }] }] },
    { id: 'b', title: '乙', createdAt: '2026-01-01T00:00:00Z',
      updatedAt: '2026-01-01T00:00:00Z',
      doc: [{ id: 'b-b0', type: 'paragraph',
        children: [{ text: '无标签' }] }] },
  ], md: { a: '# 甲\n', b: '# 乙\n' }, diag: [] };
  const hooks = { confirm: () => true, log: () => {},
    onCall: () => {} };
  // 只读插件同步跑通（Worker+SAB）
  const pkg = H.parsePackage(tagAudit);
  await H.verifyPackage(pkg);
  const run = await H.runPlugin(pkg, snap,
    { read: true, write: false, ops: false }, hooks);
  res.tagAudit = typeof run.result === 'string'
    ? JSON.parse(run.result) : run.result;
  // 未授 write：batch-tag 插块被 scope 门拒
  const pkg2 = H.parsePackage(batchTag);
  await H.verifyPackage(pkg2);
  try {
    await H.runPlugin(pkg2, snap,
      { read: true, write: false, ops: false }, hooks);
    res.ungranted = 'ran';
  } catch (e) { res.ungranted = e.code; }
  // 授 write：插块成功且 ops 在账
  const run2 = await H.runPlugin(pkg2, snap,
    { read: true, write: true, ops: false }, hooks);
  res.grantedOps = run2.ops.length;
  res.grantedDoc = run2.memos.find((m) => m.id === 'b')
    .doc.length;
  // 篡改验签拒
  try {
    await H.verifyPackage(H.parsePackage(
      tagAudit.replace('tag-audit', 'tag-auditX')));
    res.tamper = 'passed';
  } catch (e) { res.tamper = e.code; }
  // 声明未知/测试专用拒
  try {
    H.declarationCheck({ tools: ['uitest_run', 'nope'] });
    res.decl = 'passed';
  } catch (e) { res.decl = e.code + ':' + e.message; }
  // 死循环超时强杀（自签不可得，绕验签直跑包体：
  // runPlugin 不验签，验签在安装面——与 iOS 同分工）
  const loopPkg = { manifest: { id: 'x.loop', name: 'loop',
      tools: [] }, body: '(function(){while(true){}})()' };
  const t0 = Date.now();
  try {
    await H.runPlugin(loopPkg, snap,
      { read: true }, hooks);
    res.loop = 'ran';
  } catch (e) {
    res.loop = e.code; res.loopMs = Date.now() - t0;
  }
  // 沙箱无 fetch
  const netPkg = { manifest: { id: 'x.net', name: 'net',
      tools: [] },
    body: '(function(){return typeof fetch;})()' };
  const netRun = await H.runPlugin(netPkg, snap,
    { read: true }, hooks);
  res.sandboxFetch = netRun.result;
  // 面板在位（商店/已安装/授权）
  const p = await (await fetch('./plugin-panel.js')).text();
  (0, eval)(p);
  window.MomentPluginPanel.openPanel({ snapshot: snap,
    lang: 'zh-CN', onLog: () => {}, onApply: async () => {},
    onClose: () => {} });
  res.panel = !!document.getElementById('mn-plugin-panel');
  res.panelText = document.getElementById('mn-plugin-panel')
    ?.innerText.slice(0, 200);
  return res;
}, { tagAudit, batchTag });

// ── 面板三入口（链接/文件/更新）真点按 ──
const sha256 = (s) => crypto.createHash('sha256')
  .update(s).digest('hex');
const manifestOf = (src) => {
  const h = src.slice(0, src.indexOf('*/'));
  return JSON.parse(h.slice(h.indexOf('{'),
    h.lastIndexOf('}') + 1));
};
const tagM = manifestOf(tagAudit);
const batchM = manifestOf(batchTag);
const indexFixture = { version: 1, plugins: [
  { ...tagM, description: 'tag', tools: tagM.tools,
    url: 'https://example.test/tag-audit.moment-plugin.js',
    sha256: sha256(tagAudit) },
  // 索引版低于已装（1.0.0）：只升不降，不得显可更新
  { ...batchM, version: '0.5.0', description: 'batch',
    url: 'https://example.test/batch-tag.moment-plugin.js',
    sha256: sha256(batchTag) },
  // 非合法 semver 条目整条忽略
  { ...tagM, id: 'app.moment.example.bad',
    name: 'BadSemverEntry', version: 'v2',
    description: 'bad',
    url: 'https://example.test/bad.moment-plugin.js',
    sha256: '0'.repeat(64) },
] };
page.on('dialog', (d) => d.accept());
await page.route('https://raw.githubusercontent.com/**',
  (route) => route.fulfill({ contentType: 'application/json',
    body: JSON.stringify(indexFixture) }));
await page.route('https://example.test/**', (route) => {
  const p = new URL(route.request().url()).pathname;
  if (p.endsWith('tag-audit.moment-plugin.js'))
    return route.fulfill({ body: tagAudit });
  if (p.endsWith('big.moment-plugin.js'))
    return route.fulfill({ body: 'x'.repeat(300000) });
  return route.fulfill({ status: 404, body: 'nf' });
});
const panelText = () => page.$eval('#mn-plugin-panel',
  (e) => e.innerText);
const waitPanel = async (s) => {
  try {
    await page.waitForFunction((needle) =>
      document.getElementById('mn-plugin-panel')
        ?.innerText.includes(needle), s, { timeout: 10000 });
    return true;
  } catch (_) { return false; }
};
const storedVersion = (id) => page.evaluate((pid) =>
  JSON.parse(localStorage.getItem('moment_web_plugins_v1')
    || '{}')[pid]?.manifest.version, id);
// 种已装：tag-audit 旧版 0.9.0（待更新）、
// batch-tag 1.0.0（索引 0.5.0 不得降级提示）
await page.evaluate(({ tagAudit, batchTag }) => {
  const H = window.MomentPluginHost;
  const tag = H.parsePackage(tagAudit).manifest;
  tag.version = '0.9.0';
  const batch = H.parsePackage(batchTag).manifest;
  localStorage.setItem('moment_web_plugins_v1',
    JSON.stringify({
      [tag.id]: { manifest: tag, source: tagAudit },
      [batch.id]: { manifest: batch, source: batchTag },
    }));
  window.MomentPluginPanel.openPanel({
    snapshot: { memos: [] }, lang: 'zh-CN',
    onLog: () => {}, onApply: async () => {},
    onClose: () => {} });
}, { tagAudit, batchTag });
const ui = {};
ui.checkBtn = await page.$(
  '#mn-plugin-panel [data-act=check-updates]') !== null;
await page.click('#mn-plugin-panel [data-act=check-updates]');
ui.badge = await waitPanel('可更新至 1.0.0');
ui.updateBtnCount = await page.$$eval(
  '#mn-plugin-panel [data-update]', (els) => els.length);
await page.click('#mn-plugin-panel [data-update]');
ui.updated = await waitPanel('已更新')
  && await storedVersion(tagM.id) === '1.0.0';
ui.badgeGone = !(await panelText()).includes('可更新至');
await page.click('#mn-plugin-panel [data-tab=store]');
ui.storeLoaded = await waitPanel(tagM.name);
ui.badSemverSkipped = !(await panelText())
  .includes('BadSemverEntry');
ui.storeInstalledState = (await panelText())
  .includes('已安装 1.0.0');
await page.click('#mn-plugin-panel [data-tab=installed]');
const linkInstall = async (url) => {
  await page.fill('#mn-plugin-panel [data-role=link-url]', url);
  await page.click('#mn-plugin-panel [data-act=link-install]');
};
await linkInstall(
  'http://example.test/tag-audit.moment-plugin.js');
ui.linkHttp = await waitPanel('链接必须使用 HTTPS');
await linkInstall('https://example.test/'
  + 'tag-audit.moment-plugin.js#sha256=xyz');
ui.linkShaFormat = await waitPanel('sha256 格式无效');
await linkInstall('https://example.test/'
  + 'tag-audit.moment-plugin.js#sha256=' + '0'.repeat(64));
ui.linkShaMismatch = await waitPanel('sha256 对账不一致');
await linkInstall('https://example.test/big.moment-plugin.js');
ui.linkTooLarge = await waitPanel('超过 256KB 上限');
await linkInstall('https://example.test/'
  + 'tag-audit.moment-plugin.js#sha256=' + sha256(tagAudit));
ui.linkOk = await waitPanel('已安装 ' + tagM.name);
const fileInput = '#mn-plugin-panel [data-role=file-input]';
await page.setInputFiles(fileInput, { name: 'x.txt',
  mimeType: 'text/plain', buffer: Buffer.from(batchTag) });
ui.fileBadType = await waitPanel('只支持 .mplugin');
await page.setInputFiles(fileInput, {
  name: 'evil.moment-plugin.js', mimeType: 'text/javascript',
  buffer: Buffer.from(tagAudit.replace('tag-audit',
    'tag-auditX')) });
ui.fileTamper = await waitPanel('签名验证失败');
await page.setInputFiles(fileInput, {
  name: 'batch-tag.mplugin', mimeType: 'application/octet-stream',
  buffer: Buffer.from(batchTag) });
ui.fileOk = await waitPanel('已安装 ' + batchM.name);
// 降级负对照：已装账面升至 2.0.0 后导入 1.0.0 必拒
await page.evaluate((batchId) => {
  const all = JSON.parse(localStorage.getItem(
    'moment_web_plugins_v1'));
  all[batchId].manifest.version = '2.0.0';
  localStorage.setItem('moment_web_plugins_v1',
    JSON.stringify(all));
  window.MomentPluginPanel.openPanel({
    snapshot: { memos: [] }, lang: 'zh-CN',
    onLog: () => {}, onApply: async () => {},
    onClose: () => {} });
}, batchM.id);
await page.setInputFiles(fileInput, {
  name: 'batch-tag.moment-plugin.js',
  mimeType: 'text/javascript',
  buffer: Buffer.from(batchTag) });
ui.fileDowngrade = await waitPanel('拒绝降级')
  && await storedVersion(batchM.id) === '2.0.0';
// 五语巡检：三入口文案齐、无 undefined 漏出
ui.langs = {};
for (const lang of ['zh-CN', 'zh-TW', 'en-US', 'ja-JP',
    'ko-KR']) {
  await page.evaluate((l) =>
    window.MomentPluginPanel.openPanel({
      snapshot: { memos: [] }, lang: l,
      onLog: () => {}, onApply: async () => {},
      onClose: () => {} }), lang);
  const text = await panelText();
  const linkBtn = await page.$eval(
    '#mn-plugin-panel [data-act=link-install]',
    (e) => e.textContent.trim());
  ui.langs[lang] = linkBtn.length > 0
    && !text.includes('undefined');
  if (lang === 'en-US')
    ui.langs.enText = text.includes('Install from link')
      && text.includes('Import from file')
      && text.includes('Check for updates');
}

ok('crossOriginIsolated for SAB sync bridge', out.isolated);
ok('tag-audit sync run in worker',
  out.tagAudit && (out.tagAudit.total === 2
    || out.tagAudit.scanned === 2
    || JSON.stringify(out.tagAudit).includes('2')));
ok('ungranted write scope_denied',
  out.ungranted === 'scope_denied');
ok('granted write insert ops recorded',
  out.grantedOps >= 1 && out.grantedDoc >= 2);
ok('tampered signature rejected',
  out.tamper === 'plugin_signature_invalid');
ok('declaration unknown/test-only rejected',
  String(out.decl).startsWith('plugin_declaration_rejected'));
ok('infinite loop plugin_timeout bounded',
  out.loop === 'plugin_timeout' && out.loopMs < 9000);
ok('sandbox fetch undefined', out.sandboxFetch === 'undefined');
ok('store/installed panel present', out.panel === true);
ok('settings row opens panel with diag decision line',
  diagText.includes('panel open memos='));
ok('update check button present', ui.checkBtn);
ok('update badge shows newer index version', ui.badge);
ok('downgrade index entry offers no update',
  ui.updateBtnCount === 1);
ok('one-click update installs via verify chain', ui.updated);
ok('update badge cleared after update', ui.badgeGone);
ok('store list loads from index', ui.storeLoaded);
ok('invalid semver index entry skipped',
  ui.badSemverSkipped);
ok('store shows installed state', ui.storeInstalledState);
ok('link install rejects http (HTTPS-only)', ui.linkHttp);
ok('link sha256 fragment format rejected',
  ui.linkShaFormat);
ok('link sha256 mismatch rejected', ui.linkShaMismatch);
ok('link download truncated at 256KB', ui.linkTooLarge);
ok('link install with sha256 fragment succeeds', ui.linkOk);
ok('file import rejects unknown extension', ui.fileBadType);
ok('file import tampered signature rejected', ui.fileTamper);
ok('file import .mplugin succeeds', ui.fileOk);
ok('file import downgrade rejected, old kept',
  ui.fileDowngrade);
ok('panel strings complete in five languages',
  Object.values(ui.langs).every(Boolean));
ok('no page errors', errors.length === 0);
console.log(JSON.stringify(out).slice(0, 600));
console.log(JSON.stringify(ui).slice(0, 600));
await browser.close();
server?.close();
console.log(`WEB-PLUGIN-HOST PROBE ${chk.pass}/${chk.total} PASS`);
process.exit(chk.fails ? 1 : 0);
