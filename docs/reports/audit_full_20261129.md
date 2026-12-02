# 全面排查总报告 — audit_full_20261129

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


- 任务来源：用户 2026-11-29 22:04 明令全代码全面排查（UIUX 交互/渲染/页面/功能/模块异常与逻辑不顺），按开发红线收敛根治、排查完直接落地。
- 基线：main `96e1b47`（0.9.76）。本线 worktree `~/workspace/Moment-audit-fixes`，分支 `fix/audit-full-20261129`。
- 范围：原生 iOS app 全量（rust/apps/ios/app）为主战场，Rust core/storage/FFI 契约面与 Web（Dioxus）交叉面一并查。七域并行排查（A 编辑器 / B 首页导航 / C 设置功能页 / D 媒体卡 / E 数据契约 / F Web / G 横切），每项给证据分级 proven / inferred / unknown 与代码坐标。
- 在飞领地（只登记交叉、不落码）：拆分合流线（0.9.77）、搜索胶囊线、图片面重构线、撤销线、设置桥线、权限页专线（22:09 追加）。
- 落码纪律：每批行为等价底线、机制断言 + 负对照、verify 双跑零新红、棘轮不抬帽（CNT≤406 / FLOOR=34 / PRES≤1408 未动）、swiftc -parse 全过、批与批独立成笔。
- verify 基线（本 worktree 本机实跑）：853 ✓ / 6 红，6 红全为产物/环境红（ipa 不存在、Assets.car 缺、开屏 light/dark JSON 缺、语言包产物缺、SG49-4 无样本）。每批过关判据 = 红集与基线逐字相同 + ✓ 数递增。终局 859 ✓ / 同 6 红。
- verify_rustweb 静态节基线 183 ✓（dist 依赖节因本 worktree 无 dist 判红属环境，非缺陷）；终局 184 ✓（+§39）。

## 已落批次账（8 笔，分支 fix/audit-full-20261129）

| 批 | 提交 | 内容 | 断言 |
|---|---|---|---|
| α | `99c5f11` | E-1/E-2 删除链落盘口径、E-6/E-7 种子自愈、B-9/B-10 列表序/身份单点 | [127] AU127-1..6、SD97-4 改指 |
| β | `6296640` | A-2 斜杠会话陈旧/软件回车分叉、A-3 列表项粘图穿透 | [128] AU128-1..3 |
| γ | `23feb38` | A-1 光标单位换算、A-4 跨块落点旗、A-5 起始号单点、A-6 物化打点、G-7 行内代码字重 | [129] AU129-1..5 |
| δ | `52956c2` | D-1 卡面字重收口、D-2 视频无源面、D-3 失败重试、D-6 图文空态图标、D-9 附件图命中形；四锁沿革改判（DT46-7/SK89-4/HB91/SF116） | [130] AU130-1..5 |
| ε | `b245408` | C-1 选包失败收口、C-2 暂存全出口清理、C-3+E-14 导出时刻命名+保留 3 份、C-5 诊断导出动作时刻取数、E-12 ops 已知键判据、B-2 状态栏收敛续期、G-13 Diag 后台串行写+救援页快照读、G-9 无障碍标签+五语 `common.back_aria`；SB-20/7c 沿革改判 | [131] AU131-1..9 |
| η | `a27b41f` | E-8 put_attachment 保 mime+两写同事务、E-9 swap_library 同事务清 quarantine、C-7 撤销（见「定性非缺陷」）、E-3 storage-worker load_all 容错+隔离计数回传 | storage 新测试 2 件、全套 cargo test 绿 |
| θ | `ccbd9cc` | F-1 图片页标题 12 字截断、F-3 导出兜底 CSS 对齐、F-4 死令牌 11 枚清零、F-2 内联样式 9 处迁全局表 | verify_rustweb §39 |
| ε2 | `fa79bac` | C-4 天气自填 key 状态诚实（拒绝记账+文案降级+五语新键 `settings.weather_custom_rejected`） | [132] AU132-1..4 |

负对照账：AU127 基线恰红 16 条、AU128 恰红 7 条、AU129 恰红 10 条、AU130 恰红 9 条、AU131 恰红 18 条、AU132 恰红 8 条；§39 对基线 Web 树四项全红；η 两新测试先行验证机制（C-7 测试构造过程中反证其前提，见下）。

## 一、已落修复逐项（现象—证据—根因—修法—断言）

### A 域 · 编辑器交互与块体系

**A-1 光标落点单位错位（proven，用户可感知：高）**
- 现象：含 emoji / ZWJ 序列 / 组合字符的文本中，聚焦落点、持焦恢复、初始认领的光标位置错位（落在字符中间或偏移）。
- 证据：MomentEditorModel 的 charOffset 产出的是字素簇计数，三消费面（聚焦消费 2 调用、持焦落点 2、初始认领 1，共 5 处）把该值直作 NSRange 的 UTF-16 偏移使用。
- 根因：字符计数与 UTF-16 偏移两种单位在同一变量里混行，无换算单点。
- 修法：新增 `EditorModel.utf16Offset`（charOffset 之逆，prefix 的 utf16.count），五消费面全改经换算单点收口。
- 断言：AU129-1（换算单点在位 + 五消费面经它）。

