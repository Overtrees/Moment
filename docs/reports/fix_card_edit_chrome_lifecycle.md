# 卡编辑态蓝框三轴根治（fix_card_edit_chrome_lifecycle）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


基线 main `8e96946`；分支 `fix/card-edit-chrome-lifecycle`（worktree
`Moment-cardchrome`）。起因：用户 2026-11-28 于 0.9.70 实报图片卡编辑态
两症——蓝框圆角与卡面对不上、退不出编辑态；其后扩围第三轴——蓝框出现
条件全面排查。拾起框 LiftFrame 经用户澄清为真机验过的正确形态，本批
逐字不动（仅在断言中锁其在位）。

> 0.9.71 组版改号注：本线原 verify [85] CE85 / 场景族 EDT-65 与点按
> 矩阵线（TM85 / EDT-65）同号，组版时本线改 [86] CE86 / EDT-66，全
> 文已随之改判；另组版解冲突时三处旧图面手势消费点已被点按矩阵线收
> 口至 MomentImageFace 入口，Face 五处谓词读面同步改走 isCardEditing、
> CE86 谓词普查面扩为双文件（详 release_0.9.71.md 改号总账）。

## 一、定因（三轴同属一个状态机）

编辑态蓝框的几何、进出、出现三面，此前各由散点代码临时决定，没有一
个共同的单点：半径是 BlockRow overlay 里的手写二值表、出现条件是七处
手写 `cardEditBlockId == block.id` 裸读、退出只有一条结构性不可靠的容
器级点按。用户实报的两症与出现轴的隐患是同一缺失（状态机单点）的三
个投影。

### 1. 几何：手写半径表 + 外扩不同心

旧 overlay：`.padding(-3)` 把框外扩 3，却不把半径 +3，且半径取手写表
（imgText 两型 → `Radius.cardS` 22、其余一律 `Radius.cardL` 32）。与卡
面真值逐型量测：

| 块型 | 面半径（呈现令牌） | 应然框半径（面+3 同心） | 旧框半径 | 差 |
|---|---|---|---|---|
| imgTextCard / imageTextRow | 22（cardS） | 25 | 22 | 同心换算缺失，框内缩贴面 |
| gallery | 22（格网裁切 cardS） | 25 | 32 | +7，明显更圆（用户截图即此格） |
| image 有媒体 | 22（图本体 cardS） | 25 | 32 | +7 |
| image 空占位 | 32（占位面 cardL） | 35 | 32 | 同心换算缺失 |
| musicCard | 面半径表 cardLiftRadius | 面+3 | 32 | 仅当面恰为 29 时偶合 |

既有同心单点本已在仓内：`Radius.concentric(outer:inset:)` 与拾起框的
`Radius.lift(face:) = face + 4`（LiftFrame 专用、本批不动）；面半径既
有派生表 `BlockRow.liftFaceRadius`（0.9.52 立，与呈现同源）。蓝框只是
没有接上这套派生。

### 2. 生命周期：退出路径只有一条且结构性不可靠

既有退出路径实查三条：① EditorView contentArea 父级 `.onTapGesture`
（via "tap"）；② 卡菜单 scrim 点按（via "scrim"，仅菜单在席时）；③
卡菜单删除项手动清位。死因：

- **点其他块退不出（用户实报主格）**：SwiftUI 祖先手势在子视图消费点
  按时不触发——文本行是 UITextView、图行有自身手势、行内按钮都截断，
  父级容器 tap 收不到，exitCardEdit 根本不被调用。且编辑态行
  `dragAllowed=false` 拾不起 → 够不到卡菜单（菜单无「完成」项），点
  外退出是唯一出口而它不可靠。
- **Esc 无出口**：原生 handleEscape 优先级链（linkForm > slash >
  bgSheet > menu/export > title）缺卡菜单/卡编辑分支；Web
  overlay.rs 的 Esc 链本有此两支，原生漏接。
- **「完成」不退卡编辑态**：完成胶囊 finishEditing() 只
  resignFirstResponder，键盘收起而蓝框与编辑态仍在席。
- **删除悬空**：deleteBlock 本体不清卡状态（仅卡菜单删除项一处手动预
  清），他路删块后 cardEditBlockId 悬空指向已删块；撤销复活该块时蓝
  框无由重现（出现轴差异格，见下）。
