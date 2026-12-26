/* moment-plugin
{"id":"app.moment.official.telegram-channel","name":"Telegram 频道连接器","version":"1.0.0","apiVersion":"1.0","tools":["notes_list","export_note"],"author":"Moment 官方","publicKey":"wTVqW77CKV4iov89VmYXZm1md8sJqloUycQP4/3lfn0=","signature":"OP7cKKmOpzNo+oURWZ/JUBid2aOe/TcGR7PxHoU5jY/sKHXrfG940lbAiuz1nQcf5wj52uf6+vwEatayOVu+Dg==","icon":{"symbol":"paperplane","tint":"connector"}}
*/
// 官方连接器打样：Telegram 频道。取最近一篇
// 导出 Markdown 截频道消息上限 4096，经用户
// 确认回待发载荷。宿主 moment.net 代理与凭据
// 面落地后升级直发（Bot API sendMessage，
// 声明 network api.telegram.org）；不冒充已发。
(function () {
  var page = moment.call("notes_list", { limit: 1 });
  var items = page.items || [];
  if (!items.length) return { ready: false, reason: "no_notes" };
  var note = items[0];
  var exported = moment.call("export_note",
    { id: note.id, format: "md" });
  var text = (exported.content || note.title || "").slice(0, 4096);
  var ok = moment.confirm("发布到 Telegram 频道？",
    "将准备发布《" + (note.title || "无题")
    + "》到 Telegram 频道，确认后生成待发载荷。");
  if (!ok) return { ready: false, reason: "cancelled" };
  return { ready: true, platform: "telegram",
    endpoint: "api.telegram.org/bot<token>/sendMessage",
    memoId: note.id, text: text, note: "host_net_pending" };
})()