**A-2 斜杠菜单会话陈旧 + 软件回车分叉（proven）**
- 现象：斜杠菜单唤起后移动选区，量测仍按旧选区；软件键盘回车（shouldChangeTextIn 的 `\n` 支）不走斜杠选中项应用、直落 splitBlock，与硬件回车行为分叉。
- 证据：量测逻辑只在 didChange 复算，didChangeSelection 无复算；`\n` 支无 slashBlockId 守卫。
- 根因：同一会话状态两个入口各行其是，无单点。
- 修法：量测抽 `refreshSlash` 单点，didChange 与 didChangeSelection 双路调用（选区段带 slashBlockId 在位守卫）；`\n` 支首加守卫：`slashBlockId == parent.block.id` 时先 slashApplySelected，置于 splitBlock 之前。
- 断言：AU128-1/AU128-2。

**A-3 列表项粘贴图片穿透（proven）**
- 现象：在列表项文本视图粘贴图片，图片穿透到 super.paste，U+FFFC 占位字符落入文本并落盘。
- 证据：handlePasteImage 以正文块为锚、列表项场景锚错位后未消费粘贴事件。
- 根因：锚点取 parent.block 而非列表父级。
- 修法：改父列表锚（`parent.listParent ?? parent.block`）并恒消费。
- 断言：AU128-3。

**A-4 跨块方向键兜底落点旗缺失（inferred）**
- 现象：跨块方向键移动在兜底分支落点旗未复位/未按 offset 口径置位，偶发落点跑到文末或文首不如预期。
- 证据：crossBlockArrow 兜底支缺 `focusCaretEnd = false`；navFocus 兜底支无条件置位、与其 offset nil = 文末的口径冲突。
- 修法：crossBlockArrow 兜底支补 false；navFocus 兜底支改 `focusCaretEnd = offset == nil`（按其既有口径，勿改回无条件 false）。
- 断言：AU129-2。

**A-5 有序列表起始号三读分叉（proven）**
- 现象：列表标记渲染与 promoteListItem 尾表各读一份起始号逻辑，改一处漏一处。
- 根因：listStart 为私有重复实现，无单点。
- 修法：listStart 去 private 成单点，marker（MomentBlockViews）与 promoteListItem 尾表改走之（尾表读源为原 list、结果恒 ≥2，直写等价已核）。
- 断言：AU129-3。

**A-6 MD 尾随空格物化无打点（proven，诊断覆盖）**
- 现象：materializeMdTrails 实际插入物化内容时 Diag 无行，事后无从稽考物化发生与数量。
- 修法：插入数 > 0 时补 Diag 行 `EDIT md trails materialized +N`。
- 断言：AU129-4。

### B 域 · 首页与导航渲染

**B-2 状态栏落定收敛被高频触发饿死（proven，用户可感知：中）**
- 现象：滚动期间状态栏明暗判定迟迟不收敛，恒靠 0.8s 预算耗尽停链；采样器约 25 次/秒全层离屏渲染。
- 证据：MomentStatusBarEngine.armSettle（MomentStatusBarEngine.swift）每次外部 evaluate / 布局回调都无条件清 settleStable 计数；触发间隔 <48ms（settleCadence）时「连 2 同判」永不达成（MomentStatusBarRoot.swift 的布局失效接线高频送达）。
- 根因：武装与续期不分，重置逻辑放错了层——判定变化的清零本应由 settleTick 在 raw 变化时完成（其实现已有该支）。
- 修法：armSettle 区分续期/新武装：已武装只续 deadline、不清计数；收敛语义不变（tick 侧 raw 变化仍清零）。
- 断言：AU131-6（续期支在位 + 段内清零恰 1 处）；SB-20 计数沿革改判（settleBudget 引用 2→3，收敛二常数与连 2 同判口径不变）。

**B-9 列表序三处各算一份（proven）**
- 现象：备忘列表排序在 parse、撤销回列表、保存回排三处各有一份解析/排序实现，口径漂移风险（如解析失败回退不一致）。
- 根因：无排序单点。
- 修法：新增 memoOrder 单点（解析时刻降序、失败回退字符串键），三处收编。
- 断言：AU127-5。

**B-10 无 id 备忘身份不稳定（proven）**
- 现象：缺 id 的备忘在列表中的身份/排序键每次重算可能漂移，引发差分错位。
- 修法：derivedId（内容 FNV-1a 哈希）作稳定派生身份，排序键序列化同源。
- 断言：AU127-6。

### C 域 · 设置与功能页

**C-1 备份导入选包失败完全静默（proven，用户可感知：高）**
- 现象：fileImporter 返回 .failure（系统层选包失败、文件提供方错误）时用户点完毫无反应，无 toast、无 Diag、无从排障。
- 证据：MomentSettings.swift 的 fileImporter 闭包只处理 .success 支（原 :885-902）。
- 根因：失败支缺失。
- 修法：补 .failure 支：CancellationError 静默（记 info 行），其余与校验失败同形收口（recordOp + status.import_invalid toast + Diag error 行 `IMPORT pick failed`）。
- 断言：AU131-1。注：平台取消的确切错误类型以真机 Diag 行为准——若取消被报为非 CancellationError，用户会看到一次错误 toast（假警报而非静默丢数），Diag 行留有原始错误可据以再收窄分流。

