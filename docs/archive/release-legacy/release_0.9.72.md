# 组版报告 0.9.72（build 99）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


2026-11-29 组版。基线 1bec417（0.9.71，本地 = 远端）→ 五条线全并入 + 合并对账（改号/解冲突/跨线普查）+ 本 release 笔（与版本号 bump 同笔，CI 不变量）。本版主线：其一 0.9.71 装机桥验收遗留四项的探针/场景面根治（四项定性均为探针/场景缺陷、app 无缺陷）；其二用户 2026-11-29 四报——桥最近调用底部实心栏（限高面实测派生根治）、历史归档改日期卡片、图片添加门禁改判统一（长按进卡编辑态才可加图、防误触为设计本身）、卡骨架/占位面颜色统一卡面变量。合并坐标见 §二。

**推送状态**：组版全笔以钥匙串经典 PAT 快进推送（禁 force）；账号 flagged 期间 Actions 被用户级禁用、CI 不会跑——CI 补跑顺延解封后由盯守任务 dispatch（覆盖 8e96946..本版末笔），本版不作 CI 表述。

## 一、本版内容（按批分组）

| # | 批 | 内容 | 定案 |
|---|---|---|---|
| 1 | 桥验收遗留四项（548d7c2，fix/bridge-verify-followups，五笔） | ①EDT-63 step4 色调全 none：定性注册面地标共键（image.item 被五调用点共用裸 fid、封面与瓦面夺键/悬空）→ ItemImageView 加 anchorScope 分键（瓦裸键、封面 cover×2、链接 link、附件 att）+ follow 扫描限定裸键集 + tiles actual 分层读数；②EDT-62 占位格 2.7pt 恒偏：定性量法基线漂移（旧 p= 以占位串字体 advance 为宽基、caret 由字段现行字体治理）→ p= 改 TextKit 同基派生、几何串加 pf/ph 对照段、判据 ≤1.0 不动、app 落点不动；③EDT-66 第 2/3 卡进入超时：场景面 enter 前 ensureVisible 滚行入视口 + exclusive actual 改实测生成；④settings 步 5 surface_missing：桥步回根成败入断言 bridge_returned_to_root + 语言腿 ensureSettingsRoot 回根前置 | fix_bridge_verify_followups.md |
| 2 | 桥调用区安全区（ab0d947，fix/bridge-calls-safearea） | 底部实心栏根治：上限式 ScrollView（屏高 × 0.52）协商定高、首入可取上限值留空带（同根先例 = 编辑器菜单面板 fix_lift_spacing）→ 新文件 MomentCappedScroll.swift 共享限高构件（上限令牌单点 + 实测内容高派生帧高 renderedH == min(contentH, cap) 构造不变量、上限式协商路径退役）；桥面改走构件 + 三态回读键 + Diag 留痕；Diag 日志卡只迁令牌（值不变）；同型面全仓恰一处 | fix_bridge_calls_safearea.md |
| 3 | 历史归档日期卡片（a9a0741，feat/diag-archive-date-cards，两端） | 胶囊横流 → 一行一卡纵列（左日期戳、右当日总计条数、点入当日明细 route 不变）；紧缩格式器单点（原生 Fmt.count / Web diag::count_label 同式：<10000 原数、≥10000 x.xk 一位小数恒显、整数算术无浮点、边界表 Rust 侧实证 + cfg(test) 守）；计数口径一字未动；Web .diag-capsule 三规则退役清零 | feat_diag_archive_date_cards.md |
| 4 | 图片门禁统一（71cac99，fix/image-edit-gate-uniform，两端） | 用户改判钉死：分流两档（常态/卡编辑态）是设计本身——加/换图必须先经长按菜单进卡编辑态（防误触），原三语境直达方案整段撤销不入史。收口偏离两格：单图块无源常态直达例外谓词 emptyOpensPicker 删除（resolve 收二谓词体）、画廊退化无源瓦 .none 支不再强开空图片页；空态文案状态感知统一：非卡编辑态三面（图块/图文卡/画廊空瓦）统一新键 media.edit_add_hint（五语：长按编辑添加），旧两引导键整键删除（466→465）；Web 行为零偏离、只动文案键支 | fix_image_edit_gate_uniform.md |
| 5 | 卡骨架面供色统一（1b2f2db，fix/card-skeleton-face-color，两端） | 卡类块一切未成图/未填呈现面改引所在卡面同一变量：编辑器族引 T.contentBg、首页封面占位走玻璃合成（GlassCompositeFace 抽单点、GlassCard 改委托、GL80 全组零迁移）；原生十面（ItemImageView 双支/图文卡三面/画廊空瓦×2+操作条/视频两面/链接卡封面衬底+骨架封面）+ Web 七面同收 --glass-content-bg；fillSubtle2 两端删除清零；骨架文字线保留旧色（字形占位非面）、MdImageView 判外（非卡类块）两决定入报告 | fix_card_skeleton_face_color.md |

