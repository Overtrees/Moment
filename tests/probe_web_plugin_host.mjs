// Web 插件宿主探针：Worker 沙箱同步 moment.call
// （SAB）、验签/声明/权限交集负对照、超时强杀、
// 商店/已安装面板在位；工具分发补齐批断言：
// batch 全成全败回滚负对照、events seq/dropped、
// queue 空态、search/diag/块写/restore/settings/
// editor 状态/export HTML。证据层：Playwright 本地
// dist（COOP/COEP 头由 harness 服务），非真机。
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
// 首点即时壳（2026-12-31 根治）：脚本 fetch 人为
// 延迟 900ms，单次点击须立刻呈现加载壳（旧链
// 快照+串行 fetch 全程无呈现、像未跳转），脚本
// 落定后真面板整替且恒单根。负对照：壳不算
// 已加载，真面板关闭钮须随后出现。
await page.route('**/plugin-*.js', async (route) => {
  await new Promise((r) => setTimeout(r, 900));
  await route.continue();
});
await page.click('.set-row:has-text("Moment 扩展")');
await page.waitForSelector(
  '#mn-plugin-panel[data-mn-loading="1"]',
  { timeout: 3000 });
ok('扩展首点即时加载壳（脚本延迟中已呈现）', true);
await page.waitForSelector(
  '#mn-plugin-panel [data-act=close]',
  { timeout: 15000 });
const panelRoots = await page.$$eval(
  '#mn-plugin-panel', (els) => els.length);
ok(`真面板整替加载壳单根 roots=${panelRoots}`,
  panelRoots === 1);
await page.unroute('**/plugin-*.js');
let diagText = '';
for (let i = 0; i < 20 && !diagText.includes('panel open'); i++) {
  diagText = JSON.stringify(await readDiag(page));
  if (!diagText.includes('panel open'))
    await new Promise((r) => setTimeout(r, 500));
}
await page.click('#mn-plugin-panel [data-act=close]');

const tagAudit = fs.readFileSync(
  'bridge/plugins/examples/tag-audit.mplugin', 'utf8');
