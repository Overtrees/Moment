# 文档体系盘点与精简重构方案（2026-12-16）

> 状态：归档（2026-12-16 阶段二执行收口后打包，执行账见第九节）
> **文档元信息**：状态【现行】· 适用端【双端】· 最近核对 2026-12-16
> 定位：全仓文档盘点结论与阶段二删并/修复的执行方案；阶段一只出方案，不删不并任何文件。
> 事实源：盘点数字以基线 main 969024a1 的文件系统与 git 历史实测为准；执行口径以 `DEVELOPMENT.md` 第七章（7.5 分层、7.7 生成纪律、7.8 结案即提炼）为准。
> 更新触发：已收口（2026-12-16 阶段二执行完毕，本文件移入 docs/archive/docs-governance/ 打包）。

## 本文目录

- 〇、结论先行
- 一、盘点方法与口径
- 二、现行层逐份判定
- 三、证据层与归档层盘点
- 四、目标结构
- 五、删并清单
- 六、索引与交叉链接修复清单
- 七、verify_docs 门禁注意点
- 八、阶段二执行顺序与验收
- 附录 A、逐份登记表
- 附录 B、打包链逐份清单
- 九、阶段二执行账

## 〇、结论先行

盘点基线 main 969024a1：全仓 Markdown **974 份、100,699 行**（行数按拆行计数；wc 口径 100,400，差为末行无换行文件）。分层账：

| 层 | 份数 | 行数 |
|---|---:|---:|
| 根目录 | 10 | 3,771 |
| docs/ 顶层 | 7 | 3,320 |
| docs/user/ | 6 | 373 |
| rust/ 模块内 | 9 | 935 |
| docs/reports/（证据层） | 795 | 72,509 |
| docs/archive/（归档层） | 147 | 19,791 |

盘点期间并行线新增并已提交：`docs/archive/docs-governance/redlines-audit-20261216.md`（289 行，红线盘点呈报账，合并落点由本线阶段二执行）、B 线 README 更新（bfb400ee）、A 线阶段回顾新期与 lessons 提炼稿（fb035470）。附录登记以基线为准 975 份（基线 974 + 红线盘点 1；A 线两文件在附录生成后提交，其落点与索引规划见第四节，逐份登记于阶段二补入）。

核心结论四条：

1. **结构不推翻，只补三笔账**。三级分层（现行/证据/归档）与生成式索引（`docs/DOCS.md` §三 + `scripts/gen_docs_index.py`）运行正常，基线时点 `scripts/verify_docs.sh` D1–D5 全绿。问题不在骨架，在三笔欠账：提炼断档（12-07→16 共 290 份新报告未过「结案即提炼」）、现行层状态漂移（`CONTEXT.md` iOS 状态停在 0.9.127、`CHANGELOG.md` iOS 账缺 1.0.1→现行）、已结链未打包（505 份 12-06 前报告仍占 reports）。
2. **建议处置量**：打包归档 **154 份**（12 条链）、删除 **3 份**、合并 **1 组**（同名分叉净删 1 份）、现行层修复 **13 份**文件、提炼补齐 3 处（`docs/WORKFLOW.md` §八、`DEVELOPMENT.md` 六章、`DESIGN.md`）。目标态：reports 795→637 份（恒定「在途 + 近一期」），archive 147→约 310 份（含新链 INDEX 9 份）。
3. **删除面刻意收窄**。按 `DEVELOPMENT.md` 7.8 删除判据（零引用且结论已承接的过程件），零入链的 355 份报告绝大多数是机制证据而非过程件，处置是打包与导航补齐，不是删除。删除候选仅 3 份，阶段二逐份过复核门，任一不满足即降级打包。
4. **阶段二有三个前置条件**（详见第八节）：A 线两文件落盘提交、红线盘点 B 类条目裁定、当前 D2 红项清零（现红全属并行线在途文件引用未落盘文件，非本方案引入）。

## 一、盘点方法与口径

逐份登记五字段（附录 A 全量）：路径、行数、最后修改提交日期（git log 逐文件取最近一笔，含合并提交）、入链数、价值判定。主题以各文件 H1 标题为准（`docs/DOCS.md` §三生成名录即 H1 原文，不二次概括）。

- **入链口径**：统计其他 Markdown 文件正文对该文件名的提及次数（按文件计），剔除 `docs/DOCS.md` §三生成名录（该段全量登记，不构成导航价值）与自引用。裸名计数有同名放大（README.md 等同名文件互计），只作相对判读，不作删除唯一判据；删除复核另按 D1/D2 口径逐份 grep（含代码注释与脚本面）。
- **价值判定四类**：现行（口径源，保留并对账）、证据（历史记录，原文不回改）、冗余（同文分叉或结论已被承接且无独立证据值）、低价值（过程快照，结论已承接）。证据层内部再分「保留（在途/近一期）」与「建议打包（已结链）」。
- **判定依据**：`DEVELOPMENT.md` 7.5（分层治理强度）、7.8（结案即提炼、已结链打包、删除判据）与 `docs/DOCS.md` 处置账两批先例（2026-12-02 盘点批、2026-12-06 精简批：删除 13 份零引用过程件、打包 8 链 74 份）。本方案是第三批，口径与前两批同源。

## 二、现行层逐份判定

现行层 33 份（根 10 + docs/ 顶层 8 + docs/user/ 6 + rust/ 9）。逐份判定与阶段二处置：

| 文件 | 行数 | 核对/修改 | 判定与阶段二处置 |
|---|---:|---|---|
| `CONTEXT.md` | 230 | 核对 12-07 | **最高优先修复**：当前状态节标题停在 12-07、iOS 现行写 0.9.127（实际已至 1.3.x 线），Web 戳已更新至 12-16 形成双端半更新漂移；重构波次节「待随下一生产戳部署」已过期、Phase 4 节「已 merge main」与「未合 main」同节矛盾。阶段二按主线当时版本账双端对账重写该节，过期句改记基线或删除 |
| `CHANGELOG.md` | 748 | 核对 12-07 | 保留，补账：Web 里程碑已至 12-16，iOS 里程碑停在 1.0.0（12-09），1.0.1→现行逐版账只在 release 报告。阶段二仿 0.9.54–84 分组索引形态补 iOS 分组账（里程碑逐条 + 逐版账指针） |
| `docs/WORKFLOW.md` | 1,050 | 核对 12-08 | 保留，修两处：§七标题「截至 2026-12-07」与队列门控逐条复核（PDF 阶段二条目已结改记）；§2.2 机位口径与 12-08 后机位裁定对账。§八提炼新链见第四节 |
| `PLATFORM.md` | 134 | 核对 12-02 | 保留：§三现行盘点表（12-07 对账、28 议题）逐条复核至 12-16，议题增删与归类变化入账 |
| `DEVELOPMENT.md` | 1,086 | 核对 12-07 | 保留，不拆分（红线总册 + 规范 + 教训 + 文档规范四合一为既有定案，第七章是本方案执行依据）。阶段二两笔合并：A 线 lessons 提炼稿并入六章（条号续编、按 6.x 主题归位）；红线盘点 A 类 16 条合并入第〇章红线总册与正文（净化规则句口径，编号统一校准），B 类 5 条待裁定后合并 |
| `DESIGN.md` | 282 | 核对 12-07 | 保留：核查 12-07 后 UI 定案是否已入（MD 样式融合、玻璃面黑边根治、搜索形态分流、Duo 大屏动态尺寸），未入者补入对应章节，报告只留指针 |
| `ARCHITECTURE.md` | 469 | 核对 12-07 | 保留：§三存储章按纯 SQLite 默认口径对账（双写与冷启对账节改记现行态：IDB 只留降级与救援入口） |
| `TESTING.md` | 442 | 核对 12-07 | 保留：§二脚本索引与 tests/ 实况逐项对账；量法定罪新例与桥景清单按 12-07 后新增场景补登 |
| `docs/DOCS.md` | 1,122 | 核对 12-08 | 保留：§二阶段回顾加 A 线新期、主题链补 12-07→16（以 A 线回顾过账结果为据）、历史链归档节补新链、头部「四期阶段回顾」改五期；处置账新增 2026-12-16 批；§三打包/删除后脚本重生成（禁止手改） |
| `docs/REGISTRY_CHECKLIST.md` | 41 | 核对 12-04 | 保留，补元信息：现头置块为「状态· 适用端·」无值形态，且不在 D5 现行层清单内（漏检）。阶段二补值并入 D5 清单 |
| `docs/archive/docs-governance/redlines-audit-20261216.md` | 289 | 12-16 新增 | 呈报账（并行线已提交）：元信息同为无值形态、不在 D5 清单。阶段二合并入红线总册后，本文件移入 docs/archive/docs-governance/ 打包；合并前先补元信息值 |
| `PUSH.md` | 8 | 核对 12-06 | 保留跳转页：推送流程已并入 `docs/WORKFLOW.md` 3.7，本页只防旧引用断链。删除收益为 8 行、代价为全仓改指，不删 |
| `README.md` / `README.en.md` | 184 / 183 | B 线已更新 | B 线已提交更新（bfb400ee），本线不动正文；阶段二只核 `docs/DOCS.md` §一/§二链接与 B 线新版一致。用户向形态（无状态行）由 D5 守 |
| `docs/retrospect-2026-11-21-27.md` | 243 | 核对 12-02 | 证据保留，正文不回改 |
| `docs/retrospect-2026-11-25-12-02.md` | 201 | 核对 12-02 | 证据保留。注：与上期区间重叠 11-25→27，属承接写法（上期主体落地、本期收敛），索引层不另注 |
| `docs/retrospect-2026-12-02-03.md` | 116 | 核对 12-03 | 证据保留，补元信息并入 D5 清单。承接链断点：下期 `docs/retrospect-2026-12-03-06.md` 自述「承上期」指向 11-25→12-02 期，跳过本期；正文不回改，阶段二在 `docs/DOCS.md` §二索引注补承接说明（本期为 12-02→03 过渡小期，下期承接以本期为据） |
| `docs/retrospect-2026-12-03-06.md` | 258 | 核对 12-06 | 证据保留 |
| `docs/user/guide.md` 等 6 份 | 373 合计 | — | 保留：阶段二核功能口径与现行实现一致（附件/备份无上限、纯 SQLite、搜索形态），中英同改 |
| rust/apps/storage-worker/PHASE2_REPORT.md 等 3 份 | 559 合计 | 核对 12-02 | 证据保留（状态，模块内历史报告，7.5 口径） |
| rust/apps/storage-worker/DEVICE_GATE_CHECKLIST.md | 64 | 核对 12-02 | **复核存续**：状态的真机检查清单，纯 SQLite 已默认上线后测试站是否仍存续待阶段二核实；存续则更新核对日期，退役则改并在 `docs/DOCS.md` §二改注 |
| rust/apps/ios/spike/SPIKE.md、rust/apps/sqlite-spike/SPIKE_REPORT.md | 186 合计 | 核对 12-02 | 证据保留 |
| rust/apps/ios/app/icon-src/README.md | 45 | 核对 12-15 | 现行保留 |
| rust/crates/core/tests/fixtures/README.md | 39 | 核对 12-02 | 现行保留 |
| rust/apps/ios/tools/accord/README.md | 41 | 核对 12-15 | 现行保留，补元信息并入 D5 清单；`docs/DOCS.md` §二模块内说明未登记本文件，阶段二补登记 |

现行层共性问题三项：

1. **元信息游离**：4 份文件头置块为「状态· 适用端·」无值形态且不在 D5 清单内（`docs/REGISTRY_CHECKLIST.md`、`docs/retrospect-2026-12-02-03.md`、rust/apps/ios/tools/accord/README.md、`docs/archive/docs-governance/redlines-audit-20261216.md`），D5 漏检。阶段二补值 + 入清单，漏检面清零。
2. **核对日期停滞**：现行层多数核对日期停在 12-02→12-08，而内容已多轮增补（`CONTEXT.md` 内容至 12-16、核对仍标 12-07）。阶段二对账后逐份更新核对日期。
3. **状态单点漂移**：项目状态以 `CONTEXT.md` 为单点（`docs/WORKFLOW.md` §七自述不复述），但 `CONTEXT.md` iOS 面未跟随版本推进，单点本身过期。阶段二对账后，§七标题日期与 `CONTEXT.md` 同步更新。

## 三、证据层与归档层盘点

### 3.1 reports 构成

795 份、72,509 行。按文件名前缀：fix 371、release 103（0.9.x 80 份 + 1.x 23 份）、audit 67、impl 56、feat 29、deploy 28、refactor 25、plan 13、其余小前缀 99。按最后修改时代：12-06 前 505 份、12-07 后 290 份。行数分布：≤20 行 52 份（以 1.x release 合流账短报告为主，属近一期证据，不处置）、≤40 行 183 份。

入链账（剔除 §三生成名录）：零入链 355 份（全在 reports）、入链 1 次 288 份。零入链的成因分两类：12-07 后 290 份新报告的主题链导航未补（提炼断档，见 3.3）；12-06 前 143 份旧报告从未被主题链挂接（打包后由链 INDEX 承接导航）。

### 3.2 archive 构成

147 份、19,791 行，16 条链。15 链有链首 INDEX.md（沿革 + 现行口径承接点 + 链内清单形态齐备）；**audit-full-parts 链无 INDEX**（5 份原始分片 part_A–E），是归档层唯一导航缺口，阶段二补 INDEX 并并入同源的 reports 侧 audit_full 族 7 份（11-27 分面汇总 a–e + 两份 dated 总报告），INDEX 注明两层关系（原始分片与分面汇总同源）。

同名分叉一处：fix_seed_set_first_memo_removed_20261202 在 reports（68 行）与 archive/seed（57 行）各一份，reports 版多第 6 节 Web 单独部署账，是超集版；archive 版为打包时旧版。两份同名使裸名引用歧义、§三名录重复登记。阶段二合并处置（见 5.3）。

### 3.3 提炼断档（本轮主问题）

`DEVELOPMENT.md` 7.8 立于 12-06，要求结案即提炼、回顾逐份过账、已结链打包。12-06 处置账后 10 天：reports 461→795 份（+334，其中最后修改在 12-07 后 290 份），期间无新处置批、无新链打包、阶段回顾未续期、`docs/DOCS.md` §二主题链停在 12-06 口径（如 Web 合流链仍写生产戳 8af50a7820、MD 双态链仍引 release_0.9.126）。结论再次只活在单篇报告——与 7.8 立规时同型。A 线新期回顾（12-07→16）逐份过账是本轮提炼的输入，阶段二据其「已提炼/已归档/仍在途」标记执行打包与导航补齐，不另起过账。

### 3.4 低价值与冗余判定

按 7.8 判据逐类核：

- **过程快照（删除候选 3 份）**：停线进度落盘、尾巴清零过程账、文档文本审计——结论均已有承接点，逐份见 5.2。
- **同名分叉（合并 1 组）**：见 3.2。
- **不删的零入链旧报告**：143 份中绝大多数为 fix/impl/audit 机制证据（如 11-24 确诊四份、B 批数据面根治、PDF 自绘定因组），零入链只说明导航未挂，不说明无证据值。12-06 处置账先例同口径：study_e17_start 等三份因有证据层引用明确保留。本轮对这类文件只做打包与 INDEX 导航，不删原文。
- **标题质量**：§三名录描述即 H1 原文。全量 H1 存在且无重复（除同名分叉一对）；README 双版无 H1（HTML 头形态，不在生成面，不处置）。

## 四、目标结构

骨架不变（简洁明了的判据是单点维护而非文件更少）：

- **现行层**：根 10 份 + docs/ 顶层 + docs/user/ 6 份 + rust/ 模块内说明。稳态 33 份：A 线回顾新期入 docs/ 顶层（状态，与既有四期同形态，区间 12-07→16 与上期 12-03→06 无重叠无缺口）；A 线 lessons 提炼稿为中转件，合并入 `DEVELOPMENT.md` 六章后移入 docs/archive/docs-governance/ 打包；红线盘点同理合并后打包。本方案文件执行收口后同入该链。`PUSH.md` 跳转页保留。
- **可复用条目四归宿**（操作调优/修复链路的提炼落点，单点维护、报告只留指针）：链形与操作步骤入 `docs/WORKFLOW.md` §八；机制教训（现象→根因→规矩）入 `DEVELOPMENT.md` 六章；量法与探针纪律入 `TESTING.md`；UI/UX 定案入 `DESIGN.md`。版本与合流账入 `CHANGELOG.md`。阶段二提炼清单：`docs/WORKFLOW.md` §八候选新链（键盘白角采样面判别链、搜索久置脱钩链、几何落定补推链、真机照片/日志判读链——逐项以 A 线 lessons 为源定稿，条号续 8.18）；`DEVELOPMENT.md` 六章接收 lessons 新条（条号续编）；`DESIGN.md` 补定案核查（见第二节）。
- **证据层**：reports 恒定「在途 + 近一期」。本轮打包后 637 份，其中 12-07 后近一期 290 份待 A 线过账后于下一处置批再打包已结链；12-06 前未打包部分为单点修复证据（fix 主体），按主题链结案节奏滚动打包，不设一次性清零目标。
- **归档层**：按链打包、链首 INDEX 全覆盖（补 audit-full-parts），`docs/DOCS.md` §二历史链归档节逐链挂接现行口径承接点。
- **A 线/B 线落点**：A 线回顾新期落 docs/ 顶层、lessons 落 docs/ 顶层作中转（合并后打包），两者的索引登记在 `docs/DOCS.md` §二阶段回顾节与工程治理节，D5 清单同步增补（见第七节）；B 线 README 已落根目录，索引位置不变（§一门面条目）。

## 五、删并清单

每份处置留账：原路径→去向→理由。打包移动不改名（裸名引用不断链），路径形引用同步改指（见第六节）。每条链执行前过结案核对门：现行口径承接点在长期文档在位、链内无在途未结项（真机终判未报者视为在途，不打包）。

### 5.1 打包归档（154 份，12 链）

