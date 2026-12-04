# 首页头像同款编辑与三级来源派生（impl_home_avatar_20261204）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。

> **文档元信息**：状态（已落码·待合流）· 适用端（双端）· 日期 2026-12-04
> 定案出处：用户 2026-12-04 09:57 定案 + 09:59 实时跟随追加 + 10:01 改判（不复用旧账号同步机制、按现行架构落）+ 10:19 描述落点指明（《使用指南》种子条目）。
> 分支：原生 `feat/home-avatar-20261204`（基点 release/0.9.109 @ 87ca0a7a，归 0.9.111 队列）；Web `feat/home-avatar-web-20261204`（基点生产尖 8ac1bc6a，归下一轮 Web 合流批）。全量验证归合流批，本线只做落码 + 定向验证。

## 一、普查结论（先证）

- **原生首页头像旧状**：HomeFloatingHeader 的 AvatarView(size:72)，无 memoId → 恒显默认恐龙；点按进设置；无编辑、无账号级。（proven，源码实读）
- **编辑页头像是另一概念**：标题坞头像为**逐篇笔记头像**（avatars 通道：meta avatars_json 按 memoId、FFI avatarData/setAvatar、长按 0.48s/10pt 经 AvatarPressAnchor+enterAvatarEdit 门禁、PhotoPicker→JPEG 0.85）。个人头像与逐篇头像是两个概念，本线只动个人头像，逐篇面零触碰。
- **Web 首页头像旧状**：AvatarContent = localStorage `google_avatar`（账号级）或恐龙；无编辑级、无编辑入口。
- **个人头像存储定案**：设备级单键——原生 UserDefaults `moment_profile_avatar_v1`；Web localStorage `profile_avatar`。与 Web google_avatar 同型（身份数据、非库内容、不随导出/导入变化），不另起第二套存储与换图链。

## 二、显示优先级（三级、单点派生）

1. **编辑头像**（用户编辑过即用编辑的，登录账号也盖不过，恒最高）
2. **账号头像**（原生 iCloud 级 / Web google_avatar 级）
3. **默认恐龙**

呈现层只读派生结果：原生 `ProfileAvatarStore` 单例派生单点（纯核心 `ProfileAvatarCore.resolve(hasEdited:hasAccount:)`）；Web `list::home_avatar_source(edited, account)` 纯派生，空串视为缺席。

## 三、iCloud 账号级可行性实证（原生）

- 无公开 API 返回 Apple ID 头像图：CloudKit 只提供记录标识；iCloud 容器需 entitlements 容器键 + 正式签名授权。GameKit 照片属游戏中心身份，与 Apple ID 头像不是同一物，不采用。
- 现行 Moment.entitlements 只有 aps-environment、无 iCloud 容器键；TEST SIGNING 授权零 iCloud 容器。
- **结论（分级：机制 proven / 真源 unavailable）**：账号级落**能力位占位**——`AccountAvatarProviding` 协议面 + `ICloudAccountAvatarProvider`（恒 nil、isAvailable=false）。provider 面可替换：个人 Developer 账号与容器到位后换实现即生效，派生与呈现不随实现变。不许假数据充数，本线无任何伪造账号头像。
- **实时跟随（09:59 追加）**：处于账号级时须跟随账号头像更新实时收敛。事件面已真实接线：`NSUbiquityIdentityDidChange` 通知 + 回前台 `didBecomeActive` 两路正规信号触发重读（事件驱动，无轮询、无 TTL）；Diag 四态记行 `HOME avatar account refresh via=… result=unavailable/empty/updated/same`。用户一旦编辑过，派生恒编辑级，账号刷新不再覆盖（纯核心负对照锁定）。

## 四、原生实现账