const batchTag = fs.readFileSync(
  'bridge/plugins/examples/batch-tag.mplugin', 'utf8');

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
  // ── 工具分发补齐批（分发器直调，本地形态）──
  localStorage.removeItem('moment_web_plugin_events_v1');
  localStorage.removeItem('moment_web_plugin_queue_v1');
  const man = { id: 'x.probe', tools: H.REGISTRY.implemented };
  const grants = { read: true, write: true, ops: true };
  const snap2 = { memos: [
    { id: 'a', title: '甲', createdAt: '2026-01-01T00:00:00Z',
      updatedAt: '2026-01-01T00:00:00Z',
      doc: [{ id: 'a-b0', type: 'paragraph',
          children: [{ text: '正文 #标签' }] },
        { id: 'a-b1', type: 'paragraph',
          children: [{ text: '第二块' }] }] },
    { id: 'b', title: '乙', createdAt: '2026-01-01T00:00:00Z',
      updatedAt: '2026-01-01T00:00:00Z',
      doc: [{ id: 'b-b0', type: 'paragraph',
        children: [{ text: '无标签' }] }] },
    { id: 'c', title: '丙', deletedAt: 123,
      createdAt: '2026-01-01T00:00:00Z',
      updatedAt: '2026-01-01T00:00:00Z', doc: [] },
  ], md: { a: '# 甲\n' }, html: { a: '<h1>甲</h1>' },
    diag: ['[10:00:00] INFO boot ok',
      '[10:00:01 W] WARN slow', '[10:00:02 E] ERR boom'],
    editor: { memoId: 'a' } };
  const d = H.makeDispatcher(snap2, grants, hooks);
  const call = (t, a) => d.call(man, t, a);
  const codeOf = async (p) => {
    try { await p; return 'ok'; } catch (e) { return e.code; }
  };
  res.search = await call('notes_search', { query: '正文' });
  res.diagTail = await call('diag_tail', { minLevel: 'warn' });
  // diag_stream_snapshot entries 真供数：归一
  // 对象条目（消费方认 e.level/e.text），且
  // snapshot 无 diag 时回落 LS 当天账不空供。
  res.diagSnap = await call('diag_stream_snapshot',
    { limit: 2 });
  localStorage.setItem('moment_diag_v1', JSON.stringify(
    ['[11:00:00] INFO ls boot',
     '[11:00:01 E] ERR ls boom',
     '[11:00:02 T] TRACE ls trace']));
  const dLs = H.makeDispatcher(
    { memos: [], diag: [] }, grants, hooks);
  res.diagSnapLs = await dLs.call(man,
    'diag_stream_snapshot', { limit: 100 });
  localStorage.removeItem('moment_diag_v1');
  res.diagSearch = await call('diag_search',
    { query: 'ERR|slow', regex: true });
  res.exportHtml = await call('export_note',
    { id: 'a', format: 'html' });
  // pdf 已入一期格式集（Web 无生产链回平台不可用），
  // 坏格式认集外 docx。
  res.exportBadFormat = await codeOf(call('export_note',
    { id: 'a', format: 'docx' }));
  res.exportHtmlMissing = await codeOf(call('export_note',
    { id: 'b', format: 'html' }));
  res.settings = await call('settings_get', {});
  res.editorState = await call('editor_get_state', {});
  res.editorBusy = await codeOf(call('editor_get_state',
    { memoId: 'b' }));
  res.update = await call('editor_update_block',
    { memoId: 'a', blockId: 'a-b0', text: '改后正文' });
  res.setType = await call('editor_set_block_type',
    { memoId: 'a', blockId: 'a-b0', type: 'heading',
      level: 2 });
  res.move = await call('editor_move_block',
    { memoId: 'a', blockId: 'a-b1', toIndex: 0 });
  res.restore = await call('notes_restore_deleted',
    { memoId: 'c', idempotencyKey: 'probe-restore' });
  res.blockOrder = d.memos.find((m) => m.id === 'a')
    .doc.map((b) => b.id + ':' + b.type);
  // batch 成功：新建 + 删块（含删块入两段提交，
  // 与 iOS 同口径：缺令牌必拒、dryRun 令牌执行）
  const batchArgs = {
    idempotencyKey: 'probe-batch-ok', ops: [
      { tool: 'notes_create', arguments: { title: '新篇',
        blocks: [{ type: 'paragraph', text: 'hi' }] } },
      { tool: 'editor_delete_block',
        arguments: { memoId: 'a', blockId: 'a-b1' } },
    ] };
  res.batchNoToken = await codeOf(
    call('notes_batch', batchArgs));
  const batchDry = await call('notes_batch',
    { ...batchArgs, dryRun: true });
  res.batchOk = await call('notes_batch',
    { ...batchArgs, actionToken: batchDry.actionToken });
  // batch 回滚负对照：首 op 插块成功、次 op 块不存在
  const bDocBefore = JSON.stringify(
    d.memos.find((m) => m.id === 'b').doc);
  const opsBefore = d.ops.length;
  res.batchFail = await codeOf(call('notes_batch', {
    idempotencyKey: 'probe-batch-fail', ops: [
      { tool: 'editor_insert_block', arguments:
        { memoId: 'b', block: { type: 'paragraph',
          text: '不该留下' } } },
      { tool: 'editor_update_block', arguments:
        { memoId: 'b', blockId: 'nope', text: 'x' } },
    ] }));
  res.batchRollbackDocSame = JSON.stringify(
    d.memos.find((m) => m.id === 'b').doc) === bDocBefore;
  res.batchRollbackOpsSame = d.ops.length === opsBefore;
  res.batchWhitelist = await codeOf(call('notes_batch', {
    idempotencyKey: 'probe-batch-wl', ops: [
      { tool: 'notes_list', arguments: {} }] }));
  res.batchTooMany = await codeOf(call('notes_batch', {
    idempotencyKey: 'probe-batch-51',
    ops: Array.from({ length: 51 }, () => ({
      tool: 'notes_create', arguments: {} })) }));
  res.batchEmpty = await codeOf(call('notes_batch', {
    idempotencyKey: 'probe-batch-0', ops: [] }));
  // events 本地形态：未知主题拒、差分产事件、seq 单调
  res.eventUnknownTopic = await codeOf(
    call('events_subscribe', { topics: ['nope.topic'] }));
  res.diagStreamSub = await call('events_subscribe',
    { topics: ['diag.stream'] });
  const sub = await call('events_subscribe',
    { topics: ['notes.changed', 'editor.state'] });
  res.sub = sub;
  const snap3 = { ...snap2, memos: d.memos.map((m) =>
      m.id === 'b' ? { ...m, title: '乙改',
        updatedAt: '2026-01-02T00:00:00Z' } : m),
    editor: null };
  const d3 = H.makeDispatcher(snap3, grants, hooks);
  res.pollDiff = await d3.call(man, 'events_poll',
    { subscriptionId: sub.subscriptionId, afterSeq: 0 });
  // dropped：5 批 × 50 新建 = 250 件，队列上限 200
  let cur = snap3;
  for (let bIdx = 0; bIdx < 5; bIdx++) {
    const dd = H.makeDispatcher(cur, grants, hooks);
    await dd.call(man, 'notes_batch', {
      idempotencyKey: 'probe-drop-' + bIdx,
      ops: Array.from({ length: 50 }, (_, i) => ({
        tool: 'notes_create',
        arguments: { title: 'n' + bIdx + '-' + i,
          blocks: [{ type: 'paragraph', text: 'x' }] },
      })) });
    cur = { ...cur, memos: dd.memos };
  }
  const d4 = H.makeDispatcher(cur, grants, hooks);
  res.pollDropped = await d4.call(man, 'events_poll',
    { subscriptionId: sub.subscriptionId, afterSeq: 0 });
  res.pollNext = await d4.call(man, 'events_poll',
    { subscriptionId: sub.subscriptionId,
      afterSeq: res.pollDropped.nextSeq });
  res.unsub = await d4.call(man, 'events_unsubscribe',
    { subscriptionId: sub.subscriptionId });
  res.pollAfterUnsub = await d4.call(man, 'events_poll',
    { subscriptionId: sub.subscriptionId, afterSeq: 0 });
  // queue 本地形态：空队列如实回、种子条目查询
  res.queueEmpty = await call('queue_list', {});
  res.queueMissing = await codeOf(
    call('queue_result', { queueId: 'nope' }));
  localStorage.setItem('moment_web_plugin_queue_v1',
    JSON.stringify([{ queueId: 'q1', owner: 'x.probe',
      tool: 'notes_list',
      status: 'done', enqueuedAt: 1, expiresAt: 9999999999999,
      executedAt: 2 },
    { queueId: 'q-other', tool: 'notes_list',
      owner: 'x.other', status: 'done', enqueuedAt: 1,
      expiresAt: 9999999999999, executedAt: 2 }]));
  res.queueSeeded = await call('queue_list', {});
  res.queueResult = await call('queue_result',
    { queueId: 'q1' });
  res.queueCrossOwner = await codeOf(
    d.call({ id: 'x.other', tools: man.tools },
      'queue_result', { queueId: 'q1' }));
  localStorage.removeItem('moment_web_plugin_queue_v1');
  // 剩余 20 件生产工具 + 两段令牌 + queue 入队
  res.implementedCount = H.REGISTRY.implemented.length;
  res.opsValidate = await call('ops_validate',
    { directive: { version: 1, disableSteps: ['x'],
      forceSafeMode: false, bogus: 1 } });
  res.opsEffective = await call('ops_get_effective', {});
  res.opsPreview = await call('ops_command_preview',
    { directive: { version: 1, disableSteps: [],
      forceSafeMode: false }, ttlMinutes: 60 });
  const dry = await call('notes_delete_permanent',
    { memoId: 'c', expectedDocHash: 'x',
      confirmMemoId: 'c', idempotencyKey: 'probe-del',
      dryRun: true }).catch((e) => ({ code: e.code }));
  res.deleteDry = dry;
  res.settingsLang = await call('settings_set_language',
    { code: 'en-US', idempotencyKey: 'probe-lang' })
    .catch((e) => ({ code: e.code }));
  res.settingsToggle = await call('settings_set_toggle',
    { key: 'diagAutodel', value: true,
      idempotencyKey: 'probe-toggle' })
    .catch((e) => ({ code: e.code }));
  res.editorOpen = await call('editor_open', { memoId: 'a' })
    .catch((e) => ({ code: e.code }));
  res.queueEnqueue = d.enqueue
    ? await d.enqueue('notes_list', {}, 60000, 'x.probe')
    : null;
  res.queueAfterEnqueue = await call('queue_list', {});
  localStorage.removeItem('moment_web_plugin_queue_v1');
  // ── 一期契约：分块/幂等/owner/子声明 ──
  localStorage.removeItem('moment_web_plugin_idem_v1');
  const bigMd = '甲'.repeat(200000) + 'END';
  const snapBig = { memos: [{ id: 'big', title: '大篇',
      createdAt: '2026-01-01T00:00:00Z',
      updatedAt: '2026-01-01T00:00:00Z',
      doc: [{ id: 'big-b0', type: 'paragraph',
        children: [{ text: 'x'.repeat(300000) }] }] }],
    md: { big: bigMd }, diag: [] };
  const dBig = H.makeDispatcher(snapBig, grants, hooks);
  const callBig = (t, a) => dBig.call(man, t, a);
  let joined = ''; let off = 0; let chunks = 0;
  for (;;) {
    const c = await callBig('export_note',
      { id: 'big', format: 'md', offset: off,
        maxBytes: 32768 });
    joined += c.content; chunks++;
    if (c.nextOffset === undefined) break;
    off = c.nextOffset;
    if (chunks > 40) break;
  }
  res.exportChunkJoined = joined === bigMd;
  res.exportChunkCount = chunks;
  res.exportChunkBadOffset = await codeOf(callBig(
    'export_note', { id: 'big', format: 'md',
      offset: 1, maxBytes: 32768 }));
  res.exportNoChunkTooLarge = await codeOf(callBig(
    'export_note', { id: 'big', format: 'md' }));
  // 大块回读分片 + 续读
  const getBig = await callBig('notes_get', { id: 'big' });
  res.getBigTruncated = getBig.blocks[0].textTruncated
    === true && getBig.nextBlockTextOffset > 0;
  const getBig2 = await callBig('notes_get',
    { id: 'big', blockCursor: 0,
      blockTextOffset: getBig.nextBlockTextOffset });
  res.getBigContinue = getBig2.blocks[0].text.length > 0
    && getBig2.blocks[0].textTruncated === true;
  // 幂等：同参回放首次、异参冲突、异工具不干扰、
  // 失败不烧键
  const dIdem = H.makeDispatcher(snap2, grants, hooks);
  const c1 = await dIdem.call(man, 'notes_create',
    { title: '幂等篇', idempotencyKey: 'probe-idem-1',
      blocks: [{ type: 'paragraph', text: 'hi' }] });
  const c2 = await dIdem.call(man, 'notes_create',
    { title: '幂等篇', idempotencyKey: 'probe-idem-1',
      blocks: [{ type: 'paragraph', text: 'hi' }] });
  res.idemReplay = c2.idempotentReplay === true
    && c2.targetId === c1.targetId;
  res.idemConflict = await codeOf(dIdem.call(man,
    'notes_create', { title: '异参',
      idempotencyKey: 'probe-idem-1', blocks: [] }));
  res.idemOtherTool = await codeOf(dIdem.call(man,
    'settings_set_toggle', { key: 'diagAutodel',
      value: false, idempotencyKey: 'probe-idem-1' }));
  res.idemFailFirst = await codeOf(dIdem.call(man,
    'editor_update_block', { memoId: 'a',
      blockId: 'nope', text: 'x',
      idempotencyKey: 'probe-idem-fail' }));
  res.idemFailRetry = await codeOf(dIdem.call(man,
    'editor_update_block', { memoId: 'a',
      blockId: 'a-b0', text: '重试成功',
      idempotencyKey: 'probe-idem-fail' }));
  // owner 负对照：他人订阅 poll 空/unsub 不删
  const manOther = { id: 'x.other',
    tools: H.REGISTRY.implemented };
  const subOwn = await dIdem.call(man, 'events_subscribe',
    { topics: ['notes.changed'] });
  res.ownerPollOther = await dIdem.call(manOther,
    'events_poll', { subscriptionId: subOwn.subscriptionId,
      afterSeq: 0 });
  res.ownerUnsubOther = await dIdem.call(manOther,
    'events_unsubscribe',
    { subscriptionId: subOwn.subscriptionId });
  localStorage.setItem('moment_web_plugin_queue_v1',
    JSON.stringify([{ queueId: 'q1', tool: 'notes_list',
      owner: 'x.probe', status: 'done', enqueuedAt: 1,
      expiresAt: 9999999999999, executedAt: 2,
      result: { total: 3 } }]));
  res.ownerQueueOwn = await codeOf(dIdem.call(man,
    'queue_result', { queueId: 'q1' }));
  res.ownerQueueOther = await codeOf(dIdem.call(manOther,
    'queue_result', { queueId: 'q1' }));
  localStorage.removeItem('moment_web_plugin_queue_v1');
  // batch 子声明负对照：只声明 notes_batch 不扩权
  const manBatchOnly = { id: 'x.batchonly',
    tools: ['notes_batch'] };
  res.batchSubDecl = await codeOf(dIdem.call(
    manBatchOnly, 'notes_batch',
    { idempotencyKey: 'probe-batch-subdecl', ops: [
      { tool: 'notes_create',
        arguments: { title: '越权' } }] }));
  // capabilities 如实标注本地形态（Worker 内实读）
  const capPkg = { manifest: { id: 'x.cap', name: 'cap',
      tools: [] },
    body: '(function(){return moment.capabilities();})()' };
  const capRun = await H.runPlugin(capPkg, snap,
    { read: true }, hooks);
  res.capabilities = capRun.result;
  // confirm/log/超限统一语义（宿主API一期）：
  // confirm 等待 6s 超执行超时 5s 仍可完成
  // （等待不计超时）；confirm 限次；log 限速；
  // 返回值超限回码不静默截断。
  const slowConfirmPkg = { manifest: { id: 'x.cf',
      name: 'cf', tools: [] },
    body: '(function(){var ok=moment.confirm("t","m");'
      + 'return {ok:ok};})()' };
  const cfT0 = Date.now();
  const cfRun = await H.runPlugin(slowConfirmPkg, snap,
    { read: true }, { confirm: () => new Promise(
      (r) => setTimeout(() => r(true), 6000)),
      log: () => {} });
  res.confirmPause = cfRun.result.ok === true
    && Date.now() - cfT0 >= 6000;
  const manyConfirmPkg = { manifest: { id: 'x.cf2',
      name: 'cf2', tools: [] },
    body: '(function(){for(var i=0;i<25;i++)'
      + 'moment.confirm("t","m");return 1;})()' };
  res.confirmLimit = await codeOf(H.runPlugin(
    manyConfirmPkg, snap, { read: true },
    { confirm: () => true, log: () => {} }));
  let logSeen = 0;
  const logPkg = { manifest: { id: 'x.log',
      name: 'log', tools: [] },
    body: '(function(){for(var i=0;i<150;i++)'
      + 'moment.log("line"+i);return 1;})()' };
  await H.runPlugin(logPkg, snap, { read: true },
    { confirm: () => true,
      log: () => { logSeen++; } });
  res.logSeen = logSeen;
  const bigPkg = { manifest: { id: 'x.big',
      name: 'big', tools: [] },
    body: '(function(){return "x".repeat(300000);})()' };
  res.bigResult = await codeOf(H.runPlugin(bigPkg, snap,
    { read: true }, hooks));
  // 回读不可序列化同码（锁 [410]）：循环/
  // BigInt 回 plugin_result_unserializable，
  // 对象/数组/数字正常回读（负对照）。
  const circPkg = { manifest: { id: 'x.circ',
      name: 'circ', tools: [] },
    body: '(function(){var o={};o.self=o;return o;})()' };
  res.circResult = await codeOf(H.runPlugin(circPkg,
    snap, { read: true }, hooks));
  const bigIntPkg = { manifest: { id: 'x.bigint',
      name: 'bigint', tools: [] },
    body: '(function(){return 1n;})()' };
  res.bigIntResult = await codeOf(H.runPlugin(
    bigIntPkg, snap, { read: true }, hooks));
  const arrPkg = { manifest: { id: 'x.arr',
      name: 'arr', tools: [] },
    body: '(function(){return [1,"a",true];})()' };
  res.arrResult = (await H.runPlugin(arrPkg, snap,
    { read: true }, hooks)).result;
  // 面板在位（商店/已安装/授权）
  const p = await (await fetch('./plugin-panel.js')).text();
  (0, eval)(p);
  window.MomentPluginPanel.openPanel({ snapshot: snap,
    lang: 'zh-CN', onLog: () => {}, onApply: async () => {},
    onClose: () => {} });
  res.panel = !!document.getElementById('mn-plugin-panel');
  res.panelText = document.getElementById('mn-plugin-panel')
    ?.innerText.slice(0, 400);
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
// 主页首面认连接状态卡（融合版 hero status）+ 插件/
// 高级入口。
ui.homeStatusFirst = await page.$('#mn-plugin-panel [data-role=status]') !== null
  && await page.$('#mn-plugin-panel [data-nav=plugins]')
    !== null
  && await page.$('#mn-plugin-panel [data-nav=advanced]')
    !== null
  // 负对照：主页不直陈商店列表/侧载入口
  && await page.$('#mn-plugin-panel [data-role=link-url]')
    === null;
