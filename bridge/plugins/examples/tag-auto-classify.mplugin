/* moment-plugin
{"id":"app.moment.official.tag-auto-classify","name":"标签自动归类","version":"1.0.0","apiVersion":"1.0","tools":["notes_list","editor_insert_block"],"author":"Moment 官方","publicKey":"wTVqW77CKV4iov89VmYXZm1md8sJqloUycQP4/3lfn0=","signature":"vOcM8S/eJtPz4jjbW7gC+4GlGLqUG2LGeAgEfY/mQAcdWUI1jsAVHHOcS+kz5v+pQnctVAxF4WVEMVWRYC8QDw==","icon":{"symbol":"square.grid.2x2","tint":"create"}}
*/
// 官方创作插件：标签自动归类。无标签笔记按
// 标题+摘要关键词规则建议标签，先经 confirm
// 预览清单确认后逐篇追加标签段（上限 20），
// 取消零写入；已带标签者跳过，重复运行幂等。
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
  var RULES = [
    ["会议", ["会议", "纪要", "meeting"]],
    ["读书", ["读书", "摘录", "书评", "reading"]],
    ["日记", ["日记", "diary"]],
    ["待办", ["待办", "todo", "清单"]],
    ["灵感", ["灵感", "想法", "idea"]],
    ["工作", ["工作", "项目", "周报", "work"]]
  ];
  var r = scanAll(false);
  var plan = [];
  r.items.forEach(function (it) {
    if (plan.length >= 20) return;
    if ((it.tags || []).length) return;
    var hay = ((it.title || "") + " " + (it.snippet || ""))
      .toLowerCase();
    for (var i = 0; i < RULES.length; i++) {
      var hit = RULES[i][1].some(function (k) {
        return hay.indexOf(k) >= 0;
      });
      if (hit) { plan.push({ item: it, tag: RULES[i][0] }); break; }
    }
  });
  if (!plan.length) {
    return JSON.stringify({ planned: 0, tagged: 0 });
  }
  var lines = plan.map(function (p) {
    return "· 《" + (p.item.title || "无题") + "》→ #"
      + p.tag;
  });
  var ok = moment.confirm("标签自动归类",
    "以下 " + plan.length + " 篇将追加标签段：\n"
    + lines.join("\n"));
  if (!ok) {
    return JSON.stringify({ planned: plan.length,
      tagged: 0, declined: true });
  }
  var tagged = 0, failed = [];
  plan.forEach(function (p) {
    try {
      moment.call("editor_insert_block", {
        memoId: p.item.id, expectedDocHash: p.item.docHash,
        idempotencyKey: "tag-auto-classify:" + p.item.id
          + ":" + p.item.docHash,
        block: { type: "paragraph", text: "#" + p.tag } });
      tagged++;
    } catch (e) { failed.push(p.item.id + ":" + (e.code || e)); }
  });
  moment.log("tag-auto-classify planned=" + plan.length
    + " tagged=" + tagged);
  return JSON.stringify({ planned: plan.length,
    tagged: tagged, failed: failed });
})();
