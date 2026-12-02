# 自检全场景覆盖矩阵（UI 驱动 × 桥层场景 总注册表）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


> 状态：**现行注册表，持续维护。** 初版基线 HEAD 9d9dd9f（0.9.55）；
> 其后 U4a、M3a 已落码，0.9.57/0.9.58 两波修复（首页四症、标题传播、
> E3/E4、宽屏、DT 真跟随、救援完整性、媒体增强等）已逐行回写现状。
> **2026-11-27 增补**：三份全面审计（audit_landscape_wide /
> audit_home_other_deep / audit_editor_deep）的候选行已全量并入
> （新行 33、既有行状态更新 52，逐份对账见 §4.12），全集 154 行。
> **2026-11-27 增补（fix_image_card_load 批）**：媒体行群新增
> EDT-60/61 两行（图片块在席塞图、gallery 图随项），全集 156 行。
> **2026-11-28 增补（U2/U3/U5 落码批）**：U2 几何探针五件、U3 拖拽
> 状态机景 + metrics_drag_trace 出货（清单 35→36 件）、U5 五景 +
> P4 探针已落码，相关行现状已就地更新、增补记录见 §4.13，报告
> impl_selftest_u2u3u5.md；桥上实跑一律待 BRG-09 门（0.9.58 装后
> S1 复跑两遍 ok）后另派，本批不作实跑表述。行数不变（156）。
> **2026-11-28 增补（fix_native_gallery_batch）**：编辑页媒体行群新增
> EDT-63 一行（gallery 有图态追加，场景 gallery_add_append 已落码），
> 全集 157 行；报告 fix_native_gallery_batch.md。
> **2026-11-28 增补（fix_card_edit_image_transitions）**：编辑页媒体行群
> 新增 EDT-64 一行（编辑态选图换面观感：换图不断画/加图直达/无闪白
> 无跳变），全集 158 行；机制面由 verify [83] IX83 源码锁，观感终判
> 归 §7 真机人工面；报告 fix_card_edit_image_transitions.md。
> **2026-11-28 增补（fix_image_area_tap_matrix）**：编辑页媒体行群
> 新增 EDT-65 一行（图区点按矩阵：六面 × 空/成图/失败 × 常态/卡编辑
> 态的分流与命中单点），全集 159 行；场景 image_area_tap_matrix 已
> 落码、构建期 [85] TM85 锁命中/分流单点与分支自带手势零残留，真
> 实 tap 投递归 §7 装机格；报告 fix_image_area_tap_matrix.md。
> **2026-11-28 增补（fix_card_edit_chrome_lifecycle，0.9.71 组版改号
> EDT-66 / verify [86] CE86）**：编辑页媒体行群新增 EDT-66 一行（卡
> 编辑态蓝框三轴：几何同心派生/出现谓词/退出达性），全集 160 行；
> 状态机面由 verify [86] CE86 源码锁，场景 card_edit_chrome_
> lifecycle + card_edit_chrome_gallery 已落码；报告
> fix_card_edit_chrome_lifecycle.md。
> **2026-11-29 改判（fix_image_edit_gate_uniform）**：EDT-65 不增行、
> 语义改判——添加/更新图片统一门禁（非卡编辑态点图面绝不开选图
> 器），image_empty_normal 腿期望由 replacePicker 改判 none、其余
> 23 腿逐值不变；[85] TM85 增门禁体形锁与空态文案统一锁；报告
> fix_image_edit_gate_uniform.md。
> **2026-11-29 增补（fix_bridge_verify_followups，0.9.71 装机验收
> 遗留四项）**：EDT-63 / EDT-62（标题）/ EDT-66 / SET 群四场景与
> 量法修订——image.item 注册面按地标域分键（EDT-63 step4 全
> none 定性）、title_geometry 占位格 p= 派生改 TextKit 字段字体
> 基（EDT-62 占位格 2.7pt 恒偏定性）、EDT-66 进入前滚行入视
> 口、settings 桥步回根断言 + 语言腿回根前置；行数不变（160），
> 详 §4.14；构建期锁 verify [87] BF87 + T24-14 扩 ④；四项均待
> 0.9.72 装机复跑。
> **2026-11-29 再增补（fix_image_item_face_registry，0.9.74 装
> 机验收红格一）**：EDT-63/61/60 三景 image.item 色调采样在
> 分键修复（28840b6）已入包后仍恒 missing——定性注册面触发
> 面缺陷（真值押 UIKit 锚点细胞生命周期、同型 home.row 定
> 案先例），修：image.item 注册改由 ItemImageView 自身
> SwiftUI 生命周期驱动（onAppear 注册/源键 onChange 重注
> 册/onDisappear 注销 + 注册注销 Diag 行），键空间与判据不
> 变；行数不变（160），详 §4.15；构建期锁 verify [114] IF114；
> 复跑随下版装机（口径见报告）。
>
> 起因：用户 2026-11-27 指示——自检覆盖要及于**所有页面、模块、功能**，
> 不止标题胶囊一处。此前场景清单散在两处：plan_ui_selftest_driver.md §4
> （S1/S2/S3，视图层）与 plan_bridge_m3.md §2（10 景，语义层）。**本文件
> 是此后唯一的场景注册表**：两方案的机制设计（驱动步进引擎、场景引擎、
> 夹具卫生、能力门、证据分级）继续有效，但「测什么、归哪批」一律以本
> 矩阵为准，U2/U3 与 M3a–c 及后续扩展批从矩阵取项，不再各立清单。
> 与 M3 十景的逐条对账在 §5，两套矩阵不并存。

---

## 0. 结论先行

1. **全集共 157 行**（§4 逐行）：首页 23、编辑页 64（壳/标题/转场
   12 + 块与编辑语义 19 + 拖拽/双栏/浮层 18 + 媒体/卡片/解析链 15，
   含增补行）、图片页 8、设置族 16、启动/救援/OPS 15、桥 13、数据层
   与全局 14、横屏/宽屏形态 4。其中已覆盖 37 行（构建期/已落场景/
   桥工具可直判）、计划覆盖 12 行（U2/U3/M3b–c）、
   部分覆盖或功能已落而场景未建 14 行（跨块选区两期功能已落、
   构建期 [50]/[51] 锁、场景待立，自计划覆盖移入本档），**其余 94 行为缺口（含仅真机
   人工 9 行、非场景/待裁 3 行）**——缺口主要集中在编辑页回路余面
   （U4b 群）、首页/设置/图片页的 UI 层呈现与桥呈现小批。
   （初版 121 行口径：已覆盖 17、计划 16、在途 3、其余 85；本轮
   变化 = 三审计并入新行 33 + U4a/M3a 落地与两波修复回写。）
2. **扩展批**：U4 = 编辑器回路扩展（U4a 已落、U4b 撤销面已落、余项待行），U5 =
   首页/设置/图片页回路（约 9 个场景单元 + P4 首页几何探针）；
   审计续批 E1/E2/E5/E6、跨块选区两期、桥呈现小批等已逐行标注
   归属（§6 排批表与各行「批次」列）。M3a 已落、M3b–c 按原方案。
3. **分层裁定**：UI 驱动 85 行、桥层 28 行、双层 19 行、构建期
   12 行、仅真机人工 9 行、非场景/待裁 3 行（永久人工清单汇总 §7）。
   诚实边界照 U 方案 §6 旧规：真实触摸投递、识别器仲裁、键盘/光标/
   拼音、像素栅格化五面**永远不进场景层**，驱动绿不得升级表述。
4. **排批按真机翻车史排序**：拖拽（三轮战）→ 转场/新建 settle（两轮）
   → 标题（点不动 + 横排卡死两连）→ 几何留白（截图连报四次）→ 搜索
   （0.9.55 新报）→ 首页几何（同批新报）→ 其余按模块风险顺延。

---

## 1. 范围与方法

### 1.1 范围

- **在内**：原生 iOS App 全部页面与模块、MCP 桥（App/中继/连接器三
  方）、Rust core/storage 经原生可观测的行为面、OPS/救援/启动链。
- **不在内**：Rust Web（Dioxus）版的页面行为——它有自己的验证线
  （verify_rustweb.sh + box 全量 + Web 真机门禁），本矩阵只在数据层
  行引用其共用 core 的构建期覆盖，不重复登记 Web 页面行。

### 1.2 清单来源（逐项回源，不凭印象）

| 来源 | 供料 |
|---|---|
| MomentApp.swift 结构清单（实测 grep） | ListView / EditorView / EditorHeaderView / BlockRow / 各块视图（Image/Gallery/Video/Attachment/ImgText/Md 系）/ CardBlockView / MusicPillView / ImagePageView / SettingsView / BackupView / GesturesView / WeatherView / LanguageView / DiagView / DiagLogPage / ErrBadgeOverlay / SplashHostView 等页面与组件全集 |
| 源码字面（MomentApp.swift） | 块型全集：paragraph/heading/todo/quote/callout/codeBlock/mathBlock/divider/list/image/gallery/video/attachment/imgTextCard/imageTextRow/musicCard/linkCard/md；斜杠命令 20 个（SlashCmds：paragraph/todo/quote/callout/codeBlock/divider/bulletList/numberList/image/imgTextCard/imageTextRow/musicCard/link + 行内 bold/italic/strikethrough/code/highlight/mathInline + mathBlock） |
| MomentBridgeProtocol.swift `toolNames`（实测） | 桥清单 30 件（M1 11 + M2 11 + 在席 4 + uitest 4），manifestHash `c0c991a6…` |
| verify_ios.sh 组目（实测） | [1]–[29]（[27] 为 M3 预留、[30] 为首页在途批预留）：构建期已锁面逐组对应到行 |
| crates/ffi/src/lib.rs（实测） | FFI 23 个 pub fn（18 方法 + open/open_readonly + md 三件 + render_mathml + run_phase0_checks）；core/storage cargo 测试 67 个 |
| audit2 四线（home/editor/settings/image_misc）+ audit_detail 五线（home/editor_blocks/editor_layers/image_page/settings/diag_ops） | 逐功能点盘点与历史待修登记（E1–E10 等） |
| audit_search_weather.md / audit_native_diag_rescue.md / audit_scroll_report.md | 搜索匹配域 H18、诊断自救对齐面、编辑器滚动历史 |
| audit_landscape_wide.md（L-1…L-8/E-1/E-2/V-1…V-6）/ audit_home_other_deep.md（§8 候选 23 条）/ audit_editor_deep.md（F/M/m 全表 + 增补候选 14 条） | 2026-11-27 增补供料：宽屏形态、首页/图片/设置/启动/桥呈现深挖、编辑页转换与回路深挖（并入对账见 §4.12） |
| impl_batch_k.md（F1–F11）/ impl_weather_settings.md（S/I 14 项）/ impl_rescue_r1/r2r3（S1–S13） | 音乐图片线、天气设置、救援机制的功能点与已修账 |
| plan_ui_selftest_driver.md / plan_bridge_m3.md / impl_uitest_u0/u1.md | 已落与已计划场景、引擎与地基现状 |

---

## 2. 层与现状的定义

### 2.1 层（每行恰一主层）

| 层 | 含义 | 证据上限 |
|---|---|---|
| **UI** UI 驱动场景 | uitest_run 内置场景：经注册面调具名入口（与手指同一闭包）、读状态/量测/Diag | 状态机、呈现结构、布局几何、落盘 = proven；命中/仲裁/键盘呈现不在内 |
| **BR** 桥层场景 | scenarios_run 内置场景：组合工具内部实现与内部服务（M3 引擎） | 数据/持久化/状态迁移/留痕 = proven |
| **2L** 双层 | 同一功能点两层各验一半（注明分工），或桥景内嵌一次 uitest 子步（M3 §3.2 单向组合） | 各半按所属层 |
| **BK** 构建期 | cargo test / FFI 契约 / verify_ios.sh 断言在构建时锁死，不需要运行时场景 | 源码形态与纯逻辑 = proven（**不等于运行时行为**，凡运行时行为另有行） |
| **HM** 仅真机人工 | 结构性不可驱动或属系统面/外部面，永远归用户终判（§7 汇总） | 用户实报 + Diag 判读 |

注：BK 是本矩阵在 U/M3 两方案四层之外补的一层——FFI 契约、core 纯
逻辑、五语包完整性这类面已有构建期 proven 的既成覆盖，硬塞运行时
场景是浪费；但凡某行的**运行时行为**未被构建期覆盖，构建期只记进
「现状」，行本身仍按行为归 UI/BR/2L 层。

### 2.2 现状值域

- **已覆盖**：注明出处（场景 id / verify 组 / cargo / 桥工具可直判 BK
  判读——指助手用现有 30 件工具编排即可判读、未成内置场景）。
- **计划覆盖**：注明已定批（U2/U3/M3a–c 原方案内）。
- **在途**：修复批正在落码（首页两线），场景待修复落地后建。
- **缺口**：无任何自动覆盖，本矩阵新登记，归批见「批次」列。

### 2.3 证据分级

承 U 方案 §6 逐场景落格规矩：每行场景落地时在证据包 grades 里声明
上限（stateMachine / geometry / persistence / hitDelivery /
recognizer / keyboard / rasterization 等），报告引用不得升级。本矩
阵各行只标层与归属，不预支等级结论。

---

## 3. 共享引擎件（各批复用，不许重造）

| 共享件 | 出处/现状 | 复用方 |
|---|---|---|
| 异步作业信封（runId + 轮询 + 证据包四件套） | U1 已落（uitest）；M3 引擎向 U 对齐（M3 §1.3 合并规则） | 全部场景批 |
| 落定判据四类（Diag 行 / 状态两轮一致 / 布局两测差 ≤0.5pt / 转场信号），禁写死睡眠 | U 方案 §3.3，U1 已实装 | UI 全部；BR 的 waitDiag 同源 |
| waitDiag / waitDiagPair + Diag 时间窗抓取 | U1 已实装 | UI 全部；BR 引擎内直读 DiagLog 同解析 |
| 夹具登记集 + 双标记 + 卫生链（关编辑器→软删→立即真删→libraryHash 前后对账，不过全场降格） | U1 已建（UITestFixtureSweep 含孤儿只报不删） | UI 全部；BR 共用同一登记集（M3 §4.3，谁先谁建已定：U1 建、M3 复用） |
| 并发门五项 + 步边界漂移检测（aborted_user_active）+ 失败复原链六步 | U1 已实装 | UI 全部 |
| run 互斥锁（驱动/场景共用一把） | M3 §8.5 归属未定，U1 驱动核已持锁——**本矩阵裁定归 U 侧**，M3a 引擎引用不重造 | U/M3 |
| 在席注册表 + 桥导航通道（EditorSeatRegistry / BridgeNavigationChannel） | U0 已落 | UI 开篇步、BR 重开腿、在席四工具 |
| 几何探针 P1/P2/P3（+ 本矩阵新增 P4/P5，见 §6 U2/U5）与 BlockState 量测通道、Radius 派生式（断言写关系式不写死数） | U2 已落码（P1–P3 + P3 扩展 slash_panel + P5，2026-11-28）；P4 随 U5 已落码；face 通道扩为五字段（faceMinX/faceMinY/faceW/faceH/faceRadius） | UI 几何行 |
| 写安全底座 BridgeWriteSupport（写前快照/幂等/docHash 守卫/写后回读） | M2 已落 | BR 全部写景 |
| Diag 前缀族（LAUNCH/SMOKE/CREATE/TRANSITION/EDIT/DRAG/SCROLL/BRIDGE/UITEST/SCENARIO/RESCUE/OPS） | 各批已落 | 全部场景的 waitDiag 判据源 |
| 场景评审纪律（新场景逐个评审 scopes/夹具面/红线面 + 同步 CONNECTOR.md 目录） | U §8.4 / M3 §8.4 同口径 | U4/U5/M3 每景 |

---

## 4. 覆盖矩阵