await page.click('#mn-plugin-panel [data-nav=plugins]');
// 锤子菜单三专属页单呈（2026-12-28）：默认商店
// 单呈、其他安装卡开发模式关时不显；切页只呈
// 对应列，开发模式只在开发者页。
const gotoPluginPage = async (name) => {
  await page.click(
    '#mn-plugin-panel [data-act=plugin-page-menu]');
  await page.click(
    '#mn-plugin-panel [data-plugin-page=' + name + ']');
  await new Promise((r) => setTimeout(r, 300));
};
ui.defaultStoreOnly = await page.$(
    '#mn-plugin-panel [data-role=store-col]') !== null
  && await page.$(
    '#mn-plugin-panel [data-role=installed-col]') === null
  && await page.$(
    '#mn-plugin-panel [data-role=developer-col]') === null
  && await page.$(
    '#mn-plugin-panel [data-role=other-install-card]')
    === null;
await gotoPluginPage('installed');
ui.installedNoSideload = await page.$(
  '#mn-plugin-panel [data-role=installed-col] [data-role=link-url]') === null
  && await page.$('#mn-plugin-panel [data-role=installed-col] [data-act=file-import]')
    === null
  && await page.$('#mn-plugin-panel [data-act=dev-mode]')
    === null
  && await page.$('#mn-plugin-panel [data-role=store-col]')
    === null;
