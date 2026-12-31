# 主题令牌包（themeLayout v1）

2026-12-31 美观插件扩围线 2/6：照 cardLayout 模式
（docs/CARD-LAYOUT.md）——manifest 纯数据声明 →
签名段 → 作者工具严校验、宿主宽降级 → 索引镜像 →
conformance 向量双端同判 → 选择键宿主存、仅安装
不生效、停用/卸载回落逐像素不变。安全面（配对/
确认/锁定/权限）不触：主题只换宿主预置色板档位，
不改任何安全呈现语义（危险红/警告/成功等语义色
不在声明面）。

## 声明（manifest.themeLayout，纯数据无脚本）

```json
{"version":1,"accent":"warmAmber",
 "rootBackground":"warmPaper","glass":"frosted",
 "iconPalette":"warm"}
```

只认宿主预置色板枚举，不带裸色值/字体/尺寸：
声明里出现 `#rrggbb`、未知字段、未知令牌，
作者工具严格拒；宿主逐字段降级回缺省档，
永不拒包不白屏。缺省四档 = 现行宿主值，
全缺省声明与无声明逐像素不变。

| 字段 | 值域（宿主预置色板） | 缺省（现行值） |
|---|---|---|
| accent | classicBlue / warmAmber / inkGreen / deepViolet | classicBlue（#007AFF） |
| rootBackground | mistBlue / warmPaper / inkMist / deepSpace | mistBlue（浅 #DAE3F0 / 深 #000000） |
| glass | clear / standard / frosted（透出档） | standard（透出 16%） |
| iconPalette | classic / warm / inkGreen / deepSpace（分类色板） | classic（现行 cat 四色） |

宿主预置色板值（双端同值，声明不携带）：

- accent（填充 / 前景深色提亮）：classicBlue
  #007AFF / #409CFF；warmAmber #A85B00 / #FFB340；
  inkGreen #0B6E4F / #30D158 系提亮 #4ADE80；
  deepViolet #5E5CE6 / #8E8BFF。开关开态
  switchOn 随 accent 档同族（classicBlue 保
  #2697F8 现行值）。
- rootBackground（浅 / 深）：mistBlue
  #DAE3F0 / #000000；warmPaper #F3EAD9 / #171310；
  inkMist #DCE8DF / #0B1512；deepSpace
  #DDE1F2 / #070812。
- glass 透出档：standard = 现行（iOS 罩层
  alpha 浅 0.60 / 深 0.543、Web live 底
  alpha 浅 0.52 / 深 0.58、blur 24）；
  clear 更透（iOS 0.42 / 0.36、Web 0.36 / 0.40、
  blur 18）；frosted 更实（iOS 0.76 / 0.70、
  Web 0.72 / 0.78、blur 32）。降低透明度
  实色面不随档（无障碍优先）。
- iconPalette 分类四色（ops/diag/create/
  connector，浅 / 深）：classic = 现行
  （#5856D6/#8582FF、#008080/#64D2FF、
  #D6336C/#FF6482、#C93400/#FF9F0A）；
  warm（#8A5A00/#FFB340、#0F766E/#5EEAD4、
  #C2410C/#FB923C、#A16207/#FACC15）；
  inkGreen（#166534/#4ADE80、#0F766E/#2DD4BF、
  #15803D/#86EFAC、#854D0E/#FDE047）；
  deepSpace（#5E5CE6/#8E8BFF、#0A84FF/#64D2FF、
  #BF5AF2/#DA8FFF、#FF375F/#FF6482）。

## 签名与工具

- `themeLayout` 在位时签名载荷在 cardL 后追加
  `\nthemeL:<sha256(规范 JSON)>`（绑定全量含
  未知字段）；无声明不追加，存量包载荷逐字节
  不变。双端宿主验签同段同序。
- 作者工具严格校验：version 只认 1、字段集
  只认四词+version、四词值域枚举、裸色值拒。
- 宿主宽容降级：坏声明/未知 version 整表回
  缺省四档，未知令牌逐字段回缺省。
- conformance 向量：
  `bridge/contract/theme-layout-vectors.json`，
  `conformance.mjs` 宿主宽容参考解析与工具
  严格面同判，iOS/Web/core 宿主同向量。

## 选择与生效（照卡片样式）

- 选择键双端同字面
  `moment.themeLayout.selectedPluginId.v1`，
  存宿主设置、不写笔记数据；选择入口在主题
  插件详情宿主注入段（设为当前主题/恢复默认），
  扩展面无独立行/子页。
- 仅安装不生效：实际生效只认选择键所指且
  已装、启用、声明有效的件；多件已装未选恒
  缺省四档。停用/卸载/声明失效纯派生回落
  缺省（逐像素不变），重新启用恢复所选，
  不写回选择键。
- Web 生效面认根属性 `data-theme-layout`
  （非缺省组合才挂属性、缺省/回落摘属性，
  tokens.css 认属性覆写令牌）；首帧认宿主
  派生镜像键预置防闪，镜像只由宿主 refresh
  写、选择键仍为真源。iOS 生效面认
  ThemeLayoutStore.effective，T 令牌单源
  （accent/bg/cat*/glass 罩层）认此派生，
  缺省档逐值等于现行字面。

## 官方四套（同批索引发布）

经典蓝（全缺省显式声明，选中与默认逐像素
同）/ 暖纸（warmAmber+warmPaper+frosted+
warm）/ 墨绿（inkGreen+inkMist+standard+
inkGreen）/ 深空（deepViolet+deepSpace+
clear+deepSpace）。只改主题令牌，停用即回落
默认；更新走索引独立发布、换钥须全量确认。
