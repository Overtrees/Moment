# 官方插件首批与 Scenarios 可改写盘点

2026-12-26 裁定：场景逻辑改写为官方脚本插件
经 Git 索引下载复用；测试专用工具（uitest/
scenarios/metrics/export_probe 13 件）保持隔离
服务判定门，不进插件生态。

## 首批四件（索引在册）

| 插件 | id | 声明工具 | 来源 |
|---|---|---|---|
| 批量打标签 | `app.moment.example.batch-tag` | notes_list、editor_insert_block | 阶段四示例 |
| 导出核对 | `app.moment.official.export-audit` | notes_list、export_note | multiselect_export 纯工具面 |
| 标签审计 | `app.moment.official.tag-audit` | notes_list | 新增只读审计 |
| 空笔记清理 | `app.moment.official.empty-cleanup` | notes_list、notes_soft_delete | delete_restore_roundtrip 纯工具面 |

删除类口径：`moment.confirm(标题, 预览清单)`
宿主单点两段确认——预览清单由用户确认后才
执行，取消/无呈现面/超时未答一律零删除；
软删进回收站可恢复，非永久删除。confirm
等待期顺延执行 deadline，标题带插件名防冒充。

签名：三件官方插件同作者密钥（公钥见索引），
私钥不入仓；后续改版须同钥重签，换钥走
INDEX.md 重新评审口径。

## Scenarios 可改写清单（盘点结论）

纯工具调用、可改写为插件（后续批次候选）：
multiselect_export（已改写）、delete_restore_
roundtrip（已改写）、multiselect_delete、
delete_burst_roundtrip、recycle_bin_roundtrip、
language_roundtrip、weather_settings_flow、
ops_convergence（只读面）。

不可改写（依赖 UI 驱动/内部指标/系统面，
保持测试面隔离）：drag_semantic_reorder、
editor_selection_crossline、bg_apply_instant、
attachment_gc_roundtrip、snapshot_* 三件、
safe_mode_drill、ops_command_drill、
cache_clear_drill、persist_snapshot_isolation。

## 运维续批三件（2026-12-26 档1裁定）

AI 链接跑运维走插件面，不开放测试工具
scope。续批全只读、最小声明：

| 插件 | id | 声明工具 |
|---|---|---|
| 健康检查 | `app.moment.official.health-check` | bridge_status、app_state、rescue_status、notes_list |
| 数据审计 | `app.moment.official.data-audit` | notes_list、notes_get |
| 备份核对 | `app.moment.official.backup-audit` | notes_list、export_note、app_state |
| 诊断联动 | `app.moment.official.diag-linkage` | diag_stream_snapshot、bridge_status、app_state |

索引合计八件。续批签名用新官方密钥
（首批私钥已丢弃，换钥如实登记于此；
公钥见索引条目），私钥不入仓。诊断联动
（2026-12-26 裁定）归维护层：diag.stream
主题与 diag_stream_snapshot 同门，未授
维护回 scope_denied，安装明示诊断含笔记
标题/标识隐私面；签名再换新钥、私钥丢弃。备份核对
工具面无备份文件清单，核导出完整性与
回收站恢复点，不冒充备份文件校验。

权限口径（2026-12-26 裁定）：插件权限
统一跟随配对页，首次配对（注销后再配对
算首次）所选候选权限（查看/修改/维护/
界面操控四层，界面操控独立勾选）即插件
可用上限，不做只读限制。有效权限 =
声明 ∩ 配对授权；已授部分可运行，未授
部分运行时拒绝、授予后生效。运维插件按实际需要
声明，不自我限只读（本批三件实际只需
只读面）。安装确认页明示所需/已授/未授。

编排三件（2026-12-26）：今日日记/文案草稿/
排版模板，索引共十一件；新钥签名、私钥丢弃。
契约见 docs/AI-ORCHESTRATION.md，社交盘点见
docs/SOCIAL-PLATFORMS.md。

图标（2026-12-26）：十二件按特性声明
manifest icon（SF Symbol + 分类色
ops 靛/诊断 teal/创作 pink/连接器 orange），
商店/已安装/实况三面同源，签名载荷绑定
icon 行；升 1.1.0 新官方密钥重签、私钥
丢弃。呈现无框（2026-12-26 用户裁定）：
字形分类色直显、无圆角框底，38pt 槽位
保列表对齐，商店/已安装/实况三面同源。

## 扩批十三件（2026-12-26 裁定都做）

