/* moment-plugin
{"id":"app.moment.official.copywriting-draft","name":"文案草稿","version":"1.0.0","apiVersion":"1.0","tools":["notes_create"],"author":"Moment 官方","publicKey":"GYve9Fv3rcZUdBSaA7SXXuJIHlCBFbVN1/271k7b+KI=","signature":"AJA4ElpaP517U67uKRR8if9OdRSnNIquxHIlrUT8wkktn+JpPVq4bv1HMbYeECpri6veqvGSlPWyuwEYEFo1Bw=="}
*/
// 官方编排插件：建文案草稿骨架（标题/钩子/正文/
// 行动号召/标签位）。AI 侧生成文案后经正文写
// 工具逐块填充，骨架保证结构不漂移。
(function () {
  var stamp = new Date().toISOString().slice(0, 16)
    .replace("T", " ");
  var made = moment.call("notes_create", {
    title: "文案草稿 " + stamp,
    idempotencyKey: "copywriting:" + stamp,
    blocks: [
      { type: "heading", text: "标题" },
      { type: "callout", text: "钩子：一句话抓注意力" },
      { type: "heading", text: "正文" },
      { type: "paragraph", text: "" },
      { type: "divider" },
      { type: "paragraph", text: "行动号召：" },
      { type: "paragraph", text: "#标签" }
    ]
  });
  return { created: true, memoId: made.targetId };
})()
