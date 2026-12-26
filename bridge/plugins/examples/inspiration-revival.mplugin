/* moment-plugin
{"id":"app.moment.official.inspiration-revival","name":"灵感随机复活","version":"1.0.0","apiVersion":"1.0","tools":["notes_list","editor_insert_block"],"author":"Moment 官方","publicKey":"wTVqW77CKV4iov89VmYXZm1md8sJqloUycQP4/3lfn0=","signature":"GumaDNlgCB4LVn3K1l+PTOaMnQiNiFH/m63Fq3THWGipxhiR5wBVBU7eH8njAgu6itygwcJHxJW3WhP9j2rVAg==","icon":{"symbol":"lightbulb","tint":"create"}}
*/
// 官方创作插件：灵感随机复活。30 天未更新
// 旧笔记按日期种子确定性抽一篇（同日同篇），
// 经 moment.confirm 预览后才追加复活标记段，
// 取消零写入。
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
  var cutoff = Date.now() - 30 * 86400000;
  var r = scanAll(false);
  var old = r.items.filter(function (it) {
    return (it.updatedAt || 0) < cutoff
      && ((it.title || "").trim() || (it.snippet || "").trim());
  });
  if (!old.length) return { revived: false, reason: "no_old_notes" };
  var day = new Date().toISOString().slice(0, 10);
  var seed = 0;
  for (var i = 0; i < day.length; i++) {
    seed = (seed * 31 + day.charCodeAt(i)) >>> 0;
  }
  var pick = old[seed % old.length];
  var ok = moment.confirm("灵感复活",
    "抽中旧笔记《" + (pick.title || "无题") + "》，"
    + "确认后在文末追加复活标记段。");
  if (!ok) return { revived: false, reason: "cancelled",
    memoId: pick.id };
  moment.call("editor_insert_block", {
    memoId: pick.id, expectedDocHash: pick.docHash,
    idempotencyKey: "inspiration-revival:" + pick.id + ":" + day,
    block: { type: "paragraph",
      text: "" + day + " 灵感复活：重读此篇，补一句新想法。" }
  });
  moment.log("inspiration-revival pick=" + pick.id);
  return { revived: true, memoId: pick.id,
    title: pick.title || "", poolSize: old.length };
})()