**不含**：小组件/iCloud/APNs（等个人 Developer 账号）、CI 补跑（等解封）、0.9.71 装机未跑格（结转 §四）。

## 二、合并对账（逐项实测）

- **合并方式**：主 worktree 逐支 --no-ff 合并（合并提交：3f5686a ①归档 / 650492d ②门禁 / 83a9d31 ③骨架 / db04a15 ④安全区 / 462f78f ⑤遗留四项），改号笔 8d65e2d、本 release 笔收尾。文本冲突：verify_ios.sh（④⑤两轮）、MomentApp.swift（⑤三处）、MomentBridgeUITest.swift（⑤一处）、plan_selftest_coverage.md（⑤一处），逐项核对见下。
- **改号总账**：
  - verify_ios **三组同号 [87]**（BF87 遗留四项 / CS87 安全区 / SK87 骨架）：按 **BF87 留 [87]、CS87→[88] CS88、SK87→[89] SK89** 拆连续三号。同步面：三组组头回显、全部锁名与变量（CS87OUT→CS88OUT 等）、ALL PASS 清单补 [88][89]、verify 内交叉注释（CAPF 取段来源 [88]、BC82 注释 [88]、IX83-5 注释 [89]）、MomentCappedScroll.swift 注释、自检矩阵 SET-06/EDT-67/像素取色三行、安全区与骨架两线报告组号引用（各加组版改号注）。改号后全仓 `[87]` 残留逐条核：均为 BF87 正引或「原 [87]」沿革注。
  - verify_rustweb：骨架线新 **§33** 与归档线 **§26 改判**（原胶囊锁同节改判）无冲突、无重号；合并树 §26 六项 + §33 一项全过。
  - 场景族无重号：EDT-65 改判一腿（不增行）、EDT-67 新增一行（骨架采样）、SET-06 补三态腿、SET-11 新增（归档目检），矩阵行数各线口径并集成立。
- **解冲突取舍**：
  - verify_ios.sh 尾部（④⑤）：三组 [87] 按 BF87/CS88/SK89 顺序并列、各组 if/fi 完整，组头改号随改号笔落。
  - MomentApp.swift（⑤）：ItemImageView 声明并集——骨架线 `glassFace` 与遗留线 `anchorScope` 两属性同存（注释各随其线）；首页两封面调用点（squareImageCard / memoRow）取**双参并集** `glassFace: true, anchorScope: "cover"`（声明序一致）——SK89「glassFace: true 恰 2」与 BF87-1「cover 恰 2」在合并树同时成立；链接/附件两调用点 anchorScope 由自动合并带入、与骨架线 CardBlockView 改面同文件共存。
  - MomentBridgeUITest.swift（⑤）：安全区线 bridgeCallsLayoutStep 与遗留线 ensureSettingsRoot 两 static func 并列共存（括号账按两分支原文核对：各自收尾 brace 与共享行对齐）。
  - plan_selftest_coverage.md（⑤）：头部增补注两段（门禁改判注 + 遗留四项增补注）并存。
- **跨线单点普查**（合并树实测）：
  - **构建文件登记**：app 目录 Swift 文件实数 **36**（基线 35 + 安全区线 MomentCappedScroll.swift；骨架线 GlassCompositeFace 为 MomentApp.swift 内抽件、非独立文件，不再 +1）。计数锁按实数 36：TM85-4（imageface 36 遍）、CS88-4（cappedscroll 36 遍 + .o ×2）合并树全过；DT46-6 构建接线集合对账过。
  - **i18n 深检**：scripts/i18n_deep_check.py 合并树全绿——**465 键**（466 − 旧两引导键 + 新键 media.edit_add_hint）、僵尸键零、占位符齐平、7c 豁免集不变。
  - **双 verify 本机对账**：verify_ios **792 ✓ / 2 ✗**（基线主仓 788 ✓ / 2 ✗；增量恰 +4 = BF87 两行 + CS88 一行 + SK89 一行；2 红与基线逐字同集 = ipa 陈旧 + 产物语言包，产物陈旧类、tree 构建自清）；verify_rustweb **ALL PASS（186 ✓）**。源码面零新增红。
  - **棘轮**：CNT 406 / PRES 1408 / FLOOR 34 合并树逐值同基线、零增量，帽不调整。
  - **UniFFI 导出面**：合并树对基线 `git diff -- rust/crates` 零变更，bindgen 不需回拷、契约 checksum 不受影响（已核实）。
  - **§8 wasm**：合并树 Web 构建实测于部署段登记（组版回报）；预算 4,236,535 不预动，超限按线同编译器归因、不静默抬。

