# 0.9.123 发布报告

> 状态：证据层历史记录（发布账）· 适用端· 最近核对 2026-12-05

## 一、内容

三线合流（基线 release/0.9.122 @ 29c32c62）：122 装机判读四件根治（fix/native-123-verdicts-20261205）+ MD 菜单逐项普查根治与 F10 回车分工（audit/md-menu-census-20261205 + audit/f10-enter-route-20261205）。版本 0.9.123 / build 150。

- **123 判读四件**：① 工具栏整替键盘附件条——顶部浮条（MD 条自算几何停靠 + 页眉竖向胶囊内 ✓）双机制退役，新文件 MomentEditorAccessory.swift 承载（内容逐项迁位、控件小胶囊保留、外层长胶囊摘除、✓ 迁条尾接完成单点 finishEditingSession、正文两面各一安装点）；② 正文 hashtag 整替蓝字形（HashtagTagPaint 单点：全段含 `#` accent 前景、无胶囊底/描边，卡面 `.glass-tag` 与 PDF 面不动，桥景期望改判）；③ 拾起三件——误弹键盘以焦点会话盖戳分诊根治、快照双轴压扁 ≈8% 整替等比缩放、补缩放过渡与抓握补偿（480ms/10px 与让位/落位弹簧经规格对账与 Web 逐值一致未动）；④ 待办对齐锚整替首行字形中心同遍量测（F-4 段帧中心锚量测对象本身错，装机读 Diag 锚行三值终判）。新锁 [256] KB256。
- **MD 普查根治**：菜单 group 0 全 20 项逐项核（功能/渲染/Diag/桥景四维）——F1 strip/forge 混合块缺陷族整段走查重写（丢尾随段/丢嵌套项/漏旧骨架/公式坏形）、F2 多段选区套用逐段落、F3 换项保 callout 头/起始号/围栏语言（幂等）、F4 待办勾选与 core 解析镜像对齐、F5/F13 骨架弱化补齐、F6 选区条项集收基础组、F7 链接动作补 Diag 双记行；新桥景 md_dual_state_cycles 七步；新锁 [253]。
- **F10 回车分工**（用户 2026-12-05 22:22 裁，双端统一 Web 口径）：代码块编辑态回车续行、空行回车提交；列表非空项续项、空项提交退出；回车路由单点 MdEnterRoute 四路 + Diag 决策记行。
- **桥景增补件**：md_dual_state step 8 经证据链定级为桥面/可诊断性面（两锚动作集分叉致 tapBelow 经成员锚静默落空 + 守卫落空不记行），处置 = 两锚动作集对齐 + 守卫落空记行（[255]），产品落点逻辑不动；enter_split step 5 改判自带前提。
- **合流处置**（主线）：[253]/[256] 双组并存（普查组保留 [253]、123 组改号 [256]）、MS218-8 总遍数两线各 +1 合并改判 201；合流门 36 红处置全账见 §二。

## 二、验证账

合流门首跑（14760d98）：静态段 36 红。逐件定性后处置如下，处置笔 19963b71（清单本体 + 合并补全 + 计数改判）。

### 2.1 构建清单本体损坏（合流冲突标记残留）——修清单本体

合流笔 9227d998 把未解决的冲突标记原样提交进构建清单与一处产品文件，为本批多数红的共同根：

- **build-app2.d/01–09 共 193 处冲突区**：逐区双向核验构成全一致——HEAD（123 线）侧多 MomentEditorAccessory.swift、F10 侧多 MomentBridgeUITestMdDualStateCycles.swift、余部逐字相同。并集修复（ours 侧在 MdDualState 后插 Cycles，与 theirs 侧在 EditorMenus 后插 Accessory 两构造逐区等值）；修复后逐分段验证：去 Cycles == 123 父本、去 Accessory == F10 父本（03/08 两分段差恰为各自新 primary 遍本体），bash -n 通过。
- **两新文件自有遍互缺对方登记**：cycles 遍缺 Accessory、accessory 遍缺 Cycles（两线各按合流前文件集著遍），按规范邻位互补（Accessory 随 EditorMenus 后、Cycles 随 MdDualState 后）。
- **修复后清单不变量**（逐遍复核）：总遍数 201（122 基线 199 + 2）、互异文件 199（基线 197 + 2）、每主遍输入集 = 全 198 文件集、逐遍 token 唯一性零异常（SZ216-2 口径）、逐 .o 输入集与基线差恰为两新文件、链接行含两新 .o。
- **MomentEditorMenus.swift 1 处冲突区**：123 侧整块删除（选区浮条迁附件条）、普查侧在该块内落 F6 过滤——取 123 侧（块保持删除，与父本逐字等值），F6 过滤补入迁位体 MomentEditorAccessory.swift 的选区套用条（合流补全，本线唯一产品文件触碰，血统在此明记）。双改产品文件全量对账：余 7 件（Driver/DiagCoverage/ModelMd/ModelSlash/RunRow/TextCoordinator/RunCoordinator）逐件验为干净并集（两侧新增行多重集全在位）。