- 返回/关页路径实际 ✓：EditorModel 每次开篇新建，关页即模型弃置、
  状态随之消失。

进入路径单点性亦缺：写点在卡菜单编辑项内联（musicCard 即时动作与其
他卡持续态同处内联分流），无模型级进入函数。

### 3. 出现条件：实际 × 应然矩阵

全仓 accent 描边仅蓝框一处（无第二描边源）。应然口径：Web parity——
`CardEdit = Signal<Option<String>>` 全局仅一张卡处于卡编辑态；
editor.css 注释明载描边出现条件收窄为显式编辑态；指示语义 = 「该卡
处于卡编辑态」。逐格（块型 × 状态）实查：

| 格 | 实际（修复前） | 应然 | 判定 |
|---|---|---|---|
| 可编辑卡（image/gallery/imgTextCard/imageTextRow）处于卡编辑态 | 出现 | 出现 | ✓ |
| musicCard「编辑」 | 不出现（即时输 URL 动作、无持续态） | 不出现 | ✓ 有意设计 |
| video / link-card / attachment / codeBlock 等（不在 editCardTypes） | 不出现（无进入路径） | 不出现 | ✓ |
| 普通块（文本/MD/待办/引用/提示等）任何状态 | 不出现 | 不出现 | ✓ |
| 拾起中 / 拖拽中 | 不出现（编辑行禁拖、拾起行非编辑行） | 不出现 | ✓ |
| 菜单打开（未点编辑） | 不出现 | 不出现 | ✓ |
| 图片页/模态在场、滚动中 | 状态不变、框随行 | 同左 | ✓ |
| 被删块经撤销复活 | **悬空 id 命中、框无由重现** | 不出现（进入动作未发生） | ✗ 差异格 |
| 切卡（A 编辑中经菜单进 B） | A 灭 B 亮（写点单赋值） | 同左 | ✓ |

差异格仅一行：删除悬空（根源在生命周期轴的 deleteBlock 不收口），已
随本批收口修复。出现谓词本身的散写（七处裸读）是可维护性差异：任一
处日后写错即成出现错格，本批收成单点谓词并以负断言锁定不出现格
（CE86 裸读零残留 + 场景 exclusive 断言）。

## 二、根治落点（MomentApp.swift 为主）

- **几何单点**：新增 `EditStroke` 构件（LiftFrame 旁、独立构件、不动
  LiftFrame 本体）：2px accent、面外 offset 3、框半径
  `Radius.concentric(outer: face, inset: -3)` = 面 + 3，与 Web
  outline 随 border-radius + offset 同几何。面半径由
  `BlockRow.editStrokeFaceRadius` 单点派生：面即行盒的块型直读既有
  `liftFaceRadius` 表；image 按呈现同判据（有媒体 cardS / 空占位
  cardL）、gallery 取格网面 cardS。旧手写半径表整段删除。
- **谓词单点**：`EditorModel.isCardEditing(_:)` 为唯一出现谓词；七处
  消费面裸读全换（BlockRow overlay、image 行分支、GalleryBlockView
  editing 派生/空瓦标签/空瓦点按/瓦点按、ImgTextBlockView.
  tapImageArea、dragAllowed）。
- **进入单点**：`EditorModel.enterCardEdit(_:)`（Diag 行与旧内联日志
  逐字同）；卡菜单编辑项与桥驱动面同体走 `cardMenuEditAction(_:)`
  （关菜单 → musicCard 即时动作 / 余者 enterCardEdit）。
- **退出全集收口 exitCardEdit**：新增三路 + 既有三路 = 六路同归单点：
  行点按汇聚 `noteRowTap`（BlockRow `.simultaneousGesture` 与行内自
  身动作并行识别、点他行退出/点自身行不退；与注册面 tap 动作同体）、
  容器 tap（惰性区域）、菜单 scrim、Esc（handleEscape 在 slash 后插
  卡菜单/卡编辑两支、Web 同序）、完成胶囊（finishEditing 末尾
  exitCardEdit(via:"done")、非在席自守卫 no-op）、删除收口
  （deleteBlock 开头清 cardEdit/cardMenu 在席位，菜单删除项的手动预
  清随之删除）。点卡外空白/行间隙仍走容器 tap，行为不变。
