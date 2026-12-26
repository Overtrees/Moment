/* moment-plugin
{"id":"app.moment.official.spotify-reference","name":"Spotify 引用","version":"1.0.0","apiVersion":"1.0","tools":["notes_list","notes_get","editor_insert_block"],"author":"Moment 官方","publicKey":"+MaVWXjB6e0q1bTyUQTunshcEUeuao9XANbVzMqPV70=","signature":"jQFSQCnHS/YQ5gmOpkRVBDz+fnSESGYoLXP3E0RaLvPe4SFvMST7mKoochpY7PJMrnkotF9/My3jvu3ESZV/Dw==","icon":{"symbol":"music.note.list","tint":"connector"}}
*/
// 官方音乐联动插件：扫最近 50 篇笔记，识别
// Spotify 歌曲/专辑/歌单/播客链接（open.
// spotify.com 与 spotify: URI 两形），经确认
// 后在该篇文末追加引用卡块（quote 块：类型
// + 规范链接）。幂等：已含同链接引用卡的
// 笔记跳过。诚实边界：宿主 moment.net 代理
// 与 Spotify 凭据面未落地，现阶段不拉曲目
// 元数据（歌名/艺人/封面），卡面只认链接
// 本身，不冒充已同步歌单；凭据面落地后
// 升级元数据卡与歌单导入。
(function () {
  var RE = /(?:https?:\/\/open\.spotify\.com\/(?:intl-[a-z]{2}\/)?(track|album|playlist|episode|show)\/([A-Za-z0-9]+)|spotify:(track|album|playlist|episode|show):([A-Za-z0-9]+))/g;
  var page = moment.call("notes_list", { limit: 50 });
  var found = [];
  (page.items || []).forEach(function (item) {
    var doc;
    try {
      doc = moment.call("notes_get",
        { id: item.id, maxBlocks: 200 });
    } catch (e) { return; }
    var texts = [];
    (doc.blocks || []).forEach(function (b) {
      if (typeof b.text === "string") {
        texts.push(b.text);
      }
    });
    var joined = texts.join("\n");
    var seen = {};
    var m;
    RE.lastIndex = 0;
    while ((m = RE.exec(joined)) !== null) {
      var kind = m[1] || m[3];
      var sid = m[2] || m[4];
      var url = "https://open.spotify.com/"
        + kind + "/" + sid;
      if (seen[url]) { continue; }
      seen[url] = true;
      var card = "Spotify " + kind + " · " + url;
      if (joined.indexOf(card) >= 0) { continue; }
      found.push({
        memoId: item.id,
        title: item.title || "无题",
        docHash: item.docHash,
        kind: kind, url: url, card: card
      });
    }
  });
  if (found.length === 0) {
    return { inserted: 0, reason: "no_spotify_links" };
  }
  var preview = found.slice(0, 5).map(function (f) {
    return "《" + f.title + "》" + f.kind;
  }).join("、");
  var ok = moment.confirm(
    "追加 Spotify 引用卡？",
    "识别到 " + found.length + " 条 Spotify "
      + "链接（" + preview
      + (found.length > 5 ? " 等" : "")
      + "），确认后在对应笔记文末追加引用卡。");
  if (!ok) { return { inserted: 0, reason: "cancelled" }; }
  var inserted = 0;
  var hashByMemo = {};
  found.forEach(function (f) {
    var expected = hashByMemo[f.memoId] || f.docHash;
    var res = moment.call("editor_insert_block", {
      memoId: f.memoId,
      expectedDocHash: expected,
      idempotencyKey: "spotify-reference:"
        + f.memoId + ":" + f.url,
      block: { type: "quote", text: f.card }
    });
    if (res && res.docHash) {
      hashByMemo[f.memoId] = res.docHash;
    }
    inserted++;
  });
  moment.log("spotify-reference inserted=" + inserted);
  return {
    inserted: inserted,
    links: found.map(function (f) {
      return { memoId: f.memoId, kind: f.kind,
        url: f.url };
    }),
    note: "host_net_pending"
  };
})()