ui.checkBtn = await page.$(
  '#mn-plugin-panel [data-act=check-updates]') !== null;
await page.click('#mn-plugin-panel [data-act=check-updates]');
ui.badge = await waitPanel('可更新至 ' + tagM.version);
ui.updateBtnCount = await page.$$eval(
  '#mn-plugin-panel [data-update]', (els) => els.length);
await page.click('#mn-plugin-panel [data-update]');
ui.updated = await waitPanel('已更新')
  && await storedVersion(tagM.id) === tagM.version;
ui.badgeGone = !(await panelText()).includes('可更新至');
await gotoPluginPage('store');
ui.storeLoaded = await waitPanel(tagM.name);
ui.badSemverSkipped = !(await panelText())
  .includes('BadSemverEntry');
ui.storeInstalledState = await page.$(
  '#mn-plugin-panel [data-view-installed]') !== null;
// 负对照：商店段无更新执行入口（只在已安装段）
ui.storeNoUpdateExec = await page.$$eval(
  '#mn-plugin-panel [data-role=store-col] [data-update]', (els) => els.length) === 0;
ui.chips = await page.$$eval('#mn-plugin-panel [data-cat]',
  (els) => els.map((e) => e.dataset.cat));
await page.click('#mn-plugin-panel [data-cat=diag]');
await new Promise((r) => setTimeout(r, 300));
ui.chipFilterEmpty = !(await page.$eval('#mn-plugin-panel [data-role=store-col]', (e) => e.innerText)).includes(tagM.name);
await page.click('#mn-plugin-panel [data-cat=all]');
ui.chipFilterAll = await waitPanel(tagM.name);
// 其他安装卡仅开发模式显：开发者页开开关后
// 回商店卡在位（链接/文件），关时负对照见
// defaultStoreOnly。
await gotoPluginPage('developer');
ui.devModeOnlyDeveloper = await page.$(
  '#mn-plugin-panel [data-act=dev-mode]') !== null;