### 4.1 首页（ListView；源：audit_detail_home、audit2_home、audit_detail_settings §I/J）

| # | 功能点 | 层 | 现状 | 批次 |
|---|---|---|---|---|
| HOM-01 | 页眉头像呈现与点按入口 | UI | 已落码（U5 本批：home.view 注册面 + home_surface_roundtrip 头像段——在位状态读 + 点按同体入口断言；实跑待 BRG-09 门） | U5 |
| HOM-02 | 滚动紧凑胶囊收合/展开状态机 | UI | 已落码（U5 本批：home_surface_roundtrip 紧凑段——compactP 与 HomeHeaderMath 单源派生一致性回读）；量测机制 HomeScrollProbe 直读滚动视图真值口径不变（0.9.58 回归批）；命中死区单列 HOM-21 | U5 |
| HOM-03 | 搜索胶囊：展开→输入→回车收键盘→胶囊自动回缩（用户 2026-11-27 实报障） | UI | 修复两轮：0.9.57 字段常驻真机未站住 → 0.9.58 回归批根治（量测换代 + 在席辞焦不变量，verify [30]）；场景已落码（U5 本批 home_search_cycle 头号景；实跑待 BRG-09 门） | U5（建景首跑） |
| HOM-04 | 搜索其余退出路径（取消/滑动收起/点进笔记）状态一致 | UI | 修复同 HOM-03 批（辞焦不变量已收口到在席单点）；场景已落码（U5 本批 home_search_cycle 退出路径段）；左滑/网格菜单动作不辞焦微分叉已除（批 6 AUD-A-07：四动作首行 resignSearch，verify HM65-5） | U5 |
| HOM-05 | 搜索匹配域（FTS：标题/正文/标签/卡片字段，H18 口径） | BR | 桥工具可直判（notes_search），未成景；短查询通配符口径已收口（AUD-A-02 FTS LIKE 转义 + ESCAPE 于 0.9.62 批 2 落地，通配符样本桥判可直测） | —（BK 按需；U5 在 HOM-03 景内抽样断言） |
| HOM-06 | 日期分组与排序、置顶序 | BR | 桥工具可直判（notes_list 回读） | —（BK 按需） |
| HOM-07 | 行卡封面派生（文档序首图、删除顺位/拖序跟随） | 2L | 已落码（U5 本批：home_list_actions 封面呈现段——图文行在位 + home.row 封面 tone 回读；取数腿桥判不变）；封面 URL 口径已对齐 Web（批 6 AUD-A-01：safeCoverURL 白名单单点、图文卡无 URL 路，verify HM65-1）；三分叉样本（url 形 imgTextCard 不派生 / 非白名单 URL 首图跳过下探 / 空串 url 后跟真图取真图）桥回读可判、待样本抽样；封面呈现管线两端同点（feat_home_b_tuning_coverimg：原生 ItemImageView→ImageLoader 同步探查既在位、Web CoverImg 并入 MEDIA_URL_CACHE，构建期 §36 锁 + probe_img_firstframe ④⑤ 行为格） | U5 |
| HOM-08 | 行卡摘要/标签取数口径 | BR | 桥工具可直判（内容口径 audit_detail_home §七） | —（BK 按需） |
| HOM-09 | 行菜单（置顶/删除）动作链 | UI | 已落码（U5 本批：home_list_actions——行菜单同体 togglePin 与删除入口断言） | U5 |
| HOM-10 | 滑动删除 + 8 秒撤销 toast 恢复链 | 2L | UI 腿已落码（U5 本批：home_list_actions 删除 toast 链——同体 softRemove→撤销条在位→点撤销恢复回读）；数据腿由 M3b delete_restore 覆盖工具路径 | U5（UI 腿）+ M3b（数据腿） |
| HOM-11 | 新建卡天气块呈现（双源状态/IP 兜底城名） | BR | 计划覆盖（刷新链 = M3 weather_settings_flow） | M3a（链）+ U5（呈现读抽样） |
| HOM-12 | 新建卡点按新建→转场开篇 | 2L | 计划覆盖（桥腿 = M3 create_transition 经导航通道） | M3b（桥腿）+ U5（UI 腿） |
| HOM-13 | 点开行→转场→编辑器在席 | UI | 地基已落（U0 通道，工具级可达）；场景已落码（U5 本批 home_surface_roundtrip 点开在席段） | U5 |
| HOM-14 | 空状态呈现 | UI | 已落码（U5 本批：home_surface_roundtrip 无命中空态段；全库空态不可由夹具制造、仅结构在位读，口径差登记 §4.13） | U5 |
| HOM-15 | 宽屏网格态布局几何 | UI | L-1 ≥1288 网格框序已修（宽屏批：内距收进 1240 框内、内容宽 1192 与页眉同轴）；P4 已落码（U5 本批 home_geometry 网格段——列数/列宽关系式出数，宽屏实跑待宽屏面） | U5（P4 扩展） |
| HOM-16 | 首页几何账：顶区占位/首卡距顶/卡间距/左右边距（用户实报「顶到顶」） | UI | 卡间距账已改锚 12（分隔行高 6、与行距合成 12；0.9.59 用户改定，verify F30-14 已锚 12，出处 fix_home_grid_landscape §五；旧记「22 改定 / 分隔行高 16」系账实差，批 6 回写更正）；探针已落码（U5 本批 P4 home_geometry：首卡距顶/卡间距/左右边距回数值关系式断言） | U5（P4 首页几何探针） |
| HOM-17 | 首页行卡/分组圆角派生回读 | UI | 构建期 [21] 锁派生式；运行时回读已落码（U5 本批：home.row 圆角令牌回读，复用 P5 技术） | U5（复用 U2 P5 技术） |
| HOM-18 | 搜索命中集新鲜度（编辑删词/改词返回后结果集即时重算） | BR | 命中集半边已收口（P3：touchMemos 单点漏斗 refreshSearchHitsIfStale，六写点与桥写同经、persist/编辑返回即重算；0.9.64 实跑 hits=0 实证——audit_home §2.1a 的原登记状态已被 P3 超越，本行回写更正）；0.9.64 实跑复合断言红在行半边（hits=0 正确、夹具行删后仍 present）——定案为行注册面缺陷（注册/注销挂 List 细胞实现/拆卸时机、帧永不清），已由 fix_home_row_registry 根治（呈现行集对账单点 syncRowRegistry + 注销连帧清 + 状态现查；景侧 fixture_row_present 改等发布、home_surface_roundtrip 首步自密封），待下版装机复跑两遍验收 | U5（home_search_cycle 扩展断言） |
| HOM-19 | 搜索 haystack 补扫抽样（items 下钻 text / meta data: 前缀 / meta 嵌套键三样本） | BR | 缺口（audit_home §2.1b 三处 walk 细差登记，收严与否待裁） | —（BK 按需，裁后并入 HOM-18 景） |
| HOM-20 | 折叠组全语义（阈值 >2、N=总数口径、展开键存储域、收起路径、搜索穿透） | 2L | 缺口（audit_home §2.3，原建议 HOM-06 子行、独立成行） | U5 |
| HOM-21 | 页眉命中死区（p∈[0.5,1) 头像/搜索/胶囊三件皆不可点） | UI | 已落码（批 6 AUD-A-04：阈值对齐 p<1 + ScrollOffsetSanitizer 命中门带 15→30 同值联动改判，verify F30-21 改锚 + HM65-2；场景回读随 home_surface_roundtrip 紧凑段） | U5 |
| HOM-22 | 网格呈现两残项（图文方卡折叠态展开药丸、组头 uppercase） | UI | 已落码可关（批 6：AUD-A-06 图文方卡展开药丸走 squareFoldPill 单点 + AUD-A-05 组头 .textCase(.uppercase)，verify HM65-3/HM65-4） | U5（呈现读抽样） |
| HOM-23 | 救援呈现面（只读横幅出现/出口唯一性、notice 置位/清除、在位时首组头合成距） | UI | 间距合成已裁已落（2026-11-28：动态适应单点规则——组头 top 经 HomeHeaderMath.firstGroupTopInset 按紧邻行 bottom 反推、四态间隔恒 28，verify [57] HG57 量测锁；fix_home_header_gap_adaptive.md）；横幅/notice 呈现面本身仍缺口 | U5（抽样，两态间隔真机量测并入） |
| HOM-24 | 首页线 B 呈现三项（标题族字重 650 / chip accent 文字色 / 搜索图标 18/20）+ 封面同管线直达 | UI/BK | 构建期已锁（feat_home_b_tuning_coverimg：verify [91] HB91 字重工厂单点/消费恰四 + chip 恒锁 + 图标专用喂点；Web 封面并入 MEDIA_URL_CACHE 归 §36 + probe_img_firstframe ④⑤）；装机目检格：标题字重观感、搜索图标大小、回列封面无空占位闪（与 EDT-62 重进格同窗抽判） | 本批（构建期）+ 装机格 |

### 4.2 编辑页 A：壳 / 标题 / 转场（EditorView、EditorHeaderView、MomentEditorTransition）

| # | 功能点 | 层 | 现状 | 批次 |
|---|---|---|---|---|
| EDT-01 | 打开转场时序（TRANSITION claim>anim、kb>claim） | UI | 缺口（打点在位、无场景） | U4 |
| EDT-02 | 新建 settle 分段对基线（CREATE settle 各段阈值） | BR | 计划覆盖（M3 create_transition；解析器 metrics_create_settle 随 M3a 补出，§5 裁定） | M3a（工具）/M3b（景） |
| EDT-03 | 返回收口（保存→列表回读一致） | 2L | 缺口；切后台 flush 已落（E4：经在席注册表 saveNow；标题草稿不连带 commit 为主线定案） | U4 |
| EDT-04 | 标题点按进入（竖排、短标题态） | UI | **已覆盖**（S1 步 2） | U1 ✓ |
| EDT-05 | 标题二次编辑（截断态再进入，会话 begin/end 成对） | UI | **已落 S1**；真机首跑两遍已执行（0.9.57）：两遍同点 step_failed 于步 3 回读——定性为标题提交经 600ms 防抖路、提交点未落库（产品缺陷），已根治（commitTitle 改同步 saveNow，0.9.58）；复跑两遍待 0.9.58 装后（BRG-09） | U1 ✓ |
| EDT-06 | 横排坞点按不卡死（坞态会话锁存，会话期零翻转） | UI | 构建期 [28] + 真机已判（0.9.55）；**已覆盖**（U4a compact 变体景已落） | U4a ✓ |
| EDT-07 | 标题落点映射 B-4（算式/记号先行/施加回读） | UI | 构建期已覆盖（纯函数 tree 真跑 19/19 + [26]）；驱动断言已落（U4a caret 扩展） | U4a ✓ |
| EDT-08 | 标题提交口径（trim/空回退/Enter 提交/Esc 还原） | UI | 部分（S1 验改值回读；Esc 还原路径未覆盖；标题 Esc 组字守卫缺失 m-01 随 E1） | U4 |
| EDT-09 | 完成胶囊（键盘态延展/点勾辞焦/抑制六格） | UI | 构建期 [29]；**已覆盖**（U4a done_capsule 景已落） | U4a ✓ |
| EDT-10 | 编辑器滚动健康（滚动状态机/SCROLL 行完整性；间歇卡顿历史多轮未终判，audit_scroll_report） | UI | 缺口 | U4（editor_scroll_health）+ 人工体感（§7） |
| EDT-11 | 整页落焦热区（点空白处落焦，E2 口径） | UI | 缺口 | U4 |
| EDT-12 | 在席四工具语义（open/get_state/focus_block/save_now） | BR | 工具已入册（U1）；助手 BK 可直判，未成景 | —（BK 按需；M3b 两景复用其腿） |
| EDT-62 | 标题胶囊居中设备量测（短标题展示/编辑两态 + 长标题截断对照 + 空占位：字段帧与字形块中心偏差数值） | UI | **已落码待装机首跑**（fix_title_center_short_text：探针 `title_geometry`（uitest_measure 第七件）+ 景 `title_center_geometry` 四格，短标题格带判别力守卫；量测为设备布局真读（caretRect/convert），占位墨迹经帧偏差 + 插入点 + 段落样式锁合成判读、像素栅格不在证据面）；2026-11-29 量法基线修正（fix_bridge_verify_followups，§4.14）：0.9.71 首跑占位格 2.7pt 恒偏定性量法漂移，p= 派生改 TextKit 字段字体基、T24-14 扩 ④ 锁，待 0.9.72 复跑 | U4a 扩展（0.9.66 装机后主线首跑） |

### 4.3 编辑页 B：块与编辑语义（BlockRow、BlockTextView、Md 系、SlashCmds）

| # | 功能点 | 层 | 现状 | 批次 |
|---|---|---|---|---|
| EDT-13 | 文本块输入→防抖落盘→回读一致 | 2L | 缺口（驱动 setText 仅标题面，块面未注册）；组字面单列 EDT-53 | U4（块面 setText 注册后） |
| EDT-14 | 撤销/重做回路（模型链 + 菜单项可用态） | UI | **已覆盖**（U4b undo_redo_roundtrip 景已落：以 E2 漏斗为被测面验爆发合并一撤整段/幻影去重/选区恢复 focus 回读/新编辑清重做尾/105 压栈钳制 100/漏斗单消费 + canUndo/canRedo 菜单可用态源值；Cmd+Z 与三指的物理投递归 §7 人工、单轨接线由构建期 [47] 锁，见 impl_uitest_u4b.md） | U4b ✓ + E2 |
| EDT-15 | 块拆分/合并语义（Enter 分块/Backspace 合并） | 2L | 构建期部分（core inline_editor cargo）；UI 链缺口；F-05 start 传递两处已落（E3）；F-08 原子前驱退格随 E1；M-06 代码块 Enter 已定案销账（Web 为块内换行、原生达标，零落码）；前向 Delete 块尾合并待回源定性（audit_editor 疑点） | U4（抽样并入 EDT-13 景） |
| EDT-16 | 待办勾选切换落盘 | UI | **已覆盖**（U4a block_type_matrix 景）；转换面 F-03/M-03/m-02 已单点化收口（E3） | U4a ✓ |
| EDT-17 | 块类型呈现矩阵（全块型在位/帧落定/未知类型降级形态） | UI | **已覆盖**（U4a block_type_matrix 景）；转换语义已单点化（E3：清字段/整表互换/逐行拆项/变体保留/MD 前缀剥离），落盘形态以原生真块型为正、Web 侧兼容已落且双侧语义表全等；未知块降级呈现已落（E4：类型标识 + 正文纯文本保全 + logOnce） | U4a ✓ |
| EDT-18 | 斜杠菜单全链（触发/过滤含拼音首字母/最近使用/键盘导航/选中执行） | UI | **已覆盖**（U4a slash 景已落）；残项：F-13 链接表单延迟剥离（EDT-56）、M-01 触发守卫集（随 E1）、m-03 URL 抑制口径（随 E6） | U4a ✓ |
| EDT-19 | 斜杠 20 命令逐个执行抽样（成块类型/行内标记） | UI | 部分覆盖（U4a 抽样块型命令两例；行内命令待 U4b 块面 setText 补）；m-04 图标 SF 近似为全表形态差（像素面归 §7） | U4（slash_menu_flow 扩展段） |
| EDT-20 | MD 失焦预览切换与结构（MdBlockView 呈现入层级） | UI | 缺口；MD 预览缓存陈旧已根治（invalidateMdCache 失效单点，0.9.58） | U4 |
| EDT-21 | MD 渲染项结构（标题/引用/代码/高亮 ==/行内公式，audit2 E5/E7 登记项） | UI | 构建期部分（core md cargo）；呈现结构缺口；L-8 宽屏残余已落（顶层宽屏 Code/Quote/Table 内距与单元格 min-width，宽屏批）；呈现面场景已落码（fix_math_render_chain：math_render_roundtrip——对照五态 + Done/回车/斜杠三路 × 迁移行序与公式终态，B25-11 普查已登记为二十六景；桥上实跑归 0.9.88 装机格，见 fix_math_render_chain.md） | U4 |
| EDT-22 | 公式块渲染（KaTeX→MathML） | BK | 构建期已覆盖（core render_mathml cargo + [11]）；像素呈现归人工 | —（像素 §7） |
| EDT-23 | 跨块方向键导航（audit2 E1，外接键盘场景） | HM | audit2 登记缺失、待定性；触摸面无此路径 | 人工保留（iPad/外接键盘另行终判） |
| EDT-53 | 组字面成组（组字期 didChange 守卫 / 结构操作拦截 / 提交后终态） | UI | 缺口（F-01 proven：marked 中间态可入模型、经防抖落盘并触发斜杠扫描；守卫随 E1 落码，组字过程本身归 §7 人工面） | E1（与 EDT-13 景组字段同验） |
| EDT-54 | 智能前缀转换（`# /## /### /> /[] /---` 输入触发） | UI | 缺口（F-02：Web apply_smart_prefix 原生零实现） | E1 |
| EDT-55 | 跨块选区（桥接层：一期全选动作面 + 跨块替换 + 守卫；二期 Shift+方向任意端点扩展 + 段内分段着色） | UI | 功能已落而场景未建：一期已落码（构建期 [50] X50-1..7 锁，见 impl_cross_block_selection_p1.md）；二期已落码（构建期 [51] X51-1..5 锁：stepChar/扩展决策/分段计算表驱动 + 扩展接线 + 分段着色 + 活动端跟踪，见 impl_cross_block_selection_p2.md）；场景 xsel_replace_roundtrip 待立（依赖一期报告 §六真机终判）；物理投递/像素面归 §7 人工；触摸跨块拖选缓做、Web 触摸端同无，不欠 parity | 跨块选区一期 ✓ / 二期 ✓（场景待立） |
| EDT-56 | 链接表单取消/Esc 回滚（斜杠 token 原样 + 回焦断言） | UI | 缺口（F-13：现行先剥 token 再开表单、取消即丢字；Web 提交时才剥） | E6（link_form_cancel_rollback 景） |
| EDT-57 | 空文档打开守卫（空 doc 篇打开可落焦、补空段） | BK | 构建期已覆盖（E4：空 doc 守卫 + emptyParagraphNode 工厂单点，verify [32]）；场景缺口 | U4b（抽样并入） |
| EDT-58 | 长文档量测基线（500/1000 块打开耗时与滚动帧基线） | UI | 量测已落（E4 census：EDIT open census 与 TRANSITION build 对读）；虚拟化护栏未立（阈值建议：1000 块 build ≳1000ms 或滚动掉帧成串再立项） | —（量测长期；护栏待立项） |
| EDT-59 | 斜杠命令 i18n 五语呈现（24 条命令标题/副标题换键） | UI | 缺口（M-07：zh-CN 字面量直写，非中文语言下恒中文） | I4（随编辑器全域换键） |
| EDT-61 | 链接编辑入口（既有行内链接再编辑） | — | **待裁**（双侧同缺的产品候选，裁定后决定是否立行落码） | 待裁 |

