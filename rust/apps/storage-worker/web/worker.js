// Mynote 存储 Worker 分发层（SQLite 接入阶段二）。
// OPFS 同步访问句柄只存在于 Dedicated Worker，SQLite 必须
// 住在这里；主线程（apps/web/src/persist.rs）与演练台
// （index.html）都只经 postMessage RPC 调用：
//   请求 {id, cmd, payload} → 响应 {id, ok, result|error}
// result 为 JSON 字符串（rpc 导出回字符串，保数字/哈希
// 等大整数以字符串形态过桥不丢精度），本层解析回对象。
//
// 预 init+预载（fix_web_boot_under_3s）：外壳预热脚本
// spawn 本 Worker 后立即发 {cmd:'preinit', payload:{pool}}
// （pool 取 localStorage moment_pool_v1 存量值，与主线程
// resolve_pool_id 的存量分支同值同判据；无存量值不预
// init、主线程解析后照常 init）。此前预热只并行编译
// Worker wasm，SAHPool install/开库/load_all 全等主
// wasm 编译完、App 挂载后才串行起跑（真机开屏尾段）。
// 现预 init 在解析期即 install+开库，ready 后顺带预载
// migration_status+load_all 并缓存回复：主线程同 pool
// 的 init/status/load_all 直接取缓存（init 回复为预
// init 原回复，renormalize/renamed 字段不丢）。缓存
// 失效单点：任一写命令（save_*/migrate/import_*/
// bench_import_zip）落地即清 status/load_all 缓存，
// 其后读命令回源真读——持有者真值快照（truth_
// snapshot 走 load_all）不吃陈旧缓存。preinit 失败
// 不冒充：occupied/unavailable 原回复照常回主线程首
// 个 init（与主线程此刻 init 同判读，wait_ready 重试
// 轮换新 Worker、不在本 Worker 重装——WebKit 同
// Worker 重装自占用面不入），协议抛错则主线程 init
// 回源真跑。
import init, { rpc } from './pkg/moment_storage_worker.js';

const ready = (async () => {
  await init(new URL('./pkg/moment_storage_worker_bg.wasm', import.meta.url));
})();

const WRITE_CMDS = new Set([
  'save_sync', 'save_memo', 'save_manifest',
  'migrate', 'import_library', 'bench_import_zip',
]);

async function run(cmd, payload) {
  await ready;
  const out = await rpc(cmd, payload || {});
  return JSON.parse(out);
}

// 预 init 状态：{pool, promise<{init,status,loadAll}|{error}>}。
// status/loadAll 缓存随写命令失效（置 null 回源）。
let preinit = null;

function startPreinit(pool) {
  if (preinit) return;
  const promise = (async () => {
    try {
      const initReply = await run('init', { pool });
      let status = null;
      let loadAll = null;
      if (initReply && initReply.status === 'ready') {
        status = await run('migration_status', {});
        loadAll = await run('load_all', {});
      }
      return { init: initReply, status, loadAll };
    } catch (err) {
      return { error: String((err && err.message) || err) };
    }
  })();
  preinit = { pool, promise };
}

self.onmessage = async (e) => {
  const { id, cmd, payload } = e.data || {};
  try {
    if (cmd === 'preinit') {
      const pool = payload && payload.pool;
      if (typeof pool === 'string' && pool) startPreinit(pool);
      return;
    }
    if (WRITE_CMDS.has(cmd) && preinit) {
      // 写落地清预载缓存（在途预载 promise 完成后回填
      // 的 status/loadAll 亦须失效：promise 结果对象与
      // 此处同引用，置 null 后消费面只认 null 回源）。
      const p = preinit;
      p.promise.then((r) => { if (r) { r.status = null; r.loadAll = null; } });
    }
    if (preinit && (cmd === 'init' || cmd === 'migration_status' || cmd === 'load_all')) {
      const r = await preinit.promise;
      if (r && !r.error) {
        if (cmd === 'init' && payload && payload.pool === preinit.pool) {
          self.postMessage({ id, ok: true, result: { ...r.init, preloaded: true } });
          return;
        }
        if (cmd === 'migration_status' && r.status) {
          self.postMessage({ id, ok: true, result: r.status });
          return;
        }
        if (cmd === 'load_all' && r.loadAll) {
          self.postMessage({ id, ok: true, result: r.loadAll });
          return;
        }
      }
      // 预载未覆盖（pool 不符/失败抛错/缓存已失效）：
      // 回源真跑，与预 init 前行为逐字一致。
    }
    const result = await run(cmd, payload);
    self.postMessage({ id, ok: true, result });
  } catch (err) {
    self.postMessage({ id, ok: false, error: String((err && err.message) || err) });
  }
};
