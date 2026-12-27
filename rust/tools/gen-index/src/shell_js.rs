//! 外壳脚本源（构建期由 moment-gen-index 写入 index.html）。
//! 四段均为 WASM 之前/之外独立工作的外壳逻辑，逐字即现行
//! 行为本体：存储键改名迁移 / SW 注册与更新提示 / 救援层 /
//! 底部槽位协调。运行时形态与旧 index 内联脚本逐字节同。

/// 开屏节奏锚点脚本（opt_web_splash_pacing）：紧跟静态
/// 开屏片段之后同步执行——以 performance.now() 记背板
/// 首帧的解析侧时刻（脚本在片段之后、首帧绘制之前）。
/// 应用挂载后 SplashPage 读此锚：呼吸动画延迟按已过
/// 时长位移（相位接续背板）、驻留门自背板首帧起算，
/// 不再与挂载后的 1500ms 叠加。锚缺失（如旧缓存
/// index）时应用回落挂载起算（改前行为）。
/// refine-lite（fix_web_splash_anim_root）：呼吸承载迁
/// `<svg>` 元素本体后，logo 缩放中心与标语纵移的精确
/// 值随 slice 变换走——静态 CSS 只带参考画幅（竖屏）
/// 精确值，本段在首帧绘制前按 innerWidth/Height 一次
/// 精修背板两件 art（origin 取 slice 映射的 logo 中心
/// CSS px、标语纵移注入动态关键帧 mnSplashBreathTagDyn
/// 并改指其名）。脚本在片段之后同步执行、绘制未发生，
/// 改名重启的动画与原起跑同拍、不可见。应用件由
/// splash.rs fg 脚本同式精修（含 fg 宽视口 k 因子）。
pub const SPLASH_ANCHOR_JS: &str = r#"
  window.__mnSplashT0 = performance.now();
  (function () {
    try {
      var vw = window.innerWidth, vh = window.innerHeight;
      if (!vw || !vh) return;
      var s = Math.max(vw / 1179, vh / 2556);
      var logo = document.querySelector('#mn-splash-static .mn-splash-art-logo');
      if (logo) logo.style.transformOrigin = (vw / 2).toFixed(2) + 'px ' + (vh / 2 + (1113.5 - 1278) * s).toFixed(2) + 'px';
      var tag = document.querySelector('#mn-splash-static .mn-splash-art-tag');
      if (tag) {
        var st = document.createElement('style');
        st.id = 'mn-splash-dyn';
        st.textContent = '@keyframes mnSplashBreathTagDyn { 0% { transform: translateY(0px); animation-timing-function: cubic-bezier(0.4, 0, 0.2, 1); } 46% { transform: translateY(' + (-23.004 * s).toFixed(3) + 'px); animation-timing-function: cubic-bezier(0.4, 0, 0.2, 1); } 100% { transform: translateY(0px); } }';
        document.head.appendChild(st);
        tag.style.animationName = 'mnSplashBreathTagDyn';
      }
    } catch (e) {}
  })();
"#;

pub const MIGRATION_JS: &str = r#"
  // 存储键改名迁移（mynote_* → moment_*，2026-11-26 全仓
  // 改名批 2）：本段须先于其余外壳脚本与应用执行（模块脚本
  // 延迟执行、经典脚本按序先行，故放首个经典脚本位）。规则：
  // 逐键搬运——新键缺失则复制旧值；确认新键有值后才删旧键
  // （新为准、复制失败不删旧）；逐键 try/catch、整体失败
  // 静默（存储不可用时应用自有降级路径），未搬完下次再试。
  (function () {
    try {
      var keys = [];
      for (var i = 0; i < localStorage.length; i++) keys.push(localStorage.key(i));
      for (var j = 0; j < keys.length; j++) {
        var k = keys[j];
        if (!k || k.indexOf('mynote_') !== 0) continue;
        try {
          var nk = 'moment_' + k.slice(7);
          var v = localStorage.getItem(k);
          if (v !== null && localStorage.getItem(nk) === null) {
            localStorage.setItem(nk, v);
          }
          if (v === null || localStorage.getItem(nk) !== null) {
            localStorage.removeItem(k);
          }
        } catch (e) {}
      }
    } catch (e) {}
  })();
"#;

