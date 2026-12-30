// 此刻卡片元数据服务
//
// 架构（多平台注册式，新增平台只加一条 PLATFORMS 注册项）：
//   PLATFORMS 注册表（单源）: { id, hosts, shortHosts?, source(五语), type,
//                              parse(url, originalUrl, ctx), placeholderTitles }
//   中央后处理 finalize(): 副题与 source/host/平台名重复 → 空；
//                          标题占位/空 → error 字段 + 短缓存 60s，成功 3600s。
//   全局 deadline: ctx.deadline（≤18s）贯穿短链解析 / 平台解析 / OG 回落，
//                  所有 fetch（含 body 读取）都带超时且不超剩余预算。
//   lang 参数: source 按五语本地化，缓存键含 lang（v16 起，旧毒缓存自然失效）。

var LANGS = ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"];
var CACHE_VERSION = "v16";
var SUCCESS_TTL = 3600;
var FAIL_TTL = 60;
// 全局预算上限 18s；META_DEADLINE_MS 仅供本地自测注入缩短，生产不设。
var DEADLINE_MS = Math.min(18000,
  (typeof META_DEADLINE_MS !== "undefined" && META_DEADLINE_MS) || 18000);

addEventListener('fetch', event => {
  event.respondWith(handleRequest(event.request));
});

async function handleRequest(request) {
  if (request.method === "OPTIONS") {
    return new Response(null, {
      headers: {
        "access-control-allow-origin": "*",
        "access-control-allow-methods": "GET, OPTIONS",
        "access-control-allow-headers": "Content-Type"
      }
    });
  }
  var url = new URL(request.url);
  if (url.pathname === "/meta") return handleMeta(request);
  if (url.pathname === "/img") return handleImage(request);
  if (url.pathname === "/" || url.pathname === "") {
    return new Response('<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Meta 服务</title><style>body{font-family:-apple-system,sans-serif;padding:20px;background:#f5f5f7;color:#1a1a1a;max-width:600px;margin:0 auto}input{width:100%;padding:12px 16px;border-radius:999px;border:0.5px solid #ddd;font-size:14px;box-sizing:border-box;outline:none}input:focus{border-color:#007aff}button{margin:10px 0 0;padding:10px 24px;border-radius:999px;border:none;background:#007aff;color:#fff;font-size:15px;font-weight:600;cursor:pointer}pre{background:#fff;border-radius:12px;padding:16px;overflow:auto;font-size:13px;border:0.5px solid rgba(0,0,0,0.08);min-height:60px}.loading{opacity:0.5}.error{color:#ff453a}.tip{font-size:12px;color:#8e8e93;margin:8px 0 0}</style></head><body><h2>🔍 链接元数据服务</h2><input id="u" type="url" placeholder="粘贴链接..." value=""><button onclick="t()">获取元数据</button><pre id="r">粘贴链接后点击按钮</pre><div class="tip">支持：QQ 音乐 / 网易云音乐 / Spotify / Apple Music / 哔哩哔哩 / 抖音 / 小红书 / 微博 / 微信公众号 / 通用网页</div><script>async function t(){var u=document.getElementById("u").value.trim();if(!u)return;var e=document.getElementById("r");e.className="loading";e.textContent="请求中...";try{var r=await fetch("/meta?url="+encodeURIComponent(u));var d=await r.json();e.className="";e.textContent=JSON.stringify(d,null,2)}catch(e){e.className="error";e.textContent="错误: "+e.message}};document.getElementById("u").addEventListener("keydown",function(e){if(e.key==="Enter")t()})</script></body></html>', {
      headers: { "content-type": "text/html; charset=utf-8", "access-control-allow-origin": "*" }
    });
  }
  return new Response("Service Running", {
    headers: { "content-type": "text/plain; charset=utf-8", "access-control-allow-origin": "*" }
  });
}

// ================= 主路由 =================
async function handleMeta(request) {
  var ref = new URL(request.url);
  var target = ref.searchParams.get("url");
  if (!target) return json({ error: "missing url" }, 400);
  var targetHost = getHostname(target);
  if (!targetHost || !/^https?:$/i.test(safeProtocol(target))) {
    return json({ error: "invalid url" }, 400);
  }
  var lang = normalizeLang(ref.searchParams.get("lang"));
  var ctx = { lang: lang, deadline: Date.now() + DEADLINE_MS };

  var cacheKey = "meta:" + CACHE_VERSION + ":" + lang + ":" + target;
  var cacheStore = (typeof self !== 'undefined' && self.LINK_CACHE) ||
    (typeof LINK_CACHE !== 'undefined' ? LINK_CACHE : null);
  if (cacheStore) {
    try {
      var cached = await cacheStore.get(cacheKey, { type: "json" });
      if (cached) return json(cached);
    } catch (e) {}
  }

  try {
    var platform = matchPlatform(targetHost);
    var currentUrl = target;
    // 仅短链 host / 未知 host 才预解析重定向；已知平台直达解析器，
    // 不再对每个链接白抓一遍页面（微信公众号更不能提前 resolve）。
    if (needsResolve(platform, targetHost)) {
      currentUrl = await resolveShortLink(target, ctx, platform);
      var resolved = matchPlatform(getHostname(currentUrl));
      if (resolved) platform = resolved;
    }

    var raw;
    if (platform) {
      raw = await platform.parse(currentUrl, target, ctx);
    } else {
      raw = await parseGenericEnhanced(currentUrl, ctx);
    }
    raw = raw || {};

    // 平台解析缺标题/封面时 OG 回落（仍在同一 deadline 内）
    if ((!cleanText(raw.title) || !raw.cover) && remaining(ctx) > 300) {
      var og = await parseOG(currentUrl, ctx);
      // OG 回落不接受占位标题（否则解析器已判空的占位会被捡回）
      if (!cleanText(raw.title) && og.title &&
          !isPlaceholderTitle(og.title, platform)) {
        raw = { title: og.title, subtitle: raw.subtitle || og.subtitle || "",
                cover: raw.cover || og.cover || "", url: raw.url };
      } else if (!raw.cover && og.cover) {
        raw.cover = og.cover;
      }
    }

    var result = finalize(raw, platform, getHostname(currentUrl), currentUrl, ctx);

    if (cacheStore) {
      try {
        await cacheStore.put(cacheKey, JSON.stringify(result),
          { expirationTtl: result.error ? FAIL_TTL : SUCCESS_TTL });
      } catch (e) {}
    }
    return json(result);
  } catch (e) {
    return json({ error: (e && e.message) || "Internal Error" }, 500);
  }
}