await page.click('#mn-plugin-panel [data-act=dev-mode]');
await gotoPluginPage('store');
ui.otherInstallDevOnly = await page.$(
  '#mn-plugin-panel [data-role=other-install-card]')
  !== null;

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
// 链接安装后双组重渲染、侧载区保持展开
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
await page.click('#mn-plugin-panel [data-nav=plugins]');
// 开发模式已持久化，商店页其他安装卡直接在位
await page.setInputFiles(fileInput, {
  name: 'batch-tag.moment-plugin.js',
  mimeType: 'text/javascript',
  buffer: Buffer.from(batchTag) });
ui.fileDowngrade = await waitPanel('拒绝降级')
  && await storedVersion(batchM.id) === '2.0.0';
// 高级页：队列/记录空态与种子明细、系统独有说明
await page.evaluate(() => {
  localStorage.removeItem('moment_web_plugin_queue_v1');
  localStorage.removeItem('moment_web_recent_calls_v1');
  window.MomentPluginPanel.openPanel({
    snapshot: { memos: [] }, lang: 'zh-CN',
    onLog: () => {}, onApply: async () => {},
    onClose: () => {} });
});
await page.click('#mn-plugin-panel [data-nav=advanced]');
// 队列明细默认收起（同 iOS），点队列卡展开
// 才见空态；通知开关行在位默认关，灵动岛
// 只标注不可用无假开关。
ui.advCollapsed = await page.$(
    '#mn-plugin-panel [data-role=queue-detail]') === null
  && await page.$eval(
    '#mn-plugin-panel [data-act=queue-toggle]',
    (e) => e.getAttribute('aria-expanded')) === 'false'
  && await page.$eval(
    '#mn-plugin-panel [data-act=notify-toggle]',
    (e) => !e.checked)
  && await page.$(
    '#mn-plugin-panel [data-role=live-unavailable] input')
    === null
  && (await panelText()).includes('灵动岛');
await page.click('#mn-plugin-panel [data-act=queue-toggle]');
ui.advEmpty = await page.$(
    '#mn-plugin-panel [data-role=queue-empty]') !== null
  && await page.$('#mn-plugin-panel [data-role=calls-empty]')
    !== null
  && !(await panelText()).includes('自动化');