**C-2 导入暂存包永不清理（proven，隐私/空间）**
- 现象：import-pending.zip 是用户整库数据的完整副本，只在下一次 stage 开头顺手删；导入完成/失败/确认取消后恒滞留盘上。
- 证据：MomentLibrary.swift pendingImportPath 的唯一 removeItem 在 stageImport 开头；commitStagedImport 全出口与确认表取消点均无清理。
- 根因：清理责任挂在「下一次开始」而非「本次结束」。
- 修法：新增 discardStagedImport 单点；commitStagedImport 首行 defer 收口全出口（只读拦截/库未开/提交失败/成功）；设置页确认表两个取消点（scrim 点按、取消钮）在 confirmImport 在位时调用。
- 断言：AU131-2（单点在位 + commit defer + 设置页调用恰 2 处）。

**C-3 + E-14 导出包同日覆写 + 只增不减（proven）**
- 现象：导出文件名日粒度（`此刻备份_yyyy-MM-dd.zip`），同日两次导出同名覆写——先导出已分享/存档的那份被悄悄换内容；exports 目录按日累积永不回收。
- 证据：MomentLibrary.swift exportZip（原 :2039-2049）。
- 修法：文件名加时分秒（`此刻备份_yyyy-MM-dd-HHmmss.zip`，GMT 与既有口径同）；导出成功出口按名序（= 时序）只保留最近 3 份、余者删除并记 `EXPORT prune` 行；回收失败不扰成败。
- 断言：AU131-3。

**C-4 天气自填 key 被拒仍宣称「已生效」（proven，用户可感知：中）**
- 现象：自填和风/彩云 key 被服务端拒绝时，设置页生效文案纯按 keySource 派生、仍宣称已生效；实际抓取走内置回退或无数据，失败仅 Diag 一行。
- 证据：MomentSettings.swift effectiveText（原 :1531-1545）纯 keySource 派生；MomentWeather.swift 抓取链的拒绝（和风 code、彩云 status）无状态回传。
- 根因：抓取结局与设置页文案之间无状态通道。
- 修法：WeatherService 新增 `customKeyRejected` 账本（@Published）：和风响应 code 401/403、彩云响应 status 非 ok 记名（仅当所用 key 与当前自填值逐值相等；网络无响应不记、与拒绝分账），成功清名，invalidateAfterKeyChange 整集清；WeatherView 观察服务，effectiveText 在 custom 且在账时降级为新键 `settings.weather_custom_rejected`（五语新增，478 键 parity 保持）。
- 断言：AU132-1..4。

**C-5 诊断单日导出吃导航时刻快照（proven，用户可感知：中）**
- 现象：DiagLogPage 导出的是开页时刻的 entries 快照——开页后新记的行（含本页打开行与期间活动）不进导出文件，排障回传恰丢最新段。
- 证据：MomentDiagView.swift exportAll 吃页面 entries 属性；refreshSnap 调用点仅在列表页（:118/:436/:491），日志页内无刷新。
- 根因：呈现快照（fix_diag_page_perf 的有意设计）被导出路径复用。
- 修法：呈现仍吃快照（设计不变）；导出改动作时刻直读——DiagLogPage 新增 isTodayPage 标记（两调用点分别置位），exportAll 经 liveEntries 取数：当天页读 DiagLog.shared.today、归档页按 stamp 回查 archives（查无回退快照）。与 DiagView.buildExportFile 的直读口径一致。
- 断言：AU131-4。

### D 域 · 媒体与卡片

**D-1 卡面三处字重绕工厂（proven）**
- 现象：链接卡 readyCard 标题、errCard 标题、errorCard 重试钮三处 `.font(.system(size:, weight:.bold))` 直填，不随系统 legibility 派生粗体档，与全 App 字重面脱钩（用户 2026-11-29 字重两档裁定的漏网）。
- 证据：MomentBlockViews.swift 三处（原 :583/:667/:783），同文件 AttachmentRow 已有 FontFactory 收口先例（FW94-3 锁）。
- 修法：三处改 `FontFactory.font(size:weight:.bold)`。
- 断言：AU130-1（BlockViews 内 `.system(size:` 零残留）；HB91 粗体出口普查沿革改判（总计 7→10、f14 锚 1→3、f13 锚 1→2）；SF116 残留普查 106→103；DT46-7 计数随新喂点改判。

