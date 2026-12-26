// Moment Web 插件商店/已安装最小面（首波）：
// 索引拉取→下载→sha256 对账→Ed25519 验签→
// 声明校验→用户确认安装；已安装运行/卸载；
// 授权三层勾选（查看恒授，修改/维护默认不授，
// 与配对勾选同义，插件权限跟随授权）。
(function (global) {
  "use strict";
  const H = global.MomentPluginHost;
  const INDEX_URL = "https://raw.githubusercontent.com/"
    + "Overtrees/Moment/main/bridge/plugins/index.json";
  const LS_PLUGINS = "moment_web_plugins_v1";
  const LS_GRANTS = "moment_web_plugin_grants_v1";
  const STR = {
    "zh-CN": { title: "Moment 扩展", store: "插件商店",
      installed: "已安装", install: "安装", run: "运行",
      remove: "卸载", close: "关闭", empty: "暂无",
      grants: "授权", read: "查看", write: "修改",
      ops: "维护", loading: "加载中…", failed: "失败",
      confirmInstall: "安装此插件？声明工具：",
      result: "运行结果" },
    "zh-TW": { title: "Moment 擴充", store: "外掛商店",
      installed: "已安裝", install: "安裝", run: "執行",
      remove: "移除", close: "關閉", empty: "暫無",
      grants: "授權", read: "查看", write: "修改",
      ops: "維護", loading: "載入中…", failed: "失敗",
      confirmInstall: "安裝此外掛？宣告工具：",
      result: "執行結果" },
    "en-US": { title: "Moment Extensions",
      store: "Plugin store", installed: "Installed",
      install: "Install", run: "Run", remove: "Remove",
      close: "Close", empty: "None", grants: "Permissions",
      read: "View", write: "Modify", ops: "Maintain",
      loading: "Loading…", failed: "Failed",
      confirmInstall: "Install this plugin? Declared tools:",
      result: "Result" },
    "ja-JP": { title: "Moment 拡張", store: "プラグインストア",
      installed: "インストール済み", install: "インストール",
      run: "実行", remove: "削除", close: "閉じる",
      empty: "なし", grants: "権限", read: "表示",
      write: "変更", ops: "保守", loading: "読み込み中…",
      failed: "失敗",
      confirmInstall: "このプラグインをインストールしますか？宣言ツール：",
      result: "実行結果" },
    "ko-KR": { title: "Moment 확장", store: "플러그인 스토어",
      installed: "설치됨", install: "설치", run: "실행",
      remove: "제거", close: "닫기", empty: "없음",
      grants: "권한", read: "보기", write: "수정",
      ops: "유지", loading: "로딩 중…", failed: "실패",
      confirmInstall: "이 플러그인을 설치할까요? 선언 도구:",
      result: "실행 결과" },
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

  function openPanel(opts) {
    const t = STR[opts.lang] || STR["zh-CN"];
    let plugins = load(LS_PLUGINS, {});
    let grants = Object.assign(
      { read: true, write: false, ops: false },
      load(LS_GRANTS, {}));
    grants.read = true;
    document.getElementById("mn-plugin-panel")?.remove();
    const root = document.createElement("div");
    root.id = "mn-plugin-panel";
    root.setAttribute("role", "dialog");
    root.style.cssText = "position:fixed;inset:0;z-index:7000;"
      + "background:rgba(0,0,0,.35);display:flex;"
      + "align-items:flex-end;justify-content:center";
    root.innerHTML = `<div style="background:var(--primary-bg,#fff);
      color:var(--text-main,#111);width:min(640px,100%);
      max-height:88vh;overflow:auto;border-radius:24px 24px 0 0;
      padding:20px;box-sizing:border-box">
      <div style="display:flex;justify-content:space-between;
        align-items:center">
        <strong style="font-size:17px">${esc(t.title)}</strong>
        <button data-act="close">${esc(t.close)}</button></div>
      <div data-role="grants" style="margin:12px 0"></div>
      <div style="display:flex;gap:8px">
        <button data-tab="store">${esc(t.store)}</button>
        <button data-tab="installed">${esc(t.installed)}</button>
      </div>
      <div data-role="list" style="margin-top:12px">
        ${esc(t.loading)}</div>
      <pre data-role="result" style="white-space:pre-wrap;
        font-size:12px"></pre></div>`;
    document.body.appendChild(root);
    const listEl = root.querySelector("[data-role=list]");
    const resultEl = root.querySelector("[data-role=result]");
    const grantsEl = root.querySelector("[data-role=grants]");
    const showResult = (v) => {
      resultEl.textContent = t.result + "\n"
        + (typeof v === "string" ? v
          : JSON.stringify(v, null, 2));
    };
    function renderGrants() {
      grantsEl.innerHTML = `<span>${esc(t.grants)}</span> `
        + ["read", "write", "ops"].map((layer) =>
          `<label style="margin-left:10px">
            <input type="checkbox" data-grant="${layer}"
              ${grants[layer] ? "checked" : ""}
              ${layer === "read" ? "disabled" : ""}>
            ${esc(t[layer])}</label>`).join("");
      grantsEl.querySelectorAll("[data-grant]")
        .forEach((el) => el.onchange = () => {
          grants[el.dataset.grant] = el.checked;
          save(LS_GRANTS, grants);
        });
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
    async function renderStore() {
      listEl.textContent = t.loading;
      try {
        const index = await (await fetch(INDEX_URL)).json();
        listEl.innerHTML = (index.plugins || []).map((p) =>
          row(p.name, p.description,
            `${p.version} · ${p.author}`,
            `<button data-install="${esc(p.id)}">
              ${esc(t.install)}</button>`)).join("")
          || esc(t.empty);
        listEl.querySelectorAll("[data-install]")
          .forEach((el) => el.onclick = async () => {
            const entry = index.plugins.find(
              (p) => p.id === el.dataset.install);
            try {
              const source = await (await fetch(entry.url)).text();
              const sha = await H.sha256Hex(
                new TextEncoder().encode(source));
              if (sha !== entry.sha256)
                throw Object.assign(new Error("sha256"),
                  { code: "plugin_sha_mismatch" });
              const pkg = H.parsePackage(source);
              await H.verifyPackage(pkg);
              H.declarationCheck(pkg.manifest);
              if (!confirm(t.confirmInstall + "\n"
                  + pkg.manifest.tools.join(", "))) return;
              plugins[pkg.manifest.id] =
                { manifest: pkg.manifest, source };
              save(LS_PLUGINS, plugins);
              renderInstalled();
            } catch (ex) {
              showResult(t.failed + ": "
                + (ex.code || ex.message || ex));
            }
          });
      } catch (ex) {
        listEl.textContent = t.failed + ": "
          + (ex.message || ex);
      }
    }
    function renderInstalled() {
      const ids = Object.keys(plugins);
      listEl.innerHTML = ids.length ? ids.map((id) => {
        const m = plugins[id].manifest;
        return row(m.name, m.tools.join(", "),
          `${m.version} · ${m.author}`,
          `<button data-run="${esc(id)}">${esc(t.run)}</button>
           <button data-remove="${esc(id)}">
             ${esc(t.remove)}</button>`);
      }).join("") : esc(t.empty);
      listEl.querySelectorAll("[data-remove]")
        .forEach((el) => el.onclick = () => {
          delete plugins[el.dataset.remove];
          save(LS_PLUGINS, plugins);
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
              });
            if (out.ops.length)
              await opts.onApply(out.memos, out.ops);
            showResult(out.result);
          } catch (ex) {
            showResult(t.failed + ": "
              + (ex.code || ex.message || ex));
          }
        });
    }
    root.querySelector("[data-act=close]").onclick =
      () => { root.remove(); opts.onClose && opts.onClose(); };
    root.querySelectorAll("[data-tab]").forEach((el) =>
      el.onclick = () => el.dataset.tab === "store"
        ? renderStore() : renderInstalled());
    renderGrants();
    renderInstalled();
    return root;
  }
  global.MomentPluginPanel = { openPanel };
})(window);
