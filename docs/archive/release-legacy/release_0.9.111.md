# 0.9.111 发布报告（build 138，现行版）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）

## 一、本版内容

基线 `release/0.9.110` 尖 `e60a7639`。版本笔 0.9.111 / build 138（`d52b5744`）。本版为五线合流组版（按「验证合并跑」口径：各线只做落码 + 定向断言，全量门禁在合流树上统一跑）：

| 件 | 内容 |
|---|---|
| PDF 增量叠加真机根治（`fix/pdf-append-realdevice` @ 56e1a679 → 合流笔 `d05079bb`） | 0.9.109 增量叠加在真机从未接合的第三段根治：补录自验不过的断点为自造字体名 `/MomentSupp` 在 CoreGraphics/PDFKit 无落点、按它绘制的文本不入抽取（离线 poppler 靠 ToUnicode 独立抽取故全绿、真机恒回落 rebuild）；修法：补录字体名改系统真实名 `/PingFangSC-Regular`（资源键不变），每道守卫补具名拒因记行 `path=rebuild reason=<码>`（红线第 9 条决策记行缺口收口）。新组 PV228 |
| 多选场景行查找折叠口径（`fix/scenario-row-lookup-20261204` @ 9f01bc52 → 合流笔 `61b03d32`） | 0.9.109 桥验多选场景红定因为夹具问题：目标行落入折叠子列、按设计不在表面注册表，场景按「行必在册」旧口径直调 missing。修法：展开收成单点（列表提示/网格钮/桥面三路同体）、注册对账扩面兼管 home.sublist、场景 surfaceInvokeRow 不在册且属折叠子列先展开（Diag `SCENARIO rowlookup expand`）再调；多选功能本体无回退。新组 SR229 |
| 首页个人头像（`feat/home-avatar-20261204` @ 732ac4a3 → 合流笔 `3afd8da4`） | 用户 2026-12-04 定案：首页头像与编辑页同款编辑（长按进编辑态换图），三级优先 = 编辑头像 > 账号头像 > 默认恐龙；与编辑页逐篇笔记头像数据不共用（个人头像为设备级单键 UserDefaults `moment_profile_avatar_v1`）。iCloud 账号级经实证无公开 API 可读头像图 + TEST SIGNING 零容器授权，落能力位占位（provider 协议 + 身份变更/回前台事件驱动重读接线 + Diag 四态，零假数据），个人 Developer 账号到位换实现即生效。工厂种子《使用指南》g14 头像条按两步真值改写（已播种不回填）。新组 PA230 |
| 卡面对齐定额核心（`fix/card-align-native-runtime-20261204` @ 846074d6 → 合流笔 `d640dc6c`） | 110 装机截图实报「还是不一样」的运行时根治：桥读真值 + 截图像素量测定因两分叉——titleRow 软帧 + Spacer 协商使标题/胶囊实渲染均未达上限、chipCap 从不生效（AF225 只改了上限常数）；两调用点字号 16（文）/15（图）分叉。修法：纯核心 HomeTitleRowMath（无卡种入参）——标题/标签区定额对半、胶囊等额水位配宽、呈现串按实测宽预截断、定宽三帧落位、字号统一 15、Diag `HOME titlerow` 逐卡布局行。新组 AF226 |
| 卡面胶囊去 #（`fix/card-tag-no-hash-20261204` @ 384e2a1b → 合流笔 `4c748090`） | 用户 2026-12-04 拍板：卡面胶囊去掉前导 `#`（蓝色胶囊已承担标签语义）；只动呈现层两点（值本体渲染），编辑字面、斜杠产出、搜索双形态逐项守恒，截断按去 # 后文本计。新锁 TH227 |

合流账：
- 锁号合流统一重排：PV228 / SR229 / PA230（原各线组号撞位重排），AF226 / TH227 保号，断言一条不丢、各线报告同步更正。
- AF226 与 TH227 同文件撞位已处置：titleRow 取 AF226 结构、去 # 叠加至 HomeTitleRowMath 呈现串单点，AF226-2 夹具期望按去 # 几何重算（实跑验证）。