| 链 | 份数 | 去向 | 理由与结案核对门 |
|---|---:|---|---|
| release-legacy | 87 | docs/archive/release-legacy/（新链 + INDEX） | release_0.9.* 80 份全结案（12-06 处置账已登记 27 份候选未执行，本轮扩至全部 0.9.x）；merge_09114–119 合流账 6 份与 verify_0.9.108 装机验证 1 份同链。`CHANGELOG.md` 分组索引承接版本账；D4 只查 reports 现行版，打包不触门。release_1.* 23 份留 reports（近一期） |
| bg | 17 | docs/archive/bg/（新链 + INDEX） | 背景子系统多轮根治至整面重构与根单源收口，`CONTEXT.md` 已记「不再另线」；PDF 背景一件归 pdf 链不在此列。核对门：INDEX 注明现行口径承接点（`DESIGN.md`/`CONTEXT.md` 背景条） |
| deploy-web | 10 | docs/archive/deploy-web/（新链 + INDEX） | 12-06 前部署批（批一至批八、合流批、scrolltrace），生产戳均已被后续戳取代，里程碑入 `CHANGELOG.md`。12-07→09 的 18 份待 A 线过账后第二批打包 |
| diagnose | 9 | docs/archive/diagnose/（新链 + INDEX） | 11-24 前后确诊组，定因结论均被后续 fix 承接；INDEX 逐份注承接报告名 |
| hashtag | 8 | docs/archive/hashtag/（新链 + INDEX） | hashtag 胶囊/去 #/全链映射 12-04→05 收口；核对门：阶段二核 Web 面在途项（12-06 主题链曾记在途）已结，含游程 todo/hashtag 一件的承接注 |
| audit-full | 7 | 并入 docs/archive/audit-full-parts/ + 补 INDEX | audit_full 族（11-27 分面 a–e、11-27 与 11-29 总报告）与归档分片同源；全面审计结论已被后续审计轮次与现行层承接。INDEX 注明原始分片/分面汇总两层关系 |
| repay | 5 | docs/archive/repay/（新链 + INDEX） | 补丁债偿还五批，已偿还结案 |
| gesture-avatar | 4 | docs/archive/gesture-avatar/（新链 + INDEX） | 手势页头像条双端落地与首页头像派生，12-04 收口 |
| editor-tap | 4 | docs/archive/editor-tap/（新链 + INDEX） | 落焦/点按立会话/选区拖动仲裁旧机制，已被 12-05 游程化机制整替承接；INDEX 注明承接机制与现行口径（`ARCHITECTURE.md` 编辑器章） |
| weather | 1 | 并入 docs/archive/weather/ | fix_web_weather_inject（12-01）为天气链遗漏件，补入既有链 |
| landing | 1 | 并入 docs/archive/landing/ | proposals_optimization 为总落码清单材料件（landing_plan 正文引用），补入既有链 |
| docs-governance | 1 | 并入 docs/archive/docs-governance/ | audit_specs_report 为 12-02 文档治理批材料件，补入既有链；`scripts/verify_docs.sh` 豁免表中以其为源文件的条目路径同步改指 |

登记候选、本轮不执行：pdf 链 19 份（iOS 面真机终判未报，链未全结）；deploy 12-07→09 共 18 份（待 A 线过账）；splash/seed/undo 残留（12-09 后近一期在途，seed 正文改版待做项在途）；12-07 后全部主题链（待 A 线回顾逐份标「已提炼/已归档/仍在途」后定）。

### 5.2 删除（3 份）

逐份复核门（任一不满足即降级打包）：全仓 grep（Markdown + 代码注释 + 脚本 + 断言面）零引用、结论承接点点名在位、处置入 `docs/DOCS.md` 处置账。

| 原路径 | 理由 | 承接点 |
|---|---|---|
| docs/reports/audit_exit_bounce_progress.md | 2026-11-23 停线版排查进度快照，自述为仓外取证文件落盘摘要；退出过渡弹跳后续已根治 | 后续根治报告（阶段二点名）；同步清理 `scripts/verify_docs.sh` 豁免表中以其为源文件的一条 |
| docs/reports/fix_tails_cleanup_20261204.md | 尾巴清零批过程账：桥景清理、英文版补齐、索引评估补全三项均已落地 | 英文版三页在 docs/user/、索引评估补全见 docs/archive/docs-governance/ 链 |
| docs/reports/doc_text_audit_20261207.md | 文档文本审计（12-07），结论由本轮盘点承接 | 本方案 + 阶段二处置账 |

### 5.3 合并（1 组）

fix_seed_set_first_memo_removed_20261202 同名分叉：reports 版（68 行，含第 6 节 Web 单独部署账）为超集，archive/seed 版（57 行）为打包时旧版。处置：reports 版移入 docs/archive/seed/ 替换旧版（同名覆盖，git 历史可溯两版），reports 侧原文件随移出消除。净删 1 份，同名歧义与 §三重复登记清零；seed 链 INDEX 条目不变（文件名未变）。

### 5.4 保留但修复

现行层 13 份文件修复见第二节逐份处置（`CONTEXT.md`、`CHANGELOG.md`、`docs/WORKFLOW.md`、`PLATFORM.md`、`DEVELOPMENT.md`、`DESIGN.md`、`ARCHITECTURE.md`、`TESTING.md`、`docs/DOCS.md`、`docs/REGISTRY_CHECKLIST.md`、rust/apps/storage-worker/DEVICE_GATE_CHECKLIST.md、rust/apps/ios/tools/accord/README.md、docs/user/ 六份口径核）。证据层原文一律不回改（7.5），含 35 份带「待合入」等时点标记的报告——标记为落笔时点状态，提炼时以现行层为准，不逐份回改。

## 六、索引与交叉链接修复清单

1. **§三重生成**：打包/删除/合并全部落盘后跑生成脚本重写 `docs/DOCS.md` §三，禁止手改（D3 逐字对账）。新链 INDEX 的 H1 须在位（生成器无 H1 报错）。
2. **路径形引用改指**：打包移动后，逐份 grep 被移文件的路径形引用（docs/reports/ 前缀形）改指归档新址；裸名反引号引用因不改名不断链，不动。12-06 先例：74 份移动同步改指 18 个文件。预计本轮改指面同量级，阶段二以 grep 实测清单为准逐处销账。
3. **§二导航补齐**：主题链节按 A 线过账结果补 12-07→16 链（链尾结论报告 + 长期文档承接点）；历史链归档节补 12 条新链条目；阶段回顾节加第五期并补 12-02→03 期承接注；工程治理节补 lessons 合并落点注；模块内说明补 accord 登记。
4. **处置账**：`docs/DOCS.md` 新增 2026-12-16 批处置账（打包/删除/合并逐份账、提炼补齐账、现行层对账账），格式沿前两批。
5. **豁免表同步**：删除 audit_exit_bounce_progress 后清理 `scripts/verify_docs.sh` 豁免条目一条；audit_specs_report 移入归档后，豁免表中以其为源文件的 6 条路径改指新址。新增豁免（如红线盘点仓外引用改豁免）逐条登记理由。
6. **链 INDEX 形态**：新链 INDEX 沿既有形态（归档标注行在头 6 行内、沿革、现行口径承接点、链内清单），D5 对归档层逐份查状态标注，INDEX 亦在查面。

## 七、verify_docs 门禁注意点

门禁脚本 `scripts/verify_docs.sh`（D1–D5），生成器 `scripts/gen_docs_index.py`。阶段二须全过，逐项注意点：

- **D1 链接（154 条相对链接）**：移动文件破坏相对链接目标。改指清单以 D1 报错逐条销账；带锚点链接另查锚点命中（现 0 条锚点链接，新增链接避免锚点形）。
- **D2 反引号引用（2,455 处）**：裸名按全仓文件名判存在（移动不改名安全、改名危险）；路径形按实际路径判。删除前逐份 grep 本口径。**当前 D2 为红**：红项全属并行线在途文件（红线盘点引用仓外记忆文件与未落盘的 lessons 稿、A 线回顾引用未落盘报告）。阶段二前置处置：lessons 落盘后其引用自愈；仓外记忆文件引用改纯文本表述或入豁免表登记理由（二选一，阶段二定）；A 线回顾所引报告落盘或改指。本方案文件自身零新增 D2 违规（未来文件与拟建目录均以非引用形态书写）。
- **D3 §三生成一致性**：§三禁止手改；任何 reports/archive 增删移后重跑生成。契约环境交叉比要求生成器确定性，本轮不改生成器分组口径（新链归档段按文件名排序自动跟随）。负对照：手改 §三一行应判红、重生成复绿，阶段二验收时实跑。
- **D4 release 一致性**：现行版 release 报告必须留在 reports（1.x 23 份不打包）；0.9.x 打包不触 D4（只查 reports 内 release 命名与现行版在位）。阶段二执行时以当时现行版为准复核。
- **D5 文档结构**：现行层清单在脚本内硬编码 29 份。阶段二须同步增补 6 份（`docs/REGISTRY_CHECKLIST.md`、`docs/retrospect-2026-12-02-03.md`、rust/apps/ios/tools/accord/README.md、红线盘点合并前、A 线回顾新期、A 线 lessons 中转期），并给 4 份无值元信息补值；改脚本属文档门禁面，执行前经协调者确认。证据/归档层每份头 6 行须有状态标注，新 INDEX 同守。用户向 8 份不得有状态行（B 线 README 已守）。现行长文（>200 行）须有本文目录，`CONTEXT.md` 等对账后行数变化逐份复核。
- **本方案文件合规**：落 docs/ 顶层，不在 D5 清单与生成面内；自带规范元信息与本文目录，阶段二增补 D5 清单时可直接入册；执行收口移入归档链后，D5 按归档层口径查其状态标注（移入时补归档标注行）。

## 八、阶段二执行顺序与验收

前置条件（协调者发「执行阶段二」时核）：A 线回顾新期与 lessons 稿落盘提交；红线盘点 B 类 5 条裁定；B 线 README 定稿（已提交，核无后续改动）。

执行顺序（每步后跑 `scripts/verify_docs.sh`，红项当步销账不攒批）：

1. **D2 清红**：lessons 落盘自愈一项；红线盘点仓外引用处置；A 线回顾引用落盘核对。验收：D2 全绿。
2. **元信息与 D5 清单**：4 份补值、清单增补 6 份。验收：D5 全绿且漏检面清零（清单外现行层文件为零）。
3. **现行层对账**：`CONTEXT.md` 状态重写 → `CHANGELOG.md` 补账 → `docs/WORKFLOW.md` §七与 §2.2 → `PLATFORM.md` 盘点表 → `DESIGN.md`/`ARCHITECTURE.md`/`TESTING.md` 核查补入 → docs/user/ 口径核。逐份更新核对日期。验收：双端状态与版本账三处（`CONTEXT.md`、`CHANGELOG.md`、release 报告）一致。
4. **提炼合并**：lessons 并入 `DEVELOPMENT.md` 六章；红线 A 类（及已裁定 B 类）合并入红线总册与正文；`docs/WORKFLOW.md` §八新链落稿。验收：四归宿各条有报告指针、报告侧不回改。
5. **打包移动**：12 链逐链执行（结案核对门→移动→INDEX→路径形引用改指→`docs/DOCS.md` §二挂链）。验收：每链 D1/D2 全绿、链内文件数与附录 B 对账一致。
6. **删除与合并**：3 份删除逐份过复核门后删（不满足降级打包并登记）；seed 同名合并。验收：D1/D2 全绿、豁免表同步完成。
7. **索引收口**：§三重生成、§二主题链与归档节补齐、处置账新增批、本方案文件移入 docs/archive/docs-governance/ 并补归档标注。验收：`scripts/verify_docs.sh` D1–D5 全绿 + D3 负对照实跑（手改判红/重生成复绿）+ 份数对账（reports 637、archive 约 310、现行层 33，以执行时实测为准并入处置账）。

回滚：打包与删除均为 git 可溯操作；任一步门禁无法清零时停在该步回报，不跨步攒红。

## 附录 A、逐份登记表

字段：路径、行数（拆行计数）、最后修改提交日期、入链数（剔除 `docs/DOCS.md` §三名录与自引用）、判定。基线 969024a1 共 974 份，附录含盘点期间新增红线盘点 1 份，合计 975 份。

### A.1 现行层（33 份，含盘点期间并行线新增 1 份）

| 路径 | 行数 | 最后修改 | 入链 | 判定 |
|---|---:|---|---:|---|
| ARCHITECTURE.md | 469 | 2026-12-09 | 21 | 现行·保留（阶段二对账存储章） |
| CHANGELOG.md | 748 | 2026-12-16 | 17 | 现行·保留（补iOS分组账） |
| CONTEXT.md | 230 | 2026-12-16 | 47 | 现行·保留（状态双端对账重写） |
| DESIGN.md | 282 | 2026-12-08 | 30 | 现行·保留（补12-07后定案） |
| DEVELOPMENT.md | 1086 | 2026-12-09 | 35 | 现行·保留（lessons并入六章） |
| PLATFORM.md | 134 | 2026-12-08 | 12 | 现行·保留（盘点表对账） |
| PUSH.md | 8 | 2026-12-06 | 7 | 归档·保留跳转页 |
| README.en.md | 184 | 2026-12-16 | 9 | 现行·B线在改（本线不动） |
| README.md | 188 | 2026-12-16 | 19 | 现行·B线在改（本线不动） |
| TESTING.md | 442 | 2026-12-16 | 56 | 现行·保留（脚本索引对账） |
| docs/DOCS.md | 1122 | 2026-12-16 | 655 | 现行·保留（补链+处置账+重生成） |
| docs/REGISTRY_CHECKLIST.md | 41 | 2026-12-06 | 9 | 现行·保留（补元信息+入D5清单） |
| docs/WORKFLOW.md | 1050 | 2026-12-15 | 32 | 现行·保留（§七对账+§八提炼） |
| docs/archive/docs-governance/redlines-audit-20261216.md | 289 | 2026-12-16 | 0 | 现行·保留（阶段二合并入红线总册后打包docs-governance） |
| docs/retrospect-2026-11-21-27.md | 243 | 2026-12-02 | 7 | 证据·保留 |
| docs/retrospect-2026-11-25-12-02.md | 201 | 2026-12-02 | 6 | 证据·保留 |
| docs/retrospect-2026-12-02-03.md | 116 | 2026-12-03 | 1 | 证据·保留（补元信息+入D5清单） |
| docs/retrospect-2026-12-03-06.md | 258 | 2026-12-06 | 1 | 证据·保留 |
| docs/user/data-safety.en.md | 66 | 2026-12-06 | 6 | 现行·保留（核功能口径） |
| docs/user/data-safety.md | 67 | 2026-12-06 | 11 | 现行·保留（核功能口径） |
| docs/user/guide.en.md | 69 | 2026-12-06 | 6 | 现行·保留（核功能口径） |
| docs/user/guide.md | 70 | 2026-12-06 | 9 | 现行·保留（核功能口径） |
| docs/user/troubleshooting.en.md | 50 | 2026-12-04 | 6 | 现行·保留（核功能口径） |
| docs/user/troubleshooting.md | 51 | 2026-12-04 | 10 | 现行·保留（核功能口径） |
| rust/apps/ios/app/icon-src/README.md | 45 | 2026-12-16 | 19 | 现行·保留 |
| rust/apps/ios/spike/SPIKE.md | 44 | 2026-12-02 | 2 | 证据·保留 |
| rust/apps/ios/tools/accord/README.md | 42 | 2026-12-16 | 19 | 现行·保留（补元信息+入D5清单+DOCS补登记） |
| rust/apps/sqlite-spike/SPIKE_REPORT.md | 142 | 2026-12-02 | 6 | 证据·保留 |
| rust/apps/storage-worker/DEVICE_GATE_CHECKLIST.md | 64 | 2026-12-02 | 3 | 现行·复核存续 |
| rust/apps/storage-worker/PHASE2_REPORT.md | 219 | 2026-12-02 | 3 | 证据·保留 |
| rust/apps/storage-worker/PHASE3_DESIGN.md | 192 | 2026-12-02 | 5 | 证据·保留 |
| rust/apps/storage-worker/PHASE3_REPORT.md | 148 | 2026-12-02 | 4 | 证据·保留 |
| rust/crates/core/tests/fixtures/README.md | 39 | 2026-12-16 | 19 | 现行·保留 |

### A.2 证据层 docs/reports（795 份）

