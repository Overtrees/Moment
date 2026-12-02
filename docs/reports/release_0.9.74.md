# 组版报告 0.9.74（build 101）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


2026-11-29 组版。基线 649cbd4（0.9.73 组版末笔；远端仍 159038d = 0.9.72，本版推送含 0.9.73 全链 + 本版）→ 六条线全并入 + 顺号对账一笔 + 本 release 笔（与版本号 bump 同笔，CI 不变量）。本版主线：其一字重两档改判（0.9.73 刚落的 650 经用户改判退役、全局只留跟随系统的正常/粗体 + 系统粗体文本开关接入）；其二首页字号不跟随系统根治（根宿主链 19 面 / 75 喂点改 FontHub 派生）；其三桥最近调用一卡式重构（用户三轮改判收口、量测组件整件退役）；其四备份 zip 50 MiB 顶穿根治（定因在读侧校验 → 自产面分级 → 用户追加裁定三限全删 + 流式内存模型根治防爆）；其五文字大小行内展开 + App 自定义档（默认跟随系统、覆盖只经 FontHub 单点）；其六 Web 首帧一跳根治（0.9.73 §五待裁② 落地）。合并坐标见 §二。

**推送状态**：组版全笔以钥匙串经典 PAT 快进推送（禁 force）；账号 flagged 期间 Actions 被用户级禁用、CI 不会跑——CI 补跑顺延解封后由盯守任务 dispatch（覆盖至本版末笔），本版不作 CI 表述。

## 一、本版内容（按批分组）