**D-2 视频无源块呈可播假象（proven，用户可感知：中）**
- 现象：视频块无 url/fileId 时落入与加载中同形的待播占位（播放圆钮面），点了没反应、无任何文案。
- 证据：MomentVideoViews.swift prepare() 的 key == nil 支仅 logOnce 后 return，body 无对应状态支；五语键 `media.video_no_src` 齐备且 Web 已同形使用（blocks.rs），原生零消费。
- 根因：无源不是一个状态，只是「还没准备好」。
- 修法：VideoHolder 新增 @Published noSource；prepare 无源支置真、键变复位段清零；body 在 failed/player 两支间加 noSource 支（contentBg 面 + media.video_no_src 文案）。
- 断言：AU130-2；SK89-4 面计数沿革改判（VideoBlockView contentBg 面 2→3）。

**D-3 视频失败面是死角（proven，用户可感知：中）**
- 现象：视频加载/播放失败后只有图标、无文案无重试；且 URL 源失败后 prepare 守卫（preparedKey == key && player != nil）恒挡，重进页面不自愈。
- 证据：MomentVideoViews.swift body 首支 holder.failed 仅图标 overlay，无手势；prepare 守卫形态如上。
- 修法：失败面加文案（media.retry）+ 点按重试：清 preparedKey 后重走 prepare()（与附件源 player 为 nil 时可重备同口径）。
- 取舍：已裁定不取「守卫加 && !holder.failed」的备选方案——那会让滚动重入反复自动重试、放大日志与请求；手动点按是用户意图明确的重试面。
- 断言：AU130-3（retry 文案在位 + preparedKey 清键恰 1 处）。

**D-6 图文卡/行空态图标与 Web 分叉（proven）**
- 现象：imgTextCard 空态图区只有底色无图标（Web 有 camera 15）；imageTextRow 空态图标为 photo 24（Web 为 camera 30）——种类与尺寸双分叉。
- 证据：MomentBlockViews.swift ImgTextBlockView 的 imageArea else 支无图标 overlay；rowImageFace else 支用 Icons.photo f24。Web 口径在 blocks.rs。
- 修法：卡空态加居中 Icons.camera 15（仅真空态：fileId 与 imageURL 皆 nil，与下方文案同条件）；行空态改 Icons.camera 30。宿主补 f30/f15 两 @ScaledMetric 喂点。
- 断言：AU130-4（段内 Icons.camera 恰 2）；DT46-7 want_sm/want_tot 沿革改判（ImgTextBlockView 3→5、VideoBlockView 1→2、两文件总量随之）。

**D-9 单图附件命中形与裁形不一致（inferred）**
- 现象：单图附件面已 clipShape 圆角（Radius.cardL），命中形却是 Rectangle——圆角外不可见的四角区域仍可点。
- 证据：MomentBlockViews.swift 单图附件面 `.imageFaceHit(Rectangle())`（原 :1078）。
- 修法：命中形改 RoundedRectangle(cornerRadius: Radius.cardL)，与裁形同值。注：图文面 :1335/:1445 的 Rectangle 是既定口径（面本身直角接缝），未动。
- 断言：AU130-5（空白归一后命中形为 RoundedRectangle）。

### E 域 · 数据与契约层

**E-1 撤销删除摘标在落盘前（proven，用户可感知：高，数据面）**
- 现象：撤销删除流程先摘内存登记再落盘，落盘失败时撤销记录静默丢失、删除不可逆（误删无救）。
- 证据：MomentLibrary.swift 撤销删除路径旧形态吞落盘返回值、顺序为摘标 → 落盘。
- 根因：成败未定的操作先动了唯一登记。
- 修法：落盘 guard 前置——落盘成功才摘登记。
- 断言：AU127-1。

**E-2 到期真删失败仍摘登记（proven，数据面）**
- 现象：延迟删除到期执行真删时，失败/库未开也摘除登记，待删备忘脱离调度、永不重试。
- 修法：改成功才摘登记；失败/库未开保留登记并重 arm 整窗（与只读拦截支同形）。
- 断言：AU127-2。

**E-6 种子首灌失败无自愈（proven）**
- 现象：首灌逐篇写库中途失败后无旗标记录，backfill 不再补，demo 篇永久残缺。
- 修法：首灌逐篇容错 + `seedIncompleteKey = "moment_seed_incomplete_v1"` 旗；backfillAllSeeds 全量修复支（guide/welcome 按 id 补齐、补齐清旗）；用户已删篇不复活口径不变。
- 断言：AU127-3。

**E-7 backfill 解析失败静默覆盖（proven，数据面）**
- 现象：backfill 解析种子时失败即回空集，随后 upsert 以空集/残集覆盖——用户已改过的 demo 篇可被种子原文覆盖。
- 根因：解析失败与「无数据」同形。
- 修法：新增 parseStrict，backfill 解析失败整支抛错中止；baseSeedIds 改自种子 JSON 派生（不再手抄清单）。
- 断言：AU127-4；SD97-4 随机制改指（调用计数与标记计数正则容多行形，沿革注已加）。

