// Moment Web 扩展面（与 iOS 同语义）：
// 主页状态优先（AI 连接 hero 唯一入口由
// connection.js 单点呈现：配对确认/二维码同
// 会话、四层勾选、安全卡、权限行；四层 2×2
// 格认同一有效集、插件与高级入口摘要），
// 插件子面商店管获得（分类 chips、侧载文件/
// 链接只在商店段）、已安装管生命周期（运行/
// 启停/卸载、更新徽章与更新执行只在已安装
// 段），高级子面队列/通知/最近调用单处执行
// 面 + 快捷指令与持续处理系统独有说明。安装
// 四入口共用同一校验链：sha256 对账→
// Ed25519 验签→声明校验→用户确认（权限用户
// 话，不露工具名）→落盘；任一失败逐项五语
// 明示、不落盘、更新失败保留旧版。授权单源
// 认配对有效集（期望∩配对上限，relay
// getState 现读）：未配对四层全假、只读插件
// 亦拒，旧独立 grants 账退役不继承；有效集
// =声明∩授权∩本端实现。
// 共享文案认 lang/<code>.json 的 bridge.*/
// tool.* 单源（与 iOS 同键），面板专属串在
// STR 五语；lang 拉取失败回落 STR 层名摘要，
// 不直显工具名。
(function (global) {
  "use strict";
  const H = global.MomentPluginHost;
  const INDEX_URL = "https://raw.githubusercontent.com/"
    + "Overtrees/Moment/main/bridge/plugins/index.json";
  const LS_PLUGINS = "moment_web_plugins_v1";
  const LS_PLUGIN_DATA = "moment_web_plugin_data_v1";
  const LS_QUEUE = "moment_web_plugin_queue_v1";
  const LS_CALLS = "moment_web_recent_calls_v1";
  // moment.share 本机开关（默认关，无远程开启
  // 面，同 iOS bridgePluginShareEnabled）。
  const LS_SHARE = "moment_web_share_enabled_v1";
  const LANG_CODES = ["zh-CN", "zh-TW", "en-US",
    "ja-JP", "ko-KR"];
  const CATEGORIES = ["all", "ops", "diag",
    "create", "connector"];
  const STR = {
    "zh-CN": { title: "Moment 扩展", store: "插件商店",
      installed: "已安装", install: "安装", run: "运行",
      remove: "卸载", close: "关闭", empty: "暂无",
      grants: "授权", read: "查看", write: "修改",
      ops: "维护", loading: "加载中…", failed: "失败",
      confirmInstall: "安装此插件？所需权限：",
      confirmUpdate: "更新此插件？所需权限：",
      result: "运行结果",
      linkInstall: "从链接安装",
      linkPlaceholder: "粘贴插件链接（https://…，可带 #sha256=…）",
      fileImport: "从文件导入",
      checkUpdates: "检查更新", update: "更新",
      updateAvailable: "可更新至", upToDate: "已是最新",
      installedOk: "已安装", updatedOk: "已更新",
      source: "来源：",
      errHttps: "链接必须使用 HTTPS",
      errLink: "链接无效",
      errShaFormat: "链接中的 sha256 格式无效（须 64 位十六进制）",
      errShaMismatch: "sha256 对账不一致，已拒绝",
      errTooLarge: "插件超过 256KB 上限，已拒绝",
      errBadPackage: "插件包格式无效",
      errSignature: "签名验证失败，已拒绝",
      errDeclaration: "声明校验未通过",
      errDownload: "下载失败（网络或跨域限制）",
      errFileType: "只支持 .mplugin 或 .moment-plugin.js 文件",
      errDowngrade: "版本低于已安装版，拒绝降级",
      errIndex: "商店索引拉取或解析失败",
      errMismatch: "插件与商店条目不一致，已拒绝",
      ui: "界面操控", relay: "连接 AI 助手",
      readDesc: "查看笔记与状态，锁定笔记除外", writeDesc: "新建与编辑笔记，锁定笔记除外",
      opsDesc: "备份、清理与诊断", uiDesc: "代为点击与输入，确认面除外",
      runStatus: "运行状态",
      permScopeNote: "四层授权只约束 AI 与插件；应用权限在设置「权限」中。",
      relayPaired: "已配对", relayUnpaired: "未配对",
      relayConnected: "已连接", relayConnecting: "连接中",
      relayUnavailable: "Web 端尚未接入", pair: "开始配对",
      unpair: "断开连接",
      confirmRemove: "卸载此插件并清除其隔离数据？",
      opDone: "已执行", opUnavailable: "此能力在 Web 端不可用",
      opFailed: "执行失败", opQueued: "已排队待宿主执行",
      confirmDeletePermanent: "永久删除此笔记？此操作不可撤销。",
      uiDrive: "界面操控声明：",
      back: "返回", plugins: "插件",
      fingerprint: "设备指纹",
      disconnectNote: "断开后当前配对立即失效，需要重新配对才能再接入。",
      heroNote: "在此开始配对，勾选要授予的能力。AI 助手与插件同受此勾选约束；正文端到端加密，中继不可读。",
      permNote: "查看为必选；此处呈现配对有效集（期望与配对上限的交集），已配对可点格调整期望，未配对须先在上方配对勾选。",
      enabled: "已启用", disabled: "已停用",
      detail: "详情", declaredPerms: "所需权限",
      granted: "已授予", notGranted: "未授予",
      signed: "已签名", network: "会连接：",
      networkNote: "现阶段只准备待发送内容，不会直接联网。",
      storeEmpty: "暂无可用插件，点刷新重试。",
      installedEmpty: "暂无已安装插件，去商店安装。",
      refresh: "刷新商店", otherInstall: "其他安装方式",
      queueTitle: "离线队列",
      queueEmpty: "队列为空",
      queueNote: "Web 端在页面打开或回到前台时按顺序执行排队指令；关闭标签页后暂停，重新打开自动继续。过期指令自动失效不补跑。",
      queuePending: "待执行", queueDone: "已完成",
      queueFailed: "失败", queueExpired: "已过期",
      recentCalls: "最近调用",
      callsEmpty: "暂无调用，运行插件或配对后这里会显示结果。",
      callOk: "成功", callFailed: "未完成",
      notifyTitle: "通知",
      notifyNote: "页面打开时，完成结果在此呈现；浏览器通知需你授权，关闭标签页后不再推送。",
      notifyGranted: "浏览器通知已授权",
      notifyDenied: "浏览器通知已拒绝，可在浏览器站点设置中开启",
      notifyDefault: "浏览器通知尚未请求",
      notifyAsk: "请求通知授权",
      automationTitle: "自动化",
      shortcutsNote: "快捷指令自动化是 iOS 系统独有能力，Web 端无对应入口；在 iPhone/iPad 上可用定时、充电或到达地点触发运行运维套件、拉取离线指令或运行指定插件。",
      continuedNote: "持续处理（前台发起、切后台续跑）是 iOS 系统独有能力；Web 端长任务在页面打开期间运行，关闭标签页即中断。",
      pluginsSummary: "已安装 {installed} · 已启用 {enabled} · 可更新 {updates} · 商店 {store} 件",
      subtitle: "连接 AI 助手、插件与自动化",
      weather: "天气", weatherNote: "已安装 · 首页天气数据源",
      recordsDiag: "记录与诊断", advanced: "高级",
      storeCount: "商店 {count} 件", installedCount: "已安装 {count} 件",
      advSummaryQueue: "队列 {pending} 待执行 · {failed} 失败",
      firstCall: "最近：{source} · {tool} · {result}",
      runDisabled: "已停用，先启用再运行" },
    "zh-TW": { title: "Moment 擴充", store: "外掛商店",
      installed: "已安裝", install: "安裝", run: "執行",
      remove: "移除", close: "關閉", empty: "暫無",
      grants: "授權", read: "查看", write: "修改",
      ops: "維護", loading: "載入中…", failed: "失敗",
      confirmInstall: "安裝此外掛？所需權限：",
      confirmUpdate: "更新此外掛？所需權限：",
      result: "執行結果",
      linkInstall: "從連結安裝",
      linkPlaceholder: "貼上外掛連結（https://…，可帶 #sha256=…）",
      fileImport: "從檔案匯入",
      checkUpdates: "檢查更新", update: "更新",
      updateAvailable: "可更新至", upToDate: "已是最新",
      installedOk: "已安裝", updatedOk: "已更新",
      source: "來源：",
      errHttps: "連結必須使用 HTTPS",
      errLink: "連結無效",
      errShaFormat: "連結中的 sha256 格式無效（須 64 位十六進位）",
      errShaMismatch: "sha256 對帳不一致，已拒絕",
      errTooLarge: "外掛超過 256KB 上限，已拒絕",
      errBadPackage: "外掛包格式無效",
      errSignature: "簽名驗證失敗，已拒絕",
      errDeclaration: "宣告校驗未通過",
      errDownload: "下載失敗（網路或跨域限制）",
      errFileType: "只支援 .mplugin 或 .moment-plugin.js 檔案",
      errDowngrade: "版本低於已安裝版，拒絕降級",
      errIndex: "商店索引拉取或解析失敗",
      errMismatch: "外掛與商店條目不一致，已拒絕",
      ui: "介面操控", relay: "連接 AI 助手",
      readDesc: "查看筆記與狀態，鎖定筆記除外", writeDesc: "新建與編輯筆記，鎖定筆記除外",
      opsDesc: "備份、清理與診斷", uiDesc: "代為點擊與輸入，確認面除外",
      runStatus: "運行狀態",
      permScopeNote: "四層授權只約束 AI 與外掛；應用權限在設定「權限」中。",
      relayPaired: "已配對", relayUnpaired: "未配對",
      relayConnected: "已連接", relayConnecting: "連接中",
      relayUnavailable: "Web 端尚未接入", pair: "開始配對",
      unpair: "斷開連接",
      confirmRemove: "移除此外掛並清除其隔離資料？",
      opDone: "已執行", opUnavailable: "此能力在 Web 端不可用",
      opFailed: "執行失敗", opQueued: "已排隊待宿主執行",
      confirmDeletePermanent: "永久刪除此筆記？此操作不可復原。",
      uiDrive: "介面操控宣告：",
      back: "返回", plugins: "外掛",
      fingerprint: "裝置指紋",
      disconnectNote: "斷開後目前配對立即失效，需要重新配對才能再接入。",
      heroNote: "在此開始配對，勾選要授予的能力。AI 助手與外掛同受此勾選約束；正文端到端加密，中繼不可讀。",
      permNote: "查看為必選；此處呈現配對有效集（期望與配對上限的交集），已配對可點格調整期望，未配對須先在上方配對勾選。",
      enabled: "已啟用", disabled: "已停用",
      detail: "詳情", declaredPerms: "所需權限",
      granted: "已授予", notGranted: "未授予",
      signed: "已簽名", network: "會連接：",
      networkNote: "現階段只準備待傳送內容，不會直接連網。",
      storeEmpty: "暫無可用外掛，點重新整理重試。",
      installedEmpty: "暫無已安裝外掛，去商店安裝。",
      refresh: "重新整理商店", otherInstall: "其他安裝方式",
      queueTitle: "離線佇列",
      queueEmpty: "佇列為空",
      queueNote: "Web 端在頁面開啟或回到前景時依序執行排隊指令；關閉分頁後暫停，重新開啟自動繼續。過期指令自動失效不補跑。",
      queuePending: "待執行", queueDone: "已完成",
      queueFailed: "失敗", queueExpired: "已過期",
      recentCalls: "最近呼叫",
      callsEmpty: "暫無呼叫，執行外掛或配對後這裡會顯示結果。",
      callOk: "成功", callFailed: "未完成",
      notifyTitle: "通知",
      notifyNote: "頁面開啟時，完成結果在此呈現；瀏覽器通知需你授權，關閉分頁後不再推送。",
      notifyGranted: "瀏覽器通知已授權",
      notifyDenied: "瀏覽器通知已拒絕，可在瀏覽器網站設定中開啟",
      notifyDefault: "瀏覽器通知尚未請求",
      notifyAsk: "請求通知授權",
      automationTitle: "自動化",
      shortcutsNote: "捷徑自動化是 iOS 系統獨有能力，Web 端無對應入口；在 iPhone/iPad 上可用定時、充電或到達地點觸發執行維運套件、拉取離線指令或執行指定外掛。",
      continuedNote: "持續處理（前景發起、切背景續跑）是 iOS 系統獨有能力；Web 端長任務在頁面開啟期間執行，關閉分頁即中斷。",
      pluginsSummary: "已安裝 {installed} · 已啟用 {enabled} · 可更新 {updates} · 商店 {store} 件",
      subtitle: "連接 AI 助手、外掛與自動化",
      weather: "天氣", weatherNote: "已安裝 · 首頁天氣資料源",
      recordsDiag: "記錄與診斷", advanced: "進階",
      storeCount: "商店 {count} 件", installedCount: "已安裝 {count} 件",
      advSummaryQueue: "佇列 {pending} 待執行 · {failed} 失敗",
      firstCall: "最近：{source} · {tool} · {result}",
      runDisabled: "已停用，先啟用再執行" },
    "en-US": { title: "Moment Extensions",
      store: "Plugin store", installed: "Installed",
      install: "Install", run: "Run", remove: "Remove",
      close: "Close", empty: "None", grants: "Permissions",
      read: "View", write: "Modify", ops: "Maintain",
      loading: "Loading…", failed: "Failed",
      confirmInstall: "Install this plugin? Permissions needed:",
      confirmUpdate: "Update this plugin? Permissions needed:",
      result: "Result",
      linkInstall: "Install from link",
      linkPlaceholder:
        "Paste plugin link (https://…, optional #sha256=…)",
      fileImport: "Import from file",
      checkUpdates: "Check for updates", update: "Update",
      updateAvailable: "Update available:",
      upToDate: "Up to date",
      installedOk: "Installed", updatedOk: "Updated",
      source: "Source: ",
      errHttps: "Link must use HTTPS",
      errLink: "Invalid link",
      errShaFormat:
        "Invalid sha256 in link (64 hex chars required)",
      errShaMismatch: "sha256 mismatch, rejected",
      errTooLarge:
        "Plugin exceeds the 256KB limit, rejected",
      errBadPackage: "Invalid plugin package",
      errSignature: "Signature verification failed, rejected",
      errDeclaration: "Declaration check failed",
      errDownload: "Download failed (network or CORS)",
      errFileType:
        "Only .mplugin or .moment-plugin.js files are supported",
      errDowngrade:
        "Older than the installed version; downgrade rejected",
      errIndex: "Failed to fetch or parse the store index",
      errMismatch:
        "Plugin does not match the store entry, rejected",
      ui: "UI control", relay: "Connect AI assistant",
      readDesc: "View notes and status, except locked notes",
      writeDesc: "Create and edit notes, except locked notes",
      opsDesc: "Backup, cleanup and diagnostics",
      uiDesc: "Tap/type for you, except confirmations",
      runStatus: "Running status",
      permScopeNote: "These four layers bind AI and plugins only; app permissions live in Settings.",
      relayPaired: "Paired", relayUnpaired: "Not paired",
      relayConnected: "Connected",
      relayConnecting: "Connecting",
      relayUnavailable: "Not available on Web yet",
      pair: "Start pairing", unpair: "Disconnect",
      confirmRemove:
        "Remove this plugin and clear its isolated data?",
      opDone: "Done",
      opUnavailable: "Not available on Web",
      opFailed: "Failed", opQueued: "Queued for host execution",
      confirmDeletePermanent:
        "Permanently delete this note? This cannot be undone.",
      uiDrive: "UI-control declaration: ",
      back: "Back", plugins: "Plugins",
      fingerprint: "Device fingerprint",
      disconnectNote: "Disconnecting revokes this pairing at once; pair again to reconnect.",
      heroNote: "Start pairing here and tick the capabilities to grant. The AI assistant and plugins share this grant; note bodies are end-to-end encrypted and unreadable to the relay.",
      permNote: "View is required; this grid shows the paired effective set (desired ∩ pairing cap). When paired, tap a tile to adjust; when unpaired, tick scopes in pairing above.",
      enabled: "Enabled", disabled: "Disabled",
      detail: "Details", declaredPerms: "Permissions needed",
      granted: "Granted", notGranted: "Not granted",
      signed: "Signed", network: "Connects to: ",
      networkNote: "For now it only prepares content; it does not go online directly.",
      storeEmpty: "No plugins available. Refresh to retry.",
      installedEmpty: "No plugins installed yet. Get some from the store.",
      refresh: "Refresh store",
      otherInstall: "Other ways to install",
      queueTitle: "Offline queue",
      queueEmpty: "Queue is empty",
      queueNote: "On Web, queued commands run in order while the page is open or returns to the foreground; closing the tab pauses them and reopening resumes. Expired commands are dropped, not replayed.",
      queuePending: "Pending", queueDone: "Done",
      queueFailed: "Failed", queueExpired: "Expired",
      recentCalls: "Recent calls",
      callsEmpty: "No calls yet. Run a plugin or pair an assistant and results will appear here.",
      callOk: "Succeeded", callFailed: "Not completed",
      notifyTitle: "Notifications",
      notifyNote: "While the page is open, results appear here; browser notifications need your permission and stop when the tab closes.",
      notifyGranted: "Browser notifications allowed",
      notifyDenied: "Browser notifications denied; enable them in site settings",
      notifyDefault: "Browser notifications not requested yet",
      notifyAsk: "Request notification permission",
      automationTitle: "Automation",
      shortcutsNote: "Shortcuts automation is iOS-only and has no Web entry; on iPhone/iPad it can run the ops suite, pull offline commands, or run a plugin on schedule, charging, or arrival.",
      continuedNote: "Continued processing (start in foreground, keep running in background) is iOS-only; on Web long tasks run while the page stays open and stop when the tab closes.",
      pluginsSummary: "Installed {installed} · Enabled {enabled} · {updates} to update · Store {store}",
      subtitle: "Connect AI assistants, plugins and automation",
      weather: "Weather", weatherNote: "Installed · home weather source",
      recordsDiag: "Records & diagnostics", advanced: "Advanced",
      storeCount: "Store · {count}", installedCount: "Installed · {count}",
      advSummaryQueue: "Queue {pending} pending · {failed} failed",
      firstCall: "Latest: {source} · {tool} · {result}",
      runDisabled: "Disabled; enable it before running" },
    "ja-JP": { title: "Moment 拡張", store: "プラグインストア",
      installed: "インストール済み", install: "インストール",
      run: "実行", remove: "削除", close: "閉じる",
      empty: "なし", grants: "権限", read: "表示",
      write: "変更", ops: "保守", loading: "読み込み中…",
      failed: "失敗",
      confirmInstall: "このプラグインをインストールしますか？必要な権限：",
      confirmUpdate: "このプラグインを更新しますか？必要な権限：",
      result: "実行結果",
      linkInstall: "リンクからインストール",
      linkPlaceholder:
        "プラグインリンクを貼り付け（https://…、#sha256=… 可）",
      fileImport: "ファイルから読み込む",
      checkUpdates: "更新を確認", update: "更新",
      updateAvailable: "更新あり：", upToDate: "最新です",
      installedOk: "インストール済み", updatedOk: "更新済み",
      source: "ソース：",
      errHttps: "リンクは HTTPS 必須です",
      errLink: "リンクが無効です",
      errShaFormat: "リンク内の sha256 形式が無効です（64 桁の16進数）",
      errShaMismatch: "sha256 が一致しません。拒否しました",
      errTooLarge: "プラグインが 256KB 上限を超えています。拒否しました",
      errBadPackage: "プラグインパッケージ形式が無効です",
      errSignature: "署名検証に失敗しました。拒否しました",
      errDeclaration: "宣言チェックに失敗しました",
      errDownload: "ダウンロード失敗（ネットワークまたは CORS）",
      errFileType: ".mplugin または .moment-plugin.js のみ対応",
      errDowngrade: "インストール済みより古い版です。ダウングレードを拒否しました",
      errIndex: "ストア索引の取得または解析に失敗",
      errMismatch: "ストア項目と一致しません。拒否しました",
      ui: "UI 操作", relay: "AI アシスタントを接続",
      readDesc: "ノートと状態を表示（ロック中のメモを除く）", writeDesc: "ノートの作成と編集（ロック中のメモを除く）",
      opsDesc: "バックアップ、整理、診断", uiDesc: "確認画面を除き、タップと入力を代行",
      runStatus: "実行状態",
      permScopeNote: "四層は AI とプラグインのみを制限し、アプリ権限は設定にあります。",
      relayPaired: "ペアリング済み",
      relayUnpaired: "未ペアリング",
      relayConnected: "接続済み", relayConnecting: "接続中",
      relayUnavailable: "Web では未対応",
      pair: "ペアリング開始", unpair: "切断",
      confirmRemove:
        "このプラグインを削除し、隔離データを消去しますか？",
      opDone: "実行済み", opUnavailable: "Web では利用不可",
      opFailed: "実行失敗", opQueued: "ホスト実行待ち",
      confirmDeletePermanent:
        "このノートを完全に削除しますか？取り消せません。",
      uiDrive: "UI 操作宣言：",
      back: "戻る", plugins: "プラグイン",
      fingerprint: "デバイス指紋",
      disconnectNote: "切断すると現在のペアリングは即時失効します。再接続には再ペアリングが必要です。",
      heroNote: "ここでペアリングを開始し、付与する能力にチェックします。AI アシスタントとプラグインは同じ付与に従い、本文はエンドツーエンド暗号化され中継では読めません。",
      permNote: "表示は必須です。この格子はペアリング有効集（希望∩上限）を示します。ペアリング済みはタップで希望を調整、未ペアリングは上で選択してください。",
      enabled: "有効", disabled: "無効",
      detail: "詳細", declaredPerms: "必要な権限",
      granted: "付与済み", notGranted: "未付与",
      signed: "署名済み", network: "接続先：",
      networkNote: "現段階では送信内容の準備のみで、直接オンラインにはなりません。",
      storeEmpty: "利用可能なプラグインがありません。更新して再試行してください。",
      installedEmpty: "インストール済みプラグインがありません。ストアから入手してください。",
      refresh: "ストアを更新",
      otherInstall: "その他のインストール方法",
      queueTitle: "オフラインキュー",
      queueEmpty: "キューは空です",
      queueNote: "Web ではページを開いている間、または前面に戻ったときにキュー指令を順に実行します。タブを閉じると一時停止し、再度開くと再開します。期限切れは破棄され再実行されません。",
      queuePending: "待機中", queueDone: "完了",
      queueFailed: "失敗", queueExpired: "期限切れ",
      recentCalls: "最近の呼び出し",
      callsEmpty: "呼び出しはまだありません。プラグイン実行やペアリング後に結果が表示されます。",
      callOk: "成功", callFailed: "未完了",
      notifyTitle: "通知",
      notifyNote: "ページを開いている間、結果はここに表示されます。ブラウザ通知には許可が必要で、タブを閉じると止まります。",
      notifyGranted: "ブラウザ通知は許可済み",
      notifyDenied: "ブラウザ通知は拒否されています。サイト設定で有効化してください",
      notifyDefault: "ブラウザ通知は未リクエスト",
      notifyAsk: "通知許可をリクエスト",
      automationTitle: "自動化",
      shortcutsNote: "ショートカット自動化は iOS 専用で Web には入口がありません。iPhone/iPad ではスケジュール・充電・到着で運用スイート、オフライン指令取得、指定プラグイン実行ができます。",
      continuedNote: "継続処理（前面で開始し背景で続行）は iOS 専用です。Web ではページを開いている間だけ実行され、タブを閉じると中断します。",
      pluginsSummary: "インストール済み {installed} · 有効 {enabled} · 更新 {updates} · ストア {store} 件",
      subtitle: "AI アシスタント、プラグイン、自動化を接続",
      weather: "天気", weatherNote: "インストール済み · ホーム天気ソース",
      recordsDiag: "記録と診断", advanced: "詳細",
      storeCount: "ストア {count} 件", installedCount: "インストール済み {count} 件",
      advSummaryQueue: "キュー待機 {pending} · 失敗 {failed}",
      firstCall: "最新：{source} · {tool} · {result}",
      runDisabled: "無効です。有効化してから実行してください" },
    "ko-KR": { title: "Moment 확장", store: "플러그인 스토어",
      installed: "설치됨", install: "설치", run: "실행",
      remove: "제거", close: "닫기", empty: "없음",
      grants: "권한", read: "보기", write: "수정",
      ops: "유지", loading: "로딩 중…", failed: "실패",
      confirmInstall: "이 플러그인을 설치할까요? 필요한 권한:",
      confirmUpdate: "이 플러그인을 업데이트할까요? 필요한 권한:",
      result: "실행 결과",
      linkInstall: "링크에서 설치",
      linkPlaceholder: "플러그인 링크 붙여넣기(https://…, #sha256=… 가능)",
      fileImport: "파일에서 가져오기",
      checkUpdates: "업데이트 확인", update: "업데이트",
      updateAvailable: "업데이트 가능:", upToDate: "최신 버전입니다",
      installedOk: "설치됨", updatedOk: "업데이트됨",
      source: "출처: ",
      errHttps: "링크는 HTTPS여야 합니다",
      errLink: "링크가 유효하지 않습니다",
      errShaFormat: "링크의 sha256 형식이 잘못되었습니다(16진수 64자 필요)",
      errShaMismatch: "sha256이 일치하지 않아 거부했습니다",
      errTooLarge: "플러그인이 256KB 제한을 초과해 거부했습니다",
      errBadPackage: "플러그인 패키지 형식이 잘못되었습니다",
      errSignature: "서명 검증에 실패해 거부했습니다",
      errDeclaration: "선언 검사에 실패했습니다",
      errDownload: "다운로드 실패(네트워크 또는 CORS)",
      errFileType: ".mplugin 또는 .moment-plugin.js 파일만 지원합니다",
      errDowngrade: "설치된 버전보다 오래되어 다운그레이드를 거부했습니다",
      errIndex: "스토어 색인을 가져오거나 해석하지 못했습니다",
      errMismatch: "스토어 항목과 일치하지 않아 거부했습니다",
      ui: "UI 조작", relay: "AI 어시스턴트 연결",
      readDesc: "노트와 상태 보기, 잠긴 노트 제외", writeDesc: "노트 생성 및 편집, 잠긴 노트 제외",
      opsDesc: "백업, 정리 및 진단", uiDesc: "확인 화면을 제외하고 대신 탭하고 입력",
      runStatus: "실행 상태",
      permScopeNote: "네 단계는 AI와 플러그인만 제한하며, 앱 권한은 설정에 있습니다.",
      relayPaired: "페어링됨", relayUnpaired: "페어링 안 됨",
      relayConnected: "연결됨", relayConnecting: "연결 중",
      relayUnavailable: "Web에서는 아직 지원 안 함",
      pair: "페어링 시작", unpair: "연결 해제",
      confirmRemove:
        "이 플러그인을 제거하고 격리 데이터를 지울까요?",
      opDone: "실행됨", opUnavailable: "Web에서 사용할 수 없음",
      opFailed: "실행 실패", opQueued: "호스트 실행 대기 중",
      confirmDeletePermanent:
        "이 노트를 영구 삭제할까요? 되돌릴 수 없습니다.",
      uiDrive: "UI 조작 선언: ",
      back: "뒤로", plugins: "플러그인",
      fingerprint: "기기 지문",
      disconnectNote: "연결을 해제하면 현재 페어링이 즉시 만료되며 다시 페어링해야 합니다.",
      heroNote: "여기서 페어링을 시작하고 부여할 기능을 선택하세요. AI 어시스턴트와 플러그인은 같은 부여를 따르며 본문은 종단 간 암호화되어 중계에서 읽을 수 없습니다.",
      permNote: "보기는 필수이며 이 격자는 페어링 유효 집합(희망∩상한)을 보여줍니다. 페어링 후 탭해 조정하고, 미페어링 시 위에서 선택하세요.",
      enabled: "사용 중", disabled: "사용 안 함",
      detail: "세부 정보", declaredPerms: "필요한 권한",
      granted: "부여됨", notGranted: "부여 안 됨",
      signed: "서명됨", network: "연결 대상: ",
      networkNote: "현재는 보낼 내용만 준비하며 직접 온라인에 연결하지 않습니다.",
      storeEmpty: "사용 가능한 플러그인이 없습니다. 새로고침해 다시 시도하세요.",
      installedEmpty: "설치된 플러그인이 없습니다. 스토어에서 설치하세요.",
      refresh: "스토어 새로고침",
      otherInstall: "다른 설치 방법",
      queueTitle: "오프라인 대기열",
      queueEmpty: "대기열이 비어 있습니다",
      queueNote: "Web에서는 페이지가 열려 있거나 전경으로 돌아올 때 대기 명령을 순서대로 실행합니다. 탭을 닫으면 일시 중지되고 다시 열면 재개됩니다. 만료된 명령은 버려지며 다시 실행되지 않습니다.",
      queuePending: "대기 중", queueDone: "완료",
      queueFailed: "실패", queueExpired: "만료됨",
      recentCalls: "최근 호출",
      callsEmpty: "아직 호출이 없습니다. 플러그인을 실행하거나 페어링하면 결과가 표시됩니다.",
      callOk: "성공", callFailed: "완료되지 않음",
      notifyTitle: "알림",
      notifyNote: "페이지가 열려 있는 동안 결과가 여기에 표시됩니다. 브라우저 알림은 권한이 필요하며 탭을 닫으면 중단됩니다.",
      notifyGranted: "브라우저 알림 허용됨",
      notifyDenied: "브라우저 알림 거부됨. 사이트 설정에서 켜세요",
      notifyDefault: "브라우저 알림 미요청",
      notifyAsk: "알림 권한 요청",
      automationTitle: "자동화",
      shortcutsNote: "단축어 자동화는 iOS 전용이며 Web에는 진입점이 없습니다. iPhone/iPad에서는 일정·충전·도착 시 운영 도구 실행, 오프라인 명령 가져오기, 지정 플러그인 실행이 가능합니다.",
      continuedNote: "지속 처리(전경에서 시작해 배경에서 계속)는 iOS 전용입니다. Web에서는 페이지가 열려 있는 동안만 실행되며 탭을 닫으면 중단됩니다.",
      pluginsSummary: "설치됨 {installed} · 사용 중 {enabled} · 업데이트 {updates} · 스토어 {store}개",
      subtitle: "AI 어시스턴트, 플러그인, 자동화 연결",
      weather: "날씨", weatherNote: "설치됨 · 홈 날씨 소스",
      recordsDiag: "기록 및 진단", advanced: "고급",
      storeCount: "스토어 {count}개", installedCount: "설치됨 {count}개",
      advSummaryQueue: "대기열 {pending} 대기 · {failed} 실패",
      firstCall: "최근: {source} · {tool} · {result}",
      runDisabled: "사용 안 함 상태입니다. 먼저 사용으로 바꾸세요" },
  };
  const load = (k, d) => {
    try { return JSON.parse(localStorage.getItem(k)) || d; }
    catch (_) { return d; }
  };
  const save = (k, v) =>
    localStorage.setItem(k, JSON.stringify(v));
  const esc = (s) => String(s ?? "").replace(/[&<>"]/g,
    (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;",
      '"': "&quot;" }[c]));
  const err = (code, message) =>
    Object.assign(new Error(message || code), { code });
  const parseSemver = (s) => {
    const m = /^(\d+)\.(\d+)\.(\d+)$/.exec(String(s || ""));
    return m ? [+m[1], +m[2], +m[3]] : null;
  };
  const cmpSemver = (a, b) => {
    const pa = parseSemver(a), pb = parseSemver(b);
    if (!pa || !pb) return null;
    for (let i = 0; i < 3; i++)
      if (pa[i] !== pb[i]) return pa[i] < pb[i] ? -1 : 1;
    return 0;
  };
  // 最近调用账（高级记录组单源）：插件运行逐
  // 工具调用与 relay 分发共用此账，上限 50。
  function recordCall(source, tool, ok, code) {
    const calls = load(LS_CALLS, []);
    calls.unshift({ ts: Date.now(), source, tool,
      ok: !!ok, code: code || (ok ? "ok" : "failed") });
    save(LS_CALLS, calls.slice(0, 50));
  }

  function openPanel(opts) {
    const t = STR[opts.lang] || STR["zh-CN"];
    const locName = (p) => (p && p.nameI18n
      && (p.nameI18n[opts.lang] || p.nameI18n["zh-CN"]))
      || (p && p.name) || "";
    const locDesc = (p) => (p && p.descriptionI18n
      && (p.descriptionI18n[opts.lang]
        || p.descriptionI18n["zh-CN"]))
      || (p && p.description) || "";
    // 共享文案单源：lang/<code>.json bridge.*/
    // tool.*；拉取失败 L 为空，toolLabel 回落
    // 层名摘要（不直显工具名）。
    let L = {};
    const lt = (key, fallback) => L[key] || fallback || key;
    const tf = (tpl, vars) => String(tpl).replace(
      /\{(\w+)\}/g, (_, k) => vars[k] ?? "");
    const toolLabel = (name) => L["tool." + name]
      || t[H.toolLayer ? H.toolLayer(name) : "read"]
      || t.read;
    let plugins = load(LS_PLUGINS, {});
    // 旧独立 grants 账退役：授权只认配对勾选，
    // 存量勾选不继承（注销重配算首次、同 iOS）。
    try {
      localStorage.removeItem(
        "moment_web_plugin_grants_v1");
    } catch (_) {}
    // 授权实时认配对有效集单源：bootstrap 注入
    // grantsProvider 优先，回落 relay 现读
    // scopes；未配对全假（只读插件亦拒），配对/
    // 调整后即时生效不重开面板。
    const liveGrants = () => {
      if (opts.grantsProvider)
        return opts.grantsProvider();
      const st = relayState();
      const scopes = (st && st.scopes) || [];
      return { read: scopes.includes("read"),
        write: scopes.includes("write"),
        ops: scopes.includes("ops"),
        ui: scopes.includes("ui") };
    };
    let updates = {};
    let storeEntries = null;
    let storeError = null;
    let busy = false;
    let view = "home"; // home | plugins | advanced
    let tab = Object.keys(plugins).length
      ? "installed" : "store";
    let category = "all";
    let showOther = false;
    let detailId = null;
    const log = (msg) => opts.onLog && opts.onLog(msg);
    const ERR_TEXT = {
      plugin_link_https_only: t.errHttps,
      plugin_link_invalid: t.errLink,
      plugin_sha_format_invalid: t.errShaFormat,
      plugin_sha_mismatch: t.errShaMismatch,
      plugin_script_too_large: t.errTooLarge,
      plugin_bad_package: t.errBadPackage,
      plugin_signature_invalid: t.errSignature,
      plugin_declaration_rejected: t.errDeclaration,
      plugin_download_failed: t.errDownload,
      plugin_file_type_rejected: t.errFileType,
      plugin_downgrade_rejected: t.errDowngrade,
      plugin_index_invalid: t.errIndex,
      plugin_index_fetch_failed: t.errIndex,
      plugin_index_mismatch: t.errMismatch,
    };
    const errText = (ex) => {
      const code = ex && ex.code;
      let msg = ERR_TEXT[code]
        || (ex && ex.message) || String(ex);
      if (code === "plugin_declaration_rejected"
          && ex.message && ex.message !== code)
        msg += "：" + ex.message;
      return t.failed + ": " + msg
        + (code ? " (" + code + ")" : "");
    };
    document.getElementById("mn-plugin-panel")?.remove();
    const root = document.createElement("div");
    root.id = "mn-plugin-panel";
    root.setAttribute("role", "dialog");
    root.style.cssText = "position:fixed;inset:0;z-index:7000;"
      + "background:rgba(0,0,0,.35);display:flex;"
      + "align-items:flex-end;justify-content:center";
    root.innerHTML = `<style>
      #mn-plugin-panel button{font:inherit;color:inherit;
        background:rgba(128,128,128,.14);
        border:.5px solid rgba(128,128,128,.35);
        border-radius:999px;padding:6px 14px;cursor:pointer}
      #mn-plugin-panel button:disabled{opacity:.45;cursor:default}
      #mn-plugin-panel input[type=url]{font:inherit;color:inherit;
        background:rgba(128,128,128,.1);
        border:.5px solid rgba(128,128,128,.35);
        border-radius:10px;padding:6px 10px}
      </style><div style="background:var(--primary-bg,#fff);
      color:var(--text-main,#111);width:min(var(--sheet-cap,600px),100%);
      max-height:88vh;overflow:auto;border-radius:24px 24px 0 0;
      padding:20px;box-sizing:border-box">
      <div style="display:flex;justify-content:space-between;
        align-items:center">
        <strong data-role="panel-title" style="font-size:17px">
          ${esc(t.title)}</strong>
        <button data-act="close">${esc(t.close)}</button></div>
      <div data-role="body" style="margin-top:12px">
        ${esc(t.loading)}</div>
      <pre data-role="result" style="white-space:pre-wrap;
        font-size:12px"></pre></div>`;
    document.body.appendChild(root);
    const bodyEl = root.querySelector("[data-role=body]");
    const resultEl = root.querySelector("[data-role=result]");
    const titleEl = root.querySelector(
      "[data-role=panel-title]");
    const showResult = (v) => {
      resultEl.textContent = t.result + "\n"
        + (typeof v === "string" ? v
          : JSON.stringify(v, null, 2));
    };
    async function guarded(src, fn) {
      if (busy) return;
      busy = true;
      try { await fn(); }
      catch (ex) {
        log("plugin install failed src=" + src
          + " code=" + (ex.code || ex.message || ex));
        showResult(errText(ex));
      } finally { busy = false; }
    }
    async function downloadSource(url) {
      if (url.protocol !== "https:")
        throw err("plugin_link_https_only");
      let resp;
      try { resp = await fetch(url.href); }
      catch (_) { throw err("plugin_download_failed"); }
      if (!resp.ok) throw err("plugin_download_failed",
        "http " + resp.status);
      const limit = H.LIMITS.scriptBytes;
      const declared = +(resp.headers.get("content-length") || 0);
      if (declared > limit)
        throw err("plugin_script_too_large");
      let bytes;
      if (resp.body && resp.body.getReader) {
        const reader = resp.body.getReader();
        const chunks = []; let total = 0;
        for (;;) {
          const { done, value } = await reader.read();
          if (done) break;
          total += value.length;
          if (total > limit) {
            await reader.cancel().catch(() => {});
            throw err("plugin_script_too_large");
          }
          chunks.push(value);
        }
        bytes = new Uint8Array(total);
        let off = 0;
        for (const c of chunks) { bytes.set(c, off); off += c.length; }
      } else {
        bytes = new Uint8Array(await resp.arrayBuffer());
        if (bytes.length > limit)
          throw err("plugin_script_too_large");
      }
      try {
        return new TextDecoder("utf-8", { fatal: true })
          .decode(bytes);
      } catch (_) { throw err("plugin_bad_package", "not utf8"); }
    }
    // 权限用户话清单：按层分组、工具名经
    // tool.* 映射，未授层点名（有效集交集）。
    function permLines(m) {
      const grants = liveGrants();
      const byLayer = {};
      for (const tool of m.tools || []) {
        const layer = H.toolLayer
          ? H.toolLayer(tool) : "read";
        (byLayer[layer] = byLayer[layer] || [])
          .push(toolLabel(tool));
      }
      const lines = ["read", "write", "ops"]
        .filter((layer) => byLayer[layer])
        .map((layer) => t[layer] + "："
          + byLayer[layer].join("、")
          + (!grants[layer]
            ? "（" + t.notGranted + "）" : ""));
      if ((m.uiDrive || []).length)
        lines.push(t.ui + "："
          + m.uiDrive.map((u) => lt(
            "bridge.plugin_uidrive_" + u, u)).join("、")
          + (!grants.ui
            ? "（" + t.notGranted + "）" : ""));
      if ((m.network || []).length)
        lines.push(t.network + m.network.join(", ")
          + "。" + t.networkNote);
      return lines;
    }
    async function installChain(source, o) {
      const bytes = new TextEncoder().encode(source);
      if (bytes.length > H.LIMITS.scriptBytes)
        throw err("plugin_script_too_large");
      if (o.expectedSha) {
        const sha = await H.sha256Hex(bytes);
        if (sha !== o.expectedSha)
          throw err("plugin_sha_mismatch");
      }
      const pkg = H.parsePackage(source);
      const m = pkg.manifest;
      if (!parseSemver(m.version)
          || !Array.isArray(m.tools)
          || String(m.apiVersion).split(".")[0]
            !== H.REGISTRY.apiVersion.split(".")[0])
        throw err("plugin_bad_package",
          "version/tools/apiVersion invalid");
      await H.verifyPackage(pkg);
      H.declarationCheck(m);
      if (o.entry) {
        const mismatch =
          H.indexEntryMismatch(o.entry, m);
        if (mismatch.length) {
          log("plugin index mismatch fields="
            + mismatch.join(",")
            + " src=plugin-panel");
          throw err("plugin_index_mismatch",
            mismatch.join(","));
        }
      }
      const existing = plugins[m.id];
      if (existing
          && cmpSemver(m.version,
               existing.manifest.version) < 0)
        throw err("plugin_downgrade_rejected");
      const keyChanged = existing
        && existing.manifest.publicKey !== m.publicKey;
      const head = o.isUpdate && !keyChanged
        ? t.confirmUpdate : t.confirmInstall;
      if (!confirm(head + "\n" + m.name + " " + m.version
          + " · " + m.author + "\n"
          + permLines(m).join("\n") + "\n"
          + t.source + o.sourceLabel)) return null;
      const display = o.entry ? {
        name: o.entry.name,
        description: o.entry.description,
        nameI18n: o.entry.nameI18n,
        descriptionI18n: o.entry.descriptionI18n,
        icon: o.entry.icon || null,
      } : (existing && existing.display) || null;
      plugins[m.id] = { manifest: m, source, display,
        enabled: existing
          ? existing.enabled !== false : true };
      save(LS_PLUGINS, plugins);
      delete updates[m.id];
      log("plugin install id=" + m.id + " version="
        + m.version + " src=" + o.src);
      return m;
    }
    async function installFromLink(raw) {
      let url;
      try { url = new URL(String(raw || "").trim()); }
      catch (_) { throw err("plugin_link_invalid"); }
      if (url.protocol !== "https:")
        throw err("plugin_link_https_only");
      let expectedSha = null;
      const frag = new URLSearchParams(url.hash.slice(1));
      if (frag.has("sha256")) {
        expectedSha = frag.get("sha256").toLowerCase();
        if (!/^[0-9a-f]{64}$/.test(expectedSha))
          throw err("plugin_sha_format_invalid");
      }
      url.hash = "";
      const source = await downloadSource(url);
      return installChain(source, { expectedSha, src: "link",
        sourceLabel: url.origin + url.pathname });
    }
    async function installFromFile(file) {
      const name = file.name || "";
      const lower = name.toLowerCase();
      if (!lower.endsWith(".mplugin")
          && !lower.endsWith(".moment-plugin.js"))
        throw err("plugin_file_type_rejected");
      if (file.size > H.LIMITS.scriptBytes)
        throw err("plugin_script_too_large");
      let source;
      try {
        source = new TextDecoder("utf-8", { fatal: true })
          .decode(await file.arrayBuffer());
      } catch (_) { throw err("plugin_bad_package", "not utf8"); }
      return installChain(source, { src: "file",
        sourceLabel: name });
    }
    async function fetchIndex() {
      let index;
      try {
        const resp = await fetch(INDEX_URL);
        if (!resp.ok) throw err("plugin_index_fetch_failed");
        index = await resp.json();
      } catch (ex) {
        throw ex.code ? ex : err("plugin_index_fetch_failed");
      }
      if (!index || index.version !== 1
          || !Array.isArray(index.plugins))
        throw err("plugin_index_invalid");
      return index.plugins.filter((p) => {
        const okEntry = p && p.id && p.name
          && parseSemver(p.version)
          && typeof p.url === "string"
          && p.url.startsWith("https://")
          && /^[0-9a-f]{64}$/.test(p.sha256 || "");
        if (!okEntry)
          log("plugin index entry skipped id="
            + (p && p.id) + " src=plugin-index");
        return okEntry;
      });
    }
    function refreshUpdates(entries) {
      updates = {};
      for (const p of entries) {
        const cur = plugins[p.id];
        if (cur && cmpSemver(p.version,
            cur.manifest.version) > 0)
          updates[p.id] = p;
      }
      return updates;
    }
    async function loadStore(force) {
      if (storeEntries && !force) return storeEntries;
      try {
        storeEntries = await fetchIndex();
        storeError = null;
        refreshUpdates(storeEntries);
      } catch (ex) {
        storeError = ex;
        if (!storeEntries) storeEntries = [];
      }
      return storeEntries;
    }
    async function updateFromEntry(entry) {
      const source = await downloadSource(new URL(entry.url));
      return installChain(source, {
        expectedSha: entry.sha256, entry, isUpdate: true,
        src: "update", sourceLabel: entry.url });
    }
    // AI 四层 2×2 格（扩展融合，与 iOS 同路径同色）：
    // 查看 eye 蓝 / 修改 edit 粉 / 维护 wrench 青 /
    // 界面操控 navigation 橙；图标路径与 icons.rs
    // 同源字面，色认令牌回落值。
    const CAP_ICONS = {
      read: ["var(--color-accent,#007aff)",
        "M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7-10-7-10-7Z|M12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6Z"],
      write: ["var(--cat-create,#d6336c)",
        "M17 3a2.828 2.828 0 1 1 4 4L7.5 20.5 2 22l1.5-5.5L17 3z"],
      ops: ["var(--cat-diag,#008080)",
        "M14.7 6.3a4.5 4.5 0 0 0-6 6L3 18l3 3 5.7-5.7a4.5 4.5 0 0 0 6-6L14 13l-3-3z"],
      ui: ["var(--color-warning,#ff9500)",
        "M22 2 11 13|M22 2l-7 20-4-9-9-4z"],
    };
    const capSvg = (layer) => {
      const [color, d] = CAP_ICONS[layer];
      const paths = d.split("|").map((seg) =>
        `<path d="${seg}" stroke="${color}" stroke-width="2.2"`
        + ` stroke-linecap="round" stroke-linejoin="round"`
        + ` fill="none"/>`).join("");
      return `<svg viewBox="0 0 24 24" width="22" height="22"`
        + ` fill="none" aria-hidden="true">${paths}</svg>`;
    };
    // 卸载清隔离区：插件数据仓条目 + 前缀键 +
    // events 订阅（owner=id）+ queue 条目
    // （owner/pluginId=id），回清除计数记 Diag。
    function clearPluginData(id) {
      let cleared = 0;
      const data = load(LS_PLUGIN_DATA, {});
      if (data && typeof data === "object" && id in data) {
        delete data[id];
        save(LS_PLUGIN_DATA, data);
        cleared++;
      }
      const prefixes = ["moment_web_plugin_data_v1:" + id,
        "moment_web_plugin_data_" + id,
        "moment_plugin_" + id + "_"];
      for (let i = localStorage.length - 1; i >= 0; i--) {
        const k = localStorage.key(i);
        if (k && prefixes.some((p) => k.startsWith(p))) {
          localStorage.removeItem(k);
          cleared++;
        }
      }
      const events = load("moment_web_plugin_events_v1", null);
      if (events && events.subs) {
        let changed = false;
        for (const [sid, sub] of Object.entries(events.subs))
          if (sub && sub.owner === id) {
            delete events.subs[sid];
            cleared++;
            changed = true;
          }
        if (changed)
          save("moment_web_plugin_events_v1", events);
      }
      const queue = load(LS_QUEUE, null);
      if (Array.isArray(queue)) {
        const kept = queue.filter((e) => !(e
          && (e.owner === id || e.pluginId === id)));
        if (kept.length !== queue.length) {
          cleared += queue.length - kept.length;
          save(LS_QUEUE, kept);
        }
      }
      return cleared;
    }
    async function processSideOps(out) {
      let memos = out.memos || [];
      const forward = [];
      const notes = [];
      // side-op 回执分档（一期契约）：done 只
      // 认已真执行；转发宿主待执行记 queued，
      // 无通道 unavailable，失败 failed。呈现
      // 文案与 receipts 同源，不先报 done。
      const receipts = [];
      const note = (name, status, suffix) => {
        receipts.push({ op: name, status });
        const label = status === "done" ? t.opDone
          : status === "queued" ? t.opQueued
          : status === "unavailable" ? t.opUnavailable
          : t.opFailed;
        notes.push(name + ": " + label
          + (suffix ? " (" + suffix + ")" : ""));
      };
      const snapMemos = (opts.snapshot
        && opts.snapshot.memos) || [];
      const restoreMemo = (id) => {
        if (memos.some((m) => m.id === id)) return;
        const orig = snapMemos.find((m) => m.id === id);
        if (orig) memos = [...memos,
          JSON.parse(JSON.stringify(orig))];
      };
      for (const op of out.ops || []) {
        const name = op.op || op.tool || "";
        const id = op.id || op.memoId || "";
        if (name === "settings_set_language"
            || name === "set_language") {
          const code = op.code || op.language || "";
          if (!LANG_CODES.includes(code)) {
            notes.push(name + ": " + t.opFailed
              + " (" + code + ")");
          } else if (opts.onApply) {
            forward.push(op);
            note(name, "queued");
          } else {
            localStorage.setItem("moment_lang", code);
            note(name, "done", "next launch");
          }
        } else if (name === "settings_set_toggle"
            || name === "set_toggle") {
          if (op.key !== "diagAutodel"
              || typeof op.value !== "boolean") {
            notes.push(name + ": " + t.opFailed
              + " (" + (op.key || "") + ")");
          } else if (opts.onApply) {
            forward.push(op);
            note(name, "queued");
          } else {
            localStorage.setItem("moment_diag_autodel_v1",
              op.value ? "1" : "0");
            note(name, "done");
          }
        } else if (name === "settings_clear_weather_key"
            || name === "clear_weather_key") {
          // host 已清自填覆盖键；部署注入仍在
          // 时来源回 bundle，如实标注不假清。
          if (opts.onApply) {
            forward.push(op);
            note(name, "queued", "bundle key unchanged");
          } else {
            note(name, "done", "bundle key unchanged");
          }
        } else if (name === "delete_permanent"
            || name === "notes_delete_permanent") {
          const orig = snapMemos.find((m) => m.id === id);
          if (!orig || !orig.deletedAt) {
            restoreMemo(id);
            notes.push(name + ": " + t.opFailed
              + " (" + id + ")");
          } else if (!confirm(t.confirmDeletePermanent
              + "\n" + (orig.title || id))) {
            restoreMemo(id);
            notes.push(name + ": " + t.opFailed
              + " (cancelled)");
          } else {
            restoreMemo(id);
            if (opts.onApply) {
              forward.push(op);
              note(name, "queued");
            } else {
              note(name, "unavailable");
            }
          }
        } else if (name === "editor_open"
            || name === "editor_focus_block"
            || name === "editor_save_now"
            || name === "open_editor") {
          if (opts.onNavigate) {
            // 运行期已经 editorNav hook 真执行
            // 并回执（无回执 host 已拒），此处
            // 只呈现不重复导航。
            note(name, "done");
          } else {
            if (opts.onApply) forward.push(op);
            note(name, "unavailable");
          }
        } else if (name === "backup_restore_snapshot"
            || name === "restore_snapshot") {
          const snaps = (opts.snapshot
            && opts.snapshot.backupSnapshots) || [];
          const known = snaps.some((s) => s
            && (s.id === op.snapshotId
              || s.snapshotId === op.snapshotId));
          if (known && opts.onRestoreSnapshot) {
            // 运行期已经 backupRestore hook 执行。
            note(name, "done");
          } else {
            if (opts.onApply) forward.push(op);
            note(name, "unavailable");
          }
        } else if (name.startsWith("rescue_")
            || name.startsWith("ops_")) {
          // host 本地账形态运行期已执行（清
          // Cache Storage/救援布防/OPS 账），
          // panel 只呈现并记行，不重复执行；
          // 无宿主通道的如实面在 host 回码与
          // capabilities 标注，不在此假报。
          // host 本地账已执行者（ops 命令/刷新
          // 落账）记 done；rescue 类含宿主待执
          // 行面记 queued，不一律报 done。
          const doneLocal = name === "ops_refresh"
            || name === "ops_command_issue"
            || name === "ops_command_revoke";
          log("plugin op " + name + " "
            + (doneLocal ? "done" : "queued")
            + " (host local) src=plugin-panel");
          note(name, doneLocal ? "done" : "queued");
        } else {
          forward.push(op);
          receipts.push({ op: name, status: "queued" });
        }
      }
      return { memos, forward, notes, receipts };
    }
    const card = (inner) =>
      `<div style="border:.5px solid rgba(128,128,128,.3);
        border-radius:16px;padding:14px;margin-bottom:12px">
        ${inner}</div>`;
    const note = (s) =>
      `<div style="font-size:12px;opacity:.65;margin-top:6px">
        ${esc(s)}</div>`;
    const head = (s) =>
      `<div style="font-weight:700;font-size:15px">${esc(s)}</div>`;
    function row(name, desc, meta, buttons, extra) {
      return `<div style="padding:12px 0;border-bottom:
        .5px solid rgba(128,128,128,.3)">
        <div style="font-weight:600">${esc(name)}</div>
        <div style="font-size:13px;opacity:.75">
          ${esc(desc)}</div>
        <div style="font-size:12px;opacity:.6">${esc(meta)}</div>
        <div style="margin-top:8px;display:flex;gap:8px;
          flex-wrap:wrap;align-items:center">
          ${buttons}</div>${extra || ""}</div>`;
    }
    function detailHtml(m, desc) {
      return `<div data-role="detail" style="margin-top:8px;
        font-size:13px">
        ${desc ? `<div>${esc(desc)}</div>` : ""}
        <div style="font-weight:600;margin-top:8px">
          ${esc(t.declaredPerms)}</div>
        ${permLines(m).map((s) =>
          `<div style="opacity:.8">${esc(s)}</div>`).join("")}
        <div style="opacity:.6;margin-top:6px">
          ${esc(m.version)} · ${esc(m.author)} · ${esc(t.signed)}
        </div></div>`;
    }
    // relay 状态现读单一真源：opts.relay 的
    // getState/state 双读优先（注入面兼容），
    // 回落 MomentRelayClient.getState 现值，
    // 不认打开面板时的快照；皆无回 null 如实
    // 呈现未接入。
    function relayState() {
      const relay = opts.relay || null;
      if (relay) {
        const live = relay.getState
          ? relay.getState()
          : relay.state ? relay.state() : null;
        if (live) return live;
        if (relay.paired !== undefined
            || relay.connected !== undefined)
          return relay;
      }
      return global.MomentRelayClient
        ? global.MomentRelayClient.getState() : null;
    }
    // 最近调用合并账：插件调用账（LS_CALLS）
    // 与 relay recentCalls（AI 调用、封顶 20）
    // 按时间合并，高级记录面与主页摘要同读。
    function mergedCalls() {
      const local = load(LS_CALLS, []).map((c) => ({
        ts: c.ts || 0, source: c.source,
        tool: c.tool, ok: !!c.ok }));
      const st = relayState();
      const remote = ((st && st.recentCalls) || [])
        .map((c) => ({ ts: c.atMs || 0,
          source: "AI", tool: c.tool,
          ok: c.code === "ok" }));
      return [...local, ...remote]
        .sort((a, b) => b.ts - a.ts).slice(0, 50);
    }
    function queueCounts() {
      const local = load(LS_QUEUE, []);
      const counts = { pending: 0, done: 0,
        failed: 0, expired: 0 };
      for (const e of Array.isArray(local) ? local : [])
        if (e && counts[e.status] !== undefined)
          counts[e.status]++;
      const st = relayState();
      const remote = st && st.queueStatus;
      if (remote)
        for (const k of Object.keys(counts))
          counts[k] += remote[k] | 0;
      return { counts, local: Array.isArray(local)
        ? local : [] };
    }
    // AI 连接面持久挂载：mount 一次、节点随
    // 主页重渲染搬移不重建，配对会话勾选与
    // 连接面内部状态不因切视图/文案装载丢失；
    // 状态变化经 onState 回主页刷新 2×2 与
    // 入口摘要（连接面自身渲染认其闭包）。
    let connectionEl = null;
    function mountConnection() {
      if (!global.MomentConnection
          || !opts.connectionStrings) return null;
      if (!connectionEl) {
        connectionEl = document.createElement("div");
        connectionEl.setAttribute(
          "data-role", "connection");
        global.MomentConnection.mount(connectionEl, {
          strings: opts.connectionStrings,
          onLog: log,
          onState: (st) => {
            if (opts.onConnectionState)
              opts.onConnectionState(st);
            if (view === "home"
                && document.getElementById(
                  "mn-plugin-panel") === root)
              renderHome();
          },
        });
      }
      return connectionEl;
    }
    function render() {
      // 切视图前摘下连接面节点保活（innerHTML
      // 整替会销毁子节点，搬移回主页再挂回）。
      if (connectionEl && connectionEl.parentNode)
        connectionEl.remove();
      titleEl.textContent = view === "plugins"
        ? t.plugins : view === "advanced"
          ? t.runStatus : t.title;
      if (view === "plugins") renderPlugins();
      else if (view === "advanced") renderAdvanced();
      else renderHome();
    }
    function backBtn() {
      return `<button data-nav="home" style="margin-bottom:10px">
        ← ${esc(t.back)}</button>`;
    }
    function wireNav(scope) {
      scope.querySelectorAll("[data-nav]").forEach((el) =>
        el.onclick = () => {
          // 插件段商店/已安装行直达对应分段。
          if (el.dataset.tabTarget) tab = el.dataset.tabTarget;
          view = el.dataset.nav; render();
        });
    }
    // 主页段行（四段差项批）：标题+摘要+箭头，
    // 插件/高级段行共用，data-home-row 供断言。
    function homeRow(nav, tabTarget, title, meta) {
      return `<button data-nav="${nav}"`
        + (tabTarget
          ? ` data-tab-target="${tabTarget}"` : "")
        + ` data-home-row="${title}"
            style="width:100%;text-align:left;background:none;
              border:none;color:inherit;font:inherit;cursor:pointer;
              padding:10px 0;display:flex;align-items:center;gap:10px">
            <span style="flex:1"><strong>${esc(title)}</strong>
            ${note(meta)}</span><span aria-hidden="true">›</span>
          </button>`;
    }
    function renderHome() {
      if (connectionEl && connectionEl.parentNode)
        connectionEl.remove();
      const st = relayState();
      const grants = liveGrants();
      const connEl = mountConnection();
      const paired = !!(st && (st.paired
        || st.state === "paired"
        || st.state === "connected"));
      const connected = !!(st
        && (st.connected || st.state === "connected"));
      const status = !st ? t.relayUnavailable
        : connected ? t.relayConnected
        : paired ? t.relayPaired
        : st.state === "connecting" || st.state === "pairing"
          ? t.relayConnecting : t.relayUnpaired;
      const ids = Object.keys(plugins);
      const enabledN = ids.filter((id) =>
        plugins[id].enabled !== false).length;
      const { counts } = queueCounts();
      const first = mergedCalls()[0];
      bodyEl.innerHTML =
        // 页副标题（四段差项批）+ 连接段。
        `<div data-role="page-subtitle"
            style="font-size:13px;opacity:.7;margin:2px 0 4px">
            ${esc(lt("bridge.page_subtitle", t.subtitle))}</div>`
        // 连接面在位认 hero 唯一入口（connection
        // 单点呈现状态/配对/安全卡，权限只认
        // 下方 2×2，连接槽不复述摘要行）；
        // 未注入连接文案时回落状态摘要卡（配对/
        // 吊销安全面标记在位、动作认 opts.relay）。
        (connEl ? `<div data-role="connection-slot"></div>`
        : card(`<div style="display:flex;align-items:center;
            gap:10px">
            <span style="width:10px;height:10px;border-radius:50%;
              background:${connected ? "#34c759"
                : paired ? "#ff9f0a" : "rgba(128,128,128,.6)"}">
            </span>
            <strong data-role="status">${esc(status)}</strong>
            <span style="flex:1"></span>
            ${st ? `<button data-act="relay-toggle"
              data-safety="${paired
                ? "moment.safety.revoke"
                : "moment.safety.pairing"}">
              ${esc(paired ? t.unpair : t.pair)}</button>` : ""}
          </div>
          ${note(t.heroNote)}
          ${st && st.fingerprint
            ? note(t.fingerprint + " · " + st.fingerprint)
            : ""}
          ${paired ? note(t.disconnectNote) : ""}`))
        // AI 四层 2×2 格（扩展融合）：图标/色认
        // CAP_ICONS 同源字面，格面认配对有效集
        // 现值；已配对点格调整期望（updateScopes
        // 单写者、有效集=期望∩上限），未配对只
        // 读呈现、勾选只在配对会话内（data-grant
        // 只属连接面，不在此另立勾选账）。
        + card(head(t.grants)
          + `<div data-role="cap-grid"
              data-safety="moment.safety.config"
              style="display:grid;
              grid-template-columns:1fr 1fr;gap:10px;
              margin-top:8px">`
          + ["read", "write", "ops", "ui"].map((layer) => {
            const adjustable = paired && layer !== "read"
              && global.MomentRelayClient
              && global.MomentRelayClient.updateScopes;
            return `<button type="button" data-cap="${layer}"
              ${adjustable ? "" : "disabled"}
              aria-pressed="${!!grants[layer]}"
              style="display:block;padding:12px;text-align:left;
              border-radius:16px;border:0;font:inherit;
              color:inherit;
              background:var(--glass-content-bg,rgba(127,127,127,.12));
              cursor:${adjustable ? "pointer" : "default"};
              opacity:1">
              <span style="display:flex;align-items:center;gap:8px">
                ${capSvg(layer)}
                <strong>${esc(t[layer])}</strong>
                <span style="margin-left:auto;font-size:12px;
                  color:${grants[layer]
                    ? "var(--color-success,#34c759)"
                    : "var(--text-secondary,#888)"}">
                  ${esc(grants[layer]
                    ? t.granted : t.notGranted)}</span>
              </span>
              <span style="display:block;margin-top:6px;
                font-size:12px;opacity:.75">
                ${esc(lt("bridge.pair_cap_" + { read: "view",
                  write: "edit", ops: "maintain",
                  ui: "uidrive" }[layer] + "_note",
                  t[layer + "Desc"]))}</span>
            </button>`; }).join("")
          + `</div>`
          + note(t.permNote) + note(t.permScopeNote))
        // 插件段三行：天气（已安装呈现，配置
        // secret 不先行）/商店件数/已安装件数。
        + card(head(t.plugins)
          + note(tf(t.pluginsSummary, {
              installed: ids.length, enabled: enabledN,
              updates: Object.keys(updates).length,
              store: storeEntries ? storeEntries.length : "…" }))
          + `<div data-home-row="${esc(t.weather)}"
              style="padding:10px 0;display:flex;gap:10px">
              <span style="flex:1"><strong>${esc(t.weather)}</strong>
              ${note(t.weatherNote)}</span></div>`
          + homeRow("plugins", "store", t.store,
              tf(t.storeCount, { count: storeEntries
                ? storeEntries.length : "…" }))
          + homeRow("plugins", "installed", t.installed,
              tf(t.installedCount, { count: ids.length })
              + (Object.keys(updates).length
                ? " · " + Object.keys(updates).length
                  + " " + t.update : "")))
        // 高级段两行：自动化 / 记录与诊断，
        // 均入运行状态面（队列/通知/最近调用）。
        + card(head(t.advanced)
          + note(tf(t.advSummaryQueue, counts))
          + homeRow("advanced", "", t.automationTitle,
              t.shortcutsNote)
          + homeRow("advanced", "", t.recordsDiag,
              first ? tf(t.firstCall, {
                  source: first.source,
                  tool: toolLabel(first.tool),
                  result: first.ok ? t.callOk : t.callFailed })
                : t.callsEmpty));
      wireNav(bodyEl);
      if (connEl) {
        const slot = bodyEl.querySelector(
          "[data-role=connection-slot]");
        if (slot) slot.appendChild(connEl);
      }
      bodyEl.querySelectorAll("[data-cap]")
        .forEach((el) => el.onclick = () => {
          const layer = el.dataset.cap;
          const cur = relayState();
          const base = (cur && (cur.desiredScopes
            || cur.scopes)) || ["read"];
          const sel = base.includes(layer)
            ? base.filter((s) => s !== layer)
            : [...base, layer];
          if (!sel.includes("read")) sel.unshift("read");
          global.MomentRelayClient.updateScopes(sel);
          log("plugin scope adjust " + layer
            + " desired=" + sel.join(",")
            + " src=plugin-panel");
          renderHome();
        });
      const btn = bodyEl.querySelector(
        "[data-act=relay-toggle]");
      if (btn) btn.onclick = async () => {
        btn.disabled = true;
        try {
          await (paired ? opts.relay.onUnpair()
            : opts.relay.onPair());
          log("plugin relay " + (paired ? "unpair" : "pair")
            + " ok src=plugin-panel");
        } catch (ex) {
          log("plugin relay toggle failed "
            + (ex.code || ex.message || ex)
            + " src=plugin-panel");
          showResult(errText(ex));
        }
        render();
      };
    }
    function renderPlugins() {
      const ids = Object.keys(plugins);
      const seg = `<div style="display:flex;gap:8px">
        <button data-tab="installed" aria-pressed="${tab === "installed"}"
          style="${tab === "installed" ? "font-weight:700" : ""}">
          ${esc(lt("bridge.plugin_tab_installed_count",
            t.installed + " {count}").replace(
              "{count}", ids.length))
          }${Object.keys(updates).length
            ? " · " + Object.keys(updates).length + " "
              + esc(t.update) : ""}</button>
        <button data-tab="store" aria-pressed="${tab === "store"}"
          style="${tab === "store" ? "font-weight:700" : ""}">
          ${esc(lt("bridge.plugin_tab_store_count",
            t.store + " {count}").replace("{count}",
              storeEntries ? storeEntries.length : "…"))}
        </button></div>`;
      bodyEl.innerHTML = backBtn() + seg
        + `<div data-role="list" style="margin-top:8px">
            ${esc(t.loading)}</div>`;
      wireNav(bodyEl);
      bodyEl.querySelectorAll("[data-tab]").forEach((el) =>
        el.onclick = () => {
          tab = el.dataset.tab;
          detailId = null;
          renderPlugins();
        });
      if (tab === "installed") renderInstalled();
      else renderStore();
    }
    function wireUpdateButtons(scope) {
      scope.querySelectorAll("[data-update]")
        .forEach((el) => el.onclick = () =>
          guarded("update", async () => {
            const entry = updates[el.dataset.update];
            if (!entry) return;
            const m = await updateFromEntry(entry);
            if (m) {
              tab = "installed";
              renderPlugins();
              showResult(t.updatedOk + " " + m.name
                + " " + m.version);
            }
          }));
    }
    function renderInstalled() {
      const listEl = bodyEl.querySelector("[data-role=list]");
      const ids = Object.keys(plugins);
      const headHtml = `<div style="display:flex;
        justify-content:flex-end">
        <button data-act="check-updates">
          ${esc(t.checkUpdates)}</button></div>`;
      listEl.innerHTML = headHtml + (ids.length
        ? ids.map((id) => {
          const rec = plugins[id];
          const m = rec.manifest;
          const up = updates[id];
          const enabled = rec.enabled !== false;
          const badge = up
            ? `<span data-role="update-badge"
                style="font-size:12px;align-self:center">
                ${esc(t.updateAvailable)} ${esc(up.version)}</span>`
            : "";
          const disp = rec.display;
          return row(disp ? locName(disp) : m.name,
            disp ? locDesc(disp) : "",
            `${m.version} · ${m.author} · `
              + (enabled ? t.enabled : t.disabled),
            `<button data-run="${esc(id)}"
               ${enabled ? "" : "disabled"}>${esc(t.run)}</button>
             <label style="font-size:13px">
               <input type="checkbox" data-enable="${esc(id)}"
                 ${enabled ? "checked" : ""}>
               ${esc(enabled ? t.enabled : t.disabled)}</label>
             ${up ? `<button data-update="${esc(id)}"
               data-safety="moment.safety.install">
               ${esc(t.update)}</button>` : ""}${badge}
             <button data-detail="${esc(id)}">
               ${esc(t.detail)}</button>
             <button data-remove="${esc(id)}"
               data-safety="moment.safety.install">
               ${esc(t.remove)}</button>`,
            detailId === id
              ? detailHtml(m, disp ? locDesc(disp) : "")
              : "");
        }).join("")
        : `<div data-role="installed-empty"
            style="padding:16px 0;opacity:.7">
            ${esc(t.installedEmpty)}</div>`);
      listEl.querySelector("[data-act=check-updates]")
        .onclick = () => guarded("check-updates", async () => {
          await loadStore(true);
          if (storeError) throw storeError;
          renderPlugins();
          const n = Object.keys(updates).length;
          showResult(n
            ? Object.values(updates).map((p) =>
                t.updateAvailable + " " + locName(p)
                + " " + p.version).join("\n")
            : t.upToDate);
        });
      wireUpdateButtons(listEl);
      listEl.querySelectorAll("[data-enable]")
        .forEach((el) => el.onchange = () => {
          const id = el.dataset.enable;
          plugins[id].enabled = el.checked;
          save(LS_PLUGINS, plugins);
          log("plugin " + (el.checked ? "enable" : "disable")
            + " id=" + id + " src=plugin-panel");
          renderInstalled();
        });
      listEl.querySelectorAll("[data-detail]")
        .forEach((el) => el.onclick = () => {
          detailId = detailId === el.dataset.detail
            ? null : el.dataset.detail;
          renderInstalled();
        });
      listEl.querySelectorAll("[data-remove]")
        .forEach((el) => el.onclick = () => {
          const id = el.dataset.remove;
          const name = plugins[id]
            ? plugins[id].manifest.name : id;
          if (!confirm(t.confirmRemove + "\n" + name))
            return;
          const cleared = clearPluginData(id);
          delete plugins[id];
          delete updates[id];
          save(LS_PLUGINS, plugins);
          log("plugin remove id=" + id
            + " cleared=" + cleared + " src=plugin-panel");
          renderInstalled();
        });
      listEl.querySelectorAll("[data-run]")
        .forEach((el) => el.onclick = () =>
          runInstalled(el.dataset.run));
    }
    // moment.share 呈现钩子（275 合批接线）：
    // 开关认 LS_SHARE 现读默认关，声明认 manifest
    // share，门序/回码认 share.js createShare；
    // share.js 未装载回 undefined，宿主回
    // share_disabled 不假成功。呈现期间根层常驻
    // 安全面标记 data-safety="moment.safety.share"
    // （同 iOS 分享面标记），界面操控落点命中即
    // 拒；Diag 只记 completed/code 不记正文。
    function makeShareHook(manifest) {
      const S = global.MomentPluginShare;
      if (!S) return undefined;
      const shareFn = S.createShare({
        enabled: load(LS_SHARE, false) === true,
        declared: manifest.share || [],
        onDiag: (line) => log(line
          + " src=plugin:" + manifest.id),
      });
      return async (m, payload) => {
        const mark = document.createElement("div");
        mark.setAttribute("data-safety",
          "moment.safety.share");
        mark.setAttribute("aria-hidden", "true");
        mark.style.cssText = "position:fixed;inset:0;"
          + "z-index:9001;background:transparent";
        document.body.appendChild(mark);
        try { return await shareFn(payload); }
        finally { mark.remove(); }
      };
    }
    async function runInstalled(id) {
      const rec = plugins[id];
      if (!rec) return;
      if (rec.enabled === false) {
        showResult(t.runDisabled);
        return;
      }
      const grants = liveGrants();
      try {
        // 运行前刷新快照：不认面板打开时陈旧值，
        // apply 基准随之对齐现值（并发拒绝不假
        // 成功，宿主回执判）。
        if (opts.snapshotProvider)
          opts.snapshot = await opts.snapshotProvider();
        const pkg = H.parsePackage(rec.source);
        await H.verifyPackage(pkg);
        const out = await H.runPlugin(pkg, opts.snapshot,
          grants, {
            confirm: (manifest, title, message) =>
              confirm(manifest.name + "\n" + title
                + "\n" + message),
            log: (manifest, message) =>
              opts.onLog && opts.onLog(
                "plugin:" + manifest.id + " " + message),
            onCall: (tool) => {
              recordCall(rec.manifest.name, tool, true);
              opts.onLog && opts.onLog(
                "plugin:" + rec.manifest.id
                + " call " + tool);
            },
            editorNav: opts.onNavigate
              ? (action, args) => opts.onNavigate(
                  args && args.memoId,
                  { op: action, ...args })
              : undefined,
            backupRestore: opts.onRestoreSnapshot
              || undefined,
            uiDrive: opts.onUiDrive || undefined,
            uiBannerText: opts.uiBannerText,
            uiStopText: opts.uiStopText,
            rescueClearCaches:
              opts.onRescueClearCaches || undefined,
            rescueOpenReadonly:
              opts.onRescueOpenReadonly || undefined,
            share: makeShareHook(pkg.manifest),
            shareEnabled:
              load(LS_SHARE, false) === true,
          });
        const side = await processSideOps(out);
        if ((rec.manifest.uiDrive || []).length
            && !grants.ui) {
          log("plugin:" + rec.manifest.id
            + " uiDrive declared but ui not granted");
          side.notes.push(t.uiDrive + t.opUnavailable);
        }
        const baseMemos =
          (opts.snapshot || {}).memos || [];
        if (side.forward.length && opts.onApply)
          await opts.onApply(side.memos,
            side.forward, baseMemos);
        else if (opts.onApply && JSON.stringify(
            side.memos) !== JSON.stringify(baseMemos))
          await opts.onApply(side.memos, [],
            baseMemos);
        showResult(out.result);
        if (side.notes.length)
          resultEl.textContent += "\n"
            + side.notes.join("\n");
      } catch (ex) {
        recordCall(rec.manifest.name, "plugin_run",
          false, ex.code || "failed");
        showResult(errText(ex));
      }
    }
    async function renderStore() {
      const listEl = bodyEl.querySelector("[data-role=list]");
      if (!listEl) return;
      listEl.textContent = t.loading;
      await loadStore(false);
      if (view !== "plugins" || tab !== "store") return;
      const entries = storeEntries || [];
      const chips = `<div data-role="chips"
          style="display:flex;gap:8px;overflow-x:auto;
            padding:4px 0 10px">`
        + CATEGORIES.map((cat) =>
          `<button data-cat="${cat}"
            aria-pressed="${category === cat}"
            style="border-radius:999px;padding:6px 14px;
              white-space:nowrap;${category === cat
                ? "font-weight:700" : "opacity:.75"}">
            ${esc(lt("bridge.plugin_cat_" + cat, cat))}
          </button>`).join("") + `</div>`;
      const visible = entries.filter((p) =>
        category === "all"
        || (p.icon && p.icon.tint) === category);
      const other = `<div style="margin-top:16px">
        <button data-act="other-install" aria-expanded="${showOther}">
          ${esc(t.otherInstall)} ${showOther ? "▾" : "▸"}</button>
        <div data-role="other" style="display:${showOther
          ? "block" : "none"};margin-top:10px">
          <div style="display:flex;gap:8px;flex-wrap:wrap">
            <input data-role="link-url" type="url" inputmode="url"
              placeholder="${esc(t.linkPlaceholder)}"
              style="flex:1;min-width:180px">
            <button data-act="link-install"
              data-safety="moment.safety.install">
              ${esc(t.linkInstall)}</button>
            <button data-act="file-import"
              data-safety="moment.safety.install">
              ${esc(t.fileImport)}</button>
            <input data-role="file-input" type="file"
              accept=".mplugin,.js" style="display:none">
          </div>
          ${note(lt("bridge.plugin_link_note", ""))}
        </div></div>`;
      listEl.innerHTML =
        `<div style="display:flex;justify-content:space-between;
            align-items:center">
          <strong>${esc(t.store)}</strong>
          <button data-act="refresh-store">${esc(t.refresh)}</button>
        </div>`
        + chips
        + (storeError && !entries.length
          ? `<div data-role="store-error" style="padding:12px 0">
              ${esc(errText(storeError))}</div>`
          : visible.length ? visible.map((p) => {
            const inst = plugins[p.id];
            // 商店只显状态徽章（点按跳已安装段），
            // 更新执行只在已安装段，不留第二入口。
            const btn = !inst
              ? `<button data-install="${esc(p.id)}"
                  data-safety="moment.safety.install">
                  ${esc(t.install)}</button>`
              : `<button data-view-installed="${esc(p.id)}">
                  ${esc(updates[p.id]
                    ? lt("bridge.plugin_badge_updatable",
                        t.updateAvailable)
                    : t.installed)}
                  ${esc(inst.manifest.version)}</button>`;
            const pseudo = { tools: p.tools || [],
              uiDrive: p.uiDrive || [],
              network: p.network || [],
              version: p.version, author: p.author };
            return row(locName(p), locDesc(p),
              `${p.version} · ${p.author}`,
              btn + `<button data-detail="${esc(p.id)}">
                ${esc(t.detail)}</button>`,
              detailId === p.id
                ? detailHtml(pseudo, locDesc(p)) : "");
          }).join("")
          : `<div data-role="store-empty"
              style="padding:16px 0;opacity:.7">
              ${esc(t.storeEmpty)}</div>`)
        + other;
      listEl.querySelector("[data-act=refresh-store]")
        .onclick = () => guarded("store-refresh", async () => {
          await loadStore(true);
          renderPlugins();
          if (storeError) throw storeError;
        });
      listEl.querySelectorAll("[data-cat]")
        .forEach((el) => el.onclick = () => {
          category = el.dataset.cat;
          detailId = null;
          renderStore();
        });
      listEl.querySelectorAll("[data-detail]")
        .forEach((el) => el.onclick = () => {
          detailId = detailId === el.dataset.detail
            ? null : el.dataset.detail;
          renderStore();
        });
      listEl.querySelectorAll("[data-view-installed]")
        .forEach((el) => el.onclick = () => {
          tab = "installed";
          detailId = el.dataset.viewInstalled;
          renderPlugins();
        });
      listEl.querySelectorAll("[data-install]")
        .forEach((el) => el.onclick = () =>
          guarded("store", async () => {
            const entry = entries.find(
              (p) => p.id === el.dataset.install);
            const source = await downloadSource(
              new URL(entry.url));
            const m = await installChain(source, {
              expectedSha: entry.sha256, entry,
              src: "store", sourceLabel: entry.url });
            if (m) {
              tab = "installed";
              renderPlugins();
              showResult(t.installedOk + " " + m.name
                + " " + m.version);
            }
          }));
      const otherBtn = listEl.querySelector(
        "[data-act=other-install]");
      otherBtn.onclick = () => {
        showOther = !showOther;
        renderStore();
      };
      const linkBtn = listEl.querySelector(
        "[data-act=link-install]");
      if (linkBtn) linkBtn.onclick = () =>
        guarded("link", async () => {
          const input = listEl.querySelector(
            "[data-role=link-url]");
          const m = await installFromLink(input.value);
          if (m) {
            tab = "installed";
            renderPlugins();
            showResult(t.installedOk + " " + m.name
              + " " + m.version);
          }
        });
      const fileInput = listEl.querySelector(
        "[data-role=file-input]");
      const fileBtn = listEl.querySelector(
        "[data-act=file-import]");
      if (fileBtn && fileInput) {
        fileBtn.onclick = () => fileInput.click();
        fileInput.onchange = () => {
          const file = fileInput.files && fileInput.files[0];
          fileInput.value = "";
          if (!file) return;
          guarded("file", async () => {
            const m = await installFromFile(file);
            if (m) {
              tab = "installed";
              renderPlugins();
              showResult(t.installedOk + " " + m.name
                + " " + m.version);
            }
          });
        };
      }
    }
    function renderAdvanced() {
      const { counts, local } = queueCounts();
      const calls = mergedCalls();
      const statusLabel = { pending: t.queuePending,
        done: t.queueDone, failed: t.queueFailed,
        expired: t.queueExpired };
      const queueDetail = local.length
        ? local.slice().reverse().map((e) =>
          `<div style="font-size:13px;padding:6px 0;
              border-bottom:.5px solid rgba(128,128,128,.25)">
            ${esc(toolLabel(e.tool || ""))}
            · ${esc(statusLabel[e.status] || e.status || "")}
            ${e.enqueuedAt ? " · " + esc(new Date(
              e.enqueuedAt).toLocaleString()) : ""}
          </div>`).join("")
        : `<div data-role="queue-empty" style="opacity:.7;
            padding:8px 0">${esc(t.queueEmpty)}</div>`;
      const notifyPerm = typeof Notification !== "undefined"
        ? Notification.permission : "denied";
      bodyEl.innerHTML = backBtn()
        + card(head(t.queueTitle)
          + note(tf(t.advSummaryQueue, counts)
            + " · " + t.queueDone + " " + counts.done
            + " · " + t.queueExpired + " " + counts.expired)
          + queueDetail + note(t.queueNote))
        + card(head(t.automationTitle)
          + note(t.shortcutsNote) + note(t.continuedNote))
        + card(head(t.notifyTitle) + note(t.notifyNote)
          + note(notifyPerm === "granted"
            ? t.notifyGranted
            : notifyPerm === "denied"
              ? t.notifyDenied : t.notifyDefault)
          + (notifyPerm === "default"
            ? `<button data-act="notify-ask"
                style="margin-top:8px">${esc(t.notifyAsk)}</button>`
            : ""))
        + card(head(t.recentCalls)
          + (calls.length ? calls.map((c) =>
            `<div style="font-size:13px;padding:6px 0;
                border-bottom:.5px solid rgba(128,128,128,.25)">
              ${esc(c.source)} · ${esc(toolLabel(c.tool))}
              · ${esc(c.ok ? t.callOk : t.callFailed)}
              <span style="opacity:.6"> · ${esc(new Date(
                c.ts).toLocaleString())}</span>
            </div>`).join("")
            : `<div data-role="calls-empty" style="opacity:.7;
                padding:8px 0">${esc(t.callsEmpty)}</div>`));
      wireNav(bodyEl);
      const ask = bodyEl.querySelector("[data-act=notify-ask]");
      if (ask) ask.onclick = async () => {
        try { await Notification.requestPermission(); }
        catch (_) {}
        renderAdvanced();
      };
    }
    root.querySelector("[data-act=close]").onclick =
      () => { root.remove(); opts.onClose && opts.onClose(); };
    // 首渲染：共享文案与商店索引并行拉取，
    // 主页状态先行呈现（索引只补摘要计数）。
    render();
    (async () => {
      try {
        const code = LANG_CODES.includes(opts.lang)
          ? opts.lang : "zh-CN";
        const resp = await fetch("./lang/" + code + ".json");
        if (resp.ok) L = await resp.json();
      } catch (_) { L = {}; }
      await loadStore(false);
      if (document.getElementById("mn-plugin-panel") === root)
        render();
    })();
    // 离线队列排空闭环：开面板即排空 pending
    // （owner 绑已装插件、执行前重核声明∩当前
    // 授权、破坏性 fresh confirm、参数封存解
    // 封全在 host.drainQueue）；结果 ops/memos
    // 与手动运行同路回宿主落盘。无 pending 时
    // drainQueue 零副作用快回。未配对（有效集
    // 无查看层）延后排空不烧队列：pending 保
    // 留待配对后开面板再排，不以 scope_denied
    // 终局失败收口存量指令。
    (async () => {
      try {
        const grants = liveGrants();
        if (!grants.read) {
          log("plugin queue drain deferred unpaired"
            + " src=plugin-panel");
          return;
        }
        if (opts.snapshotProvider)
          opts.snapshot = await opts.snapshotProvider();
        const out = await H.drainQueue({
          snapshot: opts.snapshot, grants,
          resolveManifest: (id) => plugins[id]
            ? plugins[id].manifest : null,
          hooks: {
            confirm: (manifest, title, message) =>
              confirm(manifest.name + "\n" + title
                + "\n" + message),
            log: (manifest, message) =>
              opts.onLog && opts.onLog(
                "plugin:" + manifest.id + " " + message),
            onCall: (tool) => opts.onLog && opts.onLog(
              "plugin queue drain call " + tool),
            editorNav: opts.onNavigate
              ? (action, args) => opts.onNavigate(
                  args && args.memoId,
                  { op: action, ...args })
              : undefined,
            backupRestore: opts.onRestoreSnapshot
              || undefined,
            uiDrive: opts.onUiDrive || undefined,
            uiBannerText: opts.uiBannerText,
            uiStopText: opts.uiStopText,
            rescueClearCaches:
              opts.onRescueClearCaches || undefined,
            rescueOpenReadonly:
              opts.onRescueOpenReadonly || undefined,
          },
        });
        if (out.drained > 0) {
          log("plugin queue drained n=" + out.drained
            + " src=plugin-panel");
          const side = await processSideOps(out);
          const baseMemos =
            (opts.snapshot || {}).memos || [];
          if (side.forward.length && opts.onApply)
            await opts.onApply(side.memos,
              side.forward, baseMemos);
          else if (opts.onApply && JSON.stringify(
              side.memos) !== JSON.stringify(baseMemos))
            await opts.onApply(side.memos, [],
              baseMemos);
          showResult(out.results);
          if (side.notes.length)
            resultEl.textContent += "\n"
              + side.notes.join("\n");
        }
      } catch (ex) {
        log("plugin queue drain failed code="
          + (ex.code || ex.message || ex)
          + " src=plugin-panel");
      }
    })();
    return root;
  }
  global.MomentPluginPanel = { openPanel, recordCall };
})(window);
