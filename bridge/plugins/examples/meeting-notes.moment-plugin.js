/* moment-plugin
{"id":"app.moment.official.meeting-notes","name":"会议纪要模板","version":"1.0.0","apiVersion":"1.0","tools":["notes_create"],"author":"Moment 官方","publicKey":"wTVqW77CKV4iov89VmYXZm1md8sJqloUycQP4/3lfn0=","signature":"FnNGqFKsz+Ug+7nWTUfCtFO7Iw5pVSnpgpkUWgf68Bq1o9lvp559I5JUTsItC6J2MhHOkuGe/+V55rviAoCqDg==","icon":{"symbol":"person.3","tint":"create"}}
*/
// 官方创作插件：会议纪要模板。建带日期标题
// 的纪要骨架篇，AI 侧经正文写工具逐块填充。
(function () {
  var stamp = new Date().toISOString().slice(0, 16)
    .replace("T", " ");
  var made = moment.call("notes_create", {
    title: "会议纪要 " + stamp,
    idempotencyKey: "meeting-notes:" + stamp,
    blocks: [
      { type: "heading", text: "议程" },
      { type: "paragraph", text: "" },
      { type: "heading", text: "讨论" },
      { type: "paragraph", text: "" },
      { type: "heading", text: "决议" },
      { type: "paragraph", text: "" },
      { type: "heading", text: "待办" },
      { type: "todo", text: "" },
      { type: "todo", text: "" },
      { type: "divider" },
      { type: "heading", text: "参会" },
      { type: "paragraph", text: "" }
    ] });
  return { created: true, memoId: made.targetId };
})()