pub const SWUPD_JS: &str = r#"
  // SW 注册 + 新版本提示（外壳脚本，与 Dioxus 应用解耦：
  // 应用 JS 上下文异常时提示仍能独立工作）。
  // 现行 SW 策略是静默更新（install 即 skipWaiting、
  // activate 删旧缓存 + clients.claim、html/js/wasm 网
  // 络优先），已打开页面会一直跑内存中的旧版而用户无
  // 从知晓——本脚本补这个缺口：检测到更新装好（installed
  // 且已有 controller，即更新而非首装）时出底部提示条，
  // 用户点「点击更新」才 location.reload() 到新版，不做
  // 强制自动重载。长开页面靠 visibilitychange 回前台时
  // registration.update() 主动查更新感知新部署。
  // 文案走内联五语字典（按 localStorage moment_lang 选、
  // 缺失回退 zh-CN）：脚本先于应用与语言包加载、且须在
  // 应用起不来时也能出字，故不走语言包键。
  // Diag 留痕：展示/点击先暂存 localStorage 独立键
  // moment_swupd_pending_v1，应用启动时由 diag::init 读
  // 入 Diag 并清除（应用死了也不丢、下次启动补记）。
  (function () {
    try {
      if (location.search.indexOf('__mnupd=') >= 0) {
        history.replaceState(null, '', location.pathname + location.hash);
      }
    } catch (e) {}
    if (!('serviceWorker' in navigator)) return;
    var PENDING_KEY = 'moment_swupd_pending_v1';
    var DISMISS_KEY = 'moment_swupd_dismissed_v1';
    var I18N = {
      'zh-CN': { text: '新版本可用', btn: '点击更新', close: '关闭' },
      'zh-TW': { text: '新版本可用', btn: '點擊更新', close: '關閉' },
      'en-US': { text: 'A new version is available', btn: 'Update now', close: 'Close' },
      'ja-JP': { text: '新しいバージョンがあります', btn: '今すぐ更新', close: '閉じる' },
      'ko-KR': { text: '새 버전을 사용할 수 있습니다', btn: '지금 업데이트', close: '닫기' }
    };
    function strings() {
      var v = null;
      try { v = localStorage.getItem('moment_lang'); } catch (e) {}
      return I18N[v] || I18N['zh-CN'];
    }
    function stage(kind, ver) {
      try {
        var arr = JSON.parse(localStorage.getItem(PENDING_KEY) || '[]');
        if (!Array.isArray(arr)) arr = [];
        arr.push({ e: kind, v: ver || '', t: new Date().toTimeString().slice(0, 8) });
        if (arr.length > 10) arr = arr.slice(arr.length - 10);
        localStorage.setItem(PENDING_KEY, JSON.stringify(arr));
      } catch (e) {}
    }
    // 新代版本号 = sw.js 的 VERSION 戳（与应用读戳同法：
    // 取 sw.js 文本解析），用作「关闭后同版不再弹」的键。
    function fetchVersion() {
      return fetch('./sw.js', { cache: 'no-store' })
        .then(function (r) { return r.text(); })
        .then(function (t) {
          var m = /VERSION = '([^']+)'/.exec(t);
          return m ? m[1] : '';
        })
        .catch(function () { return ''; });
    }
    var shown = false;
    function showPrompt(ver) {
      // 横幅被应用重演移除后 shown 不得永久吞掉下一代提
      // 示（连升同页手动刷新后下一代横幅不现，2026-12-27
      // 探针实测）：在 DOM 才算已示。
      if (shown && document.getElementById('mn-swupd')) return;
      shown = false;
      try {
        if (ver && sessionStorage.getItem('mn_swupd_reloaded') === ver) return;
      } catch (e) {}
      var dismissed = null;
      try { dismissed = localStorage.getItem(DISMISS_KEY); } catch (e) {}
      if (ver && dismissed === ver) return;
      shown = true;
      var s = strings();
      var bar = document.createElement('div');
      bar.id = 'mn-swupd';
      bar.setAttribute('role', 'status');
      var text = document.createElement('span');
      text.className = 'mn-swupd-text';
      text.textContent = s.text;
      var btn = document.createElement('button');
      btn.className = 'mn-swupd-btn';
      btn.textContent = s.btn;
      btn.addEventListener('click', function () {
        stage('clicked', ver);
        // 旧代后台预缓存是 pending 事件、扣住新代激活
        // （Try Activate 认旧代事件落零）：点击即中止，
        // 重载导航不被慢链路预缓存扣住（2026-12-27 定因）。
        try {
          var ctl = navigator.serviceWorker.controller;
          if (ctl) ctl.postMessage({ type: 'PRECACHE_ABORT' });
        } catch (e) {}
        // 接管链（2026-12-27 连升定因整替）：导航与激活
        // 重叠时旧代 respondWith 供体管道随退役终止而挂
        // 死（见 sw.js __mnupd 注），故在线点击走 __mnupd
        // 直通导航（旧代不拦截、浏览器直走网络取新壳，
        // 激活随后自走）；离线直通必落错误页，改先激活
        // 后普通重载认新代缓存壳——激活完成认 registra-
        // tion 真值轮询（active 换代且 activated、无
        // waiting），不认 controllerchange（claim 对已受
        // 控页到达时刻不稳、实测可超 8s 不达）。离线 6s
        // 激活未落定（本机 Chromium 实测激活可被存量客
        // 户端扣住至导航卸载）不导航、停留本页保应用存
        // 活（离线任何旧代 respondWith 导航与激活重叠同
        // 型挂死、直通落错误页），横幅保留、联网后可重
        // 点。各路落 stage 决策行带 ver 代际真值（Diag
        // SWUPD 行）。
        var done = false;
        var oldCtl = navigator.serviceWorker.controller;
        function mark() {
          try { sessionStorage.setItem('mn_swupd_reloaded', ver || '1'); } catch (e) {}
        }
        function goPlain() {
          if (done) return;
          done = true;
          stage('activated', ver);
          mark();
          location.replace('./' + location.hash);
        }
        function goDirect(kind) {
          if (done) return;
          done = true;
          stage(kind, ver);
          mark();
          location.replace('./?__mnupd=' + encodeURIComponent(ver || Date.now()));
        }
        function stayAlive() {
          if (done) return;
          done = true;
          stage('fallback', ver);
          btn.disabled = false;
        }
        if (navigator.onLine) {
          navigator.serviceWorker.getRegistration().then(function (reg) {
            var w = reg && (reg.waiting || reg.installing);
            if (w) { try { w.postMessage({ type: 'SKIP_WAITING' }); } catch (e) {} }
          }).catch(function () {});
          goDirect('direct');
          return;
        }
        btn.disabled = true;
        var deadline = Date.now() + 6000;
        var skipSent = null;
        (function awaitActivation() {
          if (done) return;
          navigator.serviceWorker.getRegistration().then(function (reg) {
            if (done) return;
            var w = reg && (reg.waiting || reg.installing);
            if (w && w !== skipSent) { skipSent = w; try { w.postMessage({ type: 'SKIP_WAITING' }); } catch (e) {} }
            var act = reg && reg.active;
            if (act && act !== oldCtl && act.state === 'activated'
              && !(reg && reg.waiting)) { goPlain(); return; }
            if (!w && !oldCtl) { goPlain(); return; }
            if (Date.now() >= deadline) { stayAlive(); return; }
            setTimeout(awaitActivation, 200);
          }).catch(function () { stayAlive(); });
        })();
      });
      var close = document.createElement('button');
      close.className = 'mn-swupd-close';
      close.textContent = '×';
      close.setAttribute('aria-label', s.close);
      close.addEventListener('click', function () {
        if (ver) {
          try { localStorage.setItem(DISMISS_KEY, ver); } catch (e) {}
        }
        if (bar.parentNode) bar.parentNode.removeChild(bar);
      });
      bar.appendChild(text);
      bar.appendChild(btn);
      bar.appendChild(close);
      document.body.appendChild(bar);
      stage('shown', ver);
    }
    function onUpdateReady() {
      // 等待代立即激活（手动刷新互等根治）：waiting 代
      // 停驻期间用户手动刷新（不点横幅）导航与激活交接
      // 互等实测 >45s 无响应（2026-12-22 云端+本机探针
      // 双复现；点击路径有接管链 1.4s 完成、手动路径绕
      // 过）。横幅出现即消息激活+claim，旧页内存版照常
      // 运行、上一缓存代保留供旧指纹资产（sw.js activate
      // 只删更旧代），手动刷新与点击更新同走新代导航。
      // 消息须等 waiting 在位再发：installed 事件拍
      // reg.waiting/installing 可能双空、发给 installing
      // 的消息会被吞（探针实测激活不发生、手动补发即
      // 激活）。有界重试至 waiting 出现。
      var tries = 0;
      (function activateWaiting() {
        navigator.serviceWorker.getRegistration().then(function (reg) {
          var w = reg && reg.waiting;
          if (w) { w.postMessage({ type: 'SKIP_WAITING' }); return; }
          if (++tries < 20) setTimeout(activateWaiting, 500);
        }).catch(function () {});
      })();
      fetchVersion().then(showPrompt);
    }
    // 首装竞态（fix_web_e2e_banner_slash_click）：旧判据
    // 「installed 时 controller 非空 = 更新」在 claim 先
    // 于 installed 状态事件到达时误判首装为更新（WebKit
    // 新档实测出「新版本可用」）。判据改加载时证据：本
    // 页加载时已被旧代控制，或 register 落定时已有与新
    // worker 不同的 active 旧代，才是真更新；两者皆无
    // = 首装，installed 不出提示。长开页面首装 claim 后
    // 再遇新代：active 已是首装代、与新 worker 不同，
    // 照常出提示。
    var hadControllerAtLoad = !!navigator.serviceWorker.controller;
    navigator.serviceWorker.register('./sw.js').then(function (reg) {
      var activeAtRegister = reg.active;
      function isUpdate(nw) {
        return hadControllerAtLoad || (!!activeAtRegister && activeAtRegister !== nw);
      }
      // 页面打开时新代可能已在 waiting（上个会话装好）：
      // 同样出提示（skipWaiting 下窗口很短，兜底无害）。
      if (reg.waiting && isUpdate(reg.waiting)) onUpdateReady();
      reg.addEventListener('updatefound', function () {
        try {
          if (reg.active) reg.active.postMessage({ type: 'PRECACHE_ABORT' });
        } catch (e) {}
        var nw = reg.installing;
        if (!nw) return;
        // updatefound 时 active 仍是旧代（新代未激活）：
        // 逐次刷新证据，长开页面第二代更新不漏。
        if (reg.active && reg.active !== nw) activeAtRegister = reg.active;
        nw.addEventListener('statechange', function () {
          if (nw.state === 'installed' && isUpdate(nw)) {
            onUpdateReady();
          }
        });
      });
      document.addEventListener('visibilitychange', function () {
        if (document.visibilityState !== 'visible') return;
        try {
          var p = reg.update();
          if (p && p.catch) p.catch(function () {});
        } catch (e) {}
      });
      // 大资产后台预缓存触发（2026-12-23 无痕冷启慢
      // 根治）：双 wasm 不再随 SW install addAll 与首启
      // 下载争抢，boot ready 且开屏退场后 idle 发
      // PRECACHE_BIG 给现行 worker 后台补缓存。轮询
      // 有界（120s），只发一次；worker 未就绪时等其
      // 激活（controllerchange 后再取 active）。
      var precacheSent = false;
      var precacheTries = 0;
      var precachePoll = setInterval(function () {
        if (precacheSent || ++precacheTries > 120) {
          clearInterval(precachePoll);
          return;
        }
        var boot = null;
        try { boot = localStorage.getItem('moment_boot_ok'); } catch (e) {}
        var ready = false;
        try { ready = !!boot && JSON.parse(boot).s === 'ready'; } catch (e) {}
        var splashOn = !!(document.getElementById('mn-splash-static')
          || document.getElementById('mn-splash'));
        if (!ready || splashOn) return;
        if (reg.waiting || reg.installing) return;
        var w = reg.active;
        if (!w) return;
        precacheSent = true;
        clearInterval(precachePoll);
        var send = function () {
          // 易失上下文（OPFS 预探拒绝）PRECACHE_BIG 会整包
          // 重下（首启页不受 SW 控制、fetch 未入缓存），
          // 43s 级链路下纯抢带宽；改 force-cache 回填已
          // 下载主 wasm 入缓存，同会话二启仍命中、零重下。
          if (window.__mnOpfsUnavailable && window.__mnWasmUrl) {
            fetch(window.__mnWasmUrl, { cache: 'force-cache' })
              .then(function (r) {
                return caches.open('moment-runtime')
                  .then(function (c) { return c.put(window.__mnWasmUrl, r); });
              }).catch(function () {});
            return;
          }
          try { w.postMessage({ type: 'PRECACHE_BIG' }); } catch (e) {}
        };
        if (window.requestIdleCallback) requestIdleCallback(send, { timeout: 5000 });
        else setTimeout(send, 1000);
      }, 1000);
    }).catch(function () {});
  })();