// 中央后处理：所有平台（含通用网页）统一在此收口，解析器只管取数。
function finalize(raw, platform, host, currentUrl, ctx) {
  var source = platform ? localizedSource(platform, ctx.lang) : hostName(host);
  var title = cleanText(raw.title);
  var subtitle = cleanText(raw.subtitle);

  // 副题与 source（任一语种）/ host / 平台名重复 → 空，不再回落平台名
  if (subtitle && isRedundantSubtitle(subtitle, platform, host, title)) {
    subtitle = "";
  }

  var result = {
    title: title,
    subtitle: subtitle,
    cover: fixUrl(raw.cover || ""),
    source: source,
    type: (platform && platform.type) || "post",
    url: raw.url || currentUrl
  };
  // 标题占位/空 = 未解析成功：error 字段明示（仍 200，客户端可降级渲染），
  // 且只短缓存 60s，不再把占位毒缓存 3600s。
  if (isPlaceholderTitle(title, platform)) {
    result.error = raw.error || "unresolved";
  } else if (raw.error) {
    result.error = raw.error;
  }
  return result;
}

function isRedundantSubtitle(subtitle, platform, host, title) {
  var s = subtitle.toLowerCase();
  if (title && s === title.toLowerCase()) return true;
  if (s === host || s === hostName(host)) return true;
  if (platform) {
    if (s === platform.id) return true;
    for (var i = 0; i < LANGS.length; i++) {
      if (s === localizedSource(platform, LANGS[i]).toLowerCase()) return true;
    }
    var aliases = platform.aliases || [];
    for (var a = 0; a < aliases.length; a++) {
      if (s === aliases[a].toLowerCase()) return true;
    }
  }
  return false;
}

var GENERIC_PLACEHOLDERS = ["", "未命名页面", "undefined", "null", "error",
  "出错啦", "页面不存在", "404"];
function isPlaceholderTitle(title, platform) {
  var t = cleanText(title);
  if (GENERIC_PLACEHOLDERS.indexOf(t.toLowerCase()) !== -1) return true;
  if (/^rednote\s*\(小红书\)/i.test(t)) return true;
  var list = (platform && platform.placeholderTitles) || [];
  for (var i = 0; i < list.length; i++) {
    if (list[i] instanceof RegExp ? list[i].test(t) : t === list[i]) return true;
  }
  return false;
}

// ================= 平台注册表（单源） =================
// 新增平台 = 在此加一条：hosts 精确/后缀匹配（host===h 或以 .h 结尾，
// 子串冒充如 evilbilibili.com / bilibili.com.evil.com 不命中）；
// shortHosts 为需先解析重定向的短链 host；source 五语齐全；
// placeholderTitles 登记该平台的占位标题（字符串或 RegExp），
// 中央后处理据此判 error + 短缓存。
function src5(zhCN, zhTW, en, ja, ko) {
  return { "zh-CN": zhCN, "zh-TW": zhTW, "en-US": en, "ja-JP": ja, "ko-KR": ko };
}
function srcBrand(name) { return src5(name, name, name, name, name); }

var PLATFORMS = [
  { id: "apple-music", hosts: ["music.apple.com"],
    source: srcBrand("Apple Music"), type: "music",
    parse: parseAppleMusic, placeholderTitles: ["Apple Music"] },
  { id: "spotify", hosts: ["spotify.com", "spotify.app.link"],
    shortHosts: ["spotify.app.link"],
    source: srcBrand("Spotify"), type: "music",
    parse: parseSpotify, placeholderTitles: ["Spotify"] },
  { id: "netease", hosts: ["music.163.com", "163cn.tv"],
    shortHosts: ["163cn.tv"],
    source: src5("网易云音乐", "網易雲音樂", "NetEase Cloud Music",
                 "NetEase Cloud Music", "넷이즈 클라우드 뮤직"),
    type: "music", parse: parseNetease,
    aliases: ["网易云", "網易雲"],
    placeholderTitles: ["网易云音乐", "網易雲音樂", /^undefined\b/i] },
  { id: "qq-music", hosts: ["y.qq.com", "qqmusic.qq.com"],
    shortHosts: ["c.y.qq.com", "c6.y.qq.com"],
    source: src5("QQ音乐", "QQ音樂", "QQ Music", "QQ Music", "QQ뮤직"),
    type: "music", parse: parseQQMusic,
    placeholderTitles: ["QQ音乐分享", "QQ音乐", "QQ音樂"] },
  { id: "bilibili",
    hosts: ["bilibili.com", "b23.tv", "b23bb.tv", "vxb23.tv",
            "bilibilibb.com", "vxbilibili.com", "bili2233.cn"],
    shortHosts: ["b23.tv", "b23bb.tv", "vxb23.tv", "bili2233.cn"],
    source: src5("哔哩哔哩", "嗶哩嗶哩", "Bilibili", "ビリビリ", "빌리빌리"),
    type: "video", parse: parseBilibili,
    aliases: ["B站", "bilibili"],
    placeholderTitles: ["Bilibili视频", "哔哩哔哩", /^B站视频\s*BV/i, /^出错啦/, /^视频去哪了/] },
  { id: "douyin", hosts: ["douyin.com", "iesdouyin.com"],
    shortHosts: ["v.douyin.com"],
    source: src5("抖音", "抖音", "Douyin", "Douyin", "더우인"),
    type: "video", parse: parseDouyin,
    placeholderTitles: ["抖音视频", "抖音", "在抖音，记录美好生活"] },
  { id: "xiaohongshu",
    hosts: ["xiaohongshu.com", "xhslink.com", "xhslink.cn", "rednote.com"],
    shortHosts: ["xhslink.com", "xhslink.cn"],
    source: src5("小红书", "小紅書", "RedNote", "RedNote", "레드노트"),
    type: "post", parse: parseXHS,
    aliases: ["rednote"],
    placeholderTitles: ["小红书", "小紅書", "rednote"] },
  { id: "wechat", hosts: ["mp.weixin.qq.com"],
    source: src5("微信公众号", "微信公眾號", "WeChat Official Account",
                 "WeChat公式アカウント", "위챗 공식 계정"),
    type: "post", parse: parseWechat,
    aliases: ["微信", "WeChat"],
    placeholderTitles: ["微信公众号", "微信公众号文章", "微信文章 (需验证)"] },
  { id: "weibo", hosts: ["weibo.com", "weibo.cn", "t.cn"],
    shortHosts: ["t.cn"],
    source: src5("微博", "微博", "Weibo", "Weibo", "웨이보"),
    type: "post", parse: parseWeibo,
    placeholderTitles: ["微博正文", "微博", "无法解析ID"] }
];

