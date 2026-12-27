// Mynote Rust Web Service Worker（对齐原版 sw.js 的离线能力）
// 版本号由 build.sh 用 wasm md5 戳入，部署即换缓存代。
const VERSION = '__VERSION__';
const CACHE = 'moment-' + VERSION;
// CORE 只留小件（2026-12-23 无痕冷启慢根治）：双 wasm
// （gz 合计约 2.6MB）此前随 install addAll 与页面自身
// 下载重复争抢——易失上下文 HTTP 缓存不共享/不保留，
// force-cache 亦不去重（WebKit 探针实测主 wasm 三下、
// 存储 wasm 两下，首启 26s）；更新代 install 同理拖慢
// 首刷接管。双 wasm 移 BIG，页面 boot ready 后 idle
// 发 PRECACHE_BIG 消息后台预缓存（见外壳脚本），首启
// 带宽全给页面自身单路下载；未及预缓存即关页时下启
// cacheFirst 运行时回填，离线完整性至多延一启。
const CORE = [
  './',
  './index.html',
  './moment-web.js',
  './manifest.json',
  './storage-worker/worker.js',
  './storage-worker/pkg/moment_storage_worker.js',
];
// 图标与语言包同理非启动关键（zh-CN 内嵌保底、其余选中
// 才下载且 localStorage 缓存；图标仅安装/收藏面消费），
// gz 合计约 0.28MB 随 install 争抢首启带宽，一并延后。
const BIG = [
  './editor-asset.__GEN__.js',
  './moment-web_bg.wasm',
  './storage-worker/pkg/moment_storage_worker_bg.wasm',
  './icon-192.png',
  './icon-512.png',
  './lang/zh-CN.json',
  './lang/zh-TW.json',
  './lang/en-US.json',
  './lang/ja-JP.json',
  './lang/ko-KR.json',
];

// BIG 预缓存单点：逐件 fetch+put（单件失败不拖垮整批），
// 主 wasm 缺席才算失败——更新代激活门只认它（见 install）。
// 已缓存条目跳过（addAll 会回源校验、慢链路白付一轮）。
let precacheCtl = null;
function precacheBig() {
  const ctl = new AbortController();
  precacheCtl = ctl;
  return caches.open(CACHE).then(async (c) => {
    let wasmOk = false;
    await Promise.all(BIG.map(async (u) => {
      const hit = await c.match(u, { ignoreSearch: true });
      if (hit) { if (u.endsWith('_bg.wasm') && u.indexOf('storage') < 0) wasmOk = true; return; }
      try {
        const r = await fetch(u, { signal: ctl.signal });
        if (r.ok) {
          await c.put(u, r);
          if (u.endsWith('_bg.wasm') && u.indexOf('storage') < 0) wasmOk = true;
        }
      } catch (err) { /* 单件失败留运行时回填 */ }
    }));
    return wasmOk;
  }).finally(() => { if (precacheCtl === ctl) precacheCtl = null; });
}

self.addEventListener('install', (e) => {
  e.waitUntil((async () => {
    const c = await caches.open(CACHE);
    await c.addAll(CORE);
    // 更新代 install 先预缓存 BIG 再激活（2026-12-26 内置
    // 浏览器换代首屏 45s+ 定因）：旧口径更新代只装 CORE
    // 即 skipWaiting 激活，页面点更新/刷新后新指纹 wasm
    // 不在任何缓存、落启动关键路径——真机到 pages.dev
    // 约 37KB/s、主 wasm wire 1.15MB 即约 31s 启动屏，
    // 救援条 8s 误报、点修复删缓存再全量重下。更新代
    // install 期间旧 SW 继续供旧版（导航/资产全缓存命中），
    // BIG 落盘后才激活出更新提示，刷新即缓存命中秒进。
    // 首装无旧代：页面自身单路下载中，install 只装 CORE
    // 不争抢（BIG 由 boot ready 后 PRECACHE_BIG 延后）。
    // 主 wasm 预缓存失败则 install 失败、旧代继续供页，
    // 下启重试更新，不把半成品代推上激活位。
    const ks = await caches.keys();
    const isUpdate = ks.some((k) => k.indexOf('moment-') === 0
      && k !== CACHE && k !== 'moment-runtime');
    if (isUpdate && !(await precacheBig())) {
      throw new Error('update precache: main wasm missing');
    }
    // skipWaiting 不 await：其 promise 在激活完成才 resolve，
    // 串进 install waitUntil 会把安装完成与激活互锁（激活
    // 须等安装完成）；只置跳过等待标记、激活随后自走。
    self.skipWaiting();
  })());
});

