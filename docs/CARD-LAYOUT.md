# 卡片骨架与插件样式（cardLayout v1/v2）

2026-12-30 用户敲定：六变体全收；多平台元信息为
开项核心创意点，新平台只加 Worker 解析器与样式
声明，不改骨架。公共规矩见
[STYLE-DECLARATION.md](./STYLE-DECLARATION.md)；
首页笔记卡样式同族另册
[NOTE-CARD-LAYOUT.md](./NOTE-CARD-LAYOUT.md)；
域名族匹配细则见本册末附节（2027-01-02 自
原 CARD-LAYOUT.md 并入，壳已删）。

## 骨架差异（宿主硬编码）

- 数据契约冻结：节点顶层 `url + meta{title,subtitle,cover,source} + status`。
- 三态宿主拥有：loading 骨架（音乐/链接同形）、error 面（图标+URL+重试钮
  双卡型对称）、ready 槽位序（封面/标题/副题/来源）。
- 面型判别认 `CardFace.derive` 单点，插件不参与判别；点击/重试/拾起宿主。
- 副题只认作者/艺人，永不回落平台名（与来源重复即空）。
- 副题缺失形态：副题为空时整行不渲染、行高塌陷不留空行
  （标题→来源行直接相邻，六变体同口径；变体图无副题格
  card-variants-nosubtitle-{dark,light}.png）。
- 详情提示/正文解释器/导出三面同认选择派生单点。

## 声明（manifest.cardLayout）

```json
{"version":1,"variants":[
  {"apply":{"cardTypes":["musicCard","link-card"],"hosts":["y.qq.com"]},
   "layout":"top","coverRatio":"2.4","source":"tail",
   "radius":"l","density":"regular","tone":"neutral"}]}
```

| 字段 | 值域 | 缺省 |
|---|---|---|
| layout | top 顶图 / row 左缩略横排 / compact 无封面紧凑行 / overlay 背景叠字 | top |
| coverRatio | 2.4 / 16:9 / 1:1 | 2.4 |
| source | tail 文区尾 / badge 封面角标 / hidden 隐藏 | tail |
| radius | s / m / l | l |
| density | compact / regular / roomy | regular |
| tone | neutral / platform / dark | neutral |
| apply.cardTypes | musicCard / link-card 子集，空=全卡型 | 全 |
| apply.hosts | 域名族后缀，空=全域名（匹配细则见本册附节） | 全 |

六变体 = 令牌组合：A top+2.4、B row、C compact、D overlay、E top+1:1、
F top+16:9。

## v2 增词（2026-12-31，version:2）

v1 声明照旧有效，v2 字段全认缺省；v1 声明带 v2 词
工具严格拒、宿主按版本门忽略不生效。封面不叠
类型图标（来源项已体现，2026-12-31 用户裁定）：
disc 令牌退役，新声明携 disc 工具严格拒，存量
声明宿主忽略、不拒包，正文/预览/Web/导出均不
渲染圆徽章。

| 字段 | 值域 | 缺省 |
|---|---|---|
| badgeStyle | full 全形胶囊 / compact 紧凑胶囊 / textOnly 纯文本 / hidden 隐藏 | full |
| badgePosition | coverTopLeading / coverBottomLeading / tail 文区尾 | coverTopLeading |
| coverSize | s / m / l | m |
| titleLines | 数字 1 / 2 / 3（字符串拒） | 2 |
| subtitlePosition | belowTitle / aboveTitle / hidden | belowTitle |
| spacing | compact / regular / roomy | regular |

缺省贴合现行渲染（角标左上全形、标题 2 行、副题
在标题下）；row 小封面经典件显式声明
badgeStyle compact。source/badgeStyle 同为 hidden
时 badgePosition 不生效（官方件声明 tail）；
source tail 件 badgePosition 声明 tail、
badgeStyle textOnly，与来源位同账不双轨。

## 签名与工具差异

- 签名段在 cfgL 后追加（段名见公共模板登记表）。
- version 只认 1|2。
- 向量覆盖：v2 向量集 21 格（v2 六词全值域+未知
  降级+v1 兼容+版本门），iOS/Web 宿主同向量。

## 分期

- 一期：骨架对称收口 + schema v1 + 双端解释器 + 官方样式插件索引发布。
- 二期（并行）：域名族匹配细则、样式选择设置面、导出认声明。
- 远期：自定义块型（新数据契约）不与样式声明混。

## 六变体官方件（2026-12-31 补齐）

A top+2.4+tail 为默认骨架（不装插件即此形）；
B row+badge=卡片样式·经典、C compact+hidden=
卡片样式·紧凑、D overlay+hidden=卡片样式·叠字、
E top+1:1+tail（音乐）=卡片样式·方图、
F top+16:9+tail=卡片样式·宽图。来源位逐格认
设计稿：只有 B 盖封面角标，A/E/F 在文区尾，
C/D 隐藏。锁 [450] 锁覆盖与来源位。

2026-12-31 五件升 1.1.0 用 v2 词重声明（v1 令牌
逐字不变，锁 [450] 判据不改）：经典 compact 角标
左上/coverSize m/titleLines 2/spacing compact；
紧凑 badgeStyle hidden/titleLines 1/coverSize s/
spacing compact；叠字 hidden/coverSize l/spacing
regular；方图音乐 coverSize l/spacing
compact、链接 coverSize m/spacing
regular（两变体均 textOnly+tail）；宽图
textOnly+tail/coverSize l/spacing roomy。默认
骨架 A 无件不变。真机安装待宿主 v2 解释器汇合后验。

2026-12-31 disc 退役：五件升 1.1.1 去 disc
声明、新钥重签、索引同步（47 件不变，换钥
更新须全量确认）；插件预览与正文同去封面
圆徽章，来源胶囊/尾行不变。

### 附节：域名族匹配（cardLayout v1 二期，原 CARD-LAYOUT.md）

2026-12-30 用户敲定；schema 契约
`manifest.cardLayout={version:1,variants:[…]}`
定版不改，本册只定 `apply` 的域名族匹配细则，
公共规矩见
[STYLE-DECLARATION.md](./STYLE-DECLARATION.md)，
卡片骨架与字段见本册上文。
一期（schema v1+双端解释器+官方插件）在
`feat/card-layout`，本线 `feat/card-layout-hosts`
只做匹配解析单点，汇合时一期解释器改调本单点、
删其首命中近似实现。

### 解析单点（三端同算法同向量）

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

### 匹配规则表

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

### host 规范化（声明与卡面同口径）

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

### 汇合接线（待一期合入后）

一期解释器的首命中解析（首变体/首插件非默认）
整替为本单点：iOS `active(cardType:host:)` 改传
启用序插件表+卡 url，Web 解释器同改；
消费方只认胜者令牌，无胜者走默认骨架。
样式选择设置面、导出认声明为二期余项，不在本线。
