/* moment-plugin
{"id":"app.moment.official.export-audit","name":"导出核对","version":"1.0.0","apiVersion":"1.0","tools":["notes_list","export_note"],"author":"Moment 官方","publicKey":"73uSDXLb58MpjH2SUPMhsN+pya3Dvm6YOSv7XPSOdlM=","signature":"KQvp5/1Ob1PxH0bOXss9BgjkuOVpavo1B5BXYW2juMPHdwIarj60EejNmBDmlgmomV1lbsNKQOr0nMlllPpYBA=="}
*/
// 官方插件（场景 multiselect_export 纯工具面
// 改写）：逐篇导出最近 50 篇为 Markdown 并核对
// 回包非空、字节数对账、缺失附件计数。只读，
// 不写任何笔记；超宿主回包上限的篇目单列
// oversize，不冒充核对通过。
(function () {
  var page = moment.call("notes_list", { limit: 50 });
  var checked = 0, empty = 0, oversize = 0;
  var missing = 0, totalBytes = 0, failed = [];
  page.items.forEach(function (item) {
    var out;
    try {
      out = moment.call("export_note",
        { id: item.id, format: "md" });
    } catch (e) {
      if (e.code === "plugin_result_too_large"
          || e.code === "export_too_large") {
        oversize++;
      } else {
        failed.push(item.id + ":" + (e.code || e));
      }
      return;
    }
    checked++;
    totalBytes += out.bytes || 0;
    missing += (out.missingFiles || []).length;
    if (!out.content
        || out.content.trim().length === 0) {
      empty++;
      failed.push(item.id + ":empty_export");
    }
  });
  var report = {
    scanned: page.items.length, total: page.total,
    checked: checked, empty: empty,
    oversize: oversize, missingFiles: missing,
    totalBytes: totalBytes, failed: failed
  };
  moment.log("export-audit " + JSON.stringify(report));
  return JSON.stringify(report);
})();
