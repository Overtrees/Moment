/* moment-plugin
{"id":"app.moment.official.wechat-oa-draft","name":"公众号草稿推送准备","version":"1.0.0","apiVersion":"1.0","tools":["notes_list","export_note"],"network":["api.weixin.qq.com"],"author":"Moment 官方","publicKey":"ft4Qoein9he3BWBuOksGVlBcw6e/LHuWA6QyfUVo8aU=","signature":"17Inhv3WoYLSXGl8ezQSAAa7/W6+E2MXHecrdT4fLuqMtFCN0zMxygHD0JAo13t8hjGyj7Wf9GXrkI6zTd+3Bg==","icon":{"symbol":"newspaper","tint":"connector"}}
*/
// 官方连接器打样：微信公众号草稿推送准备。
// 取最近一篇导出 Markdown，截标题/摘要/正文，
// 经用户确认后回草稿待发载荷（draft/add 形
// 态）。诚实边界：宿主 moment.net 代理与凭据
// 面（AppID/AppSecret/access_token）未实现，
// 现阶段不直推、不冒充已进草稿箱；代理落地
// 后本插件升级直推草稿（发布仍需公众号后台
// 或 freepublish 资质，个人号以草稿为准）。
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
  var content = exported.content || "";
  var title = (note.title || "无题").slice(0, 64);
  var digest = content.replace(/\s+/g, " ")
    .slice(0, 120);
  var ok = moment.confirm(
    "推送到公众号草稿？",
    "将准备把《" + title
      + "》推送为公众号草稿，确认后生成待发载荷。");
  if (!ok) { return { ready: false, reason: "cancelled" }; }
  return {
    ready: true,
    platform: "wechat_oa",
    endpoint: "cgi-bin/draft/add",
    memoId: note.id,
    article: {
      title: title,
      author: "",
      digest: digest,
      content: content.slice(0, 20000),
      content_source_url: "",
      need_open_comment: 0,
      only_fans_can_comment: 0
    },
    note: "host_net_and_credentials_pending"
  };
})()
