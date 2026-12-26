/* moment-plugin
{"id":"app.moment.official.recycle-expiry-reminder","name":"回收站到期提醒","version":"1.0.0","apiVersion":"1.0","tools":["notes_list"],"author":"Moment 官方","publicKey":"wTVqW77CKV4iov89VmYXZm1md8sJqloUycQP4/3lfn0=","signature":"Qim1WSc64DP7M/4UHvD+IChVA3C1TmCA0vdL7/jKKWR8K88DM9CHschv+XhCZ3fAaQfVzjgMwbhZxO+n8fenBg==","icon":{"symbol":"clock.arrow.circlepath","tint":"ops"}}
*/
// 官方运维插件：回收站到期提醒。自动清理
// 阈值 30 天（PendingDeletionCore 登记值），
// 列剩余不足 7 天与已逾期者，只读不恢复不删。
(function () {
  function scanAll(includeDeleted) {
    var cursor = null, items = [];
    for (var p = 0; p < 10; p++) {
      var args = { limit: 100 };
      if (cursor) args.cursor = cursor;
      if (includeDeleted) args.includeDeleted = true;
      var page = moment.call("notes_list", args);
      (page.items || []).forEach(function (it) { items.push(it); });
      cursor = page.nextCursor || null;
      if (!cursor) break;
    }
    return { items: items, truncated: !!cursor };
  }
  var DAY = 86400000, LIMIT = 30 * DAY, now = Date.now();
  var r = scanAll(true);
  var soon = [], overdue = [], inTrash = 0;
  r.items.forEach(function (it) {
    if (!it.deletedAt) return;
    inTrash++;
    var remain = LIMIT - (now - it.deletedAt);
    var row = { id: it.id, title: it.title || "",
      deletedAt: it.deletedAt,
      remainDays: Math.floor(remain / DAY) };
    if (remain <= 0) overdue.push(row);
    else if (remain <= 7 * DAY) soon.push(row);
  });
  soon.sort(function (a, b) { return a.remainDays - b.remainDays; });
  var report = { scanned: r.items.length, truncated: r.truncated,
    inTrash: inTrash, expiringSoon: soon, overdue: overdue,
    autopurgeDays: 30 };
  moment.log("recycle-expiry trash=" + inTrash
    + " soon=" + soon.length + " overdue=" + overdue.length);
  return JSON.stringify(report);
})();