| 路径 | 行数 | 最后修改 | 入链 | 判定 |
|---|---:|---|---:|---|
| docs/reports/align_card_face_text_image_20261204.md | 94 | 2026-12-04 | 0 | 证据·保留（在途/近一期） |
| docs/reports/atom_fidelity_20261209.md | 75 | 2026-12-09 | 1 | 证据·保留（在途/近一期） |
| docs/reports/atomize_ios_except_table_20261212.md | 97 | 2026-12-12 | 0 | 证据·保留（在途/近一期） |
| docs/reports/attach_queue_20261208.md | 87 | 2026-12-08 | 0 | 证据·保留（在途/近一期） |
| docs/reports/audit2_editor.md | 172 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/audit2_home.md | 181 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/audit2_image_misc.md | 123 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/audit2_settings.md | 102 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/audit_band_diff_45b5b46.md | 188 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/audit_canvas_focus_gesture.md | 83 | 2026-12-02 | 0 | 证据·建议打包（editor-tap链） |
| docs/reports/audit_confirm_bottom_bar.md | 187 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/audit_detail_diag_ops.md | 64 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/audit_detail_editor_blocks.md | 97 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/audit_detail_editor_layers.md | 146 | 2026-12-08 | 1 | 证据·保留（在途/近一期） |
| docs/reports/audit_detail_home.md | 144 | 2026-12-02 | 6 | 证据·保留（在途/近一期） |
| docs/reports/audit_detail_image_page.md | 48 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/audit_detail_settings.md | 165 | 2026-12-02 | 3 | 证据·保留（在途/近一期） |
| docs/reports/audit_dev_dimensions_20261203.md | 525 | 2026-12-03 | 4 | 证据·保留（在途/近一期） |
| docs/reports/audit_diag_decision_coverage.md | 176 | 2026-12-02 | 3 | 证据·保留（在途/近一期） |
| docs/reports/audit_diag_web_remnants_20261204.md | 89 | 2026-12-04 | 0 | 证据·保留（在途/近一期） |
| docs/reports/audit_drag_pickup_round3.md | 130 | 2026-12-02 | 3 | 证据·保留（在途/近一期） |
| docs/reports/audit_editor_deep.md | 346 | 2026-12-06 | 10 | 证据·保留（在途/近一期） |
| docs/reports/audit_editor_full.md | 222 | 2026-12-02 | 5 | 证据·保留（在途/近一期） |
| docs/reports/audit_editor_inline_20261211.md | 260 | 2026-12-11 | 1 | 证据·保留（在途/近一期） |
| docs/reports/audit_editor_ios_md_20261211.md | 150 | 2026-12-11 | 1 | 证据·保留（在途/近一期） |
| docs/reports/audit_editor_ios_plain_20261211.md | 181 | 2026-12-11 | 1 | 证据·保留（在途/近一期） |
| docs/reports/audit_editor_menu_uiux.md | 137 | 2026-12-02 | 0 | 证据·保留（在途/近一期） |
| docs/reports/audit_editor_state_report.md | 176 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/audit_editor_web_20261211.md | 158 | 2026-12-11 | 2 | 证据·保留（在途/近一期） |
| docs/reports/audit_exit_bounce_progress.md | 185 | 2026-12-02 | 0 | 低价值·建议删除（阶段二复核门） |
| docs/reports/audit_export_fidelity_20261203.md | 169 | 2026-12-03 | 4 | 证据·保留（在途/近一期） |
| docs/reports/audit_export_md_fidelity_20261205.md | 97 | 2026-12-05 | 1 | 证据·保留（在途/近一期） |
| docs/reports/audit_export_web_sync_20261203.md | 104 | 2026-12-03 | 0 | 证据·保留（在途/近一期） |
| docs/reports/audit_external_review_verify_20261203.md | 84 | 2026-12-03 | 4 | 证据·保留（在途/近一期） |
| docs/reports/audit_full_2026-11-27.md | 139 | 2026-12-02 | 4 | 证据·建议打包（audit-full-parts链） |
| docs/reports/audit_full_20261129.md | 335 | 2026-12-02 | 3 | 证据·建议打包（audit-full-parts链） |
| docs/reports/audit_full_a_home.md | 122 | 2026-12-02 | 1 | 证据·建议打包（audit-full-parts链） |
| docs/reports/audit_full_b_editor.md | 239 | 2026-12-02 | 3 | 证据·建议打包（audit-full-parts链） |
| docs/reports/audit_full_c_settings.md | 495 | 2026-12-02 | 2 | 证据·建议打包（audit-full-parts链） |
| docs/reports/audit_full_d_media.md | 53 | 2026-12-02 | 1 | 证据·建议打包（audit-full-parts链） |
| docs/reports/audit_full_e_platform.md | 366 | 2026-12-02 | 2 | 证据·建议打包（audit-full-parts链） |
| docs/reports/audit_gaps_report.md | 165 | 2026-12-02 | 0 | 证据·保留（在途/近一期） |
| docs/reports/audit_gesture_preview_multiselect_20261203.md | 62 | 2026-12-03 | 0 | 证据·保留（在途/近一期） |
| docs/reports/audit_home_other_deep.md | 237 | 2026-12-06 | 14 | 证据·保留（在途/近一期） |
| docs/reports/audit_image_first_entry_flash.md | 163 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/audit_independent_columns.md | 102 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/audit_ios_home_search_chain_20261215.md | 30 | 2026-12-15 | 0 | 证据·保留（在途/近一期） |
| docs/reports/audit_katex_eval.md | 164 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/audit_landscape_wide.md | 120 | 2026-12-06 | 5 | 证据·保留（在途/近一期） |
| docs/reports/audit_markdown_full.md | 127 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/audit_md_interaction_chain_20261207.md | 173 | 2026-12-07 | 0 | 证据·保留（在途/近一期） |
| docs/reports/audit_md_menu_census_20261205.md | 396 | 2026-12-05 | 1 | 证据·保留（在途/近一期） |
| docs/reports/audit_md_preview.md | 215 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/audit_native_diag_rescue.md | 94 | 2026-12-02 | 4 | 证据·保留（在途/近一期） |
| docs/reports/audit_native_icloud_plan.md | 235 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/audit_native_launch_crashsurface.md | 99 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/audit_native_motion.md | 70 | 2026-12-02 | 0 | 证据·保留（在途/近一期） |
| docs/reports/audit_native_parity.md | 120 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/audit_new_note_transition_round2.md | 127 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/audit_pages_report.md | 257 | 2026-12-02 | 0 | 证据·保留（在途/近一期） |
| docs/reports/audit_parity_rust_vs_original.md | 163 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/audit_patch_debt.md | 139 | 2026-12-02 | 5 | 证据·保留（在途/近一期） |
| docs/reports/audit_perf_data_20261130.md | 152 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/audit_product_dimensions_20261203.md | 103 | 2026-12-03 | 2 | 证据·保留（在途/近一期） |
| docs/reports/audit_responsive_report.md | 128 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/audit_safearea_report.md | 192 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/audit_scroll_report.md | 110 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/audit_slimming.md | 145 | 2026-12-02 | 0 | 证据·保留（在途/近一期） |
| docs/reports/audit_specs_report.md | 109 | 2026-12-02 | 0 | 证据·建议打包（docs-governance链） |
| docs/reports/audit_sqlite_integration.md | 139 | 2026-12-02 | 4 | 证据·保留（在途/近一期） |
| docs/reports/audit_tuning_report.md | 75 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/audit_wide_columns.md | 96 | 2026-12-02 | 0 | 证据·保留（在途/近一期） |
| docs/reports/audit_wide_editor.md | 69 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/audit_wide_list.md | 83 | 2026-12-02 | 3 | 证据·保留（在途/近一期） |
| docs/reports/audit_widescreen.md | 124 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/block_formula_mdface_20261209.md | 73 | 2026-12-09 | 2 | 证据·保留（在途/近一期） |
| docs/reports/bootok_residual_audit_20261208.md | 38 | 2026-12-08 | 0 | 证据·保留（在途/近一期） |
| docs/reports/chore_hygiene_wave1_20261207.md | 219 | 2026-12-07 | 1 | 证据·保留（在途/近一期） |
| docs/reports/chore_ios_target_17.md | 89 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/chore_web_wasm_slim.md | 81 | 2026-12-02 | 0 | 证据·保留（在途/近一期） |
| docs/reports/deepdive_inline_math.md | 96 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/deploy_web_20261201.md | 171 | ? | 0 | 证据·建议打包（deploy-web链） |
| docs/reports/deploy_web_batch7_20261205.md | 146 | 2026-12-06 | 2 | 证据·建议打包（deploy-web链） |
| docs/reports/deploy_web_batch8_20261206.md | 25 | 2026-12-06 | 5 | 证据·建议打包（deploy-web链） |
| docs/reports/deploy_web_below_mid_20261207.md | 82 | 2026-12-07 | 2 | 证据·保留（在途/近一期） |
| docs/reports/deploy_web_bootperf_20261208.md | 44 | 2026-12-08 | 1 | 证据·保留（在途/近一期） |
| docs/reports/deploy_web_fix3_20261207.md | 50 | 2026-12-07 | 1 | 证据·保留（在途/近一期） |
| docs/reports/deploy_web_fixbatch_20261208.md | 31 | 2026-12-08 | 1 | 证据·保留（在途/近一期） |
| docs/reports/deploy_web_legacy_batch_20261208.md | 21 | 2026-12-08 | 1 | 证据·保留（在途/近一期） |
| docs/reports/deploy_web_logicon_20261208.md | 24 | 2026-12-08 | 1 | 证据·保留（在途/近一期） |
| docs/reports/deploy_web_mdfit_batch_20261209.md | 49 | 2026-12-09 | 1 | 证据·保留（在途/近一期） |
| docs/reports/deploy_web_merge2_batch_20261209.md | 70 | 2026-12-09 | 1 | 证据·保留（在途/近一期） |
| docs/reports/deploy_web_merge3_batch_20261209.md | 54 | 2026-12-09 | 1 | 证据·保留（在途/近一期） |
| docs/reports/deploy_web_merge4_batch_20261209.md | 61 | 2026-12-09 | 3 | 证据·保留（在途/近一期） |
| docs/reports/deploy_web_merge5_batch_20261209.md | 59 | 2026-12-09 | 1 | 证据·保留（在途/近一期） |
| docs/reports/deploy_web_merge6_batch_20261209.md | 66 | 2026-12-09 | 0 | 证据·保留（在途/近一期） |
| docs/reports/deploy_web_merge_batch2_20261203.md | 67 | 2026-12-06 | 2 | 证据·建议打包（deploy-web链） |
| docs/reports/deploy_web_merge_batch3_20261203.md | 58 | 2026-12-06 | 2 | 证据·建议打包（deploy-web链） |
| docs/reports/deploy_web_merge_batch4_20261204.md | 65 | 2026-12-06 | 2 | 证据·建议打包（deploy-web链） |
| docs/reports/deploy_web_merge_batch5_20261204.md | 55 | 2026-12-06 | 1 | 证据·建议打包（deploy-web链） |
| docs/reports/deploy_web_merge_batch6_20261205.md | 57 | 2026-12-06 | 1 | 证据·建议打包（deploy-web链） |
| docs/reports/deploy_web_merge_batch_20261203.md | 73 | 2026-12-06 | 4 | 证据·建议打包（deploy-web链） |
| docs/reports/deploy_web_p1p3_20261207.md | 83 | 2026-12-07 | 2 | 证据·保留（在途/近一期） |
| docs/reports/deploy_web_phase0_20261207.md | 60 | 2026-12-07 | 1 | 证据·保留（在途/近一期） |
| docs/reports/deploy_web_refactor_final_20261208.md | 28 | 2026-12-08 | 2 | 证据·保留（在途/近一期） |
| docs/reports/deploy_web_scrolltrace_20261205.md | 67 | 2026-12-06 | 2 | 证据·建议打包（deploy-web链） |
| docs/reports/deploy_web_slashui_20261208.md | 25 | 2026-12-08 | 1 | 证据·保留（在途/近一期） |
| docs/reports/deploy_web_wave1_20261207.md | 63 | 2026-12-07 | 1 | 证据·保留（在途/近一期） |
| docs/reports/deploy_web_wave2_20261207.md | 41 | 2026-12-07 | 1 | 证据·保留（在途/近一期） |
| docs/reports/design_lightbox_rootcolor.md | 258 | 2026-12-02 | 5 | 证据·保留（在途/近一期） |
| docs/reports/diag_appex_install.md | 103 | 2026-12-02 | 5 | 证据·保留（在途/近一期） |
| docs/reports/diag_coverage_census.md | 113 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/diag_gaps_fill.md | 98 | 2026-12-02 | 0 | 证据·保留（在途/近一期） |
| docs/reports/diag_home_system_follow.md | 319 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/diag_image_card_load.md | 77 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/diag_ios_editor_toolbar_dock_20261206.md | 120 | 2026-12-06 | 0 | 证据·保留（在途/近一期） |
| docs/reports/diag_reachback_attribution.md | 92 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/diagnose_addatt_imgpage.md | 49 | 2026-12-02 | 1 | 证据·建议打包（diagnose链） |
| docs/reports/diagnose_attachment_open.md | 59 | 2026-12-02 | 0 | 证据·建议打包（diagnose链） |
| docs/reports/diagnose_bgsheet_after_att.md | 98 | 2026-12-02 | 0 | 证据·建议打包（diagnose链） |
| docs/reports/diagnose_click_dead_round2.md | 100 | 2026-12-02 | 0 | 证据·建议打包（diagnose链） |
| docs/reports/diagnose_list_cover.md | 81 | 2026-12-02 | 0 | 证据·建议打包（diagnose链） |
| docs/reports/diagnose_music_twocol_align_20261202.md | 70 | 2026-12-02 | 1 | 证据·建议打包（diagnose链） |
| docs/reports/diagnose_persist_premutation_leak_20261202.md | 68 | 2026-12-02 | 1 | 证据·建议打包（diagnose链） |
| docs/reports/diagnose_settings_topbar.md | 69 | 2026-12-02 | 1 | 证据·建议打包（diagnose链） |
| docs/reports/diagnose_transition_consistency.md | 93 | 2026-12-02 | 1 | 证据·建议打包（diagnose链） |
| docs/reports/doc_text_audit_20261207.md | 59 | 2026-12-07 | 0 | 低价值·建议删除（阶段二复核门） |
| docs/reports/duo_folded_verify_20261209.md | 51 | 2026-12-09 | 1 | 证据·保留（在途/近一期） |
| docs/reports/editor_full_audit_20261211.md | 71 | 2026-12-11 | 1 | 证据·保留（在途/近一期） |
| docs/reports/engineering-notes.md | 61 | 2026-12-02 | 7 | 证据·保留（在途/近一期） |
| docs/reports/eval_bg_image_option.md | 108 | 2026-12-02 | 2 | 证据·建议打包（bg链） |
| docs/reports/eval_card_menu_expand_text_family_20261204.md | 106 | ? | 1 | 证据·保留（在途/近一期） |
| docs/reports/eval_text_longpress_pickup_style_menu_20261204.md | 104 | 2026-12-04 | 2 | 证据·保留（在途/近一期） |
| docs/reports/export_chain_20261208.md | 175 | 2026-12-08 | 2 | 证据·保留（在途/近一期） |
| docs/reports/feat_avatar_longpress_gate.md | 47 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/feat_bg_blur_adaptive_veil.md | 143 | 2026-12-02 | 1 | 证据·建议打包（bg链） |
| docs/reports/feat_bg_image_option.md | 79 | 2026-12-02 | 2 | 证据·建议打包（bg链） |
| docs/reports/feat_cloud_ime_verify_20261215.md | 49 | 2026-12-15 | 0 | 证据·保留（在途/近一期） |
| docs/reports/feat_delim_autoclose.md | 247 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/feat_diag_archive_date_cards.md | 139 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/feat_empty_new_note_discard_20261215.md | 25 | 2026-12-15 | 0 | 证据·保留（在途/近一期） |
| docs/reports/feat_font_weight_system_two_grade.md | 159 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/feat_gesture_avatar_merge_20261204.md | 55 | 2026-12-04 | 0 | 证据·建议打包（gesture-avatar链） |
| docs/reports/feat_gesture_avatar_merge_web_20261204.md | 40 | 2026-12-04 | 0 | 证据·建议打包（gesture-avatar链） |
| docs/reports/feat_gesture_avatar_web_row_20261204.md | 38 | 2026-12-04 | 0 | 证据·建议打包（gesture-avatar链） |
| docs/reports/feat_guide_refresh.md | 91 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/feat_home_b_tuning_coverimg.md | 227 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/feat_home_grid_opt_20261210.md | 13 | 2026-12-10 | 0 | 证据·保留（在途/近一期） |
| docs/reports/feat_math_gate_loosen.md | 79 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/feat_media_scheduling.md | 75 | 2026-12-02 | 0 | 证据·保留（在途/近一期） |
| docs/reports/feat_media_scheduling_4dim.md | 80 | 2026-12-02 | 0 | 证据·保留（在途/近一期） |
| docs/reports/feat_orphan_reclamation.md | 95 | 2026-12-02 | 0 | 证据·保留（在途/近一期） |
| docs/reports/feat_recycle_bin.md | 122 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/feat_recycle_multiselect.md | 67 | 2026-12-02 | 3 | 证据·保留（在途/近一期） |
| docs/reports/feat_search_keyboard_capsule_20261210.md | 9 | 2026-12-10 | 0 | 证据·保留（在途/近一期） |
| docs/reports/feat_seed_mix_note_20261209.md | 72 | 2026-12-09 | 0 | 证据·保留（在途/近一期） |
| docs/reports/feat_seed_studio_note_20261211.md | 66 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/feat_substitutes_20261210.md | 20 | 2026-12-10 | 0 | 证据·保留（在途/近一期） |
| docs/reports/feat_text_size_sheet.md | 216 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/feat_web_diag_decision_coverage.md | 108 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/feat_web_image_page_zoom.md | 59 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/feat_web_recycle_bin.md | 129 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/feat_web_scrolltrace_diag_20261205.md | 47 | 2026-12-05 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_adjudicate_0993_cells.md | 64 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_adjudicate_0994_cells.md | 87 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_adjudicate_0995_cells.md | 65 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_attach_picker_video_async_20261211.md | 20 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_attachment_radius_wide.md | 59 | 2026-12-02 | 3 | 证据·保留（在途/近一期） |
| docs/reports/fix_audit_0962_b127.md | 119 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_avatar_dino_position.md | 70 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_avatar_longpress_dead.md | 53 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_b2_attachment_coverage_20261203.md | 64 | 2026-12-03 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_b4_renormalize_isolation_20261203.md | 145 | 2026-12-03 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_b5_b8_20261203.md | 80 | 2026-12-03 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_b7_b1_save_chain_20261203.md | 128 | 2026-12-03 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_backup_dialog_glass_20261214.md | 43 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_backup_zip_cap.md | 241 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_banner_editor_stack_20261207.md | 79 | 2026-12-07 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_banner_hint_slot_20261208.md | 56 | 2026-12-08 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_bg_apply_instant.md | 88 | 2026-12-02 | 1 | 证据·建议打包（bg链） |
| docs/reports/fix_bg_bottom_band_5.md | 133 | 2026-12-02 | 1 | 证据·建议打包（bg链） |
| docs/reports/fix_bg_bottom_edge.md | 74 | 2026-12-02 | 1 | 证据·建议打包（bg链） |
| docs/reports/fix_bg_extreme_blur_band.md | 89 | 2026-12-02 | 2 | 证据·建议打包（bg链） |
| docs/reports/fix_bg_first_entry_flash.md | 88 | 2026-12-02 | 2 | 证据·建议打包（bg链） |
| docs/reports/fix_bg_image_edges.md | 66 | 2026-12-02 | 2 | 证据·建议打包（bg链） |
| docs/reports/fix_bg_sheet_remove_stale_20261204.md | 92 | 2026-12-04 | 0 | 证据·建议打包（bg链） |
| docs/reports/fix_bg_sheet_remove_stale_r2_20261204.md | 84 | 2026-12-04 | 0 | 证据·建议打包（bg链） |
| docs/reports/fix_bg_transition_flash.md | 94 | 2026-12-02 | 1 | 证据·建议打包（bg链） |
| docs/reports/fix_bridge_calls_safearea.md | 129 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_bridge_pairing_inapp.md | 62 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_bridge_pairing_state.md | 73 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_bridge_presentation_trio.md | 151 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_bridge_recent_calls_cards.md | 60 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_bridge_reconnect_flow.md | 113 | 2026-12-02 | 4 | 证据·保留（在途/近一期） |
| docs/reports/fix_bridge_return_step4_adjudicate.md | 259 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_bridge_stability.md | 99 | 2026-12-02 | 3 | 证据·保留（在途/近一期） |
| docs/reports/fix_bridge_verify_followups.md | 216 | 2026-12-02 | 3 | 证据·保留（在途/近一期） |
| docs/reports/fix_c3_data_plane_20261207.md | 220 | 2026-12-07 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_callout_trailing_para.md | 44 | 2026-12-02 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_card_align_native_runtime_20261204.md | 60 | 2026-12-04 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_card_edit_chrome_lifecycle.md | 178 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_card_edit_image_transitions.md | 176 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_card_radius.md | 115 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_card_skeleton_face_color.md | 156 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_card_zone_divider.md | 129 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_caret_blank_line_20261210.md | 31 | 2026-12-10 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_carryover_adjudicate.md | 189 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_ci_red_101_20261210.md | 38 | 2026-12-09 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_ci_speed_20261213.md | 52 | 2026-12-13 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_consecutive_delete_crash.md | 226 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_cover_bucket.md | 170 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_cover_fid_follow.md | 186 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_cover_register_forensics.md | 182 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_create_transition_flicker.md | 76 | 2026-12-02 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_dark_mode_full.md | 118 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_delete_crash_0981.md | 115 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_demo_backfill_after_import.md | 95 | 2026-12-02 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_diag_archive_capsule.md | 107 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_diag_cap_2000.md | 80 | 2026-12-02 | 4 | 证据·保留（在途/近一期） |
| docs/reports/fix_diag_page_perf.md | 65 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_diag_pages_narrow.md | 45 | 2026-12-02 | 5 | 证据·保留（在途/近一期） |
| docs/reports/fix_diaglog_header_spacing.md | 79 | 2026-12-02 | 3 | 证据·保留（在途/近一期） |
| docs/reports/fix_doc_comment_drift_20261206.md | 50 | 2026-12-06 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_donecapsule_retract.md | 65 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_drag_pickup_quote_face.md | 107 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_drag_pickup_round2.md | 79 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_drag_pickup_round3.md | 150 | 2026-12-02 | 3 | 证据·保留（在途/近一期） |
| docs/reports/fix_drag_pickup_visual.md | 134 | 2026-12-02 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_duo_folded_immersive_20261209.md | 75 | 2026-12-09 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_duo_rail_center_ipad_top_20261209.md | 38 | 2026-12-09 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_duo_search_avatar_size_20261210.md | 38 | 2026-12-10 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_duo_title_avatar_restore_20261209.md | 45 | 2026-12-09 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_duo_unfolded_grid3_20261210.md | 30 | 2026-12-10 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_dynamic_type_follow.md | 181 | 2026-12-02 | 4 | 证据·保留（在途/近一期） |
| docs/reports/fix_e3_liststart_type.md | 45 | 2026-12-02 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_editor_body_tap_focus_20261204.md | 86 | 2026-12-04 | 0 | 证据·建议打包（editor-tap链） |
| docs/reports/fix_editor_crossline_selection_20261204.md | 73 | 2026-12-04 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_editor_hashtag_pill_20261204.md | 220 | 2026-12-04 | 0 | 证据·建议打包（hashtag链） |
| docs/reports/fix_editor_image_face_refactor.md | 174 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_editor_md_dual_state_20261205.md | 114 | 2026-12-05 | 4 | 证据·保留（在途/近一期） |
| docs/reports/fix_editor_scroll_perf.md | 125 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_editor_selection_drag_arbitration_20261204.md | 133 | 2026-12-04 | 0 | 证据·建议打包（editor-tap链） |
| docs/reports/fix_editor_tap_session_20261204.md | 72 | 2026-12-04 | 0 | 证据·建议打包（editor-tap链） |
| docs/reports/fix_ephemeral_banner_20261207.md | 57 | 2026-12-07 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_ephemeral_banner_radius_20261203.md | 54 | 2026-12-03 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_expand_count_format_20261203.md | 102 | 2026-12-04 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_export_fidelity_full_20261205.md | 207 | 2026-12-05 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_export_geometry_converge2_20261204.md | 86 | 2026-12-04 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_export_html_style_20261203.md | 131 | 2026-12-03 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_export_md_style_parity_20261212.md | 27 | 2026-12-12 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_export_todo_check_20261205.md | 126 | 2026-12-05 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_export_todo_inset_20261204.md | 102 | 2026-12-04 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_first_line_mix_20261212.md | 38 | 2026-12-12 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_focus_request_revoke.md | 242 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_font_weight_two_bold_spots.md | 88 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_formula_src_range_20261205.md | 84 | 2026-12-05 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_forward_delete_merge.md | 70 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_frame_top_inset_81.md | 85 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_gate122_dispositions_20261205.md | 56 | 2026-12-05 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_gate_static_coverage_20261204.md | 74 | 2026-12-04 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_gc_scene_step4.md | 37 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_gc_scene_step5_adjudicate.md | 60 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_glass_blur_census.md | 322 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_glass_showthrough_16.md | 99 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_hashtag_enter_form_20261205.md | 93 | 2026-12-05 | 1 | 证据·建议打包（hashtag链） |
| docs/reports/fix_hashtag_fullchain_20261204.md | 92 | 2026-12-04 | 0 | 证据·建议打包（hashtag链） |
| docs/reports/fix_hashtag_list_surface_20261204.md | 74 | 2026-12-04 | 0 | 证据·建议打包（hashtag链） |
| docs/reports/fix_heading_gap_20261210.md | 97 | 2026-12-10 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_home_card_spacing.md | 77 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_home_grid_landscape.md | 88 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_home_header_gap_adaptive.md | 77 | 2026-12-02 | 4 | 证据·保留（在途/近一期） |
| docs/reports/fix_home_header_vanish.md | 163 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_home_regressions_0957.md | 85 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_home_row_registry.md | 143 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_home_scroll_perf.md | 105 | 2026-12-02 | 5 | 证据·保留（在途/近一期） |
| docs/reports/fix_home_search_layout.md | 105 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_home_spacer_minrow.md | 85 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_i18n_audit_20261209.md | 37 | 2026-12-09 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_i18n_live_refresh.md | 92 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_image_area_tap_matrix.md | 219 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_image_card_face_delta.md | 57 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_image_card_load.md | 59 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_image_card_skeleton_flash.md | 173 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_image_edit_gate_uniform.md | 91 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_image_empty_state_overlap.md | 121 | 2026-12-02 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_image_item_face_registry.md | 170 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_image_tap_regression.md | 72 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_img_skeleton_audit.md | 198 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_imgtextcard_fill_corners.md | 199 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_inline_math_enter_vanish.md | 138 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_install_signing_0958.md | 146 | 2026-12-02 | 3 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_assets_car_slim_20261215.md | 100 | 2026-12-15 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_atom_input_overflow_20261214.md | 45 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_atom_panel_button_overflow_20261215.md | 32 | 2026-12-15 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_atom_tap_accuracy_20261213.md | 22 | 2026-12-13 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_audit_mid4_20261211.md | 100 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_bold_caret_jump_head_20261215.md | 28 | 2026-12-15 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_callout_inline_style_parity_20261215.md | 41 | 2026-12-15 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_callout_parity2_20261215.md | 23 | 2026-12-15 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_caret_align_enter_20261214.md | 42 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_caret_anchor_audit_20261214.md | 51 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_caret_feel_20261212.md | 28 | 2026-12-12 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_caret_tap_position_20261211.md | 9 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_code_formula_insert_20261210.md | 22 | 2026-12-10 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_dino_dark_line12_20261214.md | 11 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_dino_light_white4_20261214.md | 11 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_edit_face_topgap_20261210.md | 11 | 2026-12-10 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_editor_popup_kb_20261215.md | 34 | 2026-12-15 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_first_line_enter_jitter_20261211.md | 56 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_first_line_quote_20261213.md | 24 | 2026-12-13 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_formula_caret_focus_20261215.md | 16 | 2026-12-15 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_formula_dark_glyph_20261211.md | 20 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_formula_edit_box_20261210.md | 25 | 2026-12-10 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_formula_trait_flash_20261211.md | 22 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_glass_subtitle_contrast_20261214.md | 47 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_h3_flash_20261209.md | 71 | 2026-12-09 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_home_search_focus_diag_20261215.md | 25 | 2026-12-15 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_inline_tap_panel_20261214.md | 44 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_kb_corner_mirror_clip_20261215.md | 18 | 2026-12-15 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_kb_corner_transparent_20261215.md | 11 | 2026-12-15 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_kb_corner_white_20261216.md | 133 | 2026-12-16 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_kb_paint_appearance_20261215.md | 21 | 2026-12-15 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_keyboard_content_blank_20261212.md | 22 | 2026-12-12 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_keyboard_corner_20261214.md | 61 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_keyboard_white_corners2_20261211.md | 17 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_keyboard_white_corners_20261211.md | 21 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_keyboard_white_search_20261211.md | 25 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_liquid_glass_20261210.md | 153 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_md_blocks_audit_20261210.md | 15 | 2026-12-10 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_mix_expand_f1_20261214.md | 22 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_mix_head_bold_20261214.md | 79 | 2026-12-14 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_package_slim_20261215.md | 53 | 2026-12-15 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_perm_refresh_20261215.md | 22 | 2026-12-15 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_plain_tap_edit_20261211.md | 19 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_quote_edit_exit_20261210.md | 53 | 2026-12-10 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_remove_edit_bar_20261215.md | 27 | 2026-12-15 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_scroll_jank_press_state_20261211.md | 34 | 2026-12-11 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_search_kb_autodismiss_20261216.md | 113 | 2026-12-16 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_sel_pingpong_20261214.md | 36 | 2026-12-14 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_sim_bottleneck_20261211.md | 38 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_simulator_speed_20261211.md | 86 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_slash_head_mix_20261214.md | 120 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_splash_dither_20261215.md | 9 | 2026-12-15 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_topbar_scale_20261213.md | 40 | 2026-12-13 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_undo_blocks_20261214.md | 59 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ios_wrap_tap_face_20261215.md | 19 | 2026-12-15 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_j20_anchor_reconcile.md | 114 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_known_red_20261207.md | 58 | 2026-12-07 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_l1_final_reds_20261208.md | 24 | 2026-12-07 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_launch_verdict_lch02.md | 187 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_lift_spacing.md | 155 | 2026-12-02 | 4 | 证据·保留（在途/近一期） |
| docs/reports/fix_light_bg_dae3f0.md | 124 | 2026-12-02 | 1 | 证据·建议打包（bg链） |
| docs/reports/fix_list_convert_whole_20261209.md | 43 | 2026-12-09 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_live_activity_chain_audit.md | 101 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_live_activity_scheduling.md | 97 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_math_capture_device.md | 86 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_math_display_link.md | 80 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_math_render_chain.md | 109 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_md_below_mid_parity_20261207.md | 134 | 2026-12-07 | 3 | 证据·保留（在途/近一期） |
| docs/reports/fix_md_cache_stale.md | 57 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_md_enter_blur_commit_20261207.md | 103 | 2026-12-07 | 3 | 证据·保留（在途/近一期） |
| docs/reports/fix_md_heading_formula_edge_20261209.md | 81 | 2026-12-09 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_md_p0_fence_hr_20261207.md | 149 | 2026-12-07 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_md_parity_p1p2_20261207.md | 97 | 2026-12-07 | 3 | 证据·保留（在途/近一期） |
| docs/reports/fix_md_parity_p3_20261207.md | 148 | 2026-12-07 | 4 | 证据·保留（在途/近一期） |
| docs/reports/fix_media_convergence_surface.md | 53 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_menu_unify_formU_20261204.md | 80 | 2026-12-04 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_mix_expand_f2_20261214.md | 34 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_mix_expand_f3_web_20261214.md | 40 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_mix_reg_i1_highlight_20261214.md | 42 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_mix_reg_i2_fence_lang_20261214.md | 142 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_mix_reg_i3_mark_grammar_20261214.md | 55 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_mix_reg_i4_atom_identity_20261214.md | 56 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_mix_reg_i5_clipboard_materialize_20261214.md | 63 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_mix_registered_parallel_20261214.md | 49 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_multiselect_text_selection_conflict_20261204.md | 56 | 2026-12-04 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_music_card_hydrate.md | 78 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_native_123_verdicts_20261205.md | 131 | 2026-12-05 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_new_note_transition.md | 56 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_new_note_transition_round2.md | 74 | 2026-12-02 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_occupied_sqlite_truth_20261209.md | 78 | 2026-12-09 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_ops_effective_scope.md | 116 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_orphan_attachment_gc.md | 105 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_page_frame_align_all.md | 67 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_pdf_append_realdevice_20261204.md | 58 | 2026-12-04 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_pdf_bg_fullpage_20261204.md | 25 | 2026-12-04 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_pdf_bgcolor_fullpage_20261204.md | 93 | 2026-12-04 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_pdf_bgimg_probe_caliber_20261204.md | 52 | 2026-12-04 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_pdf_content_inset_20261204.md | 98 | 2026-12-04 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_pdf_draw_invalid_bytes_20261204.md | 70 | 2026-12-04 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_pdf_draw_probe_chain_20261204.md | 63 | 2026-12-04 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_pdf_longdoc_settle_20261204.md | 107 | 2026-12-04 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_pdf_onepage_fidelity_20261209.md | 59 | 2026-12-09 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_pdf_probe_diagnosis_20261204.md | 57 | 2026-12-04 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_pdf_side_white_20261204.md | 56 | 2026-12-04 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_pdf_supplement_visual_20261203.md | 54 | 2026-12-03 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_pdf_text_body_20261203.md | 65 | 2026-12-03 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_pdf_text_layer_20261203.md | 123 | 2026-12-03 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_permissions_feedback63.md | 126 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_permissions_page.md | 114 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_permissions_uiux.md | 42 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_persist_premutation_leak_20261202.md | 79 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_pickup_preview_padding_20261209.md | 48 | 2026-12-09 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_pill_no_hash_20261205.md | 52 | 2026-12-05 | 0 | 证据·建议打包（hashtag链） |
| docs/reports/fix_plain_text_enter_sync_20261210.md | 68 | 2026-12-10 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_probe_batch3_route.md | 38 | 2026-12-02 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_probe_expired7_20261211.md | 34 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_qq_music_cover_blur.md | 68 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_recycle_card_20261207.md | 23 | 2026-12-07 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_recycle_empty_grid_20261210.md | 33 | 2026-12-10 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_recycle_footprint_20261203.md | 82 | 2026-12-03 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_redo_caret_real_path.md | 75 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_registered_batch1_20261208.md | 71 | 2026-12-08 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_rescue_safearea_census.md | 158 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_roundtrip_adjudicate_0992.md | 174 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_run_decor_carrier_20261205.md | 363 | 2026-12-05 | 3 | 证据·保留（在途/近一期） |
| docs/reports/fix_run_decor_todo_hashtag_20261205.md | 93 | 2026-12-05 | 2 | 证据·建议打包（hashtag链） |
| docs/reports/fix_run_present_residuals_20261205.md | 106 | 2026-12-05 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_safearea_census.md | 184 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_savegen_cancel_guard_20261211.md | 70 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_scenario_fixture_hygiene.md | 51 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_scenario_row_lookup_20261204.md | 56 | 2026-12-04 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_scroll_arch_debt.md | 83 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_search_capsule_align.md | 134 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_search_capsule_glyph_size.md | 120 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_search_focus_occasional_20261211.md | 40 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_search_form_split_landscape_rail_20261211.md | 93 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_search_hits_stale.md | 86 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_search_tap_dead.md | 92 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_search_text_font_factory.md | 188 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_seed_music_export_skeleton_20261209.md | 71 | 2026-12-09 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_seed_set_first_memo_removed_20261202.md | 68 | 2026-12-02 | 1 | 冗余·合并（超集版移入archive/seed替换旧版） |
| docs/reports/fix_seed_todo_edit_20261210.md | 37 | 2026-12-10 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_seed_web_parity_20261209.md | 60 | 2026-12-09 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_selection_cross_empty_20261205.md | 79 | 2026-12-05 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_selection_serialization_20261208.md | 78 | 2026-12-08 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_setblocktype_retire_20261204.md | 61 | 2026-12-04 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_settings_bridge_return_step4.md | 186 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_settings_bridge_root_witness.md | 140 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_settings_reorg.md | 97 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_settings_step4_witness.md | 221 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_settings_tap_dead.md | 53 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_sim_scene_once_empty_note_20261215.md | 12 | 2026-12-15 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_single_delete_crash.md | 90 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_slash_enter_webkit_20261208.md | 60 | 2026-12-08 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_slash_insert_atom_mix_20261212.md | 38 | 2026-12-12 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_slash_table_item_20261209.md | 25 | 2026-12-09 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_snapshot_restore_domains.md | 84 | 2026-12-02 | 3 | 证据·保留（在途/近一期） |
| docs/reports/fix_snapshot_zip_domain.md | 114 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_sqlite_caliber_restore.md | 224 | 2026-12-02 | 5 | 证据·保留（在途/近一期） |
| docs/reports/fix_square_highlight_corners_20261204.md | 74 | 2026-12-04 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_style_menu_pickup_retire_20261204.md | 82 | 2026-12-04 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_svg_image_page.md | 102 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_table_enter_chip_20261210.md | 24 | 2026-12-09 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_tails_cleanup_20261204.md | 74 | 2026-12-04 | 0 | 低价值·建议删除（阶段二复核门） |
| docs/reports/fix_transition_refactor.md | 83 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_verify_lock_drift_20261206.md | 26 | 2026-12-06 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_verify_reds_20261213.md | 21 | 2026-12-13 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_wave2_l1_reds_20261207.md | 38 | 2026-12-07 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_atom_input_overflow_20261214.md | 30 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_atom_panel_e2e_20261213.md | 27 | 2026-12-13 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_atom_tap_panel_20261213.md | 16 | 2026-12-13 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_audit_mid3_20261211.md | 77 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_avatar_align_ios_20261211.md | 38 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_batch7_reds_20261205.md | 83 | 2026-12-05 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_bg_root_single_20261205.md | 54 | 2026-12-05 | 0 | 证据·建议打包（bg链） |
| docs/reports/fix_web_bg_single_holder.md | 71 | 2026-12-02 | 0 | 证据·建议打包（bg链） |
| docs/reports/fix_web_bigscreen_chrome_20261209.md | 27 | 2026-12-09 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_boot_latency.md | 211 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_boot_perf_sqlite_default_20261208.md | 105 | 2026-12-08 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_boot_slow_hang_20261211.md | 68 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_boot_under_3s_20261212.md | 123 | 2026-12-12 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_caret_cover_text_20261214.md | 54 | 2026-12-15 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_data_risk_notice_20261203.md | 95 | 2026-12-03 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_dino_blur_20261214.md | 11 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_dino_dark_light_20261214.md | 11 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_dualwatch_drift_20261212.md | 35 | 2026-12-12 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_e2e_banner_slash_click_20261212.md | 73 | 2026-12-12 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_e2e_sw_update_layout_20261211.md | 35 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_edge_blur_style_20261211.md | 46 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_editor_icon_dark_20261214.md | 29 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_editor_scroll_bg_seam_20261204.md | 130 | 2026-12-04 | 0 | 证据·建议打包（bg链） |
| docs/reports/fix_web_editor_toprow_safearea.md | 133 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_export_todo_align_20261204.md | 45 | 2026-12-04 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_fir_normal_2notes_20261212.md | 69 | 2026-12-12 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_float_safearea_sides.md | 151 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_flush_window_20261211.md | 108 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_fold_button_edge_20261214.md | 26 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_fold_edge_device_20261214.md | 39 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_frame_top_inset.md | 59 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_geom_settle_20261216.md | 57 | 2026-12-16 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_glass_tiers_20261214.md | 29 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_head_atom_caret_cover_20261215.md | 67 | 2026-12-15 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_ime_composition_caret_20261215.md | 41 | 2026-12-15 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_imgtext_corner_20261214.md | 19 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_imgtext_fill.md | 77 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_import_render_20261203.md | 58 | ? | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_inline_click_edit_20261214.md | 43 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_inline_formula_align_20261212.md | 27 | 2026-12-12 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_insert_caret_jump_20261214.md | 60 | 2026-12-15 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_landscape_rail_20261211.md | 67 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_language_card_gap_20261211.md | 38 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_light_bg_dae3f0.md | 101 | 2026-12-02 | 3 | 证据·建议打包（bg链） |
| docs/reports/fix_web_live_2red_20261212.md | 22 | 2026-12-12 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_page_frame_align.md | 73 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_pickup_delete_20261209.md | 57 | 2026-12-09 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_placeholder_aa.md | 58 | 2026-12-01 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_popup_safearea.md | 173 | 2026-12-01 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_quote_enter_cursor_20261210.md | 30 | 2026-12-10 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_root_converge.md | 168 | 2026-12-06 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_scroll_fling_jitter_20261211.md | 85 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_search_blank_dismiss_20261211.md | 37 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_search_cache_lru_20261203.md | 70 | 2026-12-03 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_search_restore_original_20261211.md | 27 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_secondary_text_aa.md | 70 | 2026-12-01 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_seed_import_toast_20261212.md | 66 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_slash_head_mix_20261214.md | 124 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_splash_icon_race_20261211.md | 68 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_storage_mode.md | 207 | 2026-12-01 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_storage_probes_red_20261212.md | 68 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_swupd_frame.md | 112 | 2026-12-01 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_tab_lock_false_occupied_20261211.md | 48 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_tab_lock_occupied2_20261211.md | 51 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_tag_derive_concat_20261204.md | 67 | 2026-12-04 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_title_capsule_meta_glass_edge_20261215.md | 62 | 2026-12-15 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_title_capsule_meta_measure_20261215.md | 56 | 2026-12-15 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_todo_bold_literal_20261209.md | 40 | 2026-12-09 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_undo_blocks_20261214.md | 48 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_verify_zwsp_20261214.md | 85 | 2026-12-15 | 0 | 证据·保留（在途/近一期） |
| docs/reports/fix_web_weather_inject.md | 88 | 2026-12-01 | 0 | 证据·建议打包（weather链） |
| docs/reports/fix_web_xsel_edge.md | 75 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_wordcount_all_text_20261205.md | 65 | 2026-12-05 | 2 | 证据·保留（在途/近一期） |
| docs/reports/fix_workflow_coldstart_check_20261202.md | 29 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/fix_workflow_concurrency_event_split_20261215.md | 27 | 2026-12-15 | 0 | 证据·保留（在途/近一期） |
| docs/reports/govern_wasm_size_20261204.md | 160 | 2026-12-04 | 0 | 证据·保留（在途/近一期） |
| docs/reports/harness_hetero_20261208.md | 27 | 2026-12-08 | 0 | 证据·保留（在途/近一期） |
| docs/reports/hybrid_render_20261208.md | 35 | 2026-12-08 | 0 | 证据·保留（在途/近一期） |
| docs/reports/impl_b5_readonly_open_20261203.md | 55 | 2026-12-03 | 1 | 证据·保留（在途/近一期） |
| docs/reports/impl_backup_streaming_write_20261203.md | 55 | 2026-12-03 | 0 | 证据·保留（在途/近一期） |
| docs/reports/impl_backup_tail.md | 119 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/impl_bridge_backup_restore.md | 150 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/impl_bridge_live_keepalive.md | 96 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/impl_bridge_reconnect.md | 86 | 2026-12-02 | 3 | 证据·保留（在途/近一期） |
| docs/reports/impl_card_guard_unify.md | 79 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/impl_card_tag_no_hash_20261204.md | 53 | 2026-12-04 | 0 | 证据·建议打包（hashtag链） |
| docs/reports/impl_conversion_e3.md | 107 | 2026-12-02 | 5 | 证据·保留（在途/近一期） |
| docs/reports/impl_cross_block_selection_p1.md | 104 | 2026-12-02 | 4 | 证据·保留（在途/近一期） |
| docs/reports/impl_cross_block_selection_p2.md | 104 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/impl_cross_column_drag_20261203.md | 62 | 2026-12-03 | 0 | 证据·保留（在途/近一期） |
| docs/reports/impl_diag_gap_s1_pdf_fail_bridge_20261206.md | 62 | 2026-12-06 | 1 | 证据·保留（在途/近一期） |
| docs/reports/impl_diag_gap_s3_web_s54_20261206.md | 81 | 2026-12-06 | 1 | 证据·保留（在途/近一期） |
| docs/reports/impl_dt_home_resilience.md | 80 | 2026-12-02 | 0 | 证据·保留（在途/近一期） |
| docs/reports/impl_dt_layout_resilience.md | 140 | 2026-12-04 | 2 | 证据·保留（在途/近一期） |
| docs/reports/impl_dynamic_type_full.md | 69 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/impl_editor_done_capsule.md | 94 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/impl_editor_loop_e1.md | 178 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/impl_editor_robust_e4.md | 95 | 2026-12-02 | 0 | 证据·保留（在途/近一期） |
| docs/reports/impl_entitlements_b.md | 89 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/impl_export_snapshot_rewrite_20261203.md | 89 | 2026-12-06 | 4 | 证据·保留（在途/近一期） |
| docs/reports/impl_gate_port_i18n.md | 81 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/impl_home_avatar_20261204.md | 80 | 2026-12-04 | 0 | 证据·建议打包（gesture-avatar链） |
| docs/reports/impl_i18n_i4i5.md | 205 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/impl_i18n_tail.md | 197 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/impl_image_gesture_hint_20261203.md | 68 | 2026-12-03 | 0 | 证据·保留（在途/近一期） |
| docs/reports/impl_import_merge_20261203.md | 68 | 2026-12-03 | 0 | 证据·保留（在途/近一期） |
| docs/reports/impl_ios_entitlements_liveops.md | 252 | 2026-12-02 | 3 | 证据·保留（在途/近一期） |
| docs/reports/impl_ipad_fit8.md | 45 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/impl_list_multiselect_20261203.md | 69 | 2026-12-03 | 1 | 证据·保留（在途/近一期） |
| docs/reports/impl_liveops_design.md | 133 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/impl_media_enhance.md | 68 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/impl_multiselect_check_left_20261203.md | 41 | 2026-12-03 | 1 | 证据·保留（在途/近一期） |
| docs/reports/impl_pairing_qr.md | 116 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/impl_pairing_qr_code.md | 89 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/impl_permission_center.md | 122 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/impl_radius_consolidation.md | 95 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/impl_recycle_autopurge_20261203.md | 121 | 2026-12-03 | 0 | 证据·保留（在途/近一期） |
| docs/reports/impl_rescue_arm.md | 96 | 2026-12-02 | 3 | 证据·保留（在途/近一期） |
| docs/reports/impl_rescue_integrity.md | 81 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/impl_rescue_r1.md | 134 | 2026-12-02 | 4 | 证据·保留（在途/近一期） |
| docs/reports/impl_rescue_r2r3.md | 80 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/impl_search_index_incremental_20261203.md | 157 | 2026-12-03 | 1 | 证据·保留（在途/近一期） |
| docs/reports/impl_settings_advanced_20261203.md | 80 | 2026-12-03 | 0 | 证据·保留（在途/近一期） |
| docs/reports/impl_sqlite_dualwrite_counter_20261203.md | 70 | 2026-12-03 | 0 | 证据·保留（在途/近一期） |
| docs/reports/impl_voiceover_labels_20261203.md | 69 | 2026-12-03 | 0 | 证据·保留（在途/近一期） |
| docs/reports/impl_web_block_compat.md | 69 | 2026-12-02 | 3 | 证据·保留（在途/近一期） |
| docs/reports/impl_web_editor_text_run_s1_20261205.md | 137 | 2026-12-05 | 0 | 证据·保留（在途/近一期） |
| docs/reports/impl_web_editor_text_run_s2_20261205.md | 99 | 2026-12-05 | 0 | 证据·保留（在途/近一期） |
| docs/reports/impl_web_editor_text_run_s3_20261205.md | 70 | 2026-12-05 | 0 | 证据·保留（在途/近一期） |
| docs/reports/impl_web_editor_text_run_s4_20261205.md | 66 | 2026-12-05 | 1 | 证据·保留（在途/近一期） |
| docs/reports/impl_web_editor_text_run_s5_20261206.md | 48 | 2026-12-06 | 2 | 证据·保留（在途/近一期） |
| docs/reports/impl_web_md_bistate_apply_20261205.md | 73 | 2026-12-05 | 2 | 证据·保留（在途/近一期） |
| docs/reports/impl_web_md_bistate_view_20261205.md | 50 | 2026-12-05 | 1 | 证据·保留（在途/近一期） |
| docs/reports/impl_wide_landscape.md | 67 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/infra_batch_20261208.md | 68 | 2026-12-08 | 0 | 证据·保留（在途/近一期） |
| docs/reports/inline_atom_core_20261209.md | 89 | 2026-12-09 | 0 | 证据·保留（在途/近一期） |
| docs/reports/inline_atom_expand_core_20261212.md | 94 | 2026-12-12 | 0 | 证据·保留（在途/近一期） |
| docs/reports/inline_atom_gate_20261209.md | 154 | 2026-12-09 | 0 | 证据·保留（在途/近一期） |
| docs/reports/inline_atom_gate_rerun_20261209.md | 165 | 2026-12-09 | 2 | 证据·保留（在途/近一期） |
| docs/reports/inline_atom_gate_web_rerun_20261209.md | 109 | 2026-12-09 | 0 | 证据·保留（在途/近一期） |
| docs/reports/inline_atom_ios_20261209.md | 128 | 2026-12-09 | 0 | 证据·保留（在途/近一期） |
| docs/reports/inline_atom_web_20261209.md | 103 | 2026-12-09 | 0 | 证据·保留（在途/近一期） |
| docs/reports/inline_code_atom_core_20261210.md | 110 | 2026-12-10 | 2 | 证据·保留（在途/近一期） |
| docs/reports/inline_code_atom_ios_20261210.md | 76 | 2026-12-10 | 1 | 证据·保留（在途/近一期） |
| docs/reports/inline_code_atom_web_20261210.md | 77 | 2026-12-10 | 0 | 证据·保留（在途/近一期） |
| docs/reports/inline_mix_eval_20261209.md | 117 | 2026-12-09 | 0 | 证据·保留（在途/近一期） |
| docs/reports/ios27_features_20261209.md | 102 | 2026-12-10 | 0 | 证据·保留（在途/近一期） |
| docs/reports/ios_multidevice_slash_20261209.md | 54 | 2026-12-09 | 1 | 证据·保留（在途/近一期） |
| docs/reports/ios_sync_20261208.md | 81 | 2026-12-08 | 0 | 证据·保留（在途/近一期） |
| docs/reports/ipad_codeblock_verify_20261209.md | 68 | 2026-12-09 | 1 | 证据·保留（在途/近一期） |
| docs/reports/list_preview_md_atom_20261210.md | 82 | 2026-12-10 | 0 | 证据·保留（在途/近一期） |
| docs/reports/md_style_fusion_eval_20261209.md | 78 | 2026-12-09 | 1 | 证据·保留（在途/近一期） |
| docs/reports/md_style_fusion_ios_20261209.md | 105 | 2026-12-09 | 0 | 证据·保留（在途/近一期） |
| docs/reports/measure_e17_list_export.md | 48 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/merge_09114_20261204.md | 74 | 2026-12-04 | 3 | 证据·建议打包（release-legacy链） |
| docs/reports/merge_09115_20261204.md | 23 | 2026-12-04 | 1 | 证据·建议打包（release-legacy链） |
| docs/reports/merge_09116_20261204.md | 31 | 2026-12-04 | 2 | 证据·建议打包（release-legacy链） |
| docs/reports/merge_09117_20261204.md | 21 | 2026-12-04 | 2 | 证据·建议打包（release-legacy链） |
| docs/reports/merge_09118_20261205.md | 24 | 2026-12-05 | 2 | 证据·建议打包（release-legacy链） |
| docs/reports/merge_09119_20261205.md | 23 | 2026-12-05 | 2 | 证据·建议打包（release-legacy链） |
| docs/reports/moment-visual-language.md | 78 | 2026-12-02 | 6 | 证据·保留（在途/近一期） |
| docs/reports/note_w3_fixture_tree.md | 24 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/overhaul_phase0_baseline_20261207.md | 255 | 2026-12-07 | 2 | 证据·保留（在途/近一期） |
| docs/reports/overhaul_phase0_characterization_20261207.md | 182 | 2026-12-07 | 2 | 证据·保留（在途/近一期） |
| docs/reports/pdf_chain_completion_20261207.md | 75 | 2026-12-07 | 3 | 证据·保留（在途/近一期） |
| docs/reports/pickup_delete_eval_20261209.md | 77 | 2026-12-09 | 0 | 证据·保留（在途/近一期） |
| docs/reports/pickup_polish_spec_20261209.md | 29 | 2026-12-09 | 0 | 证据·保留（在途/近一期） |
| docs/reports/plan_cross_block_selection.md | 218 | 2026-12-02 | 4 | 证据·保留（在途/近一期） |
| docs/reports/plan_diag_gap_bridge_web_dd211_20261206.md | 230 | 2026-12-06 | 3 | 证据·保留（在途/近一期） |
| docs/reports/plan_dispatch_allocation_20261203.md | 82 | 2026-12-03 | 1 | 证据·保留（在途/近一期） |
| docs/reports/plan_dynamic_radius.md | 200 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/plan_editor_native_text_run_20261205.md | 242 | 2026-12-05 | 3 | 证据·保留（在途/近一期） |
| docs/reports/plan_md_inline_parity_20261207.md | 296 | 2026-12-07 | 0 | 证据·保留（在途/近一期） |
| docs/reports/plan_native_i18n.md | 234 | 2026-12-02 | 5 | 证据·保留（在途/近一期） |
| docs/reports/plan_native_rescue.md | 301 | 2026-12-02 | 6 | 证据·保留（在途/近一期） |
| docs/reports/plan_pdf_selfdraw_20261204.md | 85 | 2026-12-04 | 0 | 证据·保留（在途/近一期） |
| docs/reports/plan_pdf_selfdraw_stage2_20261204.md | 145 | 2026-12-04 | 3 | 证据·保留（在途/近一期） |
| docs/reports/plan_web_editor_text_run_20261205.md | 88 | 2026-12-05 | 4 | 证据·保留（在途/近一期） |
| docs/reports/plan_web_md_bistate_core_20261205.md | 200 | 2026-12-05 | 2 | 证据·保留（在途/近一期） |
| docs/reports/plan_web_native_block_compat.md | 215 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/probe_drift_rootfix_20261206.md | 109 | 2026-12-06 | 7 | 证据·保留（在途/近一期） |
| docs/reports/probe_reds_audit_20261208.md | 32 | 2026-12-08 | 0 | 证据·保留（在途/近一期） |
| docs/reports/proposals_optimization.md | 179 | 2026-12-02 | 1 | 证据·建议打包（landing链） |
| docs/reports/refactor_behavior_wa_20261207.md | 63 | 2026-12-07 | 1 | 证据·保留（在途/近一期） |
| docs/reports/refactor_behavior_wb_20261207.md | 76 | ? | 0 | 证据·保留（在途/近一期） |
| docs/reports/refactor_behavior_wc_20261207.md | 49 | 2026-12-08 | 2 | 证据·保留（在途/近一期） |
| docs/reports/refactor_bold_single_source.md | 181 | 2026-12-02 | 0 | 证据·保留（在途/近一期） |
| docs/reports/refactor_bridge_calls_one_card.md | 141 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/refactor_build_scripts_20261203.md | 98 | 2026-12-03 | 0 | 证据·保留（在途/近一期） |
| docs/reports/refactor_c1_rule_single_source_20261207.md | 175 | 2026-12-07 | 1 | 证据·保留（在途/近一期） |
| docs/reports/refactor_c2_save_generation_20261207.md | 78 | 2026-12-07 | 1 | 证据·保留（在途/近一期） |
| docs/reports/refactor_editor_native_text_run_20261205.md | 98 | 2026-12-05 | 3 | 证据·保留（在途/近一期） |
| docs/reports/refactor_export_html_arms_20261208.md | 145 | 2026-12-08 | 1 | 证据·保留（在途/近一期） |
| docs/reports/refactor_export_md_chain_20261208.md | 178 | 2026-12-08 | 1 | 证据·保留（在途/近一期） |
| docs/reports/refactor_godfile_round2_20261202.md | 127 | 2026-12-02 | 2 | 证据·保留（在途/近一期） |
| docs/reports/refactor_i1_ios_session_20261207.md | 69 | 2026-12-07 | 0 | 证据·保留（在途/近一期） |
| docs/reports/refactor_math_jsc_svg.md | 364 | 2026-12-05 | 3 | 证据·保留（在途/近一期） |
| docs/reports/refactor_pdf_single_pass_20261204.md | 79 | 2026-12-04 | 1 | 证据·保留（在途/近一期） |
| docs/reports/refactor_phase2_slim_20261207.md | 92 | 2026-12-07 | 0 | 证据·保留（在途/近一期） |
| docs/reports/refactor_phase3_text_20261207.md | 237 | 2026-12-07 | 2 | 证据·保留（在途/近一期） |
| docs/reports/refactor_phase3b_20261208.md | 86 | 2026-12-08 | 0 | 证据·保留（在途/近一期） |
| docs/reports/refactor_phase4_ablation_20261207.md | 225 | 2026-12-07 | 4 | 证据·保留（在途/近一期） |
| docs/reports/refactor_remove_compat.md | 268 | 2026-12-02 | 4 | 证据·保留（在途/近一期） |
| docs/reports/refactor_sz216_split_20261205.md | 55 | 2026-12-05 | 0 | 证据·保留（在途/近一期） |
| docs/reports/refactor_w1_editor_session_20261207.md | 68 | 2026-12-08 | 1 | 证据·保留（在途/近一期） |
| docs/reports/refactor_wave2_gate_tiering_20261207.md | 136 | 2026-12-07 | 1 | 证据·保留（在途/近一期） |
| docs/reports/refactor_wave2_live_verify_diag_20261207.md | 186 | 2026-12-07 | 1 | 证据·保留（在途/近一期） |
| docs/reports/refactor_wave2_retirement_20261207.md | 167 | 2026-12-07 | 3 | 证据·保留（在途/近一期） |
| docs/reports/release_0.9.100.md | 27 | 2026-12-02 | 2 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.101.md | 28 | 2026-12-02 | 2 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.102.md | 29 | 2026-12-02 | 2 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.103.md | 27 | 2026-12-02 | 2 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.104.md | 25 | 2026-12-02 | 1 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.105.md | 27 | 2026-12-03 | 1 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.106.md | 35 | 2026-12-03 | 1 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.107.md | 52 | 2026-12-03 | 2 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.108.md | 44 | 2026-12-03 | 2 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.109.md | 39 | 2026-12-04 | 1 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.110.md | 40 | 2026-12-04 | 1 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.111.md | 46 | 2026-12-04 | 1 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.112.md | 38 | 2026-12-04 | 1 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.113.md | 33 | 2026-12-04 | 1 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.114.md | 32 | 2026-12-04 | 2 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.115.md | 31 | 2026-12-04 | 2 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.116.md | 34 | 2026-12-04 | 2 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.117.md | 27 | 2026-12-04 | 2 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.118.md | 27 | 2026-12-05 | 1 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.119.md | 23 | 2026-12-05 | 1 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.120.md | 22 | 2026-12-05 | 1 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.121.md | 22 | 2026-12-05 | 1 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.122.md | 21 | 2026-12-05 | 1 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.123.md | 64 | 2026-12-05 | 1 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.124.md | 22 | 2026-12-06 | 1 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.125.md | 25 | 2026-12-06 | 3 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.126.md | 29 | 2026-12-06 | 4 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.127.md | 51 | 2026-12-07 | 3 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.128.md | 17 | 2026-12-08 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.129.md | 21 | 2026-12-08 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.130.md | 21 | 2026-12-08 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.131.md | 20 | 2026-12-09 | 1 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.132.md | 24 | 2026-12-09 | 1 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.133.md | 23 | 2026-12-09 | 1 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.54.md | 79 | 2026-12-02 | 2 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.55.md | 64 | 2026-12-02 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.56.md | 95 | 2026-12-02 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.57.md | 82 | 2026-12-02 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.58.md | 93 | 2026-12-02 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.59.md | 222 | 2026-12-02 | 2 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.60.md | 115 | 2026-12-06 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.61.md | 46 | 2026-12-02 | 3 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.62.md | 49 | 2026-12-02 | 1 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.63.md | 64 | 2026-12-02 | 1 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.64.md | 52 | 2026-12-02 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.65.md | 41 | 2026-12-02 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.66.md | 38 | 2026-12-02 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.67.md | 46 | 2026-12-02 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.68.md | 46 | 2026-12-02 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.69.md | 57 | 2026-12-02 | 1 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.70.md | 51 | 2026-12-02 | 1 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.71.md | 47 | 2026-12-02 | 1 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.72.md | 57 | 2026-12-02 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.73.md | 82 | 2026-12-02 | 1 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.74.md | 87 | 2026-12-02 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.75.md | 73 | 2026-12-02 | 1 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.76.md | 68 | 2026-12-02 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.77.md | 42 | 2026-12-02 | 1 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.78.md | 144 | 2026-12-02 | 1 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.79.md | 97 | 2026-12-02 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.80.md | 121 | 2026-12-02 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.81.md | 180 | 2026-12-02 | 5 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.82.md | 135 | 2026-12-02 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.83.md | 168 | 2026-12-02 | 1 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.84.md | 213 | 2026-12-02 | 1 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.85.md | 246 | 2026-12-02 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.86.md | 147 | 2026-12-02 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.87.md | 171 | 2026-12-02 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.88.md | 211 | 2026-12-02 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.89.md | 138 | 2026-12-02 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.90.md | 153 | 2026-12-02 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.91.md | 67 | 2026-12-02 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.92.md | 79 | 2026-12-02 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.93.md | 133 | 2026-12-02 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.94.md | 113 | 2026-12-02 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.95.md | 93 | 2026-12-02 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.96.md | 85 | 2026-12-02 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.97.md | 41 | 2026-12-02 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.98.md | 94 | 2026-12-02 | 2 | 证据·建议打包（release-legacy链） |
| docs/reports/release_0.9.99.md | 26 | 2026-12-02 | 2 | 证据·建议打包（release-legacy链） |
| docs/reports/release_1.0.0.md | 25 | 2026-12-09 | 3 | 证据·保留（在途/近一期） |
| docs/reports/release_1.0.1.md | 47 | 2026-12-09 | 0 | 证据·保留（在途/近一期） |
| docs/reports/release_1.0.2.md | 21 | 2026-12-10 | 0 | 证据·保留（在途/近一期） |
| docs/reports/release_1.0.3.md | 11 | 2026-12-10 | 0 | 证据·保留（在途/近一期） |
| docs/reports/release_1.0.4.md | 11 | 2026-12-10 | 0 | 证据·保留（在途/近一期） |
| docs/reports/release_1.0.6.md | 9 | 2026-12-10 | 0 | 证据·保留（在途/近一期） |
| docs/reports/release_1.0.7.md | 24 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/release_1.0.8.md | 24 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/release_1.0.9.md | 19 | 2026-12-11 | 0 | 证据·保留（在途/近一期） |
| docs/reports/release_1.1.0.md | 41 | 2026-12-12 | 0 | 证据·保留（在途/近一期） |
| docs/reports/release_1.1.2.md | 23 | 2026-12-12 | 0 | 证据·保留（在途/近一期） |
| docs/reports/release_1.1.3.md | 28 | 2026-12-12 | 0 | 证据·保留（在途/近一期） |
| docs/reports/release_1.1.6.md | 10 | 2026-12-12 | 0 | 证据·保留（在途/近一期） |
| docs/reports/release_1.1.8.md | 9 | 2026-12-13 | 0 | 证据·保留（在途/近一期） |
| docs/reports/release_1.1.9.md | 15 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/release_1.2.0.md | 9 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/release_1.3.0.md | 13 | 2026-12-14 | 0 | 证据·保留（在途/近一期） |
| docs/reports/release_1.3.1.md | 11 | 2026-12-15 | 0 | 证据·保留（在途/近一期） |
| docs/reports/release_1.3.2.md | 11 | 2026-12-15 | 0 | 证据·保留（在途/近一期） |
| docs/reports/release_1.3.3.md | 9 | 2026-12-15 | 0 | 证据·保留（在途/近一期） |
| docs/reports/release_1.3.6.md | 9 | 2026-12-15 | 0 | 证据·保留（在途/近一期） |
| docs/reports/release_1.3.7.md | 9 | 2026-12-15 | 0 | 证据·保留（在途/近一期） |
| docs/reports/release_1.3.8.md | 9 | 2026-12-16 | 0 | 证据·保留（在途/近一期） |
| docs/reports/rename_to_moment.md | 145 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/repay_patch_debt_1.md | 63 | 2026-12-02 | 0 | 证据·建议打包（repay链） |
| docs/reports/repay_patch_debt_2.md | 57 | 2026-12-02 | 0 | 证据·建议打包（repay链） |
| docs/reports/repay_patch_debt_3.md | 101 | 2026-12-02 | 0 | 证据·建议打包（repay链） |
| docs/reports/repay_patch_debt_4.md | 113 | 2026-12-02 | 0 | 证据·建议打包（repay链） |
| docs/reports/repay_patch_debt_5.md | 71 | 2026-12-02 | 1 | 证据·建议打包（repay链） |
| docs/reports/restore_hashtag_20261204.md | 68 | 2026-12-04 | 1 | 证据·建议打包（hashtag链） |
| docs/reports/scope_a2_flow_span.md | 143 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/slash_e2e_web_20261209.md | 81 | 2026-12-09 | 0 | 证据·保留（在途/近一期） |
| docs/reports/slash_multidevice_web_20261209.md | 97 | 2026-12-09 | 1 | 证据·保留（在途/近一期） |
| docs/reports/slim_wasm_equal_cut.md | 87 | 2026-12-02 | 3 | 证据·保留（在途/近一期） |
| docs/reports/spec_backlinks.md | 230 | 2026-12-02 | 0 | 证据·保留（在途/近一期） |
| docs/reports/study_e17_start.md | 62 | 2026-12-02 | 0 | 证据·保留（在途/近一期） |
| docs/reports/subpages_bigscreen_ios_20261209.md | 140 | 2026-12-09 | 0 | 证据·保留（在途/近一期） |
| docs/reports/subpages_bigscreen_web_20261209.md | 91 | 2026-12-09 | 0 | 证据·保留（在途/近一期） |
| docs/reports/summary_wiki_fix_20261208.md | 58 | 2026-12-08 | 0 | 证据·保留（在途/近一期） |
| docs/reports/table_style_parity_20261209.md | 44 | 2026-12-09 | 1 | 证据·保留（在途/近一期） |
| docs/reports/triage_probe_batch3_c11_c12.md | 85 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/tune_longpress_feel_20261203.md | 82 | 2026-12-03 | 0 | 证据·保留（在途/近一期） |
| docs/reports/verify_0.9.107_install_20261203.md | 50 | 2026-12-03 | 3 | 证据·保留（在途/近一期） |
| docs/reports/verify_0.9.108_install_20261203.md | 36 | 2026-12-03 | 0 | 证据·建议打包（release-legacy链） |
| docs/reports/verify_ios_sim_next_period_20261212.md | 25 | 2026-12-12 | 0 | 证据·保留（在途/近一期） |
| docs/reports/verify_ios_slash_all_mix_matrix_20261212.md | 70 | 2026-12-12 | 0 | 证据·保留（在途/近一期） |
| docs/reports/verify_live_2026-11-26.md | 55 | 2026-12-02 | 1 | 证据·保留（在途/近一期） |
| docs/reports/verify_web_slash_mix_matrix_20261212.md | 27 | 2026-12-12 | 0 | 证据·保留（在途/近一期） |