### 2.2 计数锁族——实测改判 198 → 199（注血统）

清单修复后全族实测收敛 199（= 122 基线 197 + 两线各增一 primary 遍；两线各在自分支改判至 198、合流取一侧值致红）。逐锁以其自身计数法在合流树复算后改判：锚定形态 39 处（02/04/05/06/07/08/09/10/11 分段，含 B16-23、SB-2、PD71-4、TM85-4、GS93-2…GS123-2、RB151、AP157-6、SP179-6、DC181-1 及静态段外同族同式锁——防组版全量段同因再红）+ 特殊形态 4 处（GS96-2 循环计数、SR-5 python 行计、TS95 python 出现计、GH219-1 python 出现计）。血统注记入 GS93-2 家族沿革及 SR-5/B16-23/GH219-1 各自沿革。异常读数定性：EMODEL 208 / EVIEW 201 / Lang 200 / AP 392 均为冲突区整段重复致虚高，清单修复后同归 199，非清单登记重复/缺失。

### 2.3 集合类三件

- **SR-5**：结构子项逐条实测全过（根组零残留/行序/高级页构造/五语值），唯其内嵌构建计数子项 198→199 改判（见 2.2），锁本体不动。
- **B16-23**：机制腿（ops/两段/管线三集 + 双码 + 在席守卫 + 内部同路 + 中继同表）全在位，唯计数腿改判（见 2.2）。
- **DT46-6**：清单冲突标记致其集合计算面损坏，清单修复后原锁直接转绿，锁与集合均未动。

### 2.4 清单损坏连带消解（锁未动）

- **BS242-1**（构建拼接语法断裂）：冲突标记入拼接面所致，清单修复后消解。
- **SZ216-2**（avatarpress.o primary 重复登记）：avatarpress 遍的 -primary-file 行恰为一处冲突区、两侧各一份致重复计数，清单修复后消解。

### 2.5 机制类一件——报主线（本线未擅改）

- **SZ216 体量锁：MomentEditorRunCoordinator.swift 1010 行 > 上限 1000**。定因 proven：122 基线 987 行，123 线 +10（待办字形中心锚 segmentFirstLineCenters 等）、F10 线 +13（mdEnterPerform 回车路由），合流为干净加性并集（逐侧 diff 核验、无重复段），两侧单独均未超限（997 / 1000）。处置须独立纯搬移拆分线（先例 fix/sz216-split-20261205 体例：按作用拆分 + 新文件入册 + DiagCoverage 登记 + 计数族连带 +1 改判至 200、MS218-8 改判 202），属产品码面、超出本线处置口径，报主线立线。**合流门其余三检全绿、本项为唯一未消红**——组版 bundle 同步前须先行处置本项。

### 2.6 SZ216 拆分线处置（87379c0b / adcd23c3 / 98386a0d / 6e951a19）

