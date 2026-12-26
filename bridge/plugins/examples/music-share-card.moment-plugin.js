/* moment-plugin
{"id":"app.moment.official.music-share-card","name":"音乐分享卡","version":"1.0.0","apiVersion":"1.0","tools":["notes_list","export_note"],"author":"Moment 官方","publicKey":"+MaVWXjB6e0q1bTyUQTunshcEUeuao9XANbVzMqPV70=","signature":"EZHeh9YWygF11Pnd2U6ZQb8xd/gXg1KB9D79L7PnnLNVn1XQM06tnXojjHLc1BH7sdMXUMZBun4pCTF663U7Ag==","icon":{"symbol":"music.note","tint":"connector"}}
*/
// 官方音乐联动插件：把最近一篇笔记整理成
// 分享卡载荷（标题/摘要/来源，含文中音乐
// 链接时一并带上），供分享到带社区动态的
// 音乐平台（网易云/汽水等无开放发布 API，
// 只走系统分享拉起）。诚实边界：宿主
// moment.share 拉起面未落地，现阶段经确认
// 生成待分享载荷，不冒充已拉起分享面板；
// 宿主分享面落地后本插件升级直拉。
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
  var text = (exported.content || "")
    .replace(/\s+/g, " ").trim();
  var summary = text.slice(0, 140);
  if (text.length > 140) { summary += "…"; }
  var music = text.match(
    /https?:\/\/(open\.spotify\.com|music\.163\.com|y\.music\.163\.com|i\.y\.qq\.com|music\.apple\.com)\/[^\s)]+/);
  var title = note.title || "无题";
  var ok = moment.confirm(
    "生成音乐分享卡？",
    "将把《" + title + "》整理成分享卡"
      + (music ? "（含音乐链接）" : "")
      + "，确认后生成待分享载荷。");
  if (!ok) { return { ready: false, reason: "cancelled" }; }
  var shareText = title + "\n" + summary
    + (music ? "\n" + music[0] : "")
    + "\n来自 Moment";
  return {
    ready: true,
    kind: "music-share-card",
    memoId: note.id,
    title: title,
    summary: summary,
    source: "来自 Moment",
    musicUrl: music ? music[0] : null,
    shareText: shareText,
    note: "host_share_pending"
  };
})()