function hostMatches(host, entry) {
  return host === entry || host.slice(-(entry.length + 1)) === "." + entry;
}
function matchPlatform(host) {
  if (!host) return null;
  for (var i = 0; i < PLATFORMS.length; i++) {
    var hosts = PLATFORMS[i].hosts;
    for (var h = 0; h < hosts.length; h++) {
      if (hostMatches(host, hosts[h])) return PLATFORMS[i];
    }
  }
  return null;
}
function needsResolve(platform, host) {
  if (!platform) return true; // 未知 host：可能是任意短链
  var shorts = platform.shortHosts || [];
  for (var i = 0; i < shorts.length; i++) {
    if (hostMatches(host, shorts[i])) return true;
  }
  return false;
}
function localizedSource(platform, lang) {
  return platform.source[lang] || platform.source["zh-CN"];
}
function normalizeLang(raw) {
  var s = String(raw || "").trim();
  if (LANGS.indexOf(s) !== -1) return s;
  var low = s.toLowerCase();
  if (low.indexOf("zh") === 0) {
    return /(hant|tw|hk|mo)/.test(low) ? "zh-TW" : "zh-CN";
  }
  if (low.indexOf("en") === 0) return "en-US";
  if (low.indexOf("ja") === 0) return "ja-JP";
  if (low.indexOf("ko") === 0) return "ko-KR";
  return "zh-CN";
}

// ================= deadline / fetch 底座 =================
// 所有网络读取只经 fetchTextT / fetchJsonT / smartFetch：
// 超时 = min(单次上限, 剩余预算)，且覆盖 body 读取全程。
function remaining(ctx) { return ctx.deadline - Date.now(); }

async function fetchBodyT(url, opts, ctx, capMs, asJson) {
  var budget = Math.min(capMs || 8000, remaining(ctx));
  if (budget <= 0) throw new Error("deadline exceeded");
  var ctl = new AbortController();
  var timer = setTimeout(function() { ctl.abort(); }, budget);
  try {
    var o = {}; var ks = Object.keys(opts || {});
    for (var i = 0; i < ks.length; i++) o[ks[i]] = opts[ks[i]];
    o.signal = ctl.signal;
    var res = await fetch(url, o);
    var body = asJson ? await res.json() : await res.arrayBuffer();
    return { status: res.status, headers: res.headers, body: body };
  } finally { clearTimeout(timer); }
}
async function fetchTextT(url, opts, ctx, capMs) {
  var r = await fetchBodyT(url, opts, ctx, capMs, false);
  r.text = new TextDecoder("utf-8").decode(r.body);
  return r;
}
async function fetchJsonT(url, opts, ctx, capMs) {
  var r = await fetchBodyT(url, opts, ctx, capMs, true);
  r.data = r.body;
  return r;
}

var UA = {
  mobile: "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1",
  desktop: "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36",
  twitterbot: "Twitterbot/1.0",
  basic: "Mozilla/5.0"
};

async function smartFetch(url, opts, ctx) {
  opts = opts || {};
  var headers = { "user-agent": UA[opts.ua] || opts.ua || UA.basic };
  var extra = opts.extraHeaders || {};
  var keys = Object.keys(extra);
  for (var i = 0; i < keys.length; i++) headers[keys[i]] = extra[keys[i]];
  var r = await fetchBodyT(url, { headers: headers }, ctx,
                           opts.timeoutMs || 7000, false);
  var ct = (r.headers.get("content-type") || "").toLowerCase();
  var csMatch = ct.match(/charset\s*=\s*([a-z0-9_-]+)/i);
  var candidates = [];
  if (csMatch) candidates.push(csMatch[1].toLowerCase());
  if (opts.charset) candidates.push(opts.charset);
  candidates.push("utf-8");
  for (var c = 0; c < candidates.length; c++) {
    try { return new TextDecoder(candidates[c]).decode(r.body); } catch (e) {}
  }
  return new TextDecoder("utf-8").decode(r.body);
}

