/* moment-plugin
{"id":"app.moment.official.layout-template","name":"排版模板","version":"1.1.0","apiVersion":"1.0","tools":["notes_create"],"author":"Moment 官方","publicKey":"AifXeeWT1h3pLxvxniojSbKWOI/pU+zQU5aVsCBJox0=","signature":"kvYkARNdYS/wbgY6XgNJEBWoovhJwkbQHPCVj5skrLH6MyGv/yxI4/KD0PRfN28hC1/fxFPP/wjL/7iaFAZGDQ==","icon":{"symbol":"rectangle.3.group","tint":"create"}}
*/
// 官方编排插件：建排版模板篇（标题层级/引用/
// 提示/列表/分隔的搭配骨架）。AI 侧把内容按
// 骨架落块，排版口径单源不逐次即兴。
(function () {
  var stamp = new Date().toISOString().slice(0, 16)
    .replace("T", " ");
  var made = moment.call("notes_create", {
    title: "排版稿 " + stamp,
    idempotencyKey: "layout:" + stamp,
    blocks: [
      { type: "heading", text: "主标题" },
      { type: "quote", text: "导语" },
      { type: "heading", text: "小节一" },
      { type: "paragraph", text: "" },
      { type: "bulleted-list", items: [
        { text: "要点" }, { text: "要点" }] },
      { type: "callout", text: "重点提示" },
      { type: "divider" },
      { type: "heading", text: "小节二" },
      { type: "paragraph", text: "" },
      { type: "numbered-list", items: [
        { text: "步骤" }, { text: "步骤" }] }
    ]
  });
  return { created: true, memoId: made.targetId };
})()