### 4.4 编辑页 C：拖拽 / 双栏 / 浮层

| # | 功能点 | 层 | 现状 | 批次 |
|---|---|---|---|---|
| EDT-24 | 拾起状态机（pickup→drag→drop，块序落盘回读） | UI | 已落码（U3 本批 drag_pickup_statemachine 景；实跑待 BRG-09 门） | U3 |
| EDT-25 | 拾起 cancel 复位（状态清零/滚动锁恢复） | UI | 已落码（U3 本批：cancel 复位段 + restore 步③拾起复位补实）；M-10 取消路径菜单残留（cardMenuBlockId/blockMenuBlockId 不清）随 E5 收口 | U3 + E5 |
| EDT-26 | 拖动态让位量与拾起菜单自动收起（>10 收菜单） | UI | 已落码（U3 本批：让位量经行面 rowDragOffset 回读、菜单 >10 自动收起断言） | U3 |
| EDT-27 | 拾起几何（玻璃框 = 面 ⊕4 同心、缩放口径） | UI | 已落码（U2 本批 P2 lift_gaps 探针 + face 通道；U3 景内自给拾起联动已接）；m-06 liftScale 按行盒取 dim 随 E5 改吃面量测 | U2/U3 + E5 |
| EDT-28 | 识别器仲裁（长按触发/全并行豁免/文本选区互斥） | HM | 结构性不可驱动（U 方案 §4.3 定案，三轮战故障全在此层） | 人工永久（§7）+ BRG 轨迹复核兜底 |
| EDT-29 | 真机拖拽轨迹归组复核（DRAG 全链行完整性） | BR | 已覆盖（M3a drag_trace_review 景已落；U3 本批 metrics_drag_trace 已出货、景与工具共用 BridgeDragTraceParser.collect 单一解析，§5 切换点兑现） | M3a/U3 |
| EDT-30 | 卡片菜单骑拾起呈现（菜单随拾起、项集） | UI | 已落码（U3 本批：景内 menuShown 状态读断言） | U3 |
| EDT-31 | 双栏开关/分界锚/重开保持 | UI | 缺口；L-2 栏间净距已对齐（宽屏批：independent 两栏各 +16 内侧 padding、分隔线随左栏右缘）；L-7 正文顶 padding 已改定 155（五处联动） | U4（columns_roundtrip） |
| EDT-32 | 双栏独立滚动/栏内混排/落盘不串栏 | 2L | 缺口；F-16 窄屏拖拽×休眠锚（落盘不按新序重写 layout 名单、宽屏重进成员归属分叉）随 E5 收口，本行断言集扩此面 | U4 + E5 |
| EDT-33 | 流式分栏切分（宽屏不跨栏口径） | UI | 缺口；M-09 flow 模式拖拽被无语义分界钳制随 E5 收口 | U4（columns_roundtrip 内）+ E5 |
| EDT-34 | ••• 菜单打开/关闭与项可用态（撤销置灰等） | UI | 注册面已落（U1 menuPanel 面）；场景缺口 | U4 |
| EDT-35 | 菜单面板高（contentH vs renderedH vs cap 三值） | UI | 已落码（U2 本批 P3 menu_panel 探针；实跑待行） | U2 |
| EDT-36 | 斜杠面板高（slashPanelH 同机制三值） | UI | 注册面已落（U4a editor.slashPanel）；探针三值已落码（U2 本批 P3 扩展 slash_panel 探针：contentH/renderedH 取 slashPanelH 实测回写、cap 取新登记 slashPanelMaxH 同点回写）；L-3 横屏上翻 maxH 下限 120 已落（宽屏批），横屏变体行 LND-02；M-08 锚改光标行随 E6 | U2（P3 扩展） |
| EDT-37 | 导出面板呈现 + 三格式导出触发（状态腿） | UI | 缺口（分享系统面归人工） | U4 |
| EDT-38 | 背景色底表（开/选色/落盘后呈现） | UI | 缺口；L-6 矮高 8 列变体已落（宽屏批，viewH<500 时色点网格 8 列 1 行） | U4 |
| EDT-39 | 块菜单/卡片菜单独立打开（非拾起路径的项集与动作） | UI | 缺口（拾起路径见 EDT-30）；右栏坐标系旁注：independent 右栏 ScrollView 未挂同名 coordinateSpace，右栏块斜杠/块菜单锚定错位风险 inferred、代码静态不可判，待真机探针量 panelTop 定性（audit_editor 域四） | U4 |
| EDT-40 | ErrBadge 错误徽章呈现/展开信息量（K F5） | UI | 缺口（构建期 [22] 部分） | U4（抽样） |
| EDT-60 | 浮层互斥残项（选图 sheet 在位时斜杠状态清理） | UI | 缺口（m-05：系统 sheet 弹出时 slashBlockId 不清、关后斜杠面板仍在） | E6 |

### 4.5 编辑页 D：媒体 / 卡片 / 解析链

| # | 功能点 | 层 | 现状 | 批次 |
|---|---|---|---|---|
| EDT-41 | 粘贴 URL 成卡（音乐/链接解析链 handler 路径） | 2L | 缺口；成功解析依赖外部源站（结论 inferred），error 卡路径可确定性验；M-02 粘贴成卡块型守卫随 E1（codeBlock 内疑走成卡判定） | U4（music_link_parse：error 路径必验 + 成功路径抽样） |
| EDT-42 | 音乐卡 error 形态/空态/input 态（K F7/F8） | UI | 构建期 [22] 部分；场景缺口 | U4 |
| EDT-43 | 音乐胶囊状态（解析中/失败/成卡） | UI | 缺口 | U4 |
| EDT-44 | 选图插入成块（PHPicker 之后回落） | 2L | 系统选择器内操作归人工；成块断言缺口 | U4（成块腿）+ 人工（选择器内） |
| EDT-45 | 粘贴图片成块（E17） | UI | 缺口 | U4 |
| EDT-46 | gallery 增删/排序编辑（CardEditSheets） | UI | 功能已落（媒体增强批：删项 applyGalleryRemove + 排序 applyGalleryMove，均模型单点可撤销，0.9.58）；场景缺口 | U4 |
| EDT-47 | 图文卡编辑底表（保存提交制，audit2 E10） | UI | 缺口 | U4 |
| EDT-48 | 附件添加（文件导入 + 真实文件名登记） | 2L | 构建期契约已锁（attachment_names，0.9.36）；场景缺口 | U4 |
| EDT-49 | 附件行打开分流（图片→图片页/文件→分享/非图不误入） | UI | 缺口（历史 diagnose_attachment_open 实证类）；图片页入口全集五置位点对清单断言并入 IMG-01 | U4（分流状态腿）+ 人工（分享面） |
| EDT-50 | 视频块呈现/播放器打开 | HM | 视频插入路径已落（媒体增强批：addVideoBlock 单点 + 附件路 UTType.movie 分流，0.9.58）；结构读可抽样，播放体感归人工 | 人工主（U4 结构抽样可选） |
| EDT-51 | 反向链接呈现 + 点按打开目标篇 | UI | 缺口 | U4（backlink_open） |
| EDT-52 | 编辑页头像点按功能（红线：有实际功能不得误伤） | UI | 缺口 | U4 |
| EDT-60 | 斜杠建空图片块→塞图不重进呈现（replaceImage 后键控重载当场出图） | UI | **已覆盖**（场景 image_block_seated_load 已落，fix_image_card_load 批；构建期 [55] 锁机制面） | 本批 ✓ |
| EDT-61 | gallery 删首项/换图后图随项完整性（逐瓦 fid↔图对应、存量不串件） | UI | **已覆盖**（场景 gallery_items_follow 已落，同批） | 本批 ✓ |
| EDT-63 | gallery 有图态追加（1 项 → 经选图 sheet 消费同路追加 2 项 → 尾附序/新瓦出图/落盘回读/重进仍在 + 摘/加/落盘/重进四点全文档块清单逐值对账） | UI | **已落码待装机首跑**（场景 gallery_add_append，fix_native_gallery_batch 落码、fix_gallery_skeleton_spawn 扩块清单对账；追加入口呈现与点按投递不在场景证据面——入口接线由 verify [77] GA77 源码锁、点按归真机终判 §7）；2026-11-29 装机首跑 step4 全 none 定性注册面地标共键（fix_bridge_verify_followups，§4.14：image.item 按域分键、verify [87] BF87-1 锁），待 0.9.72 复跑 | 本批 ✓ |
| EDT-64 | 编辑态选图换面观感（逐卡型加图/换图：单图块空图加图与换图、画廊操作条多选加图逐张上屏、画廊瓦换图、图文卡/图文行图区加图与换图、附件单图加图——全程无闪白、无高度跳、换面交叉淡化顺滑） | HM | 机制已落码（fix_card_edit_image_transitions：loader 保留 + 写入预热 + 缓存直达 + AnimImageView 交叉淡化 + 三面几何动画，verify [83] IX83-1..5 源码锁）；观感为真机终判、本机/场景证据不冒充 | 真机终判（0.9.70 装机格） |
| EDT-65 | 图区点按矩阵（六面——单图块/画廊瓦/画廊空瓦/画廊操作条/图文卡图区/图文行图区/附件单图面——× 状态空/成图/失败 × 语境常态/卡编辑态：分流逐格达统一门禁语义——卡编辑态选/换图、非卡编辑态有源进图片页、无源恒惰性（全图面统一、绝不开选图器；图块常态直达选图器的旧例外已于 fix_image_edit_gate_uniform 收口、image_empty_normal 腿改判 none）；加载态与失败同容器同声明、由结构锁覆盖） | UI | **已落码待装机首跑**（场景 image_area_tap_matrix 24 腿，fix_image_area_tap_matrix 落码、fix_image_edit_gate_uniform 改判一腿；命中形与分流单点由 verify [85] TM85 源码锁——面根 imageFaceHit 恰 7 调用 + 分支自带手势零残留 + 分流纯函数单点 + 门禁体形/文案统一锁；驱动经 blockRow 动作与手指同调分流入口、命中投递不在场景证据面，逐格真实 tap 归 §7 装机格终判） | 本批 ✓ |
| EDT-62 | 含本地图备忘重进首帧（冷进预热 → 关篇 → 重进：图块/图文卡出图经解码缓存同步直达、无骨架闪；扩相：整表逐出内存解码缓存后重进——派生图磁盘层逐 fid IMG disk hit 供图、tone 不串） | UI | **已落码待装机首跑**（场景 image_reentry_cache_direct，fix_image_card_skeleton_flash；机制面 = 注册面 viaCache 键 + tone 身份、构建期 [84] SF84 锁管线（本线自带号 [82] SF82，0.9.70 合并改号）；首帧像素可见帧数不在场景证据面，归装机格真机终判 §7；扩相 2026-11-29 fix_editor_image_face_refactor：同景增 evict + diskReentry 两步、断言 thumbs_on_disk / memory_evicted / disk_reentry_images_ready / disk_hit_block / disk_hit_itc / disk_reentry_tones，构建期 [124] IT124 锁派生层机制；行数不变）；Web 侧同行为格 = probe_img_firstframe ①–⑤（④⑤ 封面格随 feat_home_b_tuning_coverimg 增设：回列封面空占位零插入 + 封面 img 带 src 直达，构建期 §36 锁） | 本批 ✓ |
| EDT-67 | 卡骨架/占位面取色（单图块空态面、图文卡图区占位、图文行图区、画廊空瓦 ×2、画廊操作条、链接卡封面衬底与骨架封面、视频加载/失败面、附件单图占位、首页方卡/行卡封面加载面：逐面采样与所在卡面同值、深浅两态同跟随、无灰/蓝灰 patch 残留；**同篇四卡同屏互等格**：同一备忘内单图块空态/图文卡/图文行/画廊四卡同屏并置、逐面取色互等（差值 ≤ 采样容差）、任一面透出页底色即红——fix_image_card_face_delta 补登记，起因 = 单图块空态面初版未入普查独走玻璃合成、同篇目检色差实报） | HM | 机制已落码（fix_card_skeleton_face_color：供色单点由 verify [89] SK89 源码锁 + Web §33 同锁，负对照恰红已验；单图块空态面经 fix_image_card_face_delta 改判实色并补入 SK89-7 / S23-7 / Web §33 第八面）；像素同值为真机终判——桥截图采样逐面比对卡面（编辑器面比 contentBg 实色、首页面比玻璃合成），本机/场景证据不冒充 | 真机终判（0.9.72 装机格；同屏互等格随 0.9.73 装机格） |
| EDT-68 | 复合卡图/文接缝分割线目检（图文卡空态图区底缘横线、图文行无图态图半右缘竖线、链接/音乐卡封面占位态底缘线、音乐骨架封面底缘线：无图态恒可见、成图后线消失以图边为界；Web 同四面同式） | HM | 机制已落码（fix_card_zone_divider：原生 verify [90] DV90 源码锁 + Web §34 同锁、负对照恰红已验）；线可见性为真机终判——与 EDT-67 同窗桥截图目检（空态卡逐面看线、加图后复看无线），本机不冒充 | 真机终判（0.9.73 装机格） |

