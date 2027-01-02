# 宿主 API 升级方案

宿主 API（插件脚本面与桥工具面）的裁定口径、分期内容与出口判据以本文为真源；桥的阶段落地账见 [MCP-BRIDGE-UPGRADE.md](MCP-BRIDGE-UPGRADE.md)，Web 对齐规格见 [`bridge/contract/WEB-HOST.md`](../bridge/contract/WEB-HOST.md)。

> 文档索引：[DOCS.md](DOCS.md)

**本文目录**

- [1 现行面](#1-现行面)
- [2 裁定口径](#2-裁定口径)
- [3 一期：正确性](#3-一期正确性)
- [4 二期：连接器闭环](#4-二期连接器闭环)
- [5 三期：生态](#5-三期生态)
- [6 远期与未裁定](#6-远期与未裁定)
- [7 分期出口判据](#7-分期出口判据)
- [8 宿主缺口普查](#8-宿主缺口普查2026-12-28)

## 1 现行面

已落地：iOS 注入 `moment.call/log/confirm/capabilities/ui`，Web 另有 `moment.data` 隔离区；工具面分查看/修改/维护三层，界面操控为独立第四层；有效权限 = 插件声明 ∩ 配对授权，验签、两段提交、离线队列、事件封帧在位。双端上限同值：执行超时 5 秒、单次运行调用 200 次、脚本与回包各 256KB、单并发。工具清单与件数以契约清单实读为准，不在本文写死。

三期命令位/触发/AI 契约段与启用段已落地（manifest 双端校验 + 规范形哈希进签名载荷 p3 段 + 索引对账；命令位四位（slash/toolbar/noteMenu/home）双端渲染点击运行、触发调度、AI 注入，规格见 `bridge/contract/PHASE3.md`），`features.commands/triggers/ai` 认声明∩授权/模块在位带形态明细。配置与密钥面契约段与实现段已落地（manifest 声明校验 + schema 哈希进签名载荷 + 双端原生渲染/密钥存储/脚本只读面/凭据槽解析），`features.config` 双端回 `true`（见 §4.1）。`moment.net` 网络代理双端已接线（第五维授权默认关、逐次确认，见 §4.2）；`moment.share` 系统分享面双端已接线并默认开（276 翻开，插件页本机开关可关）；附件句柄 Web 已注入启用（276）、iOS 注入未落地如实分端。连接器插件现行只回待发载荷，不直发。

**合批状态**：二期与三期实现已合入 main 并随后续包交付（现行包见 `CONTEXT.md`），命令位四位双端渲染已开；未落地如实分端：iOS 附件注入、Telegram 直发（待授权/凭据/重签名同批）。

## 2 裁定口径

2026-12-27 裁定，以下为现行真源，冲突处以本节为准：

- **网络**：独立第五维授权，默认关；插件须逐项声明精确域名与方法，外发默认逐次确认。Web 不经中继代理转发插件网络请求，保本地优先；受浏览器跨源（CORS）限制的目标如实标注不可达，不冒充可达。
- **密钥与数据**：插件密钥永不同步，只存本机安全存储，插件只见句柄不见明文；非密插件数据同步为远期可选，默认不做。
- **扩展位**：先做声明式命令扩展位（斜杠、工具栏、菜单、首页），由宿主渲染并传上下文，禁止插件自绘 HTML；自定义块型列远期。
- **后台预授权**：只许非破坏动作类。外发与删除的定时运行不预授权，跳过或延至前台确认。
- **AI**：端侧优先；云端走用户自带密钥，OpenAI-compatible 形态先行；独立授权，授权面明示提供商与去向。
- **死循环隔离**：进程隔离真机小包未批准，登记远期（预研见 [PLUGIN-PROCESS-ISOLATION.md](PLUGIN-PROCESS-ISOLATION.md)）；短期以超时即持久停用该插件、用户手动再启用收口。

## 3 一期：正确性

先修正确性与安全，不新增权限面。逐项落码并带负对照：

1. Web 验签载荷补齐 `net/icon` 段，与 iOS 同载荷；一致性检查实跑双端验签函数，带图标或网络声明的签名包双端同判。
2. iOS 补 `moment.data`，语义与配额同 Web；`capabilities` 加性扩展 `hostVersion/features/limits` 与工具层级、形态，缺面回 `false` 不缺键。
3. 统一字节上限口径：`export_note` 上限与插件回包上限不再撞面（统一上限或导出支持 `maxBytes`/分块续读）；列表、搜索、块回读加字节守卫与续读游标；帧超限回错误码，不静默丢弃。
4. 死循环超时即持久停用该插件并明示，手动再启用才恢复；单并发闸占位状态对用户可见。
5. 幂等键绑定工具名、参数哈希与来源命名空间，回放表落盘并设上限与过期；Web 幂等语义与 iOS 对齐。
6. 索引对账补全字段，与索引规范逐项一致；同 id 换钥须全量确认并显指纹，降级拒绝。
7. Web 本地离线队列补排空闭环（属主绑定、执行前重核声明 ∩ 授权、破坏性动作 fresh confirm）并隔离参数存储；闭环未成前 `capabilities` 如实报不可入队。
8. 事件 `poll/unsubscribe` 强制属主校验，诊断主题核维护层授权，跨插件不可读他人事件。
9. 安全面注册表加静态扫描：安装、配对、吊销、配置、分享、确认面不可被界面操控驱动，双端坐标语义对齐。
10. 统一语义：`confirm` 等待不计执行超时并设单次上限与限次；`log` 限速；返回值超限双端报错，不静默截断报成功。
11. `capabilities.tools` 只回真可调集；Web 补查看层门控。
12. 探针与对齐规格登记漂移逐项销账；一致性检查扩向量（签名组合、`capabilities` 形状、条目不一致、批量子声明、队列与事件属主负对照）并进 CI；side-op 不假成功；签名工具私钥不经命令行参数传递。
13. 吊销收口单点化（设备钥与端到端钥同批清）；中继队列失败判定、退避与死信封顶，毒丸不堵队列。

## 4 二期：连接器闭环

按依赖序推进，每件双端同语义、形态差异如实标注：

1. **配置与密钥**：manifest 配置声明、宿主原生渲染、密钥只回句柄供网络与 AI 面注入、配置 schema 哈希进签名载荷。iOS 存 Keychain；Web 存 WebCrypto 并明示同源风险；密钥永不同步。
   - 本段落地状态（契约段）：manifest `config` 声明规格与双端校验、schema 规范形哈希进签名载荷 cfg 段（段序 ui/net/share/cfg/att/p3/icon/net2，缺省载荷不变）已落地，规格见 `bridge/contract/WEB-HOST.md` 二期配置契约节，一致性向量进 conformance（带声明签名包 Web 验签实跑 + iOS 源码静态对账、篡改拒、声明负例同拒、存量载荷不变）。
   - 实现段落地状态（随 276 合批）：宿主原生渲染配置表单（双端详情面，安全标记 `moment.safety.config`，secret 掩码不回显、已存只显已设置与清除）、密钥存储（iOS Keychain ThisDeviceOnly 不同步 / Web WebCrypto AES-GCM 密文 + IDB non-extractable 密钥并明示同源风险）、脚本面 `moment.config.get/has` 只读非密（secret 恒 `null`）、required 未填运行拒 `plugin_config_missing`、更新对账（同 key 同 type 保留、type 变更/key 消失删、同 id 换钥清 secret）、卸载清全部、凭据槽绑定解析 `resolveCredential`（单 secret 默认绑全部槽、多字段显式绑定、无绑/未填回 `net_credential_missing`）供 net 凭据槽消费、AI 面已落地同认此解析点（见 §5）。`capabilities.features.config` 双端回 `true`（Web 认 config.js 模块在位）。规格与负对照见 `bridge/contract/WEB-HOST.md` 二期配置节，conformance 实现段向量 + iOS 锁 [369] / Web 锁 §164。
   - 天气插件化接口预留：首页天气仍为宿主内置数据源、不迁移存量 key；官方天气插件已认 config 面（`lat`/`lon` 必填 + `units` default，脚本 `moment.config.get` 只读），带 key 服务商预留 config secret 字段 `qweather_key`/`caiyun_key` + net 凭据槽 `qweatherKey`/`caiyunKey` 经 `resolveCredential` 注入，不新增 `features.weather`（规格见 WEB-HOST 天气插件化接口预留节）。
   - 配置骨架 `configLayout`（2026-12-28 定版，工具面落地）：manifest 可选声明布局意图，宿主只认骨架原语渲染、视觉认宿主令牌，插件改分组/顺序/折叠只发新版插件包、不发 app。形态 `configLayout:{version:1,sections:[{id,title?,titleI18n?{zh-CN,zh-TW,en-US,ja-JP,ko-KR},collapsed?,rows:[{row:"field",field,control?,visibleWhen?}|{row:"pair",fields:[a,b],visibleWhen?}|{row:"action",action,style?,visibleWhen?}|{row:"note",text?,textI18n?,visibleWhen?}|{row:"divider"}]}]}`，`visibleWhen:{field,equals|notEquals|truthy:true}` 纯数据谓词无表达式。控件按字段 type 约束（text→input/textarea、number→input/stepper/slider、select→segmented（≤3 项）/menu、boolean→switch、secret→仅 secretBox 或缺省不可降级明文），动作白名单 `useCurrentLocation/pickNote/pickDate` 由宿主执行回填，`visibleWhen` 不得以 secret 字段为谓词。签名绑定：cfg 段后追加 `\ncfgL:<sha256(规范 JSON)>`（递归键排序、数组保序、`JSON.stringify` 式无空格、UTF-8 小写 hex；`collapsed:false` 与缺省同形），段序 ui/net/share/cfg/cfgL/att/p3/icon/net2，缺省不占位、存量载荷逐字节不变。单签名全载荷（2026-12-28 用户裁定退役双签名兼容）：`signature` 认含 cfgL 全载荷，manifest 不带第二签名段、残留拒包，骨架前旧宿主不再兼容带 layout 的包（等新包再更新）；`sign-plugin` 单签、publish/conformance 单路校验。分工工具严、宿主宽：签名/`validate`/conformance 严格面拒未知键/行/控件/动作、超限（≤8 组 ≤40 行）、坏引用/重复排/secret 谓词（`sign-plugin.mjs` 导出 `validateConfigLayout`/`layoutCanonical`，`plugin-cli` init 模板带示例、publish 索引镜像 `configLayout` 且排版变更不进权限 diff）；宿主渲染宽容降级（未知 version/row/control/action 跳行或回默认控件、整表不可解析回字段序单组、未排字段自动追加末组，永不白屏），宿主宽容不反推工具放行。天气官方插件已迁移（位置组坐标 pair+定位胶囊、显示组单位 segmented、密钥组折叠双 secret，组名五语，1.1.0→1.2.0，索引条目同步）；重签名与 sha256 回填、双端宿主解释器渲染待主线/宿主线收口，未验不记已落地。
   - 插件预览声明 `preview`（2027-01-02 用户裁定）：manifest 可选声明 `{version:1,source,layout:inline|stacked,fields:[city|temp|condition 子集序],status:{system|qweather|caiyun|updated|stale|last|customKey|retry:bridge.* 文案键},empty,retry}`，宿主通用解释器认声明渲染宿主快照句柄只读（现行数据源 weather），无声明不显预览、声明坏宽容降级不显不拒包，删天气 id 特判；签名绑定 live 段后追加 `\nprev:<sha256(规范 JSON)>`，宿主 API 1.2，天气插件 1.3.0 以 minHost 1.2 走 index 独立发布。
2. **`moment.net`**：精确域名、方法与凭据槽声明，宿主拼 URL 并注入凭据，HTTPS-only，防 SSRF 与重定向换域；独立第五维授权默认关，外发默认确认。先以 Telegram 连接器打样。Web 不经中继代理，CORS 不可达如实标注。契约与落码状态见 [`bridge/contract/NET.md`](../bridge/contract/NET.md)：276 合批四段开关翻开、双端注入 `moment.net.request` + 确认面 + 传输（iOS URLSession/Web fetch），第五维授权默认关逐条目勾选、逐次确认，凭据认配置密钥面；授权勾选 UI 归设置/扩展面属主线，Telegram 直发升级待授权/凭据/重签名同批。
3. **`moment.share`**：系统分享面，用户手势触发、目标由用户选、后台拒绝；无发布 API 的平台只做分享拉起，不冒充直发。契约（2026-12-27 二期线 C 落码，`features.share` 276 翻开默认开）：manifest 声明 `"share":["text","url"]` 子集（无重复，签名载荷 `share:` 段绑定，索引条目同字段对账）；`moment.share({title?,text?,url?})` 同步语义，title 伴随 text/url、单独不成立，text ≤32768B、title ≤200 字、url ≤2048 字且只认 http/https 禁内嵌凭据；门序配额（单次运行限 3、计入 call 配额）→ 开关（关回 `share_disabled`）→ 声明（超声明 `scope_denied`）/载荷（`invalid_params`）→ 前台呈现（后台/无呈现面 `share_unavailable`），等待不计执行超时上限 180s；回 `{presented,completed,target}`，用户取消 `completed:false` 不抛错，Web `target:null` 不虚报。iOS 注入面与 `UIActivityViewController` 衔接在位（安全面标记 `moment.safety.share`，开关只认本机设置、默认开、插件页开关行可关）；Web 同形模块 `plugin-host/share.js`（`navigator.share` 衔接）已随资产装载，host.js/panel.js 注入接线已随 275 合批落地、276 翻开默认开并补面板开关行（Web 带 share 声明包按 share 段验签、`capabilities.features.share` 双端认本机开关∩声明）。conformance share 向量锁门序/回码/常量双端同值与 Web 接线。
4. **附件句柄**：不透明句柄供网络、AI、分享面消费，字节不进脚本；确需字节时分块传输，写入走 begin/chunk/commit 原子落块。契约与落码状态见 [`bridge/contract/ATTACHMENT-HANDLES.md`](../bridge/contract/ATTACHMENT-HANDLES.md)（双端同形状态机已落、锁定篇默认不可读；276 Web 注入启用：manifest `attachments:true` 声明进签名 att 段、Worker `moment.attachments` 注入、面板钩子接 Rust 真存储（篇属主+锁定复核、commit 原子落块），`features.attachments` 双端认声明∩授权（iOS 注入 2026-12-28 线 K 落地、featureEnabled 已翻 true））。

## 5 三期：生态

本段落地状态（契约段，随 276 合批）：命令位、触发、AI 三面 manifest 声明规格与双端校验、规范形哈希进签名载荷 p3 段（cfg/att 后、icon 前，缺省载荷不变）、索引对账、作者工具 `validate` 与类型声明已落地，规格见 `bridge/contract/PHASE3.md`，conformance 向量锁声明负例/篡改/换序同哈希/存量不变。启用段已落地：命令位四位双端宿主渲染+点击运行+逐插件授权、触发调度器与运行账、AI 独立授权与提供商注入；作者工具链 `plugin-cli.mjs` init/simulate/publish 与假宿主 `phase3-host.mjs` 已摘入（fb7 独有价值，现 main 三期实现为准、余舍弃登记）。`capabilities.features.commands/triggers/ai` 认声明∩授权/模块在位，授权默认关、存量包零行为变更。

- 声明式命令扩展位 `contributes.commands`：斜杠、编辑工具栏、笔记菜单、首页四位，宿主渲染、点击即手势，不需界面操控层；禁插件自绘 HTML。
- 触发声明 `triggers`（定时、事件、快捷指令）：宿主调度、幂等 runId、确认策略三选（跳过、延前台、非破坏动作类预授权），事件防自激环；Web 只报打开时补跑，不冒充后台。
- 事件主题扩充：`notes.changed` 增变更字段、来源插件与 docHash，新增附件、标签、备份、插件生命周期、队列主题，注册表版本化。
- `moment.ai.generate`：端侧优先，用户自带密钥 OpenAI-compatible 先行，外部 MCP 为另一档；独立授权明示提供商，密钥走密钥面与域名白名单，用量设上限，防提示注入。启用段已落：双端注入、独立授权默认关逐 mode 勾选绑声明指纹、端侧无可用诚实回 `ai_provider_unavailable` 不冒充、byok 宿主拼 URL 注入 config secret 精确字段、用量账本机当日，`features.ai` 认声明∩授权（规格 `bridge/contract/PHASE3.md` §5）。
- 批量读：子调用逐个核声明、授权与配额，总字节封顶；批量声明展开供确认页呈现，不作扩权通道。
- 长任务：超时错误带 `outcomeUnknown` 与同幂等键重试说明；任务句柄轮询或声明式长超时档（安装时明示）。
- 分页游标不透明化，搜索补游标，诊断游标含同毫秒序号。
- 错误码登记单源：码、`retryable`、`outcomeUnknown` 双端同名，插件信封透传。
- `minHostVersion` 与 `requiredFeatures` 进签名载荷；加面升次版本。
- 作者工具链：CLI 初始化、校验、模拟、运行、测试与类型声明，确定性假数据与调用录制；发布时自动生成索引条目与权限 diff。
- 商店呈现：更新日志、发布时间、兼容预标注，更新确认显日志与权限 diff；官方徽章认公钥指纹注册表，不认作者文案；Web 商店详情与 iOS 对齐。
- 调用账聚合：按插件统计运行、调用、失败率、错误码分布与耗时分位，本地不上传；索引缓存与快照按需生成。
- 依赖声明与安装解析；客户端密钥轮换；索引签名、镜像与单调性。

## 6 远期与未裁定

远期：评分系统、插件互调（权限取交集）、自定义持久块型与首页自定义视图、非密插件数据同步、搜索倒排大改、常驻实时事件监听、授权层拆分、死循环进程隔离（见预研册，启动须另行批准）。

未裁定，落码前须先定：可中断引擎与长超时档取值、授权层拆分粒度、二进制面授权归属、索引签名与镜像形态、远程停用已装插件的吊销名单、导出上限取值、本地队列最终形态、评分与官方注册表形态。

## 7 分期出口判据

| 期 | 出口判据 |
|---|---|
| 一期 | 双端同包可装可跑；同脚本对照核心子集双端同判绿；负对照（越权、篡改、跨属主、超限）双端同拒 |
| 二期 | 一个连接器真外发闭环双端成立（配置与密钥、网络授权与确认、真外发、回执与失败如实回报）；Web 形态与 CORS 限制如实标注 |
| 三期 | 命令位、触发、AI、作者工具链各自双端同语义落地；第三方插件可凭工具链独立完成开发、签名、发布与更新 |

## 8 宿主缺口普查（2026-12-28）

三面对照：app UI 动作 / 桥工具面（普查时
62 件，补齐后 65 件）/ 插件 API 面。判定三类：
补桥工具、补插件 API、故意不开放（安全面）。
补齐落码与桥工具注册表同文件分区，须与在飞
线协调后单源落地（注册表/权限声明/五语/锁
带负对照/连接器文档同批），宿主专属工具插件
不可声明防套娃。

### 8.1 缺口矩阵（只列缺口与故意不开放）

| 动作 | UI | 桥 | 插件 API | 判定 |
|---|---|---|---|---|
| 插件安装/更新（商店索引） | 有 | 无 | 无 | 补桥 `plugins_manage`：仅索引件、ops+两段提交，复用 download/preview/install 单源；权限 diff/换钥回码拒、须 UI 确认 |
| 插件卸载/启停 | 有 | 无 | 无 | 补桥 `plugins_manage` 同件（uninstall/set_enabled） |
| 插件配置写（非密） | 有 | 只读 get | 自读 | 补桥 `plugins_manage` config_set，非密字段整批校验零写入语义认 ConfigStore.save |
| 插件配置写 secret | 有 | 无 | 无 | 故意不开放：密钥类，凭据不经 MCP（设置工具现行口径），secret 只 UI 写入、桥只回 hasValue |
| 侧载链接/文件导入插件 | 有 | 无 | 无 | 故意不开放：任意代码入境须确认页+指纹（MCP-BRIDGE-UPGRADE §五不开放任意下载加载） |
| 逐插件授权勾选（net/ai/命令/触发/界面） | 有 | 无 | 无 | 故意不开放：确认面，远程不可自授扩权；授权默认关逐项勾选（§2、DESIGN 安全面宿主硬编码） |
| 开发者模式开关 | 有 | 无 | 无 | 故意不开放：侧载门安全面 |
| 触发/命令/联网/AI 授权态与运行账读 | 有 | 无 | capabilities 自报 | 补桥读面：`plugins_list` 扩字段回授权态，不新件 |
| 改标题/置顶 | 有 | 无（create 有 title） | 无 | 补桥 `notes_update_meta`（write+加密帧，title/pinned） |
| 编辑器选区读/定位偏移 | 有 | 无（focus 只认块首尾） | invocation 仅手势给 selectionText | 补桥扩既有：`editor_get_state` 回 selection、`editor_focus_block` 扩 offset+length 区间，不新件（已落地） |
| 多选合并导出 | 有 | 单篇 export_note | 无 | 补桥扩 `export_note` ids 多篇（打包形态与字节上限评估后落，P2） |
| 撤销/重做 | 有 | 无 | 无 | 故意不开放：会话栈语义，数据写快照恢复面已替代 |
| 查找替换 | 有 | 无 | 无 | 不补：搜索+块写组合可达 |
| 系统分享拉起 | 有 | 无 | moment.share 有 | 故意不开放桥面：分享须用户手势选目标（§4.3），插件面已有 |
| 笔记锁定/解锁 | 有 | 无 | 无 | 故意不开放：锁定篇全域除外、生物识别不可远程（DESIGN 权限格小标口径） |
| 清空回收站（批量永删） | 有 | 逐篇永删有 | 无 | 故意不补批量：逐篇 ops+两段+confirmMemoId 为安全形态 |
| 备份导出 zip/导入合并 | 有 | 无 | 无 | 故意不开放：全库外发/全库覆盖须 UI 手势与确认面；单篇导出与快照恢复已是受控面 |
| 快照列表读 | 历史有 | 只有 restore（id 来源仅写回包） | 无 | 补桥 `backup_snapshots_list`（ops 只读），使恢复面闭环 |
| 设置开关 recycleAutopurge/diag trace | 有 | 白名单仅 diagAutodel | 无 | 补桥扩白名单两键 + settings_get 扩读；外观/字号纯呈现远程无消费方，不补并登记 |
| share 开关/配对/吊销/四层勾选调整 | 有 | 只读 status | 无 | 故意不开放：确认面与防自锁，远程不可扩权或吊销自身通道 |
| 天气 key 写入 | 有 | 只清不写 | 无 | 故意不开放：密钥类现行口径 |
| 插件互调/读他插件配置与隔离区 | 无 | hostOnly 拒声明 | 无 | 故意不开放：防套娃与隔离（§2.3 权限合流） |
| moment.net/config/attachments 类型声明 | — | — | 运行时已注入、d.ts 缺 | 补插件 API 声明面（作者工具链），与 compose 型同批 |
| Web plugins_run 实现 | 有（面板运行） | 注册表在、implemented 缺 | — | 补 Web 实现或如实回不可用码，不虚报（与线 F 分区核） |

已齐面（不列缺口）：插件运行/盘点/配置读、
编辑器开篇/落焦/插入/块写/斜杠等价/单篇
导出、笔记 CRUD/搜索/批量、回收站列举
（includeDeleted）/任意篇恢复/永删、diag
读/搜/聚合/自检触发（uitest/scenarios）、
队列 list/result、ops 命令签发撤销、救援面。
relay 描述「恢复仅最近一篇」已过期，随补齐
批修正。

### 8.2 补齐账（2026-12-28 已落地，锁 [401]）

新工具 3 件（62→65）：`plugins_manage`
（ops+两段+hostOnly）、`notes_update_meta`
（write+加密帧）、`backup_snapshots_list`
（ops 只读）。扩既有 4 处：`plugins_list`
授权态字段、`editor_get_state`/`editor_focus_block`
选区、`export_note` 多篇 ids（评估后落：
md/html 认 UI 多选合并单源、2..50 篇、单回
512KiB 上限同单篇、offset/maxBytes 分块续
读，zip/pdf/card 二进制不出桥）、设置开关
白名单扩两键。插件 API 补 d.ts 三面类型
（net/config/attachments，双端已注入
如实标注）。Web `plugins_run` 已
补实现入 implemented（runId 登记保留 20
次），两段令牌账提升模块级根治 relay 每调
新建 dispatcher 令牌即失。首装无已装基线不
算权限 diff（有效集声明∩配对勾选、各面授
权默认关不随装开启），更新任一权限面变更
或换钥回码拒须扩展页 UI 确认。relay
`notes_restore_deleted` 过期描述已修正为
任意篇恢复。G2 合并同批（线 K/J 重叠
项）：选区 length 区间设置双端+relay、
featureEnabled 翻 true、Web 媒体/卡型面
同步（makeBlockNode 18 型）、d.ts 双端
已注入表述；编辑页 census 真缺口清零、
直达+可达 65/71（92%）。未验：Swift 真编译待 CI、真机
终判未报、Web 未部署（部署账报协调者）。
故意不开放 12 项见矩阵判定列。插件件无新
发布需求（缺口全在宿主面）；index 门字段
（minHost/apiVersion）现行仅 input-selftest
一件带 minHost，余件 apiVersion 1.0 如实。