冒烟期两笔断言登记修复（均为「断言登记面被新功能甩在后面」、非产品缺陷，判据意图一字未动）：
- `20297480` MD64-3：首页族 `Image(uiImage:` 头像残留额度 1→2 + 沿革注——111 头像线把头像呈现收进新文件 MomentHomeAvatar.swift 成 2 处（:135 逐篇头像面、:374 个人头像面，均为静态呈现、动图承载本体零漂移）。
- `a1e8f559` AX218-2：首页头像钮补登 AX218 裁定册——该钮标签面在消费点 MomentHomeHeader 已按 P-06 口径挂五语 a11y 标签，普查分类器在本文件尾窗内看不到故判未入册，属补登一支。

## 二、组版与冒烟账

- 本机段：合流树静态段 STATIC ALL PASS；三组宿主实跑预过（TITLEROW_CORE_PASS / PDFAPPEND_RD_PASS / PROFILE_AVATAR_CORE_PASS）；两笔修复笔各自本机复跑对应组转绿 + 静态全绿。
- tree 同步：bundle 分片传 /data、双侧 md5 逐笔一致；克隆 /data/home/work/Moment-108 逐笔 checkout（d52b5744 → 20297480 → a1e8f559）。令牌四查各轮开跑时全过（末轮 /data 水位见下注）。
- tree 冒烟（2026-12-04，`smoke_ios.sh` 四步）：
  - 首跑（d52b5744）：前三步全绿（cargo 全测 ✓ / FFI 重建 ✓ / ipa 构建 ✓），verify 仅 1 红 MD64-3（见上）→ 停包。
  - 二跑（20297480）：前三步全绿，verify 1199 ✓ / 1 ✗ 红 AX218-2（见上，MD64-3 已转绿、本版新组全 ✓）→ 停包。
  - 终跑（a1e8f559）：**四步全绿，`SMOKE ALL GREEN — 可出包`**，verify **1200 ✓ / 0 ✗ ALL PASS**（0.9.110 基线 1192 + 8：PV228/SR229/PA230/AF226/TH227 等新组与随迁计数面）。
  - 终跑前两试 abort 于第 1 步同一测试 `bomb_package_imports_via_staging`（moment-storage）：定因为环境面——/data 被并行 Web 治理线构建写满（余量 2.9G→1.1G），bomb 测试展开 ≥1GiB 级 staging 在余量不足时失败且失败路径不自清（残留 654–703M 已逐次清回）；该测试在首跑/二跑（余量 2.9G 时）均通过、代码面零变更。处置：staging 目录经符号链接定向到根卷真实盘（2.8G 余量、避 tmpfs）后第 1 步全绿，跑后链接已撤除、目录复原。属执行环境处置、非测试口径变更，特此留账。
  - 冒烟前 /data 清理账（只清已收口线、逐项核无在跑引用、工具链面未动）：旧 release 克隆 09100/0994/0999、B 系列收口克隆（lru×2/base/b3/b3prod）、旧线目录 msleft/xcol-wt/b106、过期 bundle 五件，合计约 0.45G。
- 产物：Moment-0.9.111.ipa（0.9.111 / build 138，bundle id com.canopies.moment），**14,686,718 B，md5 `f728c6621b2e0559e5cc9b6826eb2ca1`**，分片拉回 ~/workspace/your_files/、本地与 tree md5 逐值一致。

## 三、装机后待验清单

本版新增：
- 浅色 export_probe 连跑 ≥3 次，按 PDF 判读表分流：`path=append` + 57/57 → 增量叠加案闭合；`reason=append-reject:structure.*` → 立解析放宽线；`reason=append-verify:*` 仍在 → 立字体嵌入治理线。
- HOME titlerow 同内容双卡逐值相等：diag_search `HOME titlerow` 读同内容文本卡/图片卡两篇，布局值须逐值相等 + 截图目检（判据已按去 # 改判为机制不变量）。
- 多选双景复跑：桥场景 multiselect_export / multiselect_delete 复跑至绿（SR229 折叠感知口径）。
- 头像全链：长按首页头像进编辑态换图、三级回落（编辑头像 > 账号占位 > 默认恐龙）、回前台/账号变更事件刷新记行在位。
- 回收页占用三查（与 0.9.109 桥验布场共用）：打开一次 设置→回收站 停留即可（占用 Diag 只在回收页 onAppear 发出）；两空篇 0B、长文篇占用约等于其文本量级、Diag `RECYCLE footprint` 记行 `textSrc=ok`；验后恢复布场篇并对账基线。

0.9.110 存量顺延：标签全链（菜单插入→胶囊→搜索）、直角高亮四角像素终判、大计数折叠钮目检、P-06 VoiceOver 三面真机走查、手势页多选条目检、PDF 打印效果终判。
