# 组版报告 0.9.73（build 100）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


2026-11-29 组版。基线 159038d（0.9.72，本地 = 远端）→ 六条线全并入 + 合并对账（顺号/解冲突/跨线普查）+ 计划补记一笔 + 本 release 笔（与版本号 bump 同笔，CI 不变量）。本版主线：其一文末原子集两端统一与天气 key 普查结论入账；其二首页线 B 调优（字重 650/chip/搜索图标）与 Web 封面并入共享媒体管线；其三桥 M3c 运维打通（运维命令四件 + 救援两件 + 运维三景，工具 37→43）；其四上帝文件拆分第一步（WeatherService 外拆，纯搬移）；其五用户装 0.9.72 后两报——复合卡接缝分割线、单图块空态面色差改判实色。合并坐标见 §二。

**推送状态**：组版全笔以钥匙串经典 PAT 快进推送（禁 force）；账号 flagged 期间 Actions 被用户级禁用、CI 不会跑——CI 补跑顺延解封后由盯守任务 dispatch（覆盖至本版末笔），本版不作 CI 表述。

## 一、本版内容（按批分组）

| # | 批 | 内容 | 定案 |
|---|---|---|---|
| 1 | 文末原子集 + 天气普查（5c95f3e，fix/trailing-atomic-weather-archive） | 文末原子集差集三成员按原版规格统一：todo 原生入集、video/divider 原生出集（仅 MomentBlockKind.swift 三行）；PD72-1 改判 + rustweb §35 两端恒等锁（组版顺号，原 §34）。天气 key 普查（proven）：和风/彩云双 key 均在公开仓已推送 git 历史中、与现行注入值逐值相同仍在用 = 已暴露，须两家控制台轮换 + 更新仓外注入源才闭环；**用户 2026-11-29 裁暂时不换**，留账在册 | fix_trailing_atomic_weather_archive.md |
| 2 | 首页线 B + 封面管线（b152533，feat/home-b-tuning-coverimg） | 字重 650 经 FontFactory.weight650（rawValue 0.35）+ font(size:weight:) 单点落四处真 650（行卡/图文卡标题、方卡、图文方卡、天气温度）；chip 文字色 B2 已落、本批升恒锁；搜索图标改专用喂点 20/18 对齐 Web SVG 盒。Web CoverImg 自立管线并入 BlobMedia 共享管线（同步种子/fid 反应式/record_media 回填互预热/代际守卫），D-21 取图四项语义保留；rustweb §36（组版顺号，原 §34）+ probe_img_firstframe ④⑤（tree 实跑归 §三） | feat_home_b_tuning_coverimg.md |
| 3 | 桥 M3c（34d3cf3/2ffefee/e19d9c8，feat/bridge-m3c） | 运维命令四件 ops_command_preview/issue/revoke/status（BridgeOpsCommandStore；合并单点 = 源头 ∪ 命令、disableSteps 并集/forceSafeMode 取或、构造无放松；TTL 1…1440 分、至多一条活动命令、核心步拒签；消费点走 effectiveNow()) + 救援两件 rescue_clear_caches/rescue_open_readonly（与救援页同面）；工具清单 37→43、manifestHash 改判 f03d9c45b2cd92b61f349aa303bc757e082ae6f31c7bcbd9503812bafe5eed84；三景 safe_mode_drill/ops_command_drill/cache_clear_drill（注册表 10→13）；安全模式受限集 8→9（rescue_open_readonly 入集、退出方向不入）。中继 worker.js 与仓外连接器 client.py 已三方同步就地更新，中继重部署归本版组版段（§三） | feat_bridge_m3c.md |
| 4 | 上帝文件拆分 B1（da44df6，refactor/godfile-split-step1） | WeatherService 整段（506 行）外拆 MomentWeather.swift：段 sha256 前后恒等（f5899264…e83d97）证纯搬移零行为变更；构建登记 36→37；拆分总图 45 段 + 批序 B1–B14 + 每批七项准入。组版另补记用户 2026-11-29 裁定：样式变量与图标集各独立成文件做全局统一环境（B7 MomentTokens.swift 升全局样式环境单源；图标集新增独立批 MomentIcons.swift、批位按普查耦合定；形态参照 Web tokens.css + icons.rs；两批带消费面全量收口 + 字面量零残留断言） | plan_godfile_split.md |
| 5 | 复合卡接缝分割线（cd55ba5，fix/card-zone-divider） | 骨架供色统一后复合卡无图态图区/文区同色无界（用户装机实报）：接缝裁切点恒挂 0.5 发丝线——图文卡底缘横线/图文行右缘竖线（原生 overlay + Web inset 阴影）、链接·音乐卡封面经 ItemImageView bottomSeam 声明 opt-in、音乐骨架封面底缘线；供色分隔线令牌单点（原生 T.borderSoft / Web --border-color）；成图态两端同无。verify [90] DV90 + rustweb §34、SK89-5 计数改判 3→4 | fix_card_zone_divider.md |
| 6 | 单图块空态面改判（1cbc9bf，fix/image-card-face-delta） | 定性 proven：单图块空态面是编辑器内唯一走玻璃合成的卡面（ItemImageView 通用占位面整体移植、编辑器调用点未声明面族），同篇与实色卡面并置即色差（用户实报）；根治 = 面族分工收口 ItemImageView 单点（编辑器恒实色 contentBg、首页恒玻璃合成，S23-7 改判）；SK89-7 新增单图块空态面锁、Web §33 补第八面 .atomic-placeholder；EDT-67 补同篇四卡同屏互等格（§四） | fix_image_card_face_delta.md |