## 三、验证

- **tree 冒烟 / ipa / Web 部署戳**：结果登记于组版回报（与 0.9.64–0.9.71 口径同：报告不再为此二次改动，以免破坏 bump 同笔不变量）。出包门 = smoke_ios.sh 全量（cargo test 全仓 → FFI 重建 → build → verify_ios 全量）全绿；构建前核 tree /data 余量（0.9.71 后约 1.3–1.4G、同水位已证够用）与 macho-entitle 现行版。
- **Web 部署**：合并树 build.sh（默认 MOMENT_SQLITE=1、storage-worker 守卫、天气双 key staging 注入后 shred）→ Pages 部署 → verify_live 戳比对（LIVE == ARCHIVE）；§8 wasm 实测对预算同笔登记；CONTEXT.md 戳记同步笔随部署后补。

## 四、装机后桥自办清单（归主线装机后自跑；用户目检项单列）

1. **EDT-63 gallery_add_append 复跑**（遗留①）：全九步、重点 step4 appended_tiles_render 转绿（actual 分层读数三瓦 img=true/fail=false/tone 目标值）；同键空间回归：gallery_items_follow 全步、image_block_seated_load integrity 格不回潮。
2. **EDT-62 title_center_geometry 复跑**（遗留②）：全四格、重点占位格转绿；**无论绿红回收 pf/phf 两值**（pf≠phf 证字体基差一档、附带观察转 DT 线；pf=phf 仍红则定性重开）；用户目检锚并行：新篇空标题光标在「无」字之前。
3. **EDT-66 cycle 三卡复跑**（遗留③）：image fid / image url / imgTextCard 三卡进入→半径 25.0 回读→退出全轴 + switch 格；card_edit_chrome_gallery 回归不变；退出余四路（Esc/完成胶囊/scrim/删块）与出现谓词格（删块撤销不重现）同批续跑（0.9.71 未跑格结转）。
4. **settings_surface_roundtrip 复跑**（遗留④）：全七步、重点步 4 bridge_returned_to_root 与步 5 语言腿全过；若步 4 红而步 5 经前置自愈过，另立桥页回根时序格。
5. **SET-06 三态 + 居中**（安全区线 + 0.9.71 结转）：桥调用布局步首跑——首入/页滚后/重入逐态 renderedH == min(contentH, cap)（容差 1.5）；底部实心栏不再出现（用户目检终判）；最近调用为空时「暂无调用」居中目检（BC82-3 锁在位、本格为目检补格）。
6. **SET-11 归档目检**（归档线）：一行一卡纵列、右计数与点入当日明细条数一致、大数紧缩呈现（≥10000 x.xk）。
7. **EDT-65 改判腿 + 门禁终判**（门禁线）：image_empty_normal 期望 none 复跑；逐格真实手指 tap——非卡编辑态点空图块/图文卡/画廊空瓦恒无动作且 Diag 记 route=none edit=0、卡编辑态逐面出选图器；空态文案五语目检（非编辑态三面示「长按编辑添加」对应译文、编辑态示点击添加类）。
8. **EDT-67 骨架采样**（骨架线）：桥截图逐面采样——编辑器各占位面比 contentBg 实色、首页封面加载面比玻璃合成、深浅两态、无灰/蓝灰 patch 残留；Web 部署后 tree 探针 getComputedStyle 取色与卡面同值补格。
9. **0.9.71 未跑格结转**：EDT-64 选图动效逐卡、statusbar_band 带内玻璃压深色图目检、快照 drill、home_geometry 余三格（img→txt ≈12 / 跨组 ≈51.5 / 底留白 ≈20）、图文卡空态接缝、Web 横屏三格。
