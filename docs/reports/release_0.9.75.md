# 组版报告 0.9.75（build 102）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


2026-11-29 组版。基线 = 图标批尖 ef30def（内含拆分链 B2–B14 全链，基线 main dd23e52）+ 修复五线逐线 cherry-pick 合入 release/0.9.75 分支 + 本 release 笔（与版本号 bump 同笔，CI 不变量）。本版主线：其一上帝文件拆分链 B2–B14 收官（MomentApp.swift 26,289 → 5,336 行、按作用独立成 15 个文件、构建登记 39 → 55）；其二图标集单源 MomentIcons.swift（用户裁定：样式变量与图标集各独立成文件做全局单源，继 B7 MomentTokens.swift 后第二源落位）；其三字重两裁终裁落码（附件文件名 + 搜索图标对归粗体、经 FontFactory 单点出口跟随系统 legibility；Web .att-name 同改判）；其四内滚卡滚动条两线（桥最近调用卡 + 诊断当天日志卡：先改结构——内滚区横向贴满卡、右缘贴卡右内缘、横向留白内移内容栈——再隐藏指示器样式，用户 2026-11-29 补充裁定口径）；其五 0.9.74 桥验收两红格根治（image.item 注册面改押 SwiftUI 生命周期、桥腿回根见证仪器层三态读）。合并坐标见 §二。

**推送状态**：组版全笔以钥匙串经典 PAT 推送（禁 force）；账号 flagged 期间 Actions 被用户级禁用、CI 不会跑——CI 补跑顺延解封后由盯守任务 dispatch（覆盖至本版末笔），本版不作 CI 表述。

## 一、本版内容（按批分组）

| # | 批 | 内容 | 定案 |
|---|---|---|---|
| 1 | 上帝文件拆分链 B2–B14（e2ab151 → 62ac6c8 → fbcac00 → 1d487b5 → dd51e2e → eccdfd1 → ba84500 → 4c37734 → 8e32ed1 → da701f4 → 1968d07 → eaeeeed → 90d029e） | 纯搬移零行为变更：段哈希恒等、原文件纯删、verify 逐批改指 + 新组 GS98–GS112、计数锁随登记 39 → 54。落点：导出/视频·图片页/诊断/标记·语言/媒体解码/令牌玻璃（MomentTokens.swift = 全局样式变量单源）/MD 视图/块视图/编辑器文本/设置族/数据层 Library/编辑器视图/编辑器模型。冻结区（首页段 8/30–36 + 开屏段 45）留置不动，终局 MomentApp.swift 5,336 行 | plan_godfile_split.md（四之三～四之十五 + 收官小结） |
| 2 | 图标集单源批（ef30def） | SF Symbol 名收编 MomentIcons.swift 全局单源：76 值 / 129 点全量改引、散落字面量零残留；只收符号名一维、呈现参数留消费点；判外三类自持（widget LiveOpStyle / 开屏 / DinoView）。构建登记 54 → 55；verify 改指 5 组 + 新组 [113] GS113 | refactor_icons_single_source.md / plan_godfile_split 四之十六 |
| 3 | 字重两裁（8f12737，合流 af2ed65） | 用户 2026-11-29 终裁：附件文件名 = 粗体、搜索胶囊放大镜图标描边 = 粗体，落法跟随系统——原生三面经 FontFactory 出口归粗体档（legibility 随系统派生、不写死 .bold），全仓 `weight: .medium` 归零、FW94 登记例外退役；Web .att-name 500 → `var(--font-weight-bold)`（FW38 锚点改钉变量形态），Web 搜索图标为 SVG 图标集统一描边、无字重维度，判不同症未动。合流对齐：附件面改落 MomentBlockViews.swift（拆分 B9 已迁）、FW94-3 终态 = 值钉 $BVIEWS 附件段 + 出口钉 FontFactory、HB91 工厂面计数扩至 $SRC + $BVIEWS 合计恰 7 | fix_font_weight_two_bold_spots.md（含合流注记） |
| 4 | 桥最近调用卡滚动条（9ce0386 + 92050d9，合流 131a696 + e832191） | 用户截图指认 + 补充裁定：先改结构（ScrollView 横向贴满卡内宽、右缘贴卡右内缘，行内容左右留白 16 改由内容栈自担、行视觉位置逐值恒等），再 `.scrollIndicators(.hidden, axes: .vertical)` 隐藏指示器；页级外层 ScrollView 指示器未动。verify BC82-4（隐藏）+ BC82-6（贴边结构） | fix_bridge_calls_hide_scrollbar 系列（BC82 组沿革） |
| 5 | 诊断当天日志卡滚动条（a572862 + 643cfa5，合流 8a345a6 + 91f25a7） | 同症同修：当天日志卡同式贴边结构（横向留白 12 内移）+ 指示器隐藏。合流改落：源码两笔改落 MomentDiagView.swift 当天卡段（拆分 B4 已迁），verify BC82-5/7 取段改指 $DIAGVIEW、锁内容不变 | BC82 组沿革 |
| 6 | 红格一根治（d66125a，合流 edef56f） | image.item 注册真值原押 UIKit 细胞生命周期（LazyVGrid + GeometryReader 最深处），0.9.71/0.9.74 三景采样恒 missing；照 fix_home_row_registry 同型根治：注册迁视图自身 SwiftUI 生命周期（registerFace 单点、onAppear + loader.load 同钩、两 onChange 重注册、onDisappear 注销、FaceOwnerBox 属主），键空间与三景判据不变。verify 新组 [114] IF114（合流改判，原 [98] IF98） | fix_image_item_face_registry.md |
| 7 | 红格二根治（18eb520，合流 a19fab0） | settings_surface_roundtrip 步 4 route=none 定因 = 探针注册表条目缺席（settings.view 唯一注册点 route 闭包恒非空），app 导航无 proven 缺陷、产品代码未动；仪器层根治：routeRead 三态读（缺席回显式令牌 surface_absent、缺席支绝不回空）+ rootReached 回根见证双支 + 桥步 actual 见证三元组，判定不放宽。verify 新组 [115] BR115（合流改判，原 [98] BR98） | fix_settings_bridge_root_witness.md |