**不含**：小组件/iCloud/APNs（等个人 Developer 账号）、CI 补跑（等解封）、天气双 key 轮换（用户裁暂时不换）、M3c 未落三项（运维命令离线投递腿——缺配对级共享密钥面、并入端到端加密专项；safe_mode_drill 只读腿——记账口径未定、插入点已备；运维段拆文件——随上帝文件批序）、上帝文件 B2 起后续批、0.9.72 装机未跑格（结转 §四）。

## 二、合并对账（逐项实测）

- **合并方式**：主 worktree 逐支 --no-ff 合并，序 = 基线 159038d 两线先行（846b8ea ⑤分割线 / f60bccb ⑥面色差），再 d4447e7 系四线（2cb7e72 ①原子集 / 347e528 ②首页线 / d3a0792 ③M3c / 91b5fa7 ④拆分）；顺号笔 5a45a85、计划补记笔 97813e4、本 release 笔收尾。文本冲突：plan_selftest_coverage.md（⑥②两轮）、verify_ios.sh 尾部（②③④三轮），逐项核对见下；MomentApp.swift 五线改动自动合并、无文本冲突（合并后关键锁逐项复验见跨线普查）。
- **顺号总账**：
  - verify_ios **四组同号 [90]**（DV90 分割线 / HB90 首页线 / MC90 M3c / GS90 拆分）：按文件序 **DV90 留 [90]、HB90→[91] HB91、MC90→[92] MC92、GS90→[93] GS93** 拆连续四号。同步面：四组组头回显、三组锁名与变量全量改名（HB91OUT/MC92OUT/GS93OUT 等）、ALL PASS 清单补 [91][92][93]、三组组头沿革注、$WEATHER 取段来源注 [93]、自检矩阵 HOM-24、三线报告（feat_home_b / feat_bridge_m3c / plan_godfile_split）组号引用。改号后全仓旧号残留逐条核：均为「本线自带号 [90]」沿革注正引。
  - verify_rustweb **三节同号 §34**（分割线 / 原子集 / 封面）：按文件序 **分割线留 §34、原子集→§35、封面→§36**。同步面：两节节头与节内打印改号 + 沿革注、自检矩阵 HOM-07/HOM-24/EDT-62 的封面 §34 引改 §36（EDT-68 的分割线 §34 引不动）、两线报告（fix_trailing…/feat_home_b）节号引用。
  - 场景族无重号：EDT-67 扩写（⑥同屏互等格并入）与 EDT-68 新增（⑤）在矩阵同段冲突中取并集落定；HOM-24 新增行（②）与 HOM-07 封面口径改写同批入账。