---

### 4.6 图片页（ImagePageView；源：audit_detail_image_page、audit2_image_misc §1）

| # | 功能点 | 层 | 现状 | 批次 |
|---|---|---|---|---|
| IMG-01 | 打开路径全集（图块/gallery 项/图片附件整幅/附件文件行分流/图文卡图区五置位点对定案清单） | UI | 已落码（U5 本批 image_page_open：gallery 项入口为运行腿主验——瓦面无注册动作、景内以与点按逐字同式的 imageTarget 赋值开页；图块入口同 imageTarget 链，其置位点对定案清单为构建期口径、不作运行级同路断言表述）；五置位点已对定案清单核毕（图文卡图区为用户裁定定案增强，audit_editor M-11）；SVG 死路单列 IMG-07。**2026-11-28 fix_image_tap_regression 改判**：0.9.65 真机实证图块点按不达——批 3（d272e80）换 AnimImageView 被动承载切断图块命中体（余四面或有 contentShape 或有 GeometryReader 满框故独存）；五置位点已收口路由单点 `presentImagePage`（置位点普查归 verify [70] TP70-1），图块命中形同批补齐（TP70-2）、不可开集负空间锁（TP70-3）；运行腿扩为两景——image_page_open（gallery 腿改经单点）+ 新增 image_page_open_cards（图块 fid 形/URL 形 + 图文卡图区三腿、夹具 .mediaOpen、经单点与点按同体）；命中投递恒不在场景证据面，由 [70] 源码锁 + 真机真实 tap 终判（§7 命中类口径） | U5（image_page_open / image_page_open_cards） |
| IMG-02 | 标题 = 真实文件名（清单优先、超 12 字截断单行不折行） | UI | 构建期部分（0.9.36 契约）；呈现断言已落码（U5 本批：image_page_open 标题段——image.view title 状态读）；回退/失败文案入包单列 IMG-08 | U5 |
| IMG-03 | 整图 contain 适配几何（大图缩小/小图不放大/居中） | UI | 可用区公式已对齐 Web（宽屏批 L-4：availH = 全高 −126 −40 −safeBottom）；探针量测已落码（U5 本批：image.view 适配几何状态读——图帧 ⊆ 可用区关系式断言） | U5 |
| IMG-04 | 手动缩放（双击/捏合，只手动触发） | HM | 状态可读、手势跟手归人工；L-5 旋转后缩放钳回 base 已落（宽屏批），旋转后实态随本行真机复验 | 人工永久（U5 附带状态读） |
| IMG-05 | GIF 逐帧播放 | HM | 播放观感归人工；结构在位可读；观察项：非 GIF 动图帧时长一律 0.1s 兜底、APNG 在 ImageIO 下逐帧支持 unknown（audit_home §3.2） | 人工主 |
| IMG-06 | 返回恢复编辑状态（go_back 恢复焦点/滚动） | UI | 已落码（U5 本批：image_page_open 返回段——关页后编辑器在席与状态未清断言）；恢复深度（焦点/光标/滚动是否原样恢复）恒归人工（§7）——机制只能证状态未被清、不能证焦点被恢复 | U5 |
| IMG-07 | SVG 附件进图片页解码死路（按格式分流断言） | UI | 缺口（audit_home P2-7：判图扩展集含 svg、decodeImage 无 SVG 光栅解码恒落加载失败且原分享路被截断；分流回分享路或 WKWebView 光栅化二选一待落） | 图片小批 |
| IMG-08 | 图片页回退/失败文案语言包覆盖（无名图回退三处 + 加载失败文案） | BK | 缺口（三处硬编码「图片」未引既有键 imgpage.untitled、失败文案无对应键；构建期 grep 可锁） | i18n 收尾批 |

### 4.7 设置族（SettingsView/BackupView/GesturesView/WeatherView/LanguageView/DiagView；源：audit_detail_settings、audit2_settings）

| # | 功能点 | 层 | 现状 | 批次 |
|---|---|---|---|---|
| SET-01 | 主设置分组结构呈现（audit2 §1.3 目标分组） | UI | 已落码（U5 本批：settings.view 注册面 + settings_surface_roundtrip 分组段）；宽屏收窄已落（E-1：settingsContentFrame 单源 720 居中，宽屏批） | U5 |
| SET-02 | 天气分组：双 key 状态/来源回读（绝不回值） | BR | **已覆盖**（桥 settings_get 直判 + M3a weather_settings_flow 景已落） | M3a ✓ |
| SET-03 | 天气自填 key 保存/清除（设置页 UI 路径） | UI | 已落码（U5 本批：settings_surface_roundtrip 天气 UI 段——settings.weather 面同体保存/清除；桥侧 clear_weather_key 工具级已验） | U5 |
| SET-04 | 天气二级页逐字段保存（WeatherView，0.9.51 待终判项） | UI | 已落码（U5 本批：同 SET-03 景二级页字段段） | U5 |
| SET-05 | 诊断自动清理开关（diagAutodel） | 2L | 桥工具可直判（settings_set_toggle）；UI 入口腿已落码（U5 本批：settings_surface_roundtrip 开关段） | U5（UI 腿） |
| SET-06 | 桥配对区呈现（连接状态/scopes/最近调用） | UI | 已落码（U5 本批：settings_surface_roundtrip 桥区结构读段）；最近调用一卡式已落码（refactor_bridge_calls_one_card：整卡包全部记录 + 卡内裸行平铺 + 与诊断页当天日志卡同式内滚（普通 ScrollView + LazyVStack + 高上限令牌），verify [82] BC82 改判锁），装机目检格：全部记录同处一卡、卡内行无独立面、多条时卡内滚至上限封顶、底部无实心栏、空态「暂无调用」在卡内居中（BC82-3 锁）；退役补记：独立小卡式（fix_bridge_recent_calls_cards）与限高量测三态几何腿（fix_bridge_calls_safearea 桥调用布局步）已随一卡式整体退役——三态腿系量测构造专属、构造退役后无所验，verify [88] CS88 改判退役零残留锁 | U5（抽样） |
| SET-07 | 备份导出 ZIP（生成 + 清单回读） | 2L | 桥快照链已验同源 exportBackup；UI 状态腿已落码（U5 本批：备份页入口/导出行在位状态读；分享面归人工）；注记：导出 toast 锚在生成成功而非分享完成（与 Web 同义不同真，audit_home §4.8 P3 登记） | U5（状态腿） |
| SET-08 | 备份导入 ZIP（校验→整库替换→计数对账） | BK | 构建期已覆盖（core backup validate/import cargo）；导入需系统文件选择器，运行面归人工 | —（人工配合，§7） |
| SET-09 | 语言页五语切换呈现 | 2L | 桥腿已覆盖（M3a language_roundtrip 已落）；UI 呈现腿已落码（U5 本批：settings_surface_roundtrip 语言段） | M3a（桥腿）+ U5（UI 腿） |
| SET-10 | 手势速览页呈现 | UI | 已落码（U5 本批：settings_surface_roundtrip 手势页结构读抽样） | U5（抽样） |
| SET-11 | 诊断页（列表/导出/自动清理执行） | UI | 状态腿已落码（U5 本批：诊断页列表/开关在位读；导出分享面归人工）；历史归档日期卡目检格（feat_diag_archive_date_cards）：一行一卡纵列、右计数与点入当日明细条数一致、大数紧缩 x.xk 呈现——verify [81] DC81/§26 源码锁已守，呈现终判归装机目检 | U5（状态腿）+ 人工（归档卡目检） |
| SET-12 | 日志视窗页（滚动/呈现） | UI | 已落码（U5 本批：settings_surface_roundtrip 日志页结构读抽样） | U5（抽样） |
| SET-13 | 文字大小实效（Dynamic Type 覆盖面回读：默认档 pt 对账 + 大档缩放抽样） | UI | 构建期已覆盖（真跟随全量实装，verify [36] 锁：固定字号仅余 2 处缩放基准白名单、标题三件套同源化——audit_editor 标题字号耦合登记随之销账）；运行时抽样并入 GLB-04 | U5（抽样） |
| SET-14 | 天气 key 改/清后换源刷新（返回首页天气块即时刷新断言） | 2L | 缺口（audit_home §4.7：commit/clear 只删缓存、生效依赖 ListView onAppear 重入，代码不能证；修复提案 commit 后直调 refresh） | 天气小批 + U5 |
| SET-15 | 语言刷新面残项（桥远程切语言时编辑器文案刷新、followSystem 运行中系统语言变更重解析） | UI | 缺口（audit_home §4.5：EditorView/ImagePageView 未观察 LangStore；系统语言变更无监听重解析） | i18n 收尾批 |
| SET-16 | 导入边沿回读（commit 成功但 stats 解析失败的回执口径、stagedStats 死字段） | BK | 缺口（audit_home §4.8：边沿误报「导入失败（现有数据未动）」而数据已换，inferred；stagedStats 只写不读、构建期可查） | 备份小批 |
| SET-17 | 诊断页/日志视窗页宽屏收窄（AUD-C-02，用户 2026-11-28 裁定纳入） | BK | **已覆盖**（0.9.63 落码：DiagView 改调 settingsContentFrame 同框、DiagLogPage 终端卡共用 wideNarrowClamp 收窄钳单点；verify [56] DG56-1..3 锁钳单点/两页接入/视窗页安全区底距守卫，W18-8 普查同步改判；fix_diag_pages_narrow.md）。宽屏呈现终判归真机（iPad/横屏抽样，§7 同族） | —（BK 判读） |

### 4.8 启动 / 救援 / OPS（MomentLaunch/MomentOps/MomentRescue；源：impl_rescue_r1/r2r3、audit_detail_diag_ops）

| # | 功能点 | 层 | 现状 | 批次 |
|---|---|---|---|---|
| LCH-01 | 冷启健康（SMOKE/LAUNCH 行、首帧/数据分段） | BR | 桥工具可直判（diag_tail/app_state），历版发版已在做——**固化为发版清单项** | —（发版清单） |
| LCH-02 | 上次异常收尾检出（哨兵：停在编辑页/疑似强杀） | BR | 构建期 [13]（R13-13..15 锁锚定/墓碑/兜底）；运行判读已实证（0.9.55 卡死会话即由此检出）；现行口径（LCH-02 根治批，fix_launch_verdict_lch02.md）：streak 同一步锚定计数——同一步连续死亡 ≥2 才进安全模式，跨步散射外部终止换锚重计、不合并；加载中挂起留墓碑（suspendedStep）只留痕不计数；残余不可分面：同一步内强杀/jetsam/真崩溃代码上不可分（iOS 无退出原因 API，平台事实），呈现销账点 = 救援页 streak 锚步行 + LAUNCH 行尾注记，终判归真机 Diag 抽样（§7 同族） | —（BK 判读，配合人工强杀） |
| LCH-03 | 安全模式进入 + 受限集逐个可用/其余拒 | BR | **已落**（M3c safe_mode_drill 落码 2026-11-29，feat_bridge_m3c.md；安全模式内腿为助手侧编排，§5 对账）；受限集 M3c 起 9 件（rescue_open_readonly 入集） | M3c ✓（运行验收随下版装机） |
| LCH-04 | 救援页动作（导出诊断/修复启动/清缓存入口） | HM | try_normal 已桥化（M2）；手动救援入口已落（救援完整性批：Diag 页 enterRescueManually、source=manual，BootMode 注记已补 watchdog/manual）；救援页宽屏收窄已落（E-2：720 居中 / WatchdogBar 600）；救援页 UI 操作归人工 + 桥判读留痕 | 人工主 |
| LCH-05 | 只读打开（R2）态下各面只读口径 | 2L | 构建期 [19]；只读态编辑入口已禁用（审计裁定②：openMemo/createAndOpen 双漏斗 readonlyEntryBlocked 守卫，0.9.58）；只读期桥分发回码一致化单列 LCH-13；工具腿 rescue_open_readonly 已落（M3c，安全模式内可调、入受限集）；景内只读腿仍条件项——退出只读唯一路径是正常启动、景内自收口会翻转 bootMode 语义，收口口径未定（feat_bridge_m3c.md 留账） | M3c（条件，工具腿已落） |
| LCH-06 | 清除可再生缓存（R3 S7，清前/清后字节回读） | BR | 清缓存与只读副本互斥已落（救援完整性批：清缓存跳过只读副本目录）；**已转正落码**（M3c 2026-11-29：工具 rescue_clear_caches + 场景 cache_clear_drill 同批，feat_bridge_m3c.md） | M3c ✓（运行验收随下版装机） |
| LCH-07 | OPS 双源拉取/合并/bootApplied 收敛 | BR | **已覆盖**（M3a ops_convergence 景已落，跨重启挂起续跑）；生效口径双轨表述与 effectiveScope 回读单列 LCH-14 | M3a ✓ |
| LCH-08 | OPS 源头发布（改源→回桥确认链） | — | **非场景**：助手侧 runbook（M3 §3.2 例外一），**已入 CONNECTOR.md**（M3c 2026-11-29，「OPS source publishing runbook」节）；注记：sanitize 不校验 disableSteps 步名合法性（guard 精确匹配、惰性无害），合法性由 ops_validate 事后报——runbook 内已明示此步不可省 | M3c ✓（文档） |
| LCH-09 | 启动看门狗 12s / 快照环留痕 | BR | 构建期 [19] + 救援完整性批（arm 前移 Library.init 末尾、脱离 ListView.onAppear 依赖，R13 组锚）；桥工具可直判留痕；注记：12s 阈值不随库量缩放、误伤仅呈现层，enterRescue 前 load 在途标记（inFlight=）为登记候选未落 | —（BK 按需） |
| LCH-10 | Diag guard 真隔离（初始化环防回归） | BK | 构建期已覆盖（[12]） | — |
| LCH-11 | 冷启失败路径 SMOKE 行在位（发版清单按 SMOKE 检索不漏计失败冷启） | BK | 构建期已覆盖（救援完整性批：`SMOKE 冷启失败` 行与成功行同前缀同格式，verify R13-12；首帧双口径注记同批落） | —（发版清单） |
| LCH-12 | 哨兵写串行化 + streak 虚增收口 | BK | 构建期已覆盖（救援完整性批：NSLock 串行收敛 8 个 RMW 写点；streak 虚增以 LaunchStep「场景·救援」推进收口，verify R13-10） | — |
| LCH-13 | 只读期桥分发回码一致化（isReadOnly 时 dataWriteTools 直回 readonly 错误码，与门面双层一致） | BR | 机制已落（MomentBridgeTools.swift 分发层 :224/:254 直回 read_only_mode、:1382 同码收口，批 6 回源核实）；未成内置场景、桥可直判 | 桥呈现小批 |
| LCH-14 | OPS 生效口径双轨收口（S13 表述修订 + ops_refresh 回 effectiveScope + ops_validate unguardable 步名区分） | BR | 主项已落（MomentBridgeOps.swift：ops_refresh/ops_get_effective 回 effectiveScope :74-75/:92-93；ops_validate 以 guardableOpsSteps :184 与差集区分可守/不可守步名 :199，批 6 回源核实）；S13 表述面按原登记余项 | 桥呈现小批（表述/回读面） |
| LCH-15 | 安全模式状态区布防 reason 呈现（src=bridge 时附读审计 reason 一行） | UI | 缺口（audit_home §5.5a：被远程布防进安全模式时用户不知为何，reason 仅存审计文件与 rescue_status） | 桥呈现小批 |

### 4.9 桥（MomentBridge* + 中继 + 连接器；源：impl_bridge_m1/m2、impl_uitest_u0/u1）