"#;

pub const RESCUE_JS: &str = r#"
  // 救援层（外壳脚本，与 Dioxus 应用解耦）：应用冻屏/
  // 点不动时（2026-11-24 点击全死事件定型），设置页进不
  // 去、Diag 读不出来——本层先于 wasm 执行、不依赖应用
  // 存活，让用户能自助恢复并把证据送出来。
  // ① 每次加载写一条状态快照到 moment_rescue_log_v1
  //   （环形 20 条）：SW 注册、Cache Storage 键名、IDB
  //   库与表清单、localStorage 键名与长度——只记元数
  //   据、绝不记值（Diag 键只记行数）。
  // ② 看门狗（进度锚定截止，fix_web_e2e_banner_slash_
  //   click）：moment_boot_ok 两段——init 段（diag::init
  //   收尾即写）为推进证据，判死截止锚到 init 时刻 +12s；
  //   ready 段（init 后 2s 存活闭包写）为已活。无 init
  //   段（wasm 未到/实例死在 init 前）截止为加载 +12s。
  //   旧口径固定加载 +12s 查 ready，慢网 wasm 11s 才到
  //   的健康启动被误报「没有响应」（2026-12-12 生产域
  //   实报，本地慢启复现 12.1s 出条、搜索可用）。真死
  //   两路仍出条：init 前死加载 +12s、init 后死 init
  //   +12s；应用随后活过来小条自行撤下。
  //   ?rescue=1 直达全屏救援面板。
  // ③ 面板三动作：导出诊断（Diag 全文 + 救援日志打包
  //   成文本走系统分享/下载）、修复启动（只注销 SW +
  //   清 Cache Storage，绝不动 IndexedDB/localStorage/
  //   OPFS，然后无参重载）、关闭。
  // 救援动作先落 moment_rescue_log_v1，应用下次成功启
  // 动时由 diag::init 折入 Diag 成 RESCUE 行并清除。
  // 文案走内联五语字典（按 moment_lang 选、缺失回退
  // zh-CN），理由同 SW 更新提示：须在应用起不来时出字。
  (function () {
    var LOG_KEY = 'moment_rescue_log_v1';
    var BOOT_KEY = 'moment_boot_ok';
    var DIAG_KEY = 'moment_diag_v1';
    var RING = 20;
    var I18N = {
      'zh-CN': { bar: '应用似乎没有响应', open: '点此修复', close: '关闭', title: '应用救援', boundary: '修复启动只会重置应用的缓存与服务进程，不会动你的笔记数据（备忘与附件都保存在设备数据库里）。如果修复后仍无响应，问题可能出在数据本身——请先导出诊断发给开发者，不要清除浏览器站点数据，那会让笔记全部丢失。', export: '导出诊断', repair: '修复启动（保留全部笔记）', snap: '当前状态快照', backendCompat: '以兼容模式启动（存储）', backendAuto: '恢复存储自动模式' },
      'zh-TW': { bar: '應用似乎沒有回應', open: '點此修復', close: '關閉', title: '應用救援', boundary: '修復啟動只會重置應用的快取與服務程序，不會動你的筆記資料（備忘與附件都保存在裝置資料庫裡）。如果修復後仍無回應，問題可能出在資料本身——請先匯出診斷發給開發者，不要清除瀏覽器站點資料，那會讓筆記全部遺失。', export: '匯出診斷', repair: '修復啟動（保留全部筆記）', snap: '目前狀態快照', backendCompat: '以相容模式啟動（儲存）', backendAuto: '恢復儲存自動模式' },
      'en-US': { bar: 'The app seems unresponsive', open: 'Repair', close: 'Close', title: 'App Rescue', boundary: 'Repair only resets the app cache and service worker — it never touches your notes (memos and attachments live in the on-device database). If the app is still unresponsive afterwards, the problem may be in the data itself: export the diagnostics and send them to the developer. Do not clear the browser site data — that would erase all notes.', export: 'Export diagnostics', repair: 'Repair startup (keep all notes)', snap: 'Current state snapshot', backendCompat: 'Start in compatibility mode (storage)', backendAuto: 'Restore automatic storage mode' },
      'ja-JP': { bar: 'アプリが応答していないようです', open: '修復する', close: '閉じる', title: 'アプリ救援', boundary: '修復はアプリのキャッシュとサービスワーカーだけをリセットし、ノートには一切触れません（メモと添付ファイルは端末のデータベースに保存されています）。修復後も応答しない場合、原因はデータ自体にある可能性があります。診断を書き出して開発者に送ってください。ブラウザのサイトデータを消去するとノートがすべて消えるため、絶対にしないでください。', export: '診断を書き出す', repair: '修復して起動（ノートは保持）', snap: '現在の状態スナップショット', backendCompat: '互換モードで起動（ストレージ）', backendAuto: 'ストレージ自動モードに戻す' },
      'ko-KR': { bar: '앱이 응답하지 않는 것 같습니다', open: '복구하기', close: '닫기', title: '앱 복구', boundary: '복구는 앱 캐시와 서비스 워커만 초기화하며 노트에는 절대 손대지 않습니다(메모와 첨부 파일은 기기 데이터베이스에 저장됩니다). 복구 후에도 응답이 없으면 데이터 자체에 문제가 있을 수 있으니, 진단 정보를 내보내 개발자에게 보내 주세요. 브라우저 사이트 데이터를 지우면 노트가 모두 사라지므로 절대 지우지 마세요.', export: '진단 내보내기', repair: '복구 시작(노트 전체 유지)', snap: '현재 상태 스냅샷', backendCompat: '호환 모드로 시작(스토리지)', backendAuto: '스토리지 자동 모드 복원' }
    };
    function strings() {
      var v = null;
      try { v = localStorage.getItem('moment_lang'); } catch (e) {}
      return I18N[v] || I18N['zh-CN'];
    }
    function loadLog() {
      try {
        var a = JSON.parse(localStorage.getItem(LOG_KEY) || '[]');
        return Array.isArray(a) ? a : [];
      } catch (e) { return []; }
    }
    function pushEntry(e) {
      try {
        var a = loadLog();
        a.push(e);
        if (a.length > RING) a = a.slice(a.length - RING);
        localStorage.setItem(LOG_KEY, JSON.stringify(a));
      } catch (e) {}
    }
    function bootVal() {
      try { return localStorage.getItem(BOOT_KEY); } catch (e) { return null; }
    }
    var bootAtLoad = bootVal();

    // ── 状态快照（只记元数据） ──────────────────────
    function collectSnapshot() {
      var snap = { kind: 'snapshot', t: new Date().toISOString(), ua: navigator.userAgent, sw: [], caches: [], idb: [], ls: [] };
      var prev = loadLog();
      var last = prev[prev.length - 1];
      if (last && last.kind === 'repair') snap.afterRepair = true;
      try {
        for (var i = 0; i < localStorage.length; i++) {
          var k = localStorage.key(i);
          var v = localStorage.getItem(k) || '';
          if (k === DIAG_KEY) {
            var lines = -1;
            try {
              var arr = JSON.parse(v);
              if (Array.isArray(arr)) lines = arr.length;
            } catch (e) {}
            snap.ls.push({ k: k, len: v.length, lines: lines });
          } else {
            snap.ls.push({ k: k, len: v.length });
          }
        }
      } catch (e) {}
      // 双写观察期计数直读（dualwatch.rs 落盘面）：出
      // 口距离在此算出（还差几次全等 / 天数 / 是否全
      // 等链未断）；常数 30/14 与 dualwatch.rs 的
      // EXIT_MIN_EQUAL/EXIT_MIN_DAYS 同值、verify §56
      // 锁两处对齐。坏值/缺失即不出行，不影响快照。
      try {
        var dwRaw = localStorage.getItem('moment_dualwatch_v1');
        if (dwRaw) {
          var dw = JSON.parse(dwRaw);
          if (dw && typeof dw === 'object') {
            var dwDays = dw.since > 0 ? Math.max(0, Math.floor((Date.now() - dw.since) / 86400000)) : 0;
            var dwRemaining = Math.max(0, 30 - (dw.equal || 0));
            snap.dualwatch = {
              total: dw.total || 0, equal: dw.equal || 0,
              drift: dw.drift || 0, fail: dw.fail || 0,
              last: dw.last_result || '',
              epoch: dw.epoch == null ? '?' : String(dw.epoch),
              remaining: dwRemaining, days: dwDays,
              ready: dwDays >= 14 && dwRemaining === 0 && !dw.drift && !dw.fail
            };
          }
        }
      } catch (e) {}
      var jobs = [];
      if ('serviceWorker' in navigator) {
        jobs.push(navigator.serviceWorker.getRegistrations().then(function (regs) {
          snap.sw = regs.map(function (r) {
            var w = r.active || r.waiting || r.installing;
            return { url: w ? w.scriptURL : '', state: w ? w.state : 'none', scope: r.scope };
          });
        }).catch(function () {}));
      }
      if (window.caches) {
        jobs.push(caches.keys().then(function (ks) { snap.caches = ks; }).catch(function () {}));
      }
      if (window.indexedDB && indexedDB.databases) {
        jobs.push(indexedDB.databases().then(function (dbs) {
          return Promise.all(dbs.map(function (d) {
            return new Promise(function (resolve) {
              var done = false;
              function fin(stores) {
                if (done) return;
                done = true;
                resolve({ name: d.name, version: d.version, stores: stores });
              }
              var timer = setTimeout(function () { fin(null); }, 1500);
              try {
                var req = indexedDB.open(d.name, d.version);
                req.onsuccess = function () {
                  clearTimeout(timer);
                  var stores = null;
                  try { stores = Array.prototype.slice.call(req.result.objectStoreNames); } catch (e) {}
                  try { req.result.close(); } catch (e) {}
                  fin(stores);
                };
                req.onerror = function () { clearTimeout(timer); fin(null); };
                req.onblocked = function () { clearTimeout(timer); fin(null); };
              } catch (e) { clearTimeout(timer); fin(null); }
            });
          })).then(function (list) { snap.idb = list; });
        }).catch(function () {}));
      }
      return Promise.all(jobs).then(function () { return snap; });
    }
    collectSnapshot().then(pushEntry);

    // ── 面板 ────────────────────────────────────────
    var panel = null;
    function snapText(snap) {
      if (!snap) return '(none)';
      var out = [snap.t];
      out.push('SW(' + snap.sw.length + '): ' + snap.sw.map(function (s) { return (s.url || '').split('/').pop() + ':' + s.state; }).join(', '));
      out.push('Caches(' + snap.caches.length + '): ' + snap.caches.join(', '));
      out.push('IDB(' + snap.idb.length + '): ' + snap.idb.map(function (d) { return d.name + ' v' + d.version + (d.stores ? ' [' + d.stores.join(',') + ']' : ''); }).join(' | '));
      out.push('LS(' + snap.ls.length + '): ' + snap.ls.map(function (e) { return e.k + '=' + e.len + (typeof e.lines === 'number' && e.lines >= 0 ? '(' + e.lines + ' lines)' : ''); }).join(', '));
      if (snap.dualwatch) {
        var dwt = snap.dualwatch;
        out.push('DualWatch: total=' + dwt.total + ' equal=' + dwt.equal + ' drift=' + dwt.drift + ' fail=' + dwt.fail + ' last=' + (dwt.last || 'none') + ' epoch=' + dwt.epoch + ' exit remaining_equal=' + dwt.remaining + ' days=' + dwt.days + '/14 chain_intact=' + (!dwt.drift && !dwt.fail) + ' ready=' + dwt.ready);
      }
      if (snap.afterRepair) out.push('afterRepair: yes');
      return out.join('\n');
    }
    function exportDiagnostics() {
      pushEntry({ kind: 'export', t: new Date().toISOString() });
      var parts = [];
      parts.push('Mynote diagnostics export');
      parts.push('exported: ' + new Date().toISOString());
      parts.push('ua: ' + navigator.userAgent);
      parts.push('');
      parts.push('== Diag (' + DIAG_KEY + ') ==');
      var raw = null;
      try { raw = localStorage.getItem(DIAG_KEY); } catch (e) {}
      if (raw) {
        try {
          var arr = JSON.parse(raw);
          parts.push(Array.isArray(arr) ? arr.join('\n') : raw);
        } catch (e) { parts.push(raw); }
      } else {
        parts.push('(none)');
      }
      parts.push('');
      parts.push('== Rescue log (' + LOG_KEY + ') ==');
      try { parts.push(JSON.stringify(loadLog(), null, 2)); } catch (e) { parts.push('(unavailable)'); }
      var fname = 'moment-diagnostics-' + new Date().toISOString().replace(/[:.]/g, '-') + '.txt';
      var file = new File([parts.join('\n')], fname, { type: 'text/plain' });
      if (navigator.canShare && navigator.canShare({ files: [file] })) {
        navigator.share({ files: [file], title: fname }).catch(function () {});
        return;
      }
      var url = URL.createObjectURL(file);
      var a = document.createElement('a');
      a.href = url;
      a.download = fname;
      document.body.appendChild(a);
      a.click();
      setTimeout(function () {
        URL.revokeObjectURL(url);
        if (a.parentNode) a.parentNode.removeChild(a);
      }, 4000);
    }
    function repairBoot(btn) {
      btn.disabled = true;
      // 结局记账（feat_web_diag_decision_coverage）：此前各
      // job 的 catch 全吞错、条目无条件声称已清，失败时
      // Diag 仍呈成功象（假阳性）；现逐面记 ok/failed、
      // drain 折行如实带 outcome。
      var swState = ('serviceWorker' in navigator) ? 'pending' : 'absent';
      var cacheState = window.caches ? 'pending' : 'absent';
      var jobs = [];
      if ('serviceWorker' in navigator) {
        jobs.push(navigator.serviceWorker.getRegistrations().then(function (regs) {
          return Promise.all(regs.map(function (r) {
            return Promise.resolve(r.unregister()).catch(function () { swState = 'failed'; });
          }));
        }).then(function () { if (swState === 'pending') swState = 'ok'; })
          .catch(function () { swState = 'failed'; }));
      }
      if (window.caches) {
        jobs.push(caches.keys().then(function (ks) {
          return Promise.all(ks.map(function (k) {
            return Promise.resolve(caches.delete(k)).catch(function () { cacheState = 'failed'; });
          }));
        }).then(function () { if (cacheState === 'pending') cacheState = 'ok'; })
          .catch(function () { cacheState = 'failed'; }));
      }
      // 修复启动有界（同互等面）：unregister/清缓存任一
      // 挂起（等待代/受控 Worker 在位）不得困住救援——
      // 5s 竞速到期照常重载，outcome 记 partial；重载带
      // 缓存击穿参数，防 WKWebView 等 HTTP 缓存回旧壳。
      var settled = false;
      function finishRepair() {
        if (settled) return;
        settled = true;
        var outcome = (swState === 'failed' || cacheState === 'failed' || swState === 'pending' || cacheState === 'pending') ? 'partial' : 'ok';
        pushEntry({ kind: 'repair', t: new Date().toISOString(), outcome: outcome, sw: swState, caches: cacheState });
        location.replace(location.pathname + '?repair=' + Date.now());
      }
      setTimeout(finishRepair, 5000);
      Promise.all(jobs).then(finishRepair);
    }
    function closePanel() {
      if (panel && panel.parentNode) panel.parentNode.removeChild(panel);
      panel = null;
    }
    function openPanel() {
      if (panel) return;
      var s = strings();
      panel = document.createElement('div');
      panel.id = 'mn-rescue';
      var card = document.createElement('div');
      card.className = 'mn-rescue-card';
      var title = document.createElement('h2');
      title.className = 'mn-rescue-title';
      title.textContent = s.title;
      var boundary = document.createElement('p');
      boundary.className = 'mn-rescue-boundary';
      boundary.textContent = s.boundary;
      var snapTitle = document.createElement('p');
      snapTitle.className = 'mn-rescue-snap-title';
      snapTitle.textContent = s.snap;
      var pre = document.createElement('pre');
      pre.className = 'mn-rescue-snap';
      pre.textContent = '…';
      var actions = document.createElement('div');
      actions.className = 'mn-rescue-actions';
      var repair = document.createElement('button');
      repair.className = 'mn-rescue-repair';
      repair.textContent = s.repair;
      repair.addEventListener('click', function () { repairBoot(repair); });
      var exp = document.createElement('button');
      exp.className = 'mn-rescue-export';
      exp.textContent = s.export;
      exp.addEventListener('click', exportDiagnostics);
      var close = document.createElement('button');
      close.className = 'mn-rescue-close';
      close.textContent = s.close;
      close.addEventListener('click', closePanel);
      actions.appendChild(repair);
      actions.appendChild(exp);
      actions.appendChild(close);
      // 存储后端开关（阶段三）：只写 localStorage 开关、
      // 不动任何数据；置 idb = 以兼容模式（IDB）启动，
      // 回滚不需重新部署，重启即生效。当前为 idb 时按
      // 钮转为「恢复自动」。与救援层「只动开关」边界同口径。
      var backendVal = null;
      try { backendVal = localStorage.getItem('moment_backend_v1'); } catch (e) {}
      var backendBtn = document.createElement('button');
      backendBtn.className = 'mn-rescue-export';
      if (backendVal === 'idb') {
        backendBtn.textContent = s.backendAuto;
        backendBtn.addEventListener('click', function () {
          try { localStorage.setItem('moment_backend_v1', 'auto'); } catch (e) {}
          pushEntry({ kind: 'backend', t: new Date().toISOString(), v: 'auto' });
          location.replace(location.pathname);
        });
      } else {
        backendBtn.textContent = s.backendCompat;
        backendBtn.addEventListener('click', function () {
          try { localStorage.setItem('moment_backend_v1', 'idb'); } catch (e) {}
          pushEntry({ kind: 'backend', t: new Date().toISOString(), v: 'idb' });
          location.replace(location.pathname);
        });
      }
      actions.appendChild(backendBtn);
      card.appendChild(title);
      card.appendChild(boundary);
      card.appendChild(snapTitle);
      card.appendChild(pre);
      card.appendChild(actions);
      panel.appendChild(card);
      document.body.appendChild(panel);
      var log = loadLog();
      var snap = null;
      for (var i = log.length - 1; i >= 0; i--) {
        if (log[i].kind === 'snapshot') { snap = log[i]; break; }
      }
      if (snap) {
        pre.textContent = snapText(snap);
      } else {
        collectSnapshot().then(function (fresh) { pre.textContent = snapText(fresh); });
      }
    }

    // ── 救援小条 + 看门狗 ───────────────────────────
    var bar = null;
    var watchPoll = null;
    var loadAt = Date.now();
    // 本启 boot 段读数：值与加载时相同 = 上一会话残留、
    // 本启无进度；变化后解析段名与时刻。旧版应用只写
    // {t} 无段名——变化即 ready（旧口径兼容，SW 更新
    // 交接期旧页跑旧码、新外壳判读不误报）。
    function bootStage() {
      var v = bootVal();
      if (v === bootAtLoad || !v) return null;
      try {
        var o = JSON.parse(v);
        if (o && typeof o.t === 'number') return { s: o.s || 'ready', t: o.t };
      } catch (e) {}
      return { s: 'ready', t: loadAt };
    }
    function booted() {
      var st = bootStage();
      return !!st && st.s === 'ready';
    }
    function removeBar() {
      if (bar && bar.parentNode) bar.parentNode.removeChild(bar);
      bar = null;
    }
    function stopWatch() {
      if (watchPoll) { clearInterval(watchPoll); watchPoll = null; }
    }
    function showBar() {
      if (bar || panel) return;
      // 看门狗触发留痕（feat_web_diag_decision_coverage）：
      // 此前出条/撤条/关条外壳侧均不写 rescue_log，Diag
      // 判不出救援条出现路径；三动作各落一条 watchdog。
      pushEntry({ kind: 'watchdog', t: new Date().toISOString(), v: 'shown' });
      var s = strings();
      bar = document.createElement('div');
      bar.id = 'mn-rescue-bar';
      bar.setAttribute('role', 'alert');
      var text = document.createElement('span');
      text.className = 'mn-rescue-bar-text';
      text.textContent = s.bar;
      var btn = document.createElement('button');
      btn.className = 'mn-rescue-bar-btn';
      btn.textContent = s.open;
      btn.addEventListener('click', function () {
        pushEntry({ kind: 'panel', t: new Date().toISOString(), v: 'watchdog-bar' });
        removeBar();
        openPanel();
      });
      var close = document.createElement('button');
      close.className = 'mn-rescue-bar-close';
      close.textContent = '×';
      close.setAttribute('aria-label', s.close);
      close.addEventListener('click', function () {
        pushEntry({ kind: 'watchdog', t: new Date().toISOString(), v: 'dismissed' });
        dismissed = true;
        removeBar();
      });
      bar.appendChild(text);
      bar.appendChild(btn);
      bar.appendChild(close);
      document.body.appendChild(bar);
    }
    if (/[?&]rescue=1(&|$)/.test(location.search)) {
      pushEntry({ kind: 'panel', t: new Date().toISOString(), v: 'query' });
      openPanel();
    }
    // 看门狗轮询（1s）：ready 即停表撤条；截止 = init 段
    // 时刻 +12s（无 init 段为加载 +12s），越截止未 ready
    // 出条。条已出后 init 段才到（wasm 迟到 >12s）且截
    // 止随之延后到未来 → 撤条记 progress、继续轮询到
    // ready 或新截止，不把推进中的应用留在误报条下。
    var dismissed = false;
    watchPoll = setInterval(function () {
      var st = bootStage();
      // 开屏在场即未进入应用（卡开屏根治）：boot ready 只证
      // init 存活、不证开屏已退——旧判据 ready 即停表，开屏
      // 门卡住时救援条永不出。开屏（静态件或应用件）在场
      // 超加载 +8s 必出条，退场才撤条停表。
      var splashOn = !!(document.getElementById('mn-splash-static')
        || document.getElementById('mn-splash'));
      // pre-init 段（boot 段未到 = 主 wasm 下载/编译中）不按
      // 8s 判无响应（2026-12-26 换代首屏定因）：慢链路下载
      // 本身约 31s（wire 1.15MB@37KB/s），8s 出条把健康
      // 下载误报成无响应，用户点修复删缓存反而全量重下。
      // init 段已到而开屏不退 = 真卡死，仍 8s 出条；pre-init
      // 上限 90s（约 13KB/s 仍能下完），越限才出条。
      var splashLimit = st ? 8000 : 90000;
      if (splashOn && Date.now() >= loadAt + splashLimit) {
        if (!bar && !dismissed && !panel) showBar();
        return;
      }
      if (st && st.s === 'ready' && !splashOn) {
        if (bar) {
          pushEntry({ kind: 'watchdog', t: new Date().toISOString(), v: 'recovered' });
          removeBar();
        }
        stopWatch();
        return;
      }
      var deadline = st ? st.t + 12000 : loadAt + 90000;
      if (Date.now() < deadline) {
        if (bar) {
          pushEntry({ kind: 'watchdog', t: new Date().toISOString(), v: 'progress' });
          removeBar();
        }
        return;
      }
      if (!bar && !dismissed && !panel) showBar();
    }, 1000);
  })();