- `MomentHomeAvatar.swift`（追加整段，文件仍在体量锁内）：
- `ProfileAvatarCore`（PROFILE-CORE 纯核心段：resolve 四态判定，无副作用可夹具直测）；
- `AccountAvatarProviding` + `ICloudAccountAvatarProvider`（能力位占位，见三）；
- `ProfileAvatarStore`（单例：编辑图存取、账号重读、派生发布、Diag 记行：`HOME avatar source A->B` / `HOME avatar account refresh via= result=` / `HOME avatar edited set|reset fallback=` / `HOME avatar edit enter|exit` / `HOME avatar tap enter-tail`）；
- `ProfileAvatarFace`（有图贴图、无图复用 AvatarView 恐龙本体）；
- `HomeAvatarButton`（size 参数化：长按 tag="HOME" 进编辑态、EditStroke 蓝环、confirmationDialog 复用 `editor.avatar_title/change/reset` 五语键、PhotoPicker 经 MediaDecode.avatarImage 限像素解码后转 JPEG；常态点按行为由调用方回调保留；UITest 面 home.avatar 含 source 状态回读；UI 态收编 `HomeAvatarUIState` ObservableObject——全仓零 @State 为工具链纪律）。
- `MomentAvatarPress.swift`：识别器加 `tag` 参数（默认 "EDIT"，编辑页输出逐字不变），首页传 "HOME" 分面记行。
- `MomentHomeHeader.swift`：裸 Button+AvatarView 换 HomeAvatarButton(size:72)，常态点按仍进设置、回调逐字保留。
- `MomentDiagCoverage.swift`：home 模块登记 surfaces +home.avatar、readout +home.avatar#editing/#source、anchors +4、decision +2、mcp +diag:HOME avatar（红线第 9 条桥检测路径）。
- 校验新组 **[226] PA226**（避 0.9.110 已占 [223]–[225]）入 verify_ios.d/11-g200-g217.sh + 静态抽取 TREE 集：PA226-1 单点/接线/事件面/Diag 对账；PA226-2 纯核心夹具（四态 + 负对照：编辑在位账号永不覆盖、清除回落链、字面锁），变异负对照实证咬合（FAIL ft/fallback-account）。
- 校验连带改判（判据不降、皆留沿革注）：R31-8 Circle 锚 8→9；AP157-4 改 tag 插值词干 + 默认 EDIT 锁；F30-2 头像点名窗改前 3 后 6 行 + 字面 HomeAvatarButton；R31-3/MS205/IL197/DC181 经复用与登记零改判达标。

## 五、Web 实现账

- `list.rs`：`HomeAvatarSource` 三级枚举 + `home_avatar_source` 纯派生 + `local_storage_item`/`set_local_storage_item` 读/写单点（None=摘键）；AvatarContent 改派生消费（新增 src_gen 代际 prop 订阅重读）；`home_avatar_tests` 三测（编辑压账号 / 账号→恐龙回落 / 空串缺席）。
- `main.rs`：App 加 profile_avatar_gen / profile_edit / profile_menu / profile_press_gen / profile_edit_at 信号；页眉 h1 头像包 `.home-avatar-wrap`：pointerdown 480ms 计时进/出编辑态、pointerup/leave 取消、编辑态 click 截断冒泡 + 进入后 300ms 收尾点击吞噬（与原生时戳口径同值）；有编辑图弹选择面（更换/恢复默认/取消，复用 editor.avatar_* 文案），无图直触 `#file-profile-avatar` 文件输入（FileReader 读 data URL，与 editor pick_avatar 同形）；写入/清除经写单点 + 代际递增 + Diag 记行 `HOME avatar edited set/reset (web)`、`HOME avatar edit enter (web)` 等。
- `base.css`：`.home-avatar-wrap` / `.editing`（outline 2px accent + offset 3px，与原生 EditStroke 同几何）/ `.home-avatar-menu`（玻璃令牌 `--glass-control-*`、危险项 `--color-danger`，无裸值）。
- 校验新节 **§70**（避批四已占 §65–§69）入 scripts/verify_rustweb.sh：派生单点+三测 / 写单点恰两处 / 长按编辑+选图面+Diag 三记行。（节号沿革：批五合流时与去 # 线同占 §70，本节重排 **§71**、判据不变，见 prep_web_merge_batch5_20261204。）
- **与原生的分叉（如实登记）**：① Web 页眉常驻、无选图面关闭/离树面，编辑态退出以「编辑态内再长按」收口（原生靠选图面关闭/离树）；② Web 选图存 FileReader data URL 原图，无 JPEG 0.85 压缩（浏览器侧无现行解码压缩单点，属呈现层差异、非派生口径差异）。

