/* moment-plugin
{"id":"app.moment.example.batch-tag","name":"批量打标签","version":"1.0.0","apiVersion":"1.0","tools":["notes_list","editor_insert_block"],"author":"Moment 示例","publicKey":"cXoguI96pWvCSf8p5ZcawbSUIe++k02k/w25pRnmbyA=","signature":"+Msxnu8oH4ISTHo0N8BpswTQTCCy+cYOQWoIwm5PmakMjzv40cAzD+MSytcG52wX7Q7itD/HF2KLwO0Vxt49Dw=="}
*/
// 示例插件：给最近 100 篇尚无标签的笔记文末
// 追加「#待整理」段落。声明工具两件（读列表
// + 正文插块），写面走宿主同路分发（快照/
// docHash/幂等全在）。重复运行幂等：已带
// 待整理标签的笔记跳过。
(function () {
  var TAG = "待整理";
  var page = moment.call("notes_list", { limit: 100 });
  var tagged = 0;
  var skipped = 0;
  page.items.forEach(function (item) {
    var tags = item.tags || [];
    if (tags.length > 0) { skipped++; return; }
    moment.call("editor_insert_block", {
      memoId: item.id,
      expectedDocHash: item.docHash,
      idempotencyKey: "batch-tag:" + item.id
        + ":" + item.docHash,
      block: { type: "paragraph", text: "#" + TAG }
    });
    tagged++;
  });
  moment.log("batch-tag tagged=" + tagged
    + " skipped=" + skipped);
  return JSON.stringify(
    { tagged: tagged, skipped: skipped });
})();
