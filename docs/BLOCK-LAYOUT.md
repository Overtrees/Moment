# 编辑器块样式（blockLayout v1）

2026-12-31 美观插件扩围线 6/6。公共规矩（声明/
令牌/选择回落/签名绑定/校验双轨/索引镜像/官方件）
见 [STYLE-DECLARATION.md](./STYLE-DECLARATION.md)，
本册只留块面差异。

## 骨架差异（宿主硬编码）

- 块型与数据契约不变：callout/todo/quote/
  codeBlock/table 五型面构成、点按/勾选/拾起/
  编辑交接全宿主拥有，插件只调面令牌。
- 选择键与卡片样式选择键独立、互不覆盖。
- 热路径零解析：声明只在选择/已装集变化时
  解析归一为五型令牌集并缓存（iOS
  BlockStyleStore、Web block_layout_hosts
  按已装账+选择键原文缓存）；编辑行/游程/
  栅格面只读缓存令牌，不解析 manifest。
- 导出不消费本声明（编辑器面限定；导出认
  声明另期，默认导出逐字不变）。

## 声明（manifest.blockLayout）

```json
{"version":1,"variants":[
  {"apply":{"blockTypes":["callout","todo"]},
   "calloutTone":"vivid","todoMarker":"square",
   "quoteEdge":"bar","codeSurface":"contrast",
   "tableDensity":"compact"}]}
```

| 字段 | 值域 | 缺省（现行） |
|---|---|---|
| calloutTone | soft 淡色面 / vivid 加深一档 / neutral 中性面（语义靠图标标题） | soft |
| todoMarker | circle 圆 / square 方 / diamond 菱 | circle |
| quoteEdge | mark 引号标 / bar 左边线 / none 无边饰 | mark |
| codeSurface | subtle 现行面 / contrast 深底 / tinted 强调淡染 | subtle |
| tableDensity | compact / regular / roomy（cell 内距档） | regular |
| apply.blockTypes | callout/todo/quote/codeBlock/table 子集，空=全型 | 全 |

逐块型解析：每型认首个 apply 命中的变体
（同变体可携五词、只对命中型生效对应词）；
无命中回缺省。version 只认 1。

## 签名与工具差异

- 签名段序 …cfgL/cardL/blockL/att…。
- 作者工具严拒未知块型（余同公共模板）。
- 向量覆盖：五词全值域+逐型 apply+未知降级+
  坏版本，iOS/Web/core 同向量；索引条目镜像
  blockLayout 规范 JSON 对账。

## 官方件（同批）

块样式·鲜明（vivid/square/bar/contrast/
compact）、块样式·素净（neutral/diamond/
none/tinted/roomy）入索引。