| # | 功能点 | 层 | 现状 | 批次 |
|---|---|---|---|---|
| BRG-01 | 配对流（新配对/重配对/解除，配对收敛五断点） | HM | 根治已落（0.9.52）；配对动作本身须用户在 App 内完成，桥侧判读状态 | 人工主（桥判读兜底） |
| BRG-02 | 错房钥匙三联征识别（list 过 + app_offline + App 显示已连接） | BR | 桥工具可直判，已实证处置流程 | —（BK 按需） |
| BRG-03 | scopes 双层门（write 未授拒、ops 放行、执行前拦截） | BR | 构建期 [16] + M2 上线实测；每版抽样 BK | —（发版抽样） |
| BRG-04 | 两段提交全链（令牌绑定/60s 过期/异参拒绝） | BR | 构建期 [16]；运行级全链判读缺口 | M3b（永删段景内继承验） |
| BRG-05 | 写安全底座（快照先行/幂等回放/docHash 守卫/写后回读） | BR | 构建期 [16]；运行级由 M3b 两景验 | M3b |
| BRG-06 | manifestHash 三方对账（App/中继/连接器逐名一致） | BR | 桥工具可直判（bridge_status），0.9.54/55 已实证——**固化为发版清单项** | —（发版清单） |
| BRG-07 | 安全模式受限分发（集外一律 safe_mode_limited） | BR | 构建期 [16]；运行级随 LCH-03 景验；受限集 M3c 起 9 件（rescue_open_readonly 入集，B16-14 改判） | M3c ✓（落码） |
| BRG-08 | 在席守卫三处（删块/移块/软删，在席即拒不分脏净） | BR | 构建期 [25]；运行判读缺口 | M3b（两景内顺带）+ BK 抽样 |
| BRG-09 | uitest 作业面自检（并发门/漂移检测/复原链/卫生对账本身可信） | UI | 落码 + [25]；运行级验收已执行（0.9.57 真机 S1 两遍）：两遍同点 step_failed 定性为产品缺陷（EDT-05）已根治，**复跑两遍待 0.9.58 装后**（U2 开工门） | U1 验收（复跑待行） |
| BRG-10 | scenarios 引擎自检（journal 落盘/跨重启续跑/run 互斥） | BR | **已覆盖**（M3a 引擎已落：journal 落盘/跨重启续跑/互斥锁，verify [27]；清单 31→35 件） | M3a ✓ |
| BRG-11 | 配对呈现面（二维码/待配对过期时刻/吊销回执可见性） | 2L | 二维码已落（配对二维码批：待配对分支 148pt 码图 + 有效期行，0.9.58；真扫终判归人工）；吊销回执已落（MomentBridgeSettings.swift：revokeOutcomeKey 文案映射 :76-85、吊销回执行 :442-448，批 6 回源核实）；中继房间残留不可见一项仍按原登记 | 桥呈现小批（吊销回执） |
| BRG-12 | scopes 呈现口径（空集不误显「只读」、write 未授负向呈现） | UI | 已落（MomentBridgeSettings.swift：空集显 bridge.scopes_none :407、未授负向行 bridge.scopes_ungranted :417，批 6 回源核实） | 桥呈现小批 |
| BRG-13 | backoff reason 上屏（状态行下次级文案呈现最近迁移 reason） | UI | 已落（MomentBridgeSettings.swift：状态行下以 bridge.stateReasonKey 次级行呈现最近迁移 reason :287-295，批 6 回源核实） | 桥呈现小批 |

### 4.10 数据层与全局（crates core/storage/ffi、i18n、圆角、动效）

| # | 功能点 | 层 | 现状 | 批次 |
|---|---|---|---|---|
| DAT-01 | FFI 契约 23 项 + UniFFI checksum 双向核对 | BK | 构建期已覆盖（[3]/[6] + 契约测试） | — |
| DAT-02 | core 模型/迁移归一/种子形态（cargo 67 测试） | BK | 构建期已覆盖 | — |
| DAT-03 | FTS5 trigram CJK 搜索（storage） | BK | 构建期已覆盖；桥侧回读见 HOM-05 | — |
| DAT-04 | 备份 ZIP 往返无损（validate-then-swap 单事务） | 2L | 构建期已覆盖（core backup cargo）；运行级恢复演练 M3b | M3b（运行腿） |
| DAT-05 | libraryHash 对账口径（卫生链真源） | BR | 已覆盖（U1/M2 各场景共用）。**2026-11-28 规范域收口**（fix_snapshot_restore_domains.md）：哈希域定为可恢复活库域（与 export 收录域恒等，待删项/坏行不入域，storage `Store::library_hash` 单点），铸快照清单/恢复 verify/桥读数三方同源；待删窗铸快照回归格 = 运行腿新景 `snapshot_pending_window_restore`（已落码，武装门与 drill 同集；构建期腿 = storage 域测试三条），装机实跑随 0.9.67 桥自办 | 快照线缺陷二（已落码） |
| DAT-07 | 快照 zip 收录域与计数面（四方同源） | BR | 已覆盖（本批新增）。**2026-11-28 计数面收口**（fix_snapshot_zip_domain.md）：0.9.67 桥自办 drill 步 5 实证——规范域实为四方（清单/verify/zip/计数），计数旧出应用镜像与 zip 的 DB 面分叉（7 vs 8）；根治 = 清单 memoCount 恒由回读自产 zip 的 validate 统计测得（storage 导出域经探针实证本已剔除已删态行、不复活）。回归格 = 运行腿新景 `snapshot_deleted_rows_restore`（三夹具存活/软删窗内/窗口过期真删 → 铸快照三面对账 → 恢复不复活，武装门与 drill 同集；构建期腿 = storage zip 域测试三条 + SR75-3/5/6 结构锁），装机实跑随下版桥自办 | 快照线计数面（已落码） |
| DAT-06 | SQLite 观察期冷启对账（≥14 天且 ≥30 次冷启全等） | BR | 进行中（Diag BK 长期判读） | —（长期） |
| GLB-01 | 五语包完整性（I1–I3） | BK | 构建期已覆盖（[9]） | — |
| GLB-02 | 编辑器 i18n 换键（I4）后全域文案呈现 | UI | 前置未落（I4 本体在队列）；换键后需一轮呈现抽样 | I4 落地后并入 U5 扩展 |
| GLB-03 | 语言切换即时生效（全页文案随切随换） | 2L | 分散在 SET-09 两腿 | M3a + U5 |
| GLB-04 | Dynamic Type 缩放下关键面布局不破 | UI | 构建期已覆盖（DT 真跟随全量实装 + 布局韧性批，verify [36] 两极/白名单锁，0.9.58）；探针抽样已落码（U5 本批：settings_surface_roundtrip DT 段——现档类目回读 + 关键面帧关系读；档位切换本身不可驱动、抽样以现档为界，口径登记 §4.13）；覆盖面回读单列 SET-13 | U5（抽样） |
| GLB-05 | 根背景同源/深色呈现 | HM | 令牌构建期在位；观感归人工 | 人工 |
| GLB-06 | 圆角体系运行时回读（半径单源/同心派生/复合卡内角直角构造） | UI | 构建期 [21][23] 锁派生与构造；运行时回读已落码（U2 本批 P5 radius_derivation：令牌表直读 + 逐块 faceRadius 派生回读；复合卡子面角位以调用点半径常量回读，内角像素归人工） | U2（P5 radius_derivation） |
| GLB-07 | 圆角按 iPhone 机型动态适配（用户 2026-11-27 新问） | — | **已定案**（plan_dynamic_radius：iOS 27 无公开读屏角 API、机型表不采纳；维持 Radius 单源令牌派生） | —（定案销账） |
| GLB-08 | 动效终态落点（转场/面板/胶囊动画结束态与状态一致） | UI | 分散覆盖（EDT-01/EDT-35/HOM-02 各行）；过程手感归人工 | —（各行内） |

### 4.11 横屏 / 宽屏形态（多页横切；源：audit_landscape_wide）

| # | 功能点 | 层 | 现状 | 批次 |
|---|---|---|---|---|
| LND-01 | 横屏矮高非对称落档（首页网格触发 / 编辑单栏同档落定） | UI | 缺口（断点与 Web 逐字同构 proven、运行时落档未验） | U5/U4b 顺带 |
| LND-02 | 斜杠面板横屏上翻变体（靠顶锚点 maxH 下限后实高与可滚性） | UI | 探针侧已落码（U2 本批 slash_panel 三值含 cap 回写）；横屏变体断言未扩（L-3 修复已落；公式 proven / 发生率 unknown，待真机横屏面） | U2（P3 扩展） |
| LND-03 | 底表矮高余量（背景色底表单行形态 / 备份确认底表占高） | UI | 缺口（L-6 形态已落、矮高档断言未建） | U4b 顺带 |
| LND-04 | 横屏安全区承接真机量测六点（V-1…V-6：首卡/钮左缘、菜单压刘海、天气横屏键盘可达、救援页背景满铺、斜杠横屏实高） | HM | 仅真机量测（系统默认承接是否成立代码不可判；量完决定 panelLeftX/gridHome 是否补横向 inset） | 人工（随宽屏真机批一轮关账） |

### 4.12 增补记录（2026-11-27，三份全面审计并入）

本节为本次并入的对账留痕，后续增补同例续记。

- **audit_landscape_wide（候选 14 条）**：L-1…L-8、E-1/E-2 全部并入既有行
  状态更新（HOM-15、EDT-31/32、EDT-36、IMG-03、IMG-04、EDT-38、EDT-21、
  SET-01、LCH-04，修复均已落于宽屏批）；V-1…V-6 与「横屏矮高档」新行
  建议成新行 LND-01…LND-04（§4.11）。新行 4、更新 10、跳过 0。
- **audit_home_other_deep（§8 候选 23 条）**：新行 20（HOM-18…HOM-23、
  IMG-07/08、SET-13…SET-16、LCH-11…LCH-15、BRG-11/12/13）；并入既有行
  状态更新 5 处（§8 第 14 条误报注记 → LCH-02、第 15 条 arm 前移 →
  LCH-09、第 16 条手动入口 → LCH-04、第 17 条副本互斥 → LCH-06、
  第 18 条入口禁用 → LCH-05，另正文散项 §2.1c → HOM-04、§4.8③ →
  SET-07、§5.7b → LCH-08）；§8 第 8 条（IMG-06 终判项）入 §7 人工
  保留清单；跳过 1（§4.12 verify [1] 版本取值锚——构建脚本面、
  非场景行，归组版顺手，不入矩阵）。
- **audit_editor_deep（候选 14 条 + F/M/m 映射全表）**：新行 9（EDT-53…EDT-59、
  EDT-60、EDT-61）；并入既有行状态更新 20 余处（F-03…F-08 →
  EDT-15/16/17、F-10…F-12 → EDT-14、F-13 → EDT-56 新行兼 EDT-18 注记、
  F-14/F-15 → EDT-46/50、F-16…F-19 → EDT-32/03/57/58、M-01…M-11 与
  m-01…m-06 → EDT-08/15/18/19/25/27/33/36/39/41 与 IMG-01 等）；
  跳过 2（候选 8「图片页入口全集断言」并入 IMG-01 既有行扩围、不另立行；
  候选 14「标题字号 DT 耦合登记行」已由 DT 真跟随批同源化销账、不再
  立行，留痕于 SET-13）。
- **§7 人工保留清单**：新增 2 面（图片页返回恢复深度、长按文本选区
  系统菜单抽样），判据见 §7 表内注记；只增不减纪律不变。

**计数对账**：HOM 23 + EDT 61 + IMG 8 + SET 16 + LCH 15 + BRG 13 +
DAT/GLB 14 + LND 4 = **154 行**。层分布（逐行实数）：UI 83、BR 28、
2L 19、BK 12、HM 9、非场景/待裁 3（LCH-08 runbook、GLB-07 已定案、
EDT-61 待裁）。

---

---

### 4.13 增补记录（2026-11-28，U2/U3/U5 落码批）

本节为本批并入的对账留痕，后续增补同例续记。报告：
impl_selftest_u2u3u5.md；verify 新组 **[68]**（三段合组：U68-1..3
U2 / U68-4..5 U3 / U68-6..7 U5）——组号改判留痕：初记 [63]/[64]/
[65]，其间 [63] 审计批 4、[64] 审计批 3、[65] 批 6、[66] 卡片防
误触、[67] M3b 相继占满（主线协调两度改判 [65]→[66]→[68]），
按 §8.5 尾号顺延定案 [68]。

- **U2（§6.1）**：`uitest_measure` 壳实装为探针注册表五件——P1
  `card_alignment`（行盒/卡面/正文列三帧 + leftDelta/rightDelta；
  列基准 = 在席编辑器内最宽行派生，回值标注口径）、P2 `lift_gaps`
  （前置 draggingId==blockId；行盒/卡面实测帧 + 框几何按面
  ⊕Radius.liftInset 同式派生并标 derived，面相对行盒的四边内缩量
  为实测主判读）、P3 `menu_panel`（contentH/renderedH/cap 三值直读
  editor.menuPanel 注册面状态与帧）、P3 扩展 `slash_panel`
  （contentH/renderedH 取 ui.slashPanelH 实测回写值、cap 取本批新
  登记的 ui.slashPanelMaxH——斜杠层既有量测点同点回写、公式与渲染
  同源）、P5 `radius_derivation`（Radius 令牌表直读 + 在席编辑器
  逐块 faceRadius 派生回读；复合卡子面以调用点半径常量回读）。
  地基：BlockState face 通道五字段（faceMinX/faceMinY/faceW/
  faceH/faceRadius）——行级面由 BlockRow 行盒 GeometryReader 同点
  回报（面 ≡ 行槽）、image/gallery 由行内分支面 GeometryReader
  回报（面 = 内缩后卡槽）；未回报以哨兵区分（faceRadius −2 未回
  报 / −1 面在子视图），探针据此回 surface_missing 语义、不拿旧
  值充数。量测落定口径：探针内两读 + 主 runloop 短泵复读，差
  >0.5pt 标 settled=false（探针只出数与落定标，判读在场景/调用
  方）。行更新：EDT-27/35/36、GLB-06、LND-02（探针侧）。
  行盒高口径（fix_drag_pickup_quote_face 定案，0.9.64 装机后
  实跑回写）：BlockState.height = 行盒高单点——BlockRow 行盒
  GeometryReader 全块型喂入（含行竖 padding 与块内非文构
  件）；UITextView 内容高另记 contentH、只作 sizeThatFits 自
  守卫。face==row 对读（U3 景步 2）的 row 高即此 height；旧
  双喂（文本块以内容高喂 height）令 quote face/row 逐值差
  20（竖 padding 和），已废，verify U68-8 锁单点。
- **U3（§6.2）**：前置重构（行为等价）——BlockRow 的
  DragPressAnchor 四内联闭包抽为同名私有方法（pickup/drag/
  drop/cancel，S3 定案的同一组入口自此单点成文），同处新注册
  `editor.blockRow` 面（instance=block.id；actions 即四方法；
  state 回 type/dragging/rowDragOffset/menuShown/faceRadius）。
  场景 `drag_pickup_statemachine` 入册：拾起状态（draggingId/
  DRAG 打点/menuShown 骑拾起）→ 拖动让位（被让位行
  rowDragOffset 经面回读、与 dragShift 同源公式期望比对，景内
  不重算渲染）→ 落位（drop 后块序经 notes 工具腿与模型序对读、
  settle 后偏移归零）→ 取消复位（块序不变、dragDy 清零）+ P2
  景内自给段（拾起态 face 对齐断言）。restore() 步③预留位补
  实：在席篇为夹具篇且 draggingId 属夹具块时经行面 cancel 同体
  复位。`metrics_drag_trace` 出货（清单 35→36 件）：与
  drag_trace_review 景共用 BridgeDragTraceParser.collect 单一
  收集（§5 切换点兑现）；协议/中继/连接器三方名单同步、
  verify [16] 改判 36 件。夹具：多块模板复用 U4a 已落的
  .blocks 模板（≥4 块多类型；§6.2 原定「本批建」因模板已由
  U4a 先落，按 §6.6 先落者口径改记为复用，M3b 后续同）。
  证据钉子不变：grades 含 `recognizer: unknown (by
  construction)`；状态机/落盘/几何 proven，触摸投递与识别器
  仲裁恒 unknown（EDT-28/§7 不升级）。行更新：EDT-24/25/26/
  29/30。
