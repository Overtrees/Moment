/* moment-plugin
{"id":"app.moment.official.tag-audit","name":"标签审计","version":"1.1.0","apiVersion":"1.0","tools":["notes_list"],"author":"Moment 官方","publicKey":"AifXeeWT1h3pLxvxniojSbKWOI/pU+zQU5aVsCBJox0=","signature":"rBmg1enl5I0QuGlo7L6JXKkcUggy7HS76O2yWUT0nh0+m8RtJbtPfyUzQhdYswx/stLAI4T7fKxlcnYGiXDqAg==","icon":{"symbol":"chart.bar.doc.horizontal","tint":"ops"}}
*/
// 官方插件：分页扫描全部笔记（上限 1000 篇，
// 调用配额内），汇总标签分布、无标签篇数与
// 只出现一次的孤标签。只读单工具最小权限。
(function () {
  var cursor = null, scanned = 0, untagged = 0;
  var counts = {};
  for (var pageNo = 0; pageNo < 10; pageNo++) {
    var args = { limit: 100 };
    if (cursor) args.cursor = cursor;
    var page = moment.call("notes_list", args);
    page.items.forEach(function (item) {
      scanned++;
      var tags = item.tags || [];
      if (tags.length === 0) untagged++;
      tags.forEach(function (t) {
        counts[t] = (counts[t] || 0) + 1;
      });
    });
    cursor = page.nextCursor || null;
    if (!cursor) break;
  }
  var tags = Object.keys(counts).map(function (t) {
    return { tag: t, count: counts[t] };
  }).sort(function (a, b) { return b.count - a.count; });
  var report = {
    scanned: scanned, untagged: untagged,
    tagKinds: tags.length,
    singletonTags: tags.filter(function (x) {
      return x.count === 1;
    }).map(function (x) { return x.tag; }),
    topTags: tags.slice(0, 20),
    truncated: !!cursor
  };
  moment.log("tag-audit scanned=" + scanned
    + " untagged=" + untagged
    + " kinds=" + tags.length);
  return JSON.stringify(report);
})();
