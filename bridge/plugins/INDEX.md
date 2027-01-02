# Moment 扩展插件索引规范（Git 索引分发 v1）

裁定 B（2026-12-26）：自有 Git 索引分发——作者
PR 入册、签名 + 评审、轻运营；不自建分发服务器，
索引本身不承载代码，只承载条目元数据与下载指针。
插件包格式与签名载荷见 `docs/MCP-BRIDGE-UPGRADE.md`
§2.2/§七，作者工具 `bridge/plugins/sign-plugin.mjs`。

## 索引文件

- 位置：本目录 `index.json`，随仓库 main 分支发布；
  客户端经 raw 地址拉取（GitHub raw 或等价镜像，
  地址由宿主内置，不由索引自声明）。
- 顶层格式 v1：

```json
{
  "version": 1,
  "updatedAt": "2026-12-26T11:29:41+08:00",
  "plugins": [ { "id": "…", "…": "…" } ]
}
```

| 字段 | 类型 | 口径 |
|---|---|---|
| `version` | int | 索引格式版本，现行 1；客户端遇高于自身支持的版本整表拒绝并明示，不部分解析 |
| `updatedAt` | string | ISO 8601 带时区；每次条目变更同 PR 更新，供客户端判新鲜度与缓存失效 |
| `plugins` | array | 条目数组，一插件一条（同 id 不得重复；历史版本不入索引，只挂现行版） |

## 分页分发（2026-12-31 真分页）

插件页进页卡定因：全量索引（62 条约 166KB）
整拉 + 全量行构建。分发改后端真分页，仍不
自建服务器：`index.json` 为条目真源，
`gen-index-pages.mjs` 派生静态分页面随仓
发布，客户端经同目录 raw 拉取：

- `index-meta.json`：`total`/`counts`（all
  与四分类）/`pages`/`pageSize` + `slim`
  账（每条 id/name/version/tint/page，供
  更新判定、分类计数与按 id 定位所在页，
  不承载全字段）。
- `index-p{n}.json`：全部分类第 n 页；
  `index-cat-{ops|diag|create|connector}-p{n}.json`：
  分类第 n 页。页形 `{version,page,pageSize,total,plugins}`，
  条目与 `index.json` 逐字一致。
- 页长 16：单列行高约 92pt、852 高视口可见
  约 7–8 行（16 约两屏）；双列卡约 110pt、
  两列可见约 12–14 件（16 覆盖首屏加余量，
  进页不追拉第二页）。10 条双列不足一屏、
  进页即追拉，字节差（约 15KB vs 24KB）
  远小于一趟 RTT，故 16。
- 客户端进页只拉 meta + 当前分类第 1 页，
  滚动近底懒加载下一页；切分类拉该分类
  第 1 页。永不全量下载 `index.json`（旧
  宿主仍可拉全量，兼容不破）。
- 条目变更同 PR 跑 `node gen-index-pages.mjs`
  再生派生面（`plugin-cli publish
  --write-index` 自动再生）；锁 [473] 核
  分页重构与 `index.json` 逐字一致、陈旧
  页零残留。

## 条目字段

| 字段 | 类型 | 口径 |
|---|---|---|
| `id` | string | 插件唯一 id，反向域名式（如 `app.moment.official.tag-audit`）；与包内 manifest `id` 逐字一致，入册后不可变更、不可被他人复用 |
| `name` | string | 展示名，与 manifest `name` 一致 |
| `version` | string | 插件 semver（`MAJOR.MINOR.PATCH`），与 manifest `version` 一致 |
| `apiVersion` | string | 宿主 API 版本声明（如 `1.0`），与 manifest 一致；宿主按主版本兼容矩阵拒载不兼容插件 |
| `minHost` | string? | 宿主能力门：所需最低宿主 API 版（如 `1.1`），与 manifest apiVersion 同账；旧宿主不识此字段靠插件 capability 探针降级，新宿主呈现门满足态。只用既有宿主 API 的插件不标门、走 index 独立发布不排 app 包 |
| `author` | string | 作者展示名，与 manifest `author` 一致 |
| `description` | string | 一句话说明（索引侧字段，manifest 无此项；评审时核与实际行为相符） |
| `nameI18n` / `descriptionI18n` | object? | 五语展示名/说明（键 zh-CN/zh-TW/en-US/ja-JP/ko-KR，出现即须五语齐非空）；宿主按当前语言取文、回落 zh-CN 再回落 name/description，manifest 本体不承载本地化 |
| `icon` | object | 特性图标 `{symbol,tint}`（SF Symbol + ops/diag/create/connector 分类色），与 manifest icon 对账、签名载荷绑定，无框呈现 |
| `tools` | string[] | 逐工具声明集（裁定 C），与 manifest `tools` 同集；不得含测试专用工具（uitest/scenarios/metrics/export_probe 族） |
| `publicKey` | string | 作者 Ed25519 公钥 raw 32B 的 base64，与 manifest `publicKey` 一致；同一 id 后续版本换钥须走重新评审（见入册流程） |
| `url` | string | 插件单文件 `.mplugin` 的 https 下载地址；首选本仓 raw 地址，外部地址评审时逐项核（可达、内容与 sha256 对账） |
| `sha256` | string | 下载文件全文的 sha256 小写 hex；与 `url` 指向内容逐字节对账 |

条目字段与 manifest 的一致性（id/name/version/
apiVersion/author/tools/publicKey）是硬口径：索引
只是发现面，安装判据以包内 manifest + 签名为准，
两处不一致即拒绝（防索引被篡改后张冠李戴）。

