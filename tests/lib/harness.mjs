// 探针共享 harness（infra 批 2026-12-08）：断言计数与
// zip 夹具单源，替代各探针逐字复制的 ok/fails/zipStore。
// 输出形态与原复制版逐字一致（✓ / ✗ FAIL + extra），
// 迁移只换来源不改断言语义。
// infra-harness v2（2026-12-08）：启动/起服/开屏等待样板
// 并入本文件单源（launchBrowser 转出 lib/launch、mobilePage/
// persistentPage/serveDist/serveArg/waitSplash/readDiag/
// waitDiag/diagHas/baseArg/distArg/reportErrors），deploy 档
// 30 支探针迁此；断言仍走 makeChecker（format 含 probe-inline
// 形，done(pass,fail,prefix) 收尾文案逐字由调用方给）。
// 异构批（2026-12-08）：makeChecker(format) 收编存量 ok 形态变体，
// 各 format 输出与原探针逐字一致；pass/total/asserts 同步计数，
// bump() 供无 ok 的手动 failures 计数段（如 safearea 合并段）。
import http from 'node:http';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { exe, launchBrowser } from './launch.mjs';

export { launchBrowser };
export const L = (...a) => console.log(...a);
export const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
export const testsDir = path.dirname(path.dirname(fileURLToPath(import.meta.url)));
export const treeDist = path.join(testsDir, '..', 'rust', 'apps', 'web', 'dist');
export const IPHONE_UA = 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Mobile/15E148 Safari/604.1';

// argv[2]=baseURL（run_all 统一调用）或缺省本地服。
export const baseArg = (def = 'http://localhost:8096/') => process.argv[2] || def;
// 自服务探针 dist：argv[2] 非 http 作 dist 路径，否则树内 dist
// （或调用方给的缺省，如归档 dist）。
export const distArg = (def = treeDist) => path.resolve(
  process.argv[2] && !process.argv[2].startsWith('http') ? process.argv[2] : def);


const FORMATS = {
  // L(cond ? '✓' : '✗ FAIL', name, extra)
  fail: (L, name, cond, extra) => L(cond ? '✓' : '✗ FAIL', name, extra ?? ''),
  // (cond ? '✓ ' : '✗ ') + name + (val !== undefined ? ' = ' + val : '')
  eq: (L, name, cond, val) =>
    L((cond ? '✓ ' : '✗ ') + name + (val !== undefined ? ' = ' + val : '')),
  // (cond ? '✓ ' : '✗ ') + name
  plain: (L, name, cond) => L((cond ? '✓ ' : '✗ ') + name),
  // (cond ? '✓ ' : '✗ ') + name + (detail ? ' — ' + detail : '')
  dash: (L, name, cond, detail) =>
    L((cond ? '✓ ' : '✗ ') + name + (detail ? ' — ' + detail : '')),
  // pass: '  ok' name；fail: '  FAIL' name extra
  okfail: (L, name, cond, extra) =>
    cond ? L('  ok', name) : L('  FAIL', name, extra ?? ''),
  // pass: '  ✓' name；fail: '  ✗' name extra
  check: (L, name, cond, extra) =>
    cond ? L('  ✓', name) : L('  ✗', name, extra ?? ''),
  // console.log((cond ? '✓ ' : '✗ FAIL ') + name, extra)
  music: (L, name, cond, extra) =>
    L((cond ? '✓ ' : '✗ FAIL ') + name, extra ?? ''),
  // console.log((cond ? '✓ ' : '✗ FAIL ') + name + (extra ? '  ' + extra : ''))
  'probe-inline': (L, name, cond, extra) =>
    L((cond ? '✓ ' : '✗ FAIL ') + name + (extra ? '  ' + extra : '')),
};
export function makeChecker(format = 'fail') {
  const render = FORMATS[format];
  if (!render) throw new Error(`unknown checker format: ${format}`);
  let fails = 0;
  let pass = 0;
  let total = 0;
  const L = (...a) => console.log(...a);
  const ok = (name, cond, extra) => {
    total++;
    if (cond) pass++; else fails++;
    render(L, name, cond, extra);
  };
  return {
    ok,
    L,
    get fails() { return fails; },
    get pass() { return pass; },
    get total() { return total; },
    get asserts() { return total; },
    // 手动计数（无 ok 打印的段内 failures += 1 等价物）
    bump(n = 1) { fails += n; total += n; },
    // 收尾：打印 ALL PASS / FAILURES 并以失败数定退出码。
    // label 缺省与原复制版同形；传参保留各探针原收尾文案。
    finish(label) {
      L(fails === 0 ? 'ALL PASS' : (label || `FAILURES: ${fails}`));
      process.exit(fails === 0 ? 0 : 1);
    },
    // 收尾变体：pass/fail 文案逐字由调用方给，prefix 供
    // asserts= 前缀形（infra-harness 迁移探针原 done 形）。
    done(pass, fail, prefix) {
      L((prefix ? prefix(total, fails) : '') + (fails === 0 ? pass : fail(fails)));
      process.exit(fails === 0 ? 0 : 1);
    },
  };
}