- **U5（§6.4）**：新注册面十件——`home.view`（ListView 根：
  query/searchFocused/命中集/compactP/scrollOffset/wide/cols/
  空态/头像在位状态读 + focusSearch/blurSearch/submitSearch/
  tapAvatar/closeDest/undoDelete 动作 + setText 与搜索字段
  Binding 同式）、`home.row`（instance=memo.id、providesFrame：
  pinned/封面 fid/圆角令牌回读 + pin/delete/open 同体动作；
  行帧经 RowFrameStore 存储盒回报）、`settings.view`
  （SettingsView 根：route/lang/bridgeLink/分组/版本状态读 +
  七子页同体导航动作）、`settings.diag`（自动清理同体开关 +
  今日/归档计数）、`settings.diaglog`（日志页行数读）、
  `settings.gestures`（手势行数读）、`settings.backup`（导出
  状态腿读）、`settings.weather`（instance=qweather/caiyun：
  key 两槽来源读、绝不回 key 值 + setText 同体自填/清除）、
  `settings.bridge`（MomentBridgeSettings：链路/配对/scopes
  读、无动作）、`image.view`（ImagePageView：标题/清单名/适
  配几何状态读 + close 同体动作）。场景五件入册：home_search_cycle
  （HOM-03/04 + HOM-18 扩展段：改题回首页后命中集新鲜度回
  读）、home_surface_roundtrip（HOM-01/02/13/14）、
  home_list_actions（HOM-07/09/10 UI 腿 + HOM-17 行卡圆角采
  样；全程只动夹具篇）、image_page_open（IMG-01/02/03/06）、
  image_page_open_cards（IMG-01 余入口，fix_image_tap_
  regression 增补：图块双形 + 图文卡图区）、
  settings_surface_roundtrip（SET-01/03/04/05/06/09/10/11/
  12 + SET-07 状态腿 + GLB-04 抽样）。P4 `home_geometry` 探
  针（HOM-15/16）：home.row 帧关系式出数（左右边距/首卡距
  顶/卡间距/列数），不写死常数。口径差两处如实登记：①
  HOM-14 全库空态不可由夹具制造（不可删用户篇），景内验无
  命中空态 + 结构在位读，全库空态终判随真机空库抽样；②
  GLB-04 的 DT 档位切换不可由 App 内驱动，抽样以设备现档为
  界（类目回读 + 关键面帧关系）。GLB-02 维持待 I4 不在本批
  （§6.4 原注不变）。行更新：HOM-01/02/03/04/07/09/10/13/
  14/15/16/17/18、IMG-01/02/03/06、SET-01/03/04/05/06/07/
  09/10/11/12、GLB-04。
- **实跑门**：本批全部场景/探针的桥上实跑待 BRG-09（S1 复跑
  两遍 ok）后由主线另派；本批完成口径 = 落码 + verify 新组
  全绿 + 本机自检，未跑面在报告 §五逐项登记。

### 4.14 增补记录（2026-11-29，0.9.71 装机验收遗留四项 fix_bridge_verify_followups）

本节为本批并入的对账留痕，后续增补同例续记。报告：
fix_bridge_verify_followups.md；verify 新组 **[87]**（BF87-1
image.item 地标域普查 / BF87-3/4 场景驱动形态）+ T24-14 扩
④（占位格派生形态锁）。四项定性均为探针/场景面、app 渲染与
状态机无缺陷（证据分级见报告）；复跑统一随 0.9.72 装机。

- **EDT-63（gallery_add_append）**：0.9.71 装机首跑 step4 色
  调断言两跑全 none、模型/落盘断言全过——定性探针地标失
  配：image.item 注册键（裸 fid）被 ItemImageView 全部调用
  点共用，首页封面派生（文档序首图）与画廊首瓦恒同 fid、
  后注册夺键/属主注销悬空。修：ItemImageView 加 anchorScope
  ——瓦面独用裸键，封面 cover / 链接 link / 附件 att 分键；
  gallery_items_follow 红残留扫描限定瓦面裸键集；
  tilesStep actual 改分层复合读数（missing/img/fail/tone）。
  复跑格：gallery_add_append 全步 + gallery_items_follow +
  image_block_seated_load 存量格（integrity 同键读瓦面）。
- **EDT-62（title_center_geometry 占位格）**：首跑 placeholder_
  caret_at_block_start 两跑同值偏差 2.7pt、余四格全过——定
  性量法基线漂移：p= 旧派生以占位串 advance 和为宽基，与
  caret 治理字体（字段现行字体、经类别自动缩放）不同基、
  差一档恒偏。修：p= 改经 TextKit 以字段现行字体布局派
  生，判据（块起始缘参照、≤1.0）不变；几何串加 pf/ph 字
  体基对照段、断言 actual 附两读数。复跑格：title_center_
  geometry 全格。
- **EDT-66（card_edit_chrome_lifecycle）**：首跑第 2/3 卡进
  入超时——定性场景驱动可达性（机制已在首卡与 gallery 单
  卡景 proven）：enter 前置 ensureVisible（行帧 frameIn-
  Window 真读 + editor.scroll 驱动滚入带、落点复读帧判）；
  exclusive_* actual 改实测生成（硬编码相反文案退役）。
  复跑格：card_edit_chrome_lifecycle（cycle 三卡全轴 +
  switch 格）+ card_edit_chrome_gallery 回归。
- **SET 群（settings_surface_roundtrip）**：首跑步 5 surface_
  missing——定性场景导航时序：桥步回根轮询结果旧形态被
  `{ _ in }` 忽略、步内恒 ok，停桥子页的失败被推到语言腿
  以 surface_missing 误报。修：桥步加 bridge_returned_to_
  root 断言（回根成败归本步）；语言腿加 ensureSettingsRoot
  回根前置（先回根面再进语言腿、失败归本步）。复跑格：全
  景七步。

### 4.15 增补记录（2026-11-29，0.9.74 装机验收红格一 fix_image_item_face_registry）

本节为本批并入的对账留痕，后续增补同例续记。报告：
fix_image_item_face_registry.md；verify 新组 **[114]**（0.9.75 合流改判，原 [98]）
（IF114-1..3 注册触发面机制锁）。场景集与判据零改动（行数
不变 160）——本批只换 image.item 注册面的触发面。

- **症状**：0.9.74 装机全量 13 景仅一红格：gallery_add_
  append step4 `appended_tiles_render`（分层 actual =
  missing×3）、gallery_items_follow step2 `baseline_tones`
  （none/none/none）、image_block_seated_load step4
  `stock_tones_intact`（none/none/none）；三景的模型/落盘/
  序面断言全过。同症状在 0.9.71 已见（EDT-63 两跑全
  none），§4.14 的分键修复（anchorScope，28840b6）已入
  0.9.74 包、症状不变——旧定性（封面夺键）至多为次因，
  其具体夺键序列本为 inferred 且从未被绿跑确认，本批按
  新证据改判（分级见报告）。
- **定性**：app 注册面真缺陷（采样面，非渲染面）——
  image.item 是唯一把注册真值押在「LazyVGrid 细胞 +
  GeometryReader 包裹下 .background 的 UIViewRepresen-
  table 锚点 updateUIView/dismantle」上的面；同运行内
  image.block/image.imgtext/editor.blockRow（块行直属锚
  点）与 home.row（容器对账）皆可读。同型缺陷已经
  fix_home_row_registry 设备实证定案：「注册面契约是
  在位 ⇔ 在呈现集内，实现却把真值押在细胞实现/拆卸
  上，真值源选错本身即缺陷」。
- **修**：ItemImageView 摘除 UITestAnchor 注册，改由视
  图自身生命周期单点驱动——registerFace（onAppear 与
  loader.load 同钩 + fileId/urlString 两 onChange 重注
  册）/ unregisterFace（onDisappear），属主 FaceOwner-
  Box（@StateObject 稳定 UUID）；状态闭包恒读本视图
  loader 现值（注册只需在位、内容永不陈旧）；注册/注
  销各记 Diag 一行（UITEST face image.item register/
  unregister instance=…）。键空间（BF87-1 裸键/分域）
  与三景判据逐值不变；条目 frameInWindow 不再提供
  （旧锚点 providesFrame=false、无消费方读 image.item
  帧，普查在位）。
- **复跑格**：下版装机后三景全步——重点 step4/step2/
  integrity 三格转绿且 actual 为逐瓦 tone 值；Diag 应见
  每瓦 register 行（instance=裸 fid）。判读分叉：若仍
  missing 且 Diag 无 register 行 → 瓦视图未在席
  （LazyVGrid 实现窗面），按格网实现面另行定案；若
  register 在位而 tone 不符 → 转加载面（IMG55 闸门）
  定案。本批不预判。

### 4.16 增补记录（2026-11-29，0.9.74 装机验收红格二 fix_settings_bridge_root_witness）

报告：fix_settings_bridge_root_witness.md；verify 新组
**[115]**（BR115：0.9.75 合流改判、原 [98] BR98；三态读/回根见证两支/三元组 actual/前置留痕
普查 + 负对照三件）。

- **SET 群步 4（bridge_returned_to_root）**：0.9.74 首跑红、
  actual=route=none——定因探针回读面（proven）：读 nil 只可
  能是根面条目缺席（route 闭包恒非空、注册点单点），none 是
  缺席的渲染而非路由值，期望 "" 未写错；现象先于一卡式重构
  （0.9.71 步 5 guard 同形态）故非单卡漂移；导航模型层回根
  写入权威无回写（proven），app 视觉层是否回根现仪器测不到
  （unknown，待复跑三元组定界）。修（仪器层）：routeRead 三
  态读（缺席令牌 surface_absent、缺席支绝不回 ""）+
  rootReached 回根见证（直读支 + 缺席时旁证合取：桥面注销
  ∧ home dest=settings）+ 桥步 actual 改见证三元组自分类 +
  ensureSettingsRoot 判定不放宽、失败留痕带三元组与
  rootReached 分流。复跑格：全景七步（重点步 4 转绿、步 5
  语言腿补跑）；若步 4 仍红，按三元组定界——bridgeSurface=
  present 为 app 停桥页、dest="" 为整栈回首页，另立 app 线。

### 4.17 增补记录（2026-11-29，0.9.76 装机复跑步 4 再红 fix_settings_bridge_return_step4）

报告：fix_settings_bridge_return_step4.md；verify 新组
**[126]**（BR126：目的地 item 形态/旧形态零残留/七页普查/
路由打点/Sub Hashable/桥步驱动恒两点 + 负对照四件）。

- **SET 群步 4（bridge_returned_to_root）**：0.9.76 复跑
  （runId b26aa871）步 1–3 全过、步 4 再红，三元组
  route=surface_absent bridgeSurface=present dest=
  surface_absent——恰命中 §4.16 预判的 app 分支。三分定因
  （本轮证据重立）：见证无残余（Diag 根面 onAppear 独立通
  道互证：诊断腿回根再触发、桥腿全窗不触发）；场景驱动无
  缺陷（与天气/诊断腿同驱动面、同条目同 nav，诊断腿同跑
  回根 proven）；模型层无缺陷（写入点仍仅三类、桥页无回
  写者、revalidatePairing 已配对 no-op 复核）。缺陷层 =
  设置栈呈现层（proven）：closeRoute 写 route=nil 后 5s
  全窗桥面在席、根面不再现——isPresented 派生绑定 +
  switch 现读 route 构造目标页的双份表示形态未把路由清
  空翻译成退场；桥目标专属相关项 = 桥页双次 onAppear
  （构造身份抖动，同跑天气单次）与协调器观察双面相交。
  呈现层内部时序留 unknown（不猜测落码）。前批「仪器
  层」定因不推翻（none 读数面）；其 §二.7 unknown 本轮定
  界为「未回根」，「模型无缺陷」细化为「模型无缺陷、呈
  现有缺陷」。修（app 单点）：目的地改
  navigationDestination(item:) + 转发绑定（呈现态单份表
  示、目标页由 item 构造），七页本体与全部 route 写入点
  不变（行为等价）；新增 `SET route -><id>/(root)` 路由
  迁移打点。场景侧改驱动回根（消费方补丁）已否决并由
  BR126-6 锁驱动点数。复跑格：全景七步（步 4 转绿 + 步
  5–7 补跑）+ 同窗路由迁移序对读；仍红时按报告 §五以
  SET route 行定点（无 (root) 行 = 写未落；有行桥面仍在
  席 = 升级导航栈宿主层另立线）。

### 4.18 增补记录（2026-11-30，0.9.79 装机复跑步 4 同签名再红 fix_bridge_return_step4_adjudicate）

报告：fix_bridge_return_step4_adjudicate.md；verify 新组
**[152]**（BR152；组号沿革：本组在裁定线自编 [143]
BR143，与审计线 [143] PD143 撞号，0.9.81 组版改判
[152] BR152）+ BR126-6 裁定改判（沿革注于 [126]
块头）。

- **SET 群步 4 归属裁定（甲为主）**：0.9.79 复跑
  （runId 1b4dde25）步 4 同签名再红，前批 §五决策树
  首支精确触发（同窗 SET route 全段无 (root) 行）。
  本轮新证（主线复跑 + Diag 直拉）：场景段迁移序
  ->weather→->diag→->bridge 全段无 (root)；步 2/3
  ms=106/207 快过 = 其模型读 poll 仅 closeRoute 写
  落才成立（模型写实落、呈现零回根、页间直写覆盖
  切换）；真人同版逐页 dismiss 回根 9/9 成对落行。
  全仓普查：产品码 route=nil 直写零处（唯一处即自
  检锚自身），产品返回恒经目标页返回钮 dismiss——
  **裁定：关页直写自始非产品路径，前批 proven「驱
  动等价」关页半撤销；主归属 = 场景驱动量法缺陷**
  （与 undo step-7 同型）。次归属：桥目标呈现时段
  根面子树脱落为平台条件（inferred、登记非缺陷、
  无产品路径依赖）；前批「呈现层缺陷」定层细化、
  其 §一诊断腿回根的 enter 行证据力降级（覆盖切换
  瞬间可瞬时触发、本轮 12.594 实证）。
- **修（驱动面）**：桥面条目补 dismiss 具名动作
  （返回钮同闭包、单一来源规则补缺）；bridgeStep
  回根改经桥面 dismiss 驱动，判据（rootReached +
  三元组）一字未动，新增 return_diag_witness 断言
  （步窗内 SET route ->(root) 在行）；根面锚点加
  closeRoute 语义注防误用；步 2/3/5/6 收尾
  closeRoute 为模型层清理、不动并登记此界。复跑
  格：步 4 双断言绿 + 步 5–7 补跑 + 迁移序成对行
  对读；仍红按报告 §六三支定界（dismiss 下仍不退
  → 归属自动转乙、升级导航栈宿主层另立线）。

## 5. 与 plan_bridge_m3.md 十景逐条对账（合并/去重/改层点名）

M3 十景**全部保留、无一删除**；本矩阵只做三件事：给每景钉上矩阵行
号、点名与 U 批的重叠边界、裁定 M3 原方案的两处未决。U 方案 S1/S2/
S3 的对账附于表后。