- **解冲突取舍**：
  - verify_ios.sh 尾部（②③④）：四组 [90] 按 DV90/HB91/MC92/GS93 顺序并列、各组 if/fi 完整（冲突标记处以 fi 逐组闭合），bash -n 语法核过、本地全跑四组逐组绿。
  - plan_selftest_coverage.md（⑥）：EDT-67 取面色差线扩写版（单图块空态面 + 同屏互等格）、EDT-68 取分割线行，两行并存。（②）：EDT-62 取 HEAD 版 + 首页线 Web 封面格句并入、EDT-67 保留扩写版不回退。
- **跨线单点普查**（合并树实测）：
  - **构建文件登记**：build-app2.sh 中 MomentWeather.swift 登记 **37** 遍（36 遍次级输入 + 自有 primary 遍）、weather.o ×2；GS93-2/TM85-4/CS88-4 计数锁合并树全过（37 遍口径三锁同值）；DT46-6 目录集合对账过。
  - **B16-24 四方对账**：合并树本地全跑绿——端内清单 == 中继 == 仓外连接器（~/workspace/custom-connectors/custom.moment-bridge/client.py，M3c 已同步）+ 清单哈希外部锚 want_hash = f03d9c45b2cd92b61f349aa303bc757e082ae6f31c7bcbd9503812bafe5eed84 在位；bridge_status 哈希实读归装机格（§四）。
  - **WeatherService 落位**：MomentApp.swift 内定义 0、MomentWeather.swift 恰 1（GS93-1 绿）。
  - **i18n 深检**：随 verify_ios 本地全跑在位（465 键口径不变，本版无键增删）。
  - **双 verify 本机对账**：verify_ios **799 ✓ / 2 ✗**（0.9.72 合并树 792 ✓ / 2 ✗；增量恰 +7 = DV90 一行 + HB91 一行 + MC92 三行 + GS93 两行；2 红与基线逐字同集 = ipa 陈旧 + 产物语言包，产物陈旧类、tree 构建自清）；verify_rustweb **ALL PASS**（§33 八面/§34 分割线/§35 原子集恒等/§36 封面管线四节新面全绿）。
  - **棘轮**：CNT 406 / PRES 1408 / FLOOR 34 合并树逐值同基线、零增量，帽不调整。
  - **UniFFI 导出面**：合并树对基线 `git diff -- rust/crates/ffi` 零变更，bindgen 不需回拷、契约 checksum 不受影响（已核实）。
  - **§8 wasm**：合并树 Web 构建实测于部署段登记（组版回报）；预算 4,236,535 不预动，超限按线同编译器归因、不静默抬。

## 三、验证

- **tree 冒烟 / ipa / Web 部署戳 / 中继重部署**：结果登记于组版回报（与 0.9.64–0.9.72 口径同：报告不再为此二次改动，以免破坏 bump 同笔不变量）。出包门 = smoke_ios.sh 全量（cargo test 全仓 → FFI 重建 → build → verify_ios 全量）全绿；构建前核 tree /data 余量与 macho-entitle 现行版（tree ~/ios-native/bin 先同步现行版再构建，组版铁律）。
- **probe_img_firstframe ④⑤**：随 tree 冒烟窗实跑（首页线自检期未跑），结果入组版回报。
- **Web 部署**：合并树 build.sh（默认 MOMENT_SQLITE=1、storage-worker 守卫、天气双 key staging 注入后 shred）→ Pages 部署 → verify_live 戳比对（LIVE == ARCHIVE）；§8 wasm 实测对预算同笔登记；CONTEXT.md 戳记同步笔随部署后补。
- **中继重部署**：bridge/relay/worker.js（M3c 版）部署 moment-bridge 中继，部署前后各查一次中继健康（版本/连通），结果入组版回报；失败则该项停住回报、其余继续。