// ================= 短链解析（deadline 内） =================
async function resolveShortLink(url, ctx, platform) {
  var current = url;
  for (var i = 0; i < 5 && remaining(ctx) > 300; i++) {
    if (/\/(discovery\/item|explore)\//.test(current)) break;
    try {
      var headers = { "User-Agent": UA.mobile };
      if (platform && platform.id === "weibo") {
        headers["User-Agent"] =
          "Mozilla/5.0 (compatible; Googlebot/2.1; +http://www.google.com/bot.html)";
        headers["Referer"] = "https://weibo.com/";
      } else if (platform && platform.id === "qq-music") {
        headers["Referer"] = "https://y.qq.com/";
      }
      var res = await fetchTextT(current,
        { method: "GET", redirect: "manual", headers: headers }, ctx, 4000);
      var loc = res.headers.get("location");
      if (loc) {
        var next = new URL(loc, current).href;
        if (next.indexOf("login.php") !== -1 ||
            next.indexOf("passport.weibo.com") !== -1) break;
        current = next;
        continue;
      }
      var text = res.text || "";
      var jsJump =
        text.match(/location\.href\s*=\s*["']([^"']+)["']/i) ||
        text.match(/location\.replace\(["']([^"']+)["']\)/i) ||
        text.match(/window\.location\s*=\s*["']([^"']+)["']/i);
      if (jsJump && jsJump[1]) {
        current = new URL(jsJump[1], current).href;
        continue;
      }
      var decodeJump = text.match(/decodeURIComponent\(["']([^"']+)["']\)/i);
      if (decodeJump && decodeJump[1]) {
        try {
          var decoded = decodeURIComponent(decodeJump[1]);
          if (decoded.indexOf("http") === 0) { current = decoded; continue; }
        } catch (e) {}
      }
      var songmidMatch = text.match(/songmid=([a-zA-Z0-9]+)/i);
      if (songmidMatch && songmidMatch[1]) {
        return "https://y.qq.com/n/ryqq/songDetail/" + songmidMatch[1];
      }
      break;
    } catch (e) { break; }
  }
  return current;
}

// ================= QQ 音乐 =================
async function parseQQMusic(finalUrl, originalUrl, ctx) {
  var songmid = extractQQId(originalUrl) || extractQQId(finalUrl);
  var wxUA = UA.mobile + " MicroMessenger/8.0.42";
  if (songmid) {
    try {
      var r = await fetchJsonT("https://u.y.qq.com/cgi-bin/musicu.fcg", {
        method: "POST",
        headers: { "Content-Type": "application/json",
                   "Referer": "https://y.qq.com/", "User-Agent": wxUA },
        body: JSON.stringify({
          comm: { ct: 24, cv: 0 },
          songinfo: {
            module: "music.pf_song_detail_svr",
            method: "get_song_detail_yqq",
            param: songmid.indexOf("id:") === 0
              ? { song_id: Number(songmid.slice(3)) } : { song_mid: songmid }
          }
        })
      }, ctx, 7000);
      var track = r.data && r.data.songinfo && r.data.songinfo.data &&
        (r.data.songinfo.data.track_info || r.data.songinfo.data.song_info);
      if (track && (track.name || track.title)) {
        var singers = (track.singer || track.singer_list || [])
          .map(function(s) { return s.name || s.title; })
          .filter(function(v) { return v; }).join("/");
        return {
          title: track.name || track.title,
          subtitle: singers,
          cover: track.album && track.album.mid
            ? "https://y.gtimg.cn/music/photo_new/T002R300x300M000" +
              track.album.mid + ".jpg" : "",
          url: finalUrl
        };
      }
    } catch (e) {}
  }
  try {
    var html = await smartFetch(finalUrl, { ua: wxUA }, ctx);
    var title = (getMeta(html, "og:title") || getTitle(html))
      .replace(/\s*-\s*QQ音乐.*/i, "").replace(/ - 千万正版音乐.*/, "").trim();
    return { title: title, subtitle: getMeta(html, "og:description") || "",
             cover: fixUrl(getMeta(html, "og:image") || ""), url: finalUrl };
  } catch (e) {
    return { title: "", subtitle: "", cover: "", url: finalUrl };
  }
}

function extractQQId(url) {
  if (!url) return null;
  try {
    var u = new URL(url);
    var mid = u.searchParams.get("songmid") ||
              u.searchParams.get("media_mid") || u.searchParams.get("mid");
    if (mid) return mid;
    var sid = u.searchParams.get("songid");
    if (sid && /^\d+$/.test(sid)) return "id:" + sid;
    var parts = u.pathname.split('/');
    for (var i = 0; i < parts.length; i++) {
      if ((parts[i] === 'songDetail' || parts[i] === 'song') && parts[i + 1]) {
        return parts[i + 1];
      }
    }
    var midMatch = url.match(/[a-zA-Z0-9]{14,}/);
    return midMatch ? midMatch[0] : null;
  } catch (e) {
    var raw = url.match(/songmid=([a-zA-Z0-9]+)/i) ||
              url.match(/mid=([a-zA-Z0-9]+)/i);
    return raw ? raw[1] : null;
  }
}

// ================= Spotify =================
async function parseSpotify(url, originalUrl, ctx) {
  var html = await smartFetch(url, { ua: "twitterbot" }, ctx);
  var ogTitle = cleanText(getMeta(html, "og:title") || "");
  var ogDesc = getMeta(html, "og:description") || "";
  var cover = getMeta(html, "og:image") || "";

  var title = ogTitle.replace(/\s*\|\s*Spotify$/i, "").trim();
  var subtitle = "";
  // "Title - song and lyrics by Artist" / "Title - album by Artist"
  var byMatch = title.match(
    /^(.*?)\s+-\s+(?:song|album|single|ep|playlist)(?:\s+and\s+lyrics)?\s+by\s+(.+)$/i);
  if (byMatch) {
    title = byMatch[1].trim();
    subtitle = byMatch[2].trim();
  } else if (ogDesc.indexOf("·") !== -1 || ogDesc.indexOf("•") !== -1) {
    var parts = ogDesc.split(/[·•|]/).map(function(p) { return p.trim(); });
    var filtered = parts.filter(function(p) {
      var lowP = p.toLowerCase(), lowTitle = title.toLowerCase();
      return p && lowP !== "spotify" && lowP !== lowTitle &&
        !/^(Song|Album|Single|EP|Playlist|Artist)$/i.test(p) &&
        !/^\d{4}$/.test(p);
    });
    subtitle = filtered.length ? filtered[0] : "";
  }
  return { title: title, subtitle: subtitle, cover: cover, url: url };
}

// ================= 微博 =================
async function parseWeibo(url, originalUrl, ctx) {
  var wid = "";
  var m = url.match(/\/(?:status|detail)\/([A-Za-z0-9]{6,})/);
  if (m) wid = m[1];
  else {
    try { wid = new URL(url).searchParams.get("id") || ""; } catch (e) {}
    if (!wid) wid = url.split('/').pop().split('?')[0];
  }
  if (!wid || wid === "login.php") {
    return { title: "", subtitle: "", cover: "", url: url };
  }
  try {
    var r = await fetchJsonT("https://m.weibo.cn/statuses/show?id=" + wid, {
      headers: { "User-Agent": UA.mobile,
                 "Referer": "https://m.weibo.cn/status/" + wid,
                 "X-Requested-With": "XMLHttpRequest" }
    }, ctx, 7000);
    var data = r.data;
    if (data && data.ok === 1 && data.data) {
      var post = data.data.retweeted_status || data.data;
      var content = cleanText(post.text_raw || post.text || "");
      var cover = "";
      if (post.pic_ids && post.pic_ids.length) {
        cover = "https://wx1.sinaimg.cn/large/" + post.pic_ids[0] + ".jpg";
      } else if (post.pics && post.pics.length) {
        cover = (post.pics[0].large && post.pics[0].large.url) || post.pics[0].url;
      } else if (post.page_info && post.page_info.page_pic) {
        cover = post.page_info.page_pic.url || "";
      }
      return { title: content.substring(0, 80),
               subtitle: (post.user && post.user.screen_name) || "",
               cover: fixUrl(cover), url: "https://weibo.com/detail/" + wid };
    }
  } catch (e) {}
  try {
    var html = await smartFetch("https://m.weibo.cn/status/" + wid,
                                { ua: "mobile" }, ctx);
    var ogDesc = getMeta(html, "og:description") || getMeta(html, "description");
    var screenName = html.match(/"screen_name":\s*"([^"]+)"/);
    return { title: cleanText(ogDesc).substring(0, 80),
             subtitle: screenName ? screenName[1] : "",
             cover: getMeta(html, "og:image") || "",
             url: "https://weibo.com/detail/" + wid };
  } catch (e) {
    return { title: "", subtitle: "", cover: "", url: url };
  }
}

// ================= 通用网页 =================
async function parseGenericEnhanced(url, ctx) {
  var uaList = [UA.mobile, UA.desktop, UA.twitterbot];
  for (var u = 0; u < uaList.length && remaining(ctx) > 300; u++) {
    try {
      var html = await smartFetch(url, {
        ua: uaList[u],
        extraHeaders: { "Accept": "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8" }
      }, ctx);
      var data = extractGeneric(html, url);
      if (cleanText(data.title)) {
        return { title: data.title, subtitle: data.subtitle || "",
                 cover: data.cover || "", url: url };
      }
    } catch (e) {}
  }
  return { title: "", subtitle: "", cover: "", url: url };
}

