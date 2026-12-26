/* moment-plugin
{"id":"app.moment.official.backup-audit","name":"备份核对","version":"1.1.0","apiVersion":"1.0","tools":["notes_list","export_note","app_state"],"author":"Moment 官方","publicKey":"AifXeeWT1h3pLxvxniojSbKWOI/pU+zQU5aVsCBJox0=","signature":"OP13sSarIZtDxiEoxqxNSD2H29uoBS3waGNhrU2cNxri1qv4e+sKhZf8xvAvwksOMeiBByJJ5579mr0k6Nb5Aw==","icon":{"symbol":"externaldrive.badge.checkmark","tint":"ops"}}
*/
// 官方运维插件：只读核对导出完整性与恢复
// 点。最近 30 篇逐篇导出 Markdown 核非空/
// 字节/缺失附件（超限单列不冒充通过）；
// 含已删清单对账回收站恢复点数与待删集，
// 库哈希在位才记 restoreReady。工具面无备
// 份文件清单，此核对不冒充备份文件校验。
(function () {
  var app = moment.call("app_state", {});
  var active = moment.call("notes_list", { limit: 30 });
  var all = moment.call("notes_list",
    { limit: 1, includeDeleted: true });
  var checked = 0, empty = 0, oversize = 0;
  var missing = 0, totalBytes = 0, failed = [];
  active.items.forEach(function (item) {
    var out;
    try {
      out = moment.call("export_note",
        { id: item.id, format: "md" });
    } catch (e) {
      if (e.code === "plugin_result_too_large"
          || e.code === "export_too_large") {
        oversize++;
      } else {
        failed.push(item.id + ":" + (e.code || e));
      }
      return;
    }
    checked++;
    totalBytes += out.bytes || 0;
    missing += (out.missingFiles || []).length;
    if (!out.content
        || out.content.trim().length === 0) {
      empty++;
      failed.push(item.id + ":empty_export");
    }
  });
  var recyclePoints = Math.max(0,
    (all.total || 0) - (active.total || 0));
  var report = {
    exportChecked: checked, exportEmpty: empty,
    exportOversize: oversize,
    missingFiles: missing, totalBytes: totalBytes,
    failed: failed,
    activeTotal: active.total,
    memoCount: app.memoCount,
    countMatches: app.memoCount === active.total,
    recycleRestorePoints: recyclePoints,
    pendingDeletionCount: app.pendingDeletionCount,
    libraryHashPresent: !!app.libraryHash,
    restoreReady: !!app.libraryHash && app.dbOpen
      && !app.loadFailed && failed.length === 0
  };
  moment.log("backup-audit checked=" + checked
    + " failed=" + failed.length
    + " recycle=" + recyclePoints
    + " restoreReady=" + report.restoreReady);
  return JSON.stringify(report);
})();