| # | 批 | 内容 | 定案 |
|---|---|---|---|
| 1 | 字重两档（df42ced，feat/font-weight-system-two-grade） | 用户 2026-11-29 改判：全局字重只留系统「正常/粗体」两档、自定梯度退役——原生中间档 99 面改判 96（→ 粗体 92、→ 正常 4），650 定义与四处消费（行卡/图文卡标题、方卡、图文方卡、天气温度）删除、改判 Bold（supersede 0.9.73 首页线 650）；FontFactory 单点接入系统粗体文本开关（legibility：正常档经 preferredFont 实取样式 weight trait、三出口全接、变更走 epoch 同链）；Web 70 面落码 68（tokens --font-weight-normal/bold 双变量唯一定义点）；待裁保留 3（附件文件名 medium、搜索图标 medium ×2，原值 + 锚点计数入锁）。verify [94] FW94 + rustweb §38 FW38（组版顺号，见 §二） | feat_font_weight_system_two_grade.md |
| 2 | 首页字号跟随根治（6fa54fc，fix/home-font-hub-follow） | 诊断定因：首页全脸走 ListView @ScaledMetric 喂点、但 ListView 不观察 FontHub（全仓观察仅编辑链三处），类别变更通道对根宿主链零作用。根治 = 同宿同链收口：根宿主链 19 面 / 75 喂点改 FontFactory.scaledSize 以 FontHub traits 派生（与 @ScaledMetric 共用 UIFontMetrics 同表、类别正确时逐值不变）+ 每面 @ObservedObject FontHub 观察，消费面零改动；编辑链 16 面 / 59 点（独立承载 + FontHub 双通道既有）与图片页 1 点（独立承载）判外、计数守恒入锁。DT46-7 新锁、DT46-6 观察名集 3→18 改判、DT46-4/HB91-3/DT36-1 注记 | diag_home_system_follow.md §七 |
| 3 | 桥最近调用一卡式重构（9fcfe75，refactor/bridge-calls-one-card） | 用户装机实报底部实心栏（0.9.72 量测修法未根治）后三轮改判收口：一张 glassCard 包全部记录、卡内与诊断页当天日志卡同式（普通 ScrollView + LazyVStack + .frame(maxHeight:) 只引共享限高令牌）、行裸行平铺不包胶囊、空态随结构入卡居中；数据面（环形 20 条/newest-first）零变更。量测组件 CappedScrollView/CappedScrollMeasure 消费归零、整组件退役删除，MomentCappedScroll.swift 回归令牌单点（活消费方 = 当天卡 + 桥卡）；三态场景步与回读键等尾巴一并清零。verify [82] BC82 / [88] CS88 整组改判注沿革、SET-06 同步改判 | refactor_bridge_calls_one_card.md |
| 4 | 备份 zip 顶穿根治（d79cdd7 + a226d3e，fix/backup-zip-cap） | 桥验收 proven：用户真实库越 50 MiB 后一切写前快照路径全拒。定因更正：写侧本无上限，顶穿点在读侧 read_package 整包检查（快照回读校验/恢复/回导同路，自产 zip 被自家校验判死；用户备份实为只出不进）。第一步按出处分级（整包限删除、外来保留解压炸弹三限）；用户追加裁定三限全删、无限制，防爆从根解决——第二步流式内存模型：附件经 sink 边解边落暂存区、内存有界、计账只记 Diag 不设门，暂存隔离 + validate-then-swap 不变（失败弃暂存、活库不动）；External/Own 分级与 FFI own 对（validate/import_backup_own）随之收口退役、契约 25→23 项、bindgen 回拷。写侧与 ZIP 格式零变更、现行 >50 MiB 存量备份可直接回导 | fix_backup_zip_cap.md |
| 5 | 文字大小行内展开 + App 档（c8fea34，feat/text-size-sheet，基线 df42ced） | 用户裁定模型：默认跟随系统（具体大小由系统类别决定）、弹窗内可选 App 自定义档（选档后按自有档走、归位档 = 跟随系统）。呈现经两方案评估后采行内展开（用户确认；底部弹窗方案完整规格留报告 §6 备选、装机看行内视觉后再定去留）：点行在外观卡内原地展开、语言行下沉让位、控件自身度量固定不随字号缩放。机制 = FontHub textSizeOverride 单点（fontSizePref 落盘/合法域复原/setter 唯一写点）+ 宿主 trait 同步腿三宿主（根/编辑/图片承载，iOS 17+ traitOverrides；旧 overrideTraitCollection 已被 SDK 移除、实证改判）；滑杆标准 7 档 XS…XXXL、无障碍 5 档不入滑杆（跟随系统时仍全量驱动）；五语 +11 键（465→476）；构建登记 37→38 文件（MomentTextSize.swift）。verify [95] TS95 七锁 | feat_text_size_sheet.md |
| 6 | Web 首帧一跳根治（51aafad，fix/web-firstframe-sync-seed） | 0.9.73 §五待裁② 落地：定因 = 缓存咨询点不在帧决定点——BlobMedia/CoverImg 帧由渲染体读信号决定，信号首帧值只来自钩子初值一次性快照、其余写者只有提交后 effect，种子首帧未同步生效（空面先行、数 ms 后替换）。根治 = 管线单点收口：两消费点渲染体在信号为空时以现行 (fid, gen) 同步直查共享缓存定帧（信号有值口径、占位支、D-21 取字节/重试不动）。verify_rustweb §37 咨询点位置锁 + 负对照双摘/单摘恰红；行为门 = probe_img_firstframe 六腿 tree 对新 dist 实跑（部署段、见 §三） | fix_web_firstframe_sync_seed.md |

**不含**：小组件/iCloud/APNs（等个人 Developer 账号）、CI 补跑（等解封）、天气双 key 轮换（用户裁暂时不换）、上帝文件 B2 起后续批、Web 文字大小同改（用户 2026-11-29 裁保持自有三档）、字重待裁两项的档位改判（用户未裁、按原值出、装机目检供裁）、0.9.73 装机未跑格（结转 §四）。

## 二、合并对账（逐项实测）

- **合并方式**：主 worktree 逐支 --no-ff 合并，序 = a22bdde ①字重 / 3e5b6fd ②首页 / d07bd72 ③桥单卡 / 337fb5e ④备份（d79cdd7+a226d3e） / eccb92c ⑤文字大小（基线 df42ced、字重后合、增量恰自身一笔） / df4e9ec ⑥首帧；顺号笔 179d636、本 release 笔收尾。主仓未跟踪的 diag_home_system_follow.md 旧本（分支版严格超集、含 §七）已移出让路、合并取分支版。
- **文本冲突三处（逐处按两线口径解）**：
  - MomentApp.swift CompactTitle 声明段（①×②）：取首页线 hub 派生形（@ObservedObject + scaledSize 派生）+ 字重线粗体口径（注释与 .bold 已在自动合并段在位）——两线意图合流、无一回退。
  - MomentBridgeSettings.swift 声明段（②×③）：callsMeasure 量测对象按单卡线退役删除、fontHub 观察按首页线保留；解后全仓 grep 量测符号（callsMeasure/CappedScrollMeasure/CappedScrollView）于 MomentCappedScroll.swift 外零残留复核过。
  - verify_ios.sh CS88 ok 串（③×⑤）：取单卡改判语义文案 + 构建接线 38 遍（文字大小线登记终值）；判定条件（令牌计数 = 38）自动合并同值。
