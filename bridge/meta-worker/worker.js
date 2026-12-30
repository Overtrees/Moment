// 此刻卡片元数据服务
addEventListener('fetch', event => {
  event.respondWith(handleRequest(event.request));
});

async function handleRequest(request) {
  var env = {};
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
    if (url.pathname === "/meta") return handleMeta(request, env);
    if (url.pathname === "/img") return handleImage(request);

    // 根路径返回测试页（方便浏览器测试）
    if (url.pathname === "/" || url.pathname === "") {
      return new Response('<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Meta 服务</title><style>body{font-family:-apple-system,sans-serif;padding:20px;background:#f5f5f7;color:#1a1a1a;max-width:600px;margin:0 auto}input{width:100%;padding:12px 16px;border-radius:999px;border:0.5px solid #ddd;font-size:14px;box-sizing:border-box;outline:none}input:focus{border-color:#007aff}button{margin:10px 0 0;padding:10px 24px;border-radius:999px;border:none;background:#007aff;color:#fff;font-size:15px;font-weight:600;cursor:pointer}pre{background:#fff;border-radius:12px;padding:16px;overflow:auto;font-size:13px;border:0.5px solid rgba(0,0,0,0.08);min-height:60px}.loading{opacity:0.5}.error{color:#ff453a}.tip{font-size:12px;color:#8e8e93;margin:8px 0 0}</style></head><body><h2>🔍 链接元数据服务</h2><input id="u" type="url" placeholder="粘贴链接..." value=""><button onclick="t()">获取元数据</button><pre id="r">粘贴链接后点击按钮</pre><div class="tip">支持：QQ 音乐 / 网易云音乐 / Spotify / Apple Music / 哔哩哔哩 / 小红书 / 通用网页</div><script>async function t(){var u=document.getElementById("u").value.trim();if(!u)return;var e=document.getElementById("r");e.className="loading";e.textContent="请求中...";try{var r=await fetch("/meta?url="+encodeURIComponent(u));var d=await r.json();e.className="";e.textContent=JSON.stringify(d,null,2)}catch(e){e.className="error";e.textContent="错误: "+e.message}};document.getElementById("u").addEventListener("keydown",function(e){if(e.key==="Enter")t()})</script></body></html>', {
        headers: { "content-type": "text/html; charset=utf-8", "access-control-allow-origin": "*" }
      });
    }

    return new Response("Service Running", {
      headers: { "content-type": "text/plain; charset=utf-8", "access-control-allow-origin": "*" }
    });
  }

;

// ================= 主路由 =================
async function handleMeta(request, env) {
  var ref = new URL(request.url);
  var target = ref.searchParams.get("url");

  if (!target) {
    return json({ error: "missing url" }, 400);
  }

  var cacheKey = "meta:v15:" + target;

  var cacheStore = typeof self !== 'undefined' && self.LINK_CACHE ? self.LINK_CACHE : (typeof LINK_CACHE !== 'undefined' ? LINK_CACHE : (env && env.LINK_CACHE));
  if (cacheStore) {
    var cached = await cacheStore.get(cacheKey, {
      type: "json"
    });

    if (cached) return json(cached);
  }

  try {
    var currentUrl = target;

    // 微博独立短链逻辑
    if (isWeiboUrl(target)) {
      currentUrl = await resolveShortLink_Weibo(target, 5);
    } else if (isWechatUrl(target)) {
      // 微信公众号不要提前 resolve
      currentUrl = target;
    } else {
      currentUrl = await resolveShortLink_Default(target, 5);
    }

    var result;

    // 微博独立解析
    if (isWeiboUrl(currentUrl)) {
      result = await parseWeibo(currentUrl);
    } else {
      var host = getHostname(currentUrl);
      var platform = getPlatform(host);

      var resultData;

      if (platform) {
        resultData = await platform.parser(currentUrl, target, env);
      } else {
        resultData = await parseGenericEnhanced(currentUrl);
      }

      var og = (!resultData.title || !resultData.cover)
        ? await parseOG(currentUrl) : {};

      if (!resultData.title) {
        resultData = {
          title: og.title || "",
          subtitle: og.subtitle || "",
          cover: og.cover || ""
        };
      }

      result = {
        title: cleanText(resultData.title) || "未命名页面",
        subtitle: cleanText(resultData.subtitle) || hostName(host),
        cover: fixUrl(resultData.cover || og.cover || ""),
        source: resultData.source || (platform && platform.source) || hostName(host),
        type: (platform && platform.type) || "post",
        url: resultData.url || currentUrl
      };
    }

    if (cacheStore) {
      var failTitles = ["QQ音乐分享", "微博正文", "未命名页面",
        "小红书", "抖音视频", "Bilibili视频", "微信公众号",
        "微信公众号文章", "微信文章 (需验证)"];
      var genericFail =
        result.title.indexOf("rednote (小红书)") === 0 ||
        (!result.cover && failTitles.indexOf(result.title) !== -1);
      var ttl = genericFail ? 60 : 3600;

      await cacheStore.put(
        cacheKey,
        JSON.stringify(result),
        {
          expirationTtl: ttl
        }
      );
    }

    return json(result);
  } catch (e) {
    return json({
      error: e.message || "Internal Error"
    }, 500);
  }
}

