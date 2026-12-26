// Web 插件宿主首波探针：Worker 沙箱同步 moment.call
// （SAB）、验签/声明/权限交集负对照、超时强杀、
// 商店/已安装面板在位。证据层：Playwright 本地
// dist（COOP/COEP 头由 harness 服务），非真机。
import fs from 'node:fs';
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
ok('no page errors', errors.length === 0);
console.log(JSON.stringify(out).slice(0, 600));
await browser.close();
server?.close();
console.log(`WEB-PLUGIN-HOST PROBE ${chk.pass}/${chk.total} PASS`);
process.exit(chk.fails ? 1 : 0);