- **顺号总账**：
  - verify_rustweb **§37 撞号**（⑥首帧咨询锁 vs ①字重 FW37）：按文件序首帧节留 **§37**、字重节顺延 **§38（FW37→FW38）**；同步面 = 字重节节头/echo/打印三处改号 + 节头沿革注、字重报告顺号注记；判定逻辑与计数不变，合并树 §37/§38 双绿实跑。
  - verify_ios **[94] FW94 / [95] TS95**：两线自带号无撞、顺序在位，不动。
  - verify_ios [82]/[88] 已由单卡线整组改判（组头沿革注在位），本组版只做 ok 串合流（见上）。
- **跨线单点普查**（合并树实测）：
  - **构建文件登记**：build-app2.sh 文件登记终值 **38 遍**；GS93-2 / TM85-4 / CS88 计数锁合并树同值全过；app 目录 Swift 文件实数 38。
  - **ffi 契约终态 23 项**：checksum 契约表实数 23（5 函数 + 16 方法 + 2 构造），own 对符号全仓零残留；契约测试随 cargo test 在位。
  - **i18n**：五语 476 键互等（465 + 文字大小 11），深检随 verify_ios 在位。
  - **双 verify 本机对账**：verify_ios **809 ✓ / 2 ✗**（0.9.73 合并树 799 ✓ / 2 ✗；增量 = FW94/TS95/DT46-7/BC82/CS88 等新面合流；2 红与历版同集 = ipa 陈旧 + 产物语言包，产物缺失类、tree 构建自清）；verify_rustweb **ALL PASS（198 ✓ / 0 ✗）**（本地 dist 为旧构建、源级锁全绿；新 dist 于部署段在 tree 重建后重跑 + 探针把门）；**cargo test --workspace 全绿**（20 套件 test result ok、0 failed，含备份流式新测与 ffi 契约）。
  - **棘轮**：CNT 406 / PRES 1408 / FLOOR 34 合并树逐值同基线、零增量，帽不调整。

## 三、验证

- **tree 冒烟 / ipa / Web 部署戳**：结果登记于组版回报（与 0.9.64–0.9.73 口径同：报告不再为此二次改动，以免破坏 bump 同笔不变量）。出包门 = smoke_ios.sh 全量（cargo test 全仓 → FFI 重建 → build → verify_ios 全量）全绿；构建前核 tree /data 余量与 macho-entitle 现行版（md5 c2cf6bb7…，组版铁律先同步再构建）。天气 key 注入 ipa 与 Web 同口径（仓外源、注入后归档存净版）。
- **Web 部署门**：tree 以合并树重建 dist → **probe_img_firstframe 六腿实跑全绿才部署**（红则停、归因回报、不硬发）→ wasm 终测逐项归因（0.9.73 既有 +3,344 B + 首帧 ~+0.2 K + 字重 Web 面）后**独立笔**提 §8 预算（先例 +16 KiB 口径、终值按实测）→ 注入双 key → archive_release → deploy_api → verify_live（LIVE == ARCHIVE）；CONTEXT.md 戳记同步笔随部署后补。

## 四、装机后桥自办清单（归主线装机后自跑；用户目检项单列）

**安全模式窗口（装机后首个冷启，先行）**：

1. **安全模式受限集九件抽查**：0.9.73 桥验收时 safe_mode_drill 已布防在用户数据内（awaiting_manual_reopen），装 0.9.74 后首个冷启仍进安全模式——窗口内补跑受限集九件（rescue_open_readonly 在集内可用、退出方向动作不在集）；退出走救援页「尝试正常启动」，drill 随回正常模式续跑关单。

**0.9.73 §四被快照门挡死格复跑（备份根治后）**：