### A.3 归档层 docs/archive（147 份）

| 路径 | 行数 | 最后修改 | 入链 | 判定 |
|---|---:|---|---:|---|
| docs/archive/audit-batches/INDEX.md | 19 | 2026-12-02 | 4 | 归档·保留 |
| docs/archive/audit-batches/diagnose_batch4_undo.md | 147 | 2026-12-02 | 1 | 归档·保留 |
| docs/archive/audit-batches/fix_audit_batch3_media.md | 97 | 2026-12-02 | 2 | 归档·保留 |
| docs/archive/audit-batches/fix_audit_batch4_editor.md | 61 | 2026-12-02 | 2 | 归档·保留 |
| docs/archive/audit-batches/fix_audit_batch6_home.md | 178 | 2026-12-02 | 4 | 归档·保留 |
| docs/archive/audit-batches/impl_batch_j2.md | 85 | 2026-12-02 | 1 | 归档·保留 |
| docs/archive/audit-batches/impl_batch_k.md | 112 | 2026-12-02 | 2 | 归档·保留 |
| docs/archive/audit-batches/plan_batch_c_home.md | 182 | 2026-12-02 | 1 | 归档·保留 |
| docs/archive/audit-batches/plan_batch_d_layers.md | 128 | 2026-12-02 | 1 | 归档·保留 |
| docs/archive/audit-batches/plan_batch_f_diag.md | 171 | 2026-12-02 | 1 | 归档·保留 |
| docs/archive/audit-batches/plan_batch_j2_specs.md | 82 | 2026-12-02 | 2 | 归档·保留 |
| docs/archive/audit-batches/scope_batch6_rest.md | 96 | 2026-12-02 | 1 | 归档·保留 |
| docs/archive/audit-full-parts/part_A.md | 145 | 2026-12-02 | 1 | 归档·保留（链待补INDEX） |
| docs/archive/audit-full-parts/part_B.md | 168 | 2026-12-02 | 2 | 归档·保留（链待补INDEX） |
| docs/archive/audit-full-parts/part_C.md | 318 | 2026-12-02 | 1 | 归档·保留（链待补INDEX） |
| docs/archive/audit-full-parts/part_D.md | 286 | 2026-12-02 | 1 | 归档·保留（链待补INDEX） |
| docs/archive/audit-full-parts/part_E.md | 184 | 2026-12-02 | 2 | 归档·保留（链待补INDEX） |
| docs/archive/bridge/INDEX.md | 15 | 2026-12-02 | 4 | 归档·保留 |
| docs/archive/bridge/feat_bridge_m3c.md | 215 | 2026-12-02 | 3 | 归档·保留 |
| docs/archive/bridge/impl_bridge_m1.md | 185 | 2026-12-02 | 3 | 归档·保留 |
| docs/archive/bridge/impl_bridge_m2.md | 97 | 2026-12-02 | 4 | 归档·保留 |
| docs/archive/bridge/impl_bridge_m3a.md | 70 | 2026-12-02 | 3 | 归档·保留 |
| docs/archive/bridge/impl_bridge_m3b_scenarios.md | 97 | 2026-12-02 | 4 | 归档·保留 |
| docs/archive/bridge/plan_app_mcp_bridge.md | 692 | 2026-12-02 | 13 | 归档·保留 |
| docs/archive/bridge/plan_bridge_m3.md | 625 | 2026-12-02 | 9 | 归档·保留 |
| docs/archive/ci-gates/INDEX.md | 12 | 2026-12-06 | 4 | 归档·保留 |
| docs/archive/ci-gates/ci_diag_8c143c5.md | 90 | 2026-12-06 | 2 | 归档·保留 |
| docs/archive/ci-gates/fix_ci_red_0969.md | 47 | 2026-12-06 | 1 | 归档·保留 |
| docs/archive/ci-gates/fix_ci_rustweb.md | 95 | 2026-12-06 | 2 | 归档·保留 |
| docs/archive/ci-gates/fix_ci_zombie_keys.md | 107 | 2026-12-06 | 1 | 归档·保留 |
| docs/archive/docs-governance/INDEX.md | 21 | 2026-12-06 | 4 | 归档·保留 |
| docs/archive/docs-governance/audit_docs_coverage_20261202.md | 115 | 2026-12-06 | 9 | 归档·保留 |
| docs/archive/docs-governance/audit_docs_optimization_20261202.md | 101 | 2026-12-06 | 7 | 归档·保留 |
| docs/archive/docs-governance/eval_docs_index_duplication_20261202.md | 68 | 2026-12-06 | 4 | 归档·保留 |
| docs/archive/docs-governance/fix_ci_docs_index_order_20261202.md | 30 | 2026-12-06 | 2 | 归档·保留 |
| docs/archive/docs-governance/fix_docs_index_generated_20261202.md | 62 | 2026-12-06 | 3 | 归档·保留 |
| docs/archive/docs-governance/fix_docs_naming_unify_20261202.md | 54 | 2026-12-06 | 2 | 归档·保留 |
| docs/archive/docs-governance/fix_docs_redlines_handover_20261202.md | 133 | 2026-12-06 | 6 | 归档·保留 |
| docs/archive/docs-governance/fix_docs_structure_20261202.md | 112 | 2026-12-06 | 3 | 归档·保留 |
| docs/archive/docs-governance/fix_docs_user_pages_en_20261202.md | 87 | 2026-12-06 | 3 | 归档·保留 |
| docs/archive/docs-governance/fix_readme_index_slim_20261202.md | 41 | 2026-12-06 | 2 | 归档·保留 |
| docs/archive/docs-governance/fix_readme_overhaul_20261202.md | 66 | 2026-12-06 | 3 | 归档·保留 |
| docs/archive/docs-governance/fix_readme_screenshots_20261202.md | 73 | 2026-12-06 | 2 | 归档·保留 |
| docs/archive/docs-governance/plan_docs_platform_split_20261202.md | 257 | 2026-12-06 | 4 | 归档·保留 |
| docs/archive/gallery/INDEX.md | 13 | 2026-12-06 | 4 | 归档·保留 |
| docs/archive/gallery/audit_native_gallery_add.md | 46 | 2026-12-06 | 3 | 归档·保留 |
| docs/archive/gallery/fix_gallery_skeleton_spawn.md | 91 | 2026-12-06 | 2 | 归档·保留 |
| docs/archive/gallery/fix_native_gallery_batch.md | 171 | 2026-12-06 | 3 | 归档·保留 |
| docs/archive/gallery/fix_web_gallery_add.md | 107 | 2026-12-06 | 2 | 归档·保留 |
| docs/archive/gallery/fix_web_gallery_add_bar.md | 64 | 2026-12-06 | 3 | 归档·保留 |
| docs/archive/godfile-split/INDEX.md | 14 | 2026-12-02 | 4 | 归档·保留 |
| docs/archive/godfile-split/plan_godfile_split.md | 1571 | 2026-12-06 | 7 | 归档·保留 |
| docs/archive/godfile-split/refactor_colorhex_consolidate.md | 128 | 2026-12-02 | 3 | 归档·保留 |
| docs/archive/godfile-split/refactor_home_split.md | 153 | 2026-12-02 | 3 | 归档·保留 |
| docs/archive/godfile-split/refactor_icons_single_source.md | 85 | 2026-12-02 | 3 | 归档·保留 |
| docs/archive/godfile-split/refactor_imageviews_split.md | 166 | 2026-12-02 | 3 | 归档·保留 |
| docs/archive/godfile-split/refactor_split_merge_0977.md | 59 | 2026-12-02 | 3 | 归档·保留 |
| docs/archive/landing/INDEX.md | 9 | 2026-12-02 | 4 | 归档·保留 |
| docs/archive/landing/landing_plan.md | 272 | 2026-12-02 | 4 | 归档·保留 |
| docs/archive/seed/INDEX.md | 16 | 2026-12-06 | 4 | 归档·保留 |
| docs/archive/seed/feat_seed_demo_backfill.md | 104 | 2026-12-06 | 1 | 归档·保留 |
| docs/archive/seed/feat_seed_placeholder_coverage.md | 107 | 2026-12-06 | 1 | 归档·保留 |
| docs/archive/seed/fix_factory_seed_i18n_2.md | 85 | 2026-12-06 | 1 | 归档·保留 |
| docs/archive/seed/fix_seed_placeholder_i18n.md | 67 | 2026-12-06 | 1 | 归档·保留 |
| docs/archive/seed/fix_seed_replant_gate_20261203.md | 66 | 2026-12-06 | 1 | 归档·保留 |
| docs/archive/seed/fix_seed_scenario_ja_tw_rounds_20261202.md | 32 | 2026-12-06 | 1 | 归档·保留 |
| docs/archive/seed/fix_seed_set_first_memo_removed_20261202.md | 57 | 2026-12-06 | 1 | 冗余·合并（被reports超集版替换） |
| docs/archive/seed/fix_web_firstframe_sync_seed.md | 112 | 2026-12-06 | 2 | 归档·保留 |
| docs/archive/selftest/INDEX.md | 15 | 2026-12-02 | 4 | 归档·保留 |
| docs/archive/selftest/impl_selftest_u2u3u5.md | 141 | 2026-12-02 | 3 | 归档·保留 |
| docs/archive/selftest/impl_uitest_u0.md | 137 | 2026-12-02 | 3 | 归档·保留 |
| docs/archive/selftest/impl_uitest_u1.md | 60 | 2026-12-02 | 2 | 归档·保留 |
| docs/archive/selftest/impl_uitest_u4a.md | 63 | 2026-12-02 | 2 | 归档·保留 |
| docs/archive/selftest/impl_uitest_u4b.md | 127 | 2026-12-02 | 3 | 归档·保留 |
| docs/archive/selftest/plan_selftest_coverage.md | 1017 | 2026-12-02 | 50 | 归档·保留 |
| docs/archive/selftest/plan_ui_selftest_driver.md | 734 | 2026-12-02 | 9 | 归档·保留 |
| docs/archive/slash/INDEX.md | 14 | 2026-12-02 | 4 | 归档·保留 |
| docs/archive/slash/audit_markdown_slash.md | 192 | 2026-12-02 | 2 | 归档·保留 |
| docs/archive/slash/audit_slash_anchor_progress.md | 163 | 2026-12-02 | 1 | 归档·保留 |
| docs/archive/slash/audit_slash_md_report.md | 200 | 2026-12-02 | 2 | 归档·保留 |
| docs/archive/slash/audit_slash_text.md | 114 | 2026-12-02 | 1 | 归档·保留 |
| docs/archive/slash/diagnose_batch2_slash.md | 183 | 2026-12-02 | 1 | 归档·保留 |
| docs/archive/slash/fix_slash_menu_new_items.md | 116 | 2026-12-02 | 3 | 归档·保留 |
| docs/archive/splash/INDEX.md | 23 | 2026-12-06 | 4 | 归档·保留 |
| docs/archive/splash/audit_web_launch_readability.md | 126 | 2026-12-06 | 1 | 归档·保留 |
| docs/archive/splash/feat_web_splash_replica.md | 148 | 2026-12-06 | 3 | 归档·保留 |
| docs/archive/splash/feat_web_splash_rust_page.md | 111 | 2026-12-06 | 1 | 归档·保留 |
| docs/archive/splash/fix_splash_flash_sequence.md | 160 | 2026-12-06 | 3 | 归档·保留 |
| docs/archive/splash/fix_web_splash_anim_root.md | 136 | 2026-12-06 | 1 | 归档·保留 |
| docs/archive/splash/fix_web_splash_bands_r2.md | 184 | 2026-12-06 | 1 | 归档·保留 |
| docs/archive/splash/fix_web_splash_body_model.md | 78 | 2026-12-06 | 1 | 归档·保留 |
| docs/archive/splash/fix_web_splash_chrome_zones.md | 143 | 2026-12-06 | 1 | 归档·保留 |
| docs/archive/splash/fix_web_splash_dark.md | 76 | 2026-12-06 | 1 | 归档·保留 |
| docs/archive/splash/fix_web_splash_fullbleed.md | 208 | 2026-12-06 | 1 | 归档·保留 |
| docs/archive/splash/fix_web_splash_gradient_coverage.md | 225 | 2026-12-06 | 1 | 归档·保留 |
| docs/archive/splash/fix_web_splash_safearea.md | 73 | 2026-12-06 | 1 | 归档·保留 |
| docs/archive/splash/fix_web_splash_single_color.md | 69 | 2026-12-06 | 1 | 归档·保留 |
| docs/archive/splash/fix_web_splash_single_file.md | 128 | 2026-12-06 | 1 | 归档·保留 |
| docs/archive/splash/opt_web_splash_pacing.md | 81 | 2026-12-06 | 1 | 归档·保留 |
| docs/archive/statusbar/INDEX.md | 20 | 2026-12-06 | 4 | 归档·保留 |
| docs/archive/statusbar/diag_statusbar_dark.md | 48 | 2026-12-06 | 4 | 归档·保留 |
| docs/archive/statusbar/fix_statusbar_appearance_toggle.md | 238 | 2026-12-06 | 2 | 归档·保留 |
| docs/archive/statusbar/fix_statusbar_appearance_trigger.md | 78 | 2026-12-06 | 2 | 归档·保留 |
| docs/archive/statusbar/fix_statusbar_band_content.md | 60 | 2026-12-06 | 2 | 归档·保留 |
| docs/archive/statusbar/fix_statusbar_dynamic.md | 229 | 2026-12-06 | 3 | 归档·保留 |
| docs/archive/statusbar/fix_statusbar_render_sample.md | 91 | 2026-12-06 | 3 | 归档·保留 |
| docs/archive/statusbar/fix_statusbar_rollback_all.md | 144 | 2026-12-06 | 2 | 归档·保留 |
| docs/archive/statusbar/fix_statusbar_root_fullbleed.md | 75 | 2026-12-06 | 2 | 归档·保留 |
| docs/archive/statusbar/fix_statusbar_sampling.md | 205 | 2026-12-06 | 3 | 归档·保留 |
| docs/archive/statusbar/fix_statusbar_sampling_integrity.md | 136 | 2026-12-06 | 2 | 归档·保留 |
| docs/archive/statusbar/impl_statusbar_native_adaptation.md | 64 | 2026-12-06 | 2 | 归档·保留 |
| docs/archive/statusbar/remove_statusbar_sampling.md | 182 | 2026-12-06 | 3 | 归档·保留 |
| docs/archive/title-capsule/INDEX.md | 23 | 2026-12-06 | 4 | 归档·保留 |
| docs/archive/title-capsule/audit_title_caret_ghost.md | 62 | 2026-12-06 | 1 | 归档·保留 |
| docs/archive/title-capsule/audit_title_input.md | 108 | 2026-12-06 | 4 | 归档·保留 |
| docs/archive/title-capsule/fix_title_capsule_center.md | 107 | 2026-12-06 | 3 | 归档·保留 |
| docs/archive/title-capsule/fix_title_capsule_center2.md | 118 | 2026-12-06 | 2 | 归档·保留 |
| docs/archive/title-capsule/fix_title_capsule_reedit.md | 100 | 2026-12-06 | 4 | 归档·保留 |
| docs/archive/title-capsule/fix_title_capsule_web_align.md | 110 | 2026-12-06 | 2 | 归档·保留 |
| docs/archive/title-capsule/fix_title_caret_center.md | 98 | 2026-12-06 | 2 | 归档·保留 |
| docs/archive/title-capsule/fix_title_caret_start.md | 110 | 2026-12-06 | 2 | 归档·保留 |
| docs/archive/title-capsule/fix_title_center_short.md | 79 | 2026-12-06 | 3 | 归档·保留 |
| docs/archive/title-capsule/fix_title_center_short_text.md | 76 | 2026-12-06 | 3 | 归档·保留 |
| docs/archive/title-capsule/fix_title_commit_propagation.md | 60 | 2026-12-06 | 1 | 归档·保留 |
| docs/archive/title-capsule/fix_title_compact_freeze.md | 100 | 2026-12-06 | 2 | 归档·保留 |
| docs/archive/title-capsule/fix_title_glyph_center.md | 94 | 2026-12-06 | 2 | 归档·保留 |
| docs/archive/title-capsule/fix_title_vertical_render.md | 148 | 2026-12-06 | 2 | 归档·保留 |
| docs/archive/title-capsule/plan_title_tap_caret.md | 236 | 2026-12-06 | 4 | 归档·保留 |
| docs/archive/undo/INDEX.md | 15 | 2026-12-06 | 4 | 归档·保留 |
| docs/archive/undo/fix_undo_redo_apply.md | 77 | 2026-12-06 | 3 | 归档·保留 |
| docs/archive/undo/fix_undo_step5_selection.md | 116 | 2026-12-06 | 3 | 归档·保留 |
| docs/archive/undo/fix_undo_step7_adjudicate.md | 76 | 2026-12-06 | 2 | 归档·保留 |
| docs/archive/undo/fix_undo_system_ui_feedback.md | 84 | 2026-12-06 | 1 | 归档·保留 |
| docs/archive/undo/fix_undo_view_sync_step7.md | 99 | 2026-12-06 | 2 | 归档·保留 |
| docs/archive/undo/impl_editor_undo_e2.md | 82 | 2026-12-06 | 5 | 归档·保留 |
| docs/archive/undo/refactor_undo_history_core.md | 85 | 2026-12-06 | 2 | 归档·保留 |
| docs/archive/weather/INDEX.md | 18 | 2026-12-06 | 4 | 归档·保留 |
| docs/archive/weather/audit_search_weather.md | 143 | 2026-12-06 | 4 | 归档·保留 |
| docs/archive/weather/audit_weather_settings_gap.md | 114 | 2026-12-06 | 2 | 归档·保留 |
| docs/archive/weather/feat_weather_i18n.md | 133 | 2026-12-06 | 4 | 归档·保留 |
| docs/archive/weather/fix_native_weather_district.md | 126 | 2026-12-06 | 1 | 归档·保留 |
| docs/archive/weather/fix_native_weather_lang_coverage.md | 73 | 2026-12-06 | 1 | 归档·保留 |
| docs/archive/weather/fix_trailing_atomic_weather_archive.md | 101 | 2026-12-06 | 2 | 归档·保留 |
| docs/archive/weather/fix_weather_subtitle_i18n.md | 87 | 2026-12-06 | 3 | 归档·保留 |
| docs/archive/weather/impl_weather_settings.md | 63 | 2026-12-06 | 4 | 归档·保留 |
| docs/archive/weather/impl_weather_tail.md | 85 | 2026-12-06 | 2 | 归档·保留 |
| docs/archive/weather/plan_weather_settings.md | 149 | 2026-12-06 | 5 | 归档·保留 |