索引共二十五件。扩批同新官方密钥签名、
私钥不入仓已丢弃，后续改版换钥评审。
特性图标无框分色（运维 indigo/创作 pink/
连接器 orange），五语展示名/说明入索引
nameI18n/descriptionI18n，宿主按当前语言
取文回落 zh-CN；manifest 本体不承载本地化。

| 插件 | id | 声明工具 | 口径 |
|---|---|---|---|
| 重复笔记检测 | `app.moment.official.duplicate-detect` | notes_list | 只读分组建议保留最新 |
| 附件孤儿检查 | `app.moment.official.attachment-orphan-cleanup` | notes_list、notes_get | 只读嫌疑清单，工具面无附件删除不冒充清理 |
| 回收站到期提醒 | `app.moment.official.recycle-expiry-reminder` | notes_list | 30 天阈值，7 天内/逾期只读提醒 |
| 大笔记拆分建议 | `app.moment.official.large-note-split` | notes_list、notes_get | 标题界拆分点只读 |
| 周报汇总 | `app.moment.official.weekly-report` | notes_list、notes_create | 同周幂等建篇 |
| 读书摘录整理 | `app.moment.official.reading-excerpts` | notes_list、notes_get、notes_create | 同日幂等汇引用块 |
| 会议纪要模板 | `app.moment.official.meeting-notes` | notes_create | 骨架建篇 |
| 灵感随机复活 | `app.moment.official.inspiration-revival` | notes_list、editor_insert_block | confirm 预览后追加标记 |
| Telegram 频道连接器 | `app.moment.official.telegram-channel` | notes_list、export_note | confirm 后待发载荷，网络代理未落地不冒充直发 |
| Threads 发布连接器 | `app.moment.official.threads-publish` | notes_list、export_note | 同上，500 字截断 |
| 标签自动归类 | `app.moment.official.tag-auto-classify` | notes_list、editor_insert_block | confirm 预览后逐篇追加，上限 20 |
| 双链补全建议 | `app.moment.official.wikilink-suggest` | notes_list、notes_get | 只读建议配对 |
| 过期待办扫描 | `app.moment.official.overdue-todos` | notes_list、notes_get | 过期/陈旧只读报告 |
公众号草稿（2026-12-26）：扩批后新增，
索引共二十六件；manifest network 声明
api.weixin.qq.com（签名载荷 net 行绑定、
安装确认明示五语），导出截标题/摘要/正文
经确认回 draft/add 待发载荷。新钥签名、
私钥丢弃。诚实边界：宿主 moment.net 代理
与凭据面未实现，不直推、不冒充已进草稿
箱；代理落地后升级直推草稿，发布仍以
公众号后台/freepublish 资质为准。
音乐联动两件（2026-12-26 裁定）：音乐分享
卡（notes_list、export_note）把最近一篇整
理成分享卡载荷供社区动态平台分享拉起；宿
主 moment.share 面已落地默认开（276），本
件现行仍只回待分享载荷、待升级 share 声明
后直拉系统分享面，不冒充已拉起；Spotify 引用（notes_list、
notes_get、editor_insert_block）识别
open.spotify.com 与 spotify: URI 两形链接，
确认后追加 quote 引用卡块、幂等跳过已含
卡篇，曲目元数据与歌单导入待宿主
moment.net 代理与 Spotify 凭据面，不冒充
已同步。网易云/QQ 音乐无开放个人发布
API、社区动态无开放读取 API，只走分享拉
起。新钥签名、私钥丢弃；索引条目带五语
nameI18n/descriptionI18n，双端宿主按当前
语言取文回落 zh-CN。索引合计二十八件
（官方二十七加示例一，2026-12-27 五语
补齐全件、描述范围与连接器用户话改准）。

描述审计落码（2026-12-27 用户放行）：索引
二十八件五语名/说明补齐，描述范围按实现
上限改准，连接器族改用户话；附件孤儿清理
改名附件孤儿检查升 1.1.0、批量打标签补
confirm 预览确认升 1.2.0，两件新钥重签、
私钥丢弃，已装用户经更新提示全量确认后
升级（换钥不沿用旧授权静默更新）。

## 导出核对升级（2026-12-27 用户裁定）