// 更新提示「点击更新」先发此消息令 waiting 代激活、
// 页面等 controllerchange 后再 reload（fix_web_e2e_sw_
// update_layout）：install 期 skipWaiting 在有受控
// Dedicated Worker（存储 Worker）等客户端时可能停在
// waiting，此时直接 reload 的导航会与激活交接互等
// （云浏览器实测约 2 分钟无响应、关标签才恢复；
// 本机探针复现导航 30s+ 不完成）。消息激活是标准
// 接管链，激活完成 claim 后 controllerchange 必达。
self.addEventListener('message', (e) => {
  if (e.data && e.data.type === 'SKIP_WAITING') self.skipWaiting();
  if (e.data && e.data.type === 'PRECACHE_ABORT' && precacheCtl) {
    precacheCtl.abort();
  }
  // 大资产后台预缓存：页面 boot ready 后 idle 发来。
  // 不 waitUntil（2026-12-27 定因）：消息事件 pending
  // 期间新代激活被扣（Try Activate 认旧代事件落零），
  // 慢链路预缓存分钟级即点击更新原标签重载长时无响
  // 应。预缓存是机会性卫生（更新代 install 内预缓存
  // 才是激活门、waitUntil 保活不变），浮动执行被回收
  // 则下启重试/运行时回填，不扣生命周期。
  if (e.data && e.data.type === 'PRECACHE_BIG') {
    precacheBig().catch(() => {});
    retireOldGens();
  }
});

// 旧代退役（activate 保留上一缓存代供旧页指纹资产懒加载，部署已换
// 文件、删光会 404；只删比上一代更旧的代）。退役是卫生
// 不是正确性：外壳与未指纹件认本代优先匹配（见
// matchOwnFirst），陈代在场不串代。故退役不进 activate
// waitUntil——激活期导航被浏览器扣到 waitUntil 落定，
// 大缓存删除串进关键路径即点击更新/手动刷新原标签长时
// 无响应（2026-12-27 本地复现激活期重载扣住、云端两次
// 原标签读取失败同型）。activate 只 claim，退役浮动执行
// 并在 PRECACHE_BIG idle 时机补扫，未删完下次激活重试。
function retireOldGens() {
  return caches.keys().then((ks) => {
    const gens = ks.filter((k) => k.indexOf('moment-') === 0
      && k !== CACHE && k !== 'moment-runtime');
    const keep = gens.length ? gens[gens.length - 1] : null;
    return Promise.all(
      gens.filter((k) => k !== keep).map((k) => caches.delete(k))
    );
  }).catch(() => {});
}

self.addEventListener('activate', (e) => {
  e.waitUntil(self.clients.claim());
  retireOldGens();
});

// 导航/枢轴网络优先的等待上限（fix_web_boot_perf）：
// 热启动此前无界等 index 回源——pages.dev 链路挂起时
// 缓存里明明有整包也卡在开屏前。超时即回缓存供本启，
// 回源在后台继续并更新缓存（新版感知仍走 sw.js 更新
// 检查 + 提示条，语义不变）；无缓存时继续等网络。
// 300ms（fix_web_boot_under_3s）：1000ms 竞速在慢链路
// 下每启白等近 1s 才回缓存（fir 真机 6s+ 的一段）；
// 快链路 300ms 内回源仍拿新 index，慢链路回缓存本启、
// 后台回源更新缓存下启生效，更新提示链不变。

// 本代优先匹配（2026-12-27 横幅/SW 线定因）：caches.match
// 跨代按缓存创建序返回首命中，上一代保留期间未指纹外壳
// （index.html / storage-worker 等同名件）恒先命中上一代
// ——点击更新重载后原标签仍跑上一代外壳、横幅消失冒充已
// 更新，实测壳恒滞后一代（A->B 仍 A、B->C 才 B）。匹配
// 单点收敛：先本代 CACHE，未命中才跨代回落（旧页指纹
// 资产名即内容、跨代命中安全；runtime 缓存同理）。
function matchOwnFirst(req, opts) {
  return caches.open(CACHE)
    .then((c) => c.match(req, opts))
    .then((hit) => hit || caches.match(req, opts));
}

const NAV_TIMEOUT_MS = 300;

