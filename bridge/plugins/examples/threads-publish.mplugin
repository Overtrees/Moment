/* moment-plugin
{"id":"app.moment.official.threads-publish","name":"Threads 发布连接器","version":"1.0.0","apiVersion":"1.0","tools":["notes_list","export_note"],"author":"Moment 官方","publicKey":"wTVqW77CKV4iov89VmYXZm1md8sJqloUycQP4/3lfn0=","signature":"VqDBTf5VeinSO43M/p/jdYe5tlLjPPAyJa5iBkhLiRR/AZY/dzSQZJhNpSjcQV6XhSIL79QWzvsBobNGStGtAQ==","icon":{"symbol":"bubble.left.and.bubble.right","tint":"connector"}}
*/
// 官方连接器打样：Threads 发布。取最近一篇
// 导出 Markdown 截 Threads 上限 500 字，经
// 用户确认回待发载荷。宿主 moment.net 代理与
// 凭据面落地后升级直发（graph.threads.net
// 两段容器发布）；现阶段不冒充已发布。
(function () {
  var page = moment.call("notes_list", { limit: 1 });
  var items = page.items || [];
  if (!items.length) return { ready: false, reason: "no_notes" };
  var note = items[0];
  var exported = moment.call("export_note",
    { id: note.id, format: "md" });
  var text = (exported.content || note.title || "").slice(0, 500);
  var ok = moment.confirm("发布到 Threads？",
    "将准备发布《" + (note.title || "无题")
    + "》到 Threads，确认后生成待发载荷。");
  if (!ok) return { ready: false, reason: "cancelled" };
  return { ready: true, platform: "threads",
    endpoint: "graph.threads.net/me/threads",
    memoId: note.id, text: text, note: "host_net_pending" };
})()
