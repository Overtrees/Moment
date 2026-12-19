# 单删笔记闪退根治（fix_single_delete_crash）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


- 日期：2026-11-30。基线：main `9a0e252`（原生 0.9.78）。分支：`fix/single-delete-crash`（worktree `Moment-delete-crash2`）。不含 bump（组版笔处理）；不出包、不推送（主线组版）。
- 用户实报：单删一篇笔记即闪退（2026-11-30 上午）。本报告含：真机证据复核与补充取证、删除全链普查、与连删线（fix_consecutive_delete_crash / DC120）结论的逐项关系、根治落码（行集派生单源重构）、断言组 [141]、桥景 home_row_delete_sync、行为等价账、验证账、留账。

## 一、真机证据（分级）

### proven（Diag 原文与桥直拉）

- 闪退场：`APP row delete tap m-4e70bb4e-a21`（ts 1796002597995）→ `APP 软删落盘 id=m-4e70bb4e-a21`（+1ms）→ 该会话再无任何行；7.2s 后新会话 `LAUNCH 上次会话未正常收尾（停在：场景·首页），疑似前台崩溃或被系统终止 lastRescue=cache-clear`。
- 对照场（同版同机、重启后第二次单删，全程正常）：`row delete tap` → `软删落盘` → `APP home rows sync +0 -1 n=9`（+33ms）→ 撤销窗全行齐全（arm/落盘/计时行）。
- 数据无损：重启 `BOOT snap memos=12`，待删再水化（剩余 685ms）后正常完成真删；现桥读 `memoCount=11、pendingDeletionCount=0`。
- 被删篇形态（桥 notes_list + Diag 回推）：当天新建的**空文本篇**（1 文本块、0 字），所在组为多篇文本组；删除时编辑器不在席（创建后编辑会话已正常关闭）。崩溃前用户刚从 guide 编辑器返回首页（`rows sync +11 -0 n=11`），删除前 4.3s 首页已静止（状态栏采样翻转行止于 tap 前 4.3s）。
- 崩溃场独缺 `home rows sync` 行——该行在呈现侧行集同步的**入口处**打出（ListView body 内派生后、渲染前）。死亡点位于「softRemove 返回 → 下一次 body 派生之间」的窗口内。

### unknown（明写）

- **trap 的精确指令点未知**：无 .ips 通道（卖家签名环境），Diag 尾流只能定界到上述窗口。窗口内候选面经源码普查逐一排除后（见第二节），剩余面为 SwiftUI 运行时内部对旧三层嵌套行集（外层 ForEach(组) × 内层 ForEach(子列) × 静态兄弟行）做差分时的内部一致性处理——此面不在 app 源码内、无可钉坐标。本线按任务书第 4 条定界：根因面落在行集差分/呈现同步的**结构层**，以单源派生 + 单一平铺渲染根治该结构面，并以提交点耐久行把死亡窗二分钉死，供下一次同类事故（若有）直接落点。

## 二、删除全链普查（逐点结论）

| 环节 | 结论 |
|---|---|
| 行点按入口（swipeActions 删除钮 / 行注册 delete 动作） | 共用 `library.softRemove` 漏斗，无分叉 ✓ |
| softRemove（落盘 → 摘行 → arm） | 与连删线复核一致；`removeAll` 值语义、无下标陷阱 ✓ |
| PendingDeletionCore（arm/undo/commit/再水化） | DC120 已锁，本案形态（单篇、撤销窗内未到期）不触发其缺陷面 ✓ |
| rows sync 派生（+/- 计数与行集差分） | 纯函数式差分（Set 对账），无下标/强解；但其**输入** `shownRows` 与 List 实际渲染行集是**两处独立派生**（口径双源，见第三节） |
| List 呈现 | 旧形态三层嵌套即席拼装（组 ForEach × 子列 ForEach × 静态兄弟行），行身份由结构位置与 `memo.id` 混合决定——结构性面在此 |
| 待删计时/再水化 | 计时器闭包按 id 值捕获、回调走 id 漏斗（DC120-1 锁），与行集无关 ✓ |
| toast/撤销窗 UI | 绑定 pendingDeletion 单值状态，删除场与对照场同形态 ✓ |
| DiagLog | 主队列 confined + 同步落盘面严密；尾流可信 ✓ |
| 状态栏采样引擎 | 全 weak 引用 + 主线程；删除前 4.3s 已静止，不在死亡窗内活动 ✓ |
| MomentHome.swift 等尾流文件 | 强解包/下标陷阱普查零命中 |