self.addEventListener('fetch', (e) => {
  const req = e.request;
  if (req.method !== 'GET') return;
  const url = new URL(req.url);
  if (url.origin !== location.origin) return;
  // 链路测速诊断页（netprobe.html）直通网络：带 np=1
  // 的请求不走缓存优先，否则测的是本地盘不是链路。
  // 产品请求从不带此参，关键路径零影响。
  if (url.searchParams.get('np') === '1') return;
  // 点击更新直达导航（2026-12-27 连升定因）：导航绝不
  // 由行将退役的旧代 respondWith 供体——新代激活与导航
  // 重叠时旧代转 redundant 被终止，respondWith 的响应体
  // 管道（index 约 69KB、超 Mojo 管道容量）中途无人供
  // 体、导航无限 pending（实测：服务器 1ms 已回、旧代
  // fetch(req) 永不 settle；缓存 respondWith 已 settle
  // 128ms 仍不 commit；新代已激活后同导航秒达——与客
  // 户端组合无关、只认激活是否与导航重叠）。__mnupd
  // 导航不拦截、浏览器直走网络取新 index，激活随后自
  // 走接管；离线时回本代缓存壳保应用存活（更新点击的
  // 常规链先等激活再普通重载，见外壳脚本，此为激活被
  // 扣住时的有界兜底路）。
  if (req.mode === 'navigate' && url.searchParams.has('__mnupd')) {
    if (navigator.onLine) return;
    e.respondWith(matchOwnFirst('./index.html'));
    return;
  }
  // 手动刷新同理（同日同机制）：更新代 installing/waiting
  // 在位时入口导航不由旧代 respondWith 供体——刷新与激
  // 活重叠即同型挂死。在线直通网络取新壳（更新已下载、
  // 网络在场为常态），离线仍走下方缓存优先保启动。
  if (req.mode === 'navigate' && navigator.onLine
    && (self.registration.waiting || self.registration.installing)) {
    const scopePath0 = new URL(self.registration.scope).pathname;
    if (url.pathname === scopePath0
      || url.pathname === scopePath0 + 'index.html') return;
  }
  // 指纹资产（build.sh 内容寻址命名 moment-web.<af>.js /
  // moment-web-<af>_bg.wasm）与 bindgen snippets（目录名自带
  // 内容哈希）：名字即内容、永不变旧，走缓存优先——命中零
  // 网络，未命中回源并回填。启动热路径由此脱离网络状态
  // （部署切换由 index.html/sw.js 两个枢轴感知，见下）。
  // 存储 Worker 三件（worker.js/pkg 胶水/pkg wasm）同走
  // 缓存优先（fix_web_boot_perf）：三件与主包同属一个
  // 缓存代（install 预缓存同代落盘、activate 删旧代），
  // 代内内容恒定；此前网络优先令每启串行付三轮回源
  // RTT（慢链路下 wasm 877KB wire 甚至整包重下）才开
  // 得了库。换版由新 SW 预缓存新代三件后整代切换。
  const cacheFirst = /\/moment-web[^/]*[.-][a-f0-9]{10}[^/]*\.(js|wasm)$/.test(url.pathname)
    || /\/editor-asset\.[a-f0-9]{10}\.js$/.test(url.pathname)
    || url.pathname.includes('/snippets/')
    || url.pathname.includes('/storage-worker/');
  if (cacheFirst) {
    e.respondWith(
      matchOwnFirst(req, { ignoreSearch: true }).then((hit) => hit || fetch(req).then((r) => {
        if (r.ok) {
          const cp = r.clone();
          caches.open(CACHE).then((c) => c.put(req, cp));
        }
        return r;
      }))
    );
    return;
  }
  // 导航与枢轴文件（html/未指纹 js/wasm）走网络优先，保证
  // 部署即时生效；断网时回缓存。语言包/图标等走 SWR。
  const networkFirst = req.mode === 'navigate'
    || url.pathname.endsWith('.js')
    || url.pathname.endsWith('.wasm')
    || url.pathname.endsWith('.html');
  if (networkFirst) {
    const netCtl = new AbortController();
    const netTimer = setTimeout(() => netCtl.abort(), 15000);
    const net = fetch(req, { signal: netCtl.signal }).then((r) => {
      if (r.ok) {
        const cp = r.clone();
        caches.open(CACHE).then((c) => c.put(req, cp));
      }
      return r;
    }).finally(() => clearTimeout(netTimer));
    // 后台回源保活：超时回缓存后 fetch 仍须跑完更新缓存。
    e.waitUntil(net.catch(() => {}));
    // 导航缓存优先（冷启压 3s，B 态 SW 已装）：缓存代
    // index 与同代指纹资产自洽，命中即供本启、回源在
    // 后台更新缓存下启生效，省 300ms 竞速白等与回源
    // 抢带宽；新版感知走 sw.js 更新检查+提示条（不变），
    // 无缓存（首装）仍等网络。枢轴子资源保留竞速。
    // 入口限定（fix_web_live_2red）：index 回退只供应用
    // 入口导航（scope 根 / index.html，query 不计）——
    // 任意路径导航都回 index 会吞掉同源其他页面（探针
    // 暂存页 __stage.html 永不执行、OPFS 失败面注入失效
    // 致 storage_mode S1 定案行缺席）；非入口导航走网络
    // 优先竞速、只认精确缓存命中，不回退 index。
    const scopePath = new URL(self.registration.scope).pathname;
    const isEntry = url.pathname === scopePath
      || url.pathname === scopePath + 'index.html';
    if (req.mode === 'navigate' && isEntry) {
      e.respondWith(
        matchOwnFirst(req, { ignoreSearch: true })
          .then((hit) => hit || matchOwnFirst('./index.html'))
          .then((hit) => hit || net)
          .catch(() => net)
      );
      return;
    }
    e.respondWith(
      Promise.race([
        net,
        new Promise((resolve) => setTimeout(resolve, NAV_TIMEOUT_MS))
          .then(() => matchOwnFirst(req, { ignoreSearch: true }))
          .then((hit) => hit || net),
      ]).catch(() => matchOwnFirst(req, { ignoreSearch: true })
        .then((hit) => hit || (isEntry ? matchOwnFirst('./index.html') : net)))
    );
    return;
  }
  e.respondWith(
    matchOwnFirst(req, { ignoreSearch: true }).then((hit) => {
      const net = fetch(req).then((r) => {
        if (r.ok) {
          const cp = r.clone();
          caches.open(CACHE).then((c) => c.put(req, cp));
        }
        return r;
      }).catch(() => hit);
      return hit || net;
    })
  );
});