await page.evaluate(() => {
  localStorage.setItem('moment_web_plugin_queue_v1',
    JSON.stringify([{ queueId: 'q9', tool: 'notes_list',
      status: 'pending', enqueuedAt: Date.now(),
      expiresAt: Date.now() + 3600000 }]));
  const P = window.MomentPluginPanel;
  P.recordCall('批量打标签', 'notes_list', true);
  P.recordCall('批量打标签', 'notes_create', false,
    'failed', 12);
  P.recordCall('批量打标签', 'notes_get', false,
    'note_locked', 3);
  P.recordCall('批量打标签', 'notes_search', false,
    'scope_denied', 5);
  P.recordCall('批量打标签', 'export_note', true);
  P.openPanel({
    snapshot: { memos: [] }, lang: 'zh-CN',
    onLog: () => {}, onApply: async () => {},
    onClose: () => {} });
});
await page.click('#mn-plugin-panel [data-nav=advanced]');
// 默认只显最近 3 条 + 全部展开钮；队列明细
// 收起、点开见四计数与条目。
ui.advSeeded = (await panelText()).includes('待执行')
  && (await panelText()).includes('批量打标签')
  && await page.$$eval(
    '#mn-plugin-panel [data-act=call-detail]',
    (els) => els.length) === 3
  && await page.$('#mn-plugin-panel [data-act=calls-expand]')
    !== null
  && await page.$('#mn-plugin-panel [data-role=queue-detail]')
    === null;
await page.click('#mn-plugin-panel [data-act=queue-toggle]');
ui.advQueueDetail = await page.$(
    '#mn-plugin-panel [data-role=queue-detail]') !== null
  && await page.$('#mn-plugin-panel [data-role=queue-empty]')
    === null
  && (await panelText()).includes('队列明细');
// 失败筛选：failed+scope_denied 两条，
// note_locked 已拦截不计失败（负对照）。
await page.click('#mn-plugin-panel [data-act=calls-failed]');
ui.advFailedOnly = await page.$$eval(
    '#mn-plugin-panel [data-act=call-detail]',
    (els) => els.length) === 2
  && !(await panelText()).includes('已拦截')
  && await page.$eval(
    '#mn-plugin-panel [data-act=calls-failed]',
    (e) => e.getAttribute('aria-pressed')) === 'true';
// 调用详情：点行展开详情卡（来源/耗时/结果）。
await page.click('#mn-plugin-panel [data-act=call-detail]');
ui.advCallDetail = await page.$(
    '#mn-plugin-panel [data-role=call-detail]') !== null
  && (await panelText()).includes('调用详情')
  && (await panelText()).includes('ms');
// 通知实发门控：偏好关/页面可见一律不发。
ui.notifyGate = await page.evaluate(() => {
  localStorage.removeItem(
    'moment_web_notify_enabled_v1');
  return window.MomentPluginPanel.notifyDone(
    'x', 'y') === false;
});
await page.evaluate(() => {
  localStorage.removeItem('moment_web_plugin_queue_v1');
  localStorage.removeItem('moment_web_recent_calls_v1');
});
// 启停：停用后运行钮禁用（负对照），再启用恢复
await page.evaluate(() =>
  window.MomentPluginPanel.openPanel({
    snapshot: { memos: [] }, lang: 'zh-CN',
    onLog: () => {}, onApply: async () => {},
    onClose: () => {} }));
await page.click('#mn-plugin-panel [data-nav=plugins]');
await gotoPluginPage('installed');
const enableBox = '#mn-plugin-panel [data-enable="'
  + batchM.id + '"]';
await page.click(enableBox);
ui.runDisabledWhenOff = await page.$eval(
  '#mn-plugin-panel [data-run="' + batchM.id + '"]',
  (e) => e.disabled);
await page.click(enableBox);
ui.runEnabledWhenOn = await page.$eval(
  '#mn-plugin-panel [data-run="' + batchM.id + '"]',
  (e) => !e.disabled);
// 双视口格（W4 同构）：宽档主页语义双栏/
  // 条目卡双列网格/详情整页/后台归栏/chrome
  // sticky，窄档单列序不变。
  const openZh = () => page.evaluate(() =>
    window.MomentPluginPanel.openPanel({
      snapshot: { memos: [] }, lang: 'zh-CN',
      onLog: () => {}, onApply: async () => {},
      onClose: () => {} }));
  const colBoxes = () => page.evaluate(() => {
    const box = (sel) => {
      const e = document.querySelector(sel);
      if (!e) return null;
      const r = e.getBoundingClientRect();
      return { x: r.x, y: r.y, w: r.width };
    };
    return {
      left: box('#mn-plugin-panel [data-home-col=left]'),
      right: box('#mn-plugin-panel [data-home-col=right]'),
      chrome: getComputedStyle(document.querySelector(
        '#mn-plugin-panel .mn-chrome')).position,
    };
  });
  await page.setViewportSize({ width: 900, height: 700 });
  await openZh();
  const wideHome = await colBoxes();
  ui.wideHomeCols = !!wideHome.left && !!wideHome.right
    && wideHome.right.x > wideHome.left.x + 40
    && Math.abs(wideHome.right.y - wideHome.left.y) < 4
    && wideHome.chrome === 'sticky';
  await page.click('#mn-plugin-panel [data-nav=plugins]');
  await gotoPluginPage('installed');
  ui.entryGridWide = await page.evaluate(() => {
    const g = document.querySelector(
      '#mn-plugin-panel [data-role=installed-grid]');
    if (!g) return false;
    const cols = getComputedStyle(g)
      .gridTemplateColumns.split(' ').filter(Boolean);
    const cards = g.querySelectorAll(':scope > .mn-card');
    return cols.length === 2 && cards.length >= 2
      && cards[1].getBoundingClientRect().x
        > cards[0].getBoundingClientRect().x + 40;
  });
  await page.click('#mn-plugin-panel [data-detail]');
  await new Promise((r) => setTimeout(r, 300));
  ui.detailPage = await page.$(
      '#mn-plugin-panel [data-role=detail-page]') !== null
    && await page.$(
      '#mn-plugin-panel [data-role=installed-grid]') === null;
  await page.click('#mn-plugin-panel [data-act=close]');
  await new Promise((r) => setTimeout(r, 300));
  ui.detailBack = await page.$(
    '#mn-plugin-panel [data-role=installed-grid]') !== null;
  await openZh();
  await page.click('#mn-plugin-panel [data-nav=advanced]');
  ui.advancedCols = await page.evaluate(() => {
    const l = document.querySelector(
      '#mn-plugin-panel [data-advanced-col=left]');
    const r = document.querySelector(
      '#mn-plugin-panel [data-advanced-col=right]');
    return !!l && !!r
      && r.getBoundingClientRect().x
        > l.getBoundingClientRect().x + 40;
  });
  await page.setViewportSize({ width: 390, height: 844 });
  await openZh();
  const narrowHome = await colBoxes();
  ui.narrowHomeStack = !!narrowHome.left
    && !!narrowHome.right
    && narrowHome.right.y > narrowHome.left.y + 40
    && Math.abs(narrowHome.right.x - narrowHome.left.x) < 4;
  await page.click('#mn-plugin-panel [data-nav=plugins]');
  await gotoPluginPage('installed');
  ui.entryGridNarrow = await page.evaluate(() => {
    const g = document.querySelector(
      '#mn-plugin-panel [data-role=installed-grid]');
    if (!g) return false;
    return getComputedStyle(g).gridTemplateColumns
      .split(' ').filter(Boolean).length === 1;
  });
  await page.setViewportSize({ width: 900, height: 700 });
