// Moment Web 插件商店/已安装面：
// 商店索引安装、链接直装（HTTPS-only、256KB
// 流式截断、#sha256= 片段对账）、文件导入
// （.mplugin 与旧 .moment-plugin.js 兼容）、
// 更新检查（索引 semver 只升不降、已安装显
// 可更新、一键更新）四入口共用同一校验链：
// sha256 对账→Ed25519 验签→声明校验→用户
// 确认→落盘；任一失败逐项五语明示、不落盘、
// 更新失败保留旧版。授权四层勾选（查看恒授，
// 修改/维护/界面驱动默认不授，与配对勾选
// 同义）。运行后新 ops（settings 写/rescue
// 动作/editor 导航/backup 恢复/永久删除）
// 经 opts 回调或 localStorage 真执行，能力
// 不足逐项五语如实呈现不假成功；卸载清插件
// 数据隔离区；relay 配对入口预留，opts.relay
// 由主线注入时呈现状态与配对/解除动作。
(function (global) {
  "use strict";
  const H = global.MomentPluginHost;
  const INDEX_URL = "https://raw.githubusercontent.com/"
    + "Overtrees/Moment/main/bridge/plugins/index.json";
  const LS_PLUGINS = "moment_web_plugins_v1";
  const LS_GRANTS = "moment_web_plugin_grants_v1";
  // 插件数据隔离区：{pluginId: {...}}，卸载
  // 随插件删除（契约 WEB-HOST 沙箱隔离节）。
  const LS_PLUGIN_DATA = "moment_web_plugin_data_v1";
  const LANG_CODES = ["zh-CN", "zh-TW", "en-US",
    "ja-JP", "ko-KR"];
  const STR = {
    "zh-CN": { title: "Moment 扩展", store: "插件商店",
      installed: "已安装", install: "安装", run: "运行",
      remove: "卸载", close: "关闭", empty: "暂无",
      grants: "授权", read: "查看", write: "修改",
      ops: "维护", loading: "加载中…", failed: "失败",
      confirmInstall: "安装此插件？声明工具：",
      confirmUpdate: "更新此插件？声明工具：",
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
      ui: "界面操控", granted: "已授予", notGranted: "未授予",
      readDesc: "读取笔记与附件", writeDesc: "新建与编辑笔记",
      opsDesc: "备份、清理与诊断", uiDesc: "代为点击与输入",
      runStatus: "运行状态", permNote: "四层授权只约束 AI 与插件；应用权限在设置「权限」中。", relay: "Relay 配对",
      relayPaired: "已配对", relayUnpaired: "未配对",
      relayUnavailable: "Web 端尚未接入", pair: "配对",
      unpair: "解除配对",
      confirmRemove: "卸载此插件并清除其隔离数据？",
      opDone: "已执行", opUnavailable: "此能力在 Web 端不可用",
      opFailed: "执行失败", opQueued: "已排队待宿主执行",
      confirmDeletePermanent: "永久删除此笔记？此操作不可撤销。",
      uiDrive: "界面驱动声明：" },
    "zh-TW": { title: "Moment 擴充", store: "外掛商店",
      installed: "已安裝", install: "安裝", run: "執行",
      remove: "移除", close: "關閉", empty: "暫無",
      grants: "授權", read: "查看", write: "修改",
      ops: "維護", loading: "載入中…", failed: "失敗",
      confirmInstall: "安裝此外掛？宣告工具：",
      confirmUpdate: "更新此外掛？宣告工具：",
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
      ui: "介面操控", granted: "已授予", notGranted: "未授予",
      readDesc: "讀取筆記與附件", writeDesc: "新建與編輯筆記",
      opsDesc: "備份、清理與診斷", uiDesc: "代為點擊與輸入",
      runStatus: "運行狀態", permNote: "四層授權只約束 AI 與外掛；應用權限在設定「權限」中。", relay: "Relay 配對",
      relayPaired: "已配對", relayUnpaired: "未配對",
      relayUnavailable: "Web 端尚未接入", pair: "配對",
      unpair: "解除配對",
      confirmRemove: "移除此外掛並清除其隔離資料？",
      opDone: "已執行", opUnavailable: "此能力在 Web 端不可用",
      opFailed: "執行失敗", opQueued: "已排隊待宿主執行",
      confirmDeletePermanent: "永久刪除此筆記？此操作不可復原。",
      uiDrive: "介面驅動宣告：" },
    "en-US": { title: "Moment Extensions",
      store: "Plugin store", installed: "Installed",
      install: "Install", run: "Run", remove: "Remove",
      close: "Close", empty: "None", grants: "Permissions",
      read: "View", write: "Modify", ops: "Maintain",
      loading: "Loading…", failed: "Failed",
      confirmInstall: "Install this plugin? Declared tools:",
      confirmUpdate: "Update this plugin? Declared tools:",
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
      ui: "UI control", granted: "Granted", notGranted: "Not granted",
      readDesc: "Read notes and attachments",
      writeDesc: "Create and edit notes",
      opsDesc: "Backup, cleanup and diagnostics",
      uiDesc: "Tap and type for you",
      runStatus: "Runtime status", permNote: "These four layers bind AI and plugins only; app permissions live in Settings.", relay: "Relay pairing",
      relayPaired: "Paired", relayUnpaired: "Not paired",
      relayUnavailable: "Not available on Web yet",
      pair: "Pair", unpair: "Unpair",
      confirmRemove:
        "Remove this plugin and clear its isolated data?",
      opDone: "Done",
      opUnavailable: "Not available on Web",
      opFailed: "Failed", opQueued: "Queued for host execution",
      confirmDeletePermanent:
        "Permanently delete this note? This cannot be undone.",
      uiDrive: "UI-drive declaration: " },
    "ja-JP": { title: "Moment 拡張", store: "プラグインストア",
      installed: "インストール済み", install: "インストール",
      run: "実行", remove: "削除", close: "閉じる",
      empty: "なし", grants: "権限", read: "表示",
      write: "変更", ops: "保守", loading: "読み込み中…",
      failed: "失敗",
      confirmInstall: "このプラグインをインストールしますか？宣言ツール：",
      confirmUpdate: "このプラグインを更新しますか？宣言ツール：",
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
      ui: "UI 操作", granted: "付与済み", notGranted: "未付与",
      readDesc: "ノートと添付を読む", writeDesc: "ノートを作成・編集",
      opsDesc: "バックアップ・整理・診断", uiDesc: "代わりにタップと入力",
      runStatus: "実行状態", permNote: "四層は AI とプラグインのみを制限し、アプリ権限は設定にあります。", relay: "Relay ペアリング",
      relayPaired: "ペアリング済み",
      relayUnpaired: "未ペアリング",
      relayUnavailable: "Web では未対応",
      pair: "ペアリング", unpair: "解除",
      confirmRemove:
        "このプラグインを削除し、隔離データを消去しますか？",
      opDone: "実行済み", opUnavailable: "Web では利用不可",
      opFailed: "実行失敗", opQueued: "ホスト実行待ち",
      confirmDeletePermanent:
        "このノートを完全に削除しますか？取り消せません。",
      uiDrive: "UI 駆動宣言：" },
    "ko-KR": { title: "Moment 확장", store: "플러그인 스토어",
      installed: "설치됨", install: "설치", run: "실행",
      remove: "제거", close: "닫기", empty: "없음",
      grants: "권한", read: "보기", write: "수정",
      ops: "유지", loading: "로딩 중…", failed: "실패",
      confirmInstall: "이 플러그인을 설치할까요? 선언 도구:",
      confirmUpdate: "이 플러그인을 업데이트할까요? 선언 도구:",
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
      ui: "UI 조작", granted: "부여됨", notGranted: "부여 안 됨",
      readDesc: "노트와 첨부 읽기", writeDesc: "노트 생성과 편집",
      opsDesc: "백업, 정리와 진단", uiDesc: "대신 탭하고 입력",
      runStatus: "실행 상태", permNote: "네 단계는 AI와 플러그인만 제한하며, 앱 권한은 설정에 있습니다.", relay: "Relay 페어링",
      relayPaired: "페어링됨", relayUnpaired: "페어링 안 됨",
      relayUnavailable: "Web에서는 아직 지원 안 함",
      pair: "페어링", unpair: "페어링 해제",
      confirmRemove:
        "이 플러그인을 제거하고 격리 데이터를 지울까요?",
      opDone: "실행됨", opUnavailable: "Web에서 사용할 수 없음",
      opFailed: "실행 실패", opQueued: "호스트 실행 대기 중",
      confirmDeletePermanent:
        "이 노트를 영구 삭제할까요? 되돌릴 수 없습니다.",
      uiDrive: "UI 구동 선언: " },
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
  // semver 只认 MAJOR.MINOR.PATCH 数字三段；
  // 非法回 null（条目整条忽略、不猜测比较）。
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

  function openPanel(opts) {
    const t = STR[opts.lang] || STR["zh-CN"];
    // 索引展示名/说明按当前语言取文，回落 zh-CN
    // 再回落 name/description（与 iOS 宿主同链）。
    const locName = (p) => (p && p.nameI18n
      && (p.nameI18n[opts.lang] || p.nameI18n["zh-CN"]))
      || (p && p.name) || "";
    const locDesc = (p) => (p && p.descriptionI18n
      && (p.descriptionI18n[opts.lang]
        || p.descriptionI18n["zh-CN"]))
      || (p && p.description) || "";
    let plugins = load(LS_PLUGINS, {});
    let grants = Object.assign(
      { read: true, write: false, ops: false, ui: false },
      load(LS_GRANTS, {}));
    grants.read = true;
    let updates = {}; // id -> 索引条目（版本高于已装）
    let busy = false;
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
      // 声明拒绝逐项点名（未知/测试专用工具清单）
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
    root.innerHTML = `<div style="background:var(--primary-bg,#fff);
      color:var(--text-main,#111);width:min(var(--sheet-cap,600px),100%);
      max-height:88vh;overflow:auto;border-radius:24px 24px 0 0;
      padding:20px;box-sizing:border-box">
      <div style="display:flex;justify-content:space-between;
        align-items:center">
        <strong style="font-size:17px">${esc(t.title)}</strong>
        <button data-act="close">${esc(t.close)}</button></div>
      <div data-role="grants" data-safety="moment.safety.config" style="margin:12px 0"></div>
      <div style="font-weight:600;margin:12px 0 4px">${esc(t.runStatus)}</div>
      <div data-role="relay" style="margin:4px 0 12px"></div>
      <div style="display:flex;gap:8px">
        <button data-tab="store">${esc(t.store)}</button>
        <button data-tab="installed">${esc(t.installed)}</button>
      </div>
      <div style="display:flex;gap:8px;margin-top:12px">
        <input data-role="link-url" type="url" inputmode="url"
          placeholder="${esc(t.linkPlaceholder)}"
          style="flex:1;min-width:0">
        <button data-act="link-install"
          data-safety="moment.safety.install">
          ${esc(t.linkInstall)}</button>
        <button data-act="file-import"
          data-safety="moment.safety.install">
          ${esc(t.fileImport)}</button>
        <input data-role="file-input" type="file"
          accept=".mplugin,.js" style="display:none">
      </div>
      <div data-role="list" style="margin-top:12px">
        ${esc(t.loading)}</div>
      <pre data-role="result" style="white-space:pre-wrap;
        font-size:12px"></pre></div>`;
    document.body.appendChild(root);
    const listEl = root.querySelector("[data-role=list]");
    const resultEl = root.querySelector("[data-role=result]");
    const grantsEl = root.querySelector("[data-role=grants]");
    const relayEl = root.querySelector("[data-role=relay]");
    const showResult = (v) => {
      resultEl.textContent = t.result + "\n"
        + (typeof v === "string" ? v
          : JSON.stringify(v, null, 2));
    };
    // 同一时刻只跑一条安装/更新/检查链，防双击竞态。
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
    // HTTPS 下载 + 256KB 流式截断：超限即取消
    // 读取整单拒绝，不下完整包再判。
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
    // 共用校验链：sha 对账→解析→验签→声明→
    // 条目一致→只升不降→用户确认→落盘。
    // 回 manifest；用户取消回 null；失败抛带码错。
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
      // 同 id 换公钥按新插件全量确认，不沿用旧授权口径
      const keyChanged = existing
        && existing.manifest.publicKey !== m.publicKey;
      const head = o.isUpdate && !keyChanged
        ? t.confirmUpdate : t.confirmInstall;
      const uiLine = (m.uiDrive || []).length
        ? "\n" + t.uiDrive + m.uiDrive.join(", ") : "";
      if (!confirm(head + "\n" + m.name + " " + m.version
          + " · " + m.author + "\n"
          + m.tools.join(", ") + uiLine + "\n"
          + t.source + o.sourceLabel)) return null;
      // 索引展示字段随安装落盘供已安装段取文；
      // 非商店安装保留既有展示，无则回落空。
      const display = o.entry ? {
        name: o.entry.name,
        description: o.entry.description,
        nameI18n: o.entry.nameI18n,
        descriptionI18n: o.entry.descriptionI18n,
      } : (existing && existing.display) || null;
      plugins[m.id] = { manifest: m, source, display };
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
      // #sha256=<64 hex> 片段对账（可选，带了必验）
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
    // 拉商店索引：格式版本须 1；坏条目（非 semver/
    // 非 https/sha 形制不对）整条忽略并记行。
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
    // 更新判定：索引版 semver 高于已装才可更新；
    // 等于/低于不提示（索引回滚不触发降级）。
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
    function renderGrants() {
      grantsEl.innerHTML =
        `<div style="font-weight:600;margin-bottom:8px">`
        + `${esc(t.grants)}</div>`
        + `<div data-role="cap-grid" style="display:grid;`
        + `grid-template-columns:1fr 1fr;gap:10px">`
        + ["read", "write", "ops", "ui"].map((layer) =>
          `<label style="display:block;padding:12px;`
          + `border-radius:16px;background:var(--glass-content-bg,rgba(127,127,127,.12));`
          + `cursor:${layer === "read" ? "default" : "pointer"}">`
          + `<span style="display:flex;align-items:center;gap:8px">`
          + capSvg(layer)
          + `<strong>${esc(t[layer])}</strong>`
          + `<span style="margin-left:auto;font-size:12px;`
          + `color:${grants[layer]
              ? "var(--color-success,#34c759)"
              : "var(--text-secondary,#888)"}">`
          + `${esc(grants[layer] ? t.granted : t.notGranted)}</span>`
          + `</span>`
          + `<span style="display:block;margin-top:6px;`
          + `font-size:12px;opacity:.75">`
          + `${esc(t[layer + "Desc"])}</span>`
          + `<input type="checkbox" data-grant="${layer}"`
          + ` style="margin-top:8px"`
          + ` ${grants[layer] ? "checked" : ""}`
          + ` ${layer === "read" ? "disabled" : ""}>`
          + `</label>`).join("")
        + `</div>`
        + `<div style="margin-top:8px;font-size:12px;opacity:.75">`
        + `${esc(t.permNote)}</div>`;
      grantsEl.querySelectorAll("[data-grant]")
        .forEach((el) => el.onchange = () => {
          grants[el.dataset.grant] = el.checked;
          save(LS_GRANTS, grants);
          renderGrants();
        });
    }
    // relay 配对入口预留：opts.relay 由主线注入
    // （{paired/connected, deviceName/deviceId,
    // onPair, onUnpair}）时呈现状态与动作；未
    // 注入如实呈现未接入、按钮禁用，不假入口。
    function renderRelay() {
      const relay = opts.relay || null;
      if (!relay) {
        relayEl.innerHTML = `<span>${esc(t.relay)}</span> `
          + `<span style="opacity:.65;margin-left:10px">`
          + `${esc(t.relayUnavailable)}</span> `
          + `<button disabled data-safety="moment.safety.pairing" style="margin-left:10px">`
          + `${esc(t.pair)}</button>`;
        return;
      }
      const paired = !!(relay.paired || relay.connected);
      const device = relay.deviceName || relay.deviceId || "";
      const act = paired ? relay.onUnpair : relay.onPair;
      relayEl.innerHTML = `<span>${esc(t.relay)}</span> `
        + `<span style="opacity:.65;margin-left:10px">`
        + `${esc(paired ? t.relayPaired : t.relayUnpaired)}`
        + `${device ? " · " + esc(device) : ""}</span> `
        + `<button data-act="relay-toggle" `
        + `data-safety="${paired
            ? "moment.safety.revoke"
            : "moment.safety.pairing"}" `
        + `${act ? "" : "disabled"} style="margin-left:10px">`
        + `${esc(paired ? t.unpair : t.pair)}</button>`;
      const btn = relayEl.querySelector(
        "[data-act=relay-toggle]");
      if (btn && act) btn.onclick = async () => {
        btn.disabled = true;
        try {
          await act();
          log("plugin relay " + (paired ? "unpair" : "pair")
            + " ok src=plugin-panel");
        } catch (ex) {
          log("plugin relay toggle failed "
            + (ex.code || ex.message || ex)
            + " src=plugin-panel");
          showResult(errText(ex));
        }
        renderRelay();
      };
    }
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
      const queue = load("moment_web_plugin_queue_v1", null);
      if (Array.isArray(queue)) {
        const kept = queue.filter((e) => !(e
          && (e.owner === id || e.pluginId === id)));
        if (kept.length !== queue.length) {
          cleared += queue.length - kept.length;
          save("moment_web_plugin_queue_v1", kept);
        }
      }
      return cleared;
    }
    // 新 ops 执行面：memos 类 op 原样转发
    // opts.onApply（Rust 落盘）；settings 写有
    // onApply 时转发 Rust 真源执行、无则写
    // localStorage 真源键（下次启动生效，如实
    // 标注）；delete_permanent 须用户确认且仅
    // 限已软删篇，待删篇保留在 memos 内转发
    // Rust 定删漏斗摘行（不经整表替换绕漏斗）；
    // editor 导航经 opts.onNavigate、backup
    // 恢复经 opts.onRestoreSnapshot（快照须在
    // snapshot.backupSnapshots 在册），未注入
    // 如实呈现不可用；rescue_clear_caches 真
    // 清 Cache Storage，其余 rescue/ops 动作
    // Web 无此机制如实呈现。转发 ops 同时供
    // Rust 记 Diag 决策行。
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
    function row(name, desc, meta, buttons) {
      return `<div style="padding:12px 0;border-bottom:
        .5px solid rgba(128,128,128,.3)">
        <div style="font-weight:600">${esc(name)}</div>
        <div style="font-size:13px;opacity:.75">
          ${esc(desc)}</div>
        <div style="font-size:12px;opacity:.6">${esc(meta)}</div>
        <div style="margin-top:8px;display:flex;gap:8px">
          ${buttons}</div></div>`;
    }
    function wireUpdateButtons(scope) {
      scope.querySelectorAll("[data-update]")
        .forEach((el) => el.onclick = () =>
          guarded("update", async () => {
            const entry = updates[el.dataset.update];
            if (!entry) return;
            const m = await updateFromEntry(entry);
            if (m) {
              renderInstalled();
              showResult(t.updatedOk + " " + m.name
                + " " + m.version);
            }
          }));
    }
    async function renderStore() {
      listEl.textContent = t.loading;
      try {
        const entries = await fetchIndex();
        refreshUpdates(entries);
        listEl.innerHTML = entries.map((p) => {
          const btn = updates[p.id]
            ? `<button data-update="${esc(p.id)}"
                data-safety="moment.safety.install">
                ${esc(t.update)} ${esc(p.version)}</button>`
            : plugins[p.id]
              ? `<button disabled>${esc(t.installed)}
                  ${esc(plugins[p.id].manifest.version)}</button>`
              : `<button data-install="${esc(p.id)}"
                  data-safety="moment.safety.install">
                  ${esc(t.install)}</button>`;
          return row(locName(p), locDesc(p),
            `${p.version} · ${p.author}`, btn);
        }).join("") || esc(t.empty);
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
                renderInstalled();
                showResult(t.installedOk + " " + m.name
                  + " " + m.version);
              }
            }));
        wireUpdateButtons(listEl);
      } catch (ex) {
        listEl.textContent = errText(ex);
      }
    }
    function renderInstalled() {
      const ids = Object.keys(plugins);
      const head = `<div style="display:flex;
        justify-content:flex-end">
        <button data-act="check-updates">
          ${esc(t.checkUpdates)}</button></div>`;
      listEl.innerHTML = head + (ids.length ? ids.map((id) => {
        const m = plugins[id].manifest;
        const up = updates[id];
        const badge = up
          ? `<span data-role="update-badge"
              style="font-size:12px;align-self:center">
              ${esc(t.updateAvailable)} ${esc(up.version)}</span>`
          : "";
        const disp = plugins[id].display;
        return row(disp ? locName(disp) : m.name,
          disp ? locDesc(disp) : "",
          `${m.version} · ${m.author}`,
          `<button data-run="${esc(id)}">${esc(t.run)}</button>
           ${up ? `<button data-update="${esc(id)}"
             data-safety="moment.safety.install">
             ${esc(t.update)}</button>` : ""}${badge}
           <button data-remove="${esc(id)}"
             data-safety="moment.safety.install">
             ${esc(t.remove)}</button>`);
      }).join("") : esc(t.empty));
      listEl.querySelector("[data-act=check-updates]")
        .onclick = () => guarded("check-updates", async () => {
          refreshUpdates(await fetchIndex());
          renderInstalled();
          const n = Object.keys(updates).length;
          showResult(n
            ? Object.values(updates).map((p) =>
                t.updateAvailable + " " + locName(p)
                + " " + p.version).join("\n")
            : t.upToDate);
        });
      wireUpdateButtons(listEl);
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
        .forEach((el) => el.onclick = async () => {
          const rec = plugins[el.dataset.run];
          try {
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
                onCall: (tool) => opts.onLog && opts.onLog(
                  "plugin:" + rec.manifest.id
                  + " call " + tool),
                // 主线注入回调接 host hook 面：
                // editor 导航/backup 恢复/ui 驱动/
                // rescue 动作，未注入 host 如实回
                // nav_unavailable 等错误码。
                editorNav: opts.onNavigate
                  ? (action, args) => opts.onNavigate(
                      args && args.memoId,
                      { op: action, ...args })
                  : undefined,
                backupRestore: opts.onRestoreSnapshot
                  || undefined,
                uiDrive: opts.onUiDrive || undefined,
                rescueClearCaches:
                  opts.onRescueClearCaches || undefined,
                rescueOpenReadonly:
                  opts.onRescueOpenReadonly || undefined,
              });
            const side = await processSideOps(out);
            if ((rec.manifest.uiDrive || []).length
                && !grants.ui) {
              log("plugin:" + rec.manifest.id
                + " uiDrive declared but ui not granted");
              side.notes.push("uiDrive: "
                + t.opUnavailable);
            }
            if (side.forward.length && opts.onApply)
              await opts.onApply(side.memos, side.forward);
            else if (opts.onApply && JSON.stringify(
                side.memos) !== JSON.stringify(
                (opts.snapshot || {}).memos || []))
              await opts.onApply(side.memos, []);
            else if (!opts.onApply && (side.forward.length
                || JSON.stringify(side.memos)
                  !== JSON.stringify(
                    (opts.snapshot || {}).memos || [])))
              side.notes.push("apply: "
                + t.opUnavailable);
            showResult(out.result);
            if (side.notes.length)
              resultEl.textContent += "\n"
                + side.notes.join("\n");
          } catch (ex) {
            showResult(errText(ex));
          }
        });
    }
    root.querySelector("[data-act=link-install]").onclick =
      () => guarded("link", async () => {
        const input = root.querySelector("[data-role=link-url]");
        const m = await installFromLink(input.value);
        if (m) {
          input.value = "";
          renderInstalled();
          showResult(t.installedOk + " " + m.name
            + " " + m.version);
        }
      });
    const fileInput =
      root.querySelector("[data-role=file-input]");
    root.querySelector("[data-act=file-import]").onclick =
      () => fileInput.click();
    fileInput.onchange = () => {
      const file = fileInput.files && fileInput.files[0];
      fileInput.value = "";
      if (!file) return;
      guarded("file", async () => {
        const m = await installFromFile(file);
        if (m) {
          renderInstalled();
          showResult(t.installedOk + " " + m.name
            + " " + m.version);
        }
      });
    };
    root.querySelector("[data-act=close]").onclick =
      () => { root.remove(); opts.onClose && opts.onClose(); };
    root.querySelectorAll("[data-tab]").forEach((el) =>
      el.onclick = () => el.dataset.tab === "store"
        ? renderStore() : renderInstalled());
    renderGrants();
    renderRelay();
    renderInstalled();
    // 离线队列排空闭环：开面板即排空 pending
    // （owner 绑已装插件、执行前重核声明∩当前
    // 授权、破坏性 fresh confirm、参数封存解
    // 封全在 host.drainQueue）；结果 ops/memos
    // 与手动运行同路回宿主落盘。无 pending 时
    // drainQueue 零副作用快回。
    (async () => {
      try {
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
          if (side.forward.length && opts.onApply)
            await opts.onApply(side.memos, side.forward);
          else if (opts.onApply && JSON.stringify(
              side.memos) !== JSON.stringify(
              (opts.snapshot || {}).memos || []))
            await opts.onApply(side.memos, []);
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
  global.MomentPluginPanel = { openPanel };
})(window);