导出探针数据层做成官方插件升级：探针检查
名去重 147 项（含 export_fail_probe 10 项，
旧账「127 项」已过期）分类——数据层 65
（MD/HTML 内容完整性、PDF 制成/页数/文本层/
图片对象）、渲染界面层 41（几何/像素/视觉/
页眉 chrome/背景采样）、测试专用 41（失败
注入、合成大文件/合并夹具、对照控件、图片
优化夹具）。界面层与测试专用仍留模拟器判定
门，不进插件、不开放测试 scope。

宿主面扩面：`export_note`（read 层）四格式
md/html/pdf/card，`metaOnly` 只回字节/缺失
附件/docHash 与 audit 完整性标记（非空/死
引用/BOM/页眉/PDF 页数与标题命中/卡尺寸），
pdf/card 二进制不出桥；失败诚实回码
note_not_found/invalid_params/export_failed/
export_too_large。Web 宿主 md/html 同形态，
pdf/card 无对应生产链回
tool_unavailable_on_web 不冒充。

导出核对升 1.2.0：最近 50 篇 MD、10 篇
HTML、3 篇 PDF、3 篇内容卡抽样核对，另自
检失败路径两码；只读不写，平台不可用记
unavailable、超限记 oversize、异常逐项点
名。新钥签名、私钥丢弃；索引五语描述同步。
真机生产包实跑待下一包终判。

## 续批八件与示例退役（2026-12-27 用户裁定）

示例插件批量打标签退役，index 与 examples
同步删。续批八件新钥签名、私钥丢弃，五语
名/说明入索引，索引合计三十五件全官方：
陈旧笔记批量清理（multiselect_delete 改写，
confirm 预览软删上限 50）、语言分布盘点
（language_roundtrip 改写，只读抽样）、
回收站容量盘点（recycle_bin_roundtrip 改写，
只读）、天气（weather_settings_flow 改写，
config 经纬度/单位 + network
api.open-meteo.com，宿主网络面未就绪诚实
回报不建空篇）、无标题笔记盘点、置顶笔记
复核、月度回顾汇总、外链盘点。

## 候选全加六件（2026-12-27 用户裁定）

候选十三件核账：创作四件（周报汇总/读书
摘录整理/会议纪要模板/灵感随机复活）、
运维重复检测与空笔记清理、连接器 Telegram
均已在册不重复入册。本批新钥签名、私钥
丢弃，五语名/说明入索引，索引合计四十一
件全官方：附件大户盘点（抽样 100 篇按附件
引用数排名，工具面无附件真实字节不冒充体
积）、备份提醒（认配置记录的上次备
份日期算距今，工具面无备份时刻未填如实
回 unknown）、同步状态盘点（链路/配对/计
数对账，工具面无云端同步时刻不冒充已同
步）、搜索索引健康（标题词回搜核命中
率）、RSS 订阅连接器与网页剪藏连接器
（config 地址校验建登记/骨架篇幂等；网络
声明须逐域名精确声明、任意源无法预声明，
先入册准备态不抓取，逐源声明与抓取随网
络面同批升级）。

## 天气 1.1.0（2026-12-28）

天气升 1.1.0：补 net 声明（api.open-meteo
.com GET /v1/forecast，授权默认关、逐次
确认），lat/lon 改 number 型带 min/max 与
placeholder 示例，新增 qweatherKey/
caiyunKey secret 配置（首页天气宿主托管
密钥，脚本面不可读）。新钥签名、私钥丢弃，
已装用户经更新提示全量确认后升级（换钥
不沿用旧授权静默更新）。

## 配置骨架 v1 冻结批（2026-12-28）

四十一件全量新钥重签、私钥丢弃，版本
统一升 minor（天气 1.2.0 含 configLayout
三组：位置 pair+定位 action、显示单位
segmented、密钥折叠组；余件仅版本与签名
变更）。已装用户经更新提示全量确认后
升级（换钥不沿用旧授权静默更新，secret
配置按换钥口径清理须重填）。

## 天气 1.2.2 单签名（2026-12-28）

天气 1.2.0 为四十一件中唯一带
configLayout 者，签名载荷含 cfgL 段；278
包在骨架之前、验签载荷无 cfgL 段，旧 App
更新天气必 plugin_signature_invalid（余件
无 layout 不受影响，非文件损坏）。1.2.1
曾以双签名向后兼容，用户同日裁定退役
双签名、等新包再更新天气，不再维护旧路。

现行单签名（工具/双端宿主通用机制）：
signature 认含 cfgL 全载荷，manifest 不带
第二签名段，残留第二签名段拒包；
sign-plugin 单签、plugin-cli publish 与
conformance 同步单路校验。骨架前旧 App
不能验带 configLayout 的包。