const crcTable = (() => {
  const t = [];
  for (let n = 0; n < 256; n++) {
    let c = n;
    for (let k = 0; k < 8; k++) c = c & 1 ? 0xEDB88320 ^ (c >>> 1) : c >>> 1;
    t[n] = c >>> 0;
  }
  return t;
})();
export function crc32(buf) {
  let c = 0xFFFFFFFF;
  for (const b of buf) c = crcTable[(c ^ b) & 0xFF] ^ (c >>> 8);
  return (c ^ 0xFFFFFFFF) >>> 0;
}
// store 法 zip（无压缩）夹具打包，与原复制版逐字节同形。
export function zipStore(files) {
  const enc = new TextEncoder();
  const chunks = [];
  const central = [];
  let offset = 0;
  for (const f of files) {
    const name = enc.encode(f.name);
    const data = typeof f.data === 'string' ? enc.encode(f.data) : f.data;
    const crc = crc32(data);
    const size = data.length;
    const lh = new DataView(new ArrayBuffer(30));
    lh.setUint32(0, 0x04034b50, true);
    lh.setUint16(4, 20, true);
    lh.setUint16(6, 0x0800, true);
    lh.setUint32(14, crc, true);
    lh.setUint32(18, size, true);
    lh.setUint32(22, size, true);
    lh.setUint16(26, name.length, true);
    chunks.push(Buffer.from(lh.buffer), Buffer.from(name), Buffer.from(data));
    const ch = new DataView(new ArrayBuffer(46));
    ch.setUint32(0, 0x02014b50, true);
    ch.setUint16(4, 20, true);
    ch.setUint16(6, 20, true);
    ch.setUint16(8, 0x0800, true);
    ch.setUint32(16, crc, true);
    ch.setUint32(20, size, true);
    ch.setUint32(24, size, true);
    ch.setUint16(28, name.length, true);
    ch.setUint32(42, offset, true);
    central.push(Buffer.from(ch.buffer), Buffer.from(name));
    offset += 30 + name.length + size;
  }
  const cdSize = central.reduce((a, c) => a + c.length, 0);
  const end = new DataView(new ArrayBuffer(22));
  end.setUint32(0, 0x06054b50, true);
  end.setUint16(8, files.length, true);
  end.setUint16(10, files.length, true);
  end.setUint32(12, cdSize, true);
  end.setUint32(16, offset, true);
  return Buffer.concat([...chunks, ...central, Buffer.from(end.buffer)]);
}

// 冒烟收尾行（run_all 判读 ERRORS: none）。
export const reportErrors = (errors) =>
  console.log('ERRORS:', errors.length ? errors.join(' | ') : 'none');

// 移动视口 context+page：init 项 'hint'/'trace' 为原
// addInitScript 预置（提示条抑制/Diag trace 档），或传函数
// 逐字保留；pageerror: 'collect' 收 errors 数组、
// 'log160'/'log200' 打 PAGEERROR 截断行、或传函数。
export async function mobilePage(browser, opts = {}) {
  const ctx = opts.bare
    ? await browser.newContext()
    : await browser.newContext({
      viewport: { width: 393, height: 852 }, hasTouch: true, ...(opts.ctx || {}),
    });
  for (const item of opts.init || []) {
    if (item === 'hint') await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
    else if (item === 'trace') await ctx.addInitScript(() => localStorage.setItem('moment_diag_trace_v1', '1'));
    else await ctx.addInitScript(item);
  }
  const page = await ctx.newPage();
  const errors = [];
  if (opts.pageerror === 'collect') page.on('pageerror', (e) => errors.push(String(e)));
  else if (opts.pageerror === 'log160') page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 160)));
  else if (opts.pageerror === 'log200') page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 200)));
  else if (opts.pageerror) page.on('pageerror', opts.pageerror);
  return { ctx, page, errors };
}

