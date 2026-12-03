# P-02 列表页多选 — 落地报告（2026-12-03）

定案（用户 2026-12-03）：首页列表长按一篇进入多选模式（该篇即勾选），勾选后底部弹出操作栏两项——导出 / 删除。导出与编辑页导出同链同口径、格式三选；删除走现行软删单点 + 撤销窗。双端同做。

同日改判一：多篇导出产物两种都给、导出时选——ZIP（每篇一文件）与合并一份（合并形态 HTML 逐篇分段、保各自背景/主题，不为合并牺牲保真）。

同日追加：交互细节五项——长按按压反馈、勾选圈动画、操作栏 spring 上滑淡入、两钮按压态、动效令牌单源。

## 一、落码账

分支 feat/list-multiselect（基 main ccaed8d5）：

- 原生 a273912c：多选状态机与操作栏（MomentHomeMultiSelect.swift 新文件）、行尾/网格尾修饰器抽出（MultiListRowTail / MultiGridCardTail）、批量软删登记核心（MomentLibraryDeletion.softRemoveBatch + 整组撤销 restoreUndoToastGroup）、纯核心 MomentMultiExportCore（文件名去重/合并 MD/ZIP 写出/CRC32）、桥场景 multiselect_export / multiselect_delete 注册。
- Web 858ae5ec：多选模式全链（长按进入、操作栏、导出双打包、批量软删整组撤销），core 新增 zip_store.rs（ZIP STORED 写出，与原生纯核心同口径），探针 tests/probe_multiselect.mjs（七关）。
- 续跑修复三笔：4f82a07e（类型检抓出的 Diag 插值真缺陷）、dd632a7a（verify 普查对账 13 红全定因改判）、034be32c（MS218-7 键表与删键对齐）。

体量：34 文件、+3829/−458（基点至 034be32c）。

## 二、tree 验证账（步骤①，原生）

- 真类型检：改动 16 个 Swift 文件以 build-app2.sh 同款参数逐件 primary 真编译，16/16 零 error。过程中抓出并修复真缺陷一处：MomentLibraryDeletion.swift 批量删除 Diag 行字符串插值括号错位（`\(items.map(\.id)"` 后 .joined 掉在插值外）——swiftc -parse 查不出、真类型检全红，外科修复后复检通过（4f82a07e）。
- verify_ios.sh 全量（tree /opt/work/Moment-ms）：首轮分支 959 ✓ / 20 ✗；同基线 ccaed8d5 临时 worktree 实跑 973 ✓ / 7 ✗（产物基线 6：ipa/Assets.car/开屏矢量 ×2/产物语言包/SG49-4；继承项 1：B16-15 工具清单对账）。差集 13 红逐项定因，均为新面未登记普查/接线，非机制破坏：
  - i18n：新键 action.done 无消费面（僵尸键）→ 删键（五包各 540→539）；zh-TW 同值未登记 3 项中 2 项（list.multi_package / list.multi_zip，繁简同形）→ 登记 7c 豁免。
  - 计数改判入册：B27-2 场景注册表 20→22（multiselect_export/delete）；B67-6 高危场景 11→12；DC120-2 flushNow 耐久落点 6→8（批量软删提交点 + 整组撤销汇总行）；SD141-6 段内 flushNow 3→5；PF61-2 横 20 计数 4→6（多选导出底表标题面 + 操作栏行面，与编辑页豁免面同值）。
  - 段锚改判：PD148-1 wordCount 已单点化为 static func，awk 段锚改指静态函数（口径本体不变）；F30-13 普查面扩入 MultiListRowTail 段（行背景/insets 随行尾修饰器迁出，LV 8 + 修饰器 1 = 9 恒等不变）；F30-2 普查扩读第三文件（memoRow 左滑两动作随修饰器迁出、辞焦经 onResignSearch 注入闭包到达，接线点入册为第 13 点，13 点恒等）；HM65-5 左滑序改读修饰器段 [delete, pin]、网格菜单序改读 squareCard 接线闭包对 [pin, delete]，序列判据逐名恒等不变。
  - 构建接线：DT46-6 两新遍（MomentHomeMultiSelect / MomentMultiExportCore）次级输入集补 MomentHomeGrid.swift。
  - MS218-7 键表与删键对齐（9→8 键，action.done 自始无消费面、多选退出走 action.cancel）。