- **拆分映射**：跨段替换单点簇自 MomentEditorRunCoordinator.swift 迁出为新文件 **MomentEditorRunSpan.swift**（229 行；extension RunCoordinator）——replaceRunSpan（internal 不变）+ 私有助手 focusJunction / removeSegments / insertBlocks / makeSpanBlock（private 不变、调用全在簇内）；原文件 1010 → **791 行**。搬移段与原文件删除段逐行比对一致（218 行逐字等值，git diff 恰 219 行删除含一空行分隔、零插入）；原文件仅存 replaceRunSpan 三处调用与注释、定义恰一处且在新文件。presentFromModel 定义在 RunLayout extension（internal），跨文件消费如旧。
- **接线登记**：新文件入 build-app2.d 全 9 分段每遍输入列（紧随 RunCoordinator 后，登记数与源文件同为 200）；07 分段增自有 primary 遍（克隆源遍、primary 行两文件互换位置、产出 editor_runspan.o、邻位）；10-tail 主链接行增 editor_runspan.o；MomentDiagCoverage 编辑模块 files 增 RunSpan（模块 Diag 字面量集不变，replace run-span 记行随迁）；DT46-6 集合随之转绿（锁未动）。全清单逐遍扫描：202 遍、逐遍 token 唯一性零异常。
- **计数锁族改判（R51、实测据实）**：逐文件基数 199 → 200——锚定/循环/python 计数共 43 处（02/04/05/06/07/08/09/10/11/01 分段，含 GS96-2 循环、SR-5 与 TS95-7 python 计数；TS95-7 为冒号形态单补），沿革注记入 GS93-2 家族锚及 SR-5 / TS95-7 / GH219-1 各自沿革；MS218-8 总遍数 201 → 202（沿革续笔于锁旁）。RD250-1 接线改指：`reason: "span"` 两调用点随 replaceRunSpan 迁出，改指 RunSpan（改指注记、锁内容不变；`reason: "font"` 仍指协调器）。
- **门内连带修复（[253]/[256] 锁块结构，98386a0d / 6e951a19）**：合流门复跑时静态段死于生成脚本语法错误——在 2354322c 原样复现、proven 为合流交错损坏（非本线引入）：[253] 组头 echo 与 RD253OUT 开口被吞入 [256] KB256 heredoc、KB if 缺 fi、RD253 需求段孤悬于 shell 上下文，[253]/[256] 两组自合流以来从未在静态段完整跑通。解交错为顺序完形（KB 块补 fi；RD 块复原组头 + 开口 + 同式 prelude，含 emodel 拼接定义；prelude 再补 driver / acc 两读）；RD253-4 bar-group0 改指 MomentEditorAccessory（123 合流补全已把选区条过滤字面迁入附件条、实证在彼，改指注记、锁内容不变）。两块修复后单跑各 OK。
- **门禁终局**：`verify_ios_merge_gate.sh` **MERGE GATE PASS**（head=6e951a19；静态段 STATIC ALL PASS 1093 ✓ / 0 ✗、SZ216 转绿、零新红；文档门全绿）。
- **未检面**：新文件 primary 真编译本机未跑（MemAvailable 约 155MiB、远低于单遍全集类型检需求）——两文件 swiftc -parse 零诊断已过，组版 tree 冒烟第 3 阶整构建为真编译终判（122 公式线同口径先例）。

## 三、装机判读（发布硬门，逐项消费）

- 工具栏：正文键盘升起时附件条贴键盘顶停靠（控件小胶囊在、外层长胶囊无）、✓ 在条尾且完成出口达、键盘收起条随收；标题会话无附件条（用户 2026-12-05 22:34 裁不补、照原交互）。
- 正文 hashtag：渲染态 = `#` + 蓝色文本、无胶囊包裹；卡面胶囊形态不变；桥景 hashtag_pill_roundtrip 改判期望复跑（无 pill marks/前景 accent/# 在位）。
- 拾起三件：长按拾起不弹键盘（Diag `DRAG converge kb-suppress` 记行对账）、拾起框内文本不变矮（等比缩放）、抓握补偿与缩放过渡手感判读。
- 待办对齐：读 Diag `EDIT run todo anchor` 锚行三值（glyph/btn/segmid）判读钮中心与首行字形中心差 ≤1pt。
- 桥景复跑：md_dual_state step 8（below 路记行 + 落点行首）+ md_dual_state_cycles 首跑七步 + enter_split step 5 改判前提复跑 + editor_selection_crossline 10 步回归。
- export_probe 112 项：红集应仅旧账四项 PDF 阶段二（pdf_text_body/pdf_text_controls/pdf_visual_body/pdf_long_tail）。
- 【合流续笔 2026-12-05】导出 MD 保真普查线（audit/export-md-fidelity-20261205 @ fe21cae1）已合入本版：F1 导出树派生根治 + 探针扩项 +15（html_md_* 12 + quote/todo 标记 2 + md_md_source_form），**export_probe 总项改判 112→127**，装机首跑期望 = 15 新检全过、红集仍仅旧账四项；新检 html_md_inline/html_md_tag 若红先查 mdClassify 分类门、勿先疑渲染器（普查线报告 §七）。断言组 EX 改号 [257]（与 F10 [254] 避撞）。合流后 MERGE GATE 复跑 PASS（head ad1d21bb）。