// ================= 白名单平台配置 =================
var PLATFORM_MAP = [
  { host: "music.apple.com", source: "Apple Music", type: "music", parser: parseAppleMusic },
  { host: "spotify.com", source: "Spotify", type: "music", parser: parseSpotify },
  { host: "spotify.app.link", source: "Spotify", type: "music", parser: parseSpotify },
  { host: "music.163.com", source: "网易云音乐", type: "music", parser: parseNetease },
  { host: "y.qq.com", source: "QQ音乐", type: "music", parser: parseQQMusic },
  { host: "c.y.qq.com", source: "QQ音乐", type: "music", parser: parseQQMusic },
  { host: "c6.y.qq.com", source: "QQ音乐", type: "music", parser: parseQQMusic },
  { host: "qqmusic.qq.com", source: "QQ音乐", type: "music", parser: parseQQMusic },
  { host: "bilibili.com", source: "哔哩哔哩", type: "video", parser: parseBilibili },
  { host: "b23.tv", source: "哔哩哔哩", type: "video", parser: parseBilibili },
  { host: "b23bb.tv", source: "哔哩哔哩", type: "video", parser: parseBilibili },
  { host: "vxb23.tv", source: "哔哩哔哩", type: "video", parser: parseBilibili },
  { host: "bilibilibb.com", source: "哔哩哔哩", type: "video", parser: parseBilibili },
  { host: "vxbilibili.com", source: "哔哩哔哩", type: "video", parser: parseBilibili },
  { host: "xiaohongshu.com", source: "小红书", type: "post", parser: parseXHS },
  { host: "xhslink.com", source: "小红书", type: "post", parser: parseXHS },
  { host: "xhslink.cn", source: "小红书", type: "post", parser: parseXHS },
  { host: "rednote.com", source: "小红书", type: "post", parser: parseXHS },
  { host: "mp.weixin.qq.com", source: "微信公众号", type: "post", parser: parseWechat },
  { host: "douyin.com", source: "抖音", type: "video", parser: parseDouyin }
];

function getPlatform(host) {
  for (var i = 0; i < PLATFORM_MAP.length; i++) {
    if (host.indexOf(PLATFORM_MAP[i].host) !== -1) return PLATFORM_MAP[i];
  }
  return null;
}

// ================= QQ 音乐增强版 =================
async function parseQQMusic(finalUrl, originalUrl) {
  var songmid = extractQQId(originalUrl) || extractQQId(finalUrl);
  var wxUA = "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1 MicroMessenger/8.0.42";

  if (songmid) {
    // QQ 音乐 API 调用加 5 秒超时，失败则走 smartFetch 后备
    var apiTimeout = new AbortController();
    var apiTimer = setTimeout(function() { apiTimeout.abort(); }, 8000);
    try {
      var apiRes = await fetch("https://u.y.qq.com/cgi-bin/musicu.fcg", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "Referer": "https://y.qq.com/",
          "User-Agent": wxUA
        },
        signal: apiTimeout.signal,
        body: JSON.stringify({
          comm: { ct: 24, cv: 0 },
          songinfo: {
            module: "music.pf_song_detail_svr",
            method: "get_song_detail_yqq",
            param: songmid.indexOf("id:") === 0 ? { song_id: Number(songmid.slice(3)) } : { song_mid: songmid }
          }
        })
      });

      var apiData = await apiRes.json();
      var track = (apiData && apiData.songinfo && apiData.songinfo.data && apiData.songinfo.data.track_info) ||
                  (apiData && apiData.songinfo && apiData.songinfo.data && apiData.songinfo.data.song_info);

      if (track) {
        var singers = (track.singer || track.singer_list || [])
          .map(function(s) { return s.name || s.title; })
          .filter(function(v) { return v; })
          .join("/");

        return {
          title: track.name || track.title,
          subtitle: singers || "QQ音乐",
          cover: track.album && track.album.mid
            ? "https://y.gtimg.cn/music/photo_new/T002R300x300M000" + track.album.mid + ".jpg"
            : "",
          url: finalUrl
        };
      }
    } finally { clearTimeout(apiTimer); }
  }

  try {
    var html = await smartFetch(finalUrl, { ua: wxUA });
    var title = getMeta(html, "og:title") || getTitle(html);
    title = title.replace(/\s*-\s*QQ音乐.*/i, "").replace(/ - 千万正版音乐.*/, "").trim();
    var cover = getMeta(html, "og:image") || "";
    var desc = getMeta(html, "og:description") || "QQ音乐";

    return {
      title: title || "QQ音乐分享",
      subtitle: desc,
      cover: fixUrl(cover),
      url: finalUrl
    };
  } catch (e) {
    return { title: "QQ音乐分享", subtitle: "QQ音乐", cover: "", url: finalUrl };
  }
}