2. **EDT-63 gallery_add_append 复跑**：全九步、重点 step4 appended_tiles_render 转绿；同键空间回归 gallery_items_follow / image_block_seated_load 不回潮。
3. **settings_surface_roundtrip 复跑**：全七步、重点步 4 bridge_returned_to_root 与步 5 语言腿。
4. **快照 drill 复跑**：snapshot_restore_drill + snapshot_pending_window_restore + deleted_rows 版三景全绿（铸快照/软删/恢复全链在 >50 MiB 真实库上成立）。
5. **EDT-65 改判腿复跑**：image_empty_normal 期望 none 复跑；逐格真实手指 tap 终判归用户并行。
6. **6 个 0.9.71 夹具孤儿补清**：软删路径恢复后逐个清理、清后 memoCount 与库哈希对账、本轮零新增孤儿自证。
7. **备份导出/回导各一次**：用户真实库导出成功 → 回导成功（计数/哈希对账）；兼证存量 >50 MiB 备份可直接回导、导入无限制新口径（解压总量超 200 MiB 的包可导、损坏包被拒且活库不动）。

**0.9.73 欠账回收（device_busy 未跑成）**：

8. **EDT-62 pf/phf 回收**（run 未启动过）：全四格 + 两值回收判读（口径同 0.9.73 §四-2）；**EDT-66 cycle 三卡复跑**；**home_surface_roundtrip 复跑**（首页字重/图标格）。

**0.9.74 新格**：

9. **字重两档观感 + G5**：首页四面（行卡/图文卡标题、方卡、图文方卡）与标题胶囊粗体观感、正文两档分明（归正常面与相邻粗体标签区分度）；系统「粗体文本」开关开/关 → App 正常档随动、Diag legibility 留痕；**待裁两面目检供用户裁**：附件文件名（medium 原值）、搜索图标描边（medium 原值）。
10. **首页 G4**：改系统字号档 → 首页与设置族 19 面当场随变（不等冷启、不靠滚动），Diag `FONT category ->` 行 epoch 递增取证、设置页同宿对照读数；G1–G3 判别格与 §6 余项（编辑持焦补刷、组字中改档）同窗力所能及续跑。
11. **文字大小行内展开五格**：默认跟随（未选档、改系统档即随变）/ 选档 holds（选 App 档后改系统档 App 不动、Diag holds 留痕）/ 归位（点「跟随系统」即恢复）/ 编辑页穿透（选档后编辑页、图片页同步变）/ 链接落点（「更多内容」行打开 iOS 设置的 App 页——系统不开放直达无障碍子页、如实口径）。**视觉终判归用户**：行内展开实际观感 vs 方案一（底部弹窗）去留。
12. **桥单卡目检（SET-06 改判口径）**：全部记录同处一卡、行裸行无独立面、首入/重入/页滚后底部无实心栏、满 20 条卡内封顶滚动、「暂无调用」空态卡内居中。

**结转余项（0.9.73 §四未跑完、继续挂）**：SET-11 归档目检、EDT-67 骨架采样 + 同篇四卡同屏取色互等、EDT-68 分割线目检、EDT-64 选图动效逐卡、statusbar_band 带内玻璃压深色图、home_geometry 余三格（img→txt ≈12 / 跨组 ≈51.5 / 底留白 ≈20）、图文卡空态接缝、Web 横屏三格（本版 Web 部署后可跑）、bridge_status 实读 manifestHash == f03d9c45b2cd92b61f349aa303bc757e082ae6f31c7bcbd9503812bafe5eed84（口径不变）。

---