## 三、与连删线结论的关系（逐项复核，不默认同源/无关）

- 连删五缺陷（值键控裁定、arm 轮次捕获、只读先拦、落盘中止、再水化竞态）全部位于**模型层**，本案单删形态逐项核对均不触发；DC120 的模型层结论**成立且与本案无关**——本案死在模型层之后的呈现同步窗。
- 连删景 delete_burst_roundtrip 走模型层直调路径，其绿**测不到**本案面（任务书定界一致，本线复核确认）：景内删除后只对账库与待删计数，不对账首页行注册集。
- 本案的双源问题与连删无关、是**呈现层自有结构账**：`shownRows`（注册对账与 rows sync 的输入）由 ListView 内部一处派生，List 实际渲染行集由 body 内另一处即席拼装（组/子列两级 ForEach + 静态行穿插）。两处口径靠人手保持一致（折叠规则、组序、图/文子列序、间隔行条件在两处各写一份语义等价物），任一漂移即出现「注册说行已摘、视图行集不符」的内部不一致——这正是 DC120 账外、单删真实 UI 路径独有的面。

## 四、根治落码（按红线：结构层重构为单源派生）

1. **新增 `MomentHomeRows.swift`（纯 Foundation，零 UI 导入）**：行集派生的唯一实现。
   - `HomeRows.fold(total:expanded:)`：折叠规则单点（>2 未展开只显首卡；展开全显）。
   - `HomeRows.cardRows(groups:expandedKeys:)`：卡行集（组序 → 图子列 → 文子列；展开/收起提示挂子列末卡，与旧 sublist 逐项同义）。
   - `HomeRows.listRows(groups:expandedKeys:flags:)`：List 全行阵（结构行 + 组头 + 卡行 + 间隔行），行身份显式命名空间化（`row:top/banner/notice/new/gh:<组>/card:<memo>/div:<组>/bottom/empty`），`HomeListRow: Identifiable` 值类型。
   - `HomeGroupShape`/`HomeListFlags`：派生输入的值形态（组 id/标题/两子列 id 序；结构行开关）。
2. **MomentHome.swift**：`shownRows` 改由 `HomeRows.cardRows` 单点派生（注册对账输入）；`shownInSublist` 改委托 `HomeRows.fold`；List 本体替换为**单一 `ForEach(listRows)`** + `listRowView(_:)` 构造器（行视图本体全部复用既有构造件：memoRow/groupHeader/emptyRow/banner/notice/newCardRow/间隔行）；旧 `sublist()` 整组退役（grep 零残留）。派生自此**单源**：注册对账、rows sync 计数、List 渲染、网格子列（经 shownInSublist 委托 fold）四方消费同一份规则实现。
3. **MomentLibrary.swift**：softRemove 在 arm 后增**提交点耐久行** `软删提交 id=… at=…` + `flushNow()`——变更落定后立即记行刷盘。若同类事故再发，尾流有此行 = 死在提交后呈现段、无此行 = 死在变更段，死亡窗二分钉死（诊断红线：不靠系统日志定因）。
4. **build-app2.sh**：新文件全遍登记（59 遍，与其余文件同数；`homerows.o` 出对象 + 链接行；克隆 home primary 遍为 homerows 遍）。

## 五、桥景 home_row_delete_sync（量法论证）

- 新增 uitest 景 `home_row_delete_sync`（fixture `.title`）：四步——基线快照（行注册全集 + 计数）→ 行删除呈现同步 → 撤销回基线 → 再删直提收敛。
- **量法前提**：景内删除经行注册的 `delete` 动作驱动，与首页左滑删除钮**共用同一 `softRemove` 漏斗**（源码单点，两入口无分叉），差异仅在手势层（左滑钮的呈现/点按快照），不在删除链。行身份键控重构后，呈现同步的完成判据在 app 内可直接对账：**行注册摘除 + 注册行集相对基线恰 −1 的全集相等**（`registry_reconciled`/`counts_reconciled` 两断言）——这是呈现同步完成的应用内等价物（rows sync 行本身在呈现侧打出、景内不可读 Diag，以注册集对账代之，口径更严：不只计数，连身份全集都对）。
- 判据：删后注册集 = 基线 −1 且被删行摘除、进程存活（景续跑即证）、撤销 +1 回基线、再删直提后计数回基线、库行数收敛。