function extractQQId(url) {
  if (!url) return null;
  try {
    var u = new URL(url);
    var mid = u.searchParams.get("songmid") || u.searchParams.get("media_mid") || u.searchParams.get("mid");
    if (mid) return mid;
    var sid = u.searchParams.get("songid");
    if (sid && /^\d+$/.test(sid)) return "id:" + sid;

    var pathParts = u.pathname.split('/');
    for (var i = 0; i < pathParts.length; i++) {
      if ((pathParts[i] === 'songDetail' || pathParts[i] === 'song') && pathParts[i+1]) {
        return pathParts[i+1];
      }
    }
    
    var midMatch = url.match(/[a-zA-Z0-9]{14,}/);
    if (midMatch) return midMatch[0];

    return null;
  } catch (e) {
    var raw = url.match(/songmid=([a-zA-Z0-9]+)/i) || url.match(/mid=([a-zA-Z0-9]+)/i);
    return raw ? raw[1] : null;
  }
}

// ================= Spotify =================
async function parseSpotify(url) {
  var html = await smartFetch(url, { ua: "twitterbot" });
  var ogTitle = getMeta(html, "og:title") || "";
  var ogDesc = getMeta(html, "og:description") || "";
  var cover = getMeta(html, "og:image") || "";

  var title = ogTitle.split(" - ")[0].replace(/on Spotify$/i, "").trim();
  var subtitle = "Spotify"; 

  if (ogDesc.indexOf("·") !== -1) {
    var parts = ogDesc.split(/[·•|]/).map(function(p) { return p.trim(); });
    var filtered = parts.filter(function(p) {
      var lowP = p.toLowerCase();
      var lowTitle = title.toLowerCase();
      var isTitle = lowP === lowTitle || lowTitle.indexOf(lowP) !== -1 || lowP.indexOf(lowTitle) !== -1;
      var isType = /^(Song|Album|Single|EP|Playlist|Artist)$/i.test(p);
      var isYear = /^\d{4}$/.test(p);
      return !isTitle && !isType && !isYear;
    });
    subtitle = filtered.length > 0 ? filtered[0] : parts[0];
  } else {
    var tParts = ogTitle.split(" - ");
    if (tParts.length > 1) subtitle = tParts[1].replace(/on Spotify$/i, "").trim();
  }

  return {
    title: title || ogTitle,
    subtitle: subtitle,
    cover: cover,
    source: "Spotify",
    type: "music",
    url: url
  };
}

// ================= 微博增强版 =================
async function parseWeibo(url) {
  try {
    var wid = "";
    var matches = url.match(/\/(?:status|detail)\/([A-Za-z0-9]{6,})/);
    if (matches) {
      wid = matches[1];
    } else {
      var urlObj = new URL(url);
      wid = urlObj.searchParams.get("id") || url.split('/').pop().split('?')[0];
    }

    if (!wid || wid === "login.php") return {
      title: "微博", subtitle: "无法解析ID", source: "微博", type: "post", url: url
    };

    var apiUrl = "https://m.weibo.cn/statuses/show?id=" + wid;
    var apiRes = await fetch(apiUrl, {
      headers: {
        "User-Agent": "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15",
        "Referer": "https://m.weibo.cn/status/" + wid,
        "X-Requested-With": "XMLHttpRequest"
      }
    });

    var data = await apiRes.json();

    if (data && data.ok === 1 && data.data) {
      var status = data.data;
      var post = status.retweeted_status || status;
      var content = (post.text_raw || post.text || "").replace(/<[^>]+>/g, "").trim();
      
      var cover = "";
      if (post.pic_ids && post.pic_ids.length > 0) {
        cover = "https://wx1.sinaimg.cn/large/" + post.pic_ids[0] + ".jpg";
      } else if (post.pics && post.pics.length > 0) {
        cover = post.pics[0].large.url || post.pics[0].url;
      } else if (post.page_info && post.page_info.page_pic && post.page_info.page_pic.url) {
        cover = post.page_info.page_pic.url;
      }

      return {
        title: content.substring(0, 80) || "微博正文",
        subtitle: (post.user && post.user.screen_name) || "微博",
        cover: fixUrl(cover),
        source: "微博",
        type: "post",
        url: "https://weibo.com/detail/" + wid
      };
    }

    var html = await smartFetch("https://m.weibo.cn/status/" + wid, { ua: "mobile" });
    var ogDesc = getMeta(html, "og:description") || getMeta(html, "description");
    var screenName = html.match(/"screen_name":\s*"([^"]+)"/);

    return {
      title: cleanText(ogDesc).substring(0, 80) || "微博正文",
      subtitle: screenName ? screenName[1] : "微博",
      cover: getMeta(html, "og:image") || "",
      source: "微博",
      type: "post",
      url: "https://weibo.com/detail/" + wid
    };
  } catch (e) {
    return {
      title: "微博正文", subtitle: "解析失败", source: "微博", type: "post", url: url
    };
  }
}