## 附录 B、打包链逐份清单

阶段二逐链执行时以本清单对账（移动后链内文件数须与此一致）。


### B.1 release-legacy（87 份）

- docs/reports/merge_09114_20261204.md
- docs/reports/merge_09115_20261204.md
- docs/reports/merge_09116_20261204.md
- docs/reports/merge_09117_20261204.md
- docs/reports/merge_09118_20261205.md
- docs/reports/merge_09119_20261205.md
- docs/reports/release_0.9.100.md
- docs/reports/release_0.9.101.md
- docs/reports/release_0.9.102.md
- docs/reports/release_0.9.103.md
- docs/reports/release_0.9.104.md
- docs/reports/release_0.9.105.md
- docs/reports/release_0.9.106.md
- docs/reports/release_0.9.107.md
- docs/reports/release_0.9.108.md
- docs/reports/release_0.9.109.md
- docs/reports/release_0.9.110.md
- docs/reports/release_0.9.111.md
- docs/reports/release_0.9.112.md
- docs/reports/release_0.9.113.md
- docs/reports/release_0.9.114.md
- docs/reports/release_0.9.115.md
- docs/reports/release_0.9.116.md
- docs/reports/release_0.9.117.md
- docs/reports/release_0.9.118.md
- docs/reports/release_0.9.119.md
- docs/reports/release_0.9.120.md
- docs/reports/release_0.9.121.md
- docs/reports/release_0.9.122.md
- docs/reports/release_0.9.123.md
- docs/reports/release_0.9.124.md
- docs/reports/release_0.9.125.md
- docs/reports/release_0.9.126.md
- docs/reports/release_0.9.127.md
- docs/reports/release_0.9.128.md
- docs/reports/release_0.9.129.md
- docs/reports/release_0.9.130.md
- docs/reports/release_0.9.131.md
- docs/reports/release_0.9.132.md
- docs/reports/release_0.9.133.md
- docs/reports/release_0.9.54.md
- docs/reports/release_0.9.55.md
- docs/reports/release_0.9.56.md
- docs/reports/release_0.9.57.md
- docs/reports/release_0.9.58.md
- docs/reports/release_0.9.59.md
- docs/reports/release_0.9.60.md
- docs/reports/release_0.9.61.md
- docs/reports/release_0.9.62.md
- docs/reports/release_0.9.63.md
- docs/reports/release_0.9.64.md
- docs/reports/release_0.9.65.md
- docs/reports/release_0.9.66.md
- docs/reports/release_0.9.67.md
- docs/reports/release_0.9.68.md
- docs/reports/release_0.9.69.md
- docs/reports/release_0.9.70.md
- docs/reports/release_0.9.71.md
- docs/reports/release_0.9.72.md
- docs/reports/release_0.9.73.md
- docs/reports/release_0.9.74.md
- docs/reports/release_0.9.75.md
- docs/reports/release_0.9.76.md
- docs/reports/release_0.9.77.md
- docs/reports/release_0.9.78.md
- docs/reports/release_0.9.79.md
- docs/reports/release_0.9.80.md
- docs/reports/release_0.9.81.md
- docs/reports/release_0.9.82.md
- docs/reports/release_0.9.83.md
- docs/reports/release_0.9.84.md
- docs/reports/release_0.9.85.md
- docs/reports/release_0.9.86.md
- docs/reports/release_0.9.87.md
- docs/reports/release_0.9.88.md
- docs/reports/release_0.9.89.md
- docs/reports/release_0.9.90.md
- docs/reports/release_0.9.91.md
- docs/reports/release_0.9.92.md
- docs/reports/release_0.9.93.md
- docs/reports/release_0.9.94.md
- docs/reports/release_0.9.95.md
- docs/reports/release_0.9.96.md
- docs/reports/release_0.9.97.md
- docs/reports/release_0.9.98.md
- docs/reports/release_0.9.99.md
- docs/reports/verify_0.9.108_install_20261203.md