## 六、断言组 [141] SD141（verify_ios.sh）

- SD141-1 派生核心在位与纯度（纯 Foundation、三函数 + 行阵类型）。
- SD141-2 List 单一 `ForEach(listRows)` 平铺渲染；`sublist(` 零残留；`ForEach(shown)` 全文件恰 1（仅网格子列）。
- SD141-3 同源消费三委托在位（cardRows/listRows/fold）。
- SD141-4 宿主表驱动实跑（swiftc 编译派生文件 + 用例主程序）：折叠三态、折叠首卡删除升位、组消失、间隔行规则、结构行全序、展开提示位、行阵卡段 == cardRows、身份唯一——输出 `HOME_ROWS_PASS`。
- SD141-5 构建接线（59 遍 + homerows.o ×2 + primary）。
- SD141-6 提交点耐久行（arm 后记行 + softRemove 段内 flushNow 恰 2）。
- SD141-7 景在位（def + 景体 + 两对账断言名）；B25-11 目录普查 want 集合同步加名。
- 既有锁改判（同槽换文/换锚、判据不放松）：HR69-5（计数 5→2 + fold 委托双锁）、HR69-7（@ViewBuilder 归属 sublist→listRowView）、CAP30（段尾锚改指 undoToast）、F30-14（SEP30 取段锚改指 sublistDividerRow 构造件）、DC120-2（flushNow 落点 3→4，提交点入账）、DC120-4 注释沿革、全脚本构建遍数锁 58→59（33 处计数锁 + 文案）。
- 棘轮 PD73：CNT 406 = 帽、PRES 1408 = 帽（HR69-5 三 has 合并一行回位）、FLOOR 34→35（登记项，HR69-5 的 -ge 门槛一行）。帽未抬。

## 七、行为等价账

- 派生规则逐项对照旧实现：折叠阈值（>2）、折叠显首卡、组序、图先文后、展开键（`<组>-img`/`<组>-txt`）、间隔行条件（两子列皆非空）、结构行序与开关条件（banner=只读、notice=非空、newCard=非只读且已加载、empty=可见为空且已加载、bottom=有可见行）——全部同义，SD141-4 表驱动钉死。
- 呈现修饰多重集对账（基线 vs 改后，MomentHome.swift 全文）：`.id(...)` 集合**逐字相同**；`listRowInsets(...)`、`listRowSeparator(...)`、`listRowBackground(...)`、`frame(height:)` 四组多重集**全部相同**——行视图本体零改动、仅组织形态变。
- 网格分支未动（gridSublist 原样）；行注册（register/unregister 时机与键）未动；删除/撤销/计时链未动（仅加一行提交记行）。

## 八、验证账

- swiftc -parse：MomentHome.swift / MomentHomeRows.swift / MomentLibrary.swift / MomentBridgeUITest.swift 全过。
- verify 双跑 + 终态跑（共三跑一致）：**878 ✓ / 6 红**；6 红与 pristine 基线（`9a0e252` 干净 worktree 实跑 871 ✓）红集**逐字相同**，全为本机无产物环境红（ipa 不存在、Assets.car、开屏向量 ×2、语言包、SG49-4）。净增 +7 恰为 SD141-1..7。
- 负对照三件（副本变异、原样判据）：回植 `sublist(` → SD141-2 判据红；fold 阈值 >2→>3 → 宿主表驱动 FAIL fold3/folded_shows_first/expand_count（HOME_ROWS_FAIL 3）；改名提交行 → SD141-6 判据红。还原后全绿。
- 本机只做落码 + parse/verify 静态层（本机冒烟环境坏， standing 分工）；构建/冒烟以 tree 为准，随组版走。

## 九、留账（装机后主线执行）

1. 桥跑 `home_row_delete_sync` 全四步 + `delete_burst_roundtrip` 回归（连删面不回潮）。
2. 真机单删复走：行左滑删除 → 查 Diag 应见 `软删提交` 行 + `home rows sync +0 -1` 行连续落行、撤销窗正常。
3. 若再现同类闪退：以 `软删提交` 行有无二分死亡段，连同本报告第二节普查表定点。