天气升 1.2.2 新钥重签（旧私钥已丢弃，
新公钥指纹 6C3D 86DF 44F3 0A70，索引
version/publicKey/sha256 同步）；已装用户
待新包后经更新提示全量确认升级（换钥不
沿用旧授权静默更新，secret 配置按换钥
口径清理须重填）。

输入态自检（2026-12-28 用户令）：索引四十二
件。`app.moment.official.input-selftest` 把
输入/光标多轮根治机制逐项编成一键自检。
1.1.0 半拟真升级（同日裁定）：宿主新增
`moment.ui.compose` 组字模拟（setMarkedText
逐字增长→折行→候选上屏，每拍断言 sel/lag/
caretRect 与 commit-reassert/drop 决策行，
覆盖短拼音/长串 folds/lag/快速连选/块面/
当前形态格）；半拟真不等价真 IME（无真键盘
候选时序），真机手打格不销仍列手工清单。
独立发布：签名入 index 随 main 推送即发布
不等 app 包，index 标 minHost=1.1/apiVersion
1.1 门（282 宿主）；声明只用旧值域 input，
旧宿主可装可跑、探针降级跳过组字格明示需
升级、其余格照跑。桥新增 plugins_run
（ops 层、宿主专属防套娃）远程运行+结果回
读，被运行插件仍认声明∩勾选。新钥签名、
私钥丢弃，跑完经确认软删测试篇。

输入态自检升 1.1.1 新钥重签（2026-12-29，
回读序列化整替随 287：结果认 JSON 文本，
旧宿主对象回读不可读）：旧私钥已丢弃，
新公钥指纹 237A 6572 A84F C1FD，索引
version/publicKey/sha256 同步、minHost 与
五语 i18n 保留；已装用户更新须全量确认
（换钥不沿用旧授权静默更新）。新私钥签
完即丢弃，不入仓。

输入态自检升 1.2.0 新钥重签（2026-12-29
用户令）：新增四格覆盖 291-293 缺陷面
——超长组字 720 字多折行光标抵文末
（marked-call 写者点行在场）、组字换行
上推 reveal offset 单调不回跳且
offsetjump 零行、定位 reveal below 认
下方 2 行预留、快速短组字六轮连选上屏
光标逐字抵文末；逐格 metrics 回判据值，
决策行认快照差分不串格，键盘未起/reveal
行不足明示跳过不假跑。只用既有宿主 API
（compose/diag 决策行），minHost/apiVersion
仍 1.1、声明不变，index 独立发布不等 app
包；结果 JSON 文本回传保留（宿主回读序列
化整替随 287，旧宿主字符串原文同形）。
旧私钥已丢弃，新公钥入索引，索引
version/sha256/五语描述同步；已装用户
更新须全量确认（换钥不沿用旧授权静默
更新）。新私钥签完即丢弃，不入仓。真机
远程跑逐格结果待装 294 后经桥实测。

输入态自检升 1.2.1 新钥重签（2026-12-29
真机首跑超时根治）：宿主执行 deadline
5s（confirm 等待顺延），1.2.0 首跑前
24 格耗满、新四格未跑到。落焦 18 格
按块型抽样 8 格、长串 240 步分段增长
30 步、超长/换行步长加大、diag 快照
200→80、预算守卫（非优先格软预算
2.6s 跳过保新格、优先格硬预算 4.2s
保清理余量）、逐格 ms 与 elapsedMs
入账。夹具改完整句（窄宽为 app 既定
fit-content 收宽、非渲染 bug，短夹具
放大观感）；清理整替：旧软删缺
guarded 入参且在席必拒致残留，现
confirm 裁删/留后移席他篇，认
expectedDocHash+idempotencyKey 软删，
保留则逐块恢复夹具原文再回席。声明
新增 notes_list/editor_update_block，
minHost/apiVersion 仍 1.1，index 独立
发布；换钥更新须全量确认，新私钥签
完即丢弃。真机复跑待主线经桥实测。