| M3 景 | 矩阵行 | 对账裁定 |
|---|---|---|
| `drag_trace_review`（M3a） | EDT-29 | **保留·桥层**。与 U3 `metrics_drag_trace` 不是两套：同一归组解析器两期接入——M3a 先以引擎内直读实装，U3 工具出货后本景切共用解析器（M3 §2.1 既定），矩阵只登记一行，禁双轨维护 |
| `weather_settings_flow`（M3a） | SET-02 / HOM-11 | **保留·桥层**。验的是刷新状态迁移链；HOM-11 的呈现读是另一半（U5 抽样），不合并——链与呈现分属两层是既定分工 |
| `ops_convergence`（M3a） | LCH-07 | **保留·桥层（跨重启）**。无重叠 |
| `language_roundtrip`（M3a） | SET-09（桥腿）/ GLB-03 | **改判双层分工**：桥腿验偏好与生效码（本景），UI 呈现腿（各页文案随切随换）归 U5——原方案只登记桥腿，矩阵补 UI 腿一行，不算重复 |
| `delete_restore_roundtrip`（M3b） | HOM-10（数据腿）/ BRG-04 / BRG-05 | **保留·桥层**。与 HOM-10 的 UI toast 链分工点名：本景走工具内部路径验数据链，toast 的呈现与点按恢复是 UI 行（U5），两者同验「删除恢复」但不同层、不同入口，不合并。**2026-11-28 状态：已落码**（整场两段、恢复守卫在位），运行验收随 0.9.64 装后行 |
| `drag_semantic_reorder`（M3b） | EDT-24 的数据面 / BRG-08 | **保留·桥层为主**。与 U3 `drag_pickup_statemachine` 边界点名：本景验**语义块序与落盘**（经 editor_move_block 内部路径），U3 验**拾起后的编辑器状态机**（经 DragPress 回调）——同为「拖拽」但入口、证据面完全不同，各记一行。与 BRG-08 的关系：本景运行即顺带验在席守卫（重开腿经导航通道）。**2026-11-28 状态：已落码**，运行验收随 0.9.64 装后行 |
| `create_transition`（M3b） | EDT-02 / HOM-12（桥腿） | **保留·桥层**。其 settle 解析依赖 metrics_create_settle——M3 §8.6 留主线裁的归批问题，**本矩阵裁定：随 M3a 补出**（与 M3 方案建议一致；U3 只管 drag trace 一件，不再捆绑）。**2026-11-28 状态：已落码**（护栏 degraded 口径），运行验收随 0.9.64 装后行 |
| `snapshot_restore_drill`（M3b） | DAT-04（运行腿）/ BRG-05 | **保留·桥层**。与构建期 core backup 测试分工：cargo 验格式往返，本景验真机快照→恢复→verifyStore 全链。**2026-11-28 状态：已落码转正**——工具 `backup_restore_snapshot` 已落（清单 37 件/分发三集/内部同路恢复，定案 impl_bridge_backup_restore.md），本景步表已建（自取快照→软删变更→哈希守卫→内部同路恢复→三面断言），availability 改现形 `arm_required`（武装门，§8 风险 3）、run 未武装即拒；运行验收（连跑两遍口径）随下版装机后行 |
| `safe_mode_drill`（M3c） | LCH-03 / BRG-07 / LCH-05（只读腿条件项） | **保留·桥层（跨模式）**。**2026-11-29 状态：已落码**（A 段内部同路布防 + 续跑分判：落入安全模式不判 mismatch；定源被 streak/OPS 抢先时降 partial 结论）。安全模式内自检腿维持助手侧编排例外（M3 §3.2 例外二）；只读打开腿维持条件项（工具已落、景内退出收口口径未定） |
| `ops_command_drill`（M3c） | —（运维命令本体未入矩阵行，属 M3c 工具批） | **保留·桥层**。**2026-11-29 状态：已落码**（preview→issue→status 主链 + awaitReopen 跨重启消费验 + revoke 关单），随工具批同笔 |
| `cache_clear_drill`（M3c） | LCH-06 | **已转正落码**（2026-11-29，随 rescue_clear_caches 工具同批；内部同路 + before/after 与哨兵断言） |
| 例外：OPS 源头发布 runbook | LCH-08 | **维持非场景**（助手侧 runbook，M3 §3.2 例外一），矩阵登记只为防遗忘，不转场景 |

**U 方案三景对账**：S1 = EDT-05（已落，变体与扩展见 EDT-06/07/08）；
S2 三探针 P1/P2/P3 = EDT-35/EDT-27 与编辑页几何行的技术底座
（逐行归属在 §6 U2；HOM-17 的回读手段是 U2 新增的 P5，归 U5
复用）；S3 = EDT-24/25/26/30（U3）。U 方案 §7.4 的验收口径（S1 真机
首跑两遍 + 人为回退必红）登记为 BRG-09，不另立行。

**自此场景清单单一出处 = 本文件 §4/§6**；plan_ui_selftest_driver.md
与 plan_bridge_m3.md 保留机制与单景规格，新增/改名场景先改本矩阵
再落码（§8 纪律）。

> 2026-11-27 状态注记：M3a 已落码（引擎 + 四景 + metrics_create_settle，
> 清单 35 件）；language_roundtrip 的 write 门已随用户重配对全授清除，
> 运行验收随 0.9.58 装后行。M3b/M3c 未落部分维持本表归属不变。
> 2026-11-28 状态注记：U3 批已落码——metrics_drag_trace 出货
> （清单 36 件）、drag_trace_review 与新工具共用
> BridgeDragTraceParser.collect，本表 EDT-29 行的「切换点」兑现
> （§4.13）。
> 2026-11-28 状态注记（M3b）：四景中三景已落码注册
> （delete_restore_roundtrip / drag_semantic_reorder /
> create_transition，verify [67] 锁，定案
> impl_bridge_m3b_scenarios.md）；snapshot_restore_drill 当时只注册
> 描述符（wiring_missing 现形）。**同日工具批已补完**：
> backup_restore_snapshot 落地 + 本景步表真接线（verify
> B16-23/B67-7 锁，定案 impl_bridge_backup_restore.md），
> availability 改 arm_required。运行验收（逐景连跑两遍口径）
> 随下版装后行（四景同口径）。
> 2026-11-28 状态注记（快照线缺陷修复批）：桥场景注册表
> 扩为九景——新增回归景 `snapshot_pending_window_restore`
> （DAT-05 运行腿，非 M3 十景之列，出生于缺陷二实证）：
> 待删窗内铸快照→窗口过期→恢复→同域对账；武装门集合
> armGatedIds 与 drill 共用单点。drill 本身的两缺陷（步 5
> 读面竞态/失败残留）定案与根治见
> fix_snapshot_restore_domains.md；新景装机实跑随 0.9.67
> 桥自办（与 drill 两遍复跑同批）。
> 2026-11-28 状态注记（快照 zip 域批）：注册表再扩为十
> 景——新增回归景 `snapshot_deleted_rows_restore`
> （DAT-07 运行腿，出生于 0.9.67 桥自办 drill 步 5 的计
> 数面实证）：三夹具三态→铸快照→zip/清单/活篇三面对账
> →恢复不复活；武装门同集。定案与根治见
> fix_snapshot_zip_domain.md；装机实跑随下版桥自办。

---

## 6. 排批表（U2/U3/U4/U5/M3a–c 取项）

排序依据（真机翻车史）：拖拽三轮（0.9.47–0.9.49）＞ 转场两轮
（0.9.48/0.9.50）＞ 标题两连（0.9.54 点不动、0.9.55 横排卡死）＞
几何留白截图四连（0.9.54）＞ 搜索/首页几何（0.9.55 新报）＞ 音乐
图片线 K 批 11 项 ＞ 其余。U2/U3 为 U 方案既定批，取项以补齐矩阵
为准；U4/U5 为本矩阵新增扩展批；M3a–c 按 M3 方案原序。

### 6.1 U2 几何探针批（既定，矩阵补 P5 与 P3 扩展）

- **取项**：P1 `card_alignment`（服务编辑页卡面对齐类行，EDT-17 族）、P2
  `lift_gaps`（EDT-27，配合真机拾起先行、U3 后自给）、P3
  `menu_panel`（EDT-35）+ **P3 扩展 slashPanelH 三值**（EDT-36，
  同机制零新通道）、**P5 `radius_derivation`（新增）**：各卡面
  faceRadius 派生回读 + 复合卡子面角位构造读（GLB-06；像素仍归
  人工）。卡面 face 量测通道（BlockState faceMinX/faceW）为本批
  地基。
- **前置**：U1 已落 ✓；**S1 真机首跑两遍一致（BRG-09）为开工门**
  ——驱动运行时未被真机证明前，不在其上叠探针批。（2026-11-27 注记：
  首跑两遍已执行、结论为产品缺陷 step_failed 且已根治，开工门改判为
  「0.9.58 装后复跑两遍 ok」。）
- **夹具/卫生**：探针本身无夹具（测在席编辑器现状）；验收用的人
  为 +8 偏移测试构建沿 U 方案 §7.4 口径。
- **工作量**：face 通道 ~100 行（MomentApp 各卡面）+ 探针实装
  ~300 行（MomentBridgeUITest）+ verify [25] 扩项。约 M1 一期的
  三分之一。
- **落码注记（2026-11-28）**：已落码（增补记录 §4.13；组号取
  新组 [68] 之 U2 段（U68-1..3）而非 [25] 扩项——尾号顺延口
  径，§8.5；[63] 已被审计批 4 占用）。五探针齐：
  card_alignment / lift_gaps / menu_panel / slash_panel /
  radius_derivation；face 通道扩为五字段。桥上实跑待 BRG-09
  门后另派。
- **落码注记（2026-11-28 晚，fix_statusbar_appearance_
  toggle）**：探针清单增两件（同 UITestProbes 家族）：
  `statusbar_appearance`——编程翻转窗口外观覆盖（不滚动、
  不调引擎入口），量测引擎现答双向翻转的延迟（界 500ms，
  payload 回 latencyMs/withinBound/外观翻转行数）；
  `statusbar_band`——对 key window 图层直采带区条带，回
  采样实色/亮度/采样口径决议/引擎现答（文本类深色面误判
  的仲裁仪器）。构建期由 verify [53] SB-20 锁注册与机制
  接线；装机判读格见 §7 状态栏四行。

### 6.2 U3 拖拽半面批（既定）

- **取项**：`drag_pickup_statemachine` 景（EDT-24/25/26/30）+
  `metrics_drag_trace` 出货（清单 30→31，EDT-29 解析器切换点）+
  P2 自给拾起联动。
- **前置**：U2（P2/face 通道）；行双锚点共存开销按 U 方案 §8.1
  以 CREATE settle/滚动量测对照把关。
- **夹具/卫生**：多块夹具模板（≥4 块多类型）由本批建，M3b
  drag_semantic_reorder **复用同一模板**（登记集共用，不另造）。
- **工作量**：场景 ~150 行 + metrics 工具 ~80 行 + 注册接线
  ~30 行 + [25]/[16] 同步。
- **证据钉子**：grades 必含 `recognizer: unknown (by construction)`
  （EDT-28 不因此行升级）。
- **落码注记（2026-11-28）**：已落码（增补记录 §4.13；verify
  新组 [68] 之 U3 段（U68-4..5）；[64] 已被审计批 3 占用）。
  两处与原取项的口径差如实登记：① 清单件数
  「30→31」为初版账，现行账为 35→36（M3a 已先行补出
  metrics_create_settle 等五件）；② 多块夹具模板已由 U4a 先
  落（.blocks 模板），本批按先落者口径复用、未另造。桥上实
  跑待 BRG-09 门后另派。

### 6.3 U4 编辑器回路扩展批（新增，本矩阵主体批）

分两小批串行（同文件 MomentBridgeUITest.swift，避免并行改同文件）：

- **U4a 标题/键盘/斜杠/块矩阵**（**已落，0.9.58 组版**）：EDT-06（S1 横排变体）、EDT-07
  （S1 caret 断言扩展）、EDT-08（Esc 段）、EDT-09
  （done_capsule_cycle）、EDT-18/19（slash_menu_flow）、EDT-16/17
  （block_type_matrix：全块型夹具一段验在位/帧落定/勾选/降级）。
  约 5 景、~600 行 + 注册面扩展（坞态控制、块面焦点读）。
  落码实绩：六景落定，EDT-19 仅抽样块型命令两例、行内命令待 U4b
  块面 setText 补（见 impl_uitest_u4a.md）。
- **U4b 转场/浮层/双栏/媒体**：EDT-01（transition_timing，
  waitDiag TRANSITION 时序断言）、EDT-03（close_roundtrip）、
  EDT-10（editor_scroll_health：程序化滚动状态读 + SCROLL 行
  完整性；体感仍人工）、EDT-11（落焦热区 invoke）、EDT-13/14/15
  （block_edit_roundtrip：块面 setText 注册 + 输入落盘回读 +
  撤销重做 + 拆分合并抽样）、EDT-20/21（md_preview_assert）、
  EDT-31/32/33（columns_roundtrip）、EDT-34/37/38/39（浮层群：
  菜单/导出/背景/块菜单状态腿）、EDT-40（ErrBadge 抽样）、
  EDT-41/42/43（music_link_parse：error 路径确定性验 + 成功抽
  样、音乐卡形态、音乐胶囊）、EDT-44/45/46/47/48/49（媒体编辑
  群：成块/粘贴图/gallery/图文底表/附件分流）、EDT-51/52
  （backlink_open、头像入口）。约 10 景、~1100 行 + 块面
  setText 与若干浮层注册面 ~200 行。（2026-11-27 晚续注：
  EDT-14 已拆出先行落 undo_redo_roundtrip 景——E2 撤销体系
  落码后的配套验收面，见 impl_uitest_u4b.md；EDT-13/15 的
  block_edit_roundtrip 与其余 U4b 取项待续批。）
- **前置**：U2（几何断言手段）；块面 setText 的 IME 边界按 U 方
  案 §3.2 旧规（置草稿+提交链等价、逐字输入不等价，grades 钉
  keyboard: unknown）。
- **夹具/卫生**：全块型模板、多块模板、媒体模板（内置图/附件
  字节）三套登记集模板归本批建，后续批复用。

### 6.4 U5 首页/设置/图片页回路批（新增）

- **取项**：HOM-03/04（home_search_cycle：搜索胶囊全退出路径状
  态断言——本批头号景，专打 0.9.55 实报障类）、HOM-01/02/13/14
  （home_surface_roundtrip：头像/紧凑胶囊/点开在席/空态）、
  HOM-07/09/10（home_list_actions：封面派生呈现/行菜单/滑动删
  除 toast 链 UI 腿）、**P4 首页几何探针（新增）**（HOM-15/16：
  顶区段高账/首卡距顶/卡间距/网格几何，回数值断言关系式）、
  HOM-17（复用 P5）、IMG-01/02/03/06（image_page_open +
  image_page_open_cards：全入口/标题/适配几何/返回恢复）、SET-01/03/04/05/06/09/10/11/12
  （settings_surface_roundtrip 群：分组呈现/天气 UI 路径/二级
  页/开关 UI 腿/配对区/语言呈现腿/手势页/诊断页/日志页抽样）、
  SET-07（备份导出状态腿）、GLB-02（I4 后并入）、GLB-04
  （Dynamic Type 抽样）。
- **前置**：**首页两线修复落地**（搜索胶囊状态根治 + 首页布局
  对齐，在途批）——修复前建景只会把红固化成基线；ListView/
  Settings/ImagePage 三处注册面新挂（首页此前只有 U0 导航接
  线，无 uitest 注册面）。
- **工作量**：注册面 ~250 行 + P4 ~120 行 + 场景 ~700 行 +
  verify [25] 扩项（或新组 [31]，落码时裁）。
- **排位说明**：本批排在 U4 之后，但 HOM-03 的**人工复核**不等
  本批——首页修复版出包后，主线先以真机 + Diag 判读收口该报
  障，场景是防回潮的固化手段，不替代首判。