**不含**：小组件/iCloud/APNs（等个人 Developer 账号）、CI 补跑（等解封）、天气双 key 轮换（用户裁暂时不换）、首页冻结区拆分两批（MomentHome.swift / MomentImageViews.swift，待首页线收官后另排）、样式字面量收编笔（Color(hex:) 与 T.rgbOf/colorOf 同源候选，另派）、0.9.74 装机未收格（结转 §四）。

## 二、合并对账（逐项实测）

- **合并方式**：新建 worktree Moment-release-0975 / 分支 release/0.9.75（基线 ef30def），修复五线逐线 cherry-pick（各线提交可辨），逐线合入后跑 verify 对账（红集与 ef30def 基线逐字一致才进下一线）。合入序：桥卡滚动条（131a696/e832191，近净合）→ 诊断滚动条（8a345a6/91f25a7）→ 红格一（edef56f）→ 红格二（a19fab0）→ 字重两裁（af2ed65 + 报告合流注记笔）。
- **冲突解法（逐处）**：
  - **[98] 三重同号**：主线 [98] = GS98 保留；IF98 → **[114] IF114**、BR98 → **[115] BR115**——组内编号、ok 串、ALL PASS 清单（终值增列 [114][115]）、两份定因报告与 plan_selftest_coverage §4.15/§4.16 的组号引用同步改判，各组头加改号沿革注。
  - **BC82 ok 串合流**：桥卡线（1/2/3/4/6）与诊断线（1/2/3/5/7）同组同改——组头与 ok/bad 串合并为 **BC82-1/2/3/4/5/6/7 全号**，python 检查两线全保留（桥卡段查 + 当天卡段查，后者入参沿主线 $DIAGVIEW）。
  - **诊断笔改落新文件**：diagscroll 两笔在 main 基线改 MomentApp.swift 内 DiagView 段——合流取主线侧原文、源码终态手工落 MomentDiagView.swift 当天卡段（指示器隐藏 + 横向留白 12 内移 + 纵向 padding 12），MomentApp.swift 零改动；verify BC82-5/7 取段改指 $DIAGVIEW 并注沿革。
  - **字重笔对齐拆分链**：附件文件名改动改落 MomentBlockViews.swift；搜索胶囊两面仍居 MomentApp.swift 段 36（图标名已由图标批改引 Icons.magnifyingglass，字重改动逐字落）；FW94-3 改为值钉 $BVIEWS 附件段 + 出口钉 FontFactory 终态；HB91 计数面扩 $SRC + $BVIEWS 合计恰 7（主线原四面 $SRC + 搜索两面 $SRC + 附件一面 $BVIEWS）；Web 侧 editor.css + verify_rustweb FW38 与主线无交集、直合。报告补合流注记笔。
  - **plan_selftest_coverage §4.15 同位双增补**：红格一节留 §4.15、红格二节顺延 §4.16，双节全保留。
  - **imgface / bridgeroot 源码**：ItemImageView 段主线与基线逐字同文、自动合并；MomentBridgeUITest.swift 主线与基线同文、自动合并；锁内容逐字不变。
