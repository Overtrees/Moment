/* moment-plugin
{"id":"app.moment.official.diary-today","name":"今日日记","version":"1.0.0","apiVersion":"1.0","tools":["notes_list","notes_create"],"author":"Moment 官方","publicKey":"GYve9Fv3rcZUdBSaA7SXXuJIHlCBFbVN1/271k7b+KI=","signature":"+Z0S0BuXGggNSEASXCUbaKK+M/RQvF6cFXltgLuEbzdTF4YiLrzegEI3ezHu5TPElElrsPOgY1q8GaHpI5unCA=="}
*/
// 官方编排插件：确保今日日记存在。AI 侧一句话
// 「写日记」先跑本插件拿今日篇 id，再经正文写
// 工具落内容；重复运行幂等（同日同题不重建）。
(function () {
  var now = new Date();
  function pad(n) { return (n < 10 ? "0" : "") + n; }
  var day = now.getFullYear() + "-" + pad(now.getMonth() + 1)
    + "-" + pad(now.getDate());
  var title = day + " 日记";
  var page = moment.call("notes_list", { limit: 100 });
  var found = null;
  (page.items || []).forEach(function (item) {
    if (item.title === title) { found = item; }
  });
  if (found) {
    return { created: false, memoId: found.id, title: title };
  }
  var made = moment.call("notes_create", {
    title: title,
    idempotencyKey: "diary-today:" + day,
    blocks: [
      { type: "heading", text: title },
      { type: "paragraph", text: "" },
      { type: "heading", text: "今日三件事" },
      { type: "todo", text: "" },
      { type: "todo", text: "" },
      { type: "todo", text: "" },
      { type: "divider" },
      { type: "quote", text: "" }
    ]
  });
  return { created: true, memoId: made.targetId, title: title };
})()