## 四、装机后桥自办清单（归主线装机后自跑；用户目检项单列）

**0.9.72 §四全集结转**：

1. **EDT-63 gallery_add_append 复跑**（0.9.72 遗留①）：全九步、重点 step4 appended_tiles_render 转绿（actual 分层读数三瓦 img=true/fail=false/tone 目标值）；同键空间回归：gallery_items_follow 全步、image_block_seated_load integrity 格不回潮。
2. **EDT-62 title_center_geometry 复跑**（遗留②）：全四格、重点占位格转绿；**无论绿红回收 pf/phf 两值**（pf≠phf 证字体基差一档、附带观察转 DT 线；pf=phf 仍红则定性重开）；用户目检锚并行：新篇空标题光标在「无」字之前。
3. **EDT-66 cycle 三卡复跑**（遗留③）：image fid / image url / imgTextCard 三卡进入→半径 25.0 回读→退出全轴 + switch 格；card_edit_chrome_gallery 回归不变；退出余四路（Esc/完成胶囊/scrim/删块）与出现谓词格（删块撤销不重现）同批续跑。
4. **settings_surface_roundtrip 复跑**（遗留④）：全七步、重点步 4 bridge_returned_to_root 与步 5 语言腿全过；若步 4 红而步 5 经前置自愈过，另立桥页回根时序格。
5. **SET-06 三态 + 居中**：桥调用布局步——首入/页滚后/重入逐态 renderedH == min(contentH, cap)（容差 1.5）；底部实心栏不再出现（用户目检终判）；最近调用为空时「暂无调用」居中目检。
6. **SET-11 归档目检**：一行一卡纵列、右计数与点入当日明细条数一致、大数紧缩呈现（≥10000 x.xk）。
7. **EDT-65 改判腿 + 门禁终判**：image_empty_normal 期望 none 复跑；逐格真实手指 tap——非卡编辑态点空图块/图文卡/画廊空瓦恒无动作且 Diag 记 route=none edit=0、卡编辑态逐面出选图器；空态文案五语目检（非编辑态三面示「长按编辑添加」对应译文、编辑态示点击添加类）。
8. **EDT-67 骨架采样**：桥截图逐面采样——编辑器各占位面比 contentBg 实色、首页封面加载面比玻璃合成、深浅两态、无灰/蓝灰 patch 残留；Web 部署后 tree 探针 getComputedStyle 取色与卡面同值补格。
9. **0.9.71 未跑格结转**：EDT-64 选图动效逐卡、statusbar_band 带内玻璃压深色图目检、快照 drill、home_geometry 余三格（img→txt ≈12 / 跨组 ≈51.5 / 底留白 ≈20）、图文卡空态接缝、Web 横屏三格。

**0.9.73 新格**：

10. **EDT-67 扩格：同篇四卡同屏取色互等**（面色差线）：同一备忘内单图块空态/图文卡/图文行/画廊四卡同屏并置、逐面取色互等（差值 ≤ 采样容差）、任一面透出页底色（#DAE3F0）即红；深浅两态各一轮。
11. **EDT-68 分割线目检**（分割线线）：图文卡空态图区底缘横线、图文行无图态图半右缘竖线、链接/音乐卡封面占位态底缘线、音乐骨架封面底缘线——无图态恒可见、加图后线消失以图边为界；Web 同四面同式同窗抽判。
12. **首页字重/搜索图标目检**（首页线）：标题族字重 650 观感（行卡/图文卡/方卡/图文方卡四面）、搜索图标大小（收起 20/展开 18）与 Web 对齐观感、回列封面无空占位闪（与 EDT-62 重进格同窗抽判）。
13. **M3c 运维三景 + 手测**（M3c 线）：safe_mode_drill / ops_command_drill / cache_clear_drill 各跑一遍全绿；运维命令手测一轮（preview→issue→status→revoke、TTL 到期收口抽查）；安全模式受限集九件抽查（rescue_open_readonly 在集内可用、退出方向动作不在集）；**bridge_status 实读 manifestHash == f03d9c45b2cd92b61f349aa303bc757e082ae6f31c7bcbd9503812bafe5eed84**。

