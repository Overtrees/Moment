# 声明契约：configLayout / preview / widget

manifest 三面声明式开放骨架的字段规格真源：
配置骨架 `configLayout`、插件预览 `preview`、
小组件 `widget`。裁定与分期口径认
`docs/HOST-API-UPGRADE.md`，本文只管字段、
枚举、签名段、降级与权限边界；三面同式：
插件只声明意图与字段序，宿主通用解释器以
自有令牌渲染，插件不带颜色/字体/尺寸裸值、
不自绘 HTML、脚本不进呈现进程。分期状态
见 §4，未合入面不写已落地。

**本文目录**

- [0 公共口径](#0-公共口径)
- [1 configLayout 配置骨架](#1-configlayout-配置骨架)
- [2 preview 预览声明](#2-preview-预览声明)
- [3 widget 小组件声明](#3-widget-小组件声明)
- [4 分期账](#4-分期账)

## 0 公共口径

**规范 JSON 与签名段**：三面各以
`\n<段>:<sha256(规范 JSON)>` 进签名载荷
（递归键排序、数组保序、JSON.stringify 式
无空格转义、UTF-8 小写 hex），绑定声明
原始全量含未知键/行，降级渲染不影响验签；
声明缺省或 `null` 不占位，存量载荷逐字节
不变。单签名全载荷（2026-12-28 裁定退役
双签名兼容）：`signature` 认含全部声明段
的全载荷，残留第二签名段拒包。段序全表
（tools 行与正文之间，缺省跳过）：

```text
ui / net / share / cfg / cfgL / cardL /
themeL / noteL / expT / iconP / blockL /
live / prev / wid / att / ntf / p3 /
icon= / net2
```

`cfgL` 认 configLayout、`prev` 认 preview、
`wid` 认 widget（`wid` 为 2027-01-02 新增
段，紧随 `prev`、在 `att` 前）；其余段
规格认各自契约册。篡改声明任一字段或整段
增删，验签必拒 `plugin_signature_invalid`。

**工具严、宿主宽**：作者工具
（`bridge/plugins/sign-plugin.mjs` 的
validate 面）与 conformance 严格面拒未知
键/枚举/行型、超限、坏引用、重复声明，
坏声明不产签名；宿主渲染宽容降级（未知
跳过或回默认、整表不可解析回内建形态），
永不白屏、永不因声明坏拒包。宿主宽容不
反推工具放行。索引条目镜像三面声明原文，
与 manifest 认规范 JSON 对账，一侧缺席即
漂移（publish 镜像面同步产出）。

**minHost 门**：新面以宿主 API 次版本标门，
带门件 `apiVersion` 与索引 `minHost` 同值
且不低于门版，商店预标注兼容；旧宿主不识
新签名段时验签拒，不静默降级装包。各面
门版见各节。

**权限边界总则**：声明不扩权。三面只消费
宿主已发布的只读快照句柄与既有配置面，
不新增工具、网络、数据读权限，不读他插件
配置与隔离区，secret 值永不进声明、快照
与呈现面；有效权限仍认声明 ∩ 配对授权。
设为当前、安装确认、授权勾选等安全面恒
宿主硬编码，插件不可自设、不可驱动确认面
（界面操控第四层同样除外）。

## 1 configLayout 配置骨架

2026-12-28 定版。manifest 可选声明配置页
布局意图（分组/顺序/折叠/控件/条件显隐/
宿主动作钮），插件改排版只发新版插件包、
不发 app；无声明回字段序单组现行渲染。
字段规格自 `docs/HOST-API-UPGRADE.md` 压缩
复述迁入本节为真源。

```json
"configLayout": { "version": 1, "sections": [{
  "id": "location", "title": "位置",
  "titleI18n": { "zh-CN": "位置", "en-US": "Location" },
  "collapsed": false,
  "rows": [
    { "row": "pair", "fields": ["lat", "lon"] },
    { "row": "action", "action": "useCurrentLocation",
      "style": "capsule" },
    { "row": "field", "field": "unit",
      "control": "segmented",
      "visibleWhen": { "field": "enabled",
                       "truthy": true } },
    { "row": "note", "text": "说明文字" },
    { "row": "divider" } ] } ] }
```

| 键 | 必填 | 值域 |
|---|---|---|
| `version` | 是 | 恒 `1`，未知版本宿主整表降级 |
| `sections` | 是 | 1..8 组，总行数 ≤40 |
| `sections[].id` | 是 | `^[a-z][a-z0-9_-]{0,31}$`，组间唯一 |
| `sections[].title` | 否 | 非空 ≤60 码点，禁控制字符与孤代理 |
| `sections[].titleI18n` | 否 | 键只许 `zh-CN/zh-TW/en-US/ja-JP/ko-KR`，值同 title 域；呈现认当前语→`title`→`zh-CN` |
| `sections[].collapsed` | 否 | 布尔；仅 `true` 入规范形（`false` 与缺省同形）；无标题组宿主降常展开 |
| `sections[].rows` | 是 | 非空行数组，五型见下 |

行型（每行只许本型键集，未知键工具拒）：

| `row` | 键 | 值域 |
|---|---|---|
| `field` | `field`、`control?`、`visibleWhen?` | `field` 须指向已声明 config 字段且全表只排一次；`control` 按字段 type 约束（下） |
| `pair` | `fields`、`visibleWhen?` | 恰两字段并排，各只排一次；宿主坏/已排者剔除，剩一降单字段行 |
| `action` | `action`、`style?`、`visibleWhen?` | 动作白名单 `useCurrentLocation/pickNote/pickDate`，宿主执行回填；`style` 只许 `capsule/plain` |
| `note` | `text?`、`textI18n?`、`visibleWhen?` | `text` 与 `textI18n` 至少一在位，≤200 码点；`textI18n` 键域同 titleI18n |
| `divider` | 无 | 只许 `row` 一键 |

控件按字段 type 约束，越界工具拒、宿主回
默认控件：text→`input/textarea`、
number→`input/stepper/slider`（slider 须
双界有限值域）、select→`segmented`（选项
≤3）/`menu`、boolean→`switch`、
secret→仅 `secretBox` 或缺省，恒掩码、
不可降级明文。`visibleWhen` 为纯数据谓词
`{field, equals|notEquals|truthy:true}`，
恰一谓词、无表达式；谓词值须与目标字段
type 同型（select 认字符串面不强绑 options，
text 空串谓词合法）；secret 字段不得作谓词
（防侧信道探值），宿主遇 secret/不存在
字段/形态坏谓词忽略条件、该行恒显。

降级（宿主宽）：version≠1 或结构坏整表回
字段序单组；未知行/动作跳过、未知或不兼容
控件回默认、坏引用跳过、重复排首胜、超限
截断（≤8 组 ≤40 行）、未排字段自动追加末组
（不丢配置入口，追加不受行上限截断）。
动作实现面分端如实：`useCurrentLocation`
双端已实现回填，`pickNote/pickDate` 未实现
声明即跳过该行。签名段 `cfgL` 紧随 `cfg`；
不设 minHost 数值门，兼容性认签名段——
骨架前旧宿主不兼容带 layout 的包（验签拒），
索引以声明在位预标注。天气官方插件三组
（位置/显示/密钥）为首个迁移件。

## 2 preview 预览声明

2027-01-02 定版，weather 源先行；同日续裁
扩源 recent/pinned/todo 已合入（分期见 §4，
随 328 进包）。manifest 可选
声明插件详情预览的数据源句柄、字段序、
版式令牌与状态文案键，宿主通用解释器认
声明渲染宿主快照只读，删天气 id 特判；
无声明不显预览，声明坏宽容降级不显、不拒包。

```json
"preview": { "version": 1, "source": "weather",
  "layout": "widgetMedium",
  "fields": ["city", "temp", "condition",
             "high", "low", "hourly"],
  "status": { "system": "bridge.weather_preview_system",
              "stale": "bridge.weather_preview_stale" },
  "empty": "bridge.weather_preview_empty",
  "retry": true }
```

| 键 | 必填 | 值域 |
|---|---|---|
| `version` | 是 | 恒 `1` |
| `source` | 是 | `weather/recent/pinned/todo` |
| `layout` | 否 | weather 认 `inline`（缺省）/`stacked`/`widgetMedium`；recent/pinned/todo 认 `list`（缺省）/`hero`/`compact`/`inline`/`stacked`，与 §3 widget 版式同名同义；错配作者工具拒、宿主宽容降级（非天气 `widgetMedium` 降 `list`、天气 `list/hero/compact` 降 `stacked`） |
| `fields` | 否 | 按源字段集子集保序不重复；缺省序：weather `city/temp/condition/high/low/hourly`、recent/pinned `title/excerpt/detail/count`、todo `checked/title/detail/count` |
| `status` | 否 | 只认 weather 源（非天气携之工具拒）；键只许 `system/qweather/caiyun/updated/stale/last/customKey/retry`，值须 `bridge.*` 文案键（≤80） |
| `empty` | 否 | `bridge.*` 文案键，空态文案；缺省 weather 认 `bridge.weather_preview_empty`、笔记源认 `bridge.widget_<source>_empty` |
| `retry` | 否 | 只认 weather 源（非天气 `true` 工具拒）；布尔，缺省 `true`，失败态是否显重试钮 |

字段集按源分账，跨源字段工具拒、宿主整卡
不显：weather 源认
`city/temp/condition/high/low/hourly`；
recent/pinned 认
`title/excerpt/detail/count`，todo 认
`title/detail/count/checked`（`checked`
只呈现勾选态、不触发勾选）。`widgetMedium`
认小组件中卡布局（页眉图标型名更新时刻、
温度左置、高低温+城市状况右列、逐时 5
时段横排），`list/hero/compact` 认 §3
同名版式，`inline/stacked` 认字段序
单行/纵列。值域三面（作者工具严校验、
iOS/Web 解释器）同表，收口复核一致。
数据源认宿主快照句柄只读（weather 认天气
快照、笔记源认小组件快照同源组装），锁定/
待删篇不入，`checked` 只读呈现不勾选，
预览面不写数据。Web 同式解释器认本机缓存
快照，缺字段缺席不占位。签名段 `prev`
紧随 `live`；weather 面随宿主 API 1.3 交付
（天气 1.4.0 以 minHost 1.3 走 index 独立
发布），扩源与新字段认宿主 API 1.4 标门，
旧宿主遇新源声明整卡不显不拒包（签名段
同式、验签不破）。

## 3 widget 小组件声明

2027-01-02 用户裁定小组件开放骨架补齐，
契约与实现已合入（分期见 §4，随 328
进包，真机图库目视待判）。manifest 可选
声明小组件型别，宿主以通用槽位型预注册
进系统图库承载：安装不等于生效，插件详情
设为当前后槽位型内容才认声明，恢复默认/
停用/卸载回内建四型（最近/置顶/待办/天气，
图库直选默认生效口径不变）。插件改型别
只发新版插件包、不发 app。

```json
"widget": { "version": 1, "kinds": [{
  "id": "today-todo", "title": "今日待办",
  "description": "未完成待办与计数",
  "icon": "checklist", "source": "todo",
  "layout": "list",
  "fields": ["title", "detail", "count"],
  "sizes": ["small", "medium", "large",
            "accessory"] } ] }
```

| 键 | 必填 | 值域 |
|---|---|---|
| `version` | 是 | 恒 `1` |
| `kinds` | 是 | 1..4 型 |
| `kinds[].id` | 是 | `^[a-z0-9][a-z0-9_-]{0,31}$`，型间唯一；只作声明内标识，不作系统 kind id |
| `kinds[].title` | 是 | trim 后非空 ≤40 码点，禁控制字符，图库型名（不带 app 前缀） |
| `kinds[].description` | 否 | trim 后非空 ≤120 码点，图库描述与实际型对应 |
| `kinds[].icon` | 否 | SF Symbol 名 `^[a-z0-9.]{1,60}$`，缺省/坏值回拼图徽章；色调认主题 live/分类色派生，不声明裸色 |
| `kinds[].source` | 是 | `recent/pinned/todo/weather` |
| `kinds[].layout` | 否 | `list`（缺省）/`hero`/`compact`（下） |
| `kinds[].fields` | 否 | 按源字段集子集保序不重复，缺省认该源缺省序（下）；recent/pinned 认 `title/excerpt/detail/count`，todo 认 `title/detail/count`（勾选圈认源派生不作字段），weather 认 `title/temp/condition/high/low/hourly/detail`（`title` 为城市标题） |
| `kinds[].sizes` | 否 | `small/medium/large/accessory` 非空子集，缺省四档全声明；只收窄不出新档，`accessory` 认锁屏三族派生 |

缺省字段序：recent/pinned 认
`title/excerpt/detail/count`，todo 认
`title/count`，weather 认
`title/temp/condition/high/low/hourly`。

版式令牌：`list` 逐行列表（行数随档，
逐行深链直达篇，todo 勾选圈认源派生
与现行 intent 指令队列）；`hero` 主值大字
主位（weather 温度、笔记源首行标题）加
次级字段列；`compact` 单行摘要（图标+
主字段+计数），锁屏档同认。呈现认宿主
令牌与主题插件 `themeLayout.live` 样式槽位
（设为当前三面同生效口径不变），精细度
（内距/字号/行高/分隔）认内建骨架令牌
单源，声明不带样式值。

槽位与生效：通用槽位型以固定系统 kind id
预注册进图库（登记：2 槽，id 恒
`MomentWidgetSlot1`/`MomentWidgetSlot2`，
声明 `kinds[].id` 不入系统注册面；槽 1
认声明首型、槽 2 认次型、仅一型时同认
首型不空置，声明快照认 App Group
`widget-decl.v1`）；无生效声明时槽位型
呈现空态指路扩展页设为当前不空白，
设为当前后同槽位换声明型别（图库名/描述/
图标随声明、已添加小组件不失效），选择键
单源同样式族（`moment.widget.selectedPluginId.v1`，
详情页设为当前/恢复默认，桥
`plugins_manage` set_current 扩 widget 族
同门 ops+两段），切换后
`reloadAllTimelines`。数据认主 App 经
App Group 下发的快照只读（appex 不读库、
不跑插件脚本），锁定/待删篇不入，空态
带动作引导。Web 无小组件面，声明解析
忽略不报错，详情预览认 §2 同源快照。

降级（宿主宽）：version≠1/结构坏/全型皆坏
整段不生效回内建；未知 source/layout 的型
丢弃、非法字段逐个丢（丢空回缺省序）、
sizes 同式、重 id 后者丢、坏 icon 回拼图
徽章，永不白屏不拒包。签名段 `wid` 紧随 `prev`；宿主
API 1.4 标门，带 widget 声明件
`apiVersion`/`minHost` 不低于 1.4，旧宿主
不识 `wid` 段验签拒、商店预标注。

## 4 分期账

契约/实现/已合入/进哪包分开记，未合入
不写已落地；实现合入后同批回填本表与
`docs/HOST-API-UPGRADE.md`。

| 面 | 契约 | 实现 | 已合入 | 进哪包 |
|---|---|---|---|---|
| configLayout | 已立（本册 §1，2026-12-28 定版规格迁入） | 工具严校验、iOS/Web 解释器、conformance 向量、天气迁移 | 是 | 已随 276 后逐包交付，现行包见 `CONTEXT.md` |
| preview weather 源 | 已立（本册 §2） | 工具严校验、双端解释器、`prev` 段、索引镜像，天气 1.4.0 minHost 1.3 独立发布 | 是 | 随宿主 API 1.3 包交付，真机判读认 `CONTEXT.md` 现行状态 |
| preview 扩源（recent/pinned/todo 与新字段） | 已立（本册 §2，2027-01-02） | 双端解释器新源/新字段（锁定篇不入源、checked 只呈现）、工具严校验值域扩、conformance/CC520 负对照锁，官方置顶笔记 1.2.0 带 pinned preview 走 index | 是 | 未进包，随 328（宿主 API 1.4） |
| widget 声明与通用槽位型 | 已立（本册 §3，2027-01-02） | `wid` 段四面同式、工具严校验、双通用槽位型（`MomentWidgetSlot1/2`）预注册小中大+锁屏、设为当前选择键与声明快照下发、官方今日小组件 1.0.0 走 index，conformance/§184 负对照锁 | 是 | 未进包，随 328（宿主 API 1.4）；真机图库槽位目视待判 |
