/* moment-plugin
{"id":"app.moment.official.weekly-report","name":"周报汇总","version":"1.0.0","apiVersion":"1.0","tools":["notes_list","notes_create"],"author":"Moment 官方","publicKey":"wTVqW77CKV4iov89VmYXZm1md8sJqloUycQP4/3lfn0=","signature":"FW2ScQHb1FU2FcEj8HwU6NNTrMippRFjJXk/joh0hVNKhDGphb0+hdTnpmfdqsmZ0JiM2vDtkA3wnzAkF2t5Cw==","icon":{"symbol":"calendar.badge.clock","tint":"create"}}
*/
// 官方创作插件：周报汇总。近 7 天更新笔记按
// 标签分组建周报骨架篇，标题含周起始日同周
// 幂等；正文细节由 AI 侧经正文写工具填充。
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
  var dow = (now.getDay() + 6) % 7;
  var monday = new Date(now.getFullYear(), now.getMonth(),
    now.getDate() - dow);
  function pad(n) { return (n < 10 ? "0" : "") + n; }
  var week = monday.getFullYear() + "-"
    + pad(monday.getMonth() + 1) + "-" + pad(monday.getDate());
  var title = "周报 " + week;
  var r = scanAll(false);
  var found = null;
  r.items.forEach(function (it) {
    if (it.title === title) found = it;
  });
  if (found) {
    return { created: false, memoId: found.id, title: title };
  }
  var since = Date.now() - 7 * 86400000;
  var recent = r.items.filter(function (it) {
    return (it.updatedAt || 0) >= since && it.title !== title;
  });
  var byTag = {};
  recent.forEach(function (it) {
    var tags = (it.tags && it.tags.length) ? it.tags : ["未分类"];
    tags.forEach(function (t) {
      (byTag[t] = byTag[t] || []).push(it);
    });
  });
  var blocks = [{ type: "heading", text: title },
    { type: "paragraph",
      text: "近 7 天更新 " + recent.length + " 篇" }];
  Object.keys(byTag).sort().forEach(function (t) {
    blocks.push({ type: "heading", text: "#" + t });
    byTag[t].slice(0, 20).forEach(function (it) {
      blocks.push({ type: "paragraph",
        text: "· " + (it.title || "无题") });
    });
  });
  blocks.push({ type: "divider" });
  blocks.push({ type: "heading", text: "下周计划" });
  blocks.push({ type: "todo", text: "" });
  var made = moment.call("notes_create", {
    title: title, idempotencyKey: "weekly-report:" + week,
    blocks: blocks });
  moment.log("weekly-report week=" + week
    + " recent=" + recent.length);
  return { created: true, memoId: made.targetId,
    title: title, recentCount: recent.length };
})()