**E-3 Web 加载链单篇坏即整批失败（proven，用户可感知：高）**
- 现象：storage-worker cmd_load_all 用严格 list_memos，SQLite 库中单篇 memo_json 损坏即 Web 首启整批失败——与原生加载链的逐篇容错 + 隔离口径分叉。
- 证据：rust/apps/storage-worker/src/lib.rs cmd_load_all（原 :648）；storage 已有 list_memos_tolerant + quarantine_json 口径，原生在用。
- 修法：worker 改 list_memos_tolerant，坏行数以 `quarantined` 字段随结果带回；Web 消费面（persist.rs）在 quarantined > 0 时记 Diag warn 行 `load_all quarantined=N`。隔离原文由 storage 侧落 quarantine_json（既有机制）。
- 验证：moment-web wasm check 通过；worker 本体经生产同路（cargo check --release --target wasm32-unknown-unknown）编译通过（本机补装 clang 后取得，见「环境与验证账」）。

**E-8 put_attachment 覆写清 mime + 两写非同事务（proven，数据面）**
- 现象：原生端重存/改名一个经导入带 mime 的附件时，manifest 条目被以空 mime 覆写，mime 静默丢失（导出与按类型呈现降级）；且附件行与 manifest 登记两次独立写，中途失败成半态（有字节查无名或反之）。
- 证据：crates/storage/src/lib.rs put_attachment（原 :584-613）：insert 时 mime 恒 String::new()；两 execute 无事务。
- 修法：先读既有条目合并 mime 再登记；两写合一 unchecked_transaction（与本库 &self 单写者口径相容、无嵌套）。
- 断言：新测试 `put_attachment_preserves_existing_mime`（含无名写入不扰名册的负面对照）。

**E-9 换库不清隔离键、旧隔离原文随新库外流（proven，隐私/数据面）**
- 现象：swap_library 全量替换时不清 meta 的 quarantine_json——旧库的坏行原文（用户旧数据）在新库中继续存在，且新库导出时随包附出。
- 证据：crates/storage/src/lib.rs swap_library（原 :371 起）事务内只删 memos/attachments/fts；导出路径（:820）直读 quarantine_json 附包。
- 修法：同事务 DELETE 该键（manifest/avatars/normalize 戳在同事务下方重写，不受影响）。
- 断言：新测试 `swap_library_clears_quarantine`。

**E-12 ops 指令空包判成功停链（proven，救援面）**
- 现象：ops 双源拉取中，主源返回任意合法 JSON 对象（含 `{}` 空对象、边缘层占位响应）即被 sanitize 判为有效指令集、停链——备源永不被试，救援指令可被一份空包静默吞掉。
- 证据：MomentOps.swift sanitize 对任意字典对象都返回非 nil 集；fetchFrom 以 sanitize 非 nil 为成功判据。
- 根因：有效包判据只有「是 JSON 对象」，没有「是指令」。
- 修法：sanitize 增已知键判据——version / disableSteps / forceSafeMode 至少含其一才算有效包，否则返回 nil 落备源。loadCache 同经 sanitize：空缓存包按无指令处理，与旧行为等价（空集）。
- 断言：AU131-5。

### F 域 · Web 端

**F-1 图片页标题未执行 12 字截断定规（proven，用户可感知：中）**
- 现象：Web 图片页标题用真实文件名全长呈现，长名把标题胶囊顶溢出（.page-title.compact 无 max-width/省略机制）；原生已按 2026-11-26 定规截断，双端分叉。
- 证据：rust/apps/web/src/main.rs ImagePage（原 :2965-2985）title 直传 PageHead。
- 修法：呈现截断收在 ImagePage 单点：全名存 title_full（IMGPAGE open 行仍记全名、与定规「Diag 记全名」一致），呈现 title 超 12 字取前 12 字 + 「…」，与原生逐值对齐。
- 断言：verify_rustweb §39 F-1 三项。

**F-3 导出兜底 CSS 残留已退役 36px 缩进（proven）**
- 现象：EXPORT_FALLBACK_CSS 中 .atomic gallery/image 仍 `margin:8px 36px`；应用内已于 2026-11-28 改判 `margin:8px 0`（styles/editor.css）——导出 HTML 与应用内呈现分叉。
- 修法：兜底串两处改 `8px 0`；常量 doc 注明此一处改判偏离「原版逐字」及其依据。
- 断言：§39 F-3（36px 零残留 + margin:8px 0 ≥ 2）。

**F-4 tokens.css 死令牌批（proven）**
- 现象：11 枚令牌定义存在、全仓零消费：--fs-body、--launch-bg、--launch-border、--launch-filter、--diag-bg、--diag-fg、--glass-bg（别名）、--blur-thin、--blur-regular、--light-x、--light-y。
- 证据：逐个 grep `var(--x)` 与裸名于 src/styles/index.html（含 tokens.css 内部互引）全为 0（复核两轮，第二轮修正 grep 选项误读后仍为 0）。
- 修法：整批删除（含暗色段与 --fs-body/--diag-* 的独立 :root 块），遵退役清零规矩。
- 断言：§39 F-4（11 枚定义零残留）。