- **落码注记（2026-11-28）**：已落码（增补记录 §4.13；verify
  新组 [68] 之 U5 段（U68-6..7）而非 [25] 扩项/[31]——尾号顺
  延口径，§8.5；[65]/[66]/[67] 已被批 6/卡片防误触/M3b 占
  用）。五景
  + P4 home_geometry 探针齐；HOM-18 扩展段并入
  home_search_cycle（行批次列既定）；HOM-20/21/22/23 不在
  本节取项内、未动（HOM-21 的修复已由审计批 6 落码，其行现
  状由该批回写）。桥上实跑待 BRG-09 门后另派。

### 6.5 M3a 引擎 + 只读/低危四景（原方案不变；**已落，0.9.58 组版**）

- **取项**：场景引擎 + journal + 注册表（BRG-10）、
  drag_trace_review（EDT-29）、weather_settings_flow（SET-02）、
  ops_convergence（LCH-07）、language_roundtrip（SET-09 桥腿，
  现配对标 scope_missing）、**metrics_create_settle 补出**
  （EDT-02 的解析器，§5 裁定）。
- **前置**：U1 信封已定型 ✓；证据格式向 U 看齐（M3 §1.3）。
- **工作量**：沿 M3 §6.3 估——新文件 ~800 行 + 分发器/清单/
  中继/连接器同步 ~80 行 + verify [27] 首批。
- **交付动作**：随本批交付**提醒用户 write 重配对**（M3b 与
  M2 写层、语言景同批解禁）。

### 6.6 M3b 写景四景（原方案不变）

- **取项**：delete_restore_roundtrip（HOM-10 数据腿 + BRG-04/05
  运行验）、drag_semantic_reorder（EDT-24 数据面 + BRG-08）、
  create_transition（EDT-02 + HOM-12 桥腿）、
  snapshot_restore_drill（DAT-04 运行腿）+ 工具
  backup_restore_snapshot。
- **前置**：**write 重配对（用户动作，M3a 交付时办）**；U0 ✓；
  U3 的多块夹具模板（若 U3 未及，模板由本批建、U3 复用——登
  记集归属按先落者，§3 表已定）。
- **工作量**：沿 M3 §6.3 估——场景 +500 行 + 恢复工具实装 +
  [27] 扩写景项。

### 6.7 M3c 运维打通（原方案不变）

- **取项**：桥运维命令四件（工具批）+ safe_mode_drill（LCH-03/
  BRG-07）+ ops_command_drill + 条件项 cache_clear_drill
  （LCH-06）与只读腿（LCH-05）+ OPS 发布 runbook 入
  CONNECTOR.md（LCH-08）。
- **前置**：**rescue_arm_safe_mode 布防消费点 + 入册小批**（M2
  §7.3 余项，U0/U1 均未带——本矩阵点名列为 M3c 的开工前置，
  不许临场发现）；R2/R3 已落 ✓（0.9.51）。
- **工作量**：沿 M3 §6.3 估——场景 +300 行 + 运维命令工具批
  （另账）+ [27] 扩运维项。
- **2026-11-29 状态：已落码**（feat_bridge_m3c.md）：工具批六件
  入册（清单 37→43 件、manifestHash f03d9c45…），运维命令合并
  单点 = 源头 ∪ 命令（只收紧构造）、消费点 = 启动判定 + 分发器
  三处深查；三景注册（注册表 10→13 景）；受限集 8→9 件
  （rescue_open_readonly 入集，B16-14 改判）；runbook 已入
  CONNECTOR.md。**未落两项**：① 运维命令离线投递腿——缺配对级
  共享密钥的既定来源，不发明密码协议，issue 走在线鉴权通道；
  ② safe_mode_drill 只读腿——工具已落，景内退出收口口径未定，
  维持条件项。运行验收（装机桥实读 manifestHash + 三景各跑一
  遍）随下一批出包。

### 6.8 出包回归子集（每版固定动作，非批）

每版组版时从矩阵选子集跑，不全量跑 121 行：**常备子集** =
S1（EDT-05）+ LCH-01 + BRG-06 + BRG-03 抽样；**增量子集** =
本版所动模块的全部场景行。子集选取结果记入当版组版报告
（release_*.md），缺跑要在报告里点名。

---

## 7. 真机人工保留清单（永远归用户终判）

以下各面结构性不在驱动/场景证据内，任何批次的绿都**不构成**
对它们的结论；终判方式固定为「用户真机操作 + Diag/桥判读」：

| 面 | 覆盖行 | 为什么不可自动化 |
|---|---|---|
| 真实触摸命中投递（点得到/被谁吞/命中区形状） | 全部 UI 行的入口段 | 驱动不经 hitTest 链（U §3.5），恒「命中」 |
| 图区逐格真实 tap（六面 × 空/成图/加载/失败 × 常态/卡编辑态逐格手指实点：卡编辑态点无图占位出选图器、点失败图可重选；非卡编辑态点无图占位恒无动作（统一门禁终判格）、点瓦/成图进图片页；逐格以 Diag「IMG face tap <面> route=<路>」行判读到达层） | EDT-65 | 命中形由 verify [85] TM85 源码锁、分流由 EDT-65 场景（24 腿）锁，投递本身不在驱动证据面（同首行口径）；归下一版装机格（fix_image_area_tap_matrix §六、fix_image_edit_gate_uniform §五） |
| 手势识别器仲裁（长按拾起触发、全并行豁免、文本选区与拾起互斥、0.48s/10pt 计时） | EDT-28 | 驱动绕过识别器直调回调；三轮战故障全在此层，只能真机手指 + DRAG 全状态行判读（EDT-29 桥景是判读兜底，不是替代） |
| 拼音组字/IME 全过程（组字、候选、连打、粘贴分段） | EDT-13 的输入过程段 | 驱动只置草稿与焦点状态；编辑器生命线，历来以系统键盘实测为准 |
| 键盘呈现与光标落点体感（B-4 落点投递精度、键盘升起时序手感） | EDT-07 的投递段、HOM-03 的键盘段 | 算式与单位可 proven（纯函数 + 回读），坐标投递到真机字段的精度只一例真机可判 |
| 动画过程手感（转场顺滑、胶囊生长、拾起弹簧、底表弹簧、菜单进场） | EDT-01/09/24、HOM-02 等 | 量测可证终态落点，不证过程；帧数口径探针是 Web 侧手段，原生无等价面 |
| 像素级栅格化（复合卡内角、玻璃边缘、阴影、圆角像素） | GLB-06 的像素段、EDT-22 | 探针证 clip 形状与帧，不证栅格化像素；机理曾判 unknown，只能同位复拍 |
| 占位面像素取色（骨架/占位面与卡面同值、深浅两态） | EDT-67 | 供色来源由构建期 [89] SK89 / Web §33 锁（同变量引用 ⇒ 计算值同源为构造性成立）；真机栅格化后的实际像素（面纱合成、罩层叠加）只能桥截图采样同位比对 |
| 触觉/声音反馈 | — | 无证据面 |
| 图片缩放手势跟手（双击/捏合） | IMG-04 | 状态可读，手势过程归人工 |
| 图片页返回后恢复深度（焦点/光标/滚动是否原样恢复） | IMG-06 | 机制只能证「同实例同 VC 存续、状态未被清」，不能证焦点被重新认领；恢复深度靠真机操作 + Diag 判读（audit_home §3.4/§10 增补） |
| 长按文本选区系统菜单抽样 | EDT-28 族 | 系统 editMenu 项集由 iOS 提供、不在 App 注册面内，驱动不可达；只能实机抽样（audit_editor 域三增补） |
| GIF/视频播放观感 | IMG-05、EDT-50 | 播放是系统解码呈现，状态腿之外归人工 |
| 系统面板内操作（PHPicker 选图器、ShareSheet 分享面、文件选择器） | EDT-44、EDT-37、SET-07/08/11 | 系统 UI 不在 App 注册面内；只验进入前与回落后的 App 状态 |
| 外部服务结果（彩云额度、音乐/链接解析源站可用性、天气源数据） | EDT-41、SET-02、HOM-11 | 链路与状态迁移可验，结果正确性靠抽样人工/源站状态 |
| 配对与重配对动作本身（App 内确认、勾选 write） | BRG-01、M3b 前置 | 须用户在设备上完成，助手只能判读结果状态 |
| 强杀/重启类配合动作（LCH-02 的异常收尾制造、安全模式人工重开） | LCH-02/03 | 场景可挂起等人工（journal 续跑），动作本身归用户 |
| 真机性能体感（长列表滚动帧感、编辑器滚动顺滑） | EDT-10 的体感段、HOM 全表 | settle/量测给数值基线，顺滑与否归用户手感终判 |
| 外观观感（深色、玻璃质感、根背景同源的视觉确认） | GLB-05 | 令牌可锁，观感归人工 |
| 开屏/首页带区满幅（顶/底带与内容同色：开屏品牌蓝、首页 #DAE3F0） | SB-17（构建期结构锁） | 帧几何与透明链可锁（verify [53] SB-17），带区最终栅格像素只能装机截图判读；0.9.67 白带实报即此面，验收格归 0.9.68 桥自办/用户截图（fix_statusbar_root_fullbleed） |
| 图片页几何复量（availH 回读 = 屏高 −126 −40 −safeBottom、图顶距 126） | SA78-1（构建期口径锁）/ IMG-03 族 | 公式是窗口参照型（fix_safearea_census §3），构建期只能锁式形；0.9.67 上公式被根帧收缩带偏（顶 +59 / availH −59），满幅修后数值对账须 0.9.68 装机回读 image.view flags |
| 横屏带区与挖孔侧净空（开屏/首页/设置族横屏：带区同色、挖孔侧内容不被遮） | SA78 普查 §6 | 横向无 inset 读点为源码普查结论，实际净空与带区颜色只能装机横屏截图判读；归 0.9.68 装机格 |
| 编辑键盘底让复量（kbPad 回读与键盘通知 kb 形对账、Done 胶囊键盘落下后收回） | SA78-2（量测单点锁）/ EDT-07 | 量测点（编辑根背景 GeometryReader）在构建期锁单点形态，kbPad 数值与胶囊收回时序须装机键盘实升判读；0.9.56 latch 教训面，归 0.9.68 装机格 |
| 编辑页带下内容翻转（浅色模式滚深色封面/深色图过带 → 状态栏翻白字；滚回浅色区 → 复黑字） | SB-19（构建期接线锁） | 采样与消费链构建期可锁（verify [53] SB-19），带区实际栅格与翻转时序只能装机判读：桥回读 STATUSBAR flip 行须见 surface=editor src=pixel（滚动触发、lum 为封面带区实测值），用户目检字色跟随；归下一版装机格（fix_statusbar_band_content §五） |
| 首页带下内容复核（图文卡/封面滚至顶部穿行带区时字色跟随带下实景） | SB-19（构建期接线锁） | 同上：桥回读 surface=root src=pixel 行 + 用户目检；归下一版装机格（fix_statusbar_band_content §五） |
| 图片页采样四格不回退（适配/满幅 × 覆盖/未覆盖的 src/px 分账与 0.9.68 一致） | SB-18（构建期三态锁） | 暂缓泛化后图片面 defer/fallback 读数须仍为 surface=image 逐字形；装机回读核对，归下一版装机格（fix_statusbar_band_content §五） |
| 外观双向零滚动翻转（浅→深、深→浅各一次，切换后不滚动、状态栏字色即时翻转） | SB-20（构建期收敛接线锁） | 桥探针 statusbar_appearance 自办：两相 flipped 皆真、latencyMs ≤ 500（界值论证见 fix_statusbar_appearance_toggle §六；实测值入账）、appearanceFlipLines ≥ 1；用户目检字色即时跟随。归 0.9.70 装机格 |
| 冷进日志视窗即时答对（自设置族冷进 DiagLogPage，不滚动、不切后台，状态栏答与其带下实景一致） | SB-20（构建期收敛接线锁） | 桥探针 statusbar_band 仲裁：回采样 lum 与 sampleStyle 决议 vs 引擎现答三者对账（日志面带内实景构成与离屏渲染畸变之争以此格为终判，见 fix_statusbar_appearance_toggle §三留账）；用户目检字色。归 0.9.70 装机格 |
| 回前台往返稳定性（任意面挂后台再回前台，答案即时且与往返前一致——往返不构成纠正手段） | SB-20（构建期前台单点锁） | 桥回读 STATUSBAR 行：往返后无迟到翻转（flip 行的 trigger 非前台迟到纠正）、现答与往返前一致；用户目检无闪变。归 0.9.70 装机格 |
| 状态栏精度格（稀疏亮字黑底=日志面格 / 混合带半图半字 / 渐变半透明罩 / 深浅临界带，四格分类正确） | SB-19/SB-20（构建期采样与收敛锁） | 每格以 statusbar_band 回采样 lum/sampleStyle 与引擎现答对账 + 用户目检；误判一例即不算收口、须回聚合口径（分辨率/取样域/权重/阈值）校准。归 0.9.70 装机格 |
| 玻璃模糊质感（深色/饱和图滚至编辑页眉钮与完成胶囊下、钮面应明显透出模糊图色——2026-11-28 再改判目标透出两端三档统一 16%：Web 罩层 alpha 0.84、原生反推 t 浅 0.60/暗 ≈0.543（合成 16% 在 Material 面纱上限浅 40%/暗 35% 内、构造可达），逐档账见 fix_glass_showthrough_16 与 fix_glass_blur_census 改判节；标题胶囊压图同判；首页头部压图文卡封面同判；浮层菜单/底表压内容应透出罩下内容色） | GL80（构建期玻璃栈单点 + 罩层再改判值锁；本线自带号 GL79，0.9.69 合并改号 GL80）/ §24（Web 玻璃单点锁） | 原生 Material 合成像素与 Web 真机 WKWebView 合成均不在驱动/无头证据面：无头侧已证 Web 合成按再改判值工作（probe_glass_blur 再改判后钮环红侧点 (255,214,214) 逐值命中 0.84 罩层预测 214、环 G 均值 215、胶囊压红点同值命中，Chromium 本机跑；WebKit/WPE 环境阻断待复跑——与初改判轮同因），原生侧合成式由构建期锁 + 补偿式账支撑；最终栅格观感只能装机同位复拍（与 18:19 截图同位：红封面压编辑钮；装机格与面纱 m 终判格合并登记：实测透出对 16% 账面核，偏离则按实测 m 重算 t），归下一版装机格（fix_glass_showthrough_16） |

---

## 8. 未决点与维护纪律

1. **GLB-07（圆角按机型动态适配）——已定案**：调研结论
   （plan_dynamic_radius）为 iOS 27 无公开读屏角 API、机型表不
   采纳，维持 Radius 单源令牌派生；P5（radius_derivation）期望式
   保持「令牌派生」，本条销账。
2. **EDT-23（跨块方向键）**：audit2 登记缺失、产品定性未裁
   （触摸面无此路径，iPad/外接键盘才有意义）。维持人工保留，
   待用户裁定是否立项后再议层属。
3. **矩阵维护纪律**：新功能落码批必须同批给本矩阵增行（行号
   只增不改，既有行号永不复用）；场景增删先改矩阵再落码；
   每版组版报告引用 §6.8 子集清单。矩阵与代码现状冲突时以
   代码 + 落码报告为准并同批修矩阵（同 WORKFLOW 沉淀纪律）。
4. **场景增长评审**：沿 §3 表末行纪律——每个新场景上线前逐景
   评审 requiredScopes/夹具面/红线面，UI 景另评审注册面与漂移
   面；正文红线（M3 §5.3 禁令）对 UI 景同样适用（夹具正文只
   许 App 内置模板，证据包不载正文）。
5. **U4/U5 的组号**：verify 组号 U4/U5 落码时按当时空位取
   （现 [27] M3、[30] 首页在途已占/预留，预计 [31] 起），不预
   先写死在本方案，以免与并行批撞号。