## 客户端校验口径（安装/更新共用）

顺序执行，任一失败整单拒绝、不落盘、不静默降级，
失败原因明示用户并 Diag 记行（`src=plugin:<id>`）：

1. **拉索引**：拉 `index.json`，校验 `version`
   可支持、JSON 结构与字段类型合法；拉取失败保留
   已装插件现状，不影响运行。
2. **下载**：按条目 `url` 下载单文件，体积上限
   256KB（与宿主脚本上限同口径），超限拒绝。
3. **sha256 对账**：下载字节 sha256 与条目
   `sha256` 逐字相等，不等拒绝（内容被替换或
   传输损坏）。
4. **Ed25519 验签**：解析包头 manifest，按签名
   载荷口径（`moment-plugin-v1` + id/name/version/
   apiVersion/author/publicKey/排序工具集 + 正文
   原文，见 §七）以 manifest `publicKey` 验签；
   验签失败拒绝。单签名口径（2026-12-28
   退役双签名兼容）：`signature` 认含 cfgL
   段的全载荷，骨架前旧宿主不再兼容带
   `configLayout` 的包（等新包再更新），残留
   第二签名段拒绝。索引分发渠道只收已签名插件，
   未签名包不经索引安装（开发者模式本地导入的
   标记口径不变，与索引无关）。
5. **声明校验**：manifest 字段与索引条目逐项
   一致；`tools` 声明走 `BridgeToolDeclaration`
   三拒（未知工具/测试专用/超配对 scope 逐项
   点名）；`apiVersion` 与宿主兼容矩阵相容。
6. **用户确认**：确认页逐工具列声明集与所需
   scope 层、作者与公钥指纹、版本与来源 url；
   用户显式确认后才安装/更新。更新时声明集扩大
   （新增工具或升层）必须重新逐项确认，不沿用
   旧授权静默扩权；声明不变或收窄可一键确认，
   仍须用户点按，不后台自动更新。

运行时权限口径不变：有效集 = 声明 ∩ 配对授权 ∩
桥总开关，写/ops 仍走两段提交与快照管线。

## 链接直装（不经索引）

2026-12-26 裁定补：插件子页粘贴链接直装第三方
插件，与索引安装同校验链。链接须 https（http 与
重定向降级 http 一律拒绝）；下载体积上限 256KB
流式截断；链接可附 `#sha256=<64 位小写 hex>`
片段对账（片段不进请求，附则必逐字相等，不等
拒绝；未附不冒充对账，摘要只记 Diag 账）；随后
Ed25519 验签（未签名仅开发者模式）+ 声明三拒 +
既有安装确认页，任一步失败逐项呈现、不落盘。
Diag 只记 host，不记完整链接。

## 更新判定（semver）

- 以 `id` 对已装插件：索引 `version` 按 semver
  比较，高于已装版即提示可更新；等于或低于不
  提示（索引回滚不触发降级安装，防降级攻击面）。
- `version` 非合法 semver 的条目客户端整条忽略
  并记行，不猜测比较。
- 主版本跨越（MAJOR 变化）或 `apiVersion` 主
  版本变化时，确认页明示不兼容/行为变更风险；
  宿主不兼容的 `apiVersion` 直接拒载并说明，
  不装了再报错。
- 更新失败（任一校验步）保留旧版继续可用，
  不删旧装新。

## 作者入册流程

1. 作者本地用 `plugin-cli.mjs init` 脚手架、
   `simulate` 假宿主模拟（命令位/触发/AI），
   `sign-plugin.mjs keygen` 生成 Ed25519
   密钥对，私钥自持、永不提交仓库；用
   `sign` 对插件单文件签名（私钥经
   `MOMENT_PLUGIN_PRIVATE_KEY` 环境变量、
   `--key-file` 或 `--key-stdin` 传入，不经
   argv），`verify` 自验，`plugin-cli.mjs
   publish` 自动生成索引条目并呈现权限 diff
   （默认只呈现，`--write-index` 才落索引）。
2. 提 PR：插件文件入仓（`bridge/plugins/examples/`
   为示例位，第三方插件文件可放本仓约定目录或
   作者自有 https 地址）+ `index.json` 增/改
   对应条目（sha256 实算、updatedAt 同步）。
3. 签名评审：评审者独立复算 sha256、跑
   `sign-plugin.mjs verify`、核条目与 manifest
   逐项一致、声明工具集与脚本实际调用面相符
   （声明外调用运行时必拒，但评审仍核意图）、
   description 与行为相符、无混淆/动态下载代码。
4. 合入即发布：main 分支 raw 地址即分发面，
   无额外发布动作。吊销 = PR 删除/改条目；
   已装插件不远程强删，靠宿主停用与用户卸载，
   严重问题经 OPS/版本渠道另行处置。
5. 换钥/易主：同 id 换 `publicKey` 视为新作者
   接管，须 PR 说明并重新评审；客户端见已装
   id 公钥变更时按新插件走全量确认，不静默
   沿用旧授权。

## 边界

- 索引不承载代码、不做执行面；下载、验签、
  声明、确认全在客户端宿主，relay 不参与分发。
- 不自建服务器：Git 仓库 + raw 地址即全部
  基础设施，镜像只换拉取地址不换校验口径。
- 索引可被缓存/镜像，安全性不依赖索引本身
  可信：sha256 对账 + Ed25519 验签 + 条目与
  manifest 一致 + 用户确认四层兜底，索引被
  篡改至多导致拒绝安装，不导致装入未授权代码
  （前提是作者公钥经评审入册未被替换——换钥
  流程即为此设）。