**F-2 内联样式存量（部分落地，余量棘轮锁定）**
- 现象：src 内 `style: "` 共 78 处（立规在 main.rs:32-36、此前无普查锁），与「不要内联样式、全局统一」立规相悖。
- 已迁（9 处，逐值不变、单消费点核对后落全局表）：settings.rs 四节标题 padding-top:4px → panels.css `.section-head-tight`（与既有 .diag-today-head 同值同口径）；editor/layers.rs 两菜单项 margin-top:4px → editor.css `.menu-item-spaced`；main.rs 搜索输入整串 → base.css `.glass-search-input` 本体规则（单消费点，原仅有 :focus-visible 规则）；list.rs 图文行 .t/.m flex 串 → 并入 base.css `.img-text .t/.m` 本体规则（各单消费点）。
- 余量登记（69 处）：list.rs 列表行 .item-title/.item-meta flex 串与省略 span（多消费面共用类、折入本体规则会改设置行布局，需修饰类设计专项）、blocks.rs 骨架线宽 75/50/35%（逐行实例值）、其余动态插值串（设计上属白名单）。已由 §39 普查棘轮锁定各文件基数（blocks 11 / layers 3 / render 2 / errbadge 2 / icons 1 / list 13 / main 11 / settings 20，未登记文件基数 0）——只许减、减后随笔下调，新增内联即红。
- 断言：§39 F-2（普查 + 三落点类在位）。

### G 域 · 横切

**G-7 行内代码字重绕工厂（proven）**
- 现象：MomentMarks.swift 行内代码（:135）字体直填，不经 FontFactory 的 legibility 派生。
- 修法：改走 FontFactory.derivedMono（与 G 域普查的同族收口一致）。
- 断言：AU129-5。

**G-9 图标钮无障碍标签缺失（proven）**
- 现象：全仓 accessibilityLabel 仅 7 处；设置族通用返回钮（ChromeView）、编辑页返回钮、编辑页 moreCapsule 菜单钮均为纯图标、无 VoiceOver 标签——且包内既有键 editor.back_aria / editor.menu_aria 此前零消费。
- 证据：MomentSettings.swift ChromeView（:64-72）、MomentEditorView.swift 编辑页返回（:2687-2696）与 moreCapsule（:2773-2787）；键在五语包内齐备。
- 修法：三钮补标签——编辑页返回用 editor.back_aria、菜单钮用 editor.menu_aria；通用返回钮新增五语键 `common.back_aria`（返回/返回/Back/戻る/뒤로，477 键 parity 保持；zh-TW 与 zh-CN 同值「返回」为繁简同形，已登记 i18n_7c 豁免）。
- 断言：AU131-9（三键消费在位）。

**G-13 Diag 落盘主线程全量编码 + 救援页直观察（proven，性能）**
- 现象：① DiagLog.persistToday 每节流窗在主线程全量编码 today 环（≤2000 条）+ 原子写，是周期性主线程卡顿源；② RescueView 以 @StateObject 直观察 DiagLog，每条日志入环都重跑救援页 body——救援页恰在日志高频期打开。实际消费仅 today/archives 两计数。
- 证据：MomentDiag.swift persistToday/persist（原 :566-607）；MomentRescue.swift（原 :28）观察声明与 :124-126 消费点。
- 修法：① 记行出口改快照值传递 + 专用串行后台队列（moment.diag.persist, utility）异步写；结构出口 persist() 与 flushNow 在写/返回前 drain 该队列——写序（先记行后结构）与 flushNow 的同步耐久口径（删除链等破坏性变更前落盘、事故稽考依赖）不变。② RescueView 去 DiagLog 观察，计数改 body 时刻直读 DiagLog.shared（与 DiagView 快照读同口径），随本页自身状态变更刷新。
- 断言：AU131-7/AU131-8。

## 二、在飞领地交叉发现（只登记，不落码；坐标以 main 96e1b47 为准）

### 拆分合流线（0.9.77，MomentHome.swift / MomentImageViews.swift 落位后坐标待对）
- B-1 首页行级派生每趟 body 全量重跑：coverPair / tags / summary 无缓存，scrollOffset 高频发布下反复求值（MomentApp.swift:2383 / 2960-2963 / 4218-4222 / 4330 / 1013 / 1058）。性能热点，合流后由拆分线在新文件布局内评估缓存点。
- B-3 注释宣称的顶部渐变罩无实现：MomentApp.swift:3145-3149 注释与代码不符（全仓 LinearGradient 仅 EditorView:394 / MdViews:405）。属注释-实现一致性 + 呈现 taste，须用户裁是否补罩或删注释。
- B-6 ItemImageView register/unregister 逐次写 Diag 行，高频滚动下灌满 2000 条环、挤掉有效日志。
- B-8 visibleMemos 线性 contains + 多点重求值（MomentApp.swift:2397-2402）。
- B-11 标题字重注释残留「650」三处（字重两档裁定后的注释尾巴，合流时顺手清）。

### 搜索胶囊线（fix/search-capsule-align）
- G-10 搜索清除钮命中域 < 44pt 且无无障碍标签（MomentApp.swift:3278-3289）。
- G-12 搜索逐键主线程全量重扫、无防抖，haystack 无缓存（MomentApp.swift:3259、MomentLibrary.swift:2728-2745 / 2818-2865）。