function isWeiboUrl(input) {
  var host = getHostname(input);
  return host.indexOf("weibo.com") !== -1 || host.indexOf("weibo.cn") !== -1 || host === "t.cn";
}

function isWechatUrl(input) {
  var host = getHostname(input);
  return host.indexOf("mp.weixin.qq.com") !== -1;
}

// ================= 短链解析 =================
async function resolveShortLink_Default(url, max) {
  var current = url;

  for (var i = 0; i < (max || 5); i++) {
    if (/\/(discovery\/item|explore)\//.test(current)) break;
    try {
      var res = await fetchT(current, {
        method: "GET",
        redirect: "manual",
        headers: {
          "User-Agent": "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15",
          "Referer": "https://y.qq.com/"
        }
      }, 6000);

      var loc = res.headers.get("location");
      if (loc) {
        current = new URL(loc, current).href;
        continue;
      }

      var text = await res.text();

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
          current = decodeURIComponent(decodeJump[1]);
          if (current.indexOf("http") === 0) continue;
        } catch (e) {}
      }

      var songmidMatch = text.match(/songmid=([a-zA-Z0-9]+)/i);
      if (songmidMatch && songmidMatch[1]) {
        return "https://y.qq.com/n/ryqq/songDetail/" + songmidMatch[1];
      }

      break;
    } catch (e) {
      break;
    }
  }

  return current;
}

async function resolveShortLink_Weibo(url, max) {
  var current = url;
  for (var i = 0; i < (max || 5); i++) {
    try {
      var res = await fetch(current, {
        method: "GET",
        redirect: "manual",
        headers: {
          "User-Agent": "Mozilla/5.0 (compatible; Googlebot/2.1; +http://www.google.com/bot.html)",
          "Referer": "https://weibo.com/"
        }
      });

      var loc = res.headers.get("location");
      if (loc) {
        var nextUrl = new URL(loc, current).href;
        
        if (nextUrl.indexOf("login.php") !== -1 || nextUrl.indexOf("passport.weibo.com") !== -1) {
          break; 
        }
        
        current = nextUrl;
        continue;
      }
      break;
    } catch (e) {
      break;
    }
  }
  return current;
}

// ================= 增强版通用解析 =================
async function parseGenericEnhanced(url) {
  var uaList = [
    "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1",
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36",
    "Twitterbot/1.0"
  ];
  for (var u = 0; u < uaList.length; u++) {
    try {
      var res = await fetch(url, { headers: { "User-Agent": uaList[u], "Accept": "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8" } });
      var html = await res.text();
      var data = extractGeneric(html, url);
      if (data.title) return { title: cleanText(data.title), subtitle: cleanText(data.subtitle || ""), cover: fixUrl(data.cover || ""), url: url };
    } catch (e) {}
  }
  return simpleParse(url);
}

function extractGeneric(html, baseUrl) {
  var title = "", subtitle = "", cover = "";
  var jsPatterns = [/window\.__NEXT_DATA__\s*=\s*(\{.*?\});/, /window\.__NUXT__\s*=\s*(\{.*?\});/, /window\.__INITIAL_STATE__\s*=\s*(\{.*?\});/, /window\.__DATA__\s*=\s*(\{.*?\});/, /var\s+msg_title\s*=\s*['"]([^'"]+)['"]/, /var\s+title\s*=\s*['"]([^'"]+)['"]/];
  for (var i = 0; i < jsPatterns.length; i++) {
    var match = html.match(jsPatterns[i]);
    if (match && match[1]) {
      try {
        var json = JSON.parse(match[1]);
        title = json.title || json.name || (json.props && json.props.pageProps && json.props.pageProps.title) || "";
        subtitle = json.description || json.subtitle || (json.props && json.props.pageProps && json.props.pageProps.description) || "";
        cover = json.image || json.cover || (json.props && json.props.pageProps && json.props.pageProps.image) || "";
      } catch (e) { title = match[1]; }
      if (title) break;
    }
  }
  if (!title) title = getMeta(html, "og:title") || getMeta(html, "twitter:title") || "";
  if (!subtitle) subtitle = getMeta(html, "og:description") || getMeta(html, "twitter:description") || "";
  if (!cover) cover = getMeta(html, "og:image") || getMeta(html, "twitter:image") || "";
  if (!title) { var tm = html.match(/<title>([^<]+)<\/title>/i); if (tm) title = tm[1]; }
  if (cover && cover.indexOf("//") !== 0 && cover.indexOf("http") !== 0) {
    try { var base = new URL(baseUrl); cover = base.origin + (cover.indexOf("/") === 0 ? "" : "/") + cover; } catch (e) {}
  }
  return { title: title, subtitle: subtitle, cover: cover };
}

