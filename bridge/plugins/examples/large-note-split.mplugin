/* moment-plugin
{"id":"app.moment.official.large-note-split","name":"大笔记拆分建议","version":"1.0.0","apiVersion":"1.0","tools":["notes_list","notes_get"],"author":"Moment 官方","publicKey":"wTVqW77CKV4iov89VmYXZm1md8sJqloUycQP4/3lfn0=","signature":"rOZZwiPPdyEVl/fOqEfBqgLm94C+VKtqdUyDJLL1iBfgLadGX+ItrGVO2fU63Gc90AX9gD7CK1R03MrqyIkGDA==","icon":{"symbol":"rectangle.split.2x1","tint":"ops"}}
*/
// 官方运维插件：大笔记拆分建议。块数降序取
// 前 5 篇（块数≥60 记大笔记），逐篇读块按
// 一级/二级标题列候选拆分点与段块数，只读。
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
  var big = r.items.slice().sort(function (a, b) {
    return (b.blockCount || 0) - (a.blockCount || 0);
  }).slice(0, 5);
  var out = [];
  big.forEach(function (it) {
    var row = { id: it.id, title: it.title || "",
      blockCount: it.blockCount || 0,
      isLarge: (it.blockCount || 0) >= 60, splitPoints: [] };
    try {
      var doc = moment.call("notes_get",
        { id: it.id, maxBlocks: 100 });
      var last = 0;
      (doc.blocks || []).forEach(function (b, i) {
        if (b.type === "heading" && i > 0
            && i - last >= 15) {
          row.splitPoints.push({ blockIndex: i,
            heading: b.text || "",
            segmentBlocks: i - last });
          last = i;
        }
      });
      row.sampledBlocks = (doc.blocks || []).length;
      row.moreBlocks = !!doc.nextBlockCursor;
    } catch (e) { row.error = String(e.code || e); }
    out.push(row);
  });
  var report = { scanned: r.items.length,
    truncated: r.truncated, largest: out };
  moment.log("large-note-split scanned=" + r.items.length
    + " top=" + (out.length ? out[0].blockCount : 0));
  return JSON.stringify(report);
})();