## 卡片样式·方图 1.0.0（2026-12-30）
cardLayout v1 首件官方样式插件：音乐卡方图+角标、链接卡横排，
纯声明。索引随 main 发布、宿主 cardLayout 解释器随汇合包；
新钥签名、私钥丢弃。
卡片样式·经典（2026-12-30 用户定调：配置
页面/卡片预览/卡片样式调整直接动插件，不用
动 app 侧等出包）：索引四十三件。
`app.moment.official.card-style-classic`
声明型样本件——样式变体认 manifest
cardLayout、预览样本认 cardLayout.preview
（标题/副题/来源/封面形态）、配置页结构认
configLayout（note-only 样式说明五语），宿主
详情段只做解释器渲染（预览+设为当前/恢复
默认），选择键宿主存
`moment.cardStyle.selectedPluginId.v1`，
停用/卸载回落默认。改变体/样本/配置结构只
发本插件新版走索引独立发布即生效，宿主零
改动；索引条目镜像 cardLayout/configLayout
（publish 产出、conformance 对账），
minHost=1.1。诚实边界：宿主 manifest 校验
要求 tools 非空，声明只读 notes_list 但脚本
不调用、不读笔记；cardLayout 尚未进签名载荷
段（索引 sha256 绑全文件，签名段待一期
schema 线定版）。新钥签名、私钥丢弃。

2026-12-31 经典 1.0.1 重签：1.0.0 在 cardL
签名段合入前签名、签名工具校验器又不认
cardLayout.preview，汇合后真机安装未通过
验证。工具补 preview 严格校验（界与宿主
同值），经典换新钥重签升 1.0.1、索引
sha/publicKey 同步（从未成功安装、无换钥
确认面），私钥丢弃；锁 [448] 索引全量
验签对账防同类混入。索引更新推送即生效，
不等出包。

2026-12-31 六变体补齐：新增卡片样式·紧凑
（C compact+hidden）、·叠字（D overlay+hidden）、
·宽图（F top16:9+tail）三件 1.0.0，方图升
1.0.1 音乐来源 badge 回 tail 对齐 E 设计稿并补
preview/configLayout；索引四十七件。四件均新钥
签名、私钥丢弃；索引推送即生效不等出包。

2026-12-31 cardLayout v2：五件样式件（经典/
紧凑/叠字/方图/宽图）统一升 1.1.0，cardLayout
version 2 用 v2 七词重声明（声明逐件见
docs/CARD-LAYOUT.md），v1 令牌与 preview/
configLayout 不变；逐件新钥重签、私钥签完即
丢弃不入仓，索引 version/sha256/publicKey/
updatedAt 经 publish 同步（47 件不变）。换钥
更新须全量确认、不沿用旧授权静默更新；宿主
v2 解释器汇合前旧宿主认坏版本降级默认骨架，
真机安装待汇合后验。

