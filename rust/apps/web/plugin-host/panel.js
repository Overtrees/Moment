// Moment Web 扩展面（与 iOS 同语义，2026-12-27
// 十二条重构）：主页无卡片分组标签与副标题，只保
// 留状态文本（AI 连接 hero 唯一入口由
// connection.js 单点呈现；AI 权限卡仅配对后
// 出现（淡入上移、reduced-motion 纯淡），卡内
// 调整行在四层 2×2 格上方、非调整态格只呈授
// 予状态、调整态点格切换；插件单入口、后台任务与记录
// 与诊断入口，无商店/已安装分入口、无自动化入
// 口）。插件页页眉锤子菜单三专属页单呈（商店/
// 已安装/开发者，默认商店），开发模式归开发者
// 页（开启后可装未签名、常驻标记）；商店管获得
// （分类 chips、其他安装卡仅开发模式显）、已安
// 装管生命周期（运行/启停/卸载、更新执行只在已
// 安装页）。后台任
// 务子面队列/通知/最近调用单处执行。宽档（容器
// 内容宽≥432，视口派生≥472=432+双侧内距40，
// 含手机横屏/平板/桌面/宽屏）主页语义双栏
// （左连接+权限、右插件+后台）、商店/已安装
// 条目卡双列网格、详情整页（view=detail）、
// 后台显式归栏，窄档单列序不变；页眉 chrome
// sticky 常驻；
// 空态卡常驻不折叠。安装
// 四入口共用同一校验链：校验码对账→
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
  const LS_PLUGINS = H.pluginStore.LS_PLUGINS;
  const LS_PLUGIN_DATA = "moment_web_plugin_data_v1";
  const LS_QUEUE = "moment_web_plugin_queue_v1";
  const LS_CALLS = "moment_web_recent_calls_v1";
  // moment.share 本机开关（276 翻开默认开，
  // 已安装组下方开关行可关，无远程开启面，
  // 同 iOS bridgePluginShareEnabled）。
  const LS_SHARE = "moment_web_share_enabled_v1";
  const LS_DEV = "moment_web_dev_mode_v1";
  // 通知偏好（同 iOS notifyPrefKey 默认关）：
  // 开关开启时请求浏览器授权，实发认偏好∩
  // 授权∩页面隐藏（可见时结果已在面内呈现）。
  const LS_NOTIFY = "moment_web_notify_enabled_v1";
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
      linkPlaceholder: "粘贴插件链接（https://…，可带校验码）",
      fileImport: "从文件导入",
      checkUpdates: "检查更新", update: "更新",
      updateAvailable: "可更新至", upToDate: "已是最新",
      installedOk: "已安装", updatedOk: "已更新",
      source: "来源：",
      errHttps: "链接必须使用 HTTPS",
      errLink: "链接无效",
      errShaFormat: "链接中的校验码格式不对，请检查链接",
      errShaMismatch: "校验码对不上，已拒绝安装",
      errTooLarge: "插件超过 256KB 上限，已拒绝",
      errBadPackage: "插件包格式无效",
      errSignature: "签名验证失败，已拒绝",
      errDeclaration: "声明校验未通过",
      errDownload: "下载失败（网络或跨域限制）",
      errFileType: "只支持 .mplugin 或 .moment-plugin.js 文件",
      errDowngrade: "版本低于已安装版，拒绝降级",
      errIndex: "商店索引拉取或解析失败",
      errMismatch: "插件与商店条目不一致，已拒绝",
      ui: "点触", relay: "连接 AI 助手",
      runStatus: "运行状态",
      relayPaired: "已配对", relayUnpaired: "未配对",
      relayConnected: "已连接", relayConnecting: "连接中",
      relayUnavailable: "Web 端尚未接入", pair: "开始配对",
      unpair: "断开连接",
      confirmRemove: "卸载此插件并清除它保存的数据？",
      opDone: "已执行", opUnavailable: "此能力在 Web 端不可用",
      opFailed: "执行失败", opQueued: "已排队，等待执行",
      confirmDeletePermanent: "永久删除此笔记？此操作不可撤销。",
      autodelTitle: "自动删除日志",
      autodelConfirm: "开启后将立即删除超过 30 天的 {n} 份日志归档，之后也会自动删除超过 30 天的归档，无法恢复。",
      autodelConfirmBtn: "开启并删除",
      uiDrive: "点触声明：",
      back: "返回", plugins: "插件",
      fingerprint: "设备指纹",
      enabled: "已启用", disabled: "已停用",
      detail: "详情", declaredPerms: "所需权限",
      granted: "已授予", notGranted: "未授予",
      signed: "已签名", network: "会连接：",
      networkNote: "现阶段只准备待发送内容，不会直接联网。",
      netNote: "联网需单独授权，每次发送前都会请你确认。",
      netConfirm: "{name} 请求联网发送",
      netPurpose: "用途：", netTarget: "目标：",
      netCredential: "凭据槽：", netBody: "正文（{bytes} 字节）：",
      netBodyTruncated: "（正文已截断预览）",
      netQueryKeys: "查询参数：",
      storeEmpty: "暂无可用插件，点刷新重试。",
      installedEmpty: "暂无已安装插件，去商店安装。",
      storeCatEmpty: "此分类暂无插件，商店其他分类仍有可用插件。", storeShowAll: "查看全部", goStore: "去商店", callsFailedEmpty: "暂无失败记录", grantedCeilingNote: "已授予指配对时勾选的上限，插件实际可用范围为其声明与上限的交集。",
      refresh: "刷新商店", otherInstall: "其他安装方式",
      queueTitle: "离线队列",
      queueEmpty: "队列为空",
      queueNote: "Web 端在页面打开或回到前台时按顺序执行排队指令；关闭标签页后暂停，重新打开自动继续。过期指令自动失效不补跑。",
      queuePending: "待执行", queueDone: "已完成",
      queueFailed: "失败", queueExpired: "已过期",
      queueDead: "已失效",
      recentCalls: "最近调用",
      callsEmpty: "暂无调用，运行插件或配对后这里会显示结果。",
      callOk: "成功", callFailed: "未完成",
      callBlocked: "已拦截",
      notifyTitle: "通知",
      notifyNote: "页面打开时，完成结果在此呈现；浏览器通知需你授权，关闭标签页后不再推送。",
      notifyGranted: "浏览器通知已授权",
      notifyDenied: "浏览器通知已拒绝，可在浏览器站点设置中开启",
      notifyDefault: "浏览器通知尚未请求",
      notifyAsk: "请求通知授权",
      pluginsUpdateBadge: "可更新 {updates}",
      recordsDiag: "记录与诊断",
      queueIdle: "队列空闲", queueSummary: "队列 {parts}", queuePartPending: "{n} 待执行", queuePartFailed: "{n} 失败", queuePartExpired: "{n} 已过期", queuePartDead: "{n} 已作廢",
      queueHint: "回前台自动执行 · 点看明细",
      queueDetail: "队列明细", failedRecords: "失败记录",
      callDetail: "调用详情", callsShowAll: "全部 {count} 条",
      recordsGroup: "记录", liveUnavailable: "灵动岛 / 锁屏进度",
      firstCall: "最近：{source} · {tool} · {result}",
      runDisabled: "已停用，先启用再运行", backgroundTask: "后台任务", devMode: "开发模式", shareMode: "系统分享", sharePerm: "系统分享（由你选择去向）", attPerm: "附件读写（锁定笔记不可读）", unsigned: "未签名", devConfirmTitle: "开启开发模式", devConfirmNote: "开启后可安装未签名插件，未签名插件将常驻标记，请只安装可信来源。", adjust: "调整", collapse: "收起",  config: "插件配置", configSave: "保存配置", configSaved: "配置已保存", configClear: "清除", configSet: "已设置", configUnset: "未设置", configRequired: "必填", configSecretNote: "密钥只存本机并加密保存，永不同步；同源脚本理论上可读取，请只安装可信插件。插件脚本看不到密钥明文。", configMissing: "必填配置未填写，请先在插件详情中补填。", configInvalid: "配置值不合规，未保存。", cancel: "取消", confirmAction: "确认", keyChanged: "签名钥已变更：此包与已安装版不是同一签名者。继续将清除该插件已保存的密钥，请只在确认来源可信时继续。", removeScope: "将清除：插件本体、保存的数据、配置与密钥、联网、AI、命令与触发授权、待执行队列和事件订阅。笔记数据不受影响。", resultCount: "已完成 {n} 项", netSend: "确认发送", },
    "zh-TW": { title: "Moment 擴充", store: "外掛商店",
      installed: "已安裝", install: "安裝", run: "執行",
      remove: "移除", close: "關閉", empty: "暫無",
      grants: "授權", read: "查看", write: "修改",
      ops: "維護", loading: "載入中…", failed: "失敗",
      confirmInstall: "安裝此外掛？所需權限：",
      confirmUpdate: "更新此外掛？所需權限：",
      result: "執行結果",
      linkInstall: "從連結安裝",
      linkPlaceholder: "貼上外掛連結（https://…，可帶校驗碼）",
      fileImport: "從檔案匯入",
      checkUpdates: "檢查更新", update: "更新",
      updateAvailable: "可更新至", upToDate: "已是最新",
      installedOk: "已安裝", updatedOk: "已更新",
      source: "來源：",
      errHttps: "連結必須使用 HTTPS",
      errLink: "連結無效",
      errShaFormat: "連結中的校驗碼格式不對，請檢查連結",
      errShaMismatch: "校驗碼對不上，已拒絕安裝",
      errTooLarge: "外掛超過 256KB 上限，已拒絕",
      errBadPackage: "外掛包格式無效",
      errSignature: "簽名驗證失敗，已拒絕",
      errDeclaration: "宣告校驗未通過",
      errDownload: "下載失敗（網路或跨域限制）",
      errFileType: "只支援 .mplugin 或 .moment-plugin.js 檔案",
      errDowngrade: "版本低於已安裝版，拒絕降級",
      errIndex: "商店索引拉取或解析失敗",
      errMismatch: "外掛與商店條目不一致，已拒絕",
      ui: "點觸", relay: "連接 AI 助手",
      runStatus: "運行狀態",
      relayPaired: "已配對", relayUnpaired: "未配對",
      relayConnected: "已連接", relayConnecting: "連接中",
      relayUnavailable: "Web 端尚未接入", pair: "開始配對",
      unpair: "斷開連接",
      confirmRemove: "移除此外掛並清除它保存的資料？",
      opDone: "已執行", opUnavailable: "此能力在 Web 端不可用",
      opFailed: "執行失敗", opQueued: "已排隊，等待執行",
      confirmDeletePermanent: "永久刪除此筆記？此操作不可復原。",
      autodelTitle: "自動刪除日誌",
      autodelConfirm: "開啟後將立即刪除超過 30 天的 {n} 份日誌歸檔，之後也會自動刪除超過 30 天的歸檔，無法復原。",
      autodelConfirmBtn: "開啟並刪除",
      uiDrive: "介面操控宣告：",
      back: "返回", plugins: "外掛",
      fingerprint: "裝置指紋",
      enabled: "已啟用", disabled: "已停用",
      detail: "詳情", declaredPerms: "所需權限",
      granted: "已授予", notGranted: "未授予",
      signed: "已簽名", network: "會連接：",
      networkNote: "現階段只準備待傳送內容，不會直接連網。",
      netNote: "連網需單獨授權，每次傳送前都會請你確認。",
      netConfirm: "{name} 請求連網傳送",
      netPurpose: "用途：", netTarget: "目標：",
      netCredential: "憑據槽：", netBody: "正文（{bytes} 位元組）：",
      netBodyTruncated: "（正文已截斷預覽）",
      netQueryKeys: "查詢參數：",
      storeEmpty: "暫無可用外掛，點重新整理重試。",
      installedEmpty: "暫無已安裝外掛，去商店安裝。",
      storeCatEmpty: "此分類暫無外掛，商店其他分類仍有可用外掛。", storeShowAll: "查看全部", goStore: "去商店", callsFailedEmpty: "暫無失敗記錄", grantedCeilingNote: "已授予指配對時勾選的上限，外掛實際可用範圍為其宣告與上限的交集。",
      refresh: "重新整理商店", otherInstall: "其他安裝方式",
      queueTitle: "離線佇列",
      queueEmpty: "佇列為空",
      queueNote: "Web 端在頁面開啟或回到前景時依序執行排隊指令；關閉分頁後暫停，重新開啟自動繼續。過期指令自動失效不補跑。",
      queuePending: "待執行", queueDone: "已完成",
      queueFailed: "失敗", queueExpired: "已過期",
      queueDead: "已失效",
      recentCalls: "最近呼叫",
      callsEmpty: "暫無呼叫，執行外掛或配對後這裡會顯示結果。",
      callOk: "成功", callFailed: "未完成",
      callBlocked: "已攔截",
      notifyTitle: "通知",
      notifyNote: "頁面開啟時，完成結果在此呈現；瀏覽器通知需你授權，關閉分頁後不再推送。",
      notifyGranted: "瀏覽器通知已授權",
      notifyDenied: "瀏覽器通知已拒絕，可在瀏覽器網站設定中開啟",
      notifyDefault: "瀏覽器通知尚未請求",
      notifyAsk: "請求通知授權",
      pluginsUpdateBadge: "可更新 {updates}",
      recordsDiag: "記錄與診斷",
      queueIdle: "佇列空閒", queueSummary: "佇列 {parts}", queuePartPending: "{n} 待執行", queuePartFailed: "{n} 失敗", queuePartExpired: "{n} 已過期", queuePartDead: "{n} 已作廢",
      queueHint: "回前景自動執行 · 點看明細",
      queueDetail: "佇列明細", failedRecords: "失敗記錄",
      callDetail: "呼叫詳情", callsShowAll: "全部 {count} 條",
      recordsGroup: "記錄", liveUnavailable: "靈動島 / 鎖屏進度",
      firstCall: "最近：{source} · {tool} · {result}",
      runDisabled: "已停用，先啟用再執行", backgroundTask: "背景任務", devMode: "開發模式", shareMode: "系統分享", sharePerm: "系統分享（由你選擇去向）", attPerm: "附件讀寫（鎖定筆記不可讀）", unsigned: "未簽名", devConfirmTitle: "開啟開發模式", devConfirmNote: "開啟後可安裝未簽名外掛，未簽名外掛將常駐標記，請只安裝可信來源。", adjust: "調整", collapse: "收起",  config: "外掛設定", configSave: "儲存設定", configSaved: "設定已儲存", configClear: "清除", configSet: "已設定", configUnset: "未設定", configRequired: "必填", configSecretNote: "密鑰只存本機並加密保存，永不同步；同源腳本理論上可讀取，請只安裝可信外掛。外掛腳本看不到密鑰明文。", configMissing: "必填設定未填寫，請先在外掛詳情中補填。", configInvalid: "設定值不合規，未儲存。", cancel: "取消", confirmAction: "確認", keyChanged: "簽名金鑰已變更：此包與已安裝版不是同一簽名者。繼續將清除該外掛已儲存的密鑰，請只在確認來源可信時繼續。", removeScope: "將清除：外掛本體、儲存的資料、設定與密鑰、聯網、AI、命令與觸發授權、待執行佇列和事件訂閱。筆記資料不受影響。", resultCount: "已完成 {n} 項", netSend: "確認傳送", },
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
        "Paste plugin link (https://…, verification code optional)",
      fileImport: "Import from file",
      checkUpdates: "Check for updates", update: "Update",
      updateAvailable: "Update available:",
      upToDate: "Up to date",
      installedOk: "Installed", updatedOk: "Updated",
      source: "Source: ",
      errHttps: "Link must use HTTPS",
      errLink: "Invalid link",
      errShaFormat:
        "The verification code in the link looks wrong",
      errShaMismatch: "Verification code mismatch, install rejected",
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
      ui: "Tap", relay: "Connect AI assistant",
      runStatus: "Running status",
      relayPaired: "Paired", relayUnpaired: "Not paired",
      relayConnected: "Connected",
      relayConnecting: "Connecting",
      relayUnavailable: "Not available on Web yet",
      pair: "Start pairing", unpair: "Disconnect",
      confirmRemove:
        "Remove this plugin and clear the data it saved?",
      opDone: "Done",
      opUnavailable: "Not available on Web",
      opFailed: "Failed", opQueued: "Queued, waiting to run",
      confirmDeletePermanent:
        "Permanently delete this note? This cannot be undone.",
      autodelTitle: "Auto-delete logs",
      autodelConfirm: "Turning this on immediately deletes {n} log archives older than 30 days, and archives older than 30 days will be deleted automatically from then on. This cannot be undone.",
      autodelConfirmBtn: "Turn on and delete",
      uiDrive: "UI-control declaration: ",
      back: "Back", plugins: "Plugins",
      fingerprint: "Device fingerprint",
      enabled: "Enabled", disabled: "Disabled",
      detail: "Details", declaredPerms: "Permissions needed",
      granted: "Granted", notGranted: "Not granted",
      signed: "Signed", network: "Connects to: ",
      networkNote: "For now it only prepares content; it does not go online directly.",
      netNote: "Network access needs separate permission, and you confirm before every send.",
      netConfirm: "{name} wants to send over the network",
      netPurpose: "Purpose: ", netTarget: "Target: ",
      netCredential: "Credential slot: ",
      netBody: "Body ({bytes} bytes):",
      netBodyTruncated: "(body preview truncated)",
      netQueryKeys: "Query keys: ",
      storeEmpty: "No plugins available. Refresh to retry.",
      installedEmpty: "No plugins installed yet. Get some from the store.",
      storeCatEmpty: "No plugins in this category. Other store categories still have plugins.", storeShowAll: "Show all", goStore: "Go to store", callsFailedEmpty: "No failed calls", grantedCeilingNote: "Granted means the ceiling chosen at pairing; a plugin can use only the overlap of its declarations and that ceiling.",
      refresh: "Refresh store",
      otherInstall: "Other ways to install",
      queueTitle: "Offline queue",
      queueEmpty: "Queue is empty",
      queueNote: "On Web, queued commands run in order while the page is open or returns to the foreground; closing the tab pauses them and reopening resumes. Expired commands are dropped, not replayed.",
      queuePending: "Pending", queueDone: "Done",
      queueFailed: "Failed", queueExpired: "Expired",
      queueDead: "Dead",
      recentCalls: "Recent calls",
      callsEmpty: "No calls yet. Run a plugin or pair an assistant and results will appear here.",
      callOk: "Succeeded", callFailed: "Not completed",
      callBlocked: "Blocked",
      notifyTitle: "Notifications",
      notifyNote: "While the page is open, results appear here; browser notifications need your permission and stop when the tab closes.",
      notifyGranted: "Browser notifications allowed",
      notifyDenied: "Browser notifications denied; enable them in site settings",
      notifyDefault: "Browser notifications not requested yet",
      notifyAsk: "Request notification permission",
      pluginsUpdateBadge: "{updates} to update",
      recordsDiag: "Records & diagnostics",
      queueIdle: "Queue idle", queueSummary: "Queue {parts}", queuePartPending: "{n} pending", queuePartFailed: "{n} failed", queuePartExpired: "{n} expired", queuePartDead: "{n} dead",
      queueHint: "Runs when you return · Tap for details",
      queueDetail: "Queue details", failedRecords: "Failed calls",
      callDetail: "Call details", callsShowAll: "All {count}",
      recordsGroup: "Records",
      liveUnavailable: "Dynamic Island / Lock Screen progress",
      firstCall: "Latest: {source} · {tool} · {result}",
      runDisabled: "Disabled; enable it before running", backgroundTask: "Background tasks", devMode: "Developer mode", shareMode: "System share", sharePerm: "System share (you pick the destination)", attPerm: "Attachment read/write (locked notes unreadable)", unsigned: "Unsigned", devConfirmTitle: "Turn on developer mode", devConfirmNote: "Unsigned plugins can then be installed and stay marked. Only install from sources you trust.", adjust: "Adjust", collapse: "Show less",  config: "Plugin settings", configSave: "Save settings", configSaved: "Settings saved", configClear: "Clear", configSet: "Set", configUnset: "Not set", configRequired: "Required", configSecretNote: "Secrets are encrypted on this device and never sync. Same-origin scripts could theoretically read them, so only install plugins you trust. Plugin scripts never see secret values.", configMissing: "Required settings are missing. Fill them in the plugin details first.", configInvalid: "Invalid setting value; not saved.", cancel: "Cancel", confirmAction: "Confirm", keyChanged: "Signing key changed: this package is not from the same signer as the installed version. Continuing clears this plugin's saved secrets. Only continue if you trust the source.", removeScope: "This removes the plugin, its saved data, settings and secrets, network, AI, command and trigger permissions, queued jobs and event subscriptions. Your notes are not affected.", resultCount: "Done: {n} items", netSend: "Send", },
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
        "プラグインリンクを貼り付け（https://…、確認コード可）",
      fileImport: "ファイルから読み込む",
      checkUpdates: "更新を確認", update: "更新",
      updateAvailable: "更新あり：", upToDate: "最新です",
      installedOk: "インストール済み", updatedOk: "更新済み",
      source: "ソース：",
      errHttps: "リンクは HTTPS 必須です",
      errLink: "リンクが無効です",
      errShaFormat: "リンク内の確認コードの形式が正しくありません",
      errShaMismatch: "確認コードが一致しないため、インストールを拒否しました",
      errTooLarge: "プラグインが 256KB 上限を超えています。拒否しました",
      errBadPackage: "プラグインパッケージ形式が無効です",
      errSignature: "署名検証に失敗しました。拒否しました",
      errDeclaration: "宣言チェックに失敗しました",
      errDownload: "ダウンロード失敗（ネットワークまたは CORS）",
      errFileType: ".mplugin または .moment-plugin.js のみ対応",
      errDowngrade: "インストール済みより古い版です。ダウングレードを拒否しました",
      errIndex: "ストア索引の取得または解析に失敗",
      errMismatch: "ストア項目と一致しません。拒否しました",
      ui: "タップ", relay: "AI アシスタントを接続",
      runStatus: "実行状態",
      relayPaired: "ペアリング済み",
      relayUnpaired: "未ペアリング",
      relayConnected: "接続済み", relayConnecting: "接続中",
      relayUnavailable: "Web では未対応",
      pair: "ペアリング開始", unpair: "切断",
      confirmRemove:
        "このプラグインを削除し、保存したデータも消去しますか？",
      opDone: "実行済み", opUnavailable: "Web では利用不可",
      opFailed: "実行失敗", opQueued: "順番待ちです",
      confirmDeletePermanent:
        "このノートを完全に削除しますか？取り消せません。",
      autodelTitle: "ログを自動削除",
      autodelConfirm: "オンにすると、30日より古いログアーカイブ {n} 件をすぐに削除し、今後も30日より古いアーカイブを自動削除します。復元できません。",
      autodelConfirmBtn: "オンにして削除",
      uiDrive: "UI 操作宣言：",
      back: "戻る", plugins: "プラグイン",
      fingerprint: "デバイス指紋",
      enabled: "有効", disabled: "無効",
      detail: "詳細", declaredPerms: "必要な権限",
      granted: "付与済み", notGranted: "未付与",
      signed: "署名済み", network: "接続先：",
      networkNote: "現段階では送信内容の準備のみで、直接オンラインにはなりません。",
      netNote: "ネットワーク接続には別途許可が必要で、送信のたびに確認します。",
      netConfirm: "{name} がネットワーク送信を要求しています",
      netPurpose: "用途：", netTarget: "送信先：",
      netCredential: "認証情報スロット：",
      netBody: "本文（{bytes} バイト）：",
      netBodyTruncated: "（本文プレビューは省略）",
      netQueryKeys: "クエリキー：",
      storeEmpty: "利用可能なプラグインがありません。更新して再試行してください。",
      installedEmpty: "インストール済みプラグインがありません。ストアから入手してください。",
      storeCatEmpty: "この分類にはプラグインがありません。他の分類には利用可能なプラグインがあります。", storeShowAll: "すべて表示", goStore: "ストアへ", callsFailedEmpty: "失敗した呼び出しはありません", grantedCeilingNote: "付与済みはペアリング時に選んだ上限を指し、プラグインが使えるのは宣言と上限の重なりだけです。",
      refresh: "ストアを更新",
      otherInstall: "その他のインストール方法",
      queueTitle: "オフラインキュー",
      queueEmpty: "キューは空です",
      queueNote: "Web ではページを開いている間、または前面に戻ったときにキュー指令を順に実行します。タブを閉じると一時停止し、再度開くと再開します。期限切れは破棄され再実行されません。",
      queuePending: "待機中", queueDone: "完了",
      queueFailed: "失敗", queueExpired: "期限切れ",
      queueDead: "失効",
      recentCalls: "最近の呼び出し",
      callsEmpty: "呼び出しはまだありません。プラグイン実行やペアリング後に結果が表示されます。",
      callOk: "成功", callFailed: "未完了",
      callBlocked: "ブロック済み",
      notifyTitle: "通知",
      notifyNote: "ページを開いている間、結果はここに表示されます。ブラウザ通知には許可が必要で、タブを閉じると止まります。",
      notifyGranted: "ブラウザ通知は許可済み",
      notifyDenied: "ブラウザ通知は拒否されています。サイト設定で有効化してください",
      notifyDefault: "ブラウザ通知は未リクエスト",
      notifyAsk: "通知許可をリクエスト",
      pluginsUpdateBadge: "更新 {updates}",
      recordsDiag: "記録と診断",
      queueIdle: "キューは空き", queueSummary: "キュー {parts}", queuePartPending: "待機 {n}", queuePartFailed: "失敗 {n}", queuePartExpired: "期限切れ {n}", queuePartDead: "失効 {n}",
      queueHint: "復帰時に自動実行 · タップで詳細",
      queueDetail: "キュー詳細", failedRecords: "失敗した呼び出し",
      callDetail: "呼び出し詳細", callsShowAll: "全{count}件",
      recordsGroup: "記録",
      liveUnavailable: "ダイナミックアイランド / ロック画面の進捗",
      firstCall: "最新：{source} · {tool} · {result}",
      runDisabled: "無効です。有効化してから実行してください", backgroundTask: "バックグラウンドタスク", devMode: "開発者モード", shareMode: "システム共有", sharePerm: "システム共有（送信先はあなたが選択）", attPerm: "添付ファイルの読み書き（ロック中のノートは不可）", unsigned: "未署名", devConfirmTitle: "開発者モードを有効化", devConfirmNote: "未署名プラグインをインストールでき、常時マークされます。信頼できる入手元のみにしてください。", adjust: "調整", collapse: "閉じる",  config: "プラグイン設定", configSave: "設定を保存", configSaved: "設定を保存しました", configClear: "消去", configSet: "設定済み", configUnset: "未設定", configRequired: "必須", configSecretNote: "シークレットはこの端末に暗号化保存され同期されません。同一オリジンのスクリプトからは理論上読めるため、信頼できるプラグインのみ入れてください。プラグインスクリプトは値を参照できません。", configMissing: "必須設定が未入力です。プラグイン詳細で入力してください。", configInvalid: "設定値が不正なため保存しませんでした。", cancel: "キャンセル", confirmAction: "確認", keyChanged: "署名キーが変更されています：このパッケージはインストール済み版と同じ署名者ではありません。続けるとこのプラグインの保存済みシークレットが消去されます。入手元を信頼できる場合のみ続けてください。", removeScope: "プラグイン本体、保存データ、設定とシークレット、ネットワーク、AI、コマンド、トリガーの許可、待機キュー、イベント購読を消去します。ノートには影響しません。", resultCount: "{n} 件完了", netSend: "送信する", },
    "ko-KR": { title: "Moment 확장", store: "플러그인 스토어",
      installed: "설치됨", install: "설치", run: "실행",
      remove: "제거", close: "닫기", empty: "없음",
      grants: "권한", read: "보기", write: "수정",
      ops: "유지", loading: "로딩 중…", failed: "실패",
      confirmInstall: "이 플러그인을 설치할까요? 필요한 권한:",
      confirmUpdate: "이 플러그인을 업데이트할까요? 필요한 권한:",
      result: "실행 결과",
      linkInstall: "링크에서 설치",
      linkPlaceholder: "플러그인 링크 붙여넣기(https://…, 확인 코드 가능)",
      fileImport: "파일에서 가져오기",
      checkUpdates: "업데이트 확인", update: "업데이트",
      updateAvailable: "업데이트 가능:", upToDate: "최신 버전입니다",
      installedOk: "설치됨", updatedOk: "업데이트됨",
      source: "출처: ",
      errHttps: "링크는 HTTPS여야 합니다",
      errLink: "링크가 유효하지 않습니다",
      errShaFormat: "링크의 확인 코드 형식이 올바르지 않습니다",
      errShaMismatch: "확인 코드가 맞지 않아 설치를 거부했습니다",
      errTooLarge: "플러그인이 256KB 제한을 초과해 거부했습니다",
      errBadPackage: "플러그인 패키지 형식이 잘못되었습니다",
      errSignature: "서명 검증에 실패해 거부했습니다",
      errDeclaration: "선언 검사에 실패했습니다",
      errDownload: "다운로드 실패(네트워크 또는 CORS)",
      errFileType: ".mplugin 또는 .moment-plugin.js 파일만 지원합니다",
      errDowngrade: "설치된 버전보다 오래되어 다운그레이드를 거부했습니다",
      errIndex: "스토어 색인을 가져오거나 해석하지 못했습니다",
      errMismatch: "스토어 항목과 일치하지 않아 거부했습니다",
      ui: "탭", relay: "AI 어시스턴트 연결",
      runStatus: "실행 상태",
      relayPaired: "페어링됨", relayUnpaired: "페어링 안 됨",
      relayConnected: "연결됨", relayConnecting: "연결 중",
      relayUnavailable: "Web에서는 아직 지원 안 함",
      pair: "페어링 시작", unpair: "연결 해제",
      confirmRemove:
        "이 플러그인을 제거하고 저장한 데이터도 지울까요?",
      opDone: "실행됨", opUnavailable: "Web에서 사용할 수 없음",
      opFailed: "실행 실패", opQueued: "실행 대기 중",
      confirmDeletePermanent:
        "이 노트를 영구 삭제할까요? 되돌릴 수 없습니다.",
      autodelTitle: "로그 자동 삭제",
      autodelConfirm: "켜면 30일이 지난 로그 보관본 {n}개를 즉시 삭제하고, 이후에도 30일이 지난 보관본을 자동 삭제합니다. 복구할 수 없습니다.",
      autodelConfirmBtn: "켜고 삭제",
      uiDrive: "UI 조작 선언: ",
      back: "뒤로", plugins: "플러그인",
      fingerprint: "기기 지문",
      enabled: "사용 중", disabled: "사용 안 함",
      detail: "세부 정보", declaredPerms: "필요한 권한",
      granted: "부여됨", notGranted: "부여 안 됨",
      signed: "서명됨", network: "연결 대상: ",
      networkNote: "현재는 보낼 내용만 준비하며 직접 온라인에 연결하지 않습니다.",
      netNote: "네트워크 연결은 별도 권한이 필요하며, 보낼 때마다 확인합니다.",
      netConfirm: "{name}이(가) 네트워크 전송을 요청합니다",
      netPurpose: "용도: ", netTarget: "대상: ",
      netCredential: "자격 증명 슬롯: ",
      netBody: "본문({bytes}바이트):",
      netBodyTruncated: "(본문 미리보기 잘림)",
      netQueryKeys: "쿼리 키: ",
      storeEmpty: "사용 가능한 플러그인이 없습니다. 새로고침해 다시 시도하세요.",
      installedEmpty: "설치된 플러그인이 없습니다. 스토어에서 설치하세요.",
      storeCatEmpty: "이 분류에는 플러그인이 없습니다. 다른 분류에는 사용 가능한 플러그인이 있습니다.", storeShowAll: "전체 보기", goStore: "스토어로 가기", callsFailedEmpty: "실패한 호출 없음", grantedCeilingNote: "부여됨은 페어링 때 선택한 상한을 뜻하며, 플러그인은 선언과 상한이 겹치는 범위만 사용할 수 있습니다.",
      refresh: "스토어 새로고침",
      otherInstall: "다른 설치 방법",
      queueTitle: "오프라인 대기열",
      queueEmpty: "대기열이 비어 있습니다",
      queueNote: "Web에서는 페이지가 열려 있거나 전경으로 돌아올 때 대기 명령을 순서대로 실행합니다. 탭을 닫으면 일시 중지되고 다시 열면 재개됩니다. 만료된 명령은 버려지며 다시 실행되지 않습니다.",
      queuePending: "대기 중", queueDone: "완료",
      queueFailed: "실패", queueExpired: "만료됨",
      queueDead: "폐기됨",
      recentCalls: "최근 호출",
      callsEmpty: "아직 호출이 없습니다. 플러그인을 실행하거나 페어링하면 결과가 표시됩니다.",
      callOk: "성공", callFailed: "완료되지 않음",
      callBlocked: "차단됨",
      notifyTitle: "알림",
      notifyNote: "페이지가 열려 있는 동안 결과가 여기에 표시됩니다. 브라우저 알림은 권한이 필요하며 탭을 닫으면 중단됩니다.",
      notifyGranted: "브라우저 알림 허용됨",
      notifyDenied: "브라우저 알림 거부됨. 사이트 설정에서 켜세요",
      notifyDefault: "브라우저 알림 미요청",
      notifyAsk: "알림 권한 요청",
      pluginsUpdateBadge: "업데이트 {updates}",
      recordsDiag: "기록 및 진단",
      queueIdle: "대기열 대기 없음", queueSummary: "대기열 {parts}", queuePartPending: "{n} 대기", queuePartFailed: "{n} 실패", queuePartExpired: "{n} 만료됨", queuePartDead: "{n} 폐기됨",
      queueHint: "복귀 시 자동 실행 · 눌러서 상세 보기",
      queueDetail: "대기열 상세", failedRecords: "실패한 호출",
      callDetail: "호출 상세", callsShowAll: "전체 {count}개",
      recordsGroup: "기록",
      liveUnavailable: "다이내믹 아일랜드 / 잠금 화면 진행",
      firstCall: "최근: {source} · {tool} · {result}",
      runDisabled: "사용 안 함 상태입니다. 먼저 사용으로 바꾸세요", backgroundTask: "백그라운드 작업", devMode: "개발자 모드", shareMode: "시스템 공유", sharePerm: "시스템 공유(대상은 직접 선택)", attPerm: "첨부 파일 읽기/쓰기(잠긴 노트는 불가)", unsigned: "서명 없음", devConfirmTitle: "개발자 모드 켜기", devConfirmNote: "서명 없는 플러그인을 설치할 수 있으며 상시 표시됩니다. 신뢰할 수 있는 출처만 설치하세요.", adjust: "조정", collapse: "접기",  config: "플러그인 설정", configSave: "설정 저장", configSaved: "설정이 저장되었습니다", configClear: "지우기", configSet: "설정됨", configUnset: "설정 안 됨", configRequired: "필수", configSecretNote: "비밀 값은 이 기기에 암호화되어 저장되며 동기화되지 않습니다. 동일 출처 스크립트가 이론상 읽을 수 있으니 신뢰할 수 있는 플러그인만 설치하세요. 플러그인 스크립트는 비밀 값을 볼 수 없습니다.", configMissing: "필수 설정이 비어 있습니다. 플러그인 상세에서 먼저 입력하세요.", configInvalid: "설정 값이 올바르지 않아 저장하지 않았습니다.", cancel: "취소", confirmAction: "확인", keyChanged: "서명 키가 바뀌었습니다: 이 패키지는 설치된 버전과 같은 서명자가 아닙니다. 계속하면 이 플러그인의 저장된 비밀 값이 지워집니다. 출처를 신뢰할 때만 계속하세요.", removeScope: "플러그인 본체, 저장된 데이터, 설정과 비밀 값, 네트워크, AI, 명령, 트리거 권한, 대기열, 이벤트 구독을 지웁니다. 노트 데이터에는 영향이 없습니다.", resultCount: "{n}개 완료", netSend: "전송", },
  };
  // 触发启用段文案（PHASE3 §4）：授权勾选/
  // 确认策略/待跑/运行账五语，面板专属串。
  const TRG_STR = {
    "zh-CN": { title: "自动触发", grant: "允许自动触发（默认关）",
      note: "仅在本页打开时补跑到期触发，不在后台运行。",
      pending: "待运行", runNow: "运行", dismiss: "忽略",
      ledger: "最近触发记录", skip: "后台跳过",
      defer: "待我确认后运行", preauthorized: "后台自动运行（仅非破坏动作）",
      schedule: "定时", event: "笔记变更时", shortcut: "快捷指令（本端不可用）" },
    "zh-TW": { title: "自動觸發", grant: "允許自動觸發（預設關）",
      note: "僅在本頁開啟時補跑到期觸發，不在背景執行。",
      pending: "待執行", runNow: "執行", dismiss: "忽略",
      ledger: "最近觸發記錄", skip: "背景跳過",
      defer: "待我確認後執行", preauthorized: "背景自動執行（僅非破壞動作）",
      schedule: "定時", event: "筆記變更時", shortcut: "快捷指令（本端不可用）" },
    "en-US": { title: "Automatic triggers", grant: "Allow automatic triggers (off by default)",
      note: "Due triggers catch up only while this page is open; nothing runs in the background.",
      pending: "Waiting to run", runNow: "Run", dismiss: "Dismiss",
      ledger: "Recent trigger runs", skip: "Skip in background",
      defer: "Ask me first", preauthorized: "Run automatically (non-destructive actions only)",
      schedule: "Schedule", event: "When notes change", shortcut: "Shortcut (unavailable here)" },
    "ja-JP": { title: "自動トリガー", grant: "自動トリガーを許可（既定オフ）",
      note: "期限切れトリガーはこのページを開いている間のみ補完実行され、バックグラウンドでは動きません。",
      pending: "実行待ち", runNow: "実行", dismiss: "無視",
      ledger: "最近のトリガー記録", skip: "バックグラウンドでスキップ",
      defer: "確認してから実行", preauthorized: "自動実行（非破壊アクションのみ）",
      schedule: "スケジュール", event: "ノート変更時", shortcut: "ショートカット（この端末では不可）" },
    "ko-KR": { title: "자동 트리거", grant: "자동 트리거 허용(기본 꺼짐)",
      note: "기한이 지난 트리거는 이 페이지를 연 동안에만 보충 실행되며 백그라운드에서는 실행되지 않습니다.",
      pending: "실행 대기", runNow: "실행", dismiss: "무시",
      ledger: "최근 트리거 기록", skip: "백그라운드에서 건너뛰기",
      defer: "확인 후 실행", preauthorized: "자동 실행(비파괴 동작만)",
      schedule: "예약", event: "노트 변경 시", shortcut: "단축어(이 기기에서 불가)" },
  };
  // AI 启用段文案（PHASE3 §5）：独立授权
  // 逐 mode 勾选/去向明示/日上限/用量账
  // 五语，面板专属串（iOS 认 lang 单源
  // bridge.plugin_ai_* 同义）。
  const AI_STR = {
    "zh-CN": { title: "AI 生成", note: "独立授权，默认关。云端走你自带密钥，插件看不到密钥明文。",
      onDevice: "端侧模型", byok: "自带密钥（云端）", mcp: "外部 MCP 服务",
      target: "去向", model: "模型", slot: "密钥槽",
      dailyLimit: "每日上限（次）", usage: "今日已用" },
    "zh-TW": { title: "AI 生成", note: "獨立授權，預設關。雲端走你自帶金鑰，外掛看不到金鑰明文。",
      onDevice: "端側模型", byok: "自帶金鑰（雲端）", mcp: "外部 MCP 服務",
      target: "去向", model: "模型", slot: "金鑰槽",
      dailyLimit: "每日上限（次）", usage: "今日已用" },
    "en-US": { title: "AI generation", note: "Separate permission, off by default. Cloud uses your own key; the plugin never sees it.",
      onDevice: "On-device model", byok: "Your own key (cloud)", mcp: "External MCP service",
      target: "Destination", model: "Model", slot: "Key slot",
      dailyLimit: "Daily limit (calls)", usage: "Used today" },
    "ja-JP": { title: "AI 生成", note: "独立した許可で既定オフ。クラウドは自分のキーを使い、プラグインはキーを参照できません。",
      onDevice: "端末内モデル", byok: "自分のキー（クラウド）", mcp: "外部 MCP サービス",
      target: "送信先", model: "モデル", slot: "キー枠",
      dailyLimit: "1日の上限（回）", usage: "本日の使用" },
    "ko-KR": { title: "AI 생성", note: "별도 권한이며 기본 꺼짐. 클라우드는 본인 키를 쓰며 플러그인은 키를 볼 수 없습니다.",
      onDevice: "기기 내 모델", byok: "본인 키(클라우드)", mcp: "외부 MCP 서비스",
      target: "대상", model: "모델", slot: "키 슬롯",
      dailyLimit: "일일 한도(회)", usage: "오늘 사용" },
  };
  // 命令位启用段文案（PHASE3 §3）：逐插件
  // 授权勾选（默认关）五语，面板专属串；
  // 共享键 bridge.plugin_commands 同文。
  const CMD_STR = {
    "zh-CN": { title: "命令位",
      grant: "在斜杠菜单、工具栏、笔记菜单与首页显示此插件命令（默认关）",
      note: "勾选后，声明的命令会出现在对应位置，点击即运行此插件。",
      places: { slash: "斜杠菜单", toolbar: "工具栏",
        noteMenu: "笔记菜单", home: "首页" } },
    "zh-TW": { title: "命令位",
      grant: "在斜線選單、工具列、筆記選單與首頁顯示此外掛命令（預設關）",
      note: "勾選後，宣告的命令會出現在對應位置，點按即執行此外掛。",
      places: { slash: "斜線選單", toolbar: "工具列",
        noteMenu: "筆記選單", home: "首頁" } },
    "en-US": { title: "Commands",
      grant: "Show this plugin's commands in the slash menu, toolbar, note menu and home (off by default)",
      note: "When on, declared commands appear at their placements; tapping one runs this plugin.",
      places: { slash: "Slash menu", toolbar: "Toolbar",
        noteMenu: "Note menu", home: "Home" } },
    "ja-JP": { title: "コマンド",
      grant: "スラッシュメニュー、ツールバー、ノートメニュー、ホームにこのプラグインのコマンドを表示（既定オフ）",
      note: "オンにすると、宣言されたコマンドが各配置に表示され、タップでこのプラグインを実行します。",
      places: { slash: "スラッシュメニュー",
        toolbar: "ツールバー",
        noteMenu: "ノートメニュー", home: "ホーム" } },
    "ko-KR": { title: "명령",
      grant: "슬래시 메뉴, 도구 모음, 노트 메뉴, 홈에 이 플러그인 명령 표시(기본 꺼짐)",
      note: "켜면 선언된 명령이 각 위치에 나타나며, 누르면 이 플러그인이 실행됩니다.",
      places: { slash: "슬래시 메뉴", toolbar: "도구 모음",
        noteMenu: "노트 메뉴", home: "홈" } },
  };
  // net 启用段文案（第五维授权总开关+逐
  // 条目勾选，默认关）五语，面板专属串；
  // 与 lang bridge.plugin_net_* 同文。
  const NET_STR = {
    "zh-CN": { title: "联网请求",
      note: "独立授权，默认关。勾选条目后，每次发送前仍会请你确认。",
      grant: "允许联网（默认关）", purpose: "用途：", slot: "凭据槽：" },
    "zh-TW": { title: "聯網請求",
      note: "獨立授權，預設關。勾選條目後，每次傳送前仍會請你確認。",
      grant: "允許連網（預設關）", purpose: "用途：", slot: "憑據槽：" },
    "en-US": { title: "Network requests",
      note: "Separate permission, off by default. You still confirm before every send.",
      grant: "Allow network access (off by default)", purpose: "Purpose: ", slot: "Credential slot: " },
    "ja-JP": { title: "ネットワーク接続",
      note: "独立した許可で既定オフ。項目を選んでも、送信のたびに確認します。",
      grant: "ネットワーク接続を許可（既定オフ）", purpose: "用途：", slot: "認証情報スロット：" },
    "ko-KR": { title: "네트워크 연결",
      note: "별도 권한이며 기본 꺼짐. 항목을 선택해도 보낼 때마다 확인합니다.",
      grant: "네트워크 연결 허용(기본 꺼짐)", purpose: "용도: ", slot: "자격 증명 슬롯: " },
  };
  const load = (k, d) => {
    try { return JSON.parse(localStorage.getItem(k)) || d; }
    catch (_) { return d; }
  };
  const save = (k, v) =>
    localStorage.setItem(k, JSON.stringify(v));
  // share 开关现读：未设默认开，显式关才关。
  const shareOn = () => {
    try {
      return localStorage.getItem(LS_SHARE) !== "false";
    } catch (_) { return true; }
  };
  const notifyOn = () => {
    try {
      return localStorage.getItem(LS_NOTIFY) === "true";
    } catch (_) { return false; }
  };
  // 完成通知实发单点：偏好关/未授权/页面可见
  // 一律不发（不假开关）；关闭标签页后无推送
  // 面，文案如实标注。回是否实发供探针断言。
  function notifyDone(title, body) {
    if (!notifyOn()
        || typeof Notification === "undefined"
        || Notification.permission !== "granted"
        || (typeof document !== "undefined"
          && !document.hidden))
      return false;
    try {
      new Notification(title, { body });
      return true;
    } catch (_) { return false; }
  }
  const esc = (s) => String(s ?? "").replace(/[&<>"]/g,
    (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;",
      '"': "&quot;" }[c]));
  const err = (code, message) =>
    Object.assign(new Error(message || code), { code });
  const parseSemver = H.pluginStore.parseSemver;
  const cmpSemver = H.pluginStore.compareVersion;
  // 最近调用账（高级记录组单源）：插件运行逐
  // 工具调用与 relay 分发共用此账，上限 50。
  function recordCall(source, tool, ok, code, ms) {
    const calls = load(LS_CALLS, []);
    calls.unshift({ ts: Date.now(), source, tool,
      ok: !!ok, code: code || (ok ? "ok" : "failed"),
      ...(typeof ms === "number" ? { ms } : {}) });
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
    // 主题令牌包 refresh 单点（themeLayout v1）：
    // 面板打开/启停/卸载/选择变更后重派生生效
    // 令牌（仅安装不生效、停用回落缺省），认
    // theme-layout.js 单源；缺席不呈现不报错。
    const refreshTheme = () => {
      const TH = global.MomentThemeLayout;
      if (TH) TH.refresh(plugins);
    };
    refreshTheme();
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
    // 触发调度器（triggers.js）：面板打开即
    // 补跑到期槽位、打开期间 60s tick；关闭面
    // 板停 tick（Web 不冒充后台）。run 认
    // runInstalled 同路（单并发闸/快照/落盘）。
    let triggerStore = null;
    let triggerSched = null;
    let triggerTimer = null;
    function ensureTriggers() {
      const T = global.MomentPluginTriggers;
      if (!T) return null;
      if (!triggerSched) {
        triggerStore = T.createStore();
        triggerSched = T.createScheduler({
          store: triggerStore,
          foreground: () =>
            document.visibilityState === "visible",
          listPlugins: () => Object.values(plugins)
            .map((rec) => ({ manifest: rec.manifest,
              enabled: rec.enabled !== false })),
          run: ({ manifest, invocation,
              preauthorized }) =>
            runInstalled(manifest.id,
              { invocation, preauthorized,
                quiet: true }),
          onDiag: (line) => log("PLUGIN " + line),
        });
      }
      return triggerSched;
    }
    let updates = {};
    // 商店真分页账（2026-12-31）：storeMeta 认
    // host meta（counts/pages/slim），storeCats
    // 按分类缓存已加载页条目与已加载至页号；
    // 渲染只认已加载条目，计数认 meta.counts，
    // 更新判定认 slim（未滚动到不漏报）。
    let storeMeta = null;
    let storeCats = {};
    let storeError = null;
    let storeObserver = null;
    let storeLoadInFlight = null;
    let busy = false;
    let runBusy = false;
    let view = "home"; // home | plugins | advanced | detail
    // 插件专属页（2026-12-28）：页眉锤子
    // 菜单三选一，默认商店，只呈对应面。
    let pluginPage = "store";
    let devMode = load(LS_DEV, false) === true;
    let category = "all";
    let categoryOpen = false;
    // 运行状态面展开态（同 iOS AdvUI）：
    // 队列明细/失败筛选/调用展开/调用详情。
    let advQueueOpen = false;
    let advFailedOnly = false;
    let advCallsExpanded = false;
    let advCallDetail = null;
    let storeLoadedAt = 0;
    let storeRefreshing = false;
    // 计数紧缩（与 core count_label 同规则
    // 标准 k/M、不用 w，2026-12-28 裁定）。
    const countLabel = (n) => {
      if (n < 1000) return String(n);
      const units = [[1e9, "B"], [1e6, "M"],
        [1e3, "k"]];
      let i = units.findIndex(([d]) => n >= d);
      for (;;) {
        const [d, u] = units[i];
        const t = Math.floor((n * 10 + d / 2) / d);
        if (t >= 10000 && i > 0) { i--; continue; }
        return (t % 10 === 0 ? t / 10
          : (t / 10).toFixed(1)) + u;
      }
    };
    const catDot = (cat) => ({
      ops: "var(--icon-data)",
      diag: "var(--icon-diag)",
      create: "var(--icon-create)",
      connector: "var(--icon-connect)",
    })[cat] || "var(--text-secondary)";
    // 插件图标（批四）：symbol 精确映射到
    // icons.rs 字形名，路径逐字对账锁
    // §175；tint 认 catDot 语义色。未知
    // symbol 回落 puzzle，不直显 SF 名。
    const PLUGIN_GLYPHS = {
      "file-text": "M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8Z|M14 2v6h6|M16 13H8|M16 17H8|M10 9H8",
      "activity": "M22 12h-4l-3 9L9 3l-3 9H2",
      "del": "M3 6h18|M19 6l-1 14a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2L5 6|M10 11v6|M14 11v6|M9 6V4a1 1 0 0 1 1-1h4a1 1 0 0 1 1 1v2",
      "stethoscope": "M5 3v6a5 5 0 0 0 10 0V3|M5 3H3m2 0h2m8 0h2m-2 0h-2|M10 14v3a5 5 0 0 0 10 0v-1|M20 13a2 2 0 1 0 0 4 2 2 0 0 0 0-4z",
      "table": "M4 4h16v16H4z|M4 9h16|M4 15h16|M12 4v16",
      "export": "M12 15V3m0 0 4 4m-4-4-4 4|M5 17v3h14v-3",
      "book": "M4 19.5A2.5 2.5 0 0 1 6.5 17H20V2H6.5A2.5 2.5 0 0 0 4 4.5z|M4 19.5A2.5 2.5 0 0 0 6.5 22H20v-5",
      "quote": "M6 17h5v-6H7v-1a2 2 0 0 1 2-2V6a5 5 0 0 0-5 5v6zm8 0h5v-6h-4v-1a2 2 0 0 1 2-2V6a5 5 0 0 0-5 5v6z",
      "columns": "M3 4h18v16H3z|M12 4v16",
      "bell": "M18 8a6 6 0 1 0-12 0c0 7-3 9-3 9h18s-3-2-3-9|M13.7 21a2 2 0 0 1-3.4 0",
      "copy": "M9 9h11v11H9z|M5 15H4V4h11v1",
      "image": "M4 5h16v14H4z|M8 10a1.5 1.5 0 1 0 0-3 1.5 1.5 0 0 0 0 3z|m4 16 5-5 3 3 3-4 5 6",
      "clock": "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18Z|M12 7v5l3 2",
      "calendar": "M5 5h14v15H5z|M5 10h14|M9 3v4|M15 3v4",
      "avatar": "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18Z|M12 12.5a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5Z|M7.3 17.8a5.2 5.2 0 0 1 9.4 0",
      "bulb": "M9 18h6|M10 22h4|M12 2a7 7 0 0 0-4 12.7c.6.5 1 1.4 1 2.3h6c0-.9.4-1.8 1-2.3A7 7 0 0 0 12 2z",
      "navigation": "M22 2 11 13|M22 2l-7 20-4-9-9-4z",
      "message": "M21 12a8 8 0 0 1-8 8H4l2-3a8 8 0 1 1 15-5z",
      "link": "M10 13a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1.7 1.7|M14 11a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1.7-1.7",
      "music": "M8 19a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5z|M17 17a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5z|M10.5 16V5l9-2v11",
      "globe": "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18Z|M3 12h18|M12 3a15 15 0 0 1 0 18|M12 3a15 15 0 0 0 0 18",
      "cloud": "M17.5 19a4.5 4.5 0 0 0 .4-8.98 6 6 0 0 0-11.6 1.4A4 4 0 0 0 7 19z",
      "paragraph": "M10 6h10|M4 10h16|M4 14h16|M4 18h8",
      "pin": "M12 17v5|M5 17h14v-1.76a2 2 0 0 0-1.11-1.79l-1.78-.9A2 2 0 0 1 15 10.76V6h1a2 2 0 0 0 0-4H8a2 2 0 0 0 0 4h1v4.76a2 2 0 0 1-1.11 1.79l-1.78.9A2 2 0 0 0 5 15.24Z",
      "attach": "M8.2 11.8l4.9-4.9a3 3 0 1 1 4.2 4.2l-6.5 6.5a5 5 0 1 1-7.1-7.1l7.1-7.1",
      "redo": "M23 4v6h-6|M20.49 15a9 9 0 1 1-2.12-9.36L23 10",
      "search": "M11 19a8 8 0 1 0 0-16 8 8 0 0 0 0 16Z|M21 21l-4.35-4.35",
      "zap": "M13 2 4 14h6l-1 8 9-12h-6z",
      "scissors": "M6 6a3 3 0 1 0 0.01 0z|M6 18a3 3 0 1 0 0.01 0z|M8.5 7.5 20 19|M8.5 16.5 20 5",
      "press": "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18Z|M12 17a5 5 0 1 0 0-10 5 5 0 0 0 0 10Z|M12 12h.01",
      "palette": "M12 3.5a8.5 8.5 0 1 0 8.5 8.5c0-1.1-.9-2-2-2h-1.6a1.8 1.8 0 0 1-1.8-1.8V6.5A3 3 0 0 0 12 3.5Z",
      "puzzle": "M14 7V4a2 2 0 0 0-4 0v3H7a2 2 0 0 0-2 2v3H2a2 2 0 0 0 0 4h3v3a2 2 0 0 0 2 2h3v-3a2 2 0 0 0 4 0v3h3a2 2 0 0 0 2-2v-3h3a2 2 0 0 0 0-4h-3V9a2 2 0 0 0-2-2z",
    };
    const PLUGIN_SYMBOL_GLYPH = {
      "doc.text.magnifyingglass": "search",
      "chart.bar.doc.horizontal": "activity",
      "trash": "del",
      "stethoscope": "stethoscope",
      "tablecells.badge.ellipsis": "table",
      "externaldrive.badge.checkmark": "export",
      "waveform.path.ecg": "activity",
      "book.pages": "book",
      "text.quote": "quote",
      "rectangle.3.group": "columns",
      "megaphone": "bell",
      "doc.on.doc": "copy",
      "photo.on.rectangle.angled": "image",
      "clock.arrow.circlepath": "clock",
      "rectangle.split.2x1": "columns",
      "calendar.badge.clock": "calendar",
      "text.book.closed": "book",
      "person.3": "avatar",
      "lightbulb": "bulb",
      "paperplane": "navigation",
      "bubble.left.and.bubble.right": "message",
      "square.grid.2x2": "table",
      "link": "link",
      "calendar.badge.exclamationmark": "calendar",
      "newspaper": "file-text",
      "music.note": "music",
      "music.note.list": "music",
      "globe": "globe",
      "cloud.sun": "cloud",
      "textformat": "paragraph",
      "pin": "pin",
      "calendar": "calendar",
      "paperclip": "attach",
      "arrow.triangle.2.circlepath": "redo",
      "magnifyingglass": "search",
      "dot.radiowaves.up.forward": "zap",
      "scissors": "scissors",
      "cursorarrow.rays": "press",
      "square.on.square": "copy",
      "paintpalette": "palette",
      "rectangle.compress.vertical": "columns",
      "rectangle.ratio.16.to.9": "image",
      "doc.richtext": "paragraph",
      "list.bullet": "paragraph",
      "photo": "image",
      "rectangle.expand.vertical": "columns",
    };
    // 裸图标（同 iOS pluginBadge）：38 槽保对齐、
    // 字形 24 分类语义色直显，无正方形包裹/实底/
    // 白字；详情档字形 28、槽 44（iOS pluginDetail
    // 槽 56 被头部 frame 44 收窄同值）。
    const pluginIconHtml = (icon, detail) => {
      const glyph = PLUGIN_SYMBOL_GLYPH[
        icon && icon.symbol] || "puzzle";
      const d = PLUGIN_GLYPHS[glyph];
      const paths = d.split("|").map((seg) =>
        `<path d="${seg}"/>`).join("");
      return `<span class="mn-plugin-icon${
          detail ? " mn-plugin-icon-detail" : ""}"
        aria-hidden="true" style="color:${
          catDot(icon && icon.tint)}">`
        + `<svg viewBox="0 0 24 24" fill="none"`
        + ` stroke="currentColor" stroke-width="2.2"`
        + ` stroke-linecap="round"`
        + ` stroke-linejoin="round">${paths}</svg></span>`;
    };
    // AI 权限卡：仅配对后出现，调整模式由卡内
    // 调整钮切换（非调整态格只呈状态）；出现
    // 动画只在未配对→配对的首次出现播一次，
    // 重渲染/调整切换不重播，断开后重置。
    let capAdjusting = false;
    let capShown = false;
    let detailId = null;
    // 卡片样式横屏对比预览目标（主人 id +
    // 目标键：""=默认骨架；点列表只换预览
    // 不写选择键，同 iOS）。
    let cardStylePreviewOwner = null;
    let cardStylePreviewKey = null;
    // 对比预览是本次详情会话暂态：详情
    // 开/关/换插件即清（同 iOS PluginUI
    // detail didSet），跨会话残留会使未
    // 设为当前的插件详情仍呈上次预览的
    // 默认骨架/他件样式，状态词与选择键
    // 单源派生分叉。清后详情恒认本插件+
    // 当前生效派生实时共享。
    const resetCardStylePreview = () => {
      cardStylePreviewOwner = null;
      cardStylePreviewKey = null;
    };
    // 坐标自动预填账：进详情读一次系统定位
    // 只填空字段（已填不覆盖），详情关/换
    // 插件重置；不另设插件定位开关，认已
    // 允许的系统定位权限，未授权走浏览器
    // 授权弹窗或手填（2026-12-28 裁定）。
    let autoLocatedFor = null;
    const log = (msg) => opts.onLog && opts.onLog(msg);
    // 旧天气 key 存量迁移（config.js 单点）：
    // 开面板即迁入天气插件 secret 配置，
    // 迁移成功记计数不记值；详情已开时
    // 重渲染呈现已设置态。
    if (global.MomentPluginConfig
        && global.MomentPluginConfig
          .migrateLegacyWeatherKeys)
      global.MomentPluginConfig
        .migrateLegacyWeatherKeys()
        .then((out) => {
          if (out && (out.migrated
              || out.superseded)) {
            log("plugin weather_key_migrated n="
              + out.migrated + " superseded="
              + out.superseded
              + " src=plugin-panel");
            if (document.getElementById(
                  "mn-plugin-panel") === root) {
              if (view === "plugins")
                renderInstalled();
              else if (view === "detail")
                renderDetail();
            }
          }
        })
        .catch(() => {});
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
      plugin_config_missing: t.configMissing,
      plugin_config_unavailable: t.configMissing,
    };
    // 用户文案只认本地化句（批四）：错误码与
    // 原文只进 Diag，不直显开发术语。
    const errText = (ex) => {
      const code = ex && ex.code;
      // 未知码不露原文（批四用户话），声明拒
      // 收保留具体原因（批一）；码只进 Diag。
      let msg = ERR_TEXT[code] || t.errBadPackage;
      if (code === "plugin_declaration_rejected"
          && ex.message && ex.message !== code)
        msg += "：" + ex.message;
      return t.failed + ": " + msg;
    };
    document.getElementById("mn-plugin-panel")?.remove();
    const root = document.createElement("div");
    root.id = "mn-plugin-panel";
    root.setAttribute("role", "dialog");
    // 整页子页（2026-12-28 与 iOS 同等重构）：
    // 旧底部 sheet+裸边框卡+文字关闭与 iOS
    // 整页（返回圆钮/标题胶囊/玻璃卡）两模
    // 两样，用户真机判几乎不可用；整替为
    // 子页族整页：根认 --primary-bg、内容
    // 限宽认 --subpage-cap、页眉玻璃控件档、
    // 卡认 glass-content 令牌单源。
    root.style.cssText = "position:fixed;inset:0;"
      + "z-index:var(--z-plugin-panel);"
      + "background:var(--mn-root-bg,var(--primary-bg));"
      + "overflow:auto;-webkit-overflow-scrolling:touch;"
      + "overscroll-behavior:contain";
    root.innerHTML = `<style>
      #mn-plugin-panel button{font:inherit;color:inherit;
        background:var(--glass-control-bg);
        backdrop-filter:var(--glass-control-filter);
        -webkit-backdrop-filter:var(--glass-control-filter);
        border:.5px solid var(--glass-control-border,
          var(--glass-control-border));
        border-radius:999px;padding:6px 14px;cursor:pointer;
        min-height:44px;font-weight:600}
      /* 页眉三栏弹性（2026-12-31 真机根治）：
         旧 46px 固定右列把锤子钮「商店」挤成
         竖排换行。左右 minmax(0,1fr) 均分余宽、
         标题恒居中，右钮胶囊按内容宽单行。 */
      #mn-plugin-panel .mn-chrome{display:grid;
        grid-template-columns:minmax(0,1fr) auto
          minmax(0,1fr);align-items:center;column-gap:10px;
        position:sticky;z-index:var(--z-sticky,2000);
        top:calc(env(safe-area-inset-top,0px) + 14px);
        margin-bottom:var(--set-gap)}
      #mn-plugin-panel .mn-chrome-btn{width:46px;height:46px;
        border-radius:50%;padding:0;display:flex;flex:none;
        align-items:center;justify-content:center;
        justify-self:start}
      #mn-plugin-panel .mn-title-capsule{justify-self:center;
        min-height:46px;display:flex;align-items:center;
        max-width:100%;overflow:hidden;text-overflow:ellipsis;
        padding:0 20px;border-radius:999px;
        background:var(--glass-control-bg);
        backdrop-filter:var(--glass-control-filter);
        -webkit-backdrop-filter:var(--glass-control-filter);
        border:.5px solid var(--glass-control-border,
          var(--glass-control-border));
        font-size:16px;font-weight:700;white-space:nowrap}
      #mn-plugin-panel .mn-card{
        background:var(--glass-content-bg);
        backdrop-filter:var(--glass-content-filter);
        -webkit-backdrop-filter:var(--glass-content-filter);
        border:.5px solid var(--glass-content-border,
          var(--glass-content-border));
        border-radius:var(--radius-28,28px);
        padding:14px var(--set-gap);margin-bottom:var(--set-gap);
        box-sizing:border-box}
      #mn-plugin-panel button:disabled{opacity:.45;cursor:default}
      /* 批四内联迁类：静态样式认令牌单源，
         动态值（色/宽）才留内联。 */
      #mn-plugin-panel .mn-note{color:var(--glass-label-color);
        font-size:13px;line-height:1.55}
      #mn-plugin-panel .mn-note-sm{color:var(--glass-label-color);
        font-size:12px;line-height:1.5}
      #mn-plugin-panel .mn-iconpack-head{display:flex;
        align-items:center;gap:10px}
      #mn-plugin-panel .mn-iconpack-title{flex:1;
        font-size:16px}
      #mn-plugin-panel .mn-iconpack-chip{font-size:12px;
        font-weight:700;border-radius:999px;
        padding:2px 10px}
      #mn-plugin-panel .mn-iconpack-preview{
        margin-top:12px}
      #mn-plugin-panel .mn-iconpack-warn{font-size:12px;
        margin-top:10px;color:var(--icon-warn)}
      #mn-plugin-panel .mn-iconpack-actions{display:flex;
        gap:12px;margin-top:12px}
      #mn-plugin-panel .mn-iconpack-primary{flex:1;
        padding:12px;background:var(--color-switch-on);
        color:var(--color-white);border:0;
        border-radius:999px;font-weight:700}
      #mn-plugin-panel .mn-iconpack-restore{flex:1;
        padding:12px;background:var(--card-bg);
        color:inherit;border:1px solid
        var(--border-color);border-radius:999px;
        font-weight:700}
      #mn-plugin-panel .mn-iconpack-primary:disabled{
        opacity:.45}
      /* blockLayout 详情段（内联棘轮：静态
         样式入类，动态状态色才留内联）。 */
      #mn-plugin-panel .bls-head{display:flex;
        align-items:center;gap:10px}
      #mn-plugin-panel .bls-title{flex:1;
        font-size:16px}
      #mn-plugin-panel .bls-status{font-size:12px;
        font-weight:700;border-radius:999px;
        padding:2px 10px}
      #mn-plugin-panel .bls-warn{font-size:12px;
        margin-top:10px;color:var(--icon-warn)}
      #mn-plugin-panel .bls-actions{display:flex;
        gap:12px;margin-top:12px}
      #mn-plugin-panel .bls-set{flex:1;padding:12px;
        background:var(--color-switch-on);
        color:var(--color-white);border:0;
        border-radius:999px;font-weight:700}
      #mn-plugin-panel .bls-restore{flex:1;
        padding:12px;background:var(--card-bg);
        color:inherit;
        border:1px solid var(--border-color);
        border-radius:999px;font-weight:700}
      #mn-plugin-panel .bls-preview-wrap{
        margin-top:12px}
      #mn-plugin-panel .mn-head{font-weight:700;font-size:15px;
        margin-bottom:8px}
      #mn-plugin-panel .mn-row{display:flex;align-items:center;
        gap:10px}
      #mn-plugin-panel .mn-row-between{display:flex;
        align-items:center;justify-content:space-between;gap:10px}
      #mn-plugin-panel .mn-grow{flex:1;min-width:0}
      #mn-plugin-panel .mn-title{font-weight:700}
      #mn-plugin-panel .mn-sub{color:var(--glass-label-color);
        font-size:12px;margin-top:2px}
      #mn-plugin-panel .mn-empty{color:var(--glass-label-color);
        font-size:13px;padding:8px 2px}
      #mn-plugin-panel .mn-result{white-space:pre-wrap;
        word-break:break-word;font-size:13px;line-height:1.6}
      #mn-plugin-panel .mn-enable{display:inline-flex;
        align-items:center;gap:6px;min-height:44px;
        min-width:44px;cursor:pointer;font-size:13px}
      #mn-plugin-panel .mn-plugin-icon{width:38px;height:38px;
        flex:none;display:flex;background:none;border:0;
        align-items:center;justify-content:center}
      #mn-plugin-panel .mn-plugin-icon svg{width:24px;height:24px}
      #mn-plugin-panel .mn-plugin-icon-detail{width:44px;height:44px}
      #mn-plugin-panel .mn-plugin-icon-detail svg{width:28px;height:28px}
      #mn-plugin-panel .mn-manual-note{color:var(--icon-create);
        font-size:12px;margin-top:2px}
      #mn-plugin-panel .mn-hammer{gap:6px;width:auto;
        min-width:46px;white-space:nowrap;justify-self:end;
        border-radius:999px;padding:0 14px;font-size:13px;
        font-weight:700}
      #mn-plugin-panel [data-role=chrome-spacer]{
        width:46px;height:46px;justify-self:end}
      /* 商店筛选行与刷新圆钮等高单源（2027-01-01
         真机照片 iOS 圆钮矮一圈，Web 实测筛选卡
         52 对圆钮 50 同病）：行高认 --store-row-h
         一处定义，筛选卡 min-height 与圆钮直径
         同认；展开态卡纵长不改令牌。 */
      #mn-plugin-panel .mn-store-filter-row{display:flex;
        --store-row-h:52px;
        gap:12px;align-items:flex-start;
        margin-bottom:var(--set-gap)}
      #mn-plugin-panel .mn-store-filter{flex:1;min-width:0}
      #mn-plugin-panel .mn-store-filter>.mn-card{
        margin-bottom:0;padding-top:3px;padding-bottom:3px;
        min-height:var(--store-row-h)}
      #mn-plugin-panel .mn-store-refresh{
        width:var(--store-row-h);
        height:var(--store-row-h);
        flex:none;align-self:flex-start;
        border-radius:50%;background:var(--glass-content-bg);
        color:var(--text-main);
        border:.5px solid var(--glass-content-border);
        backdrop-filter:var(--glass-content-filter);
        -webkit-backdrop-filter:var(--glass-content-filter);
        padding:0;font-size:17px;line-height:1}
      #mn-plugin-panel .mn-menu-item{display:flex;width:100%;
        align-items:center;justify-content:space-between;
        gap:10px;min-height:44px}
      #mn-plugin-panel .mn-chip{display:inline-flex;
        align-items:center;gap:4px;border-radius:999px;
        padding:2px 9px;font-size:12px;font-weight:600}
      #mn-plugin-panel .mn-kv{display:flex;
        justify-content:space-between;gap:12px;padding:5px 0;
        font-size:13px}
      #mn-plugin-panel .mn-kv-k{color:var(--glass-label-color)}
      #mn-plugin-panel .mn-section{margin-top:var(--set-gap)}
      #mn-plugin-panel .mn-list-row{padding:14px 0}
      #mn-plugin-panel .mn-list-row.divided{border-bottom:.5px solid var(--border-color)}
      #mn-plugin-panel .mn-list-main{display:flex;gap:12px;align-items:flex-start}
      #mn-plugin-panel .mn-list-name{font-weight:600}
      #mn-plugin-panel .mn-list-desc{font-size:13px;color:var(--glass-label-color)}
      #mn-plugin-panel .mn-list-meta{font-size:12px;color:var(--glass-label-color)}
      #mn-plugin-panel .mn-list-actions{margin-top:8px;display:flex;gap:8px;flex-wrap:wrap;align-items:center}
      #mn-plugin-panel .mn-home-row{width:100%;text-align:left;background:none;border:none;border-radius:0;backdrop-filter:none;-webkit-backdrop-filter:none;min-height:44px;color:inherit;font:inherit;cursor:pointer;padding:14px 0;display:flex;align-items:center;gap:12px}
      #mn-plugin-panel .mn-home-row.divided{border-top:.5px solid var(--border-color)}
      #mn-plugin-panel .mn-home-icon{flex:none;width:28px;display:flex;justify-content:center}
      #mn-plugin-panel .mn-home-title{font-size:16px}
      #mn-plugin-panel .mn-update-badge{flex:none;font-size:12px;font-weight:700;color:var(--color-white);background:var(--update-badge-bg);border-radius:999px;padding:4px 10px}
      #mn-plugin-panel .mn-app-perm{display:block;margin-top:8px;padding:0;border:0;background:none;font:inherit;font-size:12px;text-align:left;cursor:pointer;color:inherit;min-height:36px}
      #mn-plugin-panel .mn-app-perm-link{color:var(--color-accent-fg);text-decoration:underline;font-weight:700}
      #mn-plugin-panel .mn-detail-name{font-weight:700;font-size:17px}
      #mn-plugin-panel .mn-detail-head{display:flex;gap:12px;align-items:flex-start}
      #mn-plugin-panel .mn-head-actions{display:flex;gap:8px;flex-wrap:wrap;align-items:center;flex:1;min-width:0}
      #mn-plugin-panel .mn-stepper{flex:none;width:44px;min-width:44px;padding:6px 0}
      #mn-plugin-panel .mn-config-label{font-weight:600}
      #mn-plugin-panel .mn-preview-card{padding:16px;border:0.5px solid var(--border-color);border-radius:16px;margin:8px 0}
      #mn-plugin-panel .mn-preview-head{display:flex;align-items:center;gap:7px;font-size:12px;opacity:.65}
      #mn-plugin-panel .mn-preview-main{display:flex;align-items:center;gap:8px}
      #mn-plugin-panel .mn-preview-temp{font-size:40px;font-weight:700;line-height:1.21}
      #mn-plugin-panel .mn-preview-side{margin-left:auto;text-align:right;font-size:12px;font-weight:600;opacity:.65}
      #mn-plugin-panel .mn-preview-hourly{display:flex}
      #mn-plugin-panel .mn-preview-hourly>div{flex:1;text-align:center}
      #mn-plugin-panel .mn-preview-status{font-size:12px;opacity:.65;margin-top:8px}
      #mn-plugin-panel .mn-preview-row{display:flex;gap:8px;align-items:baseline;padding:5px 0}
      #mn-plugin-panel .mn-preview-row+.mn-preview-row{border-top:0.5px solid var(--border-color)}
      #mn-plugin-panel .mn-preview-title{font-size:15px;font-weight:600;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
      #mn-plugin-panel .mn-preview-excerpt{font-size:12px;opacity:.65;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
      #mn-plugin-panel .mn-preview-detail{margin-left:auto;font-size:12px;opacity:.65;white-space:nowrap}
      #mn-plugin-panel .mn-preview-hero{font-size:22px;font-weight:700;line-height:1.3}
      #mn-plugin-panel .mn-preview-count{font-size:12px;font-weight:600;opacity:.65}
      #mn-plugin-panel .mn-config-row{margin-top:10px}
      #mn-plugin-panel .mn-config-inline{margin-top:10px;display:flex;gap:12px;align-items:center}
      #mn-plugin-panel .mn-config-control{display:flex;gap:8px;align-items:center;margin-top:4px}
      #mn-plugin-panel .mn-flex-input{flex:1;min-width:160px}
      #mn-plugin-panel .mn-grow{flex:1}
      #mn-plugin-panel .mn-dim70{opacity:.7}
      #mn-plugin-panel .mn-strong600{font-weight:600}
      #mn-plugin-panel .mn-empty-card{padding:16px 0;color:var(--glass-label-color)}
      #mn-plugin-panel .mn-ceiling{opacity:.65;font-size:12px;margin-top:4px}
      #mn-plugin-panel .mn-decl-line{padding:8px 0;border-top:.5px solid var(--border-color);font-size:12px;opacity:.75}
      #mn-plugin-panel .mn-decl-line.warn{color:var(--color-warning-fg);opacity:1}
      /* 弹窗收敛全局组件单源：toast 复用
         .backup-toast（base.css）、确认复用
         .backup-modal-scrim/.backup-modal/
         .backup-btn 族（panels.css），此处只留
         差异修饰（层级抬 --z-top 越插件根层、
         多行文左对齐），不自持玻璃/圆角/字号/
         阴影/限宽数值族。 */
      .mn-toast{display:none;z-index:var(--z-top);
        white-space:pre-line;max-height:40dvh;
        overflow:auto;pointer-events:auto}
      .mn-confirm-scrim{z-index:var(--z-top)}
      .mn-confirm-body{white-space:pre-line;
        text-align:left;font-size:var(--font-14)}
      #mn-plugin-panel .mn-dim{color:var(--glass-label-color)}
      #mn-plugin-panel .mn-seg{display:inline-flex;gap:2px;background:var(--fill-hover);border-radius:999px;padding:2px}
      #mn-plugin-panel .mn-seg-btn{border:0;padding:5px 12px;background:none}
      #mn-plugin-panel .mn-seg-btn.on{background:var(--color-switch-on);color:var(--color-white);font-weight:700}
      #mn-plugin-panel .mn-textarea{flex:1;min-width:160px;resize:vertical}
      #mn-plugin-panel .mn-range{flex:1;min-width:140px;accent-color:var(--color-switch-on)}
      #mn-plugin-panel .mn-range-out{min-width:44px;text-align:right}
      #mn-plugin-panel .mn-pair{display:flex;gap:12px;align-items:start}
      #mn-plugin-panel .mn-action-row{margin-top:10px;display:flex;gap:8px;align-items:center;flex-wrap:wrap}
      #mn-plugin-panel .mn-plain-btn{border:0;background:none;padding:6px 2px;color:var(--color-accent-fg)}
      #mn-plugin-panel .mn-divider{border-top:.5px solid var(--border-color);margin:14px 0 2px}
      #mn-plugin-panel .mn-details{margin-top:12px}
      #mn-plugin-panel .mn-summary{cursor:pointer;font-weight:600}
      #mn-plugin-panel .mn-config-title{font-weight:600;margin-top:14px}
      #mn-plugin-panel .mn-save-wrap{margin-top:14px}
      #mn-plugin-panel .mn-save-btn{width:100%;padding:13px;background:var(--color-switch-on);color:var(--color-white);border:0;font-weight:700}
      #mn-plugin-panel .mn-chip-row{display:flex;gap:8px;flex-wrap:wrap}
      #mn-plugin-panel .mn-kv-row{display:flex;gap:12px;padding:8px 0;border-top:.5px solid var(--border-color)}
      #mn-plugin-panel .mn-kv-val{flex:1;text-align:right}
      #mn-plugin-panel .mn-perm-row{padding:8px 0}
      #mn-plugin-panel .mn-perm-row.divided{border-top:.5px solid var(--border-color)}
      #mn-plugin-panel .mn-perm-tools{color:var(--glass-label-color);margin-top:4px;padding-left:50px}
      #mn-plugin-panel .mn-cap-slot{position:relative;flex:none;width:38px;height:38px;display:flex;align-items:center;justify-content:center}
      #mn-plugin-panel input[type=url],
      #mn-plugin-panel input[type=text],
      #mn-plugin-panel input[type=password],
      #mn-plugin-panel input[type=number],
      #mn-plugin-panel textarea,
      #mn-plugin-panel select{font:inherit;color:inherit;
        background:var(--glass-control-bg);
        border:.5px solid var(--glass-control-border,
          var(--glass-control-border));
        border-radius:12px;padding:8px 12px;min-height:44px;
        box-sizing:border-box}
      /* 开关认全局 input.mn-switch 组件
         （base.css 同 editor toggle 令牌族），
         本面不自持开关样式。 */
      /* pair 并排两格均分，输入可收缩不溢出 */
      #mn-plugin-panel [data-config-pair] input:not(.mn-switch),
      #mn-plugin-panel [data-config-pair] textarea{
        min-width:0 !important;width:100%;
        box-sizing:border-box}
      /* 扩展页入子页族（2026-12-28 横屏同步）：
         sheet 限宽认 --subpage-cap（大屏 1020，
         旧 --sheet-cap 恒 720 退役）、双列槽距
         认 --subpage-gap 28（旧 12 退役）、
         内距认安全区、横屏正文缘距 70 距屏同
         base.css 共享折算式、关闭钮入右栏认
         --rail-btn-right（46 钮右缘 12/钮心 35）。
         令牌全出 tokens.css 单源，本注入样式
         只消费不自持数值族。 */
      #mn-plugin-panel .mn-sheet{
        container-type:inline-size;
        width:min(var(--subpage-cap,720px),100%);
        margin-inline:auto;min-height:100%;
        box-sizing:border-box;
        padding:calc(env(safe-area-inset-top,0px) + 14px)
          calc(var(--page-padding-x,20px)
            + env(safe-area-inset-right,0px))
          calc(40px + env(safe-area-inset-bottom,0px))
          calc(var(--page-padding-x,20px)
            + env(safe-area-inset-left,0px));
        transition:width .3s ease,padding .3s ease}
      #mn-plugin-panel .mn-cols{display:grid;gap:0;
        align-items:start;position:relative}
      @container (min-width:432px){
        #mn-plugin-panel .mn-cols{
          grid-template-columns:1fr 1fr;
          column-gap:var(--subpage-gap,28px)}
        #mn-plugin-panel .mn-cols::before{
          content:"";position:absolute;top:0;bottom:0;
          left:50%;width:1px;margin-left:-.5px;
          background:var(--border-color,var(--glass-control-border))}}
      /* 弹窗内双列（方案 A）：详情宽档左
         头部·权限、右配置·高级·动作栏，
         归栏认 detailSections column 键，
         槽距认 --subpage-gap；窄档单列序
         不变（左栏后右栏 DOM 序同旧）。 */
      #mn-plugin-panel .mn-detail-cols{
        display:grid;gap:0;align-items:start}
      /* 商店/已安装条目卡双列网格：宽档两列、
         窄档单列，卡内行不再靠分割线分条。 */
      #mn-plugin-panel .mn-entry-grid{
        display:grid;gap:0;align-items:start}
      #mn-plugin-panel .mn-entry-grid>.mn-card{
        margin-bottom:var(--set-gap)}
      @container (min-width:432px){
        #mn-plugin-panel .mn-detail-cols{
          grid-template-columns:1fr 1fr;
          column-gap:var(--subpage-gap,28px)}
        #mn-plugin-panel .mn-entry-grid{
          grid-template-columns:1fr 1fr;
          column-gap:var(--subpage-gap,28px)}}
      /* 卡片样式横屏主从对比（同 iOS 令牌）：
         容器≥432 左列表190/右预览弹性，
         ≥892 左300；窄档列表隐藏、单列逐个
         详情。风景照封面深色压暗协调。 */
      #mn-plugin-panel .mn-card-style-list{
        display:none}
      @container (min-width:432px){
        #mn-plugin-panel .mn-detail-cols.mn-compare{
          grid-template-columns:190px 1fr}
        #mn-plugin-panel .mn-card-style-list{
          display:block}}
      @container (min-width:892px){
        #mn-plugin-panel .mn-detail-cols.mn-compare{
          grid-template-columns:300px 1fr}}
      @media (prefers-color-scheme:dark){
        #mn-plugin-panel .mn-card-cover{
          filter:brightness(.82)}}
      /* 导出主题详情段（exportTheme v1）：
         呈现走类不走内联（棘轮只减不增）。 */
      #mn-plugin-panel .mn-export-theme-head{
        display:flex;align-items:center;gap:10px}
      #mn-plugin-panel .mn-export-theme-title{
        flex:1;font-size:16px}
      #mn-plugin-panel .mn-export-theme-status{
        font-size:12px;font-weight:700;
        border-radius:999px;padding:2px 10px}
      #mn-plugin-panel .mn-export-theme-status.is-current{
        color:var(--color-success-fg);
        background:color-mix(in srgb,
          var(--color-success-fg) 14%,transparent)}
      #mn-plugin-panel .mn-export-theme-status.is-idle{
        color:var(--text-secondary);
        background:color-mix(in srgb,
          var(--text-secondary) 14%,transparent)}
      #mn-plugin-panel .mn-export-theme-status.is-off{
        color:var(--color-warning-fg);
        background:color-mix(in srgb,
          var(--color-warning-fg) 14%,transparent)}
      #mn-plugin-panel .mn-export-theme-preview{
        margin-top:12px}
      #mn-plugin-panel .mn-export-theme-warn{
        font-size:12px;margin-top:10px;
        color:var(--icon-warn)}
      #mn-plugin-panel .mn-export-theme-actions{
        display:flex;gap:12px;margin-top:12px}
      #mn-plugin-panel .mn-export-theme-set{
        flex:1;padding:12px;border:0;
        background:var(--color-switch-on);
        color:var(--color-white);
        border-radius:999px;font-weight:700}
      #mn-plugin-panel .mn-export-theme-set:disabled{
        opacity:.45}
      #mn-plugin-panel .mn-export-theme-restore{
        flex:1;padding:12px;
        background:var(--card-bg);color:inherit;
        border:1px solid var(--border-color);
        border-radius:999px;font-weight:700}
      /* 无容器查询降级：视口宽派生 472=
         容器432+双侧内距40（旧700谓词退役），
         与容器段同体。 */
      @supports not (container-type:inline-size){
        @media (min-width:472px){
          #mn-plugin-panel .mn-cols{
            grid-template-columns:1fr 1fr;
            column-gap:var(--subpage-gap,28px)}
          #mn-plugin-panel .mn-detail-cols{
            grid-template-columns:1fr 1fr;
            column-gap:var(--subpage-gap,28px)}
          #mn-plugin-panel .mn-entry-grid{
            grid-template-columns:1fr 1fr;
            column-gap:var(--subpage-gap,28px)}
          #mn-plugin-panel .mn-detail-cols.mn-compare{
            grid-template-columns:190px 1fr}
          #mn-plugin-panel .mn-card-style-list{
            display:block}}
        @media (min-width:932px){
          #mn-plugin-panel .mn-detail-cols.mn-compare{
            grid-template-columns:300px 1fr}}}
      @media (orientation:landscape) and (max-height:560px)
          and (pointer:coarse){
        #mn-plugin-panel .mn-sheet{
          padding-top:calc(env(safe-area-inset-top,0px)
            + var(--landscape-chrome-top,14px));
          padding-left:calc(max(var(--page-padding-x,20px),
            var(--rail-body-left,70px) - max(0px,
            (var(--axis-w,100vw) - var(--subpage-cap,720px))/2)));
          padding-right:calc(max(var(--page-padding-x,20px),
            var(--rail-body-right,70px) - max(0px,
            (var(--axis-w,100vw) - var(--subpage-cap,720px))/2)))}
        #mn-plugin-panel .mn-sheet{
          padding-bottom:calc(var(--landscape-bottom-pad,32px)
            + env(safe-area-inset-bottom,0px))}
        #mn-plugin-panel .mn-chrome{margin-bottom:var(--set-gap)}}
      /* 手机横屏形态细分（批三）：432 容器阈值
         在 667 横（内容 527）硬上双列致条目/
         详情列 250、对比预览 309 挤压。手机横
         屏且窗宽 <768（852 横列 342 不挤压保
         双列）条目网格/详情双列/主从对比回单
         列整页（对比列表隐藏同窄档），主页语
         义双栏 mn-cols 为当页特性保留。本段后
         写于容器段与降级段胜出；cardStyle-
         CompareWide 同谓词镜像。 */
      @media (orientation:landscape) and (max-height:560px)
          and (pointer:coarse) and (max-width:767px){
        #mn-plugin-panel .mn-entry-grid,
        #mn-plugin-panel .mn-detail-cols,
        #mn-plugin-panel .mn-detail-cols.mn-compare{
          grid-template-columns:1fr}
        #mn-plugin-panel .mn-card-style-list{
          display:none}}
      /* 焦点环（批三）：面板钮/输入/选择统一认
         --glass-focus-ring，仅键盘聚焦呈现。 */
      #mn-plugin-panel button:focus-visible,
      #mn-plugin-panel input:focus-visible,
      #mn-plugin-panel select:focus-visible,
      #mn-plugin-panel textarea:focus-visible,
      #mn-plugin-panel [tabindex]:focus-visible{
        outline:3px solid var(--glass-focus-ring);
        outline-offset:2px}
      @keyframes mnCapIn{from{opacity:0;
        transform:translateY(8px)}
        to{opacity:1;transform:none}}
      @keyframes mnCapFade{from{opacity:0}
        to{opacity:1}}
      #mn-plugin-panel .mn-cap-in{
        animation:mnCapIn .28s ease-out}
      @media (prefers-reduced-motion:reduce){
        #mn-plugin-panel .mn-cap-in{
          animation-name:mnCapFade}}
      </style><div class="mn-sheet">
      <div class="mn-chrome">
        <button class="mn-chrome-btn" data-act="close"
          aria-label="${esc(t.close)}"><svg width="20" height="20"
          viewBox="0 0 24 24" fill="none" stroke="currentColor"
          stroke-width="2.4" stroke-linecap="round"
          stroke-linejoin="round" aria-hidden="true">
          <path d="M15 5l-7 7 7 7"/></svg></button>
        <strong class="mn-title-capsule"
          data-role="panel-title">${esc(t.title)}</strong>
        <button class="mn-chrome-btn mn-hammer"
          data-act="plugin-page-menu" aria-haspopup="menu"
          aria-expanded="false" style="display:none"><svg width="22" height="22" viewBox="0 0 24 24" aria-hidden="true"><g data-hammer-body fill="currentColor"><path transform="translate(2.2 2.2) scale(0.084375)" d="M251.34,112,183.88,44.08a96.1,96.1,0,0,0-135.77,0l-.09.09L34.25,58.4A8,8,0,0,0,45.74,69.53L59.47,55.35a79.92,79.92,0,0,1,18.71-13.9L124.68,88l-96,96a16,16,0,0,0,0,22.63l20.69,20.69a16,16,0,0,0,22.63,0l96-96,14.34,14.34h0L200,163.3a16,16,0,0,0,22.63,0l28.69-28.69A16,16,0,0,0,251.34,112ZM60.68,216,40,195.31l68-68L128.68,148ZM162.34,114.32,140,136.67,119.31,116l22.35-22.35a8,8,0,0,0,0-11.32L94.32,35a80,80,0,0,1,78.23,20.41l44.22,44.51L188,128.66l-14.34-14.34A8,8,0,0,0,162.34,114.32Zm49,37.66-12-12L228,111.25l12,12Z"/></g><g data-hammer-spark stroke="currentColor" stroke-width="1.5" stroke-linecap="round" fill="none"><path d="M1.9 3.8 0.4 3.0M2.9 2.5 1.8 1.0M4.7 1.9 5.0 0.8"/></g></svg><span data-role="plugin-page-current"></span></button>
        <span data-role="chrome-spacer"></span>
        <div data-role="plugin-page-panel" role="menu"
          style="display:none;position:absolute;right:0;top:48px;
          z-index:var(--z-popover);min-width:168px;padding:6px;
          background:var(--glass-overlay-bg);
          backdrop-filter:var(--glass-overlay-filter);
          -webkit-backdrop-filter:var(--glass-overlay-filter);
          border:.5px solid var(--glass-overlay-border);
          border-radius:var(--radius-22);
          box-shadow:var(--glass-shadow)"></div></div>
      <div data-role="body">
        ${esc(t.loading)}</div></div>
      <div data-role="toast" role="status" class="backup-toast mn-toast"></div>`;
    document.body.appendChild(root);
    const bodyEl = root.querySelector("[data-role=body]");
    const toastEl = root.querySelector("[data-role=toast]");
    const titleEl = root.querySelector(
      "[data-role=panel-title]");
    // 页眉锤子菜单（2026-12-28）：插件页
    // 恒在，菜单三项当前项打勾，点选切
    // 专属页；点外/再点钮关闭。
    const pageMenuBtn = root.querySelector(
      "[data-act=plugin-page-menu]");
    const pagePanel = root.querySelector(
      "[data-role=plugin-page-panel]");
    const PLUGIN_PAGES = [
      ["store", "bridge.plugin_tab_store"],
      ["installed",
        "bridge.plugin_tab_installed"],
      ["developer", "bridge.adv_developer"]];
    // Phosphor hammer regular +
    // 爪尖左上三短芒火花（定 B），双端单色
    // currentColor、字形盒 22；
    // 粗体档锤体描边加粗、火花
    // 放大（与 iOS 同义）。Web 无
    // 粗体文本媒体查询，认钮计算字重
    // （字重令牌/浏览器映射升档即跟随）。
    function applyHammerWeight() {
      const w = parseInt(getComputedStyle(
        pageMenuBtn).fontWeight, 10) || 400;
      const bold = w >= 600;
      const hb = pageMenuBtn.querySelector(
        "[data-hammer-body]");
      hb?.setAttribute("stroke",
        bold ? "currentColor" : "none");
      hb?.setAttribute("stroke-width",
        bold ? "6.4" : "0");
      pageMenuBtn.querySelector(
        "[data-hammer-spark]")?.setAttribute(
          "stroke-width", bold ? "2" : "1.5");
    }
    function closePageMenu() {
      pagePanel.style.display = "none";
      pageMenuBtn.setAttribute(
        "aria-expanded", "false");
    }
    const pageCurrentEl = root.querySelector(
      "[data-role=plugin-page-current]");
    function syncPageMenuBtn() {
      const cur = PLUGIN_PAGES.find(
        ([id]) => id === pluginPage)
        || PLUGIN_PAGES[0];
      const label = lt(cur[1], cur[0]);
      if (pageCurrentEl)
        pageCurrentEl.textContent = label;
      pageMenuBtn.setAttribute("aria-label",
        lt("bridge.plugin_page_menu_aria",
          t.plugins) + ": " + label);
    }
    syncPageMenuBtn();
    pageMenuBtn.onclick = (ev) => {
      ev.stopPropagation();
      const open = pagePanel.style.display
        !== "none";
      if (open) { closePageMenu(); return; }
      pagePanel.innerHTML = PLUGIN_PAGES.map(
        ([id, key]) =>
          `<button role="menuitemradio" class="mn-menu-item"
            aria-checked="${pluginPage === id}"
            data-plugin-page="${id}"
            style="border:none;background:none;
            padding:10px 12px;text-align:left;
            ${pluginPage === id
              ? "font-weight:700" : ""}">
            <span>${esc(lt(key, id))}</span>
            <span aria-hidden="true">${
              pluginPage === id ? "✓" : ""}</span>
            </button>`).join("");
      pagePanel.style.display = "block";
      pageMenuBtn.setAttribute(
        "aria-expanded", "true");
      pagePanel.querySelectorAll(
        "[data-plugin-page]").forEach((el) =>
        el.onclick = () => {
          pluginPage = el.dataset.pluginPage;
          closePageMenu();
          syncPageMenuBtn();
          renderPlugins();
        });
    };
    root.addEventListener("click", (ev) => {
      if (!pagePanel.contains(ev.target)
          && ev.target !== pageMenuBtn)
        closePageMenu();
    });
    // 旋转/缩放跨对比宽窄档时重渲染详情
    // （预览目标随形态：窄档回本插件）。
    let cardStyleWideBucket = null;
    global.addEventListener("resize", () => {
      if (view !== "detail" || !detailId) return;
      const wide = cardStyleCompareWide();
      if (cardStyleWideBucket === wide) return;
      cardStyleWideBucket = wide;
      render();
    });
    // 反馈统一 toast（页底 pre 与原始 JSON 退役）：
    // 成功 3s、失败/信息 6s 自动收起，进行中常驻
    // 待完成态顶替；新条顶替旧条并重置计时。
    let toastTimer = null;
    function showToast(msg, kind) {
      if (toastTimer) clearTimeout(toastTimer);
      toastEl.textContent = String(msg || "");
      toastEl.setAttribute("role",
        kind === "error" ? "alert" : "status");
      toastEl.style.color = kind === "error"
        ? "var(--color-danger-fg)" : "var(--text-main)";
      toastEl.style.display = "block";
      if (kind !== "progress") {
        const ms = kind === "success" ? 3000 : 6000;
        toastTimer = setTimeout(() => {
          toastEl.style.display = "none";
        }, ms);
      }
    }
    // 运行结果人话摘要：字符串直呈、数组报项数、
    // 对象只取 message/text/title 文案，其余报
    // 已执行——原始 JSON 永不上用户面。
    function summarizeResult(v) {
      if (typeof v === "string")
        return v.trim() ? v : t.opDone;
      if (typeof v === "number"
          || typeof v === "boolean") return String(v);
      if (Array.isArray(v))
        return tf(t.resultCount, { n: v.length });
      if (v && typeof v === "object") {
        for (const k of ["message", "text", "title"])
          if (typeof v[k] === "string" && v[k].trim())
            return v[k];
      }
      return t.opDone;
    }
    const showResult = (v, kind, notes) => {
      let text = summarizeResult(v);
      if (notes && notes.length)
        text += "\n" + notes.join("\n");
      const k = kind || (text.startsWith(t.failed + ":")
        ? "error" : "success");
      showToast(text, k);
    };
    // 自研确认弹窗单点（原生 confirm 七处全替）：
    // 文案认 app 语言 STR/lt，危险分级恒红（主危
    // 险实红、次危险描边红），Esc/点遮罩=取消，
    // 焦点陷阱+归还，安全面标记防界面操控驱动，
    // 多个确认排队逐个呈现不叠层。
    let confirmQueue = Promise.resolve();
    function confirmDialog(o) {
      const run = () => new Promise((resolve) => {
        const prevFocus = document.activeElement;
        const scrim = document.createElement("div");
        scrim.setAttribute("data-safety",
          "moment.safety.confirm");
        scrim.setAttribute("data-moment-safety",
          "confirm");
        scrim.className = "backup-modal-scrim"
          + " mn-confirm-scrim";
        const tone = { primary: "primary",
          danger: "danger-solid",
          "danger-outline": "danger" }[o.tone]
          || "primary";
        const lines = Array.isArray(o.body)
          ? o.body : [o.body || ""];
        scrim.innerHTML = `<div role="alertdialog"
          aria-modal="true" aria-label="${esc(o.title)}"
          class="backup-modal">
          <div class="backup-modal-title">${esc(o.title)}</div>
          <div class="backup-modal-msg mn-confirm-body">${lines.map(
              (l) => esc(l)).join("\n")}</div>
          <div class="backup-modal-actions">
            <button type="button" data-confirm-ok
              class="backup-btn ${tone}">${esc(o.confirmLabel
                || t.confirmAction)}</button>
            <button type="button" data-confirm-cancel
              class="backup-btn secondary">
              ${esc(o.cancelLabel || t.cancel)}</button>
          </div></div>`;
        document.body.appendChild(scrim);
        log("plugin confirm shown tone=" + tone
          + " src=plugin-panel");
        const okBtn = scrim.querySelector(
          "[data-confirm-ok]");
        const cancelBtn = scrim.querySelector(
          "[data-confirm-cancel]");
        let settled = false;
        const done = (v) => {
          if (settled) return;
          settled = true;
          document.removeEventListener(
            "keydown", onKey, true);
          scrim.remove();
          if (prevFocus && prevFocus.isConnected
              && prevFocus.focus) {
            try {
              prevFocus.focus({ preventScroll: true });
            } catch (_) { prevFocus.focus(); }
          }
          resolve(v);
        };
        const onKey = (e) => {
          if (e.key === "Escape") {
            e.preventDefault();
            e.stopPropagation();
            done(false);
          } else if (e.key === "Tab") {
            const btns = [okBtn, cancelBtn];
            const i = btns.indexOf(
              document.activeElement);
            e.preventDefault();
            btns[e.shiftKey
              ? (i <= 0 ? btns.length - 1 : i - 1)
              : (i < 0 || i === btns.length - 1
                ? 0 : i + 1)].focus();
          }
        };
        document.addEventListener(
          "keydown", onKey, true);
        scrim.addEventListener("click", (e) => {
          if (e.target === scrim) done(false);
        });
        okBtn.onclick = () => done(true);
        cancelBtn.onclick = () => done(false);
        (tone.startsWith("danger")
          ? cancelBtn : okBtn).focus();
      });
      const p = confirmQueue.then(run, run);
      confirmQueue = p.then(() => {}, () => {});
      return p;
    }
    // 插件 moment.confirm 钩子单点（手动运行与离
    // 线队列共用）：标题认插件名+插件标题，正文
    // 认插件消息，按钮文案随 app 语言。
    const pluginConfirm = (manifest, title, message) =>
      confirmDialog({
        title: manifest.name + " · " + title,
        body: message,
        confirmLabel: t.confirmAction,
        tone: "primary",
      });
    // 忙碌禁用：guarded 全程禁用面板内控件防连点
    // （确认弹窗挂 body 不受影响），结束只恢复仍
    // 在文档且由本轮禁用的控件。
    function setPanelBusy(on) {
      if (on) {
        const disabled = [];
        root.querySelectorAll(
          "button,input,select,textarea")
          .forEach((el) => {
            if (!el.disabled) {
              el.disabled = true;
              disabled.push(el);
            }
          });
        root.setAttribute("aria-busy", "true");
        return disabled;
      }
      root.removeAttribute("aria-busy");
      return [];
    }
    async function guarded(src, fn) {
      if (busy) return;
      busy = true;
      const disabled = setPanelBusy(true);
      try { await fn(); }
      catch (ex) {
        log("plugin install failed src=" + src
          + " code=" + (ex.code || ex.message || ex));
        showResult(errText(ex));
      } finally {
        busy = false;
        setPanelBusy(false);
        disabled.forEach((el) => {
          if (el.isConnected) el.disabled = false;
        });
      }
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
    // hideConfig：已装详情已有配置表单，
    // 不再复述配置摘要（2026-12-28 统一）；
    // 安装确认与商店详情仍明示声明。
    function permParts(m, hideConfig) {
      const grants = liveGrants();
      const byLayer = {};
      for (const tool of m.tools || []) {
        const layer = H.toolLayer
          ? H.toolLayer(tool) : "read";
        (byLayer[layer] = byLayer[layer] || [])
          .push(toolLabel(tool));
      }
      const groups = ["read", "write", "ops"]
        .filter((layer) => byLayer[layer])
        .map((layer) => ({ layer,
          granted: !!grants[layer],
          tools: byLayer[layer] }));
      if ((m.uiDrive || []).length)
        groups.push({ layer: "ui",
          granted: !!grants.ui,
          tools: m.uiDrive.map((u) => lt(
            "bridge.plugin_uidrive_" + u, u)) });
      // 声明行警告分级：联网/分享/附件为高
      // 敏感警告档，配置/命令/触发/AI 为普
      // 通声明档，详情页不整片警告色误导。
      const lines = [];
      const declLine = (text, warn) =>
        lines.push({ text, warn: !!warn });
      if ((m.net || []).length) {
        // net 声明逐条目明示 host/方法/用途
        // （安装确认面，NET.md §2）；授权勾选
        // 归详情 net 段，本面只呈现不代勾。
        for (const e of m.net)
          declLine(t.network + e.host + " "
            + (e.methods || []).join("/")
            + " " + (e.paths || []).join(" ")
            + "。" + t.netPurpose + e.purpose, true);
        declLine(t.netNote, true);
      } else if ((m.network || []).length)
        declLine(t.network + m.network.join(", ")
          + "。" + t.networkNote, true);
      // config 声明明示标签与必填（安装确认
      // 面，secret 只列标签不显值）。
      if (!hideConfig && (m.config || []).length)
        declLine(t.config + "："
          + m.config.map((f) => configLabel(m.id, f)
            + (f.required
              ? "（" + t.configRequired + "）"
              : "")).join("、"));
      if ((m.share || []).length)
        declLine(t.sharePerm, true);
      if (m.attachments === true)
        declLine(t.attPerm, true);
      // 命令位声明明示（PHASE3 §2）：标题+
      // 位，授权默认关须详情页勾选，安装
      // 确认不代勾。
      const ct = CMD_STR[opts.lang]
        || CMD_STR["zh-CN"];
      const cmdDecl = global.MomentPluginCommands
        ? global.MomentPluginCommands
            .declaredCommands(m)
        : ((m.contributes || {}).commands || []);
      for (const c of cmdDecl)
        declLine(ct.title + "：" + c.title
          + "（" + (c.placements || [])
              .join("/") + "）");
      // 触发声明明示（PHASE3 §2）：种类+时形
      // 态+确认策略，授权默认关须详情页勾选，
      // 安装确认不代勾。
      const tt = TRG_STR[opts.lang]
        || TRG_STR["zh-CN"];
      for (const trg of m.triggers || [])
        declLine(tt.title + "：" + trg.id
          + "（" + (tt[trg.kind] || trg.kind)
          + (trg.dailyAt ? " " + trg.dailyAt : "")
          + (trg.everyMinutes
            ? " " + trg.everyMinutes + "min" : "")
          + "，" + (tt[trg.confirmPolicy
              || "defer"] || "") + "）");
      // AI 声明明示（PHASE3 §5）：mode/域名/
      // 模型/密钥槽，独立授权默认关须详情页
      // 勾选，安装确认不代勾、密钥不显值。
      if (m.ai && Array.isArray(m.ai.modes)) {
        const at = AI_STR[opts.lang]
          || AI_STR["zh-CN"];
        const modeLabel = (mode) =>
          mode === "on-device" ? at.onDevice
            : mode === "byok" ? at.byok : at.mcp;
        declLine(at.title + "："
          + m.ai.modes.map(modeLabel).join("、")
          + (m.ai.host
            ? "，" + at.target + " " + m.ai.host
            : "")
          + (m.ai.model
            ? "，" + at.model + " " + m.ai.model
            : "")
          + (m.ai.credentialSlot
            ? "，" + at.slot + " "
              + m.ai.credentialSlot : ""));
      }
      return { groups, decl: lines };
    }
    function permLines(m, hideConfig) {
      const parts = permParts(m, hideConfig);
      const layerName = (layer) =>
        layer === "ui" ? t.ui : t[layer];
      return parts.groups.map((g) =>
        layerName(g.layer) + "："
        + g.tools.join("、")
        + (g.granted ? ""
          : "（" + t.notGranted + "）"))
        .concat(parts.decl.map((d) => d.text));
    }
    // 运行模式审计判据（同 iOS
    // needsManualRun）：声明工具无写层、
    // 无联网/分享/界面操控声明、脚本无
    // 确认/分享/联网/AI 外发调用、无命令/
    // 触发/AI 声明者为只读盘点类，安装即
    // 生效不设运行钮；其余副作用保留运行。
    const WRITE_TOOLS = new Set([
      "notes_create", "notes_soft_delete",
      "notes_restore_deleted",
      "notes_delete_permanent", "notes_batch",
      "editor_insert_block", "editor_update_block",
      "editor_set_block_type", "editor_delete_block",
      "editor_move_block", "editor_open",
      "editor_focus_block", "editor_save_now",
      "settings_set_language", "settings_set_toggle",
      "settings_clear_weather_key",
      "backup_restore_snapshot", "ops_refresh",
      "ops_command_issue", "ops_command_revoke",
      "rescue_try_normal_start",
      "rescue_arm_safe_mode", "rescue_clear_caches",
      "rescue_open_readonly"]);
    function needsManualRun(m, source) {
      if ((m.tools || []).some(
        (x) => WRITE_TOOLS.has(x))) return true;
      if ((m.network || []).length
          || (m.net || []).length
          || (m.share || []).length
          || (m.uiDrive || []).length
          || m.attachments) return true;
      const cmds = m.contributes
        && m.contributes.commands;
      if ((cmds || []).length
          || (m.triggers || []).length
          || m.ai) return true;
      const body = String(source || "");
      return [".confirm(", ".share(", ".net(",
        ".ai(", ".uiDrive("]
        .some((x) => body.includes(x));
    }
    function maybeAutoRun(id) {
      const rec = plugins[id];
      if (!rec || rec.enabled === false) return;
      if (needsManualRun(rec.manifest,
          rec.source)) return;
      runInstalled(id, { quiet: true })
        .catch(() => {});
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
      await H.verifyPackage(pkg,
        { allowUnsigned: devMode });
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
      // 换钥明示：签名者变更单独成行并升危险级，
      // 不再只靠标题从「更新」变「安装」暗示。
      const okInstall = await confirmDialog({
        title: head,
        body: [m.name + " " + m.version + " · "
            + m.author,
          ...(keyChanged ? [t.keyChanged] : []),
          ...permLines(m),
          t.source + o.sourceLabel],
        confirmLabel: o.isUpdate && !keyChanged
          ? t.update : t.install,
        tone: keyChanged ? "danger" : "primary",
      });
      if (!okInstall) return null;
      const display = o.entry ? {
        name: o.entry.name,
        description: o.entry.description,
        nameI18n: o.entry.nameI18n,
        descriptionI18n: o.entry.descriptionI18n,
        icon: o.entry.icon || null,
      } : (existing && existing.display) || null;
      // 配置对账：同 key 同 type 保留值，
      // type 变更/key 消失删项，同 id 换
      // 签名钥清全部 secret（防冒名继承）。
      if (global.MomentPluginConfig)
        global.MomentPluginConfig.reconcile(
          existing ? existing.manifest : null,
          m, { keyChanged: !!keyChanged });
      // 触发声明变更即权限 diff：清旧授权与
      // 待跑，须重新勾选（PHASE3 §2）。
      if (existing && ensureTriggers()
          && JSON.stringify(
              existing.manifest.triggers || [])
            !== JSON.stringify(m.triggers || []))
        triggerStore.clearPlugin(m.id);
      // 命令声明变更即权限 diff：清旧授权，
      // 须重新勾选（PHASE3 §2，旧授权不沿用）。
      if (existing && global.MomentPluginCommands
          && JSON.stringify(
              existing.manifest.contributes || null)
            !== JSON.stringify(
              m.contributes || null))
        global.MomentPluginCommands
          .clearGrant(m.id);
      plugins[m.id] = { manifest: m, source, display,
        enabled: existing
          ? existing.enabled !== false : true };
      save(LS_PLUGINS, plugins);
      delete updates[m.id];
      log("plugin install id=" + m.id + " version="
        + m.version + " src=" + o.src);
      // 只读盘点类安装即生效自动运行；
      // required 配置未填宿主拒跑，补填
      // 保存后自动重跑。
      maybeAutoRun(m.id);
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
    const storeCatState = (cat) =>
      storeCats[cat] || (storeCats[cat] = {
        entries: [], loadedThrough: 0,
        loading: false, pageError: null });
    const storeHasMore = (cat) => !!(storeMeta
      && storeCatState(cat).loadedThrough
        < (storeMeta.pages[cat] || 0));
    // 已加载条目并集（详情只认此：行来源天然
    // 在位，未加载条目不进详情）。
    const loadedStoreEntries = () => {
      const seen = new Set(), out = [];
      for (const cat of Object.keys(storeCats))
        for (const p of storeCats[cat].entries)
          if (!seen.has(p.id)) {
            seen.add(p.id); out.push(p);
          }
      return out;
    };
    function refreshUpdates() {
      // 更新判定认 meta.slim 单源（与桥
      // plugins_list 同计数），不认已加载条目。
      updates = H.pluginStore.updatesOf(
        storeMeta ? storeMeta.slim : [], plugins);
      return updates;
    }
    async function loadStore(force) {
      // 进页自动拉+过期静默重拉（TTL 6 小时认
      // host meta 拉取时刻，旧数据先呈现；刷新
      // 圆钮/检查更新强制重拉并重置已加载页）。
      // 首拉 meta 与当前分类第 1 页并行；强制刷
      // 新先 meta 后第 1 页（meta 变更 host 已清
      // 页账，第 1 页必为新账，不混旧页）。
      const cat = category;
      const metaAt = storeLoadedAt || H.pluginStore
        .indexCache.updatedAtMs || 0;
      const fresh = metaAt
        && Date.now() - metaAt < 6 * 3600e3;
      if (storeMeta && !force && fresh
          && storeCatState(cat).loadedThrough >= 1)
        return storeCatState(cat).entries;
      if (storeLoadInFlight) {
        // 防重入：同路并发合并；强制刷新排在在
        // 飞拉取之后执行，不拿非强制结果冒充。
        if (!force) return storeLoadInFlight;
        await storeLoadInFlight.catch(() => {});
        return loadStore(true);
      }
      const task = (async () => {
        storeRefreshing = true;
        try {
          let meta, firstPage;
          if (force || (!fresh
              && H.pluginStore.indexCache.meta)) {
            meta = await H.pluginStore
              .fetchMeta(true);
            firstPage = await H.pluginStore
              .fetchPage(cat, 1);
            storeCats = {};
          } else {
            [meta, firstPage] = await Promise.all([
              H.pluginStore.fetchMeta(false),
              H.pluginStore.fetchPage(cat, 1)]);
          }
          storeMeta = meta;
          const st = storeCatState(cat);
          if (st.loadedThrough < 1) {
            st.entries = firstPage.slice();
            st.loadedThrough = 1;
            st.pageError = null;
          }
          storeLoadedAt = H.pluginStore
            .indexCache.updatedAtMs || Date.now();
          storeError = null;
          refreshUpdates();
        } catch (ex) {
          storeError = ex.code ? ex
            : err("plugin_index_fetch_failed");
        } finally { storeRefreshing = false; }
        return storeCatState(cat).entries;
      })();
      storeLoadInFlight = task;
      try { return await task; }
      finally {
        if (storeLoadInFlight === task)
          storeLoadInFlight = null;
      }
    }
    // 懒加载下一页（哨兵近底触发）：防重入认
    // 分类 loading 闸；重置后旧账对象失效，迟
    // 到结果不回填新账。成功只追加渲染新卡，
    // 不整表重建已加载卡。
    async function loadNextStorePage(cat) {
      const st = storeCatState(cat);
      if (st.loading || !storeHasMore(cat)) return;
      st.loading = true;
      st.pageError = null;
      updateStoreSentinel(cat);
      try {
        const page = st.loadedThrough + 1;
        const entries = await H.pluginStore
          .fetchPage(cat, page);
        if (storeCats[cat] !== st) return;
        const seen = new Set(
          st.entries.map((p) => p.id));
        const added = entries.filter(
          (p) => !seen.has(p.id));
        st.entries.push(...added);
        st.loadedThrough = page;
        if (view === "plugins"
            && pluginPage === "store"
            && category === cat)
          appendStoreCards(added, cat);
      } catch (ex) {
        if (storeCats[cat] === st)
          st.pageError = ex.code ? ex
            : err("plugin_index_fetch_failed");
      } finally {
        st.loading = false;
        if (view === "plugins"
            && pluginPage === "store"
            && category === cat)
          updateStoreSentinel(cat);
      }
    }
    async function updateFromEntry(entry) {
      // updates 认 slim（无 url/sha256）：更新执
      // 行按 id 定位完整条目（已加载认已加载，
      // 未加载只拉 slim.page 该页），不全量。
      const full = entry && entry.url ? entry
        : await H.pluginStore
            .fetchEntryById(entry.id);
      if (!full) throw err("plugin_not_in_index");
      const source = await downloadSource(
        new URL(full.url));
      return installChain(source, {
        expectedSha: full.sha256, entry: full,
        isUpdate: true,
        src: "update", sourceLabel: full.url });
    }
    // AI 四层 2×2 格（扩展融合，与 iOS 同路径同色）：
    // 查看 eye 蓝 / 修改 edit 粉 / 维护 wrench 青 /
    // 界面操控 navigation 橙；图标路径与 icons.rs
    // 同源字面，色认令牌回落值。
    // 四层字形几何与 iOS PermGlyph.segments
    // 同坐标单源（2027-01-01 统一：旧
    // Lucide 形与 iOS 自绘段分叉，墨迹盒
    // 双端不一）；光学等大校准系数认
    // CAP_OPTICAL，与 iOS opticalScale
    // 同值——眼横宽扁纵拉、笔/扳手放大、
    // 箭头窄高纵压，墨迹高统一约 13。
    const CAP_ICONS = {
      read: ["var(--color-accent-fg)",
        "M3 12 6 7.5 12 5.5 18 7.5 21 12|M21 12 18 16.5 12 18.5 6 16.5 3 12|M9 12a3 3 0 1 0 6 0a3 3 0 1 0-6 0"],
      write: ["var(--icon-create)",
        "M5 19 6.2 14.8 16.5 4.5 19.5 7.5 9.2 17.8 5 19|M14.8 6.2 17.8 9.2"],
      ops: ["var(--icon-diag)",
        "M18.5 4.8 19.7 6.2 20.4 7.9 20.5 9.7 19.9 11.4 18.9 12.9 17.4 13.9 15.7 14.5 13.9 14.4 12.2 13.7 10.8 12.5 6 19|M17.5 4.8 14.8 8.2 18 10.5"],
      ui: ["var(--icon-connect)",
        "M6 3.5 18 11 12.8 12.3 15.5 19 12.5 20.3 9.8 13.8 6 17 6 3.5"],
    };
    const CAP_OPTICAL = {
      read: [0.95, 1.15], write: [1.08, 1.08],
      ops: [1.08, 1.08], ui: [1.0, 0.95],
    };
    const capSvg = (layer, granted, size) => {
      const [token, d] = CAP_ICONS[layer];
      const color = granted
        ? token : "var(--text-secondary)";
      const paths = d.split("|").map((seg) =>
        `<path d="${seg}" stroke="${color}" stroke-width="2"`
        + ` stroke-linecap="round" stroke-linejoin="round"`
        + ` fill="none"/>`).join("");
      const [ox, oy] = CAP_OPTICAL[layer];
      return `<svg viewBox="0 0 24 24" width="${size || 34}" height="${size || 34}"`
        + ` fill="none" aria-hidden="true"><g transform="translate(12 12) scale(${ox} ${oy}) translate(-12 -12)">${paths}</g></svg>`;
    };
    // 授权徽章（与 iOS PermGrantCheck 同几何
    // 同色，2026-12-30 B 实心小徽章）：已授
    // 18px 实心绿圆+白勾，与格内图标/标题
    // 统一 18 同水平线；未授灰空心圆灰勾。
    const capCheck = (granted) => {
      const green =
        "var(--color-success,var(--icon-safe))";
      const grey = "var(--text-secondary)";
      return `<svg viewBox="0 0 24 24" width="18" height="18"`
        + ` fill="none" aria-hidden="true" style="flex:none">`
        + (granted
          ? `<circle cx="12" cy="12" r="12"`
            + ` fill="${green}"/>`
          : `<circle cx="12" cy="12" r="11.1"`
            + ` fill="none" stroke="${grey}"`
            + ` stroke-opacity="0.85"`
            + ` stroke-width="1.8"/>`)
        + `<path d="M7 12.5 10.5 16 17 8.5"`
        + ` stroke="${granted ? "var(--color-white)" : grey}"`
        + ` stroke-width="2.6" stroke-linecap="round"`
        + ` stroke-linejoin="round"/></svg>`;
    };
    // 除外小标（与 iOS PermExclusionBadge 同
    // 几何）：查看/修改锁+斜杠（锁定笔记除
    // 外）、界面盾+斜杠（确认面除外）、维护
    // 无标；描述文字只在调整面详细说明保留。
    const capExclusion = (layer, granted, size) => {
      const badge = size || 22;
      if (layer === "ops") return "";
      const tint = granted
        ? "var(--glass-label-color)"
        : "var(--text-secondary)";
      const glyph = layer === "ui"
        ? `<path d="M12 3 19 5.5V11c0 4.5-3 7.5-7 9.5`
          + `C8 18.5 5 15.5 5 11V5.5Z"/>`
        : `<rect x="6" y="11" width="12" height="9" rx="2"/>`
          + `<path d="M9 11V8a3 3 0 0 1 6 0v3"/>`;
      return `<span aria-hidden="true" style="position:absolute;`
        + `right:-4px;bottom:-4px;width:${badge}px;height:${badge}px;`
        + `border-radius:50%;display:flex;align-items:center;`
        + `justify-content:center;`
        + `background:var(--glass-control-bg);`
        + `backdrop-filter:var(--glass-control-filter);`
        + `-webkit-backdrop-filter:var(--glass-control-filter);`
        + `border:.5px solid var(--glass-control-border);`
        + `box-sizing:border-box">`
        + `<svg viewBox="0 0 24 24" width="${Math.round(badge * 15 / 22)}" height="${Math.round(badge * 15 / 22)}"`
        + ` fill="none" stroke="${tint}" stroke-width="2"`
        + ` stroke-linecap="round" stroke-linejoin="round">`
        + `${glyph}</svg>`
        + `<svg viewBox="0 0 22 22" width="${badge}" height="${badge}"`
        + ` style="position:absolute;inset:0" fill="none"`
        + ` stroke="${tint}" stroke-width="1.6"`
        + ` stroke-linecap="round">`
        + `<path d="M4 18 18 4"/></svg></span>`;
    };
    // 卸载清隔离区：插件数据仓条目 + 前缀键 +
    // events 订阅（owner=id）+ queue 条目
    // （owner/pluginId=id），回清除计数记 Diag。
    function clearPluginData(id) {
      // 第五维授权随卸载清（重装不继承旧勾选）。
      if (global.MomentPluginNet)
        global.MomentPluginNet.clearGrant(id);
      // AI 独立授权与用量账随卸载清。
      if (global.MomentPluginAI) {
        global.MomentPluginAI.clearGrant(id);
        global.MomentPluginAI.clearUsage(id);
      }
      // 配置与密钥随卸载清（永不同步、
      // 卸载零残留）。
      if (global.MomentPluginConfig)
        global.MomentPluginConfig
          .clearPlugin(id);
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
    // 无快照供数时过期归档份数兜底：归档仓
    // moment_diag_archives_v1 同截止判据
    // （冻结时刻早于 30 天前，diag.rs 同口径）。
    function autodelExpiredFallback() {
      try {
        const arch = JSON.parse(localStorage.getItem(
          "moment_diag_archives_v1") || "[]");
        const cutoff = Date.now() - 30 * 86400000;
        return Array.isArray(arch) ? arch.filter(
          (a) => a && a.at < cutoff).length : 0;
      } catch (_) { return 0; }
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
        notes.push(toolLabel(name) + ": " + label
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
            notes.push(toolLabel(name) + ": " + t.opFailed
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
            notes.push(toolLabel(name) + ": " + t.opFailed
              + " (" + (op.key || "") + ")");
          } else if (op.value
              && localStorage.getItem(
                "moment_diag_autodel_v1") !== "1"
              && !await confirmDialog({
                // 同门根治：插件开启自动删除与诊断
                // 页 UI 同确认面（报将删过期份数、
                // 危险实红、安全面防界面操控驱动）；
                // 份数认快照供数（Rust 同判据），
                // 无快照认归档仓同截止兜底。
                title: t.autodelTitle,
                body: t.autodelConfirm.replace("{n}",
                  String(opts.snapshot?.settings
                    ?.diagAutodelExpired
                    ?? autodelExpiredFallback())),
                confirmLabel: t.autodelConfirmBtn,
                tone: "danger",
              })) {
            notes.push(toolLabel(name) + ": "
              + t.opFailed + " (cancelled)");
          } else if (opts.onApply) {
            // 确认后转发带 confirmed，Rust apply
            // 侧同门认此才执行关→开。
            forward.push(op.value
              ? { ...op, confirmed: true } : op);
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
            notes.push(toolLabel(name) + ": " + t.opFailed
              + " (" + id + ")");
          } else if (!await confirmDialog({
              title: t.confirmDeletePermanent,
              body: orig.title || id,
              confirmLabel: lt("action.delete", t.remove),
              tone: "danger",
            })) {
            restoreMemo(id);
            notes.push(toolLabel(name) + ": " + t.opFailed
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
    // attrs 携 class 时并入 mn-card 同一属性
    // （旧重复 class 属性后者被浏览器丢弃，
    // mn-cap-in 等附加类恒失效）。
    const card = (inner, attrs, styleExtra) => {
      const extra = /class="([^"]*)"/.exec(attrs || "");
      const rest = (attrs || "").replace(
        /class="[^"]*"/, "");
      return `<div class="mn-card`
        + (extra ? " " + extra[1] : "") + `" ${rest}`
        + (styleExtra ? ` style="${styleExtra}"` : "")
        + `>${inner}</div>`;
    };
    const note = (s) =>
      `<div class="mn-note-sm">${esc(s)}</div>`;
    const head = (s) =>
      `<div class="mn-head">${esc(s)}</div>`;
    // 反向互链行（2026-12-28，与 iOS 同句同
    // 键）：AI 权限卡底句内「应用权限」成链
    // （accent+下划线+粗体），点按关面板并派
    // moment-open-permissions 直达独立应用
    // 权限页（main.rs 监听单点）；正向互链句
    // 在权限页摘要 hero 内开本面板。
    const appPermLink = () => {
      const line = lt("perm.reverse_line",
        "系统权限在应用权限中管理");
      const link = lt("perm.app_title", "应用权限");
      const i = line.indexOf(link);
      const inner = i < 0 ? esc(line)
        : esc(line.slice(0, i))
          + `<span class="mn-app-perm-link">`
          + esc(link) + `</span>`
          + esc(line.slice(i + link.length));
      return `<button type="button" data-act="app-perm"
        class="mn-app-perm" aria-label="${esc(line)}">
        ${inner}</button>`;
    };
    // 列表行（2026-12-28 分割线+呼吸感）：
    // 上下 14 呼吸、行间 .5px --border-color
    // 分割线（iOS borderSoft 同值，文本起对齐
    // 即满卡内宽），末行不加线。
    function row(name, desc, meta, buttons, extra,
        opts) {
      const divided = !(opts && opts.last);
      return `<div class="mn-list-row${divided
          ? " divided" : ""}">
        <div class="mn-list-main">
          ${(opts && opts.iconHtml) || ""}
          <div class="mn-grow">
            <div class="mn-list-name">${esc(name)}</div>
            <div class="mn-list-desc">${esc(desc)}</div>
            <div class="mn-list-meta">${esc(meta)}</div>
          </div>
        </div>
        <div class="mn-list-actions">${buttons}</div>
        ${extra || ""}</div>`;
    }
    // 配置表单（宿主原生渲染：有 configLayout
    // 认骨架分组/行型/控件，无 layout 字段
    // 按声明序）：secret 掩码输入、已存只显已设置
    // 与清除入口永不回显明文，非密 default
    // 预填；整面挂安全标记 moment.safety.
    // config，界面操控不可驱动。保存认
    // config.js save 单点，Diag 只记 key 名。
    // 天气插件详情即「首页天气」段（2026-
    // 12-28 裁定）：坐标/单位认声明字段，
    // 和风/彩云 key 为宿主托管 secret 字段
    // qweatherKey/caiyunKey 合成进表单单一
    // 入口（manifest 若声明同名/snake 拼写
    // 去重不双显），无独立天气页/静态假行。
    const WEATHER_PLUGIN_ID =
      "app.moment.official.weather";
    const WEATHER_SECRET_KEYS = ["qweatherKey",
      "caiyunKey", "qweather_key", "caiyun_key"];
    // 当前生效数据源（312 双端同账：Web
    // 无系统 WeatherKit，和风优先/彩云兜
    // 底；认 weather_cache provider 实时
    // 显示，iOS 认 activeProvider）。
    function weatherProviderLabel() {
      try {
        const c = JSON.parse(
          localStorage.getItem("weather_cache")
          || "{}");
        if (c.provider === "caiyun")
          return "彩云（兜底）";
        if (c.provider === "qweather")
          return "和风";
      } catch (_) {}
      return "和风（优先）/彩云（兜底）";
    }
    function effectiveManifest(m) {
      if (m.id !== WEATHER_PLUGIN_ID) return m;
      const declared = (m.config || []).filter(
        (f) => !WEATHER_SECRET_KEYS.includes(f.key));
      return { ...m, config: [...declared,
        { key: "qweatherKey", type: "secret",
          label: lt("settings.weather_qweather",
            "和风天气密钥")
            + "（当前生效数据源："
            + weatherProviderLabel() + "）",
          required: false },
        { key: "caiyunKey", type: "secret",
          label: lt("settings.weather_caiyun",
            "彩云天气密钥"), required: false }] };
    }
    function notifyWeatherConfigChanged() {
      try {
        localStorage.removeItem("weather_cache");
      } catch (_) {}
      global.dispatchEvent(new CustomEvent(
        "moment-weather-config-changed"));
    }
    // 配置本地化（批四）：不改签名 schema，
    // 官方件按 plugin id+key 认 lang config.*
    // 显示名，选项值不变只换显示；声明带
    // labelI18n/optionsI18n 时优先认声明。
    const configLabel = (pluginId, s) => {
      if (s.labelI18n)
        return s.labelI18n[opts.lang]
          || s.labelI18n["zh-CN"] || s.label;
      switch (pluginId + ":" + s.key) {
        case "app.moment.official.weather:lat":
          return lt("config.label_lat", s.label);
        case "app.moment.official.weather:lon":
          return lt("config.label_lon", s.label);
        case "app.moment.official.weather:units":
          return lt("config.label_units", s.label);
        case "app.moment.official.backup-freshness:last_backup_date":
          return lt("config.label_last_backup_date",
            s.label);
        case "app.moment.official.rss-subscribe:feed_url":
          return lt("config.label_feed_url", s.label);
        case "app.moment.official.web-clip:page_url":
          return lt("config.label_page_url", s.label);
        default: return s.label;
      }
    };
    const configOptionLabel = (s, o) => {
      if (s.optionsI18n && s.optionsI18n[o])
        return s.optionsI18n[o][opts.lang]
          || s.optionsI18n[o]["zh-CN"] || o;
      if (o === "摄氏")
        return lt("config.option_celsius", o);
      if (o === "华氏")
        return lt("config.option_fahrenheit", o);
      return o;
    };

    // preview 声明解释器（双端同式）：声明
    // 解析认 config.js previewDecl 单源；
    // weather 认 weather_cache 快照、recent/
    // pinned/todo 认宿主快照 memos 只读
    // （锁定篇不入源），字段缺席不占位、
    // 无数据认空态、声明坏不显不拒包。
    function notePreviewHtml(d) {
      const C = global.MomentPluginConfig;
      const snap = C.previewRows(d.source,
        (opts.snapshot || {}).memos || []);
      const heading = lt(
        "bridge.widget_" + d.source, d.source);
      const countLabel = tf(lt(
        d.source === "todo"
          ? "bridge.widget_todo_open"
          : "bridge.widget_count_notes",
        "{n}"), { n: snap.count });
      const has = (f) => d.fields.includes(f);
      const detailOf = (row) => row.detail
        || (d.source === "pinned"
          ? lt("bridge.widget_pinned_mark", "")
          : "");
      const rowHtml = (row) =>
        `<div class="mn-preview-row">`
        + (has("checked")
          ? `<span>${row.checked
              ? "✓" : "○"}</span>` : "")
        + `<span style="min-width:0">`
        + (has("title")
          ? `<div class="mn-preview-title">`
            + `${esc(row.title)}</div>` : "")
        + (has("excerpt") && row.excerpt
          ? `<div class="mn-preview-excerpt">`
            + `${esc(row.excerpt)}</div>` : "")
        + `</span>`
        + (has("detail") && detailOf(row)
          ? `<span class="mn-preview-detail">`
            + `${esc(detailOf(row))}</span>`
          : "")
        + `</div>`;
      let body = "";
      if (!snap.rows.length) {
        body = `<div class="mn-preview-head">`
          + `<span>${esc(heading)}</span></div>`
          + `<div>${esc(lt(d.empty
              || ("bridge.widget_" + d.source
                + "_empty"), ""))}</div>`;
      } else if (d.layout === "hero") {
        const first = snap.rows[0];
        body = `<div class="mn-preview-head">`
          + `<span>${esc(heading)}</span>`
          + (has("count")
            ? `<span class="mn-preview-count" `
              + `style="margin-left:auto">`
              + `${esc(countLabel)}</span>` : "")
          + `</div>`
          + (has("title")
            ? `<div class="mn-preview-hero">`
              + `${esc(first.title)}</div>` : "")
          + (has("excerpt") && first.excerpt
            ? `<div class="mn-preview-excerpt">`
              + `${esc(first.excerpt)}</div>` : "")
          + snap.rows.slice(1, 4)
              .map(rowHtml).join("");
      } else if (d.layout === "compact"
          || d.layout === "inline") {
        const first = snap.rows[0];
        body = `<div class="mn-preview-row">`
          + (has("checked")
            ? `<span>${first.checked
                ? "✓" : "○"}</span>` : "")
          + (has("title")
            ? `<span class="mn-preview-title">`
              + `${esc(first.title)}</span>` : "")
          + (has("detail") && detailOf(first)
            ? `<span class="mn-preview-detail">`
              + `${esc(detailOf(first))}</span>`
            : "")
          + (has("count")
            ? `<span class="mn-preview-count">`
              + `${esc(countLabel)}</span>` : "")
          + `</div>`;
      } else if (d.layout === "stacked") {
        const first = snap.rows[0];
        body = [has("count") ? countLabel : "",
          has("title") ? first.title : "",
          has("excerpt") ? first.excerpt : "",
          has("detail") ? detailOf(first) : ""]
          .filter(Boolean).map(esc)
          .join("<br>");
      } else {
        // list（widgetMedium 非天气降级同此）。
        body = `<div class="mn-preview-head">`
          + `<span>${esc(heading)}</span>`
          + (has("count")
            ? `<span class="mn-preview-count" `
              + `style="margin-left:auto">`
              + `${esc(countLabel)}</span>` : "")
          + `</div>`
          + snap.rows.slice(0, 5)
              .map(rowHtml).join("");
      }
      return `<div class="mn-preview-card" `
        + `data-preview-layout="${esc(d.layout)}" `
        + `data-preview-source="${esc(d.source)}">`
        + body + `</div>`;
    }
    function previewCardHtml(m) {
      const C = global.MomentPluginConfig;
      const d = C && C.previewDecl
        ? C.previewDecl(m.preview) : null;
      if (!d) return "";
      if (d.source !== "weather")
        return notePreviewHtml(d);
      let c = {};
      try { c = JSON.parse(localStorage
        .getItem("weather_cache") || "{}"); }
      catch (_) {}
      const has = typeof c.temp === "number";
      const time = c.ts ? new Date(c.ts)
        .toTimeString().slice(0, 5) : "";
      const cond = c.condKey
        ? lt(c.condKey, c.condition || "")
        : (c.condition || "");
      const val = { city: c.city || "",
        temp: has ? c.temp + "°" : "",
        condition: cond,
        high: typeof c.high === "number"
          ? "↑" + c.high + "°" : "",
        low: typeof c.low === "number"
          ? "↓" + c.low + "°" : "" };
      const statusKey = (d.status || {})[
        c.provider] || (d.status || {}).updated;
      const status = has && statusKey
        ? lt(statusKey, "") + (time
            ? " · " + time : "")
        : lt(d.empty
            || "bridge.weather_preview_empty", "");
      let body = "";
      if (!has) {
        body = `<div>${esc(status)}</div>`;
      } else if (d.layout === "widgetMedium") {
        const place = [d.fields.includes("city")
            ? val.city : "",
          d.fields.includes("condition")
            ? val.condition : ""]
          .filter(Boolean).join(" ");
        const hl = d.fields.includes("high")
            && d.fields.includes("low")
            && val.high && val.low
          ? val.high + " " + val.low : "";
        const hourly = d.fields.includes("hourly")
            && Array.isArray(c.hourly)
          ? `<div class="mn-preview-hourly">`
            + c.hourly.slice(0, 5).map((h) =>
              `<div><div>${esc(String(h.hour)
                  .padStart(2, "0"))}:00</div>`
              + `<strong>${esc(h.temp)}°</strong>`
              + `</div>`).join("") + `</div>` : "";
        body = `<div class="mn-preview-head">`
          + `<span>${esc(place || lt(
              "bridge.widget_weather", "天气"))}`
          + `</span><span style="margin-left:auto">`
          + `${esc(time)}</span></div>`
          + `<div class="mn-preview-main">`
          + (d.fields.includes("temp")
            ? `<span class="mn-preview-temp">`
              + `${esc(val.temp)}</span>` : "")
          + `<div class="mn-preview-side">`
          + (hl ? `<div>${esc(hl)}</div>` : "")
          + `</div></div>` + hourly
          + `<div class="mn-preview-status">`
          + `${esc(status)}</div>`;
      } else {
        const sep = d.layout === "stacked"
          ? "<br>" : " ";
        body = d.fields.map((f) => val[f])
          .filter(Boolean).map(esc).join(sep)
          + `<div class="mn-preview-status">`
          + `${esc(status)}</div>`;
      }
      return `<div class="mn-preview-card" `
        + `data-preview-layout="${esc(d.layout)}" `
        + `data-preview-source="${esc(d.source)}">`
        + body + `</div>`;
    }
    function configFormHtml(m) {
      const C = global.MomentPluginConfig;
      const eff = effectiveManifest(m);
      if (!C) return "";
      const states = C.fieldStates(eff);
      // 配置骨架（configLayout v1）：解释器
      // 认 config.js layoutSections 单源，
      // 回 null（无 layout/版本或结构坏）回
      // 字段序现行渲染逐字不变。分组/
      // collapsed/pair 并排/segmented/action
      // 胶囊/note/divider/visibleWhen 全认
      // 声明，宿主无插件排版特判（天气定位
      // 钮只认 action 行）；标题/脚注/标签
      // 一律 esc 纯文本渲染防注入。
      const sections = C.layoutSections
        ? C.layoutSections(eff) : null;
      // 无配置字段件带 preview 声明只显预览
      // 卡（非天气源件同面），无声明回空。
      if (!states.length && !sections)
        return previewCardHtml(m);
      const hasSecret = states.some(
        (s) => s.type === "secret");
      const stateOf = new Map(
        states.map((s) => [s.key, s]));
      const values = {};
      for (const s of states)
        if (s.type !== "secret")
          values[s.key] = s.value;
      const fieldHtml = (s, controlKind) => {
        const req = s.required
          ? ` <span class="mn-dim">`
            + `${esc(t.configRequired)}</span>`
          : "";
        let control = "";
        const meta = ` data-config-required="${
            s.required ? "1" : "0"}"`
          + ` data-config-has-value="${
            s.hasValue ? "1" : "0"}"`
          + (s.min !== undefined
            ? ` data-config-min="${s.min}"` : "")
          + (s.max !== undefined
            ? ` data-config-max="${s.max}"` : "");
        if (s.type === "secret") {
          control = `<input type="password"
              data-config-key="${esc(s.key)}"
              data-config-type="secret"${meta}
              autocomplete="off"
              placeholder="${esc(s.hasValue
                ? t.configSet
                : s.placeholder || t.configUnset)}"
              class="mn-flex-input">`
            + (s.hasValue
              ? `<button data-config-clear="${esc(s.key)}">`
                + `${esc(t.configClear)}</button>`
              : "");
        } else if (s.type === "boolean") {
          control = `<input type="checkbox" class="mn-switch" role="switch"
            data-config-key="${esc(s.key)}"
            data-config-type="boolean"${meta}
            ${controlKind === "switch"
              ? `data-config-control="switch"`
              : ""}
            ${s.value === true ? "checked" : ""}>`;
        } else if (s.type === "select"
            && controlKind === "segmented") {
          // segmented（≤3 项，解释器已限）：
          // 隐藏输入持值认保存/条件收集单路，
          // 胶囊钮只改值不另设收集面。
          control = `<input type="hidden"
              data-config-key="${esc(s.key)}"
              data-config-type="select"${meta}
              value="${esc(s.value ?? "")}">`
            + `<div role="radiogroup"
              data-config-segmented="${esc(s.key)}"
              class="mn-seg">`
            + s.options.map((o) => {
              const on = o === s.value;
              return `<button type="button"
                role="radio" aria-checked="${on}"
                data-config-seg-key="${esc(s.key)}"
                data-config-seg-value="${esc(o)}"
                class="mn-seg-btn${on ? " on" : ""}"
                >${esc(configOptionLabel(s, o))}</button>`;
            }).join("") + `</div>`;
        } else if (s.type === "select") {
          control = `<select
              data-config-key="${esc(s.key)}"
              data-config-type="select"${meta}>`
            + s.options.map((o) =>
              `<option value="${esc(o)}"`
              + (o === s.value ? " selected" : "")
              + `>${esc(configOptionLabel(s, o))}</option>`).join("")
            + `</select>`;
        } else if (s.type === "text"
            && controlKind === "textarea") {
          control = `<textarea rows="3"
            data-config-key="${esc(s.key)}"
            data-config-type="text"${meta}
            ${s.placeholder
              ? `placeholder="${esc(s.placeholder)}"`
              : ""}
            class="mn-textarea">`
            + `${esc(s.value ?? "")}</textarea>`;
        } else if (s.type === "number"
            && controlKind === "slider"
            && s.min !== undefined
            && s.max !== undefined) {
          const cur = typeof s.value === "number"
            ? s.value : s.min;
          control = `<input type="range"
            data-config-key="${esc(s.key)}"
            data-config-type="number"${meta}
            data-config-control="slider"
            min="${s.min}" max="${s.max}"
            step="any" value="${cur}"
            class="mn-range">`
            + `<span data-config-range-out="`
            + `${esc(s.key)}" class="mn-range-out">`
            + `${esc(cur)}</span>`;
        } else {
          // number 与坐标 text 认 decimal 键盘；
          // 占位认 schema placeholder，lat/lon
          // 无声明时给示例坐标（只占位不预填）。
          const decimal = s.type === "number"
            || s.key === "lat" || s.key === "lon";
          const ph = s.placeholder
            || (s.key === "lat" ? "31.2304"
              : s.key === "lon" ? "121.4737" : "");
          control = `<input type="${s.type === "number"
              ? "number" : "text"}"
            data-config-key="${esc(s.key)}"
            data-config-type="${esc(s.type)}"${meta}
            ${decimal
              ? `inputmode="decimal"` : ""}
            ${s.type === "number"
              ? `step="any"` : ""}
            ${s.type === "number"
                && s.min !== undefined
              ? `min="${s.min}"` : ""}
            ${s.type === "number"
                && s.max !== undefined
              ? `max="${s.max}"` : ""}
            ${ph ? `placeholder="${esc(ph)}"` : ""}
            value="${esc(s.value ?? "")}"
            class="mn-flex-input">`;
          if (s.type === "number"
              && controlKind === "stepper")
            control += [-1, 1].map((d) =>
              `<button type="button"
                data-config-step-key="${esc(s.key)}"
                data-config-step="${d}"
                aria-label="${d < 0 ? "−" : "+"}"
                class="mn-stepper">${d < 0
                  ? "−" : "+"}</button>`).join("");
        }
        if (s.type === "boolean"
            || s.type === "select")
          return `<div class="mn-config-inline">`
            + `<div class="mn-config-label mn-grow">`
            + `${esc(configLabel(m.id, s))}${req}</div>`
            + control + `</div>`;
        return `<div class="mn-config-row">
          <div class="mn-config-label">`
          + `${esc(configLabel(m.id, s))}${req}</div>
          <div class="mn-config-control">`
          + control + `</div></div>`;
      };
      // 骨架行渲染：visibleWhen 初始态认现值
      // 判定，活态由接线段 input/change 重判
      // （条件只管显隐，保存收集不变）。
      const rowHtml = (r) => {
        let inner = "";
        if (r.row === "field") {
          const s = stateOf.get(r.field);
          if (!s) return "";
          inner = fieldHtml(s, r.control);
        } else if (r.row === "pair") {
          inner = `<div data-config-pair="1"
            class="mn-pair">`
            + r.fields.map((one) => {
              const s = stateOf.get(one.field);
              return s
                ? `<div class="mn-grow">`
                  + fieldHtml(s, one.control)
                  + `</div>` : "";
            }).join("") + `</div>`;
        } else if (r.row === "action") {
          // 动作白名单宿主执行：定位胶囊认
          // action 行出现，无声明不呈现。
          inner = `<div class="mn-action-row">`
            + `<button type="button"
                data-config-locate="${esc(m.id)}"
                data-config-action="${esc(r.action)}"`
            + (r.style === "plain"
              ? ` class="mn-plain-btn"` : "")
            + `>${esc(lt(
                "weather.use_current_location",
                "使用当前位置"))}</button>`
            + `<span data-role="config-locate-status"
                class="mn-note-sm">`
            + `</span></div>`;
        } else if (r.row === "note") {
          inner = note(C.layoutPick(
            r.textI18n, r.text, opts.lang));
        } else if (r.row === "divider") {
          inner = `<div class="mn-divider"></div>`;
        } else return "";
        if (!r.visibleWhen) return inner;
        const shown = C.evalVisibleWhen(
          r.visibleWhen, values);
        return `<div data-config-row="1"
          data-visible-when="${esc(JSON.stringify(
            r.visibleWhen))}"`
          + (shown ? "" : ` style="display:none"`)
          + `>${inner}</div>`;
      };
      const sectionHtml = (sec) => {
        const body = sec.rows.map(rowHtml)
          .join("");
        if (!body) return "";
        const title = C.layoutPick(
          sec.titleI18n, sec.title, opts.lang);
        if (sec.collapsed)
          return `<details class="mn-details">
            <summary class="mn-summary">${esc(title
                || t.config)}</summary>${body}
            </details>`;
        return (title
          ? `<div class="mn-config-title">${esc(title)}</div>`
          : "") + body;
      };
      const rows = sections
        ? sections.map(sectionHtml).join("")
        : states.map((s) => fieldHtml(s, null))
            .join("");
      const isWeather = m.id === WEATHER_PLUGIN_ID;
      return `<div data-role="plugin-config"
          data-plugin="${esc(m.id)}"
          data-safety="moment.safety.config"
          class="mn-details">
        <div class="mn-config-label">`
        + `${esc(isWeather
            ? lt("weather.home_title", "首页天气")
            : t.config)}</div>`
        + previewCardHtml(m) + rows
        + (isWeather && !sections
          ? note(lt("weather.config_note",
              "未配置时首页走内置来源；填了坐标、"
              + "单位与密钥后认插件配置。"))
          : "")
        + (hasSecret ? note(t.configSecretNote) : "")
        + `<div class="mn-save-wrap">
            <button data-config-save="${esc(m.id)}"
              class="mn-save-btn">`
        + `${esc(t.configSave)}</button></div></div>`;
    }
    // 骨架三期（2026-12-28，双端同键同序）：
    // 详情段声明表 detailSections
    // skeletonVersion=1，段键序 header/
    // permissions/enableConfig/advanced/
    // actionBar（运行/卸载同行页尾动作行随滚动，
    // 与 iOS 同键同序）；advanced 子段序
    // commands/ai/triggers/net，各
    // collapsible=true（details 原生）。
    // 头部键值行 version/author；模型增强
    // 参数行 capabilityRows 序 note/target/
    // modeSwitch（逐 mode 展开）/
    // dailyLimit/usage，行型 note/keyValue/
    // switch/stepper/statusRow。声明为 app
    // 内置表，渲染按表迭代拼段，段显隐判定
    // 仍宿主；未知键跳过并 console 留痕
    // src=skeleton。现行 HTML/文案/交互与
    // ai-grant 安全标记零变化。
    const DETAIL_SECTIONS = {
      skeletonVersion: 1,
      sections: [
        { key: "header", column: "left", rows: [
          { key: "version", row: "keyValue" },
          { key: "author", row: "keyValue" }] },
        { key: "permissions", column: "left" },
        { key: "enableConfig", column: "right" },
        { key: "advanced", column: "right", subsections: [
          { key: "commands", collapsible: true },
          { key: "ai", collapsible: true },
          { key: "triggers", collapsible: true },
          { key: "net", collapsible: true }] },
        { key: "actionBar", column: "right" },
      ],
    };
    const CAPABILITY_ROWS = [
      { key: "note", row: "note" },
      { key: "target", row: "keyValue" },
      { key: "modeSwitch", row: "switch" },
      { key: "dailyLimit", row: "stepper" },
      { key: "usage", row: "statusRow" },
    ];
    // 行徽章声明表 rowBadges（骨架尾项，
    // 与 iOS 同键同序）：条件宿主判定
    // （已装/可更新真值），声明只管键序/
    // 标签键/色调/行型，首命中即呈；商店
    // 未装=安装动作、已装可更新/详情胶囊，
    // 已安装可更新胶囊带版本号。
    const ROW_BADGES = [
      { key: "storeInstall", surface: "store",
        condition: "notInstalled",
        labelKey: "bridge.plugin_index_install",
        tone: "accent", kind: "action" },
      { key: "storeUpdatable", surface: "store",
        condition: "updatable",
        labelKey: "bridge.plugin_badge_updatable",
        tone: "accent", kind: "capsule" },
      { key: "storeDetail", surface: "store",
        condition: "installed",
        labelKey: "bridge.plugin_detail",
        tone: "success", kind: "capsule" },
      { key: "installedUpdatable",
        surface: "installed",
        condition: "updatable",
        labelKey:
          "bridge.plugin_index_update_available",
        tone: "accent", kind: "capsule" },
    ];
    const rowBadge = (surface, installed,
        updatable) => ROW_BADGES.find((b) =>
      b.surface === surface
      && ((b.condition === "notInstalled"
            && !installed)
        || (b.condition === "updatable"
            && installed && updatable)
        || (b.condition === "installed"
            && installed))) || null;
    const skeletonSkip = (kind, key) => {
      console.warn("skeleton unknown " + kind
        + " " + key + " skipped src=skeleton");
      return "";
    };
    // 按声明表迭代拼段：未知键跳过留痕，
    // 已知键认宿主 builder（显隐在 builder）。
    const skeletonJoin = (decls, builders, kind) =>
      decls.map((decl) => {
        const build = builders[decl.key];
        return build ? build(decl)
          : skeletonSkip(kind, decl.key);
      }).join("");
    // 卡片样式宿主注入段（cardLayout 二期，
    // 同 iOS）：仅已装且 manifest.cardLayout
    // 声明有效时呈现（商店未装不注入、不可
    // 选）。预览认本插件声明套真实样本；设
    // 为当前单选写选择键、恢复默认清键（键
    // 认 card-style.js 单源，不写笔记数据），
    // 停用不可选、已选停用回落默认并提示，
    // 重新启用自动恢复所选。
    // 对比容器内容宽（sheet 内容盒，同 CSS
    // @container 口径）：≥432 入主从对比，
    // 窄档预览恒本插件逐个详情。手机横屏形
    // 态细分（批三）与注入样式同谓词：横+
    // 高≤560+粗指针+窗宽<768 不入对比（667
    // 横预览仅 309 挤压），852 横照常对比。
    function cardStyleCompareWide() {
      const CS = global.MomentCardStyle;
      const sheet = root.querySelector(".mn-sheet");
      if (!CS || !sheet) return false;
      if (global.matchMedia
          && global.matchMedia(
            "(orientation:landscape)"
            + " and (max-height:560px)"
            + " and (pointer:coarse)"
            + " and (max-width:767px)").matches)
        return false;
      const cs = getComputedStyle(sheet);
      const w = sheet.clientWidth
        - parseFloat(cs.paddingLeft || 0)
        - parseFloat(cs.paddingRight || 0);
      return CS.compareListWidth(w) > 0;
    }
    function cardStyleDetailHtml(m, installedId) {
      const CS = global.MomentCardStyle;
      if (!CS || !installedId) return "";
      const ownerDecl = CS.parseDeclaration(
        m.cardLayout);
      if (!ownerDecl) return "";
      const options = CS.optionsFromInstalled(plugins);
      const selected = CS.loadSelected();
      const effId = CS.effectiveId(selected, options);
      // 预览目标：宽档认对比列表所选（主人
      // 不符回本插件），窄档恒本插件；点
      // 列表只换预览不写键。
      const wide = cardStyleCompareWide();
      const targetKey = wide
        && cardStylePreviewOwner === installedId
        ? cardStylePreviewKey : null;
      const isDefault = targetKey === "";
      const targetId = isDefault ? null
        : (targetKey || installedId);
      const target = options.find(
        (o) => o.id === targetId) || null;
      const decl = isDefault
        ? CS.parseDeclaration(
            { version: 1, variants: [{}] })
        : (target ? target.declaration : ownerDecl);
      const isCurrent = effId === targetId;
      const isSelected = !!targetId
        && selected === targetId;
      const enabled = isDefault
        || (target ? target.enabled : isDefault);
      const primaryDisabled = isDefault
        ? selected == null
        : (isCurrent || !enabled);
      const sectionTitle = !wide || targetKey == null
        ? lt("bridge.card_style_title", "卡片样式")
        : isDefault
          ? lt("bridge.card_style_default_skeleton",
              "默认骨架")
          : (target ? target.name
            : lt("bridge.card_style_title",
                "卡片样式"));
      const fallen = isSelected
        && CS.isFallenBack(selected, options);
      const status = isCurrent
        ? [lt("bridge.card_style_current", "当前生效"),
           "var(--color-success-fg)"]
        : enabled
          ? [lt("bridge.card_style_not_current",
                "未设为当前"),
             "var(--text-secondary)"]
          : [lt("bridge.card_style_disabled", "已停用"),
             "var(--color-warning-fg)"];
      const currentName = (options.find(
        (o) => o.id === effId) || {}).name
        || lt("bridge.card_style_default", "默认");
      // 预览样本认插件 preview 声明（无声明
      // 核心已回宿主默认样本）。
      const preview = decl.samples.map((s) =>
        CS.previewHtml(s, CS.resolveVariant(
          decl, s.cardType, s.host), esc)).join("");
      const warn = (text) =>
        `<div style="font-size:12px;margin-top:10px;
          color:var(--icon-warn)">
          ${esc(text)}</div>`;
      return card(
        `<div style="display:flex;align-items:center;
            gap:10px">
          <svg viewBox="0 0 24 24" width="22"
            height="22" fill="none"
            stroke="var(--icon-create)" stroke-width="2"
            stroke-linecap="round" aria-hidden="true">
            <circle cx="12" cy="12" r="9"/>
            <circle cx="7.5" cy="10.5" r="1"
              fill="var(--icon-create)"/>
            <circle cx="12" cy="7.5" r="1"
              fill="var(--icon-create)"/>
            <circle cx="16.5" cy="10.5" r="1"
              fill="var(--icon-create)"/></svg>
          <strong style="flex:1;font-size:16px">
            ${esc(sectionTitle)}</strong>
          <span style="font-size:12px;font-weight:700;
            color:${status[1]};
            background:color-mix(in srgb,
              ${status[1]} 14%,transparent);
            border-radius:999px;padding:2px 10px">
            ${esc(status[0])}</span></div>
        <!-- 内容特性双列（同 iOS）：样本独立
          卡预览，段内宽够 2×202+12 才并排
          （auto-fit minmax 202 与 iOS
          adaptive 同判）；页级双列右栏窄档
          样本单列不硬上，Web 宽档右栏入
          双列。选择区恒全宽在样本下。 -->
        <div style="display:grid;gap:12px;
          margin-top:12px;align-items:start;
          grid-template-columns:repeat(auto-fit,
            minmax(min(202px,100%),1fr))">
          ${preview}</div>`
        + (fallen
          ? warn(lt("bridge.card_style_fallback",
              "所选样式已停用或卸载，已回落默认"))
          : !enabled
            ? warn(lt(
                "bridge.card_style_enable_to_select",
                "已停用，启用后可设为当前样式"))
            : "")
        + (!isCurrent
          ? note(lt("bridge.card_style_current_is",
              "当前生效样式：{name}")
              .replace("{name}", currentName))
          : "")
        + `<div style="display:flex;gap:12px;
            margin-top:12px">
          <button type="button"
            data-card-style-set="${esc(targetId || "")}"
            ${primaryDisabled ? "disabled" : ""}
            aria-pressed="${isCurrent}"
            style="flex:1;padding:12px;
              background:${primaryDisabled
                ? "var(--fill-accent-18)"
                : "var(--color-switch-on)"};
              color:${primaryDisabled
                ? "var(--glass-label-accent)"
                : "var(--color-white)"};
              border:0;border-radius:999px;
              font-weight:700;opacity:1">
            ${isCurrent ? "✓ " : ""}${esc(lt(
              isDefault
                ? "bridge.card_style_restore_default"
                : "bridge.card_style_set_current",
              isDefault ? "恢复默认"
                : "设为当前样式"))}</button>`
        + (isSelected
          ? `<button type="button"
              data-card-style-restore="${esc(targetId)}"
              style="flex:1;padding:12px;
                background:var(--card-bg);
                color:inherit;
                border:1px solid var(--border-color);
                border-radius:999px;font-weight:700">
              ${esc(lt(
                "bridge.card_style_restore_default",
                "恢复默认"))}</button>`
          : "")
        + `</div>`,
        `data-role="card-style-detail"`,
        "padding:14px 16px");
    }
    // 主题令牌包详情段（themeLayout v1，同
    // iOS）：仅声明在位显，设为当前主题单选、
    // 当前生效状态词、恢复默认清键、停用不可
    // 选+回落提示；仅安装不生效。
    function themeDetailHtml(m, installedId) {
      const TH = global.MomentThemeLayout;
      if (!TH || !installedId) return "";
      const decl = TH.parseDeclaration(m.themeLayout);
      if (!decl) return "";
      const options = TH.optionsFromInstalled(plugins);
      const selected = TH.loadSelected();
      const effId = TH.effectiveId(selected, options);
      const isCurrent = effId === installedId;
      const isSelected = selected === installedId;
      const rec = plugins[installedId];
      const enabled = !rec || rec.enabled !== false;
      const fallen = isSelected
        && TH.isFallenBack(selected, options);
      const status = isCurrent
        ? [lt("bridge.theme_current", "当前生效"),
           "var(--color-success-fg)"]
        : enabled
          ? [lt("bridge.theme_not_current",
                "未设为当前"),
             "var(--text-secondary)"]
          : [lt("bridge.theme_disabled", "已停用"),
             "var(--color-warning-fg)"];
      const currentName = (options.find(
        (o) => o.id === effId) || {}).name
        || lt("bridge.theme_default", "默认");
      const warn = (text) =>
        `<div style="font-size:12px;margin-top:10px;
          color:var(--icon-warn)">
          ${esc(text)}</div>`;
      return card(
        `<div style="display:flex;align-items:center;
            gap:10px">
          <strong style="flex:1;font-size:16px">
            ${esc(lt("bridge.theme_title",
              "主题"))}</strong>
          <span style="font-size:12px;font-weight:700;
            color:${status[1]};
            background:color-mix(in srgb,
              ${status[1]} 14%,transparent);
            border-radius:999px;padding:2px 10px">
            ${esc(status[0])}</span></div>`
        + (fallen
          ? warn(lt("bridge.theme_fallback",
              "所选主题已停用或卸载，已回落默认"))
          : !enabled
            ? warn(lt("bridge.theme_enable_to_select",
                "已停用，启用后可设为当前主题"))
            : "")
        + (!isCurrent
          ? note(lt("bridge.theme_current_is",
              "当前生效主题：{name}")
              .replace("{name}", currentName))
          : "")
        + `<div style="display:flex;gap:12px;
            margin-top:12px">
          <button type="button"
            data-theme-set="${esc(installedId)}"
            ${isCurrent || !enabled ? "disabled" : ""}
            aria-pressed="${isCurrent}"
            style="flex:1;padding:12px;
              background:var(--color-switch-on);
              color:var(--color-white);border:0;
              border-radius:999px;font-weight:700;
              opacity:${isCurrent || !enabled
                ? ".45" : "1"}">
            ${isCurrent ? "✓ " : ""}${esc(lt(
              "bridge.theme_set_current",
              "设为当前主题"))}</button>`
        + (isSelected
          ? `<button type="button"
              data-theme-restore="${esc(installedId)}"
              style="flex:1;padding:12px;
                background:var(--card-bg);
                color:inherit;
                border:1px solid var(--border-color);
                border-radius:999px;font-weight:700">
              ${esc(lt("bridge.theme_restore_default",
                "恢复默认"))}</button>`
          : "")
        + `</div>`,
        `data-role="theme-detail"`,
        "padding:14px 16px");
    }
    // 小组件声明详情段（widget v1，同 iOS）：
    // 仅声明在位显，型清单（标题/源/版式）+
    // 设为当前单选、当前生效明示、恢复默认清
    // 键、停用不可选+回落提示；仅安装不生效，
    // 声明不新增权限，内容只读宿主快照。Web
    // 无系统小组件面，选择键与 iOS 同字面。
    function widgetDetailHtml(m, installedId) {
      const W = global.MomentWidget;
      if (!W || !installedId) return "";
      const decl = W.parseDeclaration(m.widget);
      if (!decl) return "";
      const options = W.optionsFromInstalled(plugins);
      const selected = W.loadSelected();
      const effId = W.effectiveId(selected, options);
      const isCurrent = effId === installedId;
      const isSelected = selected === installedId;
      const rec = plugins[installedId];
      const enabled = !rec || rec.enabled !== false;
      const fallen = isSelected
        && W.isFallenBack(selected, options);
      const status = isCurrent
        ? [lt("bridge.widget_current", "当前生效"),
           "var(--color-success-fg)"]
        : enabled
          ? [lt("bridge.widget_not_current",
                "未设为当前"),
             "var(--text-secondary)"]
          : [lt("bridge.widget_disabled", "已停用"),
             "var(--color-warning-fg)"];
      const currentName = (options.find(
        (o) => o.id === effId) || {}).name
        || lt("bridge.widget_default", "默认");
      const warn = (text) =>
        `<div style="font-size:12px;margin-top:10px;
          color:var(--icon-warn)">
          ${esc(text)}</div>`;
      const kinds = decl.kinds.map((k) =>
        `<div style="font-size:13px;margin-top:6px">
          <strong>${esc(k.title)}</strong>
          <span style="color:var(--text-secondary)">
          ${esc(k.source)} · ${esc(k.layout)}
          ${k.description
            ? " · " + esc(k.description) : ""}
          </span></div>`).join("");
      return card(
        `<div style="display:flex;align-items:center;
            gap:10px">
          <strong style="flex:1;font-size:16px">
            ${esc(lt("bridge.widget_title",
              "小组件"))}</strong>
          <span style="font-size:12px;font-weight:700;
            color:${status[1]};
            background:color-mix(in srgb,
              ${status[1]} 14%,transparent);
            border-radius:999px;padding:2px 10px">
            ${esc(status[0])}</span></div>`
        + kinds
        + (fallen
          ? warn(lt("bridge.widget_fallback",
              "所选小组件已停用或卸载，已回落默认"))
          : !enabled
            ? warn(lt("bridge.widget_enable_to_select",
                "已停用，启用后可设为当前小组件"))
            : "")
        + (!isCurrent
          ? note(lt("bridge.widget_current_is",
              "当前生效小组件：{name}")
              .replace("{name}", currentName))
          : "")
        + `<div style="display:flex;gap:12px;
            margin-top:12px">
          <button type="button"
            data-widget-set="${esc(installedId)}"
            ${isCurrent || !enabled ? "disabled" : ""}
            aria-pressed="${isCurrent}"
            style="flex:1;padding:12px;
              background:var(--color-switch-on);
              color:var(--color-white);border:0;
              border-radius:999px;font-weight:700;
              opacity:${isCurrent || !enabled
                ? ".45" : "1"}">
            ${isCurrent ? "✓ " : ""}${esc(lt(
              "bridge.widget_set_current",
              "设为当前小组件"))}</button>`
        + (isSelected
          ? `<button type="button"
              data-widget-restore="${esc(installedId)}"
              style="flex:1;padding:12px;
                background:var(--card-bg);
                color:inherit;
                border:1px solid var(--border-color);
                border-radius:999px;font-weight:700">
              ${esc(lt(
                "bridge.widget_restore_default",
                "恢复默认"))}</button>`
          : "")
        + `</div>`,
        `data-role="widget-detail"`,
        "padding:14px 16px");
    }
    // 横屏对比左列表（同 iOS）：已装样式
    // 插件+默认骨架末行，点行只换预览不
    // 写键；行图标裸图标语义配色、无正方
    // 形包裹。窄档 CSS 隐藏。
    // 导出主题宿主注入段（exportTheme v1，
    // 同 iOS）：仅已装且 manifest.exportTheme
    // 声明有效时呈现；预览认本插件声明，设为
    // 当前单选写选择键、恢复默认清键（键认
    // export-theme.js 单源），停用不可选、已选
    // 停用回落默认并提示，重新启用恢复所选。
    function exportThemeDetailHtml(m, installedId) {
      const ET = global.MomentExportTheme;
      if (!ET || !installedId) return "";
      const decl = ET.parseDeclaration(m.exportTheme);
      if (!decl) return "";
      const options = ET.optionsFromInstalled(plugins);
      const selected = ET.loadSelected();
      const effId = ET.effectiveId(selected, options);
      const owner = options.find(
        (o) => o.id === installedId);
      const enabled = owner ? owner.enabled : false;
      const isCurrent = effId === installedId;
      const isSelected = selected === installedId;
      const fallen = isSelected
        && ET.isFallenBack(selected, options);
      const status = isCurrent
        ? [lt("bridge.export_theme_current", "当前生效"),
           "is-current"]
        : enabled
          ? [lt("bridge.export_theme_not_current",
                "未设为当前"), "is-idle"]
          : [lt("bridge.export_theme_disabled", "已停用"),
             "is-off"];
      const currentName = (options.find(
        (o) => o.id === effId) || {}).name
        || lt("bridge.export_theme_default", "默认");
      const warn = (text) =>
        `<div class="mn-export-theme-warn">
          ${esc(text)}</div>`;
      return card(
        `<div class="mn-export-theme-head">
          <strong class="mn-export-theme-title">
            ${esc(lt("bridge.export_theme_title",
              "导出主题"))}</strong>
          <span class="mn-export-theme-status ${status[1]}">
            ${esc(status[0])}</span></div>
        <div class="mn-export-theme-preview">
          ${ET.previewHtml(decl, esc,
            (k) => lt(k, k))}</div>`
        + (fallen
          ? warn(lt("bridge.export_theme_fallback",
              "所选主题已停用或卸载，已回落默认"))
          : !enabled
            ? warn(lt(
                "bridge.export_theme_enable_to_select",
                "已停用，启用后可设为当前主题"))
            : "")
        + (!isCurrent
          ? note(lt("bridge.export_theme_current_is",
              "当前生效主题：{name}")
              .replace("{name}", currentName))
          : "")
        + `<div class="mn-export-theme-actions">
          <button type="button"
            data-export-theme-set="${esc(installedId)}"
            ${isCurrent || !enabled ? "disabled" : ""}
            aria-pressed="${isCurrent}"
            class="mn-export-theme-set">
            ${isCurrent ? "✓ " : ""}${esc(lt(
              "bridge.export_theme_set_current",
              "设为当前主题"))}</button>`
        + (isSelected
          ? `<button type="button"
              data-export-theme-restore="${esc(installedId)}"
              class="mn-export-theme-restore">
              ${esc(lt(
                "bridge.export_theme_restore_default",
                "恢复默认"))}</button>`
          : "")
        + `</div>`,
        `data-role="export-theme-detail"`,
        "padding:14px 16px");
    }
    // 横屏对比左列表（同 iOS）：已装样式
    // 插件+默认骨架末行，点行只换预览不
    // 写键；行图标裸图标语义配色、无正方
    // 形包裹。窄档 CSS 隐藏。
    // 块样式详情宿主注入段（blockLayout v1，
    // 同 iOS BlockStyleDetailSection）：仅已装
    // 且声明有效呈现，五型样本认本件令牌类
    // 预览；设为当前写独立选择键、恢复默认
    // 清键，停用不可选、已选停用回落提示。
    function blockStyleDetailHtml(m, installedId) {
      const BS = global.MomentBlockLayout;
      if (!BS || !installedId) return "";
      const decl = BS.parseDeclaration(
        m.blockLayout);
      if (!decl) return "";
      const options = BS.optionsFromInstalled(
        plugins);
      const selected = BS.loadSelected();
      const effId = BS.effectiveId(
        selected, options);
      const isCurrent = effId === installedId;
      const isSelected = selected === installedId;
      const self = options.find(
        (o) => o.id === installedId);
      const enabled = !!(self && self.enabled);
      const fallen = isSelected
        && BS.isFallenBack(selected, options);
      const status = isCurrent
        ? [lt("bridge.card_style_current", "当前生效"),
           "var(--color-success-fg)"]
        : enabled
          ? [lt("bridge.card_style_not_current",
                "未设为当前"),
             "var(--text-secondary)"]
          : [lt("bridge.card_style_disabled",
                "已停用"),
             "var(--color-warning-fg)"];
      const currentName = (options.find(
        (o) => o.id === effId) || {}).name
        || lt("bridge.card_style_default", "默认");
      const warn = (text) =>
        `<div class="bls-warn">${esc(text)}</div>`;
      const primaryDisabled = isCurrent || !enabled;
      return card(
        `<div class="bls-head">
          <strong class="bls-title">
            ${esc(lt("bridge.block_style_title",
              "块样式"))}</strong>
          <span class="bls-status"
            style="color:${status[1]};
            background:color-mix(in srgb,
              ${status[1]} 14%,transparent)">
            ${esc(status[0])}</span></div>
        <div class="bls-preview-wrap">
          ${BS.previewHtml(decl, esc)}</div>`
        + (fallen
          ? warn(lt("bridge.card_style_fallback",
              "所选样式已停用或卸载，已回落默认"))
          : !enabled
            ? warn(lt(
                "bridge.card_style_enable_to_select",
                "已停用，启用后可设为当前样式"))
            : "")
        + (!isCurrent
          ? note(lt("bridge.card_style_current_is",
              "当前生效样式：{name}")
              .replace("{name}", currentName))
          : "")
        + `<div class="bls-actions">
          <button type="button"
            data-block-style-set="${esc(installedId)}"
            ${primaryDisabled ? "disabled" : ""}
            aria-pressed="${isCurrent}"
            class="bls-set">
            ${isCurrent ? "✓ " : ""}${esc(lt(
              "bridge.card_style_set_current",
              "设为当前样式"))}</button>`
        + (isSelected
          ? `<button type="button"
              data-block-style-restore="${
                esc(installedId)}"
              class="bls-restore">
              ${esc(lt(
                "bridge.card_style_restore_default",
                "恢复默认"))}</button>`
          : "")
        + `</div>`,
        `data-role="block-style-detail"`,
        "padding:14px 16px");
    }
    // 横屏对比左列表（同 iOS）：已装样式
    // 插件+默认骨架末行，点行只换预览不
    // 写键；行图标裸图标语义配色、无正方
    // 形包裹。窄档 CSS 隐藏。
    function cardStyleListHtml(m, installedId) {
      const CS = global.MomentCardStyle;
      if (!CS || !installedId
          || !CS.parseDeclaration(m.cardLayout))
        return "";
      const options = CS.optionsFromInstalled(plugins);
      const effId = CS.effectiveId(
        CS.loadSelected(), options);
      const previewKey =
        cardStylePreviewOwner === installedId
          ? cardStylePreviewKey : null;
      const previewId = previewKey === ""
        ? null : (previewKey || installedId);
      const glyph = (tint, isDefault) =>
        `<svg viewBox="0 0 24 24" width="22"
          height="22" fill="none"
          style="color:${catDot(tint)}"
          stroke="${catDot(tint)}" stroke-width="2"
          stroke-linecap="round"
          stroke-linejoin="round" aria-hidden="true">`
        + (isDefault
          ? `<rect x="3" y="5" width="18" height="6"
              rx="2"/><rect x="3" y="13" width="18"
              height="6" rx="2"/>`
          : `<circle cx="12" cy="12" r="9"/><circle cx="8" cy="10" r="1.3" fill="currentColor"/><circle cx="12" cy="7.5" r="1.3" fill="currentColor"/><circle cx="16" cy="10" r="1.3" fill="currentColor"/>`)
        + `</svg>`;
      const row = (key, title, tint, isDefault,
          status, color, previewing) =>
        `<button type="button"
          data-card-style-preview="${esc(key)}"
          aria-pressed="${previewing}"
          style="display:flex;gap:10px;width:100%;
            align-items:center;text-align:left;
            padding:8px 10px;border-radius:14px;
            border:1.5px solid ${previewing
              ? "var(--color-switch-on)"
              : "transparent"};
            background:${previewing
              ? "color-mix(in srgb,"
                + "var(--color-switch-on) 12%,"
                + "transparent)"
              : "transparent"};
            color:inherit;font:inherit;cursor:pointer">
          ${glyph(tint, isDefault)}
          <span style="min-width:0">
            <span style="display:block;
              font-weight:700;font-size:14px">
              ${esc(title)}</span>
            <span style="display:block;
              font-size:12px;color:${color}">
              ${esc(status)}</span></span></button>`;
      const rows = options.map((o) => row(
        o.id, o.name, o.iconTint, false,
        effId === o.id
          ? lt("bridge.card_style_current",
              "当前生效")
          : o.enabled
            ? lt("bridge.card_style_not_current",
                "未设为当前")
            : lt("bridge.card_style_disabled",
                "已停用"),
        effId === o.id
          ? "var(--color-success-fg)"
          : o.enabled
            ? "var(--text-secondary)"
            : "var(--color-warning-fg)",
        previewKey !== "" && previewId === o.id)
      ).join("")
        + row("", lt(
            "bridge.card_style_default_skeleton",
            "默认骨架"), "", true,
          effId == null
            ? lt("bridge.card_style_current",
                "当前生效")
            : lt("bridge.card_style_not_current",
                "未设为当前"),
          effId == null
            ? "var(--color-success-fg)"
            : "var(--text-secondary)",
          previewKey === "");
      return `<div class="mn-card-style-list">`
        + card(`<div style="display:flex;
            flex-direction:column;gap:4px">
            ${rows}</div>`,
          `data-role="card-style-list"`,
          "padding:8px")
        + `</div>`;
    }
    // 首页笔记卡样式宿主注入段
    // （noteCardLayout，同 iOS）：仅已装
    // 且 manifest.noteCardLayout 声明有效
    // 时呈现；预览认本插件声明套文本/图
    // 文两样本，设为当前单选写选择键、
    // 恢复默认清键（键认 note-card-style.js
    // 单源，不写笔记数据），停用不可选、
    // 已选停用回落默认并提示，重新启用
    // 自动恢复所选。仅安装不生效。
    function noteCardStyleDetailHtml(m, installedId) {
      const NS = global.MomentNoteCardStyle;
      if (!NS || !installedId) return "";
      const decl = NS.parseDeclaration(
        m.noteCardLayout);
      if (!decl) return "";
      const options = NS.optionsFromInstalled(plugins);
      const selected = NS.loadSelected();
      const effId = NS.effectiveId(selected, options);
      const isCurrent = effId === installedId;
      const isSelected = selected === installedId;
      const self = options.find(
        (o) => o.id === installedId);
      const enabled = !!(self && self.enabled);
      const fallen = isSelected
        && NS.isFallenBack(selected, options);
      const status = isCurrent
        ? [lt("bridge.card_style_current", "当前生效"),
           "var(--color-success-fg)"]
        : enabled
          ? [lt("bridge.card_style_not_current",
                "未设为当前"),
             "var(--text-secondary)"]
          : [lt("bridge.card_style_disabled", "已停用"),
             "var(--color-warning-fg)"];
      const currentName = (options.find(
        (o) => o.id === effId) || {}).name
        || lt("bridge.card_style_default", "默认");
      const warn = (text) =>
        `<div style="font-size:12px;margin-top:10px;
          color:var(--icon-warn)">
          ${esc(text)}</div>`;
      return card(
        `<div style="display:flex;align-items:center;
            gap:10px">
          <strong style="flex:1;font-size:16px">
            ${esc(lt(
              "bridge.note_card_style_title",
              "首页卡片样式"))}</strong>
          <span style="font-size:12px;font-weight:700;
            color:${status[1]};
            background:color-mix(in srgb,
              ${status[1]} 14%,transparent);
            border-radius:999px;padding:2px 10px">
            ${esc(status[0])}</span></div>
        <div style="display:grid;gap:12px;
          margin-top:12px;align-items:start;
          grid-template-columns:repeat(auto-fit,
            minmax(min(202px,100%),1fr))">
          ${NS.previewHtml(decl, esc, {
            title: lt("bridge.note_card_preview_title",
              "首页笔记卡标题预览"),
            coverTitle: lt(
              "bridge.note_card_preview_cover_title",
              "带封面的笔记标题预览"),
            meta: lt("bridge.note_card_preview_meta",
              "刚刚  摘要预览文字"),
          })}</div>`
        + (fallen
          ? warn(lt("bridge.card_style_fallback",
              "所选样式已停用或卸载，已回落默认"))
          : !enabled
            ? warn(lt(
                "bridge.card_style_enable_to_select",
                "已停用，启用后可设为当前样式"))
            : "")
        + (!isCurrent
          ? note(lt("bridge.card_style_current_is",
              "当前生效样式：{name}")
              .replace("{name}", currentName))
          : "")
        + `<div style="display:flex;gap:12px;
            margin-top:12px">
          <button type="button"
            data-note-card-style-set="${esc(installedId)}"
            ${isCurrent || !enabled ? "disabled" : ""}
            aria-pressed="${isCurrent}"
            style="flex:1;padding:12px;
              background:var(--color-switch-on);
              color:var(--color-white);border:0;
              border-radius:999px;font-weight:700;
              opacity:${isCurrent || !enabled
                ? ".45" : "1"}">
            ${isCurrent ? "✓ " : ""}${esc(lt(
              "bridge.card_style_set_current",
              "设为当前样式"))}</button>`
        + (isSelected
          ? `<button type="button"
              data-note-card-style-restore="${esc(installedId)}"
              style="flex:1;padding:12px;
                background:var(--card-bg);
                color:inherit;
                border:1px solid var(--border-color);
                border-radius:999px;font-weight:700">
              ${esc(lt(
                "bridge.card_style_restore_default",
                "恢复默认"))}</button>`
          : "")
        + `</div>`,
        `data-role="note-card-style-detail"`,
        "padding:14px 16px");
    }
    // 图标包宿主注入段（iconPack v1，同 iOS）：
    // 仅已装且 manifest.iconPack 声明有效时
    // 呈现（商店未装不注入、不可选）。预览
    // 30 槽认本插件声明（未声明槽默认字形、
    // tint 档宿主渲染）；设为当前单选写选择
    // 键、恢复默认清键（键认 icon-pack.js
    // 单源，不写笔记数据），停用不可选、已选
    // 停用回落默认并提示，重新启用恢复所选。
    function iconPackDetailHtml(m, installedId) {
      const IP = global.MomentIconPack;
      if (!IP || !installedId) return "";
      const decl = IP.parseDeclaration(m.iconPack);
      if (!decl) return "";
      const options = IP.optionsFromInstalled(plugins);
      const selected = IP.loadSelected();
      const effId = IP.effectiveId(selected, options);
      const isCurrent = effId === installedId;
      const isSelected = selected === installedId;
      const rec = plugins[installedId];
      const enabled = !!rec && rec.enabled !== false;
      const fallen = isSelected
        && IP.isFallenBack(selected, options);
      const status = isCurrent
        ? [lt("bridge.icon_pack_current", "当前生效"),
           "var(--color-success-fg)"]
        : enabled
          ? [lt("bridge.icon_pack_not_current",
                "未设为当前"),
             "var(--text-secondary)"]
          : [lt("bridge.icon_pack_disabled", "已停用"),
             "var(--color-warning-fg)"];
      const currentName = (options.find(
        (o) => o.id === effId) || {}).name
        || lt("bridge.icon_pack_default", "默认");
      const warn = (text) =>
        `<div class="mn-iconpack-warn">
          ${esc(text)}</div>`;
      return card(
        `<div class="mn-iconpack-head">
          ${IP.glyphSvg("palette", "create", 22)}
          <strong class="mn-iconpack-title">
            ${esc(lt("bridge.icon_pack_title",
              "图标包"))}</strong>
          <span class="mn-iconpack-chip"
            style="color:${status[1]};
            background:color-mix(in srgb,
              ${status[1]} 14%,transparent)">
            ${esc(status[0])}</span></div>
        <div class="mn-iconpack-preview">
          ${IP.previewHtml(decl, esc)}</div>`
        + (fallen
          ? warn(lt("bridge.icon_pack_fallback",
              "所选图标包已停用或卸载，已回落默认"))
          : !enabled
            ? warn(lt(
                "bridge.icon_pack_enable_to_select",
                "已停用，启用后可设为当前图标包"))
            : "")
        + (!isCurrent
          ? note(lt("bridge.icon_pack_current_is",
              "当前生效图标包：{name}")
              .replace("{name}", currentName))
          : "")
        + `<div class="mn-iconpack-actions">
          <button type="button"
            data-icon-pack-set="${esc(installedId)}"
            ${isCurrent || !enabled ? "disabled" : ""}
            aria-pressed="${isCurrent}"
            class="mn-iconpack-primary">
            ${isCurrent ? "✓ " : ""}${esc(lt(
              "bridge.icon_pack_set_current",
              "设为当前图标包"))}</button>`
        + (isSelected
          ? `<button type="button"
              data-icon-pack-restore="${esc(installedId)}"
              class="mn-iconpack-restore">
              ${esc(lt(
                "bridge.icon_pack_restore_default",
                "恢复默认"))}</button>`
          : "")
        + `</div>`,
        `data-role="icon-pack-detail"`,
        "padding:14px 16px");
    }
    function detailHtml(m, desc, installedId) {
      // 详情 UX 定版（2026-12-28，与 iOS
      // 同构）：头部整合卡（状态胶囊+详细
      // 行式键值+描述脚注，借 Loon 不照搬
      // 等宽/长 URL/分组标签）、权限行式
      // （层名左授予右、工具一行合并）、
      // 启用配置合并卡、主钮浅蓝、高级收
      // 一卡行式入口点开展开。
      const manual = installedId
        && plugins[installedId]
        && needsManualRun(
          plugins[installedId].manifest,
          plugins[installedId].source);
      const chip = (text, color) =>
        `<span class="mn-chip" style="color:${color};`
        + `background:color-mix(in srgb,${color} `
        + `14%,transparent)">${esc(text)}</span>`;
      const modeChip = installedId
        ? chip(lt(manual
            ? "bridge.plugin_manual_run"
            : "bridge.plugin_auto_chip",
            manual ? "需手动运行" : "安装即生效"),
            manual ? "var(--color-warning-fg)"
              : "var(--color-success-fg)")
        : chip(lt("bridge.plugin_not_installed",
            "未安装"), "var(--text-secondary)");
      const kv = (label, value) =>
        `<div class="mn-kv-row">`
        + `<span class="mn-kv-k">${esc(label)}</span>`
        + `<span class="mn-kv-val">`
        + `${esc(value)}</span></div>`;
      const headerCardHtml = (decl) => card(
        `<div class="mn-chip-row">`
        + chip(m.signature ? t.signed : t.unsigned,
            m.signature ? "var(--color-success-fg)"
              : "var(--color-warning-fg)")
        + modeChip + `</div>`
        + `<div style="margin-top:6px">`
        + skeletonJoin(decl.rows || [], {
            version: () => kv(
              lt("bridge.plugin_version", "版本"),
              m.version || ""),
            author: () => kv(
              lt("bridge.plugin_author", "作者"),
              m.author || ""),
          }, "header-row") + `</div>`
        + (desc ? `<div style="font-size:12px;`
            + `opacity:.65;margin-top:6px">`
            + `${esc(desc)}</div>` : ""));
      const parts = permParts(m, !!installedId);
      const layerName = (layer) =>
        layer === "ui" ? t.ui : t[layer];
      const permCard = card(
        `<div style="font-weight:700;font-size:15px">`
        + `${esc(t.declaredPerms)}</div>`
        + `<div data-role="granted-ceiling-note" `
        + `class="mn-ceiling">`
        + `${esc(t.grantedCeilingNote)}</div>`
        + parts.groups.map((g, i) =>
          `<div style="padding:8px 0;`
          + (i ? `border-top:.5px solid `
              + `var(--border-color);` : ``)
          + `"><div style="display:flex;gap:12px;`
          + `align-items:center">`
          + `<span style="position:relative;flex:none;`
          + `width:38px;height:38px;display:flex;`
          + `align-items:center;justify-content:center">`
          + capSvg(g.layer, g.granted)
          + capExclusion(g.layer, g.granted)
          + `</span>`
          + `<strong>${esc(layerName(g.layer))}</strong>`
          + `<span style="flex:1;text-align:right;`
          + `color:${g.granted
              ? "var(--color-success-fg)"
              : "var(--color-warning-fg)"}">`
          + `${esc(g.granted ? t.granted
              : t.notGranted)}</span></div>`
          + `<div style="opacity:.75;margin-top:4px;`
          + `padding-left:50px">`
          + `${esc(g.tools.join(" · "))}</div></div>`
        ).join("")
        + parts.decl.map((line) =>
          `<div data-decl-warn="${line.warn ? 1 : 0}" `
          + `class="mn-decl-line${line.warn
              ? " warn" : ""}">`
          + `${esc(line.text)}</div>`).join(""));
      // 启用+配置合并卡：只读件卡内绿字
      // 生效状态；配置表单内嵌同卡。
      const configHtml = installedId
        ? configFormHtml(m) : "";
      const enableCard = installedId
        && configHtml ? card(configHtml) : "";
      // 页尾动作行随页面滚动不悬浮（右栏
      // 流内、无 sticky/fixed，2026-12-31
      // 用户裁定同 iOS）：运行 flex 7、卸载
      // 描边胶囊 flex 3 同行间距 16；安装即
      // 生效无运行钮时不留多余文本，卸载同
      // 宽居中。卸载认既有 data-remove 接线
      // +确认面。
      const actionBar = installedId
        ? `<div style="display:flex;gap:16px;`
          + `align-items:center`
          + (manual ? `` : `;justify-content:center`)
          + `">`
          + (manual
            ? `<button data-run="${esc(installedId)}" `
              + (plugins[installedId]
                  && plugins[installedId].enabled !== false
                  ? "" : "disabled ")
              + `style="flex:7;padding:13px;`
              + `background:var(--color-switch-on);`
              + `color:var(--color-white);border:0;border-radius:999px;`
              + `font-weight:700">${esc(t.run)}</button>`
            : ``)
          + `<button data-remove="${esc(installedId)}" `
          + `data-safety="moment.safety.install" `
          + `style="flex:${manual
              ? "3" : "0 0 calc((100% - 16px) * 0.3)"};padding:12px;`
          + `background:var(--card-bg);`
          + `color:var(--color-danger-fg);`
          + `border:1px solid var(--color-danger-fg);`
          + `border-radius:999px;font-weight:700">`
          + `${esc(t.remove)}</button></div>` : "";
      // 高级收一卡：子段序认声明表
      // commands/ai/triggers/net，行式入口
      // 点开展开（collapsible 认 details
      // 原生）；空段宿主判定不呈现。
      const advBuilders = {
        commands: () => [
          lt("bridge.plugin_commands", "命令位"),
          commandHtml(m)],
        ai: () => [
          lt("bridge.plugin_ai_title", "AI 生成"),
          aiGrantHtml(m)],
        triggers: () => [
          lt("bridge.plugin_trigger_title",
            "自动触发"),
          triggerHtml(m)],
        net: () => [
          lt("bridge.plugin_net_title", "联网请求"),
          netHtml(m)],
      };
      const advCardHtml = (decl) => {
        if (!installedId) return "";
        const pairs = [];
        for (const sub of decl.subsections || []) {
          const build = advBuilders[sub.key];
          if (!build) {
            skeletonSkip("advanced-subsection",
              sub.key);
            continue;
          }
          const pair = build();
          if (pair[1]) pairs.push([...pair, sub]);
        }
        if (!pairs.length) return "";
        return card(
          `<div style="font-weight:700;font-size:15px">`
          + `${esc(lt("bridge.plugin_advanced",
              "高级"))}</div>`
          + pairs.map((pair, i) => {
            const style = `padding:10px 0;`
              + (i ? `border-top:.5px solid `
                  + `var(--border-color)` : ``);
            return pair[2].collapsible
              ? `<details style="${style}">`
                + `<summary style="cursor:pointer">`
                + `${esc(pair[0])}</summary>${pair[1]}`
                + `</details>`
              : `<div style="${style}">`
                + `<div>${esc(pair[0])}</div>`
                + `${pair[1]}</div>`;
          }).join(""));
      };
      const builders = {
        header: headerCardHtml,
        permissions: () => permCard,
        enableConfig: () => enableCard,
        actionBar: () => actionBar,
        advanced: advCardHtml,
      };
      const colHtml = (col) => skeletonJoin(
        DETAIL_SECTIONS.sections.filter(
          (d) => (d.column || "left") === col),
        builders, "detail-section");
      const compareList = cardStyleListHtml(
        m, installedId);
      return `<div data-role="detail" `
        + `style="margin-top:10px;font-size:13px">`
        + `<div class="mn-detail-cols${
            compareList ? " mn-compare" : ""}">`
        + `<div data-detail-col="left">`
        // 横屏主从：左栏样式列表在头部·权限
        // 前（窄档 CSS 隐藏、单列序不变）。
        + compareList
        + colHtml("left") + `</div>`
        + `<div data-detail-col="right">`
        // 卡片样式宿主注入段居右栏首（同 iOS
        // 详情右栏序；无声明回空不占位）。
        + cardStyleDetailHtml(m, installedId)
        + themeDetailHtml(m, installedId)
        + noteCardStyleDetailHtml(m, installedId)
        + exportThemeDetailHtml(m, installedId)
        + iconPackDetailHtml(m, installedId)
        + blockStyleDetailHtml(m, installedId)
        + widgetDetailHtml(m, installedId)
        + colHtml("right") + `</div></div></div>`;
    }
    // AI 详情段：独立授权逐 mode 勾选（默
    // 认关）+ 去向/模型/密钥槽明示 + 日上
    // 限与今日用量。安全面标记
    // moment.safety.ai-grant，界面操控不可
    // 代勾；ai.js 缺席不呈现。
    function aiGrantHtml(m) {
      const A = global.MomentPluginAI;
      const decl = A ? A.declarationOf(m) : null;
      if (!decl) return "";
      const at = AI_STR[opts.lang]
        || AI_STR["zh-CN"];
      const grant = A.loadGrant(m.id);
      const effective = A.effectiveModes(m, grant);
      const usage = A.loadUsage(m.id);
      const modeLabel = (mode) =>
        mode === "on-device" ? at.onDevice
          : mode === "byok" ? at.byok : at.mcp;
      const rows = decl.modes.map((mode) =>
        `<label style="display:flex;gap:8px;
          align-items:center;margin-top:6px">
          <input type="checkbox" class="mn-switch" role="switch"
            data-ai-mode="${esc(m.id)}:${esc(mode)}"
            data-safety="moment.safety.ai-grant"
            ${effective.includes(mode)
              ? "checked" : ""}>
          <span>${esc(modeLabel(mode))}</span>
        </label>`).join("");
      const target = [
        decl.host
          ? at.target + " " + decl.host : "",
        decl.model
          ? at.model + " " + decl.model : "",
        decl.credentialSlot
          ? at.slot + " " + decl.credentialSlot
          : ""].filter(Boolean).join(" · ");
      // 参数行序认 CAPABILITY_ROWS 声明表
      // （note/target/modeSwitch 逐 mode
      // 展开/dailyLimit/usage），行显隐与
      // 安全标记仍宿主；行间空白认现行字节。
      const capabilityBuilders = {
        note: () => `\n        <div class="mn-dim70">`
          + `${esc(at.note)}</div>`,
        target: () => `\n        `
          + (target ? `<div class="mn-dim70">`
              + `${esc(target)}</div>` : ""),
        modeSwitch: () => `\n        ` + rows,
        dailyLimit: () => `\n        <label `
          + `style="display:flex;gap:8px;\n`
          + `          align-items:center;`
          + `margin-top:6px">\n`
          + `          <span>${esc(at.dailyLimit)}`
          + `</span>\n`
          + `          <input type="number" `
          + `min="1" max="10000"\n`
          + `            data-ai-limit="${esc(m.id)}"\n`
          + `            data-safety="moment.safety.ai-grant"\n`
          + `            value="${grant.dailyLimit}"\n`
          + `            style="width:90px"></label>`,
        usage: () => `\n        <div `
          + `style="opacity:.7;margin-top:6px">`
          + `${esc(at.usage)} ${usage.calls} / `
          + `${grant.dailyLimit} · in `
          + `${usage.inputTokens} · out `
          + `${usage.outputTokens}</div>`,
      };
      return `<div data-role="plugin-ai"
        data-safety="moment.safety.ai-grant"
        style="margin-top:10px">
        <div class="mn-strong600">${esc(
          at.title)}</div>`
        + skeletonJoin(CAPABILITY_ROWS,
            capabilityBuilders, "capability-row")
        + `</div>`;
    }
    // 命令位详情段：逐插件授权勾选（默认
    // 关）+ 声明命令清单（标题/位）。安全面
    // 标记 moment.safety.commands，界面操控
    // 不可代勾。commands.js 缺席不呈现。
    function commandHtml(m) {
      const C = global.MomentPluginCommands;
      if (!C) return "";
      const declared = C.declaredCommands(m);
      if (!declared.length) return "";
      const ct = CMD_STR[opts.lang]
        || CMD_STR["zh-CN"];
      const grant = C.loadGrant(m.id);
      const rows = declared.map((c) =>
        `<div style="opacity:.8">${esc(c.title)}`
        + `（${esc(c.placements.map((pl) =>
            (ct.places && ct.places[pl]) || pl)
            .join("/"))}）</div>`)
        .join("");
      return `<div data-role="plugin-commands"
          data-plugin="${esc(m.id)}"
          data-safety="moment.safety.commands"
          style="margin-top:12px">
        <div class="mn-strong600">`
        + `${esc(lt("bridge.plugin_commands",
            ct.title))}</div>` + rows
        + `<label style="display:flex;gap:8px;
            align-items:center;margin-top:8px">
            <input type="checkbox" class="mn-switch" role="switch"
              data-command-grant="${esc(m.id)}"
              ${grant.commands ? "checked" : ""}>
            <span>${esc(ct.grant)}</span></label>`
        + note(ct.note) + `</div>`;
    }
    // 触发详情段：授权勾选（默认关）+ 逐触发
    // 确认策略 + defer 待跑点按 + 运行账最近
    // 5 条。安全面标记 config 同级，界面操控
    // 不可代勾/代点。
    function triggerHtml(m) {
      const sched = ensureTriggers();
      if (!sched || !(m.triggers || []).length)
        return "";
      const tt = TRG_STR[opts.lang]
        || TRG_STR["zh-CN"];
      const grant = triggerStore.grantOf(m.id);
      const pending = sched.pending(m.id);
      const ledger = sched.ledger(m.id).slice(-5)
        .reverse();
      const rows = m.triggers.map((trg) => {
        const policy = triggerStore.policyOf(
          m.id, trg);
        const optsHtml = ["skip", "defer",
          "preauthorized"].map((pol) =>
          `<option value="${pol}"${pol === policy
            ? " selected" : ""}>${esc(tt[pol])}</option>`)
          .join("");
        return `<div style="display:flex;gap:8px;
          align-items:center;margin-top:6px">
          <span class="mn-grow">${esc(trg.id)}（${esc(
            tt[trg.kind] || trg.kind)}${trg.dailyAt
            ? " " + esc(trg.dailyAt) : ""}${trg
            .everyMinutes ? " " + trg.everyMinutes
            + "min" : ""}）</span>
          ${trg.kind === "shortcut" ? ""
            : `<select data-trigger-policy="${esc(m.id)}:${esc(trg.id)}"
              data-safety="moment.safety.config"
              aria-label="${esc(trg.id)}">${optsHtml}</select>`}
          </div>`;
      }).join("");
      const pendHtml = pending.map((pd) =>
        `<div style="display:flex;gap:8px;
          align-items:center;margin-top:6px">
          <span class="mn-grow">${esc(tt.pending)}：${esc(
            pd.triggerId)}</span>
          <button data-trigger-run="${esc(pd.runId)}"
            data-safety="moment.safety.config">${esc(
            tt.runNow)}</button>
          <button data-trigger-dismiss="${esc(pd.runId)}"
            data-safety="moment.safety.config">${esc(
            tt.dismiss)}</button></div>`).join("");
      const ledHtml = ledger.map((e) =>
        `<div class="mn-dim70">${esc(e.triggerId)}
          · ${esc(e.status)}${e.reason
          ? " · " + esc(e.reason) : ""}${e.catchUp
          ? " · catch-up" : ""}</div>`).join("");
      return `<div data-role="plugin-triggers"
        style="margin-top:10px">
        <div class="mn-strong600">${esc(tt.title)}</div>
        <div class="mn-dim70">${esc(tt.note)}</div>
        <label style="display:flex;gap:8px;
          align-items:center;margin-top:6px">
          <input type="checkbox" class="mn-switch" role="switch"
            data-trigger-grant="${esc(m.id)}"
            data-safety="moment.safety.config"
            ${grant.granted ? "checked" : ""}>
          <span>${esc(tt.grant)}</span></label>
        ${rows}${pendHtml}
        ${ledger.length ? `<div style="font-weight:600;
          margin-top:8px">${esc(tt.ledger)}</div>
          ${ledHtml}` : ""}</div>`;
    }
    // net 详情段：第五维授权总开关+逐条目
    // 勾选（默认关），条目认 validateDeclaration
    // 规范化真值；无声明/模块缺席不呈现。安
    // 全面标记 moment.safety.net-grant，界面
    // 操控不可代勾；总开关关时条目禁用。
    function netHtml(m) {
      const N = global.MomentPluginNet;
      if (!N) return "";
      const decl = N.validateDeclaration(m);
      if (!decl.ok || !decl.entries.length)
        return "";
      const nt = NET_STR[opts.lang]
        || NET_STR["zh-CN"];
      const grant = N.loadGrants(m.id);
      const rows = decl.entries.map((e) => {
        const key = N.entryKey(e);
        return `<label style="display:flex;gap:8px;
            align-items:flex-start;margin-top:6px;
            ${grant.net ? "" : "opacity:.55"}">
          <input type="checkbox" class="mn-switch" role="switch"
            data-net-entry-plugin="${esc(m.id)}"
            data-net-entry-key="${esc(key)}"
            data-safety="moment.safety.net-grant"
            ${grant.netEntries.includes(key)
              ? "checked" : ""}
            ${grant.net ? "" : "disabled"}>
          <span><b>${esc(e.host)}</b>
            ${esc(e.methods.join("/"))}
            ${esc(e.paths.join(" "))}<br>
            <span class="mn-dim70">${esc(
              nt.purpose + e.purpose)}${e.credentialSlot
              ? "<br>" + esc(nt.slot
                + e.credentialSlot) : ""}</span>
          </span></label>`;
      }).join("");
      return `<div data-role="plugin-net"
          data-plugin="${esc(m.id)}"
          data-safety="moment.safety.net-grant"
          style="margin-top:12px">
        <div class="mn-strong600">${esc(
          nt.title)}</div>
        <div class="mn-dim70">${esc(nt.note)}</div>
        <label style="display:flex;gap:8px;
            align-items:center;margin-top:6px">
          <input type="checkbox" class="mn-switch" role="switch"
            data-net-grant="${esc(m.id)}"
            data-safety="moment.safety.net-grant"
            ${grant.net ? "checked" : ""}>
          <span>${esc(nt.grant)}</span></label>
        ${rows}</div>`;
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
        tool: c.tool, ok: !!c.ok,
        code: c.code || (c.ok ? "ok" : "failed"),
        ms: typeof c.ms === "number" ? c.ms : null }));
      const st = relayState();
      const remote = ((st && st.recentCalls) || [])
        .map((c) => ({ ts: c.atMs || 0,
          source: "AI", tool: c.tool,
          ok: c.code === "ok", code: c.code,
          ms: typeof c.ms === "number" ? c.ms : null }));
      return [...local, ...remote]
        .sort((a, b) => b.ts - a.ts).slice(0, 50);
    }
    // note_locked 是保护生效已拦截，不计失败
    // （同 iOS BridgeCallLabel）。
    function callResultLabel(c) {
      if (c.code === "note_locked")
        return t.callBlocked;
      return c.ok ? t.callOk : t.callFailed;
    }
    // 失败筛选认 iOS isFailure：note_locked
    // 已拦截不计失败。
    const callIsFailure = (c) =>
      c.code !== "ok" && c.code !== "note_locked";
    const callSourceLabel = (c) => c.source === "AI"
      ? lt("bridge.call_source_ai", "AI")
      : tf(lt("bridge.call_source_plugin",
          "{name}"), { name: c.source || "" });
    const callTime = (ts) => ts
      ? new Date(ts).toLocaleTimeString([], {
          hour: "2-digit", minute: "2-digit",
          hour12: false }) : "";
    function queueCounts() {
      const local = load(LS_QUEUE, []);
      const counts = { pending: 0, done: 0,
        failed: 0, expired: 0, dead: 0 };
      // 队列活动最新时刻：本地条目认
      // enqueuedAt/executedAt/startedAt 最大值，
      // 中继计数认 queue_status 到达 atMs；
      // 缺时间戳记 0 降级最旧，不压真实最新。
      let queueTs = 0;
      for (const e of Array.isArray(local) ? local : []) {
        if (e && counts[e.status] !== undefined)
          counts[e.status]++;
        if (e)
          queueTs = Math.max(queueTs,
            e.enqueuedAt || 0, e.executedAt || 0,
            e.startedAt || 0);
      }
      const st = relayState();
      const remote = st && st.queueStatus;
      if (remote) {
        for (const k of Object.keys(counts))
          counts[k] += remote[k] | 0;
        queueTs = Math.max(queueTs,
          remote.atMs || 0);
      }
      return { counts, queueTs,
        local: Array.isArray(local) ? local : [] };
    }
    // 队列摘要单源（2026-12-31 精简，同
    // iOS BridgeQueueSummary）：只显非零
    // 待办态按状态序拼段，零值不占行、已
    // 完成历史数不进摘要；无待办有历史显
    // 空闲，全零显为空。五状态全账在明细。
    function queueSummaryText(counts) {
      const parts = [
        [lt("bridge.queue_part_pending",
            t.queuePartPending), counts.pending],
        [lt("bridge.queue_part_failed",
            t.queuePartFailed), counts.failed],
        [lt("bridge.queue_part_expired",
            t.queuePartExpired), counts.expired],
        [lt("bridge.queue_part_dead",
            t.queuePartDead), counts.dead],
      ].filter((p) => p[1] > 0)
        .map((p) => tf(p[0], { n: p[1] }));
      if (parts.length)
        return tf(lt("bridge.queue_summary",
          t.queueSummary),
          { parts: parts.join(" · ") });
      return counts.done > 0
        ? lt("bridge.queue_idle", t.queueIdle)
        : lt("bridge.queue_empty", t.queueEmpty);
    }
    // 后台任务行状态动态单选（2026-12-31
    // 根治恒显队列，同 iOS）：有待执行显
    // 队列摘要，无待执行显最近调用，无调用
    // 回队列摘要，两路皆无回空串整段隐藏。
    // 旧时序竞时认 queue_status 帧到达时刻，
    // 每次重连刷新恒压过调用时刻致失效。
    function backgroundStatus() {
      const { counts } = queueCounts();
      const total = counts.pending + counts.done
        + counts.failed + counts.expired
        + counts.dead;
      const queue = total > 0
        ? queueSummaryText(counts) : null;
      if (counts.pending > 0) return queue;
      const first = mergedCalls()[0];
      if (first)
        return tf(t.firstCall, {
          source: first.source,
          tool: toolLabel(first.tool),
          result: callResultLabel(first) });
      return queue || "";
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
      // 离开插件页断商店哨兵 observer（商店页
      // 内重渲染由 renderStore 先断旧再挂新）。
      if (view !== "plugins"
          || pluginPage !== "store")
        disconnectStoreObserver();
      // 切视图前摘下连接面节点保活（innerHTML
      // 整替会销毁子节点，搬移回主页再挂回）。
      if (connectionEl && connectionEl.parentNode)
        connectionEl.remove();
      titleEl.textContent = view === "plugins"
        ? t.plugins : view === "advanced"
          ? t.runStatus : view === "detail"
            ? t.detail : t.title;
      pageMenuBtn.style.display =
        view === "plugins" ? "" : "none";
      const spacer = root.querySelector(
        "[data-role=chrome-spacer]");
      if (spacer) spacer.style.display =
        view === "plugins" ? "none" : "";
      if (view === "plugins") {
        applyHammerWeight();
        syncPageMenuBtn();
      }
      if (view !== "plugins") closePageMenu();
      if (view === "plugins") renderPlugins();
      else if (view === "advanced") renderAdvanced();
      else if (view === "detail") renderDetail();
      else renderHome();
    }
    function backBtn() {
      // 返回认页眉圆钮单点，页内不再复述。
      return "";
    }
    function wireNav(scope) {
      scope.querySelectorAll("[data-nav]").forEach((el) =>
        el.onclick = () => {
          // 记录与诊断直达宿主 DiagView（同 iOS
          // 扩展主页 .diag，与应用权限跨链同式：
          // 关面板派 moment-open-diag，main.rs
          // 监听单点 nav.go("diag")）；后台任务
          // 行保留运行状态面（advanced）。
          if (el.dataset.nav === "diag") {
            log("plugin diag crosslink src=plugin-panel");
            root.querySelector("[data-act=close]")
              ?.click();
            global.dispatchEvent(new CustomEvent(
              "moment-open-diag"));
            return;
          }
          view = el.dataset.nav; render();
        });
    }
    // 主页行：标题+状态文本+箭头，插件/后台任务/
    // 记录与诊断行共用，data-home-row 供断言。
    // badge 为可更新红胶囊（2026-12-28）：空值
    // 整胶囊不渲染不占位，meta 空不留空注行。
    const HOME_ICONS = {
      plugins: ["var(--icon-plugin)",
        "M14 7V4a2 2 0 0 0-4 0v3H7a2 2 0 0 0-2 2v3H2a2 2 0 0 0 0 4h3v3a2 2 0 0 0 2 2h3v-3a2 2 0 0 0 4 0v3h3a2 2 0 0 0 2-2v-3h3a2 2 0 0 0 0-4h-3V9a2 2 0 0 0-2-2z"],
      background: ["var(--icon-data)",
        "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18Z|M12 7v5l3 2"],
      records: ["var(--icon-diag)",
        "M5 3v6a5 5 0 0 0 10 0V3|M5 3H3m2 0h2m8 0h2m-2 0h-2|M10 14v3a5 5 0 0 0 10 0v-1|M20 13a2 2 0 1 0 0 4 2 2 0 0 0 0-4z"],
    };
    function homeRow(nav, title, meta, badge, icon, divided) {
      const ic = HOME_ICONS[icon];
      const iconHtml = ic
        ? `<span class="mn-home-icon" aria-hidden="true">
            <svg viewBox="0 0 24 24" width="17" height="17"
            fill="none" stroke="${ic[0]}" stroke-width="1.8"
            stroke-linecap="round" stroke-linejoin="round">`
          + ic[1].split("|").map((d) =>
            `<path d="${d}"/>`).join("") + `</svg></span>`
        : "";
      return `<button data-nav="${nav}"`
        + ` data-home-row="${title}"
            class="mn-home-row${divided
              ? " divided" : ""}">
            ${iconHtml}
            <span class="mn-grow">
            <strong class="mn-home-title">${esc(title)}</strong>
            ${meta ? note(meta) : ""}</span>`
        + (badge
          ? `<span data-update-badge
              class="mn-update-badge">${esc(badge)}</span>`
          : "")
        + `<span class="row-chevron" aria-hidden="true">
            <span class="row-chevron-circle"><svg viewBox="0 0 24 24"
            fill="none" stroke="currentColor" stroke-width="2.4"
            stroke-linecap="round" stroke-linejoin="round">
            <path d="M9 5l7 7-7 7"/></svg></span></span>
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
      if (!paired) { capAdjusting = false; capShown = false; }
      const capEnter = paired && !capShown;
      if (paired) capShown = true;
      const canAdjust = paired
        && global.MomentRelayClient
        && global.MomentRelayClient.updateScopes;
      bodyEl.innerHTML =
        // 无页副标题、无卡片分组标签（条8）：连接
        // 面在位认 hero 唯一入口（connection 单点
        // 呈现状态/配对/安全卡，权限只认下方 2×2，
        // 连接槽不复述摘要行）；未注入连接文案时
        // 回落状态摘要卡（配对/吊销安全面标记在
        // 位、动作认 opts.relay），只留状态文本。
        `<div class="mn-cols" data-role="home-cols">`
        + `<div data-home-col="left">`
        + (connEl ? `<div data-role="connection-slot"></div>`
        : card(`<div style="display:flex;align-items:center;
            gap:10px">
            <span style="width:10px;height:10px;border-radius:50%;
              background:${connected ? "var(--icon-safe)"
                : paired ? "var(--icon-warn)" : "var(--text-secondary)"}">
            </span>
            <strong data-role="status">${esc(status)}</strong>
            <span class="mn-grow"></span>
            ${st ? `<button data-act="relay-toggle"
              data-safety="${paired
                ? "moment.safety.revoke"
                : "moment.safety.pairing"}">
              ${esc(paired ? t.unpair : t.pair)}</button>` : ""}
          </div>
          ${st && st.fingerprint
            ? note(t.fingerprint + " · " + st.fingerprint)
            : ""}
          `))
        // AI 权限卡片分组（与 iOS 同值）：仅配对
        // 后出现、未配对整卡隐藏，首次出现认
        // mnCapIn 淡入上移（reduced-motion 纯淡）。
        // 调整入口在卡内网格上方：非调整态格只呈
        // 授予状态不可点，点调整进调整态后格可
        // 点切换期望（updateScopes 单写者、有效
        // 集=期望∩上限），按钮文案变收起；文案认
        // lang bridge.permission_adjust/
        // calls_show_less，STR adjust/collapse 回落；
        // 格去描述文字认除外小标+圆勾（2026-12-28
        // 效果图），详细说明只在调整面保留。
        // 查看层恒锁。
        + (paired ? card(
            `<div style="display:flex;align-items:center;
                margin-bottom:12px">
              <span class="mn-grow"></span>
              <button type="button" data-act="cap-adjust"
                ${canAdjust ? "" : "disabled"}
                aria-pressed="${capAdjusting}">
                ${esc(capAdjusting
                  ? lt("bridge.calls_show_less", t.collapse)
                  : lt("bridge.permission_adjust",
                      t.adjust))}</button></div>`
            + `<div data-role="cap-grid"
                data-safety="moment.safety.config"
                data-adjusting="${capAdjusting}"
                style="display:grid;
                grid-template-columns:1fr 1fr;gap:10px">`
            + ["read", "write", "ops", "ui"].map((layer) => {
              const adjustable = capAdjusting && canAdjust
                && layer !== "read";
              const granted = !!grants[layer];
              return `<button type="button" data-cap="${layer}"
                ${adjustable ? "" : "disabled"}
                aria-pressed="${granted}"
                aria-label="${esc(t[layer])}，${esc(granted
                  ? t.granted : t.notGranted)}"
                style="display:flex;align-items:center;gap:10px;
                min-height:48px;box-sizing:border-box;
                padding:15px 12px;
                text-align:left;
                border-radius:var(--radius-28,28px);border:0;
                font:inherit;
                color:${granted
                  ? "inherit" : "var(--text-secondary)"};
                background:${granted
                  ? "var(--glass-content-bg)"
                  : "var(--fill-hover)"};
                cursor:${adjustable ? "pointer" : "default"};
                opacity:1">
                <span style="position:relative;flex:none;
                  width:18px;height:18px;display:flex;
                  align-items:center;justify-content:center">
                  ${capSvg(layer, granted, 18)}
                  ${capExclusion(layer, granted, 18)}
                </span>
                <strong style="flex:1;font-size:16px;
                  line-height:18px;
                  font-weight:700;white-space:nowrap">
                  ${esc(t[layer])}</strong>
                ${capCheck(granted)}
              </button>`; }).join("")
            + `</div>` + appPermLink(),
            capEnter ? `class="mn-cap-in"` : "",
            "padding:14px 16px") : "")
        // 语义双栏（宽档）：左连接+权限、右
        // 插件卡（插件单入口；天气只在插件详情
        // 配置，无静态假行/独立天气页，无商店/
        // 已安装分入口）与后台任务卡（后台任务
        // 入运行状态面、记录与诊断直达 DiagView，
        // 同 iOS；无自动化入口）。窄档左后右
        // DOM 序同旧单列序。
        + `</div><div data-home-col="right">`
        + card(
          // 插件行只留可更新胶囊（2026-12-28）：
          // updates 认 refreshUpdates 真源（已装
          // 版本 vs 商店索引），>0 才显、=0 隐藏。
          // 卡片样式选择归样式插件详情注入段，
          // 主页不设独立行（同 iOS）。
          homeRow("plugins", t.plugins, "",
              Object.keys(updates).length > 0
                ? tf(t.pluginsUpdateBadge, {
                    updates:
                      Object.keys(updates).length })
                : "", "plugins"))
        // 后台任务行只显时序最新一条、0 调用
        // 隐藏（backgroundStatus 单点）；记录
        // 与诊断行无状态文本，同 iOS。
        + card(homeRow("advanced", t.backgroundTask,
              backgroundStatus(), "", "background")
          + homeRow("diag", t.recordsDiag, "",
              "", "records", true))
        + `</div></div>`;
      wireNav(bodyEl);
      if (connEl) {
        const slot = bodyEl.querySelector(
          "[data-role=connection-slot]");
        if (slot) slot.appendChild(connEl);
      }
      const appPermBtn = bodyEl.querySelector(
        "[data-act=app-perm]");
      if (appPermBtn) appPermBtn.onclick = () => {
        log("plugin app-perm crosslink src=plugin-panel");
        root.querySelector("[data-act=close]")
          ?.click();
        global.dispatchEvent(new CustomEvent(
          "moment-open-permissions"));
      };
      const capBtn = bodyEl.querySelector(
        "[data-act=cap-adjust]");
      if (capBtn) capBtn.onclick = () => {
        capAdjusting = !capAdjusting;
        log("plugin scope adjust mode "
          + (capAdjusting ? "on" : "off")
          + " src=plugin-panel");
        renderHome();
      };
      bodyEl.querySelectorAll("[data-cap]")
        .forEach((el) => el.onclick = () => {
          if (!capAdjusting) return;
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
          showResult(paired
            ? t.relayUnpaired : t.relayPaired);
        } catch (ex) {
          log("plugin relay toggle failed "
            + (ex.code || ex.message || ex)
            + " src=plugin-panel");
          showResult(errText(ex));
        }
        render();
      };
    }
    // 插件页（2026-12-28）：锤子菜单三专属页
    // 单呈，开发模式归开发者页。
    function renderPlugins() {
      if (pluginPage !== "store")
        disconnectStoreObserver();
      // 专属页单呈（2026-12-28）：当前页
      // 只挂对应列，宽屏列内卡组双列由
      // mn-cols 承接不挤；切页淡入轻移。
      const col = pluginPage === "store"
        ? "store-col" : pluginPage === "installed"
          ? "installed-col" : "developer-col";
      bodyEl.innerHTML = backBtn()
        + `<div class="mn-cap-in"
            data-plugin-page-view="${pluginPage}">
            <div data-role="${col}"></div>
          </div>`;
      wireNav(bodyEl);
      if (pluginPage === "store") renderStore();
      else if (pluginPage === "installed")
        renderInstalled();
      else renderDeveloper();
    }
    function wireUpdateButtons(scope) {
      scope.querySelectorAll("[data-update]")
        .forEach((el) => el.onclick = () =>
          guarded("update", async () => {
            const entry = updates[el.dataset.update];
            if (!entry) return;
            const m = await updateFromEntry(entry);
            if (m) {
              if (view === "detail") renderDetail();
              else renderPlugins();
              showResult(t.updatedOk + " " + m.name
                + " " + m.version);
            }
          }));
    }
    // 开发者专属页（2026-12-28）：开发模式
    // 开关与系统分享同卡，开关与商店页
    // 其他安装卡显隐同源即时联动。
    function renderDeveloper() {
      const colEl = bodyEl.querySelector(
        "[data-role=developer-col]");
      if (!colEl) return;
      const unsignedN = Object.keys(plugins)
        .filter((id) =>
          !plugins[id].manifest.signature).length;
      colEl.innerHTML = card(`<div data-role="dev-mode"
            style="display:flex;align-items:center;gap:10px;
            padding-bottom:14px">
            <span class="mn-grow"><strong>${esc(t.devMode)}</strong>
            ${note((devMode ? t.enabled : t.disabled)
              + (unsignedN
                ? " · " + esc(lt(
                    "bridge.adv_unsigned_count",
                    t.unsigned + " {count}").replace(
                      "{count}", unsignedN))
                : ""))}</span>
            <input type="checkbox" class="mn-switch" role="switch" data-act="dev-mode"
              data-safety="moment.safety.config"
              aria-label="${esc(t.devMode)}"
              ${devMode ? "checked" : ""}>
          </div>
          <div data-role="share-mode"
            style="display:flex;align-items:center;gap:10px;
            padding-top:14px;border-top:.5px solid
            var(--border-color)">
            <span class="mn-grow"><strong>${esc(lt(
              "bridge.plugin_share", t.shareMode))}</strong>
            ${note(shareOn() ? t.enabled : t.disabled)}</span>
            <input type="checkbox" class="mn-switch" role="switch" data-act="share-mode"
              data-safety="moment.safety.config"
              aria-label="${esc(t.shareMode)}"
              ${shareOn() ? "checked" : ""}>
          </div>`);
      colEl.querySelector("[data-act=dev-mode]")
        .onchange = async (el) => {
          const on = el.target.checked;
          el.target.disabled = true;
          if (on && !await confirmDialog({
              title: lt("bridge.adv_dev_confirm_title",
                t.devConfirmTitle),
              body: lt("bridge.adv_dev_confirm_note",
                t.devConfirmNote),
              confirmLabel: t.confirmAction,
              tone: "danger-outline",
            })) {
            el.target.checked = false;
            el.target.disabled = false;
            return;
          }
          devMode = on;
          save(LS_DEV, devMode);
          log("plugin dev mode " + (on ? "on" : "off")
            + " src=plugin-panel");
          renderDeveloper();
        };
            colEl.querySelector("[data-act=share-mode]")
        .onchange = (el) => {
          save(LS_SHARE, el.target.checked);
          log("plugin share "
            + (el.target.checked ? "on" : "off")
            + " src=plugin-panel");
          renderDeveloper();
        };
    }
    function renderInstalled() {
      const colEl = bodyEl.querySelector(
        "[data-role=installed-col]");
      if (!colEl) return;
      const ids = Object.keys(plugins);
      const headHtml = `<div style="display:flex;
        justify-content:flex-end;align-items:center">
        <button data-act="check-updates">
          ${esc(t.checkUpdates)}</button></div>`;
      // 已安装专属页条目卡双列网格（空态卡
      // 常驻）；开发模式归开发者页。详情整页
      // 化（view=detail），行内不再展开。
      colEl.innerHTML = headHtml + (ids.length
        ? `<div class="mn-entry-grid" data-role="installed-grid">`
          + ids.map((id, idx) => {
          const rec = plugins[id];
          const m = rec.manifest;
          const up = updates[id];
          const enabled = rec.enabled !== false;
          const decl = rowBadge("installed",
            true, !!up);
          const badge = decl
            ? `<span data-role="update-badge"
                data-badge-key="${esc(decl.key)}"
                style="font-size:12px;align-self:center">
                ${esc(lt(decl.labelKey,
                  t.updateAvailable + " {version}")
                  .replace("{version}",
                    up.version))}</span>`
            : "";
          const disp = rec.display;
          return card(row(disp ? locName(disp) : m.name,
            disp ? locDesc(disp) : "",
            `${m.version} · ${m.author} · `
              + (enabled ? t.enabled : t.disabled)
              + (m.signature ? "" : " · " + t.unsigned),
            `<label class="mn-enable">
               <input type="checkbox" class="mn-switch" role="switch" data-enable="${esc(id)}"
                 ${enabled ? "checked" : ""}>
               ${esc(enabled ? t.enabled : t.disabled)}</label>
             ${up ? `<button data-update="${esc(id)}"
               data-safety="moment.safety.install">
               ${esc(t.update)}</button>` : ""}${badge}
             <button data-detail="${esc(id)}">
               ${esc(t.detail)}</button>
             <button data-remove="${esc(id)}"
               data-safety="moment.safety.install"
               style="color:var(--color-danger-fg);
               border:1px solid var(--color-danger-fg)">
               ${esc(t.remove)}</button>`,
            needsManualRun(m, rec.source)
              ? `<div class="mn-manual-note">`
                + esc(lt("bridge.plugin_manual_run",
                    "需手动运行"))
                + ` · ${esc(t.detail)}</div>` : "",
            { last: true, iconHtml: pluginIconHtml(
                (disp && disp.icon) || m.icon) }));
        }).join("") + `</div>`
        : card(`<div data-role="installed-empty"
            class="mn-empty-card">
            ${esc(t.installedEmpty)}</div>`
            + `<button data-act="go-store">`
            + `${esc(t.goStore)}</button>`));
      const goStoreBtn = colEl.querySelector(
        "[data-act=go-store]");
      if (goStoreBtn) goStoreBtn.onclick = () => {
        pluginPage = "store";
        renderPlugins();
      };
      wireInstalledControls(colEl, renderInstalled);
    }
    // 已安装控件接线单点：列表页与详情整页
    // 共用（启停/更新/运行/卸载/授权/配置），
    // 重渲染认调用方 rerender，不分叉两套。
    function wireInstalledControls(scope, rerender) {
      const colEl = scope;
      const checkBtn = colEl.querySelector(
        "[data-act=check-updates]");
      if (checkBtn) checkBtn.onclick = () => guarded("check-updates", async () => {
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
      wireUpdateButtons(colEl);
      colEl.querySelectorAll("[data-enable]")
        .forEach((el) => el.onchange = () => {
          const id = el.dataset.enable;
          plugins[id].enabled = el.checked;
          save(LS_PLUGINS, plugins);
          // 停用即清触发授权与待跑（PHASE3 §4）。
          if (!el.checked && ensureTriggers())
            triggerStore.clearPlugin(id);
          log("plugin " + (el.checked ? "enable" : "disable")
            + " id=" + id + " src=plugin-panel");
          if (id === WEATHER_PLUGIN_ID)
            notifyWeatherConfigChanged();
          refreshTheme();
          if (el.checked) maybeAutoRun(id);
          rerender();
        });
      // 卡片样式详情段接线：写前复验声明与
      // 启用态（不信 DOM），恢复默认只清所
      // 选键；键认 card-style.js 单源。对比
      // 列表点行只换预览目标、不写键。
      colEl.querySelectorAll(
        "[data-card-style-preview]")
        .forEach((el) => el.onclick = () => {
          cardStylePreviewOwner = detailId;
          cardStylePreviewKey =
            el.dataset.cardStylePreview;
          rerender();
        });
      colEl.querySelectorAll("[data-card-style-set]")
        .forEach((el) => el.onclick = () => {
          const id = el.dataset.cardStyleSet;
          const CS = global.MomentCardStyle;
          if (!CS) return;
          if (!id) {
            // 默认骨架目标主钮=恢复默认清键。
            if (CS.loadSelected() == null) return;
            CS.saveSelected(null);
            log("plugin card-style select=default"
              + " src=plugin-panel");
            rerender();
            return;
          }
          const rec = plugins[id];
          if (!rec || rec.enabled === false
              || !CS.parseDeclaration(
                rec.manifest.cardLayout)) return;
          CS.saveSelected(id);
          log("plugin card-style select=" + id
            + " src=plugin-panel");
          rerender();
        });
      colEl.querySelectorAll(
        "[data-card-style-restore]")
        .forEach((el) => el.onclick = () => {
          const id = el.dataset.cardStyleRestore;
          const CS = global.MomentCardStyle;
          if (!CS || CS.loadSelected() !== id) return;
          CS.saveSelected(null);
          log("plugin card-style select=default"
            + " src=plugin-panel");
          rerender();
        });
      // 主题详情段接线：写前复验声明与启用态
      // （不信 DOM），恢复默认只清所选键；
      // 写后 refreshTheme 即时生效/回落。
      colEl.querySelectorAll("[data-theme-set]")
        .forEach((el) => el.onclick = () => {
          const id = el.dataset.themeSet;
          const TH = global.MomentThemeLayout;
          if (!TH) return;
          const rec = plugins[id];
          if (!rec || rec.enabled === false
              || !TH.parseDeclaration(
                rec.manifest.themeLayout)) return;
          TH.saveSelected(id);
          refreshTheme();
          log("plugin theme select=" + id
            + " src=plugin-panel");
          rerender();
        });
      colEl.querySelectorAll("[data-theme-restore]")
        .forEach((el) => el.onclick = () => {
          const id = el.dataset.themeRestore;
          const TH = global.MomentThemeLayout;
          if (!TH || TH.loadSelected() !== id) return;
          TH.saveSelected(null);
          refreshTheme();
          log("plugin theme select=default"
            + " src=plugin-panel");
          rerender();
        });
      // 首页笔记卡样式详情段接线：写前复验
      // 声明与启用态（不信 DOM），恢复默认
      // 只清所选键；键认 note-card-style.js
      // 单源。
      colEl.querySelectorAll(
        "[data-note-card-style-set]")
        .forEach((el) => el.onclick = () => {
          const id = el.dataset.noteCardStyleSet;
          const NS = global.MomentNoteCardStyle;
          if (!NS) return;
          const rec = plugins[id];
          if (!rec || rec.enabled === false
              || !NS.parseDeclaration(
                rec.manifest.noteCardLayout)) return;
          NS.saveSelected(id);
          log("plugin note-card-style select=" + id
            + " src=plugin-panel");
          rerender();
        });
      colEl.querySelectorAll(
        "[data-note-card-style-restore]")
        .forEach((el) => el.onclick = () => {
          const id =
            el.dataset.noteCardStyleRestore;
          const NS = global.MomentNoteCardStyle;
          if (!NS || NS.loadSelected() !== id)
            return;
          NS.saveSelected(null);
          log("plugin note-card-style select=default"
            + " src=plugin-panel");
          rerender();
        });
      // 导出主题详情段接线：写前复验声明与
      // 启用态（不信 DOM），恢复默认只清所
      // 选键；键认 export-theme.js 单源。
      colEl.querySelectorAll("[data-export-theme-set]")
        .forEach((el) => el.onclick = () => {
          const id = el.dataset.exportThemeSet;
          const ET = global.MomentExportTheme;
          if (!ET) return;
          const rec = plugins[id];
          if (!rec || rec.enabled === false
              || !ET.parseDeclaration(
                rec.manifest.exportTheme)) return;
          ET.saveSelected(id);
          log("plugin export-theme select=" + id
            + " src=plugin-panel");
          rerender();
        });
      colEl.querySelectorAll(
        "[data-export-theme-restore]")
        .forEach((el) => el.onclick = () => {
          const id = el.dataset.exportThemeRestore;
          const ET = global.MomentExportTheme;
          if (!ET || ET.loadSelected() !== id) return;
          ET.saveSelected(null);
          log("plugin export-theme select=default"
            + " src=plugin-panel");
          rerender();
        });
      // 图标包详情段接线：写前复验声明与
      // 启用态（不信 DOM），恢复默认只清所
      // 选键；键认 icon-pack.js 单源。选择
      // 变更后主面图标认 Rust 生效派生重渲染
      // （面板关闭回主面即认新账）。
      colEl.querySelectorAll("[data-icon-pack-set]")
        .forEach((el) => el.onclick = () => {
          const id = el.dataset.iconPackSet;
          const IP = global.MomentIconPack;
          if (!IP) return;
          const rec = plugins[id];
          if (!rec || rec.enabled === false
              || !IP.parseDeclaration(
                rec.manifest.iconPack)) return;
          IP.saveSelected(id);
          log("plugin icon-pack select=" + id
            + " src=plugin-panel");
          rerender();
        });
      colEl.querySelectorAll(
        "[data-icon-pack-restore]")
        .forEach((el) => el.onclick = () => {
          const id = el.dataset.iconPackRestore;
          const IP = global.MomentIconPack;
          if (!IP || IP.loadSelected() !== id) return;
          IP.saveSelected(null);
          log("plugin icon-pack select=default"
            + " src=plugin-panel");
          rerender();
        });
      // 块样式详情段接线：写前复验声明与
      // 启用态（不信 DOM），恢复默认只清所
      // 选键；键认 block-layout.js 单源。
      colEl.querySelectorAll(
        "[data-block-style-set]")
        .forEach((el) => el.onclick = () => {
          const id = el.dataset.blockStyleSet;
          const BS = global.MomentBlockLayout;
          if (!BS || !id) return;
          const rec = plugins[id];
          if (!rec || rec.enabled === false
              || !BS.parseDeclaration(
                rec.manifest.blockLayout)) return;
          BS.saveSelected(id);
          log("plugin block-style select=" + id
            + " src=plugin-panel");
          rerender();
        });
      colEl.querySelectorAll(
        "[data-block-style-restore]")
        .forEach((el) => el.onclick = () => {
          const id = el.dataset.blockStyleRestore;
          const BS = global.MomentBlockLayout;
          if (!BS || BS.loadSelected() !== id)
            return;
          BS.saveSelected(null);
          log("plugin block-style select=default"
            + " src=plugin-panel");
          rerender();
        });
      // 小组件详情段接线：写前复验声明与启用
      // 态（不信 DOM），恢复默认只清所选键；
      // 键认 widget.js 单源。
      colEl.querySelectorAll("[data-widget-set]")
        .forEach((el) => el.onclick = () => {
          const id = el.dataset.widgetSet;
          const W = global.MomentWidget;
          if (!W) return;
          const rec = plugins[id];
          if (!rec || rec.enabled === false
              || !W.parseDeclaration(
                rec.manifest.widget)) return;
          W.saveSelected(id);
          log("plugin widget select=" + id
            + " src=plugin-panel");
          rerender();
        });
      colEl.querySelectorAll("[data-widget-restore]")
        .forEach((el) => el.onclick = () => {
          const id = el.dataset.widgetRestore;
          const W = global.MomentWidget;
          if (!W || W.loadSelected() !== id) return;
          W.saveSelected(null);
          log("plugin widget select=default"
            + " src=plugin-panel");
          rerender();
        });
      colEl.querySelectorAll("[data-detail]")
        .forEach((el) => el.onclick = () => {
          resetCardStylePreview();
          detailId = el.dataset.detail;
          autoLocatedFor = null;
          view = "detail"; render();
        });
      colEl.querySelectorAll("[data-remove]")
        .forEach((el) => el.onclick = async () => {
          const id = el.dataset.remove;
          const name = plugins[id]
            ? plugins[id].manifest.name : id;
          el.disabled = true;
          // 卸载确认列清除范围（与 clearPluginData
          // +授权/触发清除实账同口径），主钮实红。
          const okRemove = await confirmDialog({
            title: t.confirmRemove,
            body: [name, t.removeScope],
            confirmLabel: t.remove,
            tone: "danger",
          });
          if (!okRemove) {
            el.disabled = false;
            return;
          }
          const cleared = clearPluginData(id);
          if (global.MomentPluginCommands)
            global.MomentPluginCommands
              .clearGrant(id);
          if (ensureTriggers())
            triggerStore.clearPlugin(id,
              { ledger: true });
          delete plugins[id];
          delete updates[id];
          save(LS_PLUGINS, plugins);
          log("plugin remove id=" + id
            + " cleared=" + cleared + " src=plugin-panel");
          showResult(name + " · " + t.opDone);
          if (id === WEATHER_PLUGIN_ID)
            notifyWeatherConfigChanged();
          refreshTheme();
          if (view === "detail") {
            view = "plugins"; detailId = null;
            resetCardStylePreview();
            render();
          } else {
            rerender();
            renderStore();
          }
        });
      colEl.querySelectorAll("[data-run]")
        .forEach((el) => el.onclick = () =>
          runInstalled(el.dataset.run)
            .catch(() => {}));
      colEl.querySelectorAll("[data-command-grant]")
        .forEach((el) => el.onchange = () => {
          const id = el.dataset.commandGrant;
          const C = global.MomentPluginCommands;
          if (!C || !plugins[id]) return;
          C.saveGrant(id,
            { commands: el.checked });
          log("plugin command grant "
            + (el.checked ? "on" : "off")
            + " id=" + id + " src=plugin-panel");
          rerender();
        });
      colEl.querySelectorAll("[data-trigger-grant]")
        .forEach((el) => el.onchange = () => {
          const id = el.dataset.triggerGrant;
          const rec = plugins[id];
          if (!rec || !ensureTriggers()) return;
          triggerStore.setGrant(id, el.checked,
            rec.manifest.triggers || [],
            Date.now());
          log("plugin trigger grant id=" + id
            + " on=" + (el.checked ? 1 : 0)
            + " src=plugin-panel");
          rerender();
        });
      // AI 独立授权接线：逐 mode 勾选与日上
      // 限认 ai.js saveGrant 单点（指纹现算
      // 绑定、越声明 mode 不放大）。
      colEl.querySelectorAll("[data-ai-mode]")
        .forEach((el) => el.onchange = () => {
          const [id, mode] = el.dataset.aiMode
            .split(":");
          const rec = plugins[id];
          const A = global.MomentPluginAI;
          if (!rec || !A) return;
          const grant = A.loadGrant(id);
          const modes = new Set(
            A.effectiveModes(rec.manifest, grant));
          if (el.checked) modes.add(mode);
          else modes.delete(mode);
          A.saveGrant(rec.manifest, {
            ai: modes.size > 0,
            modes: [...modes],
            dailyLimit: grant.dailyLimit });
          log("plugin ai grant id=" + id
            + " mode=" + mode
            + " on=" + (el.checked ? 1 : 0)
            + " src=plugin-panel");
          rerender();
        });
      colEl.querySelectorAll("[data-ai-limit]")
        .forEach((el) => el.onchange = () => {
          const id = el.dataset.aiLimit;
          const rec = plugins[id];
          const A = global.MomentPluginAI;
          if (!rec || !A) return;
          const grant = A.loadGrant(id);
          const limit = Number.parseInt(
            el.value, 10);
          A.saveGrant(rec.manifest, {
            ai: grant.ai,
            modes: A.effectiveModes(
              rec.manifest, grant),
            dailyLimit: Number.isInteger(limit)
              ? limit : grant.dailyLimit });
          log("plugin ai daily_limit id=" + id
            + " src=plugin-panel");
          rerender();
        });
      // net 第五维授权接线：总开关+逐条目认
      // net.js saveGrant 单点，写前裁剪到声明
      // entryKey 集、保留 policy，不信 DOM 键。
      const wireNet = (id, mutate) => {
        const rec = plugins[id];
        const N = global.MomentPluginNet;
        if (!rec || !N) return;
        const decl = N.validateDeclaration(
          rec.manifest);
        if (!decl.ok) return;
        const declared = new Set(
          decl.entries.map((e) => N.entryKey(e)));
        const grant = N.loadGrants(id);
        const next = mutate(grant, declared);
        if (!next) return;
        const policy = {};
        for (const k of Object.keys(
            grant.policy || {}))
          if (declared.has(k))
            policy[k] = grant.policy[k];
        N.saveGrant(id, { net: next.net,
          netEntries: [...next.checked]
            .filter((k) => declared.has(k))
            .sort(),
          policy });
        log("plugin net grant id=" + id
          + " on=" + (next.net ? 1 : 0)
          + " entries=" + next.checked.size
          + " src=plugin-panel");
        rerender();
      };
      colEl.querySelectorAll("[data-net-grant]")
        .forEach((el) => el.onchange = () => {
          wireNet(el.dataset.netGrant,
            (grant) => ({ net: el.checked,
              checked: new Set(
                grant.netEntries) }));
        });
      colEl.querySelectorAll(
        "[data-net-entry-plugin]")
        .forEach((el) => el.onchange = () => {
          const key = el.dataset.netEntryKey;
          wireNet(el.dataset.netEntryPlugin,
            (grant, declared) => {
              if (!declared.has(key)) return null;
              const checked = new Set(
                grant.netEntries);
              if (el.checked) checked.add(key);
              else checked.delete(key);
              return { net: grant.net, checked };
            });
        });
      colEl.querySelectorAll(
        "[data-trigger-policy]")
        .forEach((el) => el.onchange = () => {
          const [id, tid] = el.dataset
            .triggerPolicy.split(":");
          if (!ensureTriggers()) return;
          triggerStore.setPolicy(id, tid, el.value);
          log("plugin trigger policy id=" + id
            + " trigger=" + tid + " policy="
            + el.value + " src=plugin-panel");
          rerender();
        });
      colEl.querySelectorAll("[data-trigger-run]")
        .forEach((el) => el.onclick = () =>
          guarded("trigger-run", async () => {
            const sched = ensureTriggers();
            if (!sched) return;
            await sched.runPending(
              el.dataset.triggerRun);
            rerender();
          }));
      colEl.querySelectorAll(
        "[data-trigger-dismiss]")
        .forEach((el) => el.onclick = () => {
          const sched = ensureTriggers();
          if (sched) sched.dismissPending(
            el.dataset.triggerDismiss);
          rerender();
        });
      // 坐标定位填充：系统定位一次预填可手
      // 改、不自动保存。按钮显式点按填两格；
      // 进详情自动读一次只填空字段。拒绝/
      // 不可用明示手填，不静默。
      const locateInto = (form, onlyEmpty) => {
        const latEl = form.querySelector(
          "[data-config-key=\"lat\"]");
        const lonEl = form.querySelector(
          "[data-config-key=\"lon\"]");
        const status = form.querySelector(
          "[data-role=config-locate-status]");
        if (!latEl || !lonEl) return;
        const locateBtn = form.querySelector(
          "[data-config-locate]");
        if (locateBtn) locateBtn.disabled = true;
        const denied = () => {
          if (locateBtn && locateBtn.isConnected)
            locateBtn.disabled = false;
          if (status) status.textContent = lt(
            "weather.location_denied_manual",
            "定位被拒，请手填坐标（经纬度）。");
          log("plugin config_locate denied"
            + " src=plugin-panel");
        };
        if (!navigator.geolocation) {
          denied();
          return;
        }
        navigator.geolocation.getCurrentPosition(
          (pos) => {
            const fmt = (n) =>
              String(Math.round(n * 1e6) / 1e6);
            if (!onlyEmpty || !latEl.value.trim())
              latEl.value = fmt(
                pos.coords.latitude);
            if (!onlyEmpty || !lonEl.value.trim())
              lonEl.value = fmt(
                pos.coords.longitude);
            if (status) status.textContent = "";
            if (locateBtn && locateBtn.isConnected)
              locateBtn.disabled = false;
            latEl.dispatchEvent(new Event(
              "input", { bubbles: true }));
            log("plugin config_locate ok"
              + " src=plugin-panel");
          },
          denied,
          { timeout: 8000,
            enableHighAccuracy: false });
      };
      colEl.querySelectorAll("[data-config-locate]")
        .forEach((el) => el.onclick = () => {
          const form = el.closest(
            "[data-role=plugin-config]");
          if (form) locateInto(form, false);
        });
      // 配置骨架接线：segmented 胶囊改隐藏
      // 输入值、stepper 步进钳 min/max、
      // slider 读数同步、visibleWhen 随输入
      // 活判显隐。值收集仍认 [data-config-key]
      // 单路，保存/校验逻辑不变。
      colEl.querySelectorAll(
        "[data-role=plugin-config]")
        .forEach((configForm) => {
        const C = global.MomentPluginConfig;
        const fireInput = (input) => input
          .dispatchEvent(new Event("input",
            { bubbles: true }));
        configForm.querySelectorAll(
          "[data-config-seg-key]").forEach(
          (el) => el.onclick = () => {
            const input = configForm.querySelector(
              "[data-config-key=\""
              + el.dataset.configSegKey + "\"]");
            if (!input) return;
            input.value =
              el.dataset.configSegValue;
            configForm.querySelectorAll(
              "[data-config-seg-key=\""
              + el.dataset.configSegKey + "\"]")
              .forEach((b) => {
                const on = b === el;
                b.setAttribute("aria-checked",
                  String(on));
                b.style.background = on
                  ? "var(--color-switch-on)" : "none";
                b.style.color = on ? "var(--color-white)" : "";
                b.style.fontWeight = on
                  ? "700" : "";
              });
            fireInput(input);
          });
        configForm.querySelectorAll(
          "[data-config-step-key]").forEach(
          (el) => el.onclick = () => {
            const input = configForm.querySelector(
              "[data-config-key=\""
              + el.dataset.configStepKey + "\"]");
            if (!input) return;
            const lo = input.dataset.configMin
                !== undefined
              ? Number(input.dataset.configMin)
              : null;
            const hi = input.dataset.configMax
                !== undefined
              ? Number(input.dataset.configMax)
              : null;
            let v = (Number(input.value) || 0)
              + Number(el.dataset.configStep);
            if (lo !== null) v = Math.max(lo, v);
            if (hi !== null) v = Math.min(hi, v);
            input.value = String(v);
            fireInput(input);
          });
        const syncConfigRows = () => {
          configForm.querySelectorAll(
            "[data-config-range-out]").forEach(
            (out) => {
              const input = configForm
                .querySelector("[data-config-key=\""
                  + out.dataset.configRangeOut
                  + "\"]");
              if (input)
                out.textContent = input.value;
            });
          if (!C || !C.evalVisibleWhen) return;
          const vals = {};
          configForm.querySelectorAll(
            "[data-config-key]").forEach(
            (input) => {
              const type =
                input.dataset.configType;
              if (type === "secret") return;
              vals[input.dataset.configKey] =
                type === "boolean"
                  ? input.checked
                : type === "number"
                  ? (input.value.trim() === ""
                      ? undefined
                      : Number(input.value))
                : input.value;
            });
          configForm.querySelectorAll(
            "[data-visible-when]").forEach(
            (rowEl) => {
              let cond = null;
              try {
                cond = JSON.parse(
                  rowEl.dataset.visibleWhen);
              } catch (_) { /* 坏条件恒显 */ }
              rowEl.style.display = C
                .evalVisibleWhen(cond, vals)
                ? "" : "none";
            });
        };
        configForm.addEventListener("input",
          syncConfigRows);
        configForm.addEventListener("change",
          syncConfigRows);
        });
      // 进配置页自动读一次：仅当 lat/lon 有
      // 空字段且本详情未自动读过。
      if (detailId
          && autoLocatedFor !== detailId) {
        const form = colEl.querySelector(
          "[data-role=plugin-config]");
        const latEl = form && form.querySelector(
          "[data-config-key=\"lat\"]");
        const lonEl = form && form.querySelector(
          "[data-config-key=\"lon\"]");
        if (latEl && lonEl
            && (!latEl.value.trim()
              || !lonEl.value.trim())) {
          autoLocatedFor = detailId;
          locateInto(form, true);
        } else if (latEl && lonEl) {
          autoLocatedFor = detailId;
        }
      }
      // 配置表单接线：清除只标记待清（保存
      // 时落盘），保存收集全字段认 config.js
      // save 单点；secret 空输入保持现值。
      colEl.querySelectorAll("[data-config-clear]")
        .forEach((el) => el.onclick = () => {
          const form = el.closest(
            "[data-role=plugin-config]");
          const input = form.querySelector(
            "[data-config-key=\""
            + el.dataset.configClear + "\"]");
          if (input) {
            input.value = "";
            input.dataset.configCleared = "1";
            input.placeholder = t.configUnset;
          }
          el.remove();
        });
      colEl.querySelectorAll("[data-config-save]")
        .forEach((el) => el.onclick = () =>
          guarded("config-save", async () => {
            const id = el.dataset.configSave;
            const rec = plugins[id];
            const C = global.MomentPluginConfig;
            if (!rec || !C) return;
            const form = el.closest(
              "[data-role=plugin-config]");
            const values = {};
            // 保存前验必填与范围（2026-12-28
            // 配置统一）：必填空/清除必填、
            // number 非有限或越 schema/坐标
            // 兜底范围、坐标 text 非数值或越界
            // 一律 invalid 不落盘、不报已保存；
            // config.js save 同验作第二道。
            const invalid = () => {
              throw err("invalid_params",
                id === WEATHER_PLUGIN_ID
                  ? lt("weather.config_invalid",
                      t.configInvalid)
                  : t.configInvalid);
            };
            form.querySelectorAll(
              "[data-config-key]").forEach(
              (input) => {
                const key =
                  input.dataset.configKey;
                const type =
                  input.dataset.configType;
                const required =
                  input.dataset.configRequired
                    === "1";
                const hasValue =
                  input.dataset.configHasValue
                    === "1";
                const lo = input.dataset.configMin
                    !== undefined
                  ? Number(input.dataset.configMin)
                  : null;
                const hi = input.dataset.configMax
                    !== undefined
                  ? Number(input.dataset.configMax)
                  : null;
                const inRange = (n) =>
                  Number.isFinite(n)
                  && (lo === null || n >= lo)
                  && (hi === null || n <= hi);
                if (type === "secret") {
                  if (input.dataset
                      .configCleared) {
                    if (required) invalid();
                    values[key] = null;
                  } else if (input.value)
                    values[key] = input.value;
                  else if (required && !hasValue)
                    invalid();
                } else if (type === "boolean") {
                  values[key] = input.checked;
                } else if (type === "number") {
                  const raw = input.value.trim();
                  if (!raw) {
                    if (required) invalid();
                    values[key] = null;
                  } else if (inRange(Number(raw)))
                    values[key] = Number(raw);
                  else invalid();
                } else if (type === "text") {
                  const raw = input.value.trim();
                  if (!raw) {
                    if (required) invalid();
                    values[key] = null;
                  } else if ((lo !== null
                        || hi !== null)
                      && !inRange(Number(raw)))
                    invalid();
                  else values[key] = input.value;
                } else {
                  if (required && !input.value)
                    invalid();
                  values[key] = input.value;
                }
              });
            const out = await C.save(
              effectiveManifest(rec.manifest),
              values);
            if (id === WEATHER_PLUGIN_ID)
              notifyWeatherConfigChanged();
            log("plugin config_save id=" + id
              + " saved=" + out.saved.join(",")
              + " cleared="
              + out.cleared.join(",")
              + " src=plugin:" + id);
            showResult(t.configSaved);
            // 配置保存立即生效：只读类自动
            // 重跑，副作用类不代跑。
            maybeAutoRun(id);
            rerender();
          }));
    }

    // 详情整页（view=detail）：已安装/商店
    // 未装同页形，头部卡（名/述/版本作者+
    // 启停·更新或安装）+ detailHtml 段组；
    // 返回认页眉圆钮回插件专属页。控件接线
    // 认 wireInstalledControls 单点。
    function renderDetail() {
      const id = detailId;
      const rec = id ? plugins[id] : null;
      const entry = !rec && id
        ? loadedStoreEntries().find(
            (p) => p.id === id) : null;
      if (!rec && !entry) {
        view = "plugins"; renderPlugins(); return;
      }
      const m = rec ? rec.manifest : {
        id: entry.id, tools: entry.tools || [],
        uiDrive: entry.uiDrive || [],
        network: entry.network || [],
        net: entry.net || [],
        version: entry.version,
        author: entry.author };
      const disp = rec ? rec.display : entry;
      const name = disp ? locName(disp) : m.name;
      const desc = disp ? locDesc(disp) : "";
      titleEl.textContent = name || t.detail;
      const enabled = rec
        && rec.enabled !== false;
      const up = rec ? updates[id] : null;
      const headActions = rec
        ? `<label class="mn-enable">
             <input type="checkbox" class="mn-switch" role="switch" data-enable="${esc(id)}"
               ${enabled ? "checked" : ""}>
             ${esc(enabled ? t.enabled : t.disabled)}</label>
           ${up ? `<button data-update="${esc(id)}"
             data-safety="moment.safety.install">
             ${esc(t.update)}</button>` : ""}`
        : `<button data-install="${esc(id)}"
             data-safety="moment.safety.install">
             ${esc(t.install)}</button>`;
      // 头部去重：名只在页眉标题、描述与版本
      // 作者只在 detailHtml 头部整合卡，页首
      // 卡只留启停/更新/安装动作不复述。
      bodyEl.innerHTML =
        `<div class="mn-cap-in" data-role="detail-page">`
        + card(`<div data-role="detail-head-actions" `
          + `class="mn-detail-head">`
          + pluginIconHtml((disp && disp.icon)
              || m.icon, true)
          + `<div class="mn-head-actions">`
          + `${headActions}</div></div>`)
        + detailHtml(m, desc, rec ? id : null)
        + `</div>`;
      wireNav(bodyEl);
      if (rec) {
        wireInstalledControls(bodyEl, renderDetail);
        wireUpdateButtons(bodyEl);
      } else {
        bodyEl.querySelectorAll("[data-install]")
          .forEach((el) => el.onclick = () =>
            guarded("store", async () => {
              const source = await downloadSource(
                new URL(entry.url));
              const installed = await installChain(
                source, { expectedSha: entry.sha256,
                  entry, src: "store",
                  sourceLabel: entry.url });
              if (installed) {
                pluginPage = "installed";
                renderDetail();
                showResult(t.installedOk + " "
                  + installed.name + " "
                  + installed.version);
              }
            }));
      }
    }
    // moment.share 呈现钩子（275 合批接线，
    // 276 翻开）：开关认 LS_SHARE 现读默认开，
    // 声明认 manifest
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
        enabled: shareOn(),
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
          + "z-index:var(--z-top);background:transparent";
        document.body.appendChild(mark);
        try { return await shareFn(payload); }
        finally { mark.remove(); }
      };
    }
    // moment.net 钩子（276 合批接线）：判定/
    // 授权/传输认 net.js createNet，授权现读
    // 本机账（默认关、逐条目勾选，设置/扩展
    // 面写入），确认面自研弹窗呈现
    // preview 单源（凭据只显槽名、路径打码、
    // query 只显键名、正文截断明示）；呈现
    // 期间根层常驻安全面标记
    // data-safety="moment.safety.net-confirm"，
    // 界面操控落点命中即拒。凭据槽认配置密钥
    // 面 resolveCredential（单 secret 默认
    // 绑定；未填/未绑回
    // net_credential_missing，不白确认）。
    // net.js 未装载回 undefined，宿主回
    // net_feature_disabled 不假成功。
    function makeNetHook(manifest) {
      const N = global.MomentPluginNet;
      if (!N) return undefined;
      const netFn = N.createNet({
        manifest,
        grantsProvider: () => N.loadGrants(manifest.id),
        credential: (slot) =>
          global.MomentPluginConfig
            ? global.MomentPluginConfig
                .resolveCredential(manifest, slot)
            : null,
        foreground: () =>
          document.visibilityState === "visible",
        confirm: async (preview) => {
          const mark = document.createElement("div");
          mark.setAttribute("data-safety",
            "moment.safety.net-confirm");
          mark.setAttribute("aria-hidden", "true");
          mark.style.cssText = "position:fixed;inset:0;"
            + "z-index:var(--z-top);background:transparent";
          document.body.appendChild(mark);
          try {
            const lines = [
              tf(t.netConfirm,
                { name: preview.pluginName
                    || preview.pluginId }),
              t.netPurpose + preview.purpose,
              t.netTarget + preview.method + " "
                + preview.host + preview.pathDisplay];
            if (preview.queryKeys.length)
              lines.push(t.netQueryKeys
                + preview.queryKeys.join(", "));
            if (preview.credentialSlot)
              lines.push(t.netCredential
                + preview.credentialSlot);
            lines.push(tf(t.netBody,
              { bytes: preview.bodyBytes }));
            if (preview.bodyPreview)
              lines.push(preview.bodyPreview);
            if (preview.bodyTruncated)
              lines.push(t.netBodyTruncated);
            return await confirmDialog({
              title: lines[0],
              body: lines.slice(1),
              confirmLabel: t.netSend,
              tone: "danger-outline",
            });
          } finally { mark.remove(); }
        },
        onDiag: (line) => log(line),
      });
      return async (m, payload) => netFn(payload);
    }
    // moment.ai 钩子（三期 AI 启用段）：判定/
    // 独立授权/提供商/用量账认 ai.js
    // createAI，授权现读本机账（默认关、逐
    // mode 勾选、绑声明指纹），凭据认配置
    // 密钥面 resolveSecret 精确字段（ai 声
    // 明 credentialSlot 直指 config secret
    // key，不认单 secret 默认绑定猜测；未填
    // 回 ai_credential_missing）。预授权运
    // 行云端恒拒认 ai.js mode 过滤。ai.js
    // 未装载回 undefined，宿主回
    // ai_feature_disabled 不假成功。
    function makeAIHook(manifest, preauthorized) {
      const A = global.MomentPluginAI;
      if (!A) return undefined;
      const aiFn = A.createAI({
        manifest,
        grantProvider: () => A.loadGrant(manifest.id),
        preauthorized: preauthorized === true,
        credential: (slot) =>
          global.MomentPluginConfig
            ? global.MomentPluginConfig
                .resolveSecret(manifest, slot)
            : null,
        onDiag: (line) => log(line),
      });
      return async (m, payload) => aiFn(payload);
    }
    // moment.attachments 钩子（276 Web 注入）：
    // 注册表认 attachment-handles.js（声明∩
    // 授权∩属主∩锁定门单源），字节经
    // opts.onAttachmentResolve/Commit 接 Rust
    // 真存储（篇属主+锁定复核在 Rust 侧）；
    // 模块/通道缺失回 undefined，宿主回
    // attachment_feature_disabled 不假成功。
    // resolve 为同步回调：读 op 前预取刷新
    // 缓存（锁定态每次现核），未声明/未授时
    // 不预取、直交注册表回 scope_denied 不
    // 作存在性探针。commit 回调异步真落块，
    // 失败回码不假成功。Diag 只记 op/code。
    function makeAttachmentsHook(manifest, grants) {
      const A = global.MomentAttachmentHandles;
      if (!A || typeof opts.onAttachmentResolve
            !== "function"
          || typeof opts.onAttachmentCommit
            !== "function")
        return undefined;
      const cache = new Map();
      const handleTargets = new Map();
      const keyOf = (noteId, attId) =>
        noteId + "\u0000" + attId;
      const reg = A.createRegistry({
        enabled: A.FEATURE_ENABLED === true,
        resolve: (noteId, attId) =>
          cache.get(keyOf(noteId, attId)) || null,
        noteLocked: (noteId) => {
          const memo = ((opts.snapshot || {}).memos
            || []).find((m) =>
              String(m.id) === String(noteId));
          return !!(memo && memo.locked === true);
        },
        commitWrite: async (noteId, name, mime,
            bytes) => {
          let bin = "";
          for (let i = 0; i < bytes.length;
              i += 8192)
            bin += String.fromCharCode(
              ...bytes.subarray(i, i + 8192));
          return opts.onAttachmentCommit({
            noteId, name, mime,
            dataB64: btoa(bin) });
        },
      });
      const ctx = {
        pluginId: manifest.id,
        runId: "run-" + Date.now().toString(36)
          + "-" + Math.random().toString(36)
            .slice(2, 10),
        declared: manifest.attachments === true,
        grants: { read: grants.read === true,
          write: grants.write === true },
      };
      const b64Bytes = (s) => {
        const bin = atob(s || "");
        const out = new Uint8Array(bin.length);
        for (let i = 0; i < bin.length; i++)
          out[i] = bin.charCodeAt(i);
        return out;
      };
      return async (m, op, args) => {
        args = args || {};
        try {
          if ((op === "open" || op === "stat"
                || op === "readChunk")
              && ctx.declared && ctx.grants.read) {
            // stat/readChunk 只持句柄：属主篇/附件
            // 认打开时登记的缓存键反查预取目标。
            let noteId = args.noteId;
            let attId = args.attachmentId;
            if (op !== "open") {
              const known = handleTargets
                .get(args.handle);
              if (known) {
                noteId = known.noteId;
                attId = known.attachmentId;
              }
            }
            if (typeof noteId === "string"
                && typeof attId === "string") {
              const got = await opts
                .onAttachmentResolve(noteId, attId);
              if (got && got.locked === true)
                cache.set(keyOf(noteId, attId), {
                  name: "", mime: "",
                  bytes: new Uint8Array(0),
                  locked: true });
              else if (got)
                cache.set(keyOf(noteId, attId), {
                  name: got.name, mime: got.mime,
                  bytes: b64Bytes(got.dataB64),
                  locked: false });
              else cache.delete(keyOf(noteId, attId));
            }
          }
          let out;
          if (op === "open") {
            out = reg.open(ctx, args);
            handleTargets.set(out.handle, {
              noteId: args.noteId,
              attachmentId: args.attachmentId });
          } else if (op === "stat")
            out = reg.stat(ctx, args.handle);
          else if (op === "readChunk")
            out = reg.readChunk(ctx, args.handle,
              args);
          else if (op === "close") {
            out = reg.close(ctx, args.handle);
            handleTargets.delete(args.handle);
          } else if (op === "beginWrite")
            out = reg.beginWrite(ctx, args);
          else if (op === "writeChunk")
            out = reg.writeChunk(ctx, args.uploadId,
              args);
          else if (op === "commitWrite")
            out = await reg.commitWrite(ctx,
              args.uploadId);
          else if (op === "abortWrite")
            out = reg.abortWrite(ctx, args.uploadId);
          else throw err("invalid_params",
            "unknown attachments op: " + op);
          log("PLUGIN attachments op=" + op
            + " ok=1 src=plugin:" + manifest.id);
          return out;
        } catch (ex) {
          log("PLUGIN attachments op=" + op
            + " code=" + (ex.code || "internal")
            + " src=plugin:" + manifest.id);
          throw ex;
        }
      };
    }
    async function runInstalled(id, runOpts) {
      runOpts = runOpts || {};
      const rec = plugins[id];
      if (!rec)
        throw err("plugin_not_installed", id);
      if (rec.enabled === false) {
        if (!runOpts.quiet)
          showResult(t.runDisabled, "error");
        throw err("plugin_disabled", id);
      }
      // 运行防连点：单并发闸，手动重复点只报进行
      // 中不叠跑；静默自动运行忙碌期直接跳过。
      if (runBusy) {
        if (!runOpts.quiet)
          showToast(t.loading, "info");
        return undefined;
      }
      const grants = liveGrants();
      // 命令点击运行门（PHASE3 §3）：执行前
      // 复核声明∩授权∩启用，不认渲染快照；
      // 未授/未声明回码不静默降级手动运行。
      const inv = runOpts.invocation;
      if (inv && inv.kind === "command") {
        const C = global.MomentPluginCommands;
        if (!C) throw err("command_not_declared",
          "commands module unavailable");
        C.assertCommandRun(rec.manifest,
          inv.commandId, inv.placement,
          undefined, rec.enabled !== false);
      }
      runBusy = true;
      const runBtns = [];
      root.querySelectorAll("[data-run]")
        .forEach((el) => {
          if (!el.disabled) {
            el.disabled = true;
            runBtns.push(el);
          }
        });
      if (!runOpts.quiet)
        showToast(rec.manifest.name + " · "
          + t.loading, "progress");
      try {
        // 运行前刷新快照：不认面板打开时陈旧值，
        // apply 基准随之对齐现值（并发拒绝不假
        // 成功，宿主回执判）。
        if (opts.snapshotProvider)
          opts.snapshot = await opts.snapshotProvider();
        const pkg = H.parsePackage(rec.source);
        await H.verifyPackage(pkg,
          { allowUnsigned: devMode });
        const out = await H.runPlugin(pkg, opts.snapshot,
          grants, {
            confirm: pluginConfirm,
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
            shareEnabled: shareOn(),
            net: makeNetHook(pkg.manifest),
            netGrants: global.MomentPluginNet
              ? global.MomentPluginNet
                  .loadGrants(pkg.manifest.id)
              : { net: false, netEntries: [] },
            ai: makeAIHook(pkg.manifest,
              runOpts.preauthorized === true),
            aiGrant: global.MomentPluginAI
              ? global.MomentPluginAI
                  .loadGrant(pkg.manifest.id)
              : { ai: false, modes: [] },
            attachments: makeAttachmentsHook(
              pkg.manifest, grants),
            // 触发运行上下文：invocation 冻结注
            // 入、预授权动作类门、事件源标记
            // （自激环抑制）同批接线。
            invocation: runOpts.invocation,
            commandGrant:
              global.MomentPluginCommands
                ? global.MomentPluginCommands
                    .loadGrant(id)
                : { commands: false },
            preauthorized:
              runOpts.preauthorized === true,
            sourcePluginId: id,
            triggerStore: ensureTriggers()
              ? triggerStore : null,
            onNotesChanged: (e) => {
              const sched = ensureTriggers();
              if (sched) sched.onNotesChanged(e);
            },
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
        if (!runOpts.quiet)
          showResult(out.result, "success", side.notes);
        notifyDone(rec.manifest.name, t.callOk);
        return out;
      } catch (ex) {
        recordCall(rec.manifest.name, "plugin_run",
          false, ex.code || "failed");
        notifyDone(rec.manifest.name, t.callFailed);
        if (!runOpts.quiet) showResult(errText(ex));
        throw ex;
      } finally {
        runBusy = false;
        runBtns.forEach((el) => {
          if (el.isConnected) el.disabled = false;
        });
      }
    }
    // 商店条目卡单源（首渲染与懒加载追加共用，
    // 追加只建新卡不整表重建已加载玻璃卡）。
    function storeCardHtml(p) {
      const inst = plugins[p.id];
      // 商店只显状态徽章（点按展开已安装组
      // 对应详情），更新执行只在已安装组。
      const decl = rowBadge("store",
        !!inst, !!updates[p.id]);
      const btn = !decl ? ""
        : decl.kind === "action"
        ? `<button data-install="${esc(p.id)}"
            data-badge-key="${esc(decl.key)}"
            data-safety="moment.safety.install">
            ${esc(lt(decl.labelKey,
              t.install))}</button>`
        : `<button data-view-installed="${esc(p.id)}"
            data-badge-key="${esc(decl.key)}">
            ${esc(lt(decl.labelKey,
              decl.condition === "updatable"
                ? t.updateAvailable
                : t.detail))}</button>`;
      return card(row(locName(p), locDesc(p),
        `${p.version} · ${p.author}`,
        btn + (inst ? "" :
          `<button data-detail="${esc(p.id)}">
          ${esc(t.detail)}</button>`),
        "", { last: true,
          iconHtml: pluginIconHtml(p.icon) }));
    }
    function wireStoreCards(scope) {
      scope.querySelectorAll("[data-detail]")
        .forEach((el) => el.onclick = () => {
          resetCardStylePreview();
          detailId = el.dataset.detail;
          autoLocatedFor = null;
          view = "detail"; render();
        });
      scope.querySelectorAll("[data-view-installed]")
        .forEach((el) => el.onclick = () => {
          resetCardStylePreview();
          detailId = el.dataset.viewInstalled;
          autoLocatedFor = null;
          pluginPage = "installed";
          view = "detail"; render();
        });
      scope.querySelectorAll("[data-install]")
        .forEach((el) => el.onclick = () =>
          guarded("store", async () => {
            const entry = loadedStoreEntries().find(
              (p) => p.id === el.dataset.install);
            if (!entry)
              throw err("plugin_not_in_index");
            const source = await downloadSource(
              new URL(entry.url));
            const m = await installChain(source, {
              expectedSha: entry.sha256, entry,
              src: "store", sourceLabel: entry.url });
            if (m) {
              renderPlugins();
              showResult(t.installedOk + " " + m.name
                + " " + m.version);
            }
          }));
    }
    // 哨兵/observer 生命周期单点：至多一个
    // observer，重渲染先断旧、离页（切视图/切
    // 专属页/关面板）断开，不泄漏多 observer。
    function disconnectStoreObserver() {
      if (storeObserver) storeObserver.disconnect();
      storeObserver = null;
    }
    function updateStoreSentinel(cat) {
      const el = bodyEl.querySelector(
        "[data-role=store-sentinel]");
      if (!el) return;
      if (!storeHasMore(cat)) {
        disconnectStoreObserver();
        el.remove();
        return;
      }
      const st = storeCatState(cat);
      el.innerHTML = st.loading
        ? `<div style="text-align:center;opacity:.65;
            padding:12px 0">${esc(t.loading)}</div>`
        : st.pageError
          ? `<div style="text-align:center;
              padding:12px 0">
              <button data-act="store-load-more">
              ${esc(t.refresh)}</button></div>`
          : "";
      const btn = el.querySelector(
        "[data-act=store-load-more]");
      if (btn) btn.onclick = () =>
        loadNextStorePage(cat);
    }
    function appendStoreCards(added, cat) {
      const grid = bodyEl.querySelector(
        "[data-role=store-grid]");
      if (!grid) { renderStore(); return; }
      if (added.length) {
        grid.insertAdjacentHTML("beforeend",
          added.map(storeCardHtml).join(""));
        wireStoreCards(grid);
      }
      updateStoreSentinel(cat);
    }
    function observeStoreSentinel(cat) {
      disconnectStoreObserver();
      const el = bodyEl.querySelector(
        "[data-role=store-sentinel]");
      if (!el || !storeHasMore(cat)
          || typeof IntersectionObserver
            === "undefined") return;
      storeObserver = new IntersectionObserver(
        (hits) => {
          // 错误态不自动重试（防哨兵高度变化反
          // 复触发成环），只认哨兵按钮手动重试。
          if (hits.some((h) => h.isIntersecting)
              && !storeCatState(cat).pageError)
            loadNextStorePage(cat);
        }, { root, rootMargin: "600px 0px" });
      storeObserver.observe(el);
    }
    async function renderStore() {
      const listEl = bodyEl.querySelector(
        "[data-role=store-col]");
      if (!listEl) return;
      disconnectStoreObserver();
      if (!storeMeta)
        listEl.innerHTML = card(esc(t.loading));
      await loadStore(false);
      // 等待期间切了分类：补拉当前分类第 1 页
      // （按分类缓存，已加载分类不重拉）。
      if (storeMeta && !storeError
          && storeCatState(category)
            .loadedThrough < 1)
        await loadStore(false);
      if (view !== "plugins"
          || pluginPage !== "store"
          || !bodyEl.querySelector(
            "[data-role=store-col]")) return;
      const entries =
        storeCatState(category).entries;
      // 分类计数认 meta.counts，不认已加载条数。
      const catCount = (cat) => storeMeta
        ? (storeMeta.counts[cat] || 0) : 0;
      const catName = (cat) =>
        lt("bridge.plugin_cat_" + cat, cat);
      // 筛选卡独立第一位+刷新圆钮同行
      // （2026-12-28 融合裁定）：左当前分类
      // 右计数+chevron，展开纵列胶囊高亮；
      // 圆钮直径对齐筛选行高、间距 12，面认
      // 筛选卡同档玻璃合成（--glass-content
      // -bg/filter，实色 card-bg 提亮退役）。
      const filterCard = `<div class="mn-store-filter-row">
        <div data-role="store-filter"
          class="mn-store-filter">`
        + card(`<button data-act="filter-toggle"
            aria-expanded="${categoryOpen}"
            style="display:flex;width:100%;gap:10px;
            align-items:center;border:none;
            background:none;padding:0;text-align:left">
            <span style="width:10px;height:10px;
              border-radius:50%;flex:none;
              background:${catDot(category)}"></span>
            <strong class="mn-grow">${esc(
              catName(category))}</strong>
            <span style="opacity:.65">${esc(
              countLabel(catCount(category)))}</span>
            <span aria-hidden="true" style="display:
              inline-block;transition:transform .25s;
              transform:rotate(${categoryOpen
                ? 90 : 0}deg)">›</span>
          </button>`
          + (categoryOpen
            ? `<div data-role="filter-list"
                style="margin-top:8px;display:flex;
                flex-direction:column;gap:4px">`
              + CATEGORIES.map((cat) =>
                `<button data-cat="${cat}"
                  aria-pressed="${category === cat}"
                  style="display:flex;gap:10px;
                  align-items:center;border:none;
                  border-radius:999px;padding:10px 12px;
                  text-align:left;background:${category
                    === cat
                    ? "var(--fill-hover-strong)"
                    : "none"}">
                  <span style="width:10px;height:10px;
                    border-radius:50%;flex:none;
                    background:${catDot(cat)}"></span>
                  <span style="flex:1;${category === cat
                    ? "font-weight:700" : "opacity:.75"}">
                    ${esc(catName(cat))}</span>
                  <span style="opacity:.65">${esc(
                    countLabel(catCount(cat)))}</span>
                </button>`).join("")
              + `</div>`
            : ""))
        + `</div>
        <button data-act="refresh-store"
          class="mn-store-refresh"
          aria-label="${esc(t.refresh)}"
          ${storeRefreshing ? "disabled" : ""}>
          <span aria-hidden="true" style="display:
            inline-block;${storeRefreshing
              ? "animation:mn-spin .9s linear infinite"
              : ""}">↻</span></button>
        </div>
        <style>@keyframes mn-spin{
          to{transform:rotate(360deg)}}</style>`;
      // 已加载条目即当前分类页账（分类页后端
      // 已分流），只渲染已加载，不再全量过滤。
      const visible = entries;
      // 其他安装独立卡（2026-12-28 自商店
      // 卡内分出、置商店卡下方）：仅开发者
      // 模式显，高度+透明度过渡衔接。
      const other = devMode
        ? `<div data-role="other-install-card"
            style="overflow:hidden;max-height:0;
            opacity:0;transform:translateY(-6px);
            transition:max-height .32s ease,
            opacity .28s ease,transform .32s ease">`
          + card(`<strong>${esc(t.otherInstall)}</strong>
          <div style="display:flex;gap:8px;flex-wrap:wrap;
            margin-top:10px">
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
          ${note(lt("bridge.plugin_link_note", ""))}`)
          + `</div>`
        : "";
      // 商店条目卡双列网格（空态/错误态卡
      // 常驻）；详情整页化行内不展开。只建已
      // 加载页的卡；还有下一页时网格后挂哨兵，
      // 近底懒加载追加（observer 单点管理）。
      const sentinel = storeHasMore(category)
        ? `<div data-role="store-sentinel"
            style="min-height:1px"></div>` : "";
      listEl.innerHTML = filterCard
        + (storeError && !entries.length
          ? card(`<div data-role="store-error" style="padding:12px 0">
              ${esc(errText(storeError))}</div>`)
          : visible.length
            ? `<div class="mn-entry-grid" data-role="store-grid">`
              + visible.map(storeCardHtml).join("")
              + `</div>` + sentinel
            : storeMeta && storeMeta.total > 0
              ? card(`<div data-role="store-cat-empty"
                  class="mn-empty-card">
                  ${esc(t.storeCatEmpty)}</div>`
                  + `<button data-act="store-show-all">`
                  + `${esc(t.storeShowAll)}</button>`)
              : card(`<div data-role="store-empty"
                  class="mn-empty-card">
                  ${esc(t.storeEmpty)}</div>`))
        + other;
      const otherCard = listEl.querySelector(
        "[data-role=other-install-card]");
      if (otherCard) requestAnimationFrame(() => {
        otherCard.style.maxHeight = "320px";
        otherCard.style.opacity = "1";
        otherCard.style.transform = "none";
      });
      listEl.querySelector("[data-act=refresh-store]")
        .onclick = () => guarded("store-refresh", async () => {
          await loadStore(true);
          renderPlugins();
          if (storeError) throw storeError;
        });
      const filterToggle = listEl.querySelector(
        "[data-act=filter-toggle]");
      if (filterToggle) filterToggle.onclick = () => {
        categoryOpen = !categoryOpen;
        renderStore();
      };
      listEl.querySelectorAll("[data-cat]")
        .forEach((el) => el.onclick = () => {
          category = el.dataset.cat;
          categoryOpen = false;
          detailId = null;
          resetCardStylePreview();
          renderStore();
        });
      const showAllBtn = listEl.querySelector(
        "[data-act=store-show-all]");
      if (showAllBtn) showAllBtn.onclick = () => {
        category = "all";
        categoryOpen = false;
        renderStore();
      };
      wireStoreCards(listEl);
      updateStoreSentinel(category);
      observeStoreSentinel(category);
      const linkBtn = listEl.querySelector(
        "[data-act=link-install]");
      if (linkBtn) linkBtn.onclick = () =>
        guarded("link", async () => {
          const input = listEl.querySelector(
            "[data-role=link-url]");
          const m = await installFromLink(input.value);
          if (m) {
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
              renderPlugins();
              showResult(t.installedOk + " " + m.name
                + " " + m.version);
            }
          });
        };
      }
    }
    // 运行状态页（对齐 iOS 后台任务页）：
    // 左队列卡点开展开明细（四计数+本地条
    // 目）、右通知开关行+记录组（最近/失败
    // 筛选、默认 3 条、点行看调用详情）。
    // 自动化（快捷指令）与灵动岛 Web 无对应
    // 物：不设假行/假开关，灵动岛只标注不可
    // 用。通知开关认偏好单源，开启请求授权，
    // 实发认 notifyDone 门控。
    function renderAdvanced() {
      const { counts, local } = queueCounts();
      const calls = mergedCalls();
      const failed = calls.filter(callIsFailure);
      const base = advFailedOnly ? failed : calls;
      const shown = advCallsExpanded
        ? base : base.slice(0, 3);
      const total = counts.pending + counts.done
        + counts.failed + counts.expired
        + counts.dead;
      const statusLabel = { pending: t.queuePending,
        done: t.queueDone, failed: t.queueFailed,
        expired: t.queueExpired, dead: t.queueDead };
      // 条目按调用状态序显示（与计数行同序
      // pending→done→failed→expired→dead），
      // 同状态内入队时刻倒序。
      const statusRank = { pending: 0, done: 1,
        failed: 2, expired: 3, dead: 4 };
      const sortedLocal = local.slice().sort((a, b) =>
        ((statusRank[a.status] ?? 5)
          - (statusRank[b.status] ?? 5))
        || ((b.enqueuedAt || 0)
          - (a.enqueuedAt || 0)));
      const queueLine = queueSummaryText(counts);
      const countRow = (key, fallback, n) =>
        `<div style="display:flex;padding:6px 0;
            border-bottom:.5px solid var(--border-color)">
          <span class="mn-grow">${esc(lt(key, fallback))}</span>
          <strong>${n}</strong></div>`;
      const queueDetail = !advQueueOpen ? ""
        : `<div data-role="queue-detail"
              style="margin-top:12px">`
          + head(lt("bridge.queue_detail_title",
              t.queueDetail))
          + (total > 0
            ? countRow("bridge.queue_pending",
                t.queuePending, counts.pending)
              + countRow("bridge.queue_done",
                  t.queueDone, counts.done)
              + countRow("bridge.queue_failed",
                  t.queueFailed, counts.failed)
              + countRow("bridge.queue_expired",
                  t.queueExpired, counts.expired)
              + countRow("bridge.queue_dead",
                  t.queueDead, counts.dead)
            : `<div data-role="queue-empty" style="opacity:.7;
                padding:8px 0">${esc(t.queueEmpty)}</div>`)
          + sortedLocal.map((e) =>
            `<div style="font-size:13px;padding:6px 0;
                border-bottom:.5px solid var(--border-color)">
              ${esc(toolLabel(e.tool || ""))}
              · ${esc(statusLabel[e.status]
                  || e.status || "")}
              ${e.enqueuedAt ? " · " + esc(new Date(
                e.enqueuedAt).toLocaleString()) : ""}
            </div>`).join("")
          + note(t.queueNote) + `</div>`;
      const notifyPerm = typeof Notification !== "undefined"
        ? Notification.permission : "denied";
      const filterRow = (act, title, meta, pressed) =>
        `<button type="button" data-act="${act}"
            aria-pressed="${pressed}"
            style="display:flex;width:100%;gap:10px;
              align-items:center;padding:12px 0;border:0;
              border-bottom:.5px solid var(--border-color);
              background:none;color:inherit;font:inherit;
              text-align:left;cursor:pointer">
          <strong style="flex:1;font-size:15px">
            ${esc(title)}</strong>
          <span style="opacity:.65;font-size:13px">
            ${esc(meta)}</span></button>`;
      const callRow = (c, i) =>
        `<button type="button" data-act="call-detail"
            data-call-idx="${i}"
            style="display:block;width:100%;padding:10px 0;
              border:0;border-bottom:.5px solid
              var(--border-color);background:none;
              color:inherit;font:inherit;text-align:left;
              cursor:pointer">
          <span style="display:flex;gap:8px;
              align-items:baseline">
            <span style="flex:1;font-size:13px">
              ${esc(toolLabel(c.tool))}</span>
            <strong style="font-size:12px;color:${
              c.code === "ok" ? "var(--icon-safe)"
              : c.code === "note_locked" ? "inherit"
              : "var(--icon-warn)"}">
              ${esc(callResultLabel(c))}</strong>
            <span style="opacity:.65;font-size:12px">
              ${esc(callTime(c.ts))}</span></span>
          <span style="display:block;opacity:.65;
              font-size:12px;margin-top:2px">
            ${esc(callSourceLabel(c)
              + (c.ms !== null ? " · " + c.ms + "ms" : "")
              + (devMode ? " · " + c.code : ""))}</span>
        </button>`;
      const detailLine = (a, b) =>
        `<div style="display:flex;gap:10px;padding:6px 0">
          <span style="flex:1;font-size:13px">${esc(a)}</span>
          <strong style="font-size:13px;opacity:.75">
            ${esc(b)}</strong></div>`;
      const dc = advCallDetail;
      const detailHtml = !dc ? ""
        : card(`<div data-role="call-detail">
            <div style="display:flex;align-items:center">
              <span class="mn-grow">${head(lt(
                "bridge.adv_call_detail", t.callDetail))}</span>
              <button type="button"
                  data-act="call-detail-close">
                ${esc(lt("bridge.calls_show_less",
                  t.collapse))}</button></div>`
          + detailLine(toolLabel(dc.tool),
              callResultLabel(dc))
          + detailLine(callSourceLabel(dc),
              dc.ms !== null ? dc.ms + "ms" : "")
          + detailLine(dc.ts
              ? new Date(dc.ts).toLocaleString() : "",
              devMode ? dc.code : "")
          + `</div>`);
      // 显式归栏左队列、右通知+记录，宽档双
      // 列、窄档单列序不变，空态卡常驻。
      bodyEl.innerHTML = backBtn()
        + `<div class="mn-cols" data-role="advanced-cols">`
        + `<div data-advanced-col="left">`
        + card(`<button type="button"
              data-act="queue-toggle"
              aria-expanded="${advQueueOpen}"
              style="display:block;width:100%;padding:0;
                border:0;background:none;color:inherit;
                font:inherit;text-align:left;cursor:pointer">
            <span style="display:flex;gap:8px;
                align-items:center">
              <span style="width:9px;height:9px;
                border-radius:50%;flex:none;background:${
                  counts.failed > 0
                    ? "var(--icon-warn)"
                    : "var(--icon-safe)"}"></span>
              <strong style="flex:1;font-size:16px">
                ${esc(queueLine)}</strong>
              <span aria-hidden="true">${advQueueOpen
                ? "▾" : "▸"}</span></span>
            ${note(lt("bridge.adv_queue_hint",
              t.queueHint))}</button>`
          + queueDetail)
        + `</div><div data-advanced-col="right">`
        + card(head(lt("bridge.adv_notify_group",
              t.notifyTitle))
          + `<div data-role="notify-row"
              style="display:flex;align-items:center;
                gap:10px;padding:12px 0">
            <span class="mn-grow">
              <strong>${esc(lt("bridge.notify",
                t.notifyTitle))}</strong>
              ${note(lt("bridge.adv_notify_note",
                t.notifyNote))}
              ${note(notifyPerm === "granted"
                ? t.notifyGranted
                : notifyPerm === "denied"
                  ? t.notifyDenied : t.notifyDefault)}
            </span>
            <input type="checkbox" class="mn-switch" role="switch" data-act="notify-toggle"
              data-safety="moment.safety.config"
              aria-label="${esc(t.notifyTitle)}"
              ${notifyOn() ? "checked" : ""}>
          </div>`
          + `<div data-role="live-unavailable"
              style="padding:12px 0;border-top:.5px solid
                var(--border-color);opacity:.65;
                font-size:13px">
            ${esc(lt("bridge.adv_live",
                t.liveUnavailable)
              + " · " + t.opUnavailable)}</div>`)
        + card(head(lt("bridge.adv_records",
              t.recordsGroup))
          + filterRow("calls-recent",
              lt("bridge.recent_calls", t.recentCalls),
              calls.length ? callTime(calls[0].ts) : "",
              !advFailedOnly)
          + filterRow("calls-failed",
              lt("bridge.adv_failed_records",
                t.failedRecords),
              String(failed.length), advFailedOnly)
          + (!calls.length
            ? `<div data-role="calls-empty" class="mn-empty">${esc(t.callsEmpty)}</div>`
            : advFailedOnly && !failed.length
              ? `<div data-role="calls-failed-empty" `
                + `class="mn-empty">`
                + `${esc(t.callsFailedEmpty)}</div>`
              : shown.map(callRow).join("")
              + (base.length > 3
                ? `<button type="button"
                      data-act="calls-expand"
                      aria-expanded="${advCallsExpanded}"
                      style="display:block;padding:10px 0;
                        border:0;background:none;
                        color:var(--color-accent-fg);
                        font:inherit;font-weight:700;
                        font-size:13px;cursor:pointer">
                    ${esc(advCallsExpanded
                      ? lt("bridge.calls_show_less",
                          t.collapse)
                      : tf(lt("bridge.calls_show_all",
                          t.callsShowAll),
                          { count: base.length }))}
                  </button>` : "")))
        + detailHtml
        + `</div></div>`;
      wireNav(bodyEl);
      bodyEl.querySelector("[data-act=queue-toggle]")
        .onclick = () => {
          advQueueOpen = !advQueueOpen;
          renderAdvanced();
        };
      bodyEl.querySelector("[data-act=notify-toggle]")
        .onchange = async (el) => {
          const on = el.target.checked;
          save(LS_NOTIFY, on);
          log("plugin notify " + (on ? "on" : "off")
            + " src=plugin-panel");
          // 开启认系统授权请求（同 iOS
          // setNotifyEnabled），回调后重读呈现。
          if (on && typeof Notification !== "undefined"
              && Notification.permission === "default") {
            try {
              await Notification.requestPermission();
            } catch (_) {}
          }
          renderAdvanced();
        };
      bodyEl.querySelector("[data-act=calls-recent]")
        .onclick = () => {
          advFailedOnly = false;
          advCallsExpanded = !advCallsExpanded;
          renderAdvanced();
        };
      bodyEl.querySelector("[data-act=calls-failed]")
        .onclick = () => {
          advFailedOnly = true;
          advCallsExpanded = true;
          renderAdvanced();
        };
      const expandBtn = bodyEl.querySelector(
        "[data-act=calls-expand]");
      if (expandBtn) expandBtn.onclick = () => {
        advCallsExpanded = !advCallsExpanded;
        renderAdvanced();
      };
      bodyEl.querySelectorAll("[data-act=call-detail]")
        .forEach((el) => el.onclick = () => {
          advCallDetail = shown[+el.dataset.callIdx]
            || null;
          renderAdvanced();
        });
      const detailClose = bodyEl.querySelector(
        "[data-act=call-detail-close]");
      if (detailClose) detailClose.onclick = () => {
        advCallDetail = null;
        renderAdvanced();
      };
    }
    // 页眉返回圆钮（同 iOS 子页）：子页回
    // 扩展主页、主页退出回设置；旧文字
    // 关闭+页内 ←返回 pill 退役。
    root.querySelector("[data-act=close]").onclick =
      () => {
        if (view === "detail") {
          view = "plugins"; detailId = null;
          resetCardStylePreview();
          render(); return;
        }
        if (view !== "home") {
          view = "home"; render(); return;
        }
        if (triggerTimer) clearInterval(triggerTimer);
        triggerTimer = null;
        disconnectStoreObserver();
        root.remove(); opts.onClose && opts.onClose();
      };
    // 触发补跑闭环：开面板即 tick（到期槽位
    // 合并补跑一次、defer 入待跑、过期作废记
    // 账），打开期间 60s tick 续跑并 flush
    // 事件合并窗；未授权/未启用只记账不运行。
    // tick 后若在插件页重渲染待跑与账面。
    (async () => {
      if (opts.headless) return;
      const sched = ensureTriggers();
      if (!sched) return;
      const runTick = async () => {
        try {
          await sched.tick();
          if (document.getElementById(
                "mn-plugin-panel") === root) {
            if (view === "plugins")
              renderInstalled();
            else if (view === "detail")
              renderDetail();
          }
        } catch (e) {
          log("plugin trigger tick failed code="
            + ((e && e.code) || "failed")
            + " src=plugin-panel");
        }
      };
      await runTick();
      triggerTimer = setInterval(runTick, 60000);
    })();
    // 首渲染：共享文案与商店 meta+第 1 页并行
    // 拉取（不全量），主页状态先行呈现（商店
    // 只补摘要计数与更新徽章）。
    if (!opts.headless) render();
    (async () => {
      if (opts.headless) return;
      const langTask = (async () => {
        try {
          const code = LANG_CODES.includes(opts.lang)
            ? opts.lang : "zh-CN";
          const resp = await fetch(
            "./lang/" + code + ".json");
          if (resp.ok) L = await resp.json();
        } catch (_) { L = {}; }
      })();
      await Promise.all([langTask, loadStore(false)]);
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
      if (opts.headless) return;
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
            confirm: pluginConfirm,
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
          showResult(out.results, "success", side.notes);
          notifyDone(t.backgroundTask, t.opDone);
        }
      } catch (ex) {
        log("plugin queue drain failed code="
          + (ex.code || ex.message || ex)
          + " src=plugin-panel");
      }
    })();
    // 无头命令运行（斜杠点击，PHASE3 §3）：
    // 不呈现面板、不补跑触发/不排空队列，
    // 只认 runInstalled 同路（单并发闸/快照/
    // 落盘/命令门），结果记 Diag 后关面。
    if (opts.headless && opts.autoRun) {
      root.style.display = "none";
      const { id, invocation } = opts.autoRun;
      runInstalled(id, { invocation, quiet: true })
        .then((out) => log(
          "plugin command run ok id=" + id
          + " command="
          + (invocation.commandId || "")
          + " src=plugin:" + id))
        .catch((ex) => log(
          "plugin command run failed id=" + id
          + " command="
          + (invocation.commandId || "")
          + " code=" + (ex.code || "failed")
          + " src=plugin:" + id))
        .finally(() => {
          root.remove();
          if (opts.onClose) opts.onClose();
        });
    }
    return root;
  }
  global.MomentPluginPanel = { openPanel, recordCall,
    notifyDone };
})(window);