## 六、描述改正（《使用指南》种子 g14）

- **定位（proven）**：不对的描述在原生工厂种子《使用指南》g14 试行条，原文「试一试：长按首页头像，给自己换一张头像」——落码前首页头像无编辑能力，描述与实现不符。Web 指南（dg 系列）无头像条，无此问题；设置/手势页 `gestures.avatar_desc` 述编辑页标题坞头像长按，本就属实，未动。
- **改写**：g14 改为两步真值表述（与 g16 既有口径同形）：「试一试：长按首页头像进入编辑态，再点按头像，给自己换一张头像」。本线能力落地后该描述属实。
- **文案源口径**：指南正文为工厂中文单源（MomentLibrary.swift seedMemos 字面），无五语变体；五语语言包口径管的是 UI 文案与种子占位，不含指南正文——按真值分级如实记录，不作五语已同步的虚 claim。
- **存量边界**：已播种用户的指南**不回填**，按既有种子非回填口径处理——指南刷新机制（legacyGuideSeedJson 对照 + 未编辑才刷新）只覆盖 2026-11-26 首版存量，本线未动该机制；其余已播种用户（无论是否改过现行版指南）保留其指南原文，新安装用户得新文案。

## 七、背景一笔（谷歌同步）

用户提及原版接 Google 账号时做过类似账号头像同步；2026-12-04 10:01 改判：不复用旧机制、不作设计依据，一律按现行架构落（现行头像数据单点、状态/事件机制、Diag 口径）。本报告仅记此背景，不含旧实现考古结论。Web 侧 google_avatar 键为现行既有账号级来源，纳入三级派生第二级，属现行架构内的收编而非旧机制复用。

## 八、数据四维交代

- **实时性**：原生派生经 @Published 发布、呈现订阅即时收敛；账号级刷新走系统通知 + 回前台两路事件面；Web 经代际信号订阅重派生。双端皆事件驱动，无轮询、无 TTL。
- **准确性**：呈现只读单点派生结果；编辑级恒最高、账号更新永不覆盖编辑图（纯核心/纯函数负对照双端锁定）；空串视为缺席防假值。
- **完整性**：个人头像独立单键，不入备份库内容、不随导库变化；逐篇头像（avatars 通道）零触碰；清除编辑图确定性回落下一级（账号级或恐龙），不丢不串。
- **可靠性**：账号能力缺席时确定性回落恐龙（能力位占位、Diag 四态记行可审计）；决策点 Diag 全登记 + 桥侧 home.avatar 读面；断言带变异负对照。

## 九、验证账

- 原生：改动 5 个 Swift 文件以 build-app2 同款参数逐个 primary 真编译零 error（含 MomentLibrary.swift g14 改文后复编）；verify_ios_static 本机 STATIC ALL PASS（含 PA226、[161] 指南刷新组在 g14 改文后仍全绿）；PA226-2 夹具单跑全过 + 变异负对照咬合。
- Web：cargo test -p moment-web 140/140 全过（新增派生三测）；verify_rustweb 本机 §70 通过（批五合流后为 §71），全卷仅 dist 缺失 14 项红——未构建工作树的环境基线类（dist 不存在），与基线红集同类、无本线新增红。
- **未竟面**：真机/桥面实测（长按进编辑态、换图、来源切换读面）归合流组版装机批（原生 0.9.111）；Web 线上探针复验归下一轮 Web 合流部署批；iCloud 真源接入待个人 Developer 账号与容器到位后替换 provider 实现。

## 十、处置

- 原生分支 feat/home-avatar-20261204 → 0.9.111 合流队列；Web 分支 feat/home-avatar-web-20261204 → 下一轮 Web 合流批。
- 本报告双分支同文存档；DOCS 索引在原生分支按生成脚本重生成。