- **注册面**：editor.view 加 `cardEditBlockId` 回读；块行加
  `editStroke`/`editRadius` 回读（与渲染同源）与 `tap` 动作；卡菜单
  层加 `editor.cardMenu` 驱动面（edit 动作与菜单项同体、面只在菜单
  在席时存在，与手指可达性同条件）。

与点按矩阵线（fix/image-area-tap-matrix）的分工指认：本线退出达性依
赖「点按能到达行」这一前提中的**行级汇聚**部分（simultaneousGesture
与子面手势并行识别）；图区点按本身的达性（选图/开图片页）归彼线。
若真机终判显示某子面（如图行 AnimImageView 承载面）连并行手势也吞，
则根在彼线的承载面命中口径，两线在组版时序合并、报告互指。

## 三、Web 同格普查与修复

Web 蓝框 = `.blk-wrap.card-editing` 的 outline（2px accent、
offset 3、border-radius 决定框圆角）。退出语义全达（全局点按监听 +
Esc 链 overlay.rs 两支俱全），无生命周期病。几何同病两格：通用半径
32 仅 imgText 两型有 22 覆盖（editor.css C-14 先例），gallery 格网面
22 与 image 成图面 22 同样错位、image 空/加载占位面
（.atomic-placeholder）为 32。本批在 editor.css 按同一先例补：
gallery/image 的 card-editing 半径 22 覆盖 + image 含
.atomic-placeholder 后代时保持 32 的 `:has()` 豁免（与原生 image 面
半径按媒体有无同判据）。

## 四、断言与负对照

- verify_ios 新增 **[86] CE86**：CE86-1/2 锁 EditStroke 同心派生单
  点、手写半径表零残留、谓词单点与裸读零残留、进入单点（含
  musicCard 分支）；CE86-3/4 锁退出六路接线、注册面回读键、EDT-66
  双场景、Web CSS 同式规则；并断言 LiftFrame 本体在位（零漂移监
  视）。
- 既有断言迁移三处（锁文本随单点迁移、机制语义不变）：M33-3
  （dragAllowed 排除判据改锁谓词式）、GA77-1（gallery editing 派生
  改锁谓词式）、B25-11（目录期望集 +EDT-66 两景；0.9.71 组版与
  点按矩阵线并集终判二十三景）。
- 桥场景常设化（EDT-66）：`card_edit_chrome_lifecycle`（.mediaOpen
  夹具）+ `card_edit_chrome_gallery`（.media 夹具），共用
  UITestScenarioCardEditChrome 步序：逐卡真链进入（拾起→菜单面
  edit）→ editStroke on + editRadius 25.0 回读 + 他行全 off → 点段
  落行 tap 退出；切换格（进 A 再进 B 只亮 B、点 B 自身行不退、点段
  落行退）。自检矩阵 plan_selftest_coverage.md 新增 EDT-66 行。
- 负对照实跑（三组、均恰红、还原后逐字节复原）：① EditStroke 半径
  改回面值直用 → 仅 CE86-1/2 红；② 摘 finishEditing 的 done 接线
  → 仅 CE86-3/4 红；③ GalleryBlockView.editing 翻回裸读 → CE86-1/2
  + GA77-1 红（该消费面的双锁）。
- 红集对账：本机 verify_ios 红集与同环境基线 worktree（8e96946、无
  构建产物）逐字一致 = 6 红全产物缺失类（ipa/Assets.car/Splash/
  语言包/SG49-4），棘轮零增量；verify_rustweb 红集与基线逐字一致
  （全 dist 缺失类）。拾起框相关既有断言（S23/LiftFrame 系）全数原
  样通过、零漂移。

## 五、留账

- 手指点按的物理投递（simultaneousGesture 越子面手势/文本视图命
  中）不在本机与场景证据面：EDT-66 场景 grades 已注明，归装机真机
  终判；与点按矩阵线的真实 tap 矩阵互补，组版时同批装机格合并验。
- Web `:has(.atomic-placeholder)` 豁免规则待 tree 探针复核（本机无
  浏览器口径）；若目标 WebView 不支持 :has，退路为占位态给 wrap 加
  类名切换，届时另笔。
- Swift 全量编译归组版 tree smoke_ios.sh（本机无 swiftc，与历批同
  口径）；本机已做结构平衡对账（两改动 Swift 文件花括号/圆括号差
  值与基线逐值一致）与 verify 全量。
