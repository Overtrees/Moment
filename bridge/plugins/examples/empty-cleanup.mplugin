/* moment-plugin
{"id":"app.moment.official.empty-cleanup","name":"空笔记清理","version":"1.1.0","apiVersion":"1.0","tools":["notes_list","notes_soft_delete"],"author":"Moment 官方","publicKey":"AifXeeWT1h3pLxvxniojSbKWOI/pU+zQU5aVsCBJox0=","signature":"sMhFCpcxYFSRvsHOrJTb/esO4iIlO+OxVO4h89162S46+lM7vr74uCH7aNC2/LrNT/oMRZYEannfgmHIwk5tCw==","icon":{"symbol":"trash","tint":"ops"}}
*/
// 官方插件（场景 delete_restore_roundtrip 纯
// 工具面改写）：扫描空笔记（无标题且块数≤1
// 且摘要为空、未置顶），先经 moment.confirm
// 预览清单由用户确认，确认后才逐篇软删
// （进回收站可恢复，非永久删除）；取消即零
// 删除。单次上限 50 篇，幂等键防重放。
(function () {
  var cursor = null, candidates = [];
  for (var pageNo = 0; pageNo < 10
       && candidates.length < 50; pageNo++) {
    var args = { limit: 100 };
    if (cursor) args.cursor = cursor;
    var page = moment.call("notes_list", args);
    page.items.forEach(function (item) {
      var empty = !item.pinned
        && (item.blockCount || 0) <= 1
        && !(item.title || "").trim()
        && !(item.snippet || "").trim();
      if (empty && candidates.length < 50) {
        candidates.push(item);
      }
    });
    cursor = page.nextCursor || null;
    if (!cursor) break;
  }
  if (candidates.length === 0) {
    return JSON.stringify(
      { candidates: 0, deleted: 0 });
  }
  var lines = candidates.map(function (item) {
    return "· " + item.id
      + "（块 " + (item.blockCount || 0) + "）";
  });
  var ok = moment.confirm(
    "空笔记清理",
    "以下 " + candidates.length
      + " 篇空笔记将移入回收站（可恢复）：\n"
      + lines.join("\n"));
  if (!ok) {
    moment.log("empty-cleanup declined n="
      + candidates.length);
    return JSON.stringify({
      candidates: candidates.length,
      deleted: 0, declined: true
    });
  }
  var deleted = 0, failed = [];
  candidates.forEach(function (item) {
    try {
      moment.call("notes_soft_delete", {
        memoId: item.id,
        expectedDocHash: item.docHash,
        idempotencyKey: "empty-cleanup:"
          + item.id + ":" + item.docHash
      });
      deleted++;
    } catch (e) {
      failed.push(item.id + ":" + (e.code || e));
    }
  });
  var report = {
    candidates: candidates.length,
    deleted: deleted, failed: failed
  };
  moment.log("empty-cleanup " + JSON.stringify(report));
  return JSON.stringify(report);
})();