### B.2 bg（17 份）

- docs/reports/eval_bg_image_option.md
- docs/reports/feat_bg_blur_adaptive_veil.md
- docs/reports/feat_bg_image_option.md
- docs/reports/fix_bg_apply_instant.md
- docs/reports/fix_bg_bottom_band_5.md
- docs/reports/fix_bg_bottom_edge.md
- docs/reports/fix_bg_extreme_blur_band.md
- docs/reports/fix_bg_first_entry_flash.md
- docs/reports/fix_bg_image_edges.md
- docs/reports/fix_bg_sheet_remove_stale_20261204.md
- docs/reports/fix_bg_sheet_remove_stale_r2_20261204.md
- docs/reports/fix_bg_transition_flash.md
- docs/reports/fix_light_bg_dae3f0.md
- docs/reports/fix_web_bg_root_single_20261205.md
- docs/reports/fix_web_bg_single_holder.md
- docs/reports/fix_web_editor_scroll_bg_seam_20261204.md
- docs/reports/fix_web_light_bg_dae3f0.md

### B.3 deploy-web（10 份）

- docs/reports/deploy_web_20261201.md
- docs/reports/deploy_web_batch7_20261205.md
- docs/reports/deploy_web_batch8_20261206.md
- docs/reports/deploy_web_merge_batch2_20261203.md
- docs/reports/deploy_web_merge_batch3_20261203.md
- docs/reports/deploy_web_merge_batch4_20261204.md
- docs/reports/deploy_web_merge_batch5_20261204.md
- docs/reports/deploy_web_merge_batch6_20261205.md
- docs/reports/deploy_web_merge_batch_20261203.md
- docs/reports/deploy_web_scrolltrace_20261205.md

