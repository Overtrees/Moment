/* moment-plugin
{"id":"app.moment.official.weibo-publish","name":"微博发布准备","version":"1.1.0","apiVersion":"1.0","tools":["notes_list","export_note"],"author":"Moment 官方","publicKey":"AifXeeWT1h3pLxvxniojSbKWOI/pU+zQU5aVsCBJox0=","signature":"+0rAFCsF3TyJ6nWJB21AA2YMXio0P9XYsOv5ZydBLFWrzhOI0tgNAxOlBbBUg/uiIH+tBe78cNPMTW2D79ZVCg==","icon":{"symbol":"megaphone","tint":"connector"}}
*/
// 官方连接器打样：微博发布准备。取最近一篇
// 导出 Markdown，截微博正文上限，经用户确认
// 后回待发载荷。宿主 moment.net 代理与凭据
// 面落地后，本插件升级直发（声明 network
// api.weibo.com）；现阶段不冒充已发布。
(function () {
  var page = moment.call("notes_list", { limit: 1 });
  var items = page.items || [];
  if (items.length === 0) {
    return { ready: false, reason: "no_notes" };
  }
  var note = items[0];
  var exported = moment.call("export_note", {
    id: note.id, format: "md"
  });
  var text = (exported.content
    || note.title || "").slice(0, 2000);
  var ok = moment.confirm(
    "发布到微博？",
    "将准备发布《" + (note.title || "无题")
      + "》到微博，确认后生成待发载荷。");
  if (!ok) { return { ready: false, reason: "cancelled" }; }
  return {
    ready: true,
    platform: "weibo",
    endpoint: "statuses/update",
    memoId: note.id,
    text: text,
    note: "host_net_pending"
  };
})()
