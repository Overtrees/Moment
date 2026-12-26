/* moment-plugin
{"id":"app.moment.official.overdue-todos","name":"过期待办扫描","version":"1.0.0","apiVersion":"1.0","tools":["notes_list","notes_get"],"author":"Moment 官方","publicKey":"wTVqW77CKV4iov89VmYXZm1md8sJqloUycQP4/3lfn0=","signature":"w/12K1Uu42X+abgq256OgXJrGtl6sNCkC8eE0kjtJNpJPErwQBQC7Qtkz4V8grNMJNWlfMDgSdYB1dOntHv8Ag==","icon":{"symbol":"calendar.badge.exclamationmark","tint":"ops"}}
*/
// 官方运维插件：过期待办扫描。抽样 50 篇未
// 勾 todo，正文含 YYYY-MM-DD 且早于今日记
// 过期；无日期且笔记 14 天未更新记陈旧待办。
// 只读报告，不勾选不改原文。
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
  var today = new Date().toISOString().slice(0, 10);
  var staleCutoff = Date.now() - 14 * 86400000;
  var r = scanAll(false);
  var overdue = [], stale = [], sampled = 0, openCount = 0;
  r.items.slice(0, 50).forEach(function (it) {
    var doc;
    try {
      doc = moment.call("notes_get", { id: it.id, maxBlocks: 100 });
    } catch (e) { return; }
    sampled++;
    function check(text, checked) {
      if (checked || !(text || "").trim()) return;
      openCount++;
      var m = text.match(/(\d{4}-\d{2}-\d{2})/);
      if (m && m[1] < today) {
        overdue.push({ memoId: it.id, title: it.title || "",
          todo: text, due: m[1] });
      } else if (!m && (it.updatedAt || 0) < staleCutoff) {
        stale.push({ memoId: it.id, title: it.title || "",
          todo: text });
      }
    }
    (doc.blocks || []).forEach(function (b) {
      if (b.type === "todo") check(b.text, b.checked);
      (b.items || []).forEach(function (sub) {
        if (sub && typeof sub.text === "string") {
          check(sub.text, sub.checked);
        }
      });
    });
  });
  var report = { scanned: r.items.length, sampled: sampled,
    truncated: r.truncated || r.items.length > 50,
    openTodos: openCount,
    overdue: overdue.slice(0, 50), overdueCount: overdue.length,
    stale: stale.slice(0, 50), staleCount: stale.length };
  moment.log("overdue-todos sampled=" + sampled
    + " open=" + openCount + " overdue=" + overdue.length
    + " stale=" + stale.length);
  return JSON.stringify(report);
})();