function extractGeneric(html, baseUrl) {
  var title = "", subtitle = "", cover = "";
  var jsPatterns = [/window\.__NEXT_DATA__\s*=\s*(\{.*?\});/,
    /window\.__NUXT__\s*=\s*(\{.*?\});/,
    /window\.__INITIAL_STATE__\s*=\s*(\{.*?\});/,
    /window\.__DATA__\s*=\s*(\{.*?\});/,
    /var\s+msg_title\s*=\s*['"]([^'"]+)['"]/,
    /var\s+title\s*=\s*['"]([^'"]+)['"]/];
  for (var i = 0; i < jsPatterns.length; i++) {
    var match = html.match(jsPatterns[i]);
    if (match && match[1]) {
      try {
        var j = JSON.parse(match[1]);
        var pp = j.props && j.props.pageProps;
        title = str(j.title) || str(j.name) || (pp && str(pp.title)) || "";
        subtitle = str(j.description) || str(j.subtitle) ||
                   (pp && str(pp.description)) || "";
        cover = str(j.image) || str(j.cover) || (pp && str(pp.image)) || "";
      } catch (e) { title = match[1]; }
      if (title) break;
    }
  }
  if (!title) title = getMeta(html, "og:title") || getMeta(html, "twitter:title") || "";
  if (!subtitle) subtitle = getMeta(html, "og:description") || getMeta(html, "twitter:description") || "";
  if (!cover) cover = getMeta(html, "og:image") || getMeta(html, "twitter:image") || "";
  if (!title) title = getTitle(html);
  if (cover && cover.indexOf("//") !== 0 && cover.indexOf("http") !== 0) {
    try {
      var base = new URL(baseUrl);
      cover = base.origin + (cover.indexOf("/") === 0 ? "" : "/") + cover;
    } catch (e) {}
  }
  return { title: title, subtitle: subtitle, cover: cover };
}
function str(v) { return typeof v === "string" ? v : ""; }

// ================= Apple Music（五语 og 通用拆分） =================
async function parseAppleMusic(url, originalUrl, ctx) {
  var acceptLang = { "zh-CN": "zh-CN,zh;q=0.9", "zh-TW": "zh-TW,zh;q=0.9",
    "en-US": "en-US,en;q=0.9", "ja-JP": "ja-JP,ja;q=0.9",
    "ko-KR": "ko-KR,ko;q=0.9" }[ctx.lang] || "zh-CN";
  var html = await smartFetch(url, {
    ua: "mobile", charset: "utf-8",
    extraHeaders: { "Accept-Language": acceptLang }
  }, ctx);
  var raw = cleanText(getMeta(html, "og:title") || "")
    .replace(/^[‎‏\s]+/, "");
  var desc = cleanText(getMeta(html, "og:description") || "");
  var cover = fixUrl(getMeta(html, "og:image") || "");
  if (!raw) return { title: "", subtitle: "", cover: cover, url: url };
  var split = splitAppleTitle(raw);
  if (split) {
    return { title: split.title, subtitle: split.artist,
             cover: cover, url: url };
  }
  // 拆不出作者：标题去平台尾巴，作者尝试 og:description 首段
  var title = raw.replace(/\s*(?:on|在|上|で|에서)?\s*Apple\s*Music.*$/i, "")
                 .replace(/^Apple\s*Music\s*(?:上|で|에서)?\s*/i, "").trim();
  var artist = "";
  if (desc && desc.toLowerCase().indexOf("apple music") === -1) {
    artist = desc.split(/[·•|]/)[0].trim();
    if (artist === title || artist.length > 60) artist = "";
  }
  return { title: title, subtitle: artist, cover: cover, url: url };
}