- 第二轮全量：**973 ✓ / 7 ✗，红集与基线逐项一致**（产物基线 6 + B16-15），✓ 数与基线同为 973。
- MS218 组在全量跑中的可达性：verify_ios.sh 各组尾设汇总门，任一红即退出——产物基线红在未组版 worktree 恒存在，故全量跑于 [187] 后退出，[188]–[218] 不可达（基线同形态、非本分支引入）。MS218 全组已在 tree 抽段单独实跑：MS218-1..10 静态对账 ✓、MS218-11 纯核心宿主真跑（CRC/去重/合并）+ ZIP zipfile 消费方口径回读 ✓，fail=0。组版环境（产物齐备、fail=0）下全量跑自然贯通至 [218]。

## 三、tree 验证账（步骤②，Web / Rust）

- cargo test 全仓（tree，rustc 1.99.0）：各套全绿——core 70、storage 以外各套 22/12/10/4/4/4/6/3/3/3 等，合计 150+ 项零失败；唯一红：moment-storage lib 的 avatar_tests::bomb_package_imports_via_staging，失败形态为 `Backup(Io(StorageFull, "No space left on device"))`——tree /data 在多线并行重型测试下两度打满（99%）的环境失败，非代码失败：本分支对 rust/crates/storage 的 diff 为零（git diff 基线核实），该用例为基线存量用例（炸弹形包展开 ≥1GiB，对瞬时磁盘有硬需求）。单跑复验时另一线同名用例正并发展开、同盘竞争，再度 ENOSPC。<!-- BOMB-RERUN-RESULT -->
- Web 生产口径构建 + probe_multiselect 实跑：<!-- WEB-PROBE-RESULT -->

## 四、Web 部署账（步骤③）

<!-- DEPLOY-RESULT -->

## 五、与导出样式线的合流交叠面注记

- 多选导出不自带 HTML/MD 生成器：原生侧逐篇调用现行导出链 ExportHtml.document(ctx:) / ExportMd（MomentHomeMultiSelect.swift:171/181/197/291），合并形态是在逐篇成品文档之上做分段组装（MomentMultiExportCore.mergedMarkdown / 合并 HTML 分段），ZIP 写出为独立纯核心（STORED、时间戳钉死、字节确定性），与备份 ZIP 链互不复用。
- 因此导出样式线（fix/export-html-style）对 ExportHtml 的改判（meta 入标题胶囊、行距/段距、字重钉值、打印面）合流后天然贯通多选导出，无双份实现待对账；合流时只需确认 ExportHtml.document / ExportContext 的调用签名未变（样式线交账称签名不变）。
- 组号撞号：本组 MS218 编 [218]，P-08 跨栏拖拽线亦有 [218] 占用迹象——合流时按组版序顺延其一，锁值/判据不动（RM160 先例）。
- 桥场景 multiselect_export / multiselect_delete 的装机实跑随 0.9.106 组版验，登记在案（B27-2 注册表已入册 22 景）。

## 六、数据四维交代

- 实时性：多选状态为首页单点状态机，进入/勾选/退出即时反映；批量删除提交后列表即时收敛（软删单点链）。
- 准确性：导出逐篇走现行导出链生成（与单篇导出同体），合并分段保各自背景/主题；ZIP 条目名去重确定性派生、时间戳钉 1980-01-01，产物字节只由内容决定。
- 完整性：批量删除整组入回收站、整组撤销恢复（restoreUndoToastGroup）；删除落盘点已入耐久普查（DC120-2 八落点）。导出不改库。
- 可靠性：纯核心（去重/合并/CRC/ZIP 写出）以宿主表驱动测试真跑 + zipfile 消费方口径回读双验（MS218-11）；批量删除 Diag 记行（条数 + id 集）可审计。

## 七、环境插曲（tree 磁盘）

验证期间 tree /data（20G）被多线并行重型测试两度打满至 99%。按既定清理口径仅清可再生内容并列账：/data/home/b7b1-target（842M，已收官批次 target）、/data/b2-target（1.6G，同类）、/data/home/.cache（563M）——合计约 3.0G；另清本线自身炸弹用例失败残留 389M。未动任何源码克隆、git 历史、在跑线 worktree 与 target、用户数据与钥匙串。根文件系统未做清理（/var/log 等未碰）。