2026-12-31 主题令牌包四套（themeLayout v1，
美观扩围 2/6，docs/THEME-LAYOUT.md）：新增
主题·经典蓝（全缺省显式声明）/·暖纸/·墨绿/
·深空四件 1.0.0，manifest.themeLayout 纯数据
四档枚举（accent/rootBackground/glass/
iconPalette，只认宿主预置色板、不带裸色值），
themeL 签名段绑定全量；选择键宿主存
`moment.themeLayout.selectedPluginId.v1`，仅
安装不生效、详情段设为当前主题、停用/卸载
回落默认逐像素不变。索引五十一件，条目镜像
themeLayout/configLayout，逐件新钥签名、私钥
签完即丢弃；索引推送即生效，宿主解释器随
汇合包、真机安装待汇合后验。
2026-12-31 首页样式三件：新增首页样式·
紧凑/·舒展/·方图 1.0.0（noteCardLayout
声明型，规格 docs/NOTE-CARD-LAYOUT.md），
索引五十件。三件只声明 noteCardLayout
（紧凑 m/compact/2.4/meta hidden/标题
1 行/置顶隐藏；舒展 l/roomy/16:9/meta
show/标题 2 行/置顶行尾；方图 s/regular/
1:1/meta show/标题 3 行/置顶右上角）+
configLayout 说明段，详情首页卡片样式段
设为当前才生效、停用回落默认，选择键
宿主存 `moment.noteCardStyle.
selectedPluginId.v1`。逐件新钥签名、
私钥签完即丢弃不入仓，索引条目镜像
noteCardLayout/configLayout（conformance
对账）；noteL 签名段绑定声明全量。宿主
解释器汇合前旧宿主忽略未知声明、卡面
默认不变；真机安装待汇合后验。诚实
边界同卡片样式件：tools 只读声明
notes_list，脚本不调用、不读笔记。
## 导出主题三件 1.0.0（2026-12-31）
exportTheme v1 首批官方主题插件：导出主题·
纸感（sepia/regular/wide）、·墨色
（ink/large/regular）、·林间
（forest/compact/narrow），纯声明
（manifest.exportTheme 色板/字阶/页边距档，
规格 docs/EXPORT-THEME.md），配置页结构认
configLayout（note-only 主题说明五语），宿主
详情段只做解释器渲染（预览+设为当前/恢复
默认），选择键宿主存
`moment.exportTheme.selectedPluginId.v1`，
停用/卸载回落默认。索引条目镜像
exportTheme/configLayout（publish 产出、
conformance 对账），expT 签名段绑定声明
全量，minHost=1.1。诚实边界：宿主 manifest
校验要求 tools 非空，声明只读 notes_list
但脚本不调用、不读笔记。三件均新钥签名、
私钥签完即丢弃不入仓，索引五十件；宿主
解释器汇合前旧宿主不认声明、导出回默认
文档，真机/Web 安装待汇合后验。
## 图标包·实心/描线 1.0.0（2026-12-31）
iconPack v1 首批两件官方图标包（美观扩围
线 5/6，docs/ICON-PACK.md）：30 语义槽位
SF Symbol+tint 档纯声明，宿主渲染不收
SVG；锁定/权限/危险面不设槽位且危险字形
禁冒充。实心件认实心变体+tint 档、描线件
认描线变体+中性档；选择键宿主存
`moment.iconPack.selectedPluginId.v1`，
仅安装不生效、停用/卸载回落默认。索引
四十九件，条目镜像 iconPack/configLayout
（publish 产出、conformance 对账），
minHost=1.1。诚实边界：宿主 manifest 校
验要求 tools 非空，声明只读 notes_list
但脚本不调用、不读笔记。逐件新钥签名、
私钥签完即丢弃不入仓；索引推送即生效不
等出包，宿主 iconPack 解释器随汇合包。
2026-12-31 blockLayout v1（美观扩围 6/6）：
新增块样式·鲜明
（`app.moment.official.block-style-vivid`，
vivid/square/bar/contrast/compact）、
块样式·素净
（`app.moment.official.block-style-calm`，
neutral/diamond/none/tinted/roomy）两件
1.0.0，索引四十九件。声明
manifest.blockLayout、签名 blockL 段绑定
全量，详情段设为当前样式才生效（选择键
`moment.blockStyle.selectedPluginId.v1` 与
卡片样式独立），停用/卸载回落默认；索引
条目镜像 blockLayout/configLayout
（conformance 对账），minHost=1.1。诚实
边界同卡片样式件：tools 只读 notes_list
声明但脚本不调用、不读笔记。逐件新钥
签名、私钥丢弃；宿主解释器汇合前旧宿主
不认 blockL 段将验签失败（不降级放行），
真机安装待汇合后验。
2026-12-31 disc 退役：五件样式件去 disc
声明统一升 1.1.1（封面不叠类型图标，来源
项已体现），逐件新钥重签、私钥丢弃，索引
version/sha256/publicKey/cardLayout 镜像与
updatedAt 同步（47 件不变）；换钥更新须
全量确认。插件预览与正文同去圆徽章。
2027-01-02 文案全族扫：样式族 19 件描述与
详情说明精简去术语（回落/槽位/tint/色板等
清零，用户向一句），20 件插件名去审计/盘点/
连接器等内部词；共 39 件升 patch 版同钥重签、
私钥丢弃，索引与分页再生。卡片预览封面双图
640px 低清换 1600px 高清（CC442 分辨率锁）。
使用指南补小组件条目、Siri 短句、天气保存
即更新，删术语段。
2027-01-02 主题·黑白 1.0.0
（`app.moment.official.theme-mono`）：
主题令牌认缺省档（classicBlue/mistBlue/
standard/classic，app 内外观不变），
themeLayout.live 声明 tint=mono、
background=plain，其余 live 字段认缺省；
设为当前主题后小组件四型与锁屏实况/
灵动岛运行态黑白，终态绿/红语义色不变，
停用/卸载回落默认。索引六十二件，条目
镜像 themeLayout/configLayout 与五语展示
（publish 产出、conformance 对账），
minHost=1.1。新钥签名、私钥签完即丢弃
不入仓；索引推送即生效不等出包。诚实
边界同主题件：tools 只读声明 notes_list
但脚本不调用、不读笔记。
