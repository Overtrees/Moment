# 导出主题（exportTheme v1）

2026-12-31 美观插件扩围：卡片样式（cardLayout）
之外，HTML/PDF 导出文档的色板/字阶/页边距
走插件纯数据声明，宿主定版令牌与数值；照
cardLayout 的签名/校验/镜像/conformance/
选择键/回落同式。MD 导出无样式不消费。

## 声明（manifest.exportTheme，纯数据无脚本）

```json
{"version":1,"palette":"sepia",
 "typeScale":"large","margin":"wide"}
```

| 字段 | 值域 | 缺省 |
|---|---|---|
| palette | paper 现行默认 / sepia 纸感 / ink 墨色 / forest 林间 | paper |
| typeScale | compact / regular / large | regular |
| margin | narrow / regular / wide | regular |

只认宿主令牌枚举，不带裸颜色/字体/尺寸；
色板数值（浅/深两套：页底/正文/次级/强调/
边框/面）与字阶倍率（0.9/1/1.125）、边距
倍率（0.6/1/1.6，认现行文档边距为基准）
全宿主单源（core export_theme.rs，iOS/Web
同表同判、锁对账）。深浅模式仍认导出当刻
模式，色板只换同模式色值。

## 生效与回落

- 仅安装不生效：只认选择键
  `moment.exportTheme.selectedPluginId.v1`
  所指且已装、启用、声明有效的件（双端同
  字面）；无选择/停用/卸载/声明失效回默认
  文档逐像素不变，重新启用恢复所选。
- 选择面入主题插件详情宿主注入段（设为
  当前主题/恢复默认），扩展面无独立行。
- 宿主宽容降级：未知 version 整表默认、
  未知令牌逐字段回缺省、坏形回默认，永不
  拒包不拒导出。作者工具严格校验：未知
  字段/令牌、version≠1 拒签。
- 消费面：HTML 文档变量（色板/字阶在变量
  生成单点覆写、页边距认
  `data-export-theme-margin` 属性 CSS）、
  PDF 打印主路同 HTML、PDF 自绘回落认同
  令牌（色/字阶经变量表、边距认主题边距）。

## 签名与镜像

- `exportTheme` 在位时签名载荷在 cardL 后
  追加 `\nexpT:<sha256(规范 JSON)>`（绑定
  全量含未知字段）；缺席不占位，存量包
  载荷逐字节不变。双端宿主/作者工具/
  conformance 同式。
- 索引条目镜像 exportTheme（publish 产出、
  conformance 规范 JSON 对账，一侧缺席即
  漂移）；不扩权限，不进 permissionDiff。
- conformance 向量：
  `bridge/contract/export-theme-vectors.json`
  （全值域+未知降级+坏版本+工具严拒格），
  宿主宽容参考解析与工具严格面同判，
  core/Web/iOS 同向量口径。

## 官方件（2026-12-31 首批三件）

导出主题·纸感（sepia/regular/wide）、
·墨色（ink/large/regular）、
·林间（forest/compact/narrow）1.0.0，
纯声明（tools 只读 notes_list 不调用，
同卡片样式件诚实边界），新钥签名、私钥
丢弃，索引镜像同步。真机/Web 实跑待
汇合后验。
