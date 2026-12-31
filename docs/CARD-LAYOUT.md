# 卡片骨架与插件样式（cardLayout v1）

2026-12-30 用户敲定：app 侧定版骨架，样式增改走插件声明；六变体全收；
多平台元信息为开项核心创意点，新平台只加 Worker 解析器与样式声明，不改骨架。

## 骨架（宿主硬编码）

- 数据契约冻结：节点顶层 `url + meta{title,subtitle,cover,source} + status`。
- 三态宿主拥有：loading 骨架（音乐/链接同形）、error 面（图标+URL+重试钮
  双卡型对称）、ready 槽位序（封面/标题/副题/来源）。
- 面型判别认 `CardFace.derive` 单点，插件不参与判别；点击/重试/拾起宿主。
- 副题只认作者/艺人，永不回落平台名（与来源重复即空）。
- 副题缺失形态：副题为空时整行不渲染、行高塌陷不留空行
  （标题→来源行直接相邻，六变体同口径；变体图无副题格
  card-variants-nosubtitle-{dark,light}.png）。
- 无样式插件/停用/未知令牌 → 默认骨架逐像素不变；样式选择存宿主设置，
  不写笔记数据。仅安装不生效：实际生效只认选择键所指且已装、启用、
  声明有效的件（多件已装未选恒默认骨架），详情提示/正文解释器/导出
  三面同认此派生单点；停用/卸载/声明失效回落默认，重新启用恢复所选。

## 声明（manifest.cardLayout，纯数据无脚本）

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
| apply.hosts | 域名族后缀，空=全域名（二期匹配细则） | 全 |

六变体 = 令牌组合：A top+2.4、B row、C compact、D overlay、E top+1:1、
F top+16:9。只认宿主令牌枚举，不带裸颜色/字体/尺寸；深浅色五语跟随宿主。

## 签名与工具

- `cardLayout` 在位时签名载荷在 cfgL 后追加
  `\ncardL:<sha256(规范 JSON)>`（绑定全量含未知字段）。
- 作者工具严格校验值域（validate 拒未知令牌/超限 variants≤16）；
  宿主宽容降级：坏声明/未知令牌回默认骨架，永不拒包不白屏。
- conformance 向量：`bridge/contract/card-layout-vectors.json`，
  iOS/Web/工具三端同判。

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