### B.4 diagnose（9 份）

- docs/reports/diagnose_addatt_imgpage.md
- docs/reports/diagnose_attachment_open.md
- docs/reports/diagnose_bgsheet_after_att.md
- docs/reports/diagnose_click_dead_round2.md
- docs/reports/diagnose_list_cover.md
- docs/reports/diagnose_music_twocol_align_20261202.md
- docs/reports/diagnose_persist_premutation_leak_20261202.md
- docs/reports/diagnose_settings_topbar.md
- docs/reports/diagnose_transition_consistency.md

### B.5 hashtag（8 份）

- docs/reports/fix_editor_hashtag_pill_20261204.md
- docs/reports/fix_hashtag_enter_form_20261205.md
- docs/reports/fix_hashtag_fullchain_20261204.md
- docs/reports/fix_hashtag_list_surface_20261204.md
- docs/reports/fix_pill_no_hash_20261205.md
- docs/reports/fix_run_decor_todo_hashtag_20261205.md
- docs/reports/impl_card_tag_no_hash_20261204.md
- docs/reports/restore_hashtag_20261204.md

### B.6 audit-full-parts（7 份）

- docs/reports/audit_full_2026-11-27.md
- docs/reports/audit_full_20261129.md
- docs/reports/audit_full_a_home.md
- docs/reports/audit_full_b_editor.md
- docs/reports/audit_full_c_settings.md
- docs/reports/audit_full_d_media.md
- docs/reports/audit_full_e_platform.md

### B.7 repay（5 份）

- docs/reports/repay_patch_debt_1.md
- docs/reports/repay_patch_debt_2.md
- docs/reports/repay_patch_debt_3.md
- docs/reports/repay_patch_debt_4.md
- docs/reports/repay_patch_debt_5.md

### B.8 gesture-avatar（4 份）

- docs/reports/feat_gesture_avatar_merge_20261204.md
- docs/reports/feat_gesture_avatar_merge_web_20261204.md
- docs/reports/feat_gesture_avatar_web_row_20261204.md
- docs/reports/impl_home_avatar_20261204.md

### B.9 editor-tap（4 份）

- docs/reports/audit_canvas_focus_gesture.md
- docs/reports/fix_editor_body_tap_focus_20261204.md
- docs/reports/fix_editor_selection_drag_arbitration_20261204.md
- docs/reports/fix_editor_tap_session_20261204.md

### B.10 weather（1 份）

- docs/reports/fix_web_weather_inject.md

### B.11 landing（1 份）

- docs/reports/proposals_optimization.md

### B.12 docs-governance（1 份）

- docs/reports/audit_specs_report.md

## 九、阶段二执行账（2026-12-16 执行）

执行口径：移动不改名保裸名链接，路径形引用同步改指；每链结案核对门（现行口径承接点在位、链内无在途未结项）逐链过后执行。reports 795→637（打包 154、删除 3、seed 合并净移出 1），archive 147→310（含新链 INDEX 9 份）。

### 9.1 打包归档逐份账（154 份）