async function simpleParse(url) {
  try {
    var html = await fetch(url, { headers: { "User-Agent": "Mozilla/5.0" } }).then(function(r) { return r.text(); });
    return { title: getMeta(html, "og:title") || (html.match(/<title>([^<]+)<\/title>/i) || [])[1] || "", subtitle: getMeta(html, "og:description") || "", cover: getMeta(html, "og:image") || "" };
  } catch (e) { return { title: "", subtitle: "", cover: "" }; }
}

// ================= Apple Music 最终修复版 =================
async function parseAppleMusic(url) {
  var html = await smartFetch(url, { ua: "mobile", charset: "utf-8" });
  var raw = getMeta(html, "og:title") || "";
  var cover = getMeta(html, "og:image") || "";

  if (!raw) return { title: "Apple Music", subtitle: "Apple Music", cover: cover };

  // 1. 核心修复：使用更宽容的正则
  var cnMatch = raw.match(/Apple\s*Music\s*上的?\s*(.*?)\s*的(?:歌曲|单曲|专辑|EP|内容)?\s*[《「"(](.*?)[》」") ]/i);
  
  if (cnMatch) {
    return { 
      title: cnMatch[2].trim(), 
      subtitle: cnMatch[1].trim(), 
      cover: fixUrl(cover) 
    };
  }

  // 2. 暴力拆解 (预防正则匹配再次失败)
  if (raw.includes("Apple Music 上") && raw.includes("的歌曲")) {
    try {
      let temp = raw.replace(/^Apple\s*Music\s*上的?/, "").trim();
      let parts = temp.split(/的(?:歌曲|单曲|专辑|EP)《/);
      if (parts.length === 2) {
        return {
          title: parts[1].replace(/[》〉]*/g, "").trim(),
          subtitle: parts[0].trim(),
          cover: fixUrl(cover)
        };
      }
    } catch(e) {}
  }

  // 3. 英文 fallback
  var enMatch = raw.match(/(.*?)\s+by\s+(.*?)\s+on\s+Apple\s*Music/i);
  if (enMatch) {
    return { title: enMatch[1].trim(), subtitle: enMatch[2].trim(), cover: fixUrl(cover) };
  }

  // 4. 最终保底
  var finalTitle = raw.replace(/Apple\s*Music\s*上的?/gi, "").replace(/on Apple\s*Music/gi, "").trim();
  return { 
    title: finalTitle, 
    subtitle: "Apple Music", 
    cover: fixUrl(cover) 
  };
}

