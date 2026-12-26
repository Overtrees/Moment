/* moment-plugin
{"id":"app.moment.official.diag-linkage","name":"诊断联动","version":"1.1.0","apiVersion":"1.0","tools":["diag_stream_snapshot","bridge_status","app_state"],"author":"Moment 官方","publicKey":"AifXeeWT1h3pLxvxniojSbKWOI/pU+zQU5aVsCBJox0=","signature":"/L+7nXMOsWstivD+EzDZJFYyBEbGAveeIAMzqs6lvMDCT86oVBNZuUItpXoheawtsdyrSJbPuqbxTXDTQOD7CA==","icon":{"symbol":"waveform.path.ecg","tint":"diag"}}
*/
// 官方运维插件：诊断联动上报。取 diag.stream
// 聚合环快照（维护层授权才可读，诊断可能含
// 笔记标题/标识），异常计数+最近决策行附
// 版本/scope 态出报告，只读不写。丢弃账如
// 实单列，不冒充完整。
(function () {
  var snap = moment.call("diag_stream_snapshot",
    { limit: 100 });
  var bridge = moment.call("bridge_status", {});
  var app = moment.call("app_state", {});
  var counts = snap.anomalyCounts || {};
  var warnings = [];
  if ((counts.error || 0) > 0) {
    warnings.push("diag_errors:" + counts.error);
  }
  if ((counts.warn || 0) > 0) {
    warnings.push("diag_warns:" + counts.warn);
  }
  if ((snap.droppedDiag || 0) > 0) {
    warnings.push("diag_dropped:" + snap.droppedDiag);
  }
  var entries = snap.entries || [];
  var recent = entries.slice(-20).map(function (e) {
    return { ts: e.ts, level: e.level, text: e.text };
  });
  var anomalies = entries.filter(function (e) {
    return e.level === "warn" || e.level === "error";
  }).slice(-20).map(function (e) {
    return { ts: e.ts, level: e.level, text: e.text };
  });
  return {
    healthy: (counts.error || 0) === 0,
    warnings: warnings,
    appVersion: app.appVersion, build: app.build,
    scopes: bridge.scopes,
    anomalyCounts: {
      warn: counts.warn || 0,
      error: counts.error || 0
    },
    ringCount: snap.ringCount,
    ringCap: snap.ringCap,
    droppedDiag: snap.droppedDiag || 0,
    recentDecisionLines: recent,
    recentAnomalies: anomalies
  };
})()