## 五、组版续行补记（2026-11-29 10:04 用户批准 tree 构建后执行）

- **tree 冒烟 ALL GREEN**：smoke_ios.sh 全量（cargo test 全仓 ok → FFI 重建 → build → verify_ios）在 rel0973fix @ 5a4ee27 一次全过——verify_ios **801 ✓ / 0 ✗、ALL PASS（incl [90][91][92][93]）**；本地合并树的 2 红（ipa 陈旧 + 产物语言包）随 tree 新构建自清。前任修复笔 5a4ee27（M3c 三景步表整块搬移入 BridgeScenarios）经本轮全量真编译证实成立（bridge_scenarios.o 产出、链接与打包成功）；本续行无新增编译错误暴露。
- **ipa 已交付**：Moment-0.9.73.ipa，**12,441,901 B / md5 5d24b85c38709a30282611fcebb164f4 / 无 PlugIns**，拉回 ~/workspace/your_files/ 时 md5 与 tree 原件逐值对齐。
- **probe_img_firstframe ④⑤ 实跑（tree、服务本版 dist）**：全探针 4 过 2 红——①③⑤ 过；**② 红**（重进观察窗内无 src 的 img 插入 2 次）、**④ 红**（回列封面空占位 div.img-cover 插入 1 次）。诊断变体逐节点归因（非探针伪影，proven）：④ 的占位 div 在回列 t≈392ms 于 .img-card 内插入、约 3ms 后被带 src 的 img.img-cover 替换；② 的两张无 src img 在重进 t≈1208ms 分别落 .atomic 与 .itc-img-wrap 两媒体面、约 9–11ms 后被带 src 版本替换。定性：CoverImg/BlobMedia 并入共享缓存后，种子未在首帧渲染前同步生效——首帧仍先出空面、隔一跳反应式填充（无 .atomic-placeholder、图面随即直达，故 ①③⑤ 过）。与首页线「同步种子」设计口径有差，处置（随版带账 / 另立修复线）待主线裁。
- **Web 构建与 §8（部署待裁）**：tree 构建戳 **e13c480141**、AF **1b712f6911**，dist 已拉回本地（storage-worker 在位、五语齐、md5 对齐）；verify_rustweb 对本 dist **仅 §8 一红、其余全绿**（§34/§35/§36 新节全过）：**wasm 4,239,879 B 超预算 4,236,535 共 3,344 B**。逐项归因：对 0.9.72 生产 wasm 4,232,352 的增量 **+7,527 B 全归首页线**——本批唯一触 Web Rust 代码的改动即 CoverImg 并入共享管线（list.rs/blocks.rs）；分割线仅 CSS、面色差与原子集 Web 侧零 Rust 改动；两端同为 tree 钉版 rustc 1.99.0 实测、非编译器漂移。按组版纪律**预算不自改**：部署与推送停在本节，待裁定（0.9.72 先例 = 归因后独立笔续加预算、再部署）。
- **中继重部署**：组版段已办结（前任回报：部署前后 list-tools 37 → 43 件、M3c 六件新工具全在），本续行引用该事实、不重复部署。

### 留账

- **教训（沉淀）：verify 绿 ≠ 可编译**——M3c 三景步表六函数误置 BridgeCreateSettleParser 段内，文本断言全绿、从未真编译，tree 首编才暴露 cannot find in scope（修复笔 5a4ee27）。规矩：桥场景类大文件落码线交付前，应在 tree 做一次编译级自检（至少涉事文件遍次真编译）再交组版，不以文本断言绿替代。
- **待裁两项**：① §8 预算（+3,344 B 超限、归因见上）；② 探针 ②④ 首帧种子时序差（归因见上）。两项裁定后余步（Web 部署 → verify_live → PAT 推送 → CONTEXT 戳记笔 → MEMORY「Web 生产现行」条更新）按 §三口径续走；MEMORY 该条在部署落地前不预改（现行仍 0.9.72 戳 f1f285f2d8）。
