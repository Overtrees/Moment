# 编辑器块样式（blockLayout v1）

2026-12-31 美观插件扩围线 6/6：照 cardLayout
（docs/CARD-LAYOUT.md）同式——app 侧定骨架，
块面样式增改走插件纯数据声明；无声明/停用/
未知令牌回现行默认逐像素不变。

## 骨架（宿主硬编码）

- 块型与数据契约不变：callout/todo/quote/
  codeBlock/table 五型面构成、点按/勾选/拾起/
  编辑交接全宿主拥有，插件只调面令牌。
- 仅安装不生效：实际生效只认选择键
  `moment.blockStyle.selectedPluginId.v1`
  所指且已装、启用、声明有效的件（与卡片
  样式选择键独立、互不覆盖）；停用/卸载/
  声明失效回落默认，重新启用恢复所选。
  选择存宿主设置，不写笔记数据。
- 热路径零解析：声明只在选择/已装集变化时
  解析归一为五型令牌集并缓存（iOS
  BlockStyleStore、Web block_layout_hosts
  按已装账+选择键原文缓存）；编辑行/游程/
  栅格面只读缓存令牌，不解析 manifest。
- 导出不消费本声明（编辑器面限定；导出认
  声明另期，默认导出逐字不变）。

## 声明（manifest.blockLayout，纯数据无脚本）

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
无命中回缺省。只认宿主令牌枚举，不带裸
颜色/字体/尺寸；深浅色五语跟随宿主令牌。
variants ≤16。

## 签名与工具

- `blockLayout` 在位时签名载荷在 cardL 后
  追加 `\nblockL:<sha256(规范 JSON)>`
  （绑定全量含未知字段；段序 …cfgL/cardL/
  blockL/att…，无声明载荷逐字节不变）。
- 作者工具严格校验值域（validate 拒未知
  令牌/未知字段/未知块型/超限 variants≤16，
  version 只认 1）；宿主宽容降级：坏声明/
  未知令牌逐字段回默认，永不拒包不白屏。
- conformance 向量：
  `bridge/contract/block-layout-vectors.json`
  （五词全值域+逐型 apply+未知降级+坏版本），
  `conformance.mjs` 宿主宽容参考解析与工具
  严格面同判，iOS/Web/core 同向量；索引
  条目镜像 blockLayout 规范 JSON 对账。

## 官方件（同批）

块样式·鲜明（vivid/square/bar/contrast/
compact）、块样式·素净（neutral/diamond/
none/tinted/roomy）入索引；详情段设为当前
样式才生效，停用/卸载回落默认。各件新钥
签名、私钥丢弃；换钥更新须全量确认。