- **计数锁 / 棘轮**：五线均未动构建登记，合流后计数锁保持 **55** 口径（CS88/GS93-2/TM85/TS95 合流树同值全过）；棘轮 **CNT=406 / FLOOR=34 / PRES=1408** 逐值同基线、零增量。
- **双 verify 合流树对账**：verify_ios **842 ✓ / 6 ✗**（ef30def 基线 840 ✓ / 6 ✗；增量恰 IF114 + BR115 两组新绿；6 红与基线逐字同集 = ipa 不存在 + 产物缺失 4 + SG49-4，皆产物缺失环境红、构建后自清）；verify_rustweb §38 FW38 源级绿（dist 缺失类红为 worktree 无构建产物、部署段重建后复跑）。

## 三、验证

- **冒烟 / ipa / Web 部署戳**：结果登记于组版回报（与历版口径同：报告不再为此二次改动，以免破坏 bump 同笔不变量）。出包门 = smoke_ios.sh 全量（cargo test 全仓 → FFI 重建 → build → verify_ios 全量）本机跑、全绿才出包（编译优先本机口径、RUSTUP_TOOLCHAIN=1.99.0；构建机位与 0.9.74 同，SDK traitOverrides 补丁本机已在位）。
- **Web 部署门**：本版 Web 仅 fontbold CSS 一笔（editor.css .att-name）——以合流树重建 dist、verify_rustweb 全绿后部署 Pages；CSS 不入 wasm，§8 预算应逐值不变（4,261,111），部署后活读线上戳核对。

## 四、装机后验收清单（归主线装机后自跑；用户目检项单列）

**桥复跑两格（本版根治收口判据）**：

1. **红格一三景复跑**：gallery_add_append / gallery_items_follow / image_block_seated_load 全步。三叉判读：仍 missing 且 Diag 无 register 行 → 转格网实现面另立线；register 在位而 tone 不符 → 转加载面（IMG55 闸门）定案；register/unregister 高频交替 → 生命周期抖动面另查。三景全绿为收口。
2. **红格二复跑**：settings_surface_roundtrip 全七步——步 4 bridge_returned_to_root 转绿 + 步 5 语言腿补跑全过为收口；仍红读 actual 三元组分流（bridgeSurface=present = app 停桥页、dest="" = 整栈回首页，两者另立 app 导航线；route=surface_absent 且余两元 absent/settings 而仍红 = 谓词接线矛盾，先查仪器接线）。

**0.9.74 §四结转未收项**：

3. **safe_mode 受限集九件**：需重新布防 rescue_arm_safe_mode + 用户再冷启一次后窗口内抽查（A 段已由用户 2026-11-29 亲手走通）。
4. **EDT-62 pf/phf 回收**（全四格 + 两值回收判读）；**EDT-66 cycle 三卡复跑**；**home_surface_roundtrip 复跑**（首页字重/图标格）。

**用户目检（像素格）**：

