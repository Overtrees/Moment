/* moment-plugin
{"id":"app.moment.official.health-check","name":"健康检查","version":"1.1.0","apiVersion":"1.0","tools":["bridge_status","app_state","rescue_status","notes_list"],"author":"Moment 官方","publicKey":"AifXeeWT1h3pLxvxniojSbKWOI/pU+zQU5aVsCBJox0=","signature":"Acta8zK87vcKs44dv+tu81f77t6gQO/1TAKA7F02XeJYHS5U4O9f+hjKfdhup4Trj397HCQMZ+op0dmi+MCuDA==","icon":{"symbol":"stethoscope","tint":"diag"}}
*/
// 官方运维插件：汇总桥状态、启动模式、库
// 开启/加载、笔记计数对账、待删集、哨兵
// 连败与 Diag 量，只读不写。异常逐项点名
// 进 warnings，不冒充健康。
(function () {
  var bridge = moment.call("bridge_status", {});
  var app = moment.call("app_state", {});
  var rescue = moment.call("rescue_status", {});
  var list = moment.call("notes_list", { limit: 1 });
  var warnings = [];
  if (!bridge.enabled) warnings.push("bridge_disabled");
  if (!bridge.paired) warnings.push("bridge_unpaired");
  if (bridge.opsDisabled) warnings.push("ops_disabled");
  if (app.bootMode && app.bootMode.mode !== "normal") {
    warnings.push("boot_mode_" + app.bootMode.mode);
  }
  if (!app.dbOpen) warnings.push("db_not_open");
  if (!app.didLoad) warnings.push("library_not_loaded");
  if (app.loadFailed) warnings.push("load_failed");
  if (app.memoCount !== list.total) {
    warnings.push("memo_count_mismatch:"
      + app.memoCount + "!=" + list.total);
  }
  if ((app.pendingDeletionCount || 0) > 0) {
    warnings.push("pending_deletions:"
      + app.pendingDeletionCount);
  }
  if ((app.uitestFixtureOrphans || 0) > 0) {
    warnings.push("fixture_orphans:"
      + app.uitestFixtureOrphans);
  }
  var sentinel = rescue.sentinel || {};
  if ((sentinel.streak || 0) > 0) {
    warnings.push("sentinel_streak:" + sentinel.streak);
  }
  if (rescue.dbBytes === -1) {
    warnings.push("db_bytes_unknown");
  }
  if (rescue.readOnlyOpen) warnings.push("readonly_open");
  var report = {
    healthy: warnings.length === 0,
    warnings: warnings,
    appVersion: app.appVersion, build: app.build,
    bridge: {
      enabled: bridge.enabled,
      linkState: bridge.linkState,
      paired: bridge.paired, scopes: bridge.scopes,
      protocolVersion: bridge.protocolVersion
    },
    bootMode: app.bootMode, scene: app.scene,
    dbOpen: app.dbOpen, didLoad: app.didLoad,
    loadFailed: app.loadFailed,
    memoCount: app.memoCount, listTotal: list.total,
    pendingDeletionCount: app.pendingDeletionCount,
    dbBytes: rescue.dbBytes,
    sentinelStreak: sentinel.streak || 0,
    diagTodayCount: rescue.diagTodayCount,
    diagArchiveCount: rescue.diagArchiveCount,
    libraryHash: app.libraryHash
  };
  moment.log("health-check healthy=" + report.healthy
    + " warnings=" + warnings.join(","));
  return JSON.stringify(report);
})();