### 图片面重构线（fix/editor-image-face-refactor）
- D-4 SVG 光栅队列无超时：单 job 挂死全队列阻塞（MomentSvgRaster.swift:275-347）。
- D-8 图片页失败无重试 + 子发现（关键）：ImageLoadGate 同键恒 .skip、无失败复位——朴素重调 load 无效，重试须做闸门级 reset affordance（MomentImageLoad.swift；ImageLoader 在 MomentMediaDecode.swift:403）。本线原拟的 D-8 已据此降级并入此项登记。

### 撤销线（fix/undo-view-sync-step7）
- A 交叉：applySnapshot 整表换块后不清理 slashBlockId / linkFormBlockId 会话状态（MomentEditorModel.swift:1308-1320），换篇后旧会话锚可能被后续输入误用——与本线 A-2 的斜杠单点相邻，归撤销线一并核。

### 设置桥线（fix/settings-bridge-return-step4）
- G-1 桥传输层零 Diag：MomentBridgeTransport.swift 全文件 0 处 Diag 调用、七处 `_ = transport.send(...)` 吞结果——桥断连/发送失败在日志面不可见，排障只能靠上层超时推断。

### 权限页专线（fix/permissions-page-two-fixes，22:09 划入）
- C-8 通知请求后状态不重读、Diag 记旧值（MomentPermissions.swift:196-199 / 344-350 / 431-440）。
- C-9 本地网络「已允许后重进显示未检测」（:178-193）——与专线在办项重合。
- C-10 Face ID 能力检测冒充授权状态呈现（:253-260）：能力可用 ≠ 用户已授权，文案面混同。

### 编辑器线相邻（归口各自主线）
- G-2 MomentEditorText 近零 Diag：xsel 剪贴板与落焦链无打点，落焦类问题复现时无链可查。
- G-14 头像换图在主线程同步解码 + 重编码（MomentEditorView.swift:1611-1622），大图时点按后明显卡顿。

## 三、须用户裁 / 待真机证（只登记）

- B-4 开屏降级件底色停旧值 #F2F2F7、与 T.bg #DAE3F0 漂移（MomentApp.swift:4845-4854）；B-5 开屏画布 RGB 字面第二份（:4716-4718 vs MomentSplashHost.swift:155-172 的单源宣称）。**均受既定裁定「原生开屏暂时不动（停点表/底色/降级件不碰）」约束，本线未动**，仅登记漂移事实待开屏解冻时一并收口。
- B-7 状态栏带区采样含页眉铬面、可能污染亮度判定（unknown，须装机探针仲裁；与 B-2 已落的收敛修复独立）。
- D-7 标题坞头像点按直达选图器是否纳入加图门禁（MomentEditorView.swift:3013-3026）：现行为与 Web 等价（点按换图），但与 2026-11-29 图片门禁定规（先经长按菜单进卡编辑态）的适用边界未明示，待用户一词裁。
- E-5 种子 guide 双端不同源：Web demo_guide 为 dg1–dg12 置顶，原生 guide 为 g1–g5 + welcome；demo 5 篇块 id 双端已逐一对齐，内容阵容差异属内容裁定，归用户。
- F-6 Web 图片页缩放查看缺失：2026-11-26 裁定（双击/捏合缩放 + GIF 播放）当时语境为原生图片页，是否含 Web 未明示，待核裁定范围。
- G-5 天气状况/城市名硬编码中文绕语言包（MomentWeather.swift:366-427 / 432-455，源自 Web weather.rs:315 的对齐口径；语言包内无天气状况键）——跨端 i18n 裁定项。
- G-6 图文卡占位文案「点击输入文字」以中文常量写进备忘数据落盘（MomentEditorModel.swift:3647）：数据语义裁定项（改动涉及存量数据解读）。
- G-11 无障碍阅读顺序 / rotor 静态普查无异常（unknown，须真机 VoiceOver 走查终判）。
- C-1 余项：fileImporter 取消在真机上的确切错误类型（见 C-1 断言注），待装机后以 Diag 行核对一次分流是否命中。

## 四、定性非缺陷（防误立案，含本线自纠）