5. **字重两裁观感**：附件文件名粗体终裁后观感、搜索胶囊两面放大镜描边粗体观感；系统「粗体文本」开关开/关 → 两面随系统 legibility 派生（跟随系统落法终判）。
6. **滚动条两卡目检**：桥页「最近调用」卡与诊断页当天日志卡——指示器不可见、内容右缘贴卡右内缘、行视觉位置与改前一致、无悬压内容的残影。
7. **0.9.74 像素余格**：首页 G4（改系统字号档首页 19 面当场随变）、文字大小行内展开五格 + 行内 vs 底部弹窗视觉终判、桥单卡目检（SET-06 改判口径）、EDT-67 骨架采样 + 同篇四卡同屏取色互等、EDT-68 分割线目检、EDT-64 选图动效逐卡、SET-11 归档目检、statusbar_band 带内玻璃压深色图、home_geometry 余三格（img→txt ≈12 / 跨组 ≈51.5 / 底留白 ≈20）、图文卡空态接缝、Web 横屏三格、bridge_status 实读 manifestHash 对账（口径不变）。

---

**附注**：本版为结构版（拆分 + 单源收编）与 0.9.74 验收根治的合流版，无新功能面；装机终判积压（0.9.63 §四、0.9.59 §七、0.9.58 余项、横屏 V-1~V-6）继续挂账、不在本版收口范围。

---

**收口附注（冒烟机位 + Web 部署 + 推送，2026-11-29）**：

- **冒烟执行机位 = tree**（§三原记本机跑，收口改判）：本机冒烟三跑三败——前两跑均败于 [2/4] FFI 重建段（首跑 serde_core 编译错误），第三跑 FFI 过而 [3/4] 链接段败（本机 ld64.lld 版本不支持 iOS 平台链接）。改判切 tree：合流树经 bundle 通道同步 tree 后，smoke_ios.sh 全量在 tree 终跑 **ALL GREEN（853 ✓ / 0 ✗）**，ipa 在 tree 构建后拉回本机交付。
- **种子线合流两件沿革**（合并笔 8c143c5，main dd23e52 的种子 demo 补入线并入 release 分支）：① 原生种子面按拆分后布局移植——种子代码在 main 基线居 MomentApp.swift，合流时按拆分链终态改落 MomentLibrary.swift；② verify SD97 组回填 [97] 槽，与拆分链组号序列对齐。
- **ipa**：`~/workspace/your_files/Moment-0.9.75.ipa`，12,492,879 B，md5 `8eccc818ec488986014df190fd9fcdb8`，无 PlugIns（口径同前版）。
- **Web 部署**：合流树本机重建 dist（RUSTUP_TOOLCHAIN=1.99.0、MOMENT_SQLITE=1 默认旗标、storage-worker 在位）——主 wasm 4,258,809 B（md5 `484a669af1ba9f717bf4c54ca25e6ab1`），§8 预算 4,261,111 内、预算未动；verify_rustweb **ALL PASS（199 ✓ / 0 ✗）**。归档 `releases/484a669af1`（净版）；staging 注入天气双 key（仓外源 `~/ios-native/weather-keys.json`，指纹与部署前现网逐一一致，staging 部署后 shred 销毁）；deploy_api 部署至 canopies-moment 生产（deployment `ef237f13`）；verify_live 首跑 **LIVE == ARCHIVE**（sw 戳 + wasm md5 双同）；线上 index `__APP_CONFIG__` ×1、胶水指纹 `moment-web.f3d35a6689.js` 与 dist 一致。生产戳 `07cb6a0a69` → **`484a669af1`**（AF `d72d0f6fc4` → `f3d35a6689`），CONTEXT.md 戳记已同步（5ec2163）。
- **部署段补改一笔**（448a43e）：verify_rustweb §20 双端容量锁取段自 MomentApp.swift 改指 MomentDiag.swift（拆分 B4 迁段漏改的消费方，沿革注在脚本内，锁值 2000 不变），经此 verify_rustweb ALL PASS。
- **推送**：组版全笔 + §20 补改笔 + 本收口两笔以钥匙串经典 PAT 快进推送（禁 force），`git ls-remote` 与本地 HEAD 逐字一致为完成判据（推送后核）。
