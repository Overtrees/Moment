/* moment-plugin
{"id":"app.moment.official.data-audit","name":"数据审计","version":"1.1.0","apiVersion":"1.0","tools":["notes_list","notes_get"],"author":"Moment 官方","publicKey":"AifXeeWT1h3pLxvxniojSbKWOI/pU+zQU5aVsCBJox0=","signature":"l/D5U54/7OUswEM8/Sml+WAPOqadUGmriY2FXUXzkMyq3aZxY265HKKjsZg3swiPrJD0qAYVgiYbSW8CFjQwCQ==","icon":{"symbol":"tablecells.badge.ellipsis","tint":"diag"}}
*/
// 官方运维插件：只读审计。摘要面扫至 1000
// 篇查重复 id、时间戳异常（零值/未来/创建
// 晚于更新）、空块数与缺 docHash；块面抽
// 最近 100 篇查空文本块与原子块附件引用
// 缺失（无 fileId/url/name 的孤儿嫌疑）。
// 抽样上限如实回 truncated，不冒充全量。
(function () {
  var cursor = null, items = [], seen = {};
  var dupIds = [], badTs = [], emptyNotes = 0;
  var noHash = 0, now = Date.now();
  for (var p = 0; p < 10; p++) {
    var args = { limit: 100 };
    if (cursor) args.cursor = cursor;
    var page = moment.call("notes_list", args);
    page.items.forEach(function (item) {
      items.push(item);
      if (seen[item.id]) dupIds.push(item.id);
      seen[item.id] = true;
      var c = item.createdAt || 0;
      var u = item.updatedAt || 0;
      if (c <= 0 || u <= 0 || c > now + 86400000
          || u > now + 86400000 || c > u) {
        badTs.push(item.id);
      }
      if ((item.blockCount || 0) === 0) emptyNotes++;
      if (!item.docHash) noHash++;
    });
    cursor = page.nextCursor || null;
    if (!cursor) break;
  }
  var sampled = 0, emptyBlocks = 0;
  var orphanSuspects = [], fetchFailed = [];
  items.slice(0, 100).forEach(function (item) {
    var doc;
    try {
      doc = moment.call("notes_get",
        { id: item.id, maxBlocks: 100 });
    } catch (e) {
      fetchFailed.push(item.id + ":" + (e.code || e));
      return;
    }
    sampled++;
    (doc.blocks || []).forEach(function (b) {
      if (typeof b.text === "string"
          && b.text.trim().length === 0) {
        emptyBlocks++;
      }
      var refs = b.items || [];
      refs.forEach(function (ref) {
        if (ref && !ref.fileId && !ref.url
            && !ref.name && !("text" in ref)) {
          orphanSuspects.push(item.id + "/" + b.id);
        }
      });
      if (b.attrs && !b.text && !b.items
          && b.type !== "divider"
          && !b.attrs.fileId && !b.attrs.url) {
        orphanSuspects.push(item.id + "/" + b.id);
      }
    });
  });
  var report = {
    scanned: items.length, truncated: !!cursor,
    duplicateIds: dupIds,
    badTimestamps: badTs.slice(0, 50),
    badTimestampCount: badTs.length,
    zeroBlockNotes: emptyNotes, missingDocHash: noHash,
    blockSampled: sampled, emptyTextBlocks: emptyBlocks,
    orphanAttachmentSuspects:
      orphanSuspects.slice(0, 50),
    orphanSuspectCount: orphanSuspects.length,
    fetchFailed: fetchFailed
  };
  moment.log("data-audit scanned=" + items.length
    + " dup=" + dupIds.length
    + " badTs=" + badTs.length
    + " orphanSuspects=" + orphanSuspects.length);
  return JSON.stringify(report);
})();
