/* moment-plugin
{"id":"app.moment.official.attachment-orphan-cleanup","name":"附件孤儿清理","version":"1.0.0","apiVersion":"1.0","tools":["notes_list","notes_get"],"author":"Moment 官方","publicKey":"wTVqW77CKV4iov89VmYXZm1md8sJqloUycQP4/3lfn0=","signature":"+Abmgdos3GTzBtohKeyl8t2O2u50w4yoUKjpi7Dw4eKX6F+imdG8gscFedtlqVJ2X0fjNzYyFS6+nULbme/tBg==","icon":{"symbol":"photo.on.rectangle.angled","tint":"ops"}}
*/
// 官方运维插件：附件孤儿清理。工具面无附件
// 删除能力，本插件只列孤儿嫌疑清单（原子块
// 附件引用无 fileId/url/name）供人工核对，
// 不冒充已清理、不自动删任何附件。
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
  var suspects = [], sampled = 0, failed = [];
  r.items.slice(0, 50).forEach(function (it) {
    var doc;
    try {
      doc = moment.call("notes_get", { id: it.id, maxBlocks: 100 });
    } catch (e) { failed.push(it.id + ":" + (e.code || e)); return; }
    sampled++;
    (doc.blocks || []).forEach(function (b) {
      (b.items || []).forEach(function (ref) {
        if (ref && !ref.fileId && !ref.url && !ref.name
            && !("text" in ref)) {
          suspects.push({ memoId: it.id, blockId: b.id,
            title: it.title || "" });
        }
      });
      if (b.attrs && !b.text && !b.items
          && b.type !== "divider"
          && !b.attrs.fileId && !b.attrs.url) {
        suspects.push({ memoId: it.id, blockId: b.id,
          title: it.title || "" });
      }
    });
  });
  var report = { scanned: r.items.length, sampled: sampled,
    truncated: r.truncated || r.items.length > 50,
    orphanSuspects: suspects.slice(0, 50),
    orphanSuspectCount: suspects.length, fetchFailed: failed,
    action: "report_only_no_attachment_delete_tool" };
  moment.log("attachment-orphan sampled=" + sampled
    + " suspects=" + suspects.length);
  return JSON.stringify(report);
})();
