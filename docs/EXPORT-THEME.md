# 导出主题（exportTheme v1）

2026-12-31 美观插件扩围：HTML/PDF 导出文档的
色板/字阶/页边距走插件声明，宿主定版令牌与
数值。公共规矩见
[STYLE-DECLARATION.md](./STYLE-DECLARATION.md)，
本册只留导出差异。MD 导出无样式不消费。

## 声明（manifest.exportTheme）

```json
{"version":1,"palette":"sepia",
 "typeScale":"large","margin":"wide"}
```

| 字段 | 值域 | 缺省 |
|---|---|---|
| palette | paper 现行默认 / sepia 纸感 / ink 墨色 / forest 林间 | paper |
| typeScale | compact / regular / large | regular |
| margin | narrow / regular / wide | regular |

色板数值（浅/深两套：页底/正文/次级/强调/
边框/面）与字阶倍率（0.9/1/1.125）、边距
倍率（0.6/1/1.6，认现行文档边距为基准）
全宿主单源（core export_theme.rs，iOS/Web
同表同判、锁对账）。深浅模式仍认导出当刻
模式，色板只换同模式色值。version 只认 1。

## 生效与消费差异

- 选择面入主题插件详情宿主注入段（设为
  当前主题/恢复默认），扩展面无独立行。
- 宿主降级永不拒导出（余同公共模板）。
- 消费面：HTML 文档变量（色板/字阶在变量
  生成单点覆写、页边距认
  `data-export-theme-margin` 属性 CSS）、
  PDF 打印主路同 HTML、PDF 自绘回落认同
  令牌（色/字阶经变量表、边距认主题边距）。

## 签名与镜像差异

- 签名段在 cardL 后追加（段名见公共模板登记表）。
- 向量覆盖：全值域+未知降级+坏版本+工具严拒格，
  core/Web/iOS 同向量口径。

## 官方件（2026-12-31 首批三件）

导出主题·纸感（sepia/regular/wide）、
·墨色（ink/large/regular）、
·林间（forest/compact/narrow）1.0.0，
纯声明（tools 只读 notes_list 不调用，
同卡片样式件诚实边界）。真机/Web 实跑待
汇合后验。