// 各语区 og:title 形态（cn/tw/en/ja/kr 通用，不依赖链接地区与请求语言）
function splitAppleTitle(raw) {
  var m;
  // 简/繁: Apple Music 上的 {artist} 的歌曲《{title}》/「{title}」
  m = raw.match(/Apple\s*Music\s*上的?\s*(.*?)\s*的(?:歌曲|单曲|單曲|专辑|專輯|EP|内容|內容)?\s*[《「"“](.*?)[》」"”]/i);
  if (m) return { artist: m[1].trim(), title: m[2].trim() };
  // 简/繁无书名号: {artist} 的歌曲 {title} - Apple Music
  m = raw.match(/^(.*?)\s*的(?:歌曲|单曲|單曲|专辑|專輯|EP)\s+(.*?)\s*-\s*Apple\s*Music/i);
  if (m) return { artist: m[1].trim(), title: m[2].trim() };
  // 日: Apple Musicで{artist}の「{title}」を聴く / Apple Musicの{artist}の「{title}」
  m = raw.match(/Apple\s*Music\s*(?:で|の)\s*(.*?)\s*の\s*[「『](.*?)[」』]/i);
  if (m) return { artist: m[1].trim(), title: m[2].trim() };
  // 日: 「{title}」{artist} - Apple Music（分隔符可有可无）
  m = raw.match(/^[「『](.*?)[」』]\s*[-–—]?\s*(.*?)\s*-\s*Apple\s*Music/i);
  if (m) return { title: m[1].trim(), artist: m[2].trim() };
  // 韩: Apple Music에서 {artist}의 "{title}" 감상하기 / '{title}'
  m = raw.match(/Apple\s*Music\s*에서\s*(.*?)\s*의\s*["'“‘](.*?)["'”’]/i);
  if (m) return { artist: m[1].trim(), title: m[2].trim() };
  // 英: {title} by {artist} on Apple Music（含 "- Single by" 等尾缀）
  m = raw.match(/^(.*?)(?:\s+-\s+(?:Single|EP|Album))?\s+by\s+(.*?)\s+on\s+Apple\s*Music/i);
  if (m) return { title: m[1].trim(), artist: m[2].trim() };
  // 英/通用: {title} - {artist} - Apple Music
  m = raw.match(/^(.*?)\s+-\s+(.*?)\s+-\s+Apple\s*Music$/i);
  if (m) return { title: m[1].trim(), artist: m[2].trim() };
  return null;
}

// ================= 网易云音乐 =================
async function parseNetease(url, originalUrl, ctx) {
  // 官方 API 优先（id 可从 song?id= / #/song?id= / 路径取）
  var idMatch = (url + " " + (originalUrl || ""))
    .match(/(?:song\?id=|[?&#]id=|\/song\/)(\d+)/);
  if (idMatch) {
    try {
      var r = await fetchJsonT(
        "https://music.163.com/api/song/detail/?id=" + idMatch[1] +
        "&ids=%5B" + idMatch[1] + "%5D",
        { headers: { "User-Agent": UA.mobile,
                     "Referer": "https://music.163.com/" } }, ctx, 6000);
      var song0 = r.data && r.data.songs && r.data.songs[0];
      if (song0 && song0.name) {
        return {
          title: song0.name,
          subtitle: (song0.artists || [])
            .map(function(a) { return a.name; })
            .filter(function(v) { return v; }).join("/"),
          cover: (song0.album && (song0.album.picUrl || song0.album.blurPicUrl)) || "",
          url: url
        };
      }
    } catch (e) {}
  }
  var html = await smartFetch(url, { charset: "gbk" }, ctx);
  var og = getMeta(html, "og:title") || getMeta(html, "twitter:title") || "";
  var cover = getMeta(html, "og:image") || "";
  var isGarbled = og && /[\uFFFD\uE000-\uF8FF]/.test(og);
  var song = "", artist = "";
  function splitDash(s) {
    var parts = String(s || "").split(" - ").map(function(x) { return x.trim(); })
      .filter(function(x) { return x && x !== "undefined" && x !== "null"; });
    return parts;
  }
  if (og && !isGarbled) {
    var parts = splitDash(og);
    song = parts[0] || ""; artist = parts[1] || "";
  }
  if (!song) {
    var desc = getMeta(html, "description") || "";
    if (desc && desc !== og) {
      var dps = splitDash(desc);
      song = dps[0] || ""; artist = dps[1] || "";
    }
  }
  if (!song) {
    var tm = getTitle(html);
    if (tm) {
      var ps = splitDash(tm.replace(/["']/g, "")
        .replace(/\s*-\s*网易云音乐.*$/i, ""));
      song = ps[0] || ""; artist = ps[1] || "";
    }
  }
  return { title: song, subtitle: artist, cover: cover, url: url };
}

// ================= 哔哩哔哩（多路并行竞速，取最优） =================
// 2026-12-30 CF 出口实测：api/www/m/app/search/passport/live/vc/TV 等
// bilibili 域全数 412 风控页（3286B「出错啦」，验证码门），与 UA/Referer/
// buvid3 cookie/WBI 签名无关；Browser Rendering 真 Chrome（quickAction
// content）同得 412，系 CF 出口 IP 段被 WAF 整段拒绝，非指纹问题。
// 镜像 bilibilibb/vxbilibili 上游同被挡（500/404），第三方解析/代理
// （injahow/microlink/allorigins/codetabs/jina 等）同灭或限流。
// 故不再串行逐路耗 deadline：四路并行、各自短上限，任一路在 WAF
// 松动时恢复即可命中；全灭时 unresolved 快速返回（原串行约 10.7s）。
// pagelist 防护弱于 view（非 CF 出口实测 view 412 而 pagelist 200），
// 作标题兜底（仅分 P 名，无 UP 主/封面，rank 最低）。
async function parseBilibili(url, originalUrl, ctx) {
  var hay = url + " " + (originalUrl || "");
  var bvMatch = hay.match(/BV[0-9a-zA-Z]{10}/) || hay.match(/BV[0-9a-zA-Z]+/);
  var avMatch = hay.match(/\/video\/av(\d+)/i);
  var bv = bvMatch ? bvMatch[0] : null;
  if (!bv && !avMatch) return { title: "", subtitle: "", cover: "", url: url };
  var idQuery = bv ? "bvid=" + bv : "aid=" + avMatch[1];
  var canon = "https://www.bilibili.com/video/" +
              (bv || ("av" + avMatch[1]));

  function attempt(rank, fn) {
    return (async function() {
      try {
        var r = await fn();
        if (r && cleanText(r.title)) { r.rank = rank; return r; }
      } catch (e) {}
      return null;
    })();
  }
  var tasks = [
    // rank 0 官方 view：标题+UP主+封面全有
    attempt(0, async function() {
      var r = await fetchJsonT(
        "https://api.bilibili.com/x/web-interface/view?" + idQuery,
        { headers: { "User-Agent": UA.desktop, "Accept": "application/json" } },
        ctx, 5000);
      var d = r.data;
      if (d && d.code === 0 && d.data && d.data.title) {
        return { title: d.data.title,
                 subtitle: (d.data.owner && d.data.owner.name) || "",
                 cover: d.data.pic || "",
                 url: "https://www.bilibili.com/video/" +
                      (d.data.bvid || bv || ("av" + avMatch[1])) };
      }
      return null;
    })
  ];
  if (bv) {
    // rank 1 官方页面 OG：标题+封面
    tasks.push(attempt(1, async function() {
      var html = await smartFetch(canon + "/",
        { ua: "twitterbot", timeoutMs: 5000 }, ctx);
      var t = cleanBiliTitle(getMeta(html, "og:title") || "");
      return t ? { title: t, subtitle: "",
                   cover: getMeta(html, "og:image") || "", url: canon } : null;
    }));
    // rank 2 镜像 OG：标题+封面（上游恢复时命中，上限最短防拖尾）
    tasks.push(attempt(2, async function() {
      var html = await smartFetch(
        "https://bilibilibb.com/video/" + bv + "/pic",
        { ua: "twitterbot", timeoutMs: 3500 }, ctx);
      var t = cleanBiliTitle(getMeta(html, "og:title") || "");
      return t ? { title: t, subtitle: "",
                   cover: getMeta(html, "og:image") || "", url: canon } : null;
    }));
    // rank 3 pagelist：仅标题（分 P 名）
    tasks.push(attempt(3, async function() {
      var r = await fetchJsonT(
        "https://api.bilibili.com/x/player/pagelist?bvid=" + bv,
        { headers: { "User-Agent": UA.desktop } }, ctx, 5000);
      var d = r.data;
      var part = d && d.code === 0 && d.data && d.data[0] && d.data[0].part;
      return part ? { title: part, subtitle: "", cover: "", url: canon } : null;
    }));
  }
  var results = (await Promise.all(tasks))
    .filter(function(r) { return r; })
    .sort(function(a, b) { return a.rank - b.rank; });
  if (!results.length) {
    // 全灭：空标题交中央后处理判 error + 短缓存，不造占位标题
    return { title: "", subtitle: "", cover: "", url: url };
  }
  var best = results[0];
  for (var i = 1; i < results.length; i++) {
    if (!best.subtitle && results[i].subtitle) best.subtitle = results[i].subtitle;
    if (!best.cover && results[i].cover) best.cover = results[i].cover;
  }
  return { title: best.title, subtitle: best.subtitle || "",
           cover: best.cover || "", url: best.url || canon };
}
function cleanBiliTitle(t) {
  var title = cleanText(t).replace(/\s*[|_-]\s*哔哩哔哩.*$/i, "").trim();
  if (!title || /^(出错啦|Error|视频去哪了)/i.test(title)) return "";
  return title;
}

// ================= 小红书 =================
async function parseXHS(url, originalUrl, ctx) {
  var candidates = [url];
  if (originalUrl && originalUrl !== url) candidates.push(originalUrl);
  try {
    var u = new URL(url);
    if (hostMatches(u.hostname, "xiaohongshu.com")) {
      candidates.push("https://www.rednote.com" + u.pathname + u.search);
    }
    var idm = u.pathname.match(/\/(?:discovery\/item|explore)\/([0-9a-fA-F]{24})/);
    if (idm) {
      candidates.push("https://www.xiaohongshu.com/explore/" + idm[1] + u.search);
    }
  } catch (e) {}
  // CF 出口移动 UA 撞登录墙（300011）时，爬虫 UA 常拿到 OG 面
  var attempts = [];
  for (var a = 0; a < candidates.length; a++) attempts.push([candidates[a], UA.mobile]);
  attempts.push([candidates[0], UA.twitterbot]);
  attempts.push([candidates[0], "facebookexternalhit/1.1"]);
  var seen = {};
  for (var c = 0; c < attempts.length && remaining(ctx) > 300; c++) {
    var key = attempts[c][0] + "|" + attempts[c][1];
    if (seen[key]) continue;
    seen[key] = 1;
    try {
      var res = await fetchTextT(attempts[c][0], {
        headers: { "user-agent": attempts[c][1],
                   "referer": "https://www.xiaohongshu.com/explore" }
      }, ctx, 6000);
      var html = res.text || "";
      if (html.indexOf("website-login") !== -1 ||
          html.indexOf("error_code=300011") !== -1) continue;
      var match = html.match(/window\.__INITIAL_STATE__\s*=\s*(\{.*?\})<\/script>/);
      if (match) {
        var js = safeJSON(match[1]);
        if (js) { var d = extractState(js); if (d.title) return d; }
      }
      match = html.match(/window\.__GLOBAL__\s*=\s*(\{.*?\})<\/script>/);
      if (match) {
        var js2 = safeJSON(match[1]);
        if (js2) { var d2 = extractGlobal(js2); if (d2.title) return d2; }
      }
      var ogTitle = cleanText(getMeta(html, "og:title") || "")
        .replace(/\s*-\s*(rednote|小红书).*$/i, "").trim();
      if (ogTitle && ogTitle.indexOf("global lifestyle") === -1) {
        var nick = html.match(/"nickname":"([^"]+)"/);
        return { title: ogTitle, subtitle: (nick && nick[1]) || "",
                 cover: getMeta(html, "og:image") || "", url: url };
      }
      var t = getTitle(html).replace(/\s*-\s*(rednote|小红书).*$/i, "").trim();
      if (t && t.indexOf("小红书") === -1 &&
          t.indexOf("global lifestyle") === -1) {
        return { title: t, subtitle: "",
                 cover: getMeta(html, "og:image") || "", url: url };
      }
    } catch (e) {}
  }
  return { title: "", subtitle: "", cover: "", url: url };
}

function extractState(json) {
  try {
    var nm = json && json.note && json.note.noteDetailMap;
    if (!nm) return empty();
    var keys = Object.keys(nm);
    if (!keys.length) return empty();
    var note = nm[keys[0]].note;
    if (!note) return empty();
    return { title: note.title || "",
             subtitle: (note.user && note.user.nickname) || "",
             cover: (note.imageList && note.imageList[0] &&
                     note.imageList[0].urlDefault) || "" };
  } catch (e) { return empty(); }
}
function extractGlobal(json) {
  try {
    var note = json && json.note;
    if (!note || !note.title) return empty();
    return { title: note.title || "",
             subtitle: (note.user && note.user.nickname) || "",
             cover: (note.images && note.images[0] && note.images[0].url) || "" };
  } catch (e) { return empty(); }
}

// ================= 抖音（OG 作者优先，第三方 API 回落） =================
async function parseDouyin(url, originalUrl, ctx) {
  var title = "", author = "", cover = "";
  // 1) 分享页 OG：og:title 多为文案，作者在 og:description / 内嵌 JSON
  try {
    var html = await smartFetch(url, { ua: "mobile" }, ctx);
    title = cleanDouyinTitle(getMeta(html, "og:title") || getTitle(html));
    cover = getMeta(html, "og:image") || "";
    author = extractDouyinAuthor(html);
    // 分享页实测无 OG（2026-12-30 真样本
    // v.douyin.com/zrK5WwnPbIE）：文案在内嵌
    // JSON desc、封面在 cover.url_list，OG 路
    // 恒空标题。desc 首行认标题、url_list 首
    // 项认封面（\u002F 转义先还原）。
    if (!title) {
      var dm = html.match(/"desc"\s*:\s*"((?:[^"\\]|\\.)*)"/);
      if (dm) {
        try {
          title = cleanDouyinTitle(
            JSON.parse('"' + dm[1] + '"')
              .split("\n")[0]);
        } catch (e) {}
      }
    }
    if (!cover) {
      var cm = html.match(
        /"cover"\s*:\s*\{[^}]*"url_list"\s*:\s*\[\s*"([^"]+)"/);
      if (cm) {
        cover = cm[1].replace(/\\u002[fF]/g, "/")
                     .replace(/\\\//g, "/");
      }
    }
  } catch (e) {}
  // 2) 第三方 API 回落补缺（作者字段多名尝试）
  if ((!title || !author || !cover) && remaining(ctx) > 300) {
    try {
      var r = await fetchJsonT(
        "https://api.udou.cn/query/dy?url=" +
          encodeURIComponent(originalUrl || url),
        { headers: { "user-agent": UA.basic } }, ctx, 6000);
      var d = r.data;
      if (d && d.code === 0 && d.data) {
        if (!title) title = cleanDouyinTitle(d.data.work_title || d.data.title || "");
        if (!cover) cover = d.data.work_cover || d.data.cover || "";
        if (!author) {
          author = d.data.author || d.data.author_name || d.data.nickname ||
                   d.data.user_name || d.data.author_nickname || "";
        }
      }
    } catch (e) {}
  }
  return { title: title, subtitle: author, cover: cover, url: url };
}
function cleanDouyinTitle(t) {
  var title = cleanText(t)
    .replace(/\s*[-|]\s*抖音.*$/, "")
    .replace(/^在抖音，记录美好生活$/, "").trim();
  return title;
}
function extractDouyinAuthor(html) {
  var desc = cleanText(getMeta(html, "og:description") || "");
  // og:description 常见形态: "{作者}：{文案}" / "{作者}的抖音视频"
  var m = desc.match(/^([^：:]{1,30})[：:]/);
  if (m && m[1].indexOf("抖音") === -1) return m[1].trim();
  m = desc.match(/^(.{1,30}?)的抖音/);
  if (m) return m[1].trim();
  var nick = html.match(/"nickname"\s*:\s*"([^"]+)"/) ||
             html.match(/"author_name"\s*:\s*"([^"]+)"/) ||
             html.match(/"user_name"\s*:\s*"([^"]+)"/);
  if (nick) {
    try { return decodeURIComponent(JSON.parse('"' + nick[1] + '"')); }
    catch (e) { return nick[1]; }
  }
  return "";
}

// ================= 微信公众号 =================
async function parseWechat(url, originalUrl, ctx) {
  try {
    if (url.indexOf("appmsgcaptcha") !== -1) {
      var target = new URL(url).searchParams.get("target_url");
      if (target) url = decodeURIComponent(target);
    }
    var r = await fetchTextT(url, {
      headers: {
        "User-Agent": UA.mobile,
        "Accept": "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8",
        "Cookie": "rewardsn=; wxtokenkey=777;"
      }
    }, ctx, 8000);
    var html = r.text || "";
    if (html.indexOf("appmsgcaptcha") !== -1 || html.indexOf("验证码") !== -1) {
      return { title: "", subtitle: "", cover: "", url: url, error: "captcha" };
    }
    var titleM = html.match(/var\s+msg_title\s*=\s*['"]([^'"]+)['"]/);
    var title = (titleM && titleM[1]) || getMeta(html, "og:title") || "";
    var subtitleCandidates = [
      (html.match(/var\s+nickname\s*=\s*['"]([^'"]+)['"]/) || [])[1],
      (html.match(/id=["']js_name["'][^>]*>\s*([^<]+)/) || [])[1],
      (html.match(/<strong[^>]*class=["']profile_nickname["'][^>]*>\s*([^<]+)/) || [])[1],
      (html.match(/var\s+user_name\s*=\s*['"]([^'"]+)['"]/) || [])[1]
    ];
    var subtitle = "";
    for (var i = 0; i < subtitleCandidates.length; i++) {
      var cand = subtitleCandidates[i];
      if (cand && cand.trim() && cand.trim().indexOf("wxid_") !== 0) {
        subtitle = cand.trim();
        break;
      }
    }
    var coverM = html.match(/var\s+msg_cdn_url\s*=\s*['"]([^'"]+)['"]/);
    var cover = (coverM && coverM[1]) || getMeta(html, "og:image") || "";
    return { title: cleanText(title), subtitle: cleanText(subtitle),
             cover: fixUrl(cover), url: url };
  } catch (e) {
    return { title: "", subtitle: "", cover: "", url: url };
  }
}

// ================= 图片代理 =================
async function handleImage(request) {
  var ref = new URL(request.url);
  var imgUrl = ref.searchParams.get("url");
  if (!imgUrl) return new Response("missing", { status: 400 });
  var host = getHostname(imgUrl);
  var referer = "https://www.google.com/";
  var userAgent = UA.mobile;
  if (hostMatches(host, "sinaimg.cn") || hostMatches(host, "weibo.cn")) {
    referer = "https://weibo.com/";
  } else if (hostMatches(host, "bilibili.com") || hostMatches(host, "hdslb.com")) {
    referer = "https://www.bilibili.com/";
  } else if (hostMatches(host, "xhscdn.com") || hostMatches(host, "xiaohongshu.com")) {
    referer = "https://www.xiaohongshu.com/";
  } else if (hostMatches(host, "music.163.com") || hostMatches(host, "126.net")) {
    referer = "https://music.163.com/";
  } else if (hostMatches(host, "y.qq.com") || hostMatches(host, "qqmusic.qq.com") ||
             hostMatches(host, "gtimg.cn") || hostMatches(host, "qpic.cn")) {
    referer = "https://y.qq.com/";
  }
  // 超时只管到响应头（body 流式转发不掐断）
  var ctl = new AbortController();
  var timer = setTimeout(function() { ctl.abort(); }, 10000);
  try {
    var res = await fetch(imgUrl, {
      headers: { "Referer": referer, "User-Agent": userAgent },
      signal: ctl.signal
    });
    return new Response(res.body, {
      status: res.status,
      headers: { "Content-Type": res.headers.get("Content-Type") || "image/jpeg",
                 "Cache-Control": "public, max-age=86400",
                 "Access-Control-Allow-Origin": "*" }
    });
  } catch (e) {
    return new Response("upstream error", { status: 502 });
  } finally { clearTimeout(timer); }
}

// ================= 通用工具 =================
async function parseOG(url, ctx) {
  try {
    var html = await smartFetch(url, { timeoutMs: 5000 }, ctx);
    return { title: getMeta(html, "og:title") || getTitle(html),
             subtitle: getMeta(html, "og:description"),
             cover: getMeta(html, "og:image") };
  } catch (e) { return {}; }
}

function getMeta(html, key) {
  var escaped = escapeRegExp(key);
  var re1 = new RegExp('<meta[^>]+(?:property|name)=["\']' + escaped +
                       '["\'][^>]+content=["\']([^"\']+)["\']', "i");
  var m = html.match(re1);
  if (m) return decodeHtmlEntities(m[1]);
  var re2 = new RegExp('<meta[^>]+content=["\']([^"\']+)["\'][^>]+(?:property|name)=["\']' +
                       escaped + '["\']', "i");
  var m2 = html.match(re2);
  if (m2) return decodeHtmlEntities(m2[1]);
  return "";
}
function getTitle(html) {
  var m = html.match(/<title>([\s\S]*?)<\/title>/i);
  return m ? cleanText(m[1]) : "";
}
function cleanText(s) {
  if (s === null || s === undefined) return "";
  return decodeHtmlEntities(String(s))
    .replace(/\\x26/g, "&")
    .replace(/<[^>]+>/g, "")
    .replace(/\s+/g, " ")
    .trim();
}
function decodeHtmlEntities(s) {
  return String(s || "")
    .replace(/&nbsp;/g, " ")
    .replace(/&lt;/g, "<")
    .replace(/&gt;/g, ">")
    .replace(/&quot;/g, '"')
    .replace(/&#39;/g, "'")
    .replace(/&amp;/g, "&");
}
function safeJSON(s) { try { return JSON.parse(s); } catch (e) { return null; } }
function fixUrl(u) {
  if (!u) return "";
  var s = String(u).trim();
  if (s.indexOf("//") === 0) return "https:" + s;
  if (s.indexOf("http://") === 0) return "https://" + s.slice(7);
  return s;
}
function getHostname(input) {
  try { return new URL(String(input || "")).hostname.toLowerCase(); }
  catch (e) { return ""; }
}
function safeProtocol(input) {
  try { return new URL(String(input || "")).protocol; } catch (e) { return ""; }
}
function hostName(host) { return String(host || "").replace(/^www\./, ""); }
function escapeRegExp(s) {
  return String(s || "").replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
}
function empty() { return { title: "", subtitle: "", cover: "" }; }
function json(data, status) {
  return new Response(JSON.stringify(data), {
    status: status === undefined ? 200 : status,
    headers: { "Content-Type": "application/json; charset=utf-8",
               "Access-Control-Allow-Origin": "*" }
  });
}

// 本地自测导出（Cloudflare Worker 环境无 module，自动跳过）
if (typeof module !== "undefined" && module.exports) {
  module.exports = { PLATFORMS: PLATFORMS, matchPlatform: matchPlatform,
    normalizeLang: normalizeLang, finalize: finalize,
    isPlaceholderTitle: isPlaceholderTitle, splitAppleTitle: splitAppleTitle,
    extractDouyinAuthor: extractDouyinAuthor, handleMeta: handleMeta,
    DEADLINE_MS: DEADLINE_MS };
}

