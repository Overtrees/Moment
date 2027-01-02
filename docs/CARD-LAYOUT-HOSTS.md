# 卡片样式域名族匹配（cardLayout v1 二期）

2026-12-30 用户敲定；schema 契约
`manifest.cardLayout={version:1,variants:[…]}`
定版不改，本册只定 `apply` 的域名族匹配细则，
公共规矩见
[STYLE-DECLARATION.md](./STYLE-DECLARATION.md)，
卡片骨架与字段见
[CARD-LAYOUT.md](./CARD-LAYOUT.md)。
一期（schema v1+双端解释器+官方插件）在
`feat/card-layout`，本线 `feat/card-layout-hosts`
只做匹配解析单点，汇合时一期解释器改调本单点、
删其首命中近似实现。

## 解析单点（三端同算法同向量）

- iOS：`rust/apps/ios/app/MomentCardLayoutHosts.swift`
  `CardLayoutHosts.resolve(plugins:cardType:url:host:)`
- Web JS：`rust/apps/web/plugin-host/card-layout-hosts.js`
  `MomentCardLayoutHosts.resolve(plugins, card)`
  （构建资产 `plugin-card-layout-hosts.js`，懒加载清单在位）
- Web Rust：`rust/apps/web/src/card_layout_hosts.rs`
  `resolve(plugins, card_type, url, host)`
- 向量 37 例，JS 跑
  `node bridge/contract/card-layout-host-conformance.mjs`，
  Rust 单测读同一向量，iOS 由 verify_ios 分段
  `99-cardlayout-hosts.sh` 锁三端同判据+负对照。

输入：`plugins` 为已装插件启用序数组，元素
`{enabled?, cardLayout}`（enabled 缺省 true，
停用跳过）；卡面 `{cardType, url?, host?}`，
url 优先、host 兜底。输出胜者
`{plugin, variant, tier, tokens}` 或无命中
（消费方用默认骨架逐像素不变）。

## 匹配规则表

| 档 | tier | 条件 |
|---|---|---|
| 1 | exact | 声明 host 与卡面 host 规范化后全等 |
| 2 | suffix | 卡面 host 以 `.`+声明 host 结尾（标签边界） |
| 3 | cardType | 无 hosts 限制且 cardTypes 命中卡型 |
| 4 | global | 无 hosts、无 cardTypes 限制 |

裁定序（字典序，先者胜）：档位高 > 后缀族长
（声明 host 标签数多）> cardTypes 具体
（声明了卡型者胜于全卡型）> 插件启用序早 >
变体序早。冲突认启用序只作同分裁定，
具体度跨插件优先——否则优先级表跨插件失效。

过滤与降级：

- `apply.cardTypes` 非空且不含卡型 → 不参选；
  空/缺省 = 全卡型；全未知卡型自然不参选。
- `apply.hosts` 非空：任一声明命中才参选，
  档位取该变体最佳命中；空/缺省 = 全域名。
- 坏声明 fail-safe 不扩围：`apply` 坏形、
  `cardTypes`/`hosts` 非数组、hosts 全无效 →
  该变体不参选，永不因写错变全局。
- `version≠1`、variants 非数组 → 该插件不参选；
  variants 上限 16，超限尾部忽略。
- 令牌逐字段降级：未知/缺失回默认
  （top/2.4/tail/l/regular/neutral）；
  命中变体即使令牌全默认也生效，显式默认
  压过低档变体。
- 副题口径见卡片册骨架差异，本模块不参与。

## host 规范化（声明与卡面同口径）

小写；去 scheme、`//`、userinfo、路径/查询/片段、
端口、尾点、前导 `*.` 与 `.`（`*.y.qq.com`
与 `y.qq.com` 同族，含 apex 精确命中）；
`www.` 不剥离（声明 `xiaohongshu.com` 以后缀族
命中 `www.xiaohongshu.com`，声明
`www.xiaohongshu.com` 不命中裸域）。
只认 ASCII 域名（标签 `[a-z0-9-]`、不以连字符
起止、单标签如 `localhost` 可）与 IPv6 字面
（`[::1]`/`::1`，只精确不后缀）；Unicode 域名
须声明 punycode，否则该条目无效、不做 IDNA 转换
（三端同口径）。`mailto:a@y.qq.com` 形无 `//`
scheme 不猜 host。负对照：`evilqq.com`、
`qq.com.evil.example` 不命中 `qq.com`；
`https://y.qq.com@evil.example/` 的 host 是
`evil.example`。

## 汇合接线（待一期合入后）

一期解释器的首命中解析（首变体/首插件非默认）
整替为本单点：iOS `active(cardType:host:)` 改传
启用序插件表+卡 url，Web 解释器同改；
消费方只认胜者令牌，无胜者走默认骨架。
样式选择设置面、导出认声明为二期余项，不在本线。