// ================= 其他平台解析 =================
async function parseNetease(url) {
  var html = await smartFetch(url, { charset: "gbk" });
  // 尝试多种方式提取标题
  var og = getMeta(html, "og:title") || getMeta(html, "twitter:title") || "";
  var cover = getMeta(html, "og:image") || "";
  
  // 如果 og:title 包含乱码特征（� 或私有区字符），忽略并改用其他方式
  var isGarbled = og && (/[\uFFFD\uE000-\uF8FF]/.test(og) || og.length > 1 && og.split("").every(function(c){return c.charCodeAt(0)>255;}));
  
  var song = "", artist = "";
  if (og && !isGarbled) {
    var parts = og.split(" - ").map(function(s) { return s.trim(); });
    song = parts[0] || "";
    artist = parts[1] || "";
  }
  
  if (!song) {
    // 从页面 JSON 数据中提取
    var jsonMatch = html.match(/window\.__NUXT__\s*=\s*(\{.*?\});/);
    if (jsonMatch) {
      try {
        var nuxtData = JSON.parse(jsonMatch[1]);
        var track = nuxtData && nuxtData.state && (nuxtData.state.song || nuxtData.state.track);
        if (!track && nuxtData.data && nuxtData.data[0]) {
          var d0 = nuxtData.data[0];
          track = d0.song || d0.track || (d0.songInfo ? d0.songInfo : null);
        }
        if (track) {
          return {
            title: track.name || track.songName || track.title || "",
            subtitle: (track.artists && track.artists.map(function(a){return a.name;}).join("/")) || track.singerName || track.artist || "",
            cover: (track.album && (track.album.picUrl || track.album.pic)) || (track.picUrl || track.coverUrl || ""),
            url: url
          };
        }
      } catch (e) {}
    }
    // 尝试从 description 提取
    var desc = getMeta(html, "description") || "";
    if (desc && desc !== og) {
      var dps = desc.split(" - ").map(function(s){return s.trim();});
      song = dps[0] || "";
      artist = dps[1] || "";
    }
    // 最后从 title 标签提取
    if (!song) {
      var tm = html.match(/<title>(.*?)<\/title>/i);
      if (tm) {
        var ps = tm[1].replace(/["']/g, "").split(" - ").map(function(s) { return s.trim(); });
        song = ps[0] || tm[1];
        artist = ps[1] || "";
        song = song.replace(/\s*-\s*网易云音乐.*$/i, "").trim();
      }
    }
  }
  return { title: song, subtitle: artist, cover: cover };
}

async function parseBilibili(originalUrl) {
  var finalUrl = await resolveShortLink_Default(originalUrl, 5);
  var bvMatch = finalUrl.match(/BV[0-9a-zA-Z]+/);
  var bv = bvMatch ? bvMatch[0] : null;
  if (bv) {
    var services = ["https://bilibilibb.com/video/" + bv + "/pic", "https://vxbilibili.com/video/" + bv + "/pic", "https://bilibilibb.com/video/" + bv, "https://vxbilibili.com/video/" + bv];
    for (var s = 0; s < services.length; s++) {
      try {
        var html = await smartFetch(services[s], { ua: "twitterbot" });
        var title = (getMeta(html, "og:title") || "").replace(/\s*[|_-]\s*哔哩哔哩.*$/i, "").trim();
        var coverImg = getMeta(html, "og:image") || "";
        if (title && !/(^出错啦|^Error)/i.test(title)) return { title: title, subtitle: "哔哩哔哩", cover: coverImg };
      } catch (e) {}
    }
  }
  if (bv) {
    try {
      var apiUrl = "https://api.bilibili.com/x/web-interface/view?bvid=" + bv;
      var res = await fetch(apiUrl, { headers: { "User-Agent": "Mozilla/5.0 (iPhone; CPU iPhone OS 17_4 like Mac OS X)", "Referer": "https://m.bilibili.com/" } });
      var data = await res.json();
      if (data.code === 0 && data.data) { return { title: data.data.title, subtitle: (data.data.owner && data.data.owner.name) || "哔哩哔哩", cover: data.data.pic || "" }; }
    } catch (e) {}
  }
  var fallbackTitle = bv ? "B站视频 " + bv : "Bilibili视频";
  return { title: fallbackTitle, subtitle: "哔哩哔哩", cover: "" };
}

async function parseXHS(url) {
  var ua = "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1";
  var candidates = [url];
  try {
    var u = new URL(url);
    if (u.hostname.indexOf("xiaohongshu") !== -1) {
      candidates.push("https://www.rednote.com" + u.pathname + u.search);
    }
    var idm = u.pathname.match(/\/(?:discovery\/item|explore)\/([0-9a-fA-F]{24})/);
    if (idm) {
      candidates.push("https://www.xiaohongshu.com/explore/" + idm[1] + u.search);
    }
  } catch (e) {}
  // CF 出口移动 UA 撞登录墙（300011）时，爬虫 UA 常拿到 OG 面
  var attempts = [];
  for (var a = 0; a < candidates.length; a++) attempts.push([candidates[a], ua]);
  attempts.push([candidates[0], "Twitterbot/1.0"]);
  attempts.push([candidates[0], "facebookexternalhit/1.1"]);
  var seen = {};
  for (var c = 0; c < attempts.length; c++) {
    var key = attempts[c][0] + "|" + attempts[c][1];
    if (seen[key]) continue;
    seen[key] = 1;
    try {
      var res = await fetchT(attempts[c][0], {
        headers: { "user-agent": attempts[c][1], "referer": "https://www.xiaohongshu.com/explore" }
      }, 7000);
      var html = await res.text();
      if (html.indexOf("website-login") !== -1 ||
          html.indexOf("error_code=300011") !== -1) continue;
      var match = html.match(/window\.__INITIAL_STATE__\s*=\s*(\{.*?\})<\/script>/);
      if (match) { var js = safeJSON(match[1]); if (js) { var d = extractState(js); if (d.title) return d; } }
      match = html.match(/window\.__GLOBAL__\s*=\s*(\{.*?\})<\/script>/);
      if (match) { var js2 = safeJSON(match[1]); if (js2) { var d2 = extractGlobal(js2); if (d2.title) return d2; } }
      var ogTitle = (getMeta(html, "og:title") || "").replace(/\s*-\s*(rednote|小红书).*$/i, "").trim();
      if (ogTitle && ogTitle.indexOf("global lifestyle") === -1) {
        var nick = html.match(/"nickname":"([^"]+)"/);
        return { title: ogTitle, subtitle: (nick && nick[1]) || "小红书", cover: getMeta(html, "og:image") || "" };
      }
      var tm = html.match(/<title>(.*?)<\/title>/i);
      if (tm) { var t = cleanText(tm[1]).replace(/\s*-\s*(rednote|小红书).*$/i, "").trim(); if (t && t.indexOf("小红书") === -1 && t.indexOf("global lifestyle") === -1) return { title: t, subtitle: "小红书", cover: getMeta(html, "og:image") || "" }; }
    } catch (e) {}
  }
  return { title: "", subtitle: "小红书", cover: "" };
}

function extractState(json) {
  try {
    var nm = json && json.note && json.note.noteDetailMap;
    if (!nm) return empty();
    var keys = Object.keys(nm); if (keys.length === 0) return empty();
    var note = nm[keys[0]].note; if (!note) return empty();
    return { title: note.title || "", subtitle: (note.user && note.user.nickname) || "小红书", cover: (note.imageList && note.imageList[0] && note.imageList[0].urlDefault) || "" };
  } catch (e) { return empty(); }
}

function extractGlobal(json) {
  try {
    var note = json && json.note; if (!note || !note.title) return empty();
    return { title: note.title || "", subtitle: (note.user && note.user.nickname) || "小红书", cover: (note.images && note.images[0] && note.images[0].url) || "" };
  } catch (e) { return empty(); }
}

async function parseDouyin(url) {
  try {
    var res = await fetch("https://api.udou.cn/query/dy?url=" + encodeURIComponent(url), { headers: { "user-agent": "Mozilla/5.0" } });
    var data = await res.json();
    if (data.code === 0 && data.data) { return { title: data.data.work_title || "抖音视频", subtitle: "抖音", cover: data.data.work_cover || "" }; }
  } catch (e) {}
  return { title: "抖音视频", subtitle: "抖音", cover: "" };
}

// ================= 微信公众号解析（V6 增强版） =================
async function parseWechat(url) {
  try {
    if (url.includes("appmsgcaptcha")) {
      const u = new URL(url);
      const target = u.searchParams.get("target_url");
      if (target) url = decodeURIComponent(target);
    }

    const res = await fetch(url, {
      headers: {
        "User-Agent": "Mozilla/5.0 (iPhone; CPU iPhone OS 17_4 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.4 Mobile/15E148 Safari/604.1",
        "Accept": "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8",
        "Cookie": "rewardsn=; wxtokenkey=777;"
      }
    });
    
    const html = await res.text();

    if (html.includes("appmsgcaptcha") || html.includes("验证码")) {
       return { title: "微信文章 (需验证)", subtitle: "触发安全验证", cover: "", url: url };
    }

    let title = html.match(/var\s+msg_title\s*=\s*['"]([^'"]+)['"]/)?.[1] || 
                getMeta(html, "og:title") || "";

    let subtitleCandidates = [
      html.match(/var\s+nickname\s*=\s*['"]([^'"]+)['"]/)?.[1],
      html.match(/id=["']js_name["'][^>]*>\s*([^<]+)/)?.[1],
      html.match(/<strong[^>]*class=["']profile_nickname["'][^>]*>\s*([^<]+)/)?.[1],
      html.match(/var\s+user_name\s*=\s*['"]([^'"]+)['"]/)?.[1]
    ];

    let subtitle = "微信公众号";
    for (let candidate of subtitleCandidates) {
      if (candidate && candidate.trim() && !candidate.startsWith("wxid_")) {
        subtitle = candidate.trim();
        break;
      }
    }
    
    let cover = html.match(/var\s+msg_cdn_url\s*=\s*['"]([^'"]+)['"]/)?.[1] || 
                getMeta(html, "og:image") || "";

    return {
      title: cleanText(title) || "微信公众号文章",
      subtitle: cleanText(subtitle),
      cover: fixUrl(cover),
      url: url
    };
  } catch (e) {
    return { title: "微信公众号", subtitle: "获取失败", cover: "" };
  }
}

// ================= 图片代理 =================
async function handleImage(request) {
  var ref = new URL(request.url);
  var imgUrl = ref.searchParams.get("url");
  if (!imgUrl) return new Response("missing", { status: 400 });

  var host = getHostname(imgUrl);
  var referer = "https://www.google.com/";
  var userAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15";

  if (host.indexOf("sinaimg.cn") !== -1 || host.indexOf("weibo.cn") !== -1) {
    referer = "https://weibo.com/";
  } else if (host.indexOf("bilibili") !== -1 || host.indexOf("hdslb") !== -1) {
    referer = "https://www.bilibili.com/";
  } else if (host.indexOf("xhscdn") !== -1 || host.indexOf("xiaohongshu") !== -1) {
    referer = "https://www.xiaohongshu.com/";
    userAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 17_4 like Mac OS X) AppleWebKit/605.1.15";
  } else if (host.indexOf("music.163") !== -1) {
    referer = "https://music.163.com/";
  } else if (host.indexOf("y.qq") !== -1 || host.indexOf("qqmusic") !== -1 || host.indexOf("gtimg.cn") !== -1 || host.indexOf("qpic.cn") !== -1) {
    referer = "https://y.qq.com/";
  }

  var res = await fetch(imgUrl, { headers: { "Referer": referer, "User-Agent": userAgent } });

  return new Response(res.body, {
    status: res.status,
    headers: { "Content-Type": res.headers.get("Content-Type") || "image/jpeg", "Cache-Control": "public, max-age=86400", "Access-Control-Allow-Origin": "*" }
  });
}

// ================= 通用工具函数 =================
async function fetchT(url, opts, ms) {
  var ctl = new AbortController();
  var timer = setTimeout(function() { ctl.abort(); }, ms || 8000);
  try {
    var o = {}; var ks = Object.keys(opts || {});
    for (var i = 0; i < ks.length; i++) o[ks[i]] = opts[ks[i]];
    o.signal = ctl.signal;
    return await fetch(url, o);
  } finally { clearTimeout(timer); }
}

async function smartFetch(url, opts) {
  if (opts === undefined) opts = {};
  var ua = opts.ua || "basic";
  var charset = opts.charset || "utf-8";
  var extraHeaders = opts.extraHeaders || {};
  var uaMap = { basic: "Mozilla/5.0", mobile: "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1", twitterbot: "Twitterbot/1.0" };
  var headers = { "user-agent": uaMap[ua] || ua };
  var keys = Object.keys(extraHeaders);
  for (var i = 0; i < keys.length; i++) { headers[keys[i]] = extraHeaders[keys[i]]; }
  var res = await fetchT(url, { headers: headers }, opts.timeoutMs || 8000);
  var buf = await res.arrayBuffer();
  // 优先从响应头 Content-Type 提取 charset，比 hardcode 更可靠
  var ct = (res.headers.get("content-type") || "").toLowerCase();
  var csMatch = ct.match(/charset\s*=\s*([a-z0-9_-]+)/i);
  var detectedCharset = csMatch ? csMatch[1].toLowerCase() : null;
  // 尝试提取的 charset；失败则尝试传参 charset；再失败则 utf-8
  if (detectedCharset) {
    try { return new TextDecoder(detectedCharset).decode(buf); } catch (e) {}
  }
  try { return new TextDecoder(charset).decode(buf); } catch (e) { return new TextDecoder("utf-8").decode(buf); }
}

function getMeta(html, key) {
  var escaped = escapeRegExp(key);
  var re1 = new RegExp('<meta[^>]+(?:property|name)=["\']' + escaped + '["\'][^>]+content=["\']([^"\']+)["\']', "i");
  var m = html.match(re1);
  if (m) return decodeHtmlEntities(m[1]);
  var re2 = new RegExp('<meta[^>]+content=["\']([^"\']+)["\'][^>]+(?:property|name)=["\']' + escaped + '["\']', "i");
  var m2 = html.match(re2);
  if (m2) return decodeHtmlEntities(m2[1]);
  return "";
}

function getTitle(html) {
  var m = html.match(/<title>([\s\S]*?)<\/title>/i);
  return m ? cleanText(m[1]) : "";
}

function cleanText(str) {
  return decodeHtmlEntities(String(str || ""))
    .replace(/\\x26/g, "&")
    .replace(/&amp;/g, "&")
    .replace(/<[^>]+>/g, "")
    .replace(/\s+/g, " ")
    .trim();
}

function decodeHtmlEntities(str) {
  return String(str || "")
    .replace(/&nbsp;/g, " ")
    .replace(/&amp;/g, "&")
    .replace(/&lt;/g, "<")
    .replace(/&gt;/g, ">")
    .replace(/&quot;/g, '"')
    .replace(/&#39;/g, "'");
}

function safeJSON(str) { try { return JSON.parse(str); } catch (e) { return null; } }

function fixUrl(u) {
  if (!u) return "";
  var s = String(u).trim();
  if (s.indexOf("//") === 0) return "https:" + s;
  if (s.indexOf("http://") === 0) return s.replace("http://", "https://");
  return s;
}

function getHostname(input) { try { return new URL(String(input || "")).hostname.toLowerCase(); } catch (e) { return ""; } }
function hostName(host) { return String(host || "").replace("www.", ""); }
function escapeRegExp(str) { return String(str || "").replace(/[.*+?^${}()|[\]\\]/g, "\\$&"); }

function empty() { return { title: "", subtitle: "", cover: "" }; }

async function parseOG(url) {
  try {
    var html = await smartFetch(url, { timeoutMs: 6000 });
    return { title: getMeta(html, "og:title") || getTitle(html), subtitle: getMeta(html, "og:description"), cover: getMeta(html, "og:image") };
  } catch (e) { return {}; }
}

function json(data, status) {
  if (status === undefined) status = 200;
  return new Response(JSON.stringify(data), {
    status: status,
    headers: { "Content-Type": "application/json; charset=utf-8", "Access-Control-Allow-Origin": "*" }
  });
}