// 持久 profile（杀页/冷启类）：iPhone 视口+UA，深色缺省开
// （recycle 原无 colorScheme 传 dark:false）；chromium 需
// exePath:true 才带本地 exe（storage 原不带、drift 带）。
export async function persistentPage(engine, prefix, opts = {}) {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), prefix));
  // profile 为一次性 scratch：close 后即删（2026-12-28 定因：
  // 只建不删积满 /tmp 512M，WebKit 持久 profile/IDB 写盘失败
  // 致 probe_load_stock boot 全链未落定假红）。启动失败/异常
  // 退出同清，清理登记须在 launch 之前。
  let cleaned = false;
  const cleanup = () => {
    if (cleaned) return;
    cleaned = true;
    try { fs.rmSync(dir, { recursive: true, force: true }); } catch { /* 已删 */ }
  };
  process.once('exit', cleanup);
  let ctx;
  try {
    ctx = await engine.launchPersistentContext(dir, {
      ...(opts.exePath ? { executablePath: exe } : {}),
      ...(opts.args ? { args: opts.args } : {}),
      viewport: { width: 393, height: 852 },
      ...(opts.dark === false ? {} : { colorScheme: 'dark' }),
      hasTouch: true,
      userAgent: IPHONE_UA,
    });
    if (opts.trace) await ctx.addInitScript(() => localStorage.setItem('moment_diag_trace_v1', '1'));
  } catch (e) { cleanup(); throw e; }
  const page = ctx.pages()[0] || (await ctx.newPage());
  const close = ctx.close.bind(ctx);
  ctx.close = async (...a) => { try { return await close(...a); } finally { cleanup(); } };
  return { ctx, page, dir };
}

const MIME = {
  '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm',
  '.json': 'application/json', '.png': 'image/png', '.css': 'text/css',
  '.svg': 'image/svg+xml',
};
// 静态服（自服务探针同构段）：COOP/COEP/CORP + no-store
// （cacheControl:false 保 bridge_kill/kill_inflight 原无此头
// 形）、routes 为种子/暂存页（值=html 串或 ()=>[type,body]
// 逐请求求值，载荷可变）、dist 可传函数逐请求切换
// （idb_split currentDist）。路径穿越/目录/缺失一律 404 nf。
export async function serveDist(opts = {}) {
  const getDist = typeof opts.dist === 'function' ? opts.dist : () => opts.dist || treeDist;
  const server = http.createServer((req, res) => {
    let p = decodeURIComponent(new URL(req.url, 'http://x').pathname);
    res.setHeader('Cross-Origin-Opener-Policy', 'same-origin');
    res.setHeader('Cross-Origin-Embedder-Policy', 'require-corp');
    res.setHeader('Cross-Origin-Resource-Policy', 'same-origin');
    if (opts.cacheControl !== false) res.setHeader('Cache-Control', 'no-store');
    const route = (opts.routes || {})[p];
    if (route !== undefined) {
      const [type, body] = typeof route === 'function' ? route() : ['text/html', route];
      res.writeHead(200, { 'Content-Type': type });
      res.end(body);
      return;
    }
    if (p === '/') p = '/index.html';
    const dist = getDist();
    const fp = path.join(dist, p);
    if (!fp.startsWith(dist) || !fs.existsSync(fp) || fs.statSync(fp).isDirectory()) {
      res.writeHead(404); res.end('nf'); return;
    }
    res.writeHead(200, { 'Content-Type': MIME[path.extname(fp)] || 'application/octet-stream' });
    fs.createReadStream(fp).pipe(res);
  });
  await new Promise((r) => (opts.host
    ? server.listen(opts.port || 0, opts.host, r)
    : server.listen(opts.port || 0, r)));
  const port = server.address().port;
  return { server, port, base: `http://${opts.host || 'localhost'}:${port}/` };
}
// argv[2] http=已起服直用；否则作 dist 自起服（bridge_kill/
// import_merge_gate/kill_inflight 形）。返回 server=null 表直用。
export async function serveArg(opts = {}) {
  const arg = process.argv[2] || '';
  if (arg.startsWith('http')) return { base: arg, server: null, dist: null };
  const dist = path.resolve(arg || opts.defaultDist || treeDist);
  const { server, base } = await serveDist({ ...opts, dist });
  return { base, server, dist };
}