"#;

pub const SLOT_JS: &str = r#"
  // 底部槽位协调（外壳脚本，与 Dioxus 应用解耦：应用未挂
  // 载时也成立，2026-12-01 fix_web_swupd_frame）。
  // 底部同槽位（左右 max(16px, env)、底 env+16px）共有
  // 五个占用者：编辑器手势提示条 .gesture-hint（z 450、
  // 深底 #1c1c1e、一次性）、应用只读/会话横幅
  // .storage-readonly-banner（z 3900、常驻）、应用 toast
  // .backup-toast（z 5000）、外壳更新条 #mn-swupd
  // （z 6000）、外壳救援条 #mn-rescue-bar（z 6001）。
  // 横幅文案两行时高于其余条（实测 65 vs 58/50），同槽
  // 叠加时其边框从上层条背后露出顶边与上圆角，呈一圈
  // 外框（真机实报：更新条被黄框包裹）；手势提示条曾漏
  // 入协调清单（底距 env+20、z 450 在横幅之下），无痕
  // 横幅同场时被完全盖住、深底从横幅顶与两下角露出成
  // 黑块（2026-12-08 真机实报，提示条顶高出横幅 4.6px）。
  // 协调单点在此，全栈自下而上堆叠：toast/更新条/救援条
  // 占槽底（行为不动）；手势提示条让三者，经
  // --mn-hint-slot-lift（最大高度 + 8px 间隙）上移；横幅
  // 恒让全栈，经 --mn-bottom-slot-lift（提示条在场时为
  // hint lift + 提示条高 + 8，否则最大占用高 + 8）上移至
  // 最顶占用者之上；无占用时变量清零、底距与既有口径
  // 逐值相同。
  // 量测口径：offsetHeight 与进场 transform 无关、动画
  // 期即落定高；在场/身份变化走 MutationObserver、高
  // 度变化（文案换行/横竖屏）走 ResizeObserver，在场签
  // 名未变时不读布局（防应用重演期反复强制回流）。
  (function () {
    if (!('MutationObserver' in window) || !document.body) return;
    var VAR_NAME = '--mn-bottom-slot-lift';
    var HINT_VAR_NAME = '--mn-hint-slot-lift';
    var GAP = 8;
    var SELS = ['.backup-toast', '#mn-swupd', '#mn-rescue-bar'];
    var HINT_SEL = '.gesture-hint';
    var cur = 0;
    var curHint = 0;
    var lastSig = null;
    var lastEls = [];
    var watched = [];
    var ro = ('ResizeObserver' in window)
      ? new ResizeObserver(function () { sync(true); })
      : null;
    function sync(force) {
      var els = [];
      var sig = '';
      for (var i = 0; i < SELS.length; i++) {
        var el = document.querySelector(SELS[i]);
        if (el) { els.push(el); sig += SELS[i] + ';'; }
      }
      var hint = document.querySelector(HINT_SEL);
      if (hint) { els.push(hint); sig += HINT_SEL + ';'; }
      var same = (sig === lastSig) && (els.length === lastEls.length);
      if (same) {
        for (var j = 0; j < els.length; j++) {
          if (els[j] !== lastEls[j]) { same = false; break; }
        }
      }
      if (ro) {
        for (var a = 0; a < els.length; a++) {
          if (watched.indexOf(els[a]) < 0) { watched.push(els[a]); ro.observe(els[a]); }
        }
        for (var b = watched.length - 1; b >= 0; b--) {
          if (els.indexOf(watched[b]) < 0) { ro.unobserve(watched[b]); watched.splice(b, 1); }
        }
      }
      if (same && !force) return;
      lastSig = sig;
      lastEls = els;
      var max = 0;
      for (var k = 0; k < els.length; k++) {
        if (els[k] !== hint && els[k].offsetHeight > max) max = els[k].offsetHeight;
      }
      var nextHint = max > 0 ? max + GAP : 0;
      var next = hint ? nextHint + hint.offsetHeight + GAP : nextHint;
      if (next === cur && nextHint === curHint) return;
      cur = next;
      curHint = nextHint;
      var st = document.documentElement.style;
      if (next > 0) st.setProperty(VAR_NAME, next + 'px');
      else st.removeProperty(VAR_NAME);
      if (nextHint > 0) st.setProperty(HINT_VAR_NAME, nextHint + 'px');
      else st.removeProperty(HINT_VAR_NAME);
    }
    new MutationObserver(function () { sync(false); })
      .observe(document.body, { childList: true, subtree: true });
    window.addEventListener('resize', function () { sync(true); });
    sync(true);
  })();
"#;
