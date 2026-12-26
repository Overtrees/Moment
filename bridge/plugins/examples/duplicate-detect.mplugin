/* moment-plugin
{"id":"app.moment.official.duplicate-detect","name":"重复笔记检测","version":"1.0.0","apiVersion":"1.0","tools":["notes_list"],"author":"Moment 官方","publicKey":"wTVqW77CKV4iov89VmYXZm1md8sJqloUycQP4/3lfn0=","signature":"lqR5BW6bFC5wMCCYAu5PX3suOq5ljn39lUAb9IUkxVvAsbJVpEluQ51AWCMcABnYBzUTBa71kxlUliWDGz9WCg==","icon":{"symbol":"doc.on.doc","tint":"ops"}}
*/
// 官方运维插件：重复笔记检测。docHash 相同
// 为内容全同强重复；标题+摘要归一相同为疑似
// 重复。只读报告并建议保留更新时间最新者，
// 不自动删除（删除走空笔记清理同类确认面）。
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
  var r = scanAll(false);
  function norm(s) {
    return (s || "").toLowerCase().replace(/\s+/g, " ").trim();
  }
  var byHash = {}, byTitle = {};
  r.items.forEach(function (it) {
    if (it.docHash) {
      (byHash[it.docHash] = byHash[it.docHash] || []).push(it);
    }
    var key = norm(it.title) + "|" + norm(it.snippet);
    if (norm(it.title) || norm(it.snippet)) {
      (byTitle[key] = byTitle[key] || []).push(it);
    }
  });
  function groups(map, kind) {
    var out = [];
    Object.keys(map).forEach(function (k) {
      var g = map[k];
      if (g.length < 2) return;
      var sorted = g.slice().sort(function (a, b) {
        return (b.updatedAt || 0) - (a.updatedAt || 0);
      });
      out.push({ kind: kind, title: sorted[0].title || "",
        keepId: sorted[0].id,
        duplicateIds: sorted.slice(1).map(function (x) { return x.id; }),
        count: g.length });
    });
    return out;
  }
  var exact = groups(byHash, "exact");
  var exactIds = {};
  exact.forEach(function (g) {
    exactIds[g.keepId] = true;
    g.duplicateIds.forEach(function (id) { exactIds[id] = true; });
  });
  var similar = groups(byTitle, "similar").filter(function (g) {
    return !exactIds[g.keepId];
  });
  var report = { scanned: r.items.length, truncated: r.truncated,
    exactGroups: exact, similarGroups: similar,
    exactGroupCount: exact.length,
    similarGroupCount: similar.length };
  moment.log("duplicate-detect scanned=" + r.items.length
    + " exact=" + exact.length + " similar=" + similar.length);
  return JSON.stringify(report);
})();