// Diag 落盘读面：数组形缺省；split=load_stock 的非数组
// 按行切分形。waitDiag 轮询 pred(lines) 至超时回末读。
export function readDiag(page, opts = {}) {
  if (opts.split) {
    return page.evaluate(() => localStorage.getItem('moment_diag_v1') || '')
      .then((s) => {
        try { const v = JSON.parse(s); return Array.isArray(v) ? v : String(s).split('\n'); }
        catch { return String(s).split('\n'); }
      }).catch(() => []);
  }
  const p = page.evaluate((raw) => {
    try {
      const v = JSON.parse(localStorage.getItem('moment_diag_v1') || '[]');
      return raw || Array.isArray(v) ? v : [];
    } catch { return []; }
  }, !!opts.raw);
  return opts.noCatch ? p : p.catch(() => []);
}
// 轮询形逐字保原：缺省 while<timeout 先读后睡；
// checkAfter=bridge_kill 形（读→判→超时打 label→睡）。
export async function waitDiag(page, pred, opts = {}) {
  const timeout = opts.timeout ?? 20000;
  const t0 = Date.now();
  let lines = [];
  if (opts.checkAfter) {
    for (;;) {
      lines = await readDiag(page, opts);
      if (pred(lines)) return lines;
      if (Date.now() - t0 > timeout) { L('… waitDiag timeout:', opts.label); return lines; }
      await sleep(opts.step || 1000);
    }
  }
  while (Date.now() - t0 < timeout) {
    lines = (await readDiag(page, opts)).slice(opts.offset || 0);
    if (pred(lines)) return lines;
    await sleep(opts.step || 500);
  }
  return lines;
}
export async function diagHas(page, substr, tries = 24, step = 500) {
  for (let i = 0; i < tries; i++) {
    const lines = await readDiag(page);
    if (lines.some((l) => String(l).includes(substr))) return true;
    await sleep(step);
  }
  return false;
}

// 开屏就绪门三形：anim=等 splash 退场+编辑根动画落定、
// staticEl=连静态覆层、缺省仅 splash。swallow=false 保
// 原无 catch 形（超时判红不吞）。
export function waitSplash(page, opts = {}) {
  const p = page.waitForFunction(
    (o) => {
      if (document.getElementById('mn-splash')) return false;
      if (o.staticEl && document.getElementById('mn-splash-static')) return false;
      if (o.anim) {
        const r = document.querySelector('#editor-root');
        if (r && r.getAnimations().length !== 0) return false;
      }
      return true;
    },
    { anim: !!opts.anim, staticEl: !!opts.staticEl },
    { timeout: opts.timeout ?? 15000, ...(opts.polling === null ? {} : { polling: opts.polling ?? 100 }) },
  );
  return opts.swallow === false ? p : p.catch(() => {});
}

// 导入完成门单源（2026-12-31 Web308 部署回归定责）：
// .backup-toast 在导入进行中（status.importing「正在
// 导入备份…」spinner）与完成（status.imported「已导
// 入：…」）同类名，只等元素存在会在落盘提交前放行，
// 探针随即 goto ?open= 导航卸载页面、在飞导入被中止
// 回滚，库仍是种子 8 篇、深链 miss 落种子列表（新归
// 档隔离复现 5/6，toastAtGoto 恒进度文案；308 的
// PDF/扩展壳不在此路径，时序/负载改了竞态胜负）。
// 完成判据只认成功文案，与产品 toast 语义同源；全仓
// 探针导入等待收敛到此一处，存在性等待由
// verify_rustweb §183 负对照锁禁回潮。
export function waitImportDone(page, timeout = 30000) {
  return page.waitForFunction(
    () => document.querySelector('.backup-toast')?.innerText.includes('已导入'),
    null,
    { timeout },
  );
}
