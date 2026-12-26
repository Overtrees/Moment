/* moment-plugin
{"id":"app.moment.official.wikilink-suggest","name":"双链补全建议","version":"1.0.0","apiVersion":"1.0","tools":["notes_list","notes_get"],"author":"Moment 官方","publicKey":"wTVqW77CKV4iov89VmYXZm1md8sJqloUycQP4/3lfn0=","signature":"hQJHKdPTf0KA/ImjTJtrsOZNZdtdS2dMp/20BpPS+0/U/o8I0PvXCazEoYfV9C9oOdbSqDhvJ79Xd+LVyXF0AA==","icon":{"symbol":"link","tint":"create"}}
*/
// 官方创作插件：双链补全建议。标题集（长度
// ≥2）与抽样 50 篇正文对账，提及他篇标题且
// 未写 [[标题]] 者列建议配对，只读不改原文。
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
  var titles = r.items.filter(function (it) {
    return (it.title || "").trim().length >= 2;
  });
  var suggestions = [], sampled = 0;
  r.items.slice(0, 50).forEach(function (it) {
    var doc;
    try {
      doc = moment.call("notes_get", { id: it.id, maxBlocks: 100 });
    } catch (e) { return; }
    sampled++;
    var text = (doc.blocks || []).map(function (b) {
      return b.text || "";
    }).join("\n");
    titles.forEach(function (t) {
      if (t.id === it.id) return;
      var title = t.title.trim();
      if (text.indexOf(title) >= 0
          && text.indexOf("[[" + title + "]]") < 0
          && suggestions.length < 50) {
        suggestions.push({ fromId: it.id,
          fromTitle: it.title || "", toId: t.id,
          toTitle: title });
      }
    });
  });
  var report = { scanned: r.items.length, sampled: sampled,
    truncated: r.truncated || r.items.length > 50,
    suggestions: suggestions,
    suggestionCount: suggestions.length };
  moment.log("wikilink-suggest sampled=" + sampled
    + " suggestions=" + suggestions.length);
  return JSON.stringify(report);
})();