- **D-5（本线自纠撤销）**：D 域初判「MdImageView 占位面 fillSubtle 为漏收、应改 contentBg」——落码后 SK89 锁证伪：SK89 普查口径明文将 MdImageView（MD 行内嵌图、非卡类块）的 fillSubtle 登记为「判外面不入锁的全文件唯一保留点」，fix_card_skeleton_face_color 报告的收口面只含卡类块。已回退该改动、AU130 相应项撤销；D-5 定性为登记保留点，非缺陷。
- **C-7（实证撤销）**：E 域初判「backup_zip 同 id 重复附件 stats 逐条 +1 虚高」——为写测试构造重名 zip 时实证：zip crate 的 ZipArchive 在归档层先行按名去重（len 由 4 变 3、只余后入条目），计数循环根本见不到重复 id，stats 与在册数恒一致。已回退代码改动与测试，定性非缺陷（实验：本地头 + 中央目录等长改名构造重名包，by_index 逐条 dump 为据）。
- C-6 备份 hero 附件数：主线已自查 Web hero 同为 referenced 口径（settings.rs:482-500 注释对齐原版审计 S9），双端一致；仅与诊断页 DB 总量口径语义不同，不改。
- F-5 设置结构两端分叉（桥/权限/天气自填为原生独有）：属平台妥协面，按行为等价口径不抄不齐，非缺陷。
- G-3 零 Diag 文件多数合理（纯核心/纯视图，后果在调用点有行）；真缺口已单列 G-1/G-2 登记。
- G-4 i18n 五语键完整性：审计时点五语各 476 键，缺/余/空/占位符全对齐，无发现（本线新增 2 键后为 478、parity 保持）。
- G-8 字重/裸字体普查无新漏网（残留与 SF116 锁的 106 式分类一致；D-1 三处即该普查内的收编项）。附潜在点：MomentEditorView.swift:2269-2282 slashHlText 权重映射保留中间档透传分支，现调用点只传 bold/regular、未激活（inferred 低），可在后续顺手收窄。
- B-12 原生无 611ms 转场常量、走系统 push（MomentEditorTransition.swift:240/320/404）——611ms 疑为 Web 口径，原生侧非缺陷，交叉 F 域登记备查。
- E-4 备忘导出/导入的整包驻留（storage/src/lib.rs:807 原生导出整包驻留；Web 导入三重驻留）：内存有界但大库时峰值可观，流式化属专项工程，非本批缺陷修法范围，登记为优化建议。
- E-10 verify checksum 多重集比对弱腿（verify_ios.sh [6]:351-358、[3] 清单缺项）：归组版/冒烟域登记。
- E-13 看门狗前台计时按每次回前台重 arm 满窗而非累计（MomentLibrary.swift:966-982）：与救援定案面交叉，归救援线口径。
- E-15 persist.rs 降级恢复的墙钟时间戳比较（unknown 待证）：无实证不立案。
- F-7 verify_rustweb 的 dist 依赖节在本 worktree（无 dist 产物）判红属环境，非缺陷；静态节 183→184 ✓ 为本线口径。

## 五、装机复验法（随下版组版后执行）

本线不组版/不推送/不出包（任务单停点）。以下随主线统一组版后在真机/桥面复验：

1. 编辑器：含 emoji/ZWJ 文本中点按定位与重进篇持焦恢复（A-1）；斜杠菜单移动选区后回车应用（A-2）；列表项内粘贴图片（A-3）。
2. 删除链：撤销一次删除后断网/杀进程再进，删除不复活、撤销记录在（E-1/E-2）；到期删除失败场景登记保留（E-2）。
3. 备份：同日连导两次，文件名 distinct 且 exports 目录恒 ≤3 份（C-3）；导入后盘上无 import-pending.zip 残留（C-2，含取消确认路径）；选包取消一次看 Diag 分流是否命中（C-1 余项）。
4. 天气：填入无效自填 key，设置页生效文案应降级为未通过校验（C-4）；换回有效 key 后文案恢复。
5. 视频：无源视频块呈「视频（无来源）」文案面（D-2）；断网造失败后点按重试可恢复（D-3）。
6. 诊断：打开单日日志页后等待新日志产生再导出，文件应含开页后行（C-5）。
7. 状态栏：长列表快速滚动，状态栏明暗应在停滚后 ~1 拍内收敛（B-2；辅以 Diag/探针看 settle 停链不再恒走预算耗尽）。
8. Web（部署后）：长文件名图片页标题截断为 12 字 + …（F-1）；导出 HTML 中 gallery/image 无 36px 缩进（F-3）；设置页四节标题间距与迁移前一致（F-2 目检回归）。

## 六、环境与验证账

- 本机 verify_ios.sh：基线 853 ✓ / 6 环境红 → 终局 859 ✓ / 同 6 红（逐批 diff 红集全等；C-4 批后 /tmp 基线文件因服务重启丢失，终局红集 6 条与基线登记逐字比对一致）。
- cargo test（RUSTUP_TOOLCHAIN=1.99.0）：moment-core + moment-storage 全套绿，含新测试 put_attachment_preserves_existing_mime、swap_library_clears_quarantine。
- cargo check：moment-web（wasm32）通过；moment-ffi / moment-storage / moment-core（host, --tests）通过。
- storage-worker 本体 check 起初在本机被环境挡：sqlite-wasm-rs 构建脚本 bindgen 步失败 + cc-rs 缺 clang。按「缺什么先自己补齐」红线 apt 装 clang（首试包不可定位、apt update 后成功，/usr/bin/clang），随后以生产同路 `cargo check --release --target wasm32-unknown-unknown` 复跑——moment-storage-worker 本体编译通过，E-3 改动的编译面证据已闭合（debug 路径的 bindgen 步失败属本机工具链环境差，与 release 生产路径无关）。
- swiftc -parse：本线全部改动 Swift 文件逐个通过（parse 不查类型，类型面终验在组版冒烟）。
- 棘轮：CNT/FLOOR/PRES 三帽未动；SF116 残留普查 106→103 为收编后的实算下调（非抬帽）；§39 普查为新增棘轮、基数即迁移后实算。
