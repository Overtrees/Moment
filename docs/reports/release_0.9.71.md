# 组版报告 0.9.71（build 98）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


2026-11-28 组版。基线 8e96946（0.9.70，本地 = 远端）→ 三条修复线全并入 + 合并对账（改号/解冲突/跨线机制收口）+ 本 release 笔（与版本号 bump 同笔，CI 不变量）。本版主线：0.9.70 装机实报三条——图文行无图占位点按无反应选不了图（图区点按矩阵根治）、图片卡编辑态蓝框圆角对不上 + 退不出编辑态（蓝框三轴根治：几何同心派生 / 出现谓词单点 / 退出六路收口）、桥最近调用空态「暂无调用」居中。合并坐标见 §二。

**推送状态**：组版全笔以钥匙串经典 PAT 快进推送（禁 force）；账号 flagged 期间 Actions 被用户级禁用、CI 不会跑——CI 结论待解封后由盯守任务补跑 dispatch，本版不作 CI 表述。

## 一、本版内容（按批分组）

| # | 批 | 内容 | 定案 |
|---|---|---|---|
| 1 | 图区点按矩阵（c82f528，fix/image-area-tap-matrix） | 复发类根治：图区命中/分流收口新文件 MomentImageFace.swift 单点（ImageFaceHit 恒声明命中形 + resolve 纯函数分流 + 六入口 + Diag「IMG face tap」留痕）；六面（单图块/画廊瓦/画廊空瓦/画廊操作条/图文卡图区/图文行图区/附件单图面）× 空/成图/失败 × 常态/卡编辑态逐格达既有语义；图文行四态共用同一容器与命中（旧形态只成图分支挂手势、占位点按落容器退出手势即用户实报）；分支自带手势零残留；场景 image_area_tap_matrix 24 腿常设 | fix_image_area_tap_matrix.md |
| 2 | 卡编辑态蓝框三轴（7b994ea，fix/card-edit-chrome-lifecycle，两端） | 几何轴：蓝框半径收口 EditStroke 同心派生单点（面半径 + offset 3、手写半径表清零；拾起框 LiftFrame 逐字不动）；出现轴：谓词 isCardEditing 单点（七处散读收口、消费面裸读清零）；退出轴：exitCardEdit 六路收口（行点按汇聚 noteRowTap 手势 + 驱动面同体 / 容器 tap / 菜单 scrim / Esc / 完成胶囊 / 删除），旧形态点其他块恒退不出（用户实报）根治；Web editor.css 几何两格同式（gallery 半径 / image 占位规则） | fix_card_edit_chrome_lifecycle.md |
| 3 | 桥空态居中（9c00d5c，fix/bridge-nocalls-center） | 桥设置页最近调用空态「暂无调用」增满宽帧 + 文本居中（标题胶囊显式居中构造同式）；仅对齐，文案/字号/色/数据零改动；BC82-3 居中锁 | fix_bridge_recent_calls_cards.md §七 |

**不含**：小组件/iCloud/APNs（等个人 Developer 账号）、0.9.70/0.9.69 装机未闭格（续挂 §四并行自办）。

## 二、合并对账（逐项实测）

- **合并方式**：主 worktree 逐支 --no-ff 合并（合并提交：24d3743 桥居中 / 37ba800 点按矩阵 / 555c556 蓝框三轴）。文本冲突四文件：plan_selftest_coverage.md、verify_ios.sh、MomentBridgeUITest.swift、MomentApp.swift，逐项核对见下。
- **改号总账**：
  - verify_ios **[85] 双占**（TM85 点按矩阵 / CE85 蓝框）：按合并序 TM85 留 **[85]**、蓝框改 **[86] CE86**。同步面：组头回显、全部锁名（CE85-1/2→CE86-1/2、CE85-3/4→CE86-3/4、变量 CE85OUT/CE85BOUT）、ALL PASS 清单补 [86]、蓝框批报告全文组号引用。
  - 场景族 **EDT-65 双占**（点按矩阵 24 腿 / 蓝框两景）：点按矩阵留 **EDT-65**、蓝框改 **EDT-66**。同步面：自检矩阵增补注（蓝框行改 EDT-66、全集 159→160 行）、UITest 两景 grades + 段头注、CE86 锁内场景引用、蓝框批报告全文。
  - **B25-11 场景名集**：两线分别改至 21 / 22 景，合并后按真实并集改判终值 **二十三景**（基线 20 + image_area_tap_matrix + card_edit_chrome_lifecycle + card_edit_chrome_gallery），注释出处与 ok 文案同步改判；实跑目录普查通过（23 景名集恒等）。
- **解冲突取舍**（MomentApp.swift 五处）：
  - blockRow 驱动动作字典：两线各加动作，取**并集**（tapFace/tapTile/tapEmptyTile/tapAddBar + tap→noteRowTap），CE86「noteRowTap 调用 ≥2（手势 + 驱动面）」在合并树成立。
  - 四处旧图面手势（image 行级 / 画廊空瓦 / 画廊瓦 / 图文行 tapImageArea）：蓝框线在旧手势上做的 isCardEditing 谓词统一，被点按矩阵线的面根收口**取代、不回潮**——四处均取点按矩阵侧（imageFaceHit 单点），蓝框的编辑态语义（点图换图/点瓦换该张/点空瓦加图）已由 Face 分流 resolve（cardEditing 入参）同口径承载；TM85 自带手势零残留锁在合并树全过。