**附注（组版后段，本机冒烟实证补笔）**：编译机位按用户 2026-11-29 新裁改本机优先、tree 兜底。本机首跑 smoke 于 [3/4] 构建段实证一处真缺陷：6fa54fc 转换喂点时把 SwiftUI Font.TextStyle 的成员名 `.caption` / `.title` 直搬到 UIFont.TextStyle 参数上（该类型只有 caption1/caption2、title1/title2/title3），共 15 处（.caption×13 / .title×2，分布 MomentApp / MomentBridgeSettings / MomentPermissions / MomentRescue），grep 级断言无感、首次真编译才红——此前「本机环境伪影」判读作废，此为全机构性缺陷、tree 同跑亦红。修复按规范映射落码：.caption → .caption1、.title → .title1（UIFontMetrics 同表、逐值等价，行为不变）；verify_ios 新增 DT46-8 锁 scaledSize 样式名合法集（负对照恰红、caption1 不误伤）。
**附注二（同批续）**：真编译第二簇缺陷——df42ced 的 legibility 发布量把值类型误写为 UITraitLegibilityWeight（iOS 17 trait 定义结构体、其 Value 才是 UILegibilityWeight），共 2 处标注（MomentFontFactory 发布量 + 通知局部量），同为真编译才红、tree 同跑亦红。修复：两处标注改 UILegibilityWeight（.bold/.regular 本属此类型、iOS 8 起可用，行为不变）；verify_ios 新增 DT46-9 类型锁。DT46-8/9 均以普查（python）形态落锁，PD73 棘轮零增量（CNT 406 / PRES 1408 守恒）。另：链接段实证公开 SDK 镜像的独立 UIKitCore.tbd 不含任何 Swift 符号，textsize 线新用的 traitOverrides 簇符号（6 个）只存在于 UIKit.tbd 内嵌的 UIKitCore 文档中，ld64.lld 走独立文件解析 reexport 故报未定义——本机已把 6 符号按内嵌文档原样补进本机 SDK 副本的 UIKitCore.tbd exports（原文件备份在 ~/ios-native/tmp/），最小链接实证 + 全量构建均过；tree 的同名文件 md5 不同但同缺此 6 符号，日后 tree 构建 ≥0.9.74 前须同法修复。

---

**收口附注（Web 部署 + 推送，2026-11-29）**：用户裁定用本机 ipa、不回 tree 复建，Web 段随之本机执行。

- **Web 构建**：本机以 ad70796 重建 dist。口径钉版：本机默认 stable 已升 rustc 1.100.0，构建显式以 RUSTUP_TOOLCHAIN 钉 1.99.0（与生产/tree 同口径，防编译器漂移混入 §8 归因——首轮未钉版构建已废弃重建）。产物：戳 `07cb6a0a69`、AF `d72d0f6fc4`、主 wasm 4,256,505 B（md5 `07cb6a0a6928b4eaa03c458c042d9cd2`）、dist 总 7,158,805 B、storage-worker 在位、MOMENT_SQLITE=1 默认口径。
- **部署门**：probe_img_firstframe 六腿本机实跑 **全绿**（本机 serve_headers 8901 + 本机 Chromium headless shell；计数 placeholder 0 / imgNoSrc 0 / imgWithSrc 3 / coverPlaceholder 0 / coverImg 1）——0.9.73 的 ②④ 两红转绿，首帧根治行为门达成。verify_rustweb 对新 dist 除 §8 外全绿。
- **§8 独立笔（a48a85e）**：定标链同路径逐点实测归因——对 0.9.72 生产 wasm 4,232,352 B 增 +24,153 B = 0.9.73 CoverImg 并入共享管线 +7,527（tree 实测、既有超额 3,344 在内）+ 字重两档 Web 面 +1,664 + 备份流式重构（core）+12,702 + 首帧同步种子 +1,364 + 本机/tree 口径残差 896；②③⑤线与两笔真编译修复 wasm 零增量（定标链 ad70796 与 df4e9ec 同值实证）。WASM_BUDGET 4,236,535 → **4,261,111**（+24 KiB，3×8 KiB 沿先例粒度）；DIST 未触顶不动。续更后 verify_rustweb **ALL PASS**。
- **部署**：归档 `releases/07cb6a0a69`（净版）；staging 注入天气双 key（仓外源 `~/ios-native/weather-keys.json`，长度/指纹与现行生产注入值逐一一致，staging 部署后 shred 销毁）；deploy_api 部署至 canopies-moment 生产；verify_live 首跑 **LIVE == ARCHIVE**（sw 戳 + wasm md5 双同）；线上 index `__APP_CONFIG__` ×1、胶水指纹名与 dist 一致。
- **推送**：0.9.73 全链 + 0.9.74 至本收口笔以钥匙串经典 PAT 快进推送（禁 force），`git ls-remote` 与本地 HEAD 逐字一致为完成判据（推送后核）。