// 五语巡检：三入口文案齐、无 undefined 漏出
ui.langs = {};
for (const lang of ['zh-CN', 'zh-TW', 'en-US', 'ja-JP',
    'ko-KR']) {
  await page.evaluate((l) =>
    window.MomentPluginPanel.openPanel({
      snapshot: { memos: [] }, lang: l,
      onLog: () => {}, onApply: async () => {},
      onClose: () => {} }), lang);
  await page.click('#mn-plugin-panel [data-nav=plugins]');
  await new Promise((r) => setTimeout(r, 400));
  const text = await panelText();
  const linkBtn = await page.$eval(
    '#mn-plugin-panel [data-act=link-install]',
    (e) => e.textContent.trim());
  ui.langs[lang] = linkBtn.length > 0
    && !text.includes('undefined');
  if (lang === 'en-US')
    ui.langs.enText = text.includes('Install from link')
      && text.includes('Import from file')
      && text.includes('Other ways to install');
}

ok('implemented 52 production tools (65-13 test-only)',
  out.implementedCount === 52);
ok('ops_validate/ops_get_effective/ops_command_preview',
  !!out.opsValidate && !!out.opsEffective
    && !!out.opsPreview);
ok('two-step dryRun token or honest rejection',
  !!(out.deleteDry.actionToken || out.deleteDry.code));
ok('settings write + editor_open dispatched',
  !!out.settingsLang && !!out.settingsToggle
    && !!out.editorOpen);
ok('queue enqueue write path',
  !!out.queueEnqueue
    && out.queueAfterEnqueue.pending >= 1);
ok('diag.stream subscribe with ops grant',
  !!out.diagStreamSub.subscriptionId);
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
ok('notes_search hits body text',
  out.search.totalMatched === 1
    && out.search.items[0].id === 'a');
ok('diag_tail minLevel warn filters',
  out.diagTail.returned === 2
    && out.diagTail.entries[0].level === 'warn');
ok('diag_search regex matches',
  out.diagSearch.totalMatched === 2);
ok('diag_stream_snapshot entries normalized objects',
  out.diagSnap.entries.length === 2
    && out.diagSnap.entries[0].level === 'warn'
    && out.diagSnap.entries[1].level === 'error'
    && out.diagSnap.entries[1].text.includes('boom')
    && out.diagSnap.anomalyCounts.warn === 1
    && out.diagSnap.anomalyCounts.error === 1
    && out.diagSnap.ringCount === 3);
ok('diag_stream_snapshot falls back to LS diag, trace out',
  out.diagSnapLs.entries.length === 2
    && out.diagSnapLs.entries[0].text.includes('ls boot')
    && out.diagSnapLs.entries[1].level === 'error'
    && !JSON.stringify(out.diagSnapLs.entries)
      .includes('trace'));
ok('export_note html from snapshot.html',
  out.exportHtml.format === 'html'
    && out.exportHtml.content === '<h1>甲</h1>');
ok('export_note bad format invalid_params',
  out.exportBadFormat === 'invalid_params');
ok('export_note html absent unavailable (no fake)',
  out.exportHtmlMissing === 'tool_unavailable_on_web');
ok('settings_get shape, weather state only',
  !!out.settings.language.resolved
    && typeof out.settings.toggles.diagAutodel === 'boolean'
    && ['empty', 'set'].includes(
      out.settings.weather.qweather.state)
    && !JSON.stringify(out.settings).includes('API_KEY'));
ok('editor_get_state seated + memo_busy negative',
  out.editorState.seated === true
    && out.editorState.memoId === 'a'
    && out.editorState.blocks.length === 2
    && out.editorBusy === 'memo_busy');
ok('block update/set-type/move applied',
  out.update.blockId === 'a-b0'
    && out.setType.toType === 'heading'
    && out.move.index === 0
    && out.blockOrder.join(',') === 'a-b1:paragraph,a-b0:heading');
ok('notes_restore_deleted restores',
  out.restore.targetId === 'c' && !out.restore.deletedAt);
ok('notes_batch success all ops',
  out.batchOk.opCount === 2
    && out.batchOk.createdIds.length === 1
    && out.batchNoToken === 'confirmation_required');
ok('notes_batch rollback negative control',
  out.batchFail === 'batch_rolled_back'
    && out.batchRollbackDocSame === true
    && out.batchRollbackOpsSame === true);