- **跨线机制收口**（组版根治一处）：MomentImageFace 五处读面（四入口 resolve + logFaceTap）直读 `cardEditBlockId == block.id`、绕过蓝框线的 isCardEditing 谓词单点——组版同步改走谓词（裸读双文件归零）；CE86-1/2 谓词普查面随之扩为**双文件合计**（主文件 `editor.isCardEditing(block.id)` 5 + Face `isCardEditing(block.id)` 5 = 10 ≥ 6；裸读零残留双文件同判，GA77/TM85 双文件普查同式）——锁面只宽不窄。
- **双线同名机制/符号对账**（合并后逐项恰一）：主文件 EditStroke / isCardEditing / enterCardEdit / exitCardEdit / noteRowTap / tapFaceAction / tapTileAction 各恰 1 定义；MomentImageFace.swift 内 ImageFaceRoute / ImageFaceHit / logFaceTap + 六入口各恰 1；主文件 `.imageFaceHit(` 合计恰 7（TM85-2 按 struct 归属 {1,2,3,1} 实测过）。
- **UniFFI 导出面**：合并树对基线 `git diff -- rust/crates/ffi` 零变更，bindgen 不需回拷、契约 checksum 不受影响（已核实）。
- **本机门对账**（合并树本机实跑）：verify_ios **788 ✓ / 2 ✗**，2 红全为产物陈旧类（ipa 早于源码、产物语言包未构建——tree 构建自解），源码面零红；新组 [85] TM85-1/2/3/5 + TM85-4 / [86] CE86-1/2 + CE86-3/4 / B25-11（二十三景）/ BC82-1/2/3 全过。verify_rustweb **181 ✓ / 0 ✗**（含蓝框 Web CSS 两格由 CE86-3/4 跨查在位）。
- **棘轮重算**（合并树实测）：CNT **406** / PRES **1408** / FLOOR **34**，与基线逐值一致、**零增量**，帽不调整。

## 三、验证

- **tree 冒烟 / ipa / Web 部署戳**：结果登记于组版回报（与 0.9.64–0.9.70 口径同：报告不再为此二次改动，以免破坏 bump 同笔不变量）。出包门 = smoke_ios.sh 全量（cargo test 全仓 → FFI 重建 → build → verify_ios 全量）全绿；组版前核 tree 的 macho-entitle 为现行版（md5 c2cf6bb7118512690c7692e0cc31014）、构建前清旧构建产物腾位（/data 95%+）。
- **Web 部署**：合并树 build.sh（默认 MOMENT_SQLITE=1、storage-worker 守卫、天气双 key staging 注入后 shred）→ Pages 部署 → verify_live 戳比对（LIVE == ARCHIVE）；CONTEXT.md 戳记同步笔随部署后补。

## 四、装机后桥自办清单（归主线装机后自跑；用户目检项单列）

1. **EDT-65 点按矩阵格**（fix_image_area_tap_matrix §六）：六面 × 空/成图/失败 × 常态/卡编辑态逐格**真实 tap**——编辑态点无图占位出选图器、点失败图可重选、常态点瓦进图片页/点图块开页；逐格以 Diag「IMG face tap <面> route=<路> edit=<0/1>」行判读到达层与分流正确性（图文行占位格为用户实报原格，首判）。
2. **EDT-66 蓝框三格**：① 半径目检——图片卡编辑态蓝框与卡面同心贴合（回读口径：格网面 22 + 同心 3 = 25、余面同式派生），无截图中「框角比图角圆一大截」；② 退出六路逐路——进编辑态后分别以点他行 / 点容器空白 / 菜单 scrim / Esc / 完成胶囊 / 删除该卡退出，逐路真达；③ 出现谓词格——不该出现的场景（常态浏览、文本编辑中、拾起中、菜单打开、图片页在场）蓝框恒不现，该出现的（卡编辑态当卡）恒现且不串相邻块。
3. **SET-06 空态居中目检**：桥设置页最近调用为空时「暂无调用」居中呈现（0.9.70 SET-06 卡片格同批续验）。
4. **0.9.70 未闭格续挂**（release_0.9.70.md §四）：状态栏四格（含 statusbar_band 带内玻璃仲裁格、latencyMs 实测）、EDT-62 重进零骨架、EDT-64 选图动效逐卡、玻璃 16 面纱复核、设置改名目检、顶行簇 Web 横屏格。
5. **0.9.69 未闭格续挂**（release_0.9.69.md 十项）：home_geometry 三格、带采样 src=pixel 终判、画廊操作条四断言、标题占位新量法、图文卡空态接缝、设置四栏序、归档胶囊、快照 drill、Web 横屏救援/浮动面/SVG 格。
