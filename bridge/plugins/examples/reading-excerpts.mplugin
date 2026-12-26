/* moment-plugin
{"id":"app.moment.official.reading-excerpts","name":"读书摘录整理","version":"1.0.0","apiVersion":"1.0","tools":["notes_list","notes_get","notes_create"],"author":"Moment 官方","publicKey":"wTVqW77CKV4iov89VmYXZm1md8sJqloUycQP4/3lfn0=","signature":"AF7ZDO2lwO32A8wNBnQZUkg19BoQ7+8v8qIVQHmrbf2lFL06c/5EC0yNBhFLCh9NEfpvHZvkuT5c3foNNLQ+DQ==","icon":{"symbol":"text.book.closed","tint":"create"}}
*/
// 官方创作插件：读书摘录整理。扫标签含读书
// /摘录/reading 的笔记（抽 30 篇），收集引用
// 块汇成当日摘录篇，同日同题幂等不重建。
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
  var now = new Date();
  function pad(n) { return (n < 10 ? "0" : "") + n; }
  var day = now.getFullYear() + "-" + pad(now.getMonth() + 1)
    + "-" + pad(now.getDate());
  var title = "摘录整理 " + day;
  var r = scanAll(false);
  var found = null;
  r.items.forEach(function (it) {
    if (it.title === title) found = it;
  });
  if (found) {
    return { created: false, memoId: found.id, title: title };
  }
  var sources = r.items.filter(function (it) {
    return (it.tags || []).some(function (t) {
      return t.indexOf("读书") >= 0 || t.indexOf("摘录") >= 0
        || t.toLowerCase().indexOf("reading") >= 0;
    });
  }).slice(0, 30);
  var blocks = [{ type: "heading", text: title }];
  var quoteCount = 0;
  sources.forEach(function (it) {
    var doc;
    try {
      doc = moment.call("notes_get", { id: it.id, maxBlocks: 100 });
    } catch (e) { return; }
    var quotes = (doc.blocks || []).filter(function (b) {
      return b.type === "quote" && (b.text || "").trim();
    });
    if (!quotes.length) return;
    blocks.push({ type: "heading", text: it.title || "无题" });
    quotes.slice(0, 20).forEach(function (b) {
      blocks.push({ type: "quote", text: b.text });
      quoteCount++;
    });
  });
  if (quoteCount === 0) {
    return { created: false, reason: "no_quotes",
      sourceCount: sources.length };
  }
  var made = moment.call("notes_create", {
    title: title, idempotencyKey: "reading-excerpts:" + day,
    blocks: blocks });
  moment.log("reading-excerpts sources=" + sources.length
    + " quotes=" + quoteCount);
  return { created: true, memoId: made.targetId, title: title,
    sourceCount: sources.length, quoteCount: quoteCount };
})()