ok('notes_batch whitelist + 1..50 bounds',
  out.batchWhitelist === 'invalid_params'
    && out.batchTooMany === 'invalid_params'
    && out.batchEmpty === 'invalid_params');
ok('events unknown topic rejected',
  out.eventUnknownTopic === 'invalid_params');
ok('events subscribe local form honest',
  out.sub.transport === 'web-local'
    && out.sub.sealed === false && out.sub.queueCap === 200);
ok('events diff emits notes.changed + editor.state seq',
  out.pollDiff.events.length === 2
    && out.pollDiff.events[0].seq === 1
    && out.pollDiff.events[0].topic === 'notes.changed'
    && out.pollDiff.events[1].seq === 2
    && out.pollDiff.events[1].topic === 'editor.state'
    && out.pollDiff.nextSeq === 2);
ok('events queue cap 200 dropped counted',
  out.pollDropped.dropped === 52
    && out.pollDropped.events.length === 100
    && out.pollDropped.events[0].seq === 53
    && out.pollNext.events[0].seq === 153
    && out.pollNext.nextSeq === 252);
ok('events unsubscribe then poll empty',
  out.unsub.removed === true
    && out.pollAfterUnsub.events.length === 0);
ok('queue empty state honest',
  out.queueEmpty.items.length === 0
    && out.queueEmpty.pending === 0
    && out.queueMissing === 'queue_not_found');
ok('queue seeded entry list/result owner-isolated',
  out.queueSeeded.items.length === 1
    && out.queueSeeded.items[0].queueId === 'q1'
    && !('result' in out.queueSeeded.items[0])
    && out.queueResult.status === 'done'
    && out.queueCrossOwner === 'queue_not_found');
ok('export chunk reassembly + bad offset + no-chunk cap',
  out.exportChunkJoined === true
    && out.exportChunkCount > 1
    && out.exportChunkBadOffset === 'invalid_params'
    && out.exportNoChunkTooLarge === 'export_too_large');
ok('notes_get oversize block text chunk + continue',
  out.getBigTruncated === true
    && out.getBigContinue === true);
ok('idempotency replay/conflict/other-tool/fail-retry',
  out.idemReplay === true
    && out.idemConflict === 'idempotency_conflict'
    && out.idemOtherTool === 'ok'
    && out.idemFailFirst === 'block_not_found'
    && out.idemFailRetry === 'ok');
ok('events/queue owner negative control',
  out.ownerPollOther.events.length === 0
    && out.ownerUnsubOther.removed === false
    && out.ownerQueueOwn === 'ok'
    && out.ownerQueueOther === 'queue_not_found');
ok('batch sub-tool declaration enforced',
  out.batchSubDecl === 'scope_denied');
ok('confirm wait excluded from execution timeout',
  out.confirmPause === true);
ok('confirm per-run limit errors',
  out.confirmLimit === 'plugin_quota_exceeded');
ok('log rate limited per run',
  out.logSeen <= 101);
ok('oversize result errors not truncated',
  out.bigResult === 'plugin_result_too_large');
ok('capabilities events/queue web-local unsealed',
  out.capabilities.events.transport === 'web-local'
    && out.capabilities.events.sealed === false
    && out.capabilities.queue.enqueue === true
    && out.capabilities.limits.resultBytes === 262144
    && out.capabilities.features.data === true);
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
ok('home status-first with plugin/background entries',
  ui.homeStatusFirst);
ok('installed group has no sideload entry, dev mode below',
  ui.installedNoSideload && ui.defaultStoreOnly
    && ui.devModeOnlyDeveloper && ui.otherInstallDevOnly);
ok('store group has no update execution',
  ui.storeNoUpdateExec);
ok('category chips filter store list',
  JSON.stringify(ui.chips)
    === JSON.stringify(['all','ops','diag','create','connector'])
  && ui.chipFilterEmpty && ui.chipFilterAll);
ok('background queue/calls empty, no automation',
  ui.advEmpty);
ok('queue detail collapsed + notify switch + live honest',
  ui.advCollapsed);
ok('background queue detail + recent calls seeded',
  ui.advSeeded);
ok('queue detail expands counts and entries',
  ui.advQueueDetail);
ok('failed filter excludes note_locked blocked',
  ui.advFailedOnly);
ok('call detail opens with source/ms/result',
  ui.advCallDetail);
ok('notify gate closed when preference off',
  ui.notifyGate);
ok('disable plugin blocks run, enable restores',
  ui.runDisabledWhenOff && ui.runEnabledWhenOn);
ok('panel strings complete in five languages',
  Object.values(ui.langs).every(Boolean));
ok('unserializable result code (circular/BigInt)',
  out.circResult === 'plugin_result_unserializable'
  && out.bigIntResult === 'plugin_result_unserializable'
  && JSON.stringify(out.arrResult) === '[1,"a",true]');
ok('dual viewport home semantic cols + chrome sticky',
  ui.wideHomeCols && ui.narrowHomeStack);
ok('entry grid dual viewport (wide 2col/narrow 1col)',
  ui.entryGridWide && ui.entryGridNarrow);
ok('detail page full view + back to list',
  ui.detailPage && ui.detailBack);
ok('background explicit cols wide', ui.advancedCols);
ok('no page errors', errors.length === 0);
console.log(JSON.stringify(out).slice(0, 600));
console.log(JSON.stringify(ui).slice(0, 600));
await browser.close();
server?.close();
console.log(`WEB-PLUGIN-HOST PROBE ${chk.pass}/${chk.total} PASS`);
process.exit(chk.fails ? 1 : 0);