| 原路径 | 去向 | 理由 |
|---|---|---|
| docs/reports/merge_09114_20261204.md | docs/archive/release-legacy/merge_09114_20261204.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/merge_09115_20261204.md | docs/archive/release-legacy/merge_09115_20261204.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/merge_09116_20261204.md | docs/archive/release-legacy/merge_09116_20261204.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/merge_09117_20261204.md | docs/archive/release-legacy/merge_09117_20261204.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/merge_09118_20261205.md | docs/archive/release-legacy/merge_09118_20261205.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/merge_09119_20261205.md | docs/archive/release-legacy/merge_09119_20261205.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.100.md | docs/archive/release-legacy/release_0.9.100.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.101.md | docs/archive/release-legacy/release_0.9.101.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.102.md | docs/archive/release-legacy/release_0.9.102.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.103.md | docs/archive/release-legacy/release_0.9.103.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.104.md | docs/archive/release-legacy/release_0.9.104.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.105.md | docs/archive/release-legacy/release_0.9.105.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.106.md | docs/archive/release-legacy/release_0.9.106.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.107.md | docs/archive/release-legacy/release_0.9.107.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.108.md | docs/archive/release-legacy/release_0.9.108.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.109.md | docs/archive/release-legacy/release_0.9.109.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.110.md | docs/archive/release-legacy/release_0.9.110.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.111.md | docs/archive/release-legacy/release_0.9.111.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.112.md | docs/archive/release-legacy/release_0.9.112.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.113.md | docs/archive/release-legacy/release_0.9.113.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.114.md | docs/archive/release-legacy/release_0.9.114.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.115.md | docs/archive/release-legacy/release_0.9.115.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.116.md | docs/archive/release-legacy/release_0.9.116.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.117.md | docs/archive/release-legacy/release_0.9.117.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.118.md | docs/archive/release-legacy/release_0.9.118.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.119.md | docs/archive/release-legacy/release_0.9.119.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.120.md | docs/archive/release-legacy/release_0.9.120.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.121.md | docs/archive/release-legacy/release_0.9.121.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.122.md | docs/archive/release-legacy/release_0.9.122.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.123.md | docs/archive/release-legacy/release_0.9.123.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.124.md | docs/archive/release-legacy/release_0.9.124.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.125.md | docs/archive/release-legacy/release_0.9.125.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.126.md | docs/archive/release-legacy/release_0.9.126.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.127.md | docs/archive/release-legacy/release_0.9.127.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.128.md | docs/archive/release-legacy/release_0.9.128.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.129.md | docs/archive/release-legacy/release_0.9.129.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.130.md | docs/archive/release-legacy/release_0.9.130.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.131.md | docs/archive/release-legacy/release_0.9.131.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.132.md | docs/archive/release-legacy/release_0.9.132.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.133.md | docs/archive/release-legacy/release_0.9.133.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.54.md | docs/archive/release-legacy/release_0.9.54.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.55.md | docs/archive/release-legacy/release_0.9.55.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.56.md | docs/archive/release-legacy/release_0.9.56.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.57.md | docs/archive/release-legacy/release_0.9.57.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.58.md | docs/archive/release-legacy/release_0.9.58.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.59.md | docs/archive/release-legacy/release_0.9.59.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.60.md | docs/archive/release-legacy/release_0.9.60.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.61.md | docs/archive/release-legacy/release_0.9.61.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.62.md | docs/archive/release-legacy/release_0.9.62.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.63.md | docs/archive/release-legacy/release_0.9.63.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.64.md | docs/archive/release-legacy/release_0.9.64.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.65.md | docs/archive/release-legacy/release_0.9.65.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.66.md | docs/archive/release-legacy/release_0.9.66.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.67.md | docs/archive/release-legacy/release_0.9.67.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.68.md | docs/archive/release-legacy/release_0.9.68.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.69.md | docs/archive/release-legacy/release_0.9.69.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.70.md | docs/archive/release-legacy/release_0.9.70.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.71.md | docs/archive/release-legacy/release_0.9.71.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.72.md | docs/archive/release-legacy/release_0.9.72.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.73.md | docs/archive/release-legacy/release_0.9.73.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.74.md | docs/archive/release-legacy/release_0.9.74.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.75.md | docs/archive/release-legacy/release_0.9.75.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.76.md | docs/archive/release-legacy/release_0.9.76.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.77.md | docs/archive/release-legacy/release_0.9.77.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.78.md | docs/archive/release-legacy/release_0.9.78.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.79.md | docs/archive/release-legacy/release_0.9.79.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.80.md | docs/archive/release-legacy/release_0.9.80.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.81.md | docs/archive/release-legacy/release_0.9.81.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.82.md | docs/archive/release-legacy/release_0.9.82.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.83.md | docs/archive/release-legacy/release_0.9.83.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.84.md | docs/archive/release-legacy/release_0.9.84.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.85.md | docs/archive/release-legacy/release_0.9.85.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.86.md | docs/archive/release-legacy/release_0.9.86.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.87.md | docs/archive/release-legacy/release_0.9.87.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.88.md | docs/archive/release-legacy/release_0.9.88.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.89.md | docs/archive/release-legacy/release_0.9.89.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.90.md | docs/archive/release-legacy/release_0.9.90.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.91.md | docs/archive/release-legacy/release_0.9.91.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.92.md | docs/archive/release-legacy/release_0.9.92.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.93.md | docs/archive/release-legacy/release_0.9.93.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.94.md | docs/archive/release-legacy/release_0.9.94.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.95.md | docs/archive/release-legacy/release_0.9.95.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.96.md | docs/archive/release-legacy/release_0.9.96.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.97.md | docs/archive/release-legacy/release_0.9.97.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.98.md | docs/archive/release-legacy/release_0.9.98.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/release_0.9.99.md | docs/archive/release-legacy/release_0.9.99.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/verify_0.9.108_install_20261203.md | docs/archive/release-legacy/verify_0.9.108_install_20261203.md | 0.9.x 版本账全结案，CHANGELOG 分组索引承接；D4 只查 reports 现行版，1.x 23 份留 reports |
| docs/reports/eval_bg_image_option.md | docs/archive/bg/eval_bg_image_option.md | 背景子系统根单源收口、CONTEXT 已记不再另线；PDF 背景一件归 pdf 链不在此列 |
| docs/reports/feat_bg_blur_adaptive_veil.md | docs/archive/bg/feat_bg_blur_adaptive_veil.md | 背景子系统根单源收口、CONTEXT 已记不再另线；PDF 背景一件归 pdf 链不在此列 |
| docs/reports/feat_bg_image_option.md | docs/archive/bg/feat_bg_image_option.md | 背景子系统根单源收口、CONTEXT 已记不再另线；PDF 背景一件归 pdf 链不在此列 |
| docs/reports/fix_bg_apply_instant.md | docs/archive/bg/fix_bg_apply_instant.md | 背景子系统根单源收口、CONTEXT 已记不再另线；PDF 背景一件归 pdf 链不在此列 |
| docs/reports/fix_bg_bottom_band_5.md | docs/archive/bg/fix_bg_bottom_band_5.md | 背景子系统根单源收口、CONTEXT 已记不再另线；PDF 背景一件归 pdf 链不在此列 |
| docs/reports/fix_bg_bottom_edge.md | docs/archive/bg/fix_bg_bottom_edge.md | 背景子系统根单源收口、CONTEXT 已记不再另线；PDF 背景一件归 pdf 链不在此列 |
| docs/reports/fix_bg_extreme_blur_band.md | docs/archive/bg/fix_bg_extreme_blur_band.md | 背景子系统根单源收口、CONTEXT 已记不再另线；PDF 背景一件归 pdf 链不在此列 |
| docs/reports/fix_bg_first_entry_flash.md | docs/archive/bg/fix_bg_first_entry_flash.md | 背景子系统根单源收口、CONTEXT 已记不再另线；PDF 背景一件归 pdf 链不在此列 |
| docs/reports/fix_bg_image_edges.md | docs/archive/bg/fix_bg_image_edges.md | 背景子系统根单源收口、CONTEXT 已记不再另线；PDF 背景一件归 pdf 链不在此列 |
| docs/reports/fix_bg_sheet_remove_stale_20261204.md | docs/archive/bg/fix_bg_sheet_remove_stale_20261204.md | 背景子系统根单源收口、CONTEXT 已记不再另线；PDF 背景一件归 pdf 链不在此列 |
| docs/reports/fix_bg_sheet_remove_stale_r2_20261204.md | docs/archive/bg/fix_bg_sheet_remove_stale_r2_20261204.md | 背景子系统根单源收口、CONTEXT 已记不再另线；PDF 背景一件归 pdf 链不在此列 |
| docs/reports/fix_bg_transition_flash.md | docs/archive/bg/fix_bg_transition_flash.md | 背景子系统根单源收口、CONTEXT 已记不再另线；PDF 背景一件归 pdf 链不在此列 |
| docs/reports/fix_light_bg_dae3f0.md | docs/archive/bg/fix_light_bg_dae3f0.md | 背景子系统根单源收口、CONTEXT 已记不再另线；PDF 背景一件归 pdf 链不在此列 |
| docs/reports/fix_web_bg_root_single_20261205.md | docs/archive/bg/fix_web_bg_root_single_20261205.md | 背景子系统根单源收口、CONTEXT 已记不再另线；PDF 背景一件归 pdf 链不在此列 |
| docs/reports/fix_web_bg_single_holder.md | docs/archive/bg/fix_web_bg_single_holder.md | 背景子系统根单源收口、CONTEXT 已记不再另线；PDF 背景一件归 pdf 链不在此列 |
| docs/reports/fix_web_editor_scroll_bg_seam_20261204.md | docs/archive/bg/fix_web_editor_scroll_bg_seam_20261204.md | 背景子系统根单源收口、CONTEXT 已记不再另线；PDF 背景一件归 pdf 链不在此列 |
| docs/reports/fix_web_light_bg_dae3f0.md | docs/archive/bg/fix_web_light_bg_dae3f0.md | 背景子系统根单源收口、CONTEXT 已记不再另线；PDF 背景一件归 pdf 链不在此列 |
| docs/reports/deploy_web_20261201.md | docs/archive/deploy-web/deploy_web_20261201.md | 12-06 前部署批生产戳已被后续戳取代，里程碑入 CHANGELOG |
| docs/reports/deploy_web_batch7_20261205.md | docs/archive/deploy-web/deploy_web_batch7_20261205.md | 12-06 前部署批生产戳已被后续戳取代，里程碑入 CHANGELOG |
| docs/reports/deploy_web_batch8_20261206.md | docs/archive/deploy-web/deploy_web_batch8_20261206.md | 12-06 前部署批生产戳已被后续戳取代，里程碑入 CHANGELOG |
| docs/reports/deploy_web_merge_batch2_20261203.md | docs/archive/deploy-web/deploy_web_merge_batch2_20261203.md | 12-06 前部署批生产戳已被后续戳取代，里程碑入 CHANGELOG |
| docs/reports/deploy_web_merge_batch3_20261203.md | docs/archive/deploy-web/deploy_web_merge_batch3_20261203.md | 12-06 前部署批生产戳已被后续戳取代，里程碑入 CHANGELOG |
| docs/reports/deploy_web_merge_batch4_20261204.md | docs/archive/deploy-web/deploy_web_merge_batch4_20261204.md | 12-06 前部署批生产戳已被后续戳取代，里程碑入 CHANGELOG |
| docs/reports/deploy_web_merge_batch5_20261204.md | docs/archive/deploy-web/deploy_web_merge_batch5_20261204.md | 12-06 前部署批生产戳已被后续戳取代，里程碑入 CHANGELOG |
| docs/reports/deploy_web_merge_batch6_20261205.md | docs/archive/deploy-web/deploy_web_merge_batch6_20261205.md | 12-06 前部署批生产戳已被后续戳取代，里程碑入 CHANGELOG |
| docs/reports/deploy_web_merge_batch_20261203.md | docs/archive/deploy-web/deploy_web_merge_batch_20261203.md | 12-06 前部署批生产戳已被后续戳取代，里程碑入 CHANGELOG |
| docs/reports/deploy_web_scrolltrace_20261205.md | docs/archive/deploy-web/deploy_web_scrolltrace_20261205.md | 12-06 前部署批生产戳已被后续戳取代，里程碑入 CHANGELOG |
| docs/reports/diagnose_addatt_imgpage.md | docs/archive/diagnose/diagnose_addatt_imgpage.md | 11-24 前后确诊组，定因结论被后续 fix 承接，INDEX 注承接点 |
| docs/reports/diagnose_attachment_open.md | docs/archive/diagnose/diagnose_attachment_open.md | 11-24 前后确诊组，定因结论被后续 fix 承接，INDEX 注承接点 |
| docs/reports/diagnose_bgsheet_after_att.md | docs/archive/diagnose/diagnose_bgsheet_after_att.md | 11-24 前后确诊组，定因结论被后续 fix 承接，INDEX 注承接点 |
| docs/reports/diagnose_click_dead_round2.md | docs/archive/diagnose/diagnose_click_dead_round2.md | 11-24 前后确诊组，定因结论被后续 fix 承接，INDEX 注承接点 |
| docs/reports/diagnose_list_cover.md | docs/archive/diagnose/diagnose_list_cover.md | 11-24 前后确诊组，定因结论被后续 fix 承接，INDEX 注承接点 |
| docs/reports/diagnose_music_twocol_align_20261202.md | docs/archive/diagnose/diagnose_music_twocol_align_20261202.md | 11-24 前后确诊组，定因结论被后续 fix 承接，INDEX 注承接点 |
| docs/reports/diagnose_persist_premutation_leak_20261202.md | docs/archive/diagnose/diagnose_persist_premutation_leak_20261202.md | 11-24 前后确诊组，定因结论被后续 fix 承接，INDEX 注承接点 |
| docs/reports/diagnose_settings_topbar.md | docs/archive/diagnose/diagnose_settings_topbar.md | 11-24 前后确诊组，定因结论被后续 fix 承接，INDEX 注承接点 |
| docs/reports/diagnose_transition_consistency.md | docs/archive/diagnose/diagnose_transition_consistency.md | 11-24 前后确诊组，定因结论被后续 fix 承接，INDEX 注承接点 |
| docs/reports/fix_editor_hashtag_pill_20261204.md | docs/archive/hashtag/fix_editor_hashtag_pill_20261204.md | 胶囊/去#/全链映射 12-04→05 收口，Web 在途项已结（含游程 todo/hashtag 承接） |
| docs/reports/fix_hashtag_enter_form_20261205.md | docs/archive/hashtag/fix_hashtag_enter_form_20261205.md | 胶囊/去#/全链映射 12-04→05 收口，Web 在途项已结（含游程 todo/hashtag 承接） |
| docs/reports/fix_hashtag_fullchain_20261204.md | docs/archive/hashtag/fix_hashtag_fullchain_20261204.md | 胶囊/去#/全链映射 12-04→05 收口，Web 在途项已结（含游程 todo/hashtag 承接） |
| docs/reports/fix_hashtag_list_surface_20261204.md | docs/archive/hashtag/fix_hashtag_list_surface_20261204.md | 胶囊/去#/全链映射 12-04→05 收口，Web 在途项已结（含游程 todo/hashtag 承接） |
| docs/reports/fix_pill_no_hash_20261205.md | docs/archive/hashtag/fix_pill_no_hash_20261205.md | 胶囊/去#/全链映射 12-04→05 收口，Web 在途项已结（含游程 todo/hashtag 承接） |
| docs/reports/fix_run_decor_todo_hashtag_20261205.md | docs/archive/hashtag/fix_run_decor_todo_hashtag_20261205.md | 胶囊/去#/全链映射 12-04→05 收口，Web 在途项已结（含游程 todo/hashtag 承接） |
| docs/reports/impl_card_tag_no_hash_20261204.md | docs/archive/hashtag/impl_card_tag_no_hash_20261204.md | 胶囊/去#/全链映射 12-04→05 收口，Web 在途项已结（含游程 todo/hashtag 承接） |
| docs/reports/restore_hashtag_20261204.md | docs/archive/hashtag/restore_hashtag_20261204.md | 胶囊/去#/全链映射 12-04→05 收口，Web 在途项已结（含游程 todo/hashtag 承接） |
| docs/reports/audit_full_2026-11-27.md | docs/archive/audit-full-parts/audit_full_2026-11-27.md | 与归档原始分片同源，结论被后续审计轮次与现行层承接；同批补链 INDEX 注明两层关系 |
| docs/reports/audit_full_20261129.md | docs/archive/audit-full-parts/audit_full_20261129.md | 与归档原始分片同源，结论被后续审计轮次与现行层承接；同批补链 INDEX 注明两层关系 |
| docs/reports/audit_full_a_home.md | docs/archive/audit-full-parts/audit_full_a_home.md | 与归档原始分片同源，结论被后续审计轮次与现行层承接；同批补链 INDEX 注明两层关系 |
| docs/reports/audit_full_b_editor.md | docs/archive/audit-full-parts/audit_full_b_editor.md | 与归档原始分片同源，结论被后续审计轮次与现行层承接；同批补链 INDEX 注明两层关系 |
| docs/reports/audit_full_c_settings.md | docs/archive/audit-full-parts/audit_full_c_settings.md | 与归档原始分片同源，结论被后续审计轮次与现行层承接；同批补链 INDEX 注明两层关系 |
| docs/reports/audit_full_d_media.md | docs/archive/audit-full-parts/audit_full_d_media.md | 与归档原始分片同源，结论被后续审计轮次与现行层承接；同批补链 INDEX 注明两层关系 |
| docs/reports/audit_full_e_platform.md | docs/archive/audit-full-parts/audit_full_e_platform.md | 与归档原始分片同源，结论被后续审计轮次与现行层承接；同批补链 INDEX 注明两层关系 |
| docs/reports/repay_patch_debt_1.md | docs/archive/repay/repay_patch_debt_1.md | 补丁债偿还五批已偿还结案 |
| docs/reports/repay_patch_debt_2.md | docs/archive/repay/repay_patch_debt_2.md | 补丁债偿还五批已偿还结案 |
| docs/reports/repay_patch_debt_3.md | docs/archive/repay/repay_patch_debt_3.md | 补丁债偿还五批已偿还结案 |
| docs/reports/repay_patch_debt_4.md | docs/archive/repay/repay_patch_debt_4.md | 补丁债偿还五批已偿还结案 |
| docs/reports/repay_patch_debt_5.md | docs/archive/repay/repay_patch_debt_5.md | 补丁债偿还五批已偿还结案 |
| docs/reports/feat_gesture_avatar_merge_20261204.md | docs/archive/gesture-avatar/feat_gesture_avatar_merge_20261204.md | 手势页头像条双端落地与首页头像派生 12-04 收口 |
| docs/reports/feat_gesture_avatar_merge_web_20261204.md | docs/archive/gesture-avatar/feat_gesture_avatar_merge_web_20261204.md | 手势页头像条双端落地与首页头像派生 12-04 收口 |
| docs/reports/feat_gesture_avatar_web_row_20261204.md | docs/archive/gesture-avatar/feat_gesture_avatar_web_row_20261204.md | 手势页头像条双端落地与首页头像派生 12-04 收口 |
| docs/reports/impl_home_avatar_20261204.md | docs/archive/gesture-avatar/impl_home_avatar_20261204.md | 手势页头像条双端落地与首页头像派生 12-04 收口 |
| docs/reports/audit_canvas_focus_gesture.md | docs/archive/editor-tap/audit_canvas_focus_gesture.md | 旧落焦/点按/拖动仲裁机制已被 12-05 游程化整替承接，INDEX 注承接机制 |
| docs/reports/fix_editor_body_tap_focus_20261204.md | docs/archive/editor-tap/fix_editor_body_tap_focus_20261204.md | 旧落焦/点按/拖动仲裁机制已被 12-05 游程化整替承接，INDEX 注承接机制 |
| docs/reports/fix_editor_selection_drag_arbitration_20261204.md | docs/archive/editor-tap/fix_editor_selection_drag_arbitration_20261204.md | 旧落焦/点按/拖动仲裁机制已被 12-05 游程化整替承接，INDEX 注承接机制 |
| docs/reports/fix_editor_tap_session_20261204.md | docs/archive/editor-tap/fix_editor_tap_session_20261204.md | 旧落焦/点按/拖动仲裁机制已被 12-05 游程化整替承接，INDEX 注承接机制 |
| docs/reports/fix_web_weather_inject.md | docs/archive/weather/fix_web_weather_inject.md | 天气链遗漏件补入既有链 |
| docs/reports/proposals_optimization.md | docs/archive/landing/proposals_optimization.md | 总落码清单材料件（landing_plan 正文引用）补入既有链 |
| docs/reports/audit_specs_report.md | docs/archive/docs-governance/audit_specs_report.md | 12-02 文档治理批材料件补入既有链；verify_docs 豁免表源路径同步改指 |

### 9.2 删除逐份账（3 份）

| 原路径 | 去向 | 理由与承接点 |
|---|---|---|
| docs/reports/audit_exit_bounce_progress.md | 删除 | 2026-11-23 停线版排查进度快照，退出过渡弹跳后续已根治；DOCS §二条目改处置注、verify_docs 豁免条目同步清理 |
| docs/reports/fix_tails_cleanup_20261204.md | 删除 | 尾巴清零批过程账，桥景清理/英文版补齐/索引评估补全均已落地（英文三页在 docs/user/、索引评估见 docs-governance 链） |
| docs/reports/doc_text_audit_20261207.md | 删除 | 12-07 文档文本审计，结论由本方案盘点与阶段二处置账承接 |

### 9.3 合并账（1 组）

| 原路径 | 去向 | 理由 |
|---|---|---|
| docs/reports/fix_seed_set_first_memo_removed_20261202.md | docs/archive/seed/fix_seed_set_first_memo_removed_20261202.md（替换旧版） | reports 版 68 行含第 6 节 Web 单独部署账为超集，archive 旧版 57 行为打包时旧版；同名覆盖后净删 1 份、§三重复登记清零，seed 链 INDEX 条目不变并加注 |

### 9.4 链 INDEX 账

新链 INDEX 8 份（release-legacy、bg、deploy-web、diagnose、hashtag、repay、gesture-avatar、editor-tap）+ audit-full-parts 补 INDEX 1 份（归档层唯一无 INDEX 链清零）；weather、landing、docs-governance 既有链 INDEX 补入条目。路径形引用改指 14 个文件（含 verify_rustweb.sh 注释一处判据路径）。
