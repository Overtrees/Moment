# 样式声明公共模板（样式插件声明通用规矩）

七册样式规格的公共单源：声明形态、令牌口径、选择与回落、
签名绑定、校验双轨、索引镜像与官方件规矩只在此展开，
各册只留字段、值域与面别差异并指针回本册。

> 文档索引：[DOCS.md](DOCS.md)

**本文目录**

- [适用册与标识登记](#适用册与标识登记)
- [声明通用规矩](#声明通用规矩)
- [令牌口径](#令牌口径)
- [选择、生效与回落](#选择生效与回落)
- [签名绑定](#签名绑定)
- [校验双轨与 conformance](#校验双轨与-conformance)
- [索引镜像、权限与官方件](#索引镜像权限与官方件)

## 适用册与标识登记

app 侧定骨架，样式增改走插件纯数据声明；骨架构成、
数据契约、判别与手势、安全与功能面恒宿主硬编码，
插件只调面令牌。各册标识单源登记如下，册内不复述：

| 册 | manifest 字段 | 选择键 | 签名段 | 向量 |
|---|---|---|---|---|
| [BLOCK-LAYOUT.md](./BLOCK-LAYOUT.md) | `blockLayout` | `moment.blockStyle.selectedPluginId.v1` | `blockL` | `bridge/contract/block-layout-vectors.json` |
| [CARD-LAYOUT.md](./CARD-LAYOUT.md) | `cardLayout` | `moment.cardStyle.selectedPluginId.v1` | `cardL` | `bridge/contract/card-layout-vectors.json` |
| [CARD-LAYOUT-HOSTS.md](./CARD-LAYOUT-HOSTS.md) | `cardLayout.apply` | 同卡片样式 | 同 `cardL` | `bridge/contract/card-layout-host-vectors.json` |
| [NOTE-CARD-LAYOUT.md](./NOTE-CARD-LAYOUT.md) | `noteCardLayout` | `moment.noteCardStyle.selectedPluginId.v1` | `noteL` | `bridge/contract/note-card-layout-vectors.json` |
| [THEME-LAYOUT.md](./THEME-LAYOUT.md) | `themeLayout` | `moment.themeLayout.selectedPluginId.v1` | `themeL` | `bridge/contract/theme-layout-vectors.json` |
| [ICON-PACK.md](./ICON-PACK.md) | `iconPack` | `moment.iconPack.selectedPluginId.v1` | `iconP` | `bridge/contract/icon-pack-vectors.json` |
| [EXPORT-THEME.md](./EXPORT-THEME.md) | `exportTheme` | `moment.exportTheme.selectedPluginId.v1` | `expT` | `bridge/contract/export-theme-vectors.json` |

各选择键互相独立、互不覆盖（册内另有声明者从册内）。

## 声明通用规矩

- 声明是 manifest 内的纯数据对象，无脚本、无回调；
  字段集与值域以各册表为准，表外字段与令牌不生效。
- `version` 只认各册声明的版本集；未知版本整表回
  缺省（域名族册的参选口径见其册）。
- 带 `variants` 的声明变体数 ≤16，超限作者工具拒、
  宿主忽略尾部或整表降级（册内口径为准）。
- 声明不扩权限：不进 permissionDiff，更新走索引
  独立发布、不等 app 包。

## 令牌口径

- 只认宿主令牌枚举，不带裸颜色/字体/尺寸（图标册
  的 SF Symbol 名、主题册的宿主预置色板档位为册内
  例外形态，数值恒宿主单源、声明不携带）。
- 每词缺省 = 现行宿主值：全缺省声明、无声明、未选
  三者逐像素不变；深浅色与五语跟随宿主令牌。
- 语义色与安全呈现（危险/警告/成功、锁定、权限、
  确认面）不在声明面，样式不改其呈现语义。

## 选择、生效与回落

- 仅安装不生效：实际生效只认选择键所指且已装、
  启用、声明有效的件；多件已装未选恒默认骨架。
- 选择存宿主设置（双端同字面），不写笔记数据；
  选择面在样式插件详情宿主注入段（预览+设为当前/
  恢复默认），扩展面无独立行/子页（册内另有声明
  者从册内，如导出主题入主题插件详情段）。
- 停用/卸载/声明失效纯派生回落默认（逐像素不变），
  不写回选择键；重新启用恢复所选。详情提示与各
  消费面同认同一派生单点，不各算一份。
- 渲染热路径只读缓存的归一令牌/派生值，声明只在
  选择或已装集变化时解析（缓存单点见各册）。

## 签名绑定

- 声明字段在位时，签名载荷追加
  `\n<签名段>:<sha256(规范 JSON)>`（段名见登记表，
  段序差异见各册）；绑定全量含未知字段，新词自动
  入绑、签名段式不变。
- 字段缺席不追加、不占位，存量包载荷逐字节不变；
  双端宿主、作者工具与 conformance 同段同式验签。

## 校验双轨与 conformance

- 作者工具严格校验：未知字段/未知令牌/超限/坏
  版本拒签（册内退役词、禁替换面等严拒格见各册）。
- 宿主宽容降级：坏声明/未知版本整表回缺省，未知
  令牌逐字段回缺省，未知字段忽略；永不拒包、
  不白屏、不拒导出。坏形不扩围：写错不变成全局
  生效（域名族匹配细则见其册）。
- conformance 向量（路径见登记表）由
  `bridge/contract/conformance.mjs` 同判宿主宽容
  参考解析与工具严格面，iOS/Web（及 core）宿主
  同向量口径；向量覆盖格见各册。

## 索引镜像、权限与官方件

- 索引条目镜像声明字段（publish 产出），conformance
  以规范 JSON 对账，一侧缺席即漂移。
- 官方件纯声明（占位工具口径见各册）；新钥签名、
  私钥丢弃，索引
  version/sha256/publicKey/updatedAt 同步。
- 换钥更新须全量确认，不沿用旧授权静默更新；
  改声明只发插件新版走索引独立发布。
