# 编辑面回车成形跟进线（fix_hashtag_enter_form_20261205）

> 状态：证据层记录——落码与定向验证已实证（proven，本报告各节标注口径）；装机判读归 0.9.118 组版批（判读法见 §六），未竟面如实登记于 §六。（结构治理标注，2026-12-02）

基点 release/0.9.117 尖 d78c1ee4；分支 fix/hashtag-enter-form-20261205；归 0.9.118。
起因：0.9.117 装机桥验 hashtag_pill_roundtrip 步 3「enter forms pill」红——键入 `#标题` 后回车，胶囊未成形、`EDIT hashtag form` 记行缺席。前线（fix_hashtag_fullchain_20261204）「非 IME 回车同拍成形」为代码读结论，本线以 117 在装活证（桥复跑 + Diag 原始时序）重新定因，结论：**双断点**——桥景量法断点（回车从未投递到拆块支）与产品重载门断点（真键盘路径下块末拆块的源块重建不被触发）各一，两者叠加才构成步 3 的全红形态。

## 一、通读账

**回车投递全链**（真键盘路径）：硬件/软键盘回车 → UIKit 以 replacementText `"\n"` 调 `UITextViewDelegate.textView(_:shouldChangeTextIn:replacementText:)` → `BlockTextView.Coordinator.shouldChangeTextIn`（MomentEditorTextCoordinator.swift）。守卫：editor 在席 && markedTextRange == nil && （block.isText || type == "list-item"），不合则放行（return true）。`"\n"` 分支序：斜杠面板在位 → slashApplySelected 返假；codeBlock → 馈撤销点后放行；shiftHeld → 软换行放行；heading/callout → headingEnter；空 todo/quote → exitEmptyBlock；普通块 → `splitBlock(before/after)`（MomentEditorModelBlocks.swift:416：pushHistory → 源块 runs/text = before、**nodeVersion += 1** → 新块承 after 插入 → focusBlockId = 新块 → 记 `EDIT split` @479）；列表项 → insertLines（记 `EDIT insert lines`）。放行才由 UIKit 落字并触发 textViewDidChange；返假则 didChange 不触发、模型由结构支自行落定。

**成形涂装本体**：`HashtagPillPaint`（MomentEditorHashtag.swift）自 HT236 起即单点——apply（建串面）/ refresh（活存储面，段集与文本派生段集逐值比对、一致返 nil 不写）两入口同调一个扫描（HashtagScan）与涂装。触发面三处：① reloadContent 建串（MomentEditorText.swift:227，段数变化记 `EDIT hashtag form`）；② updateUIView 非编辑刷新面（marked == nil && 非第一响应者 && 非 codeBlock 时 refresh，记 `EDIT hashtag pills` @512）；③ textViewDidChange 的 IME 提交拍（wasComposing 消费 → refresh，记 `EDIT hashtag commit-form`）。

**两臂触发集**：直打字面臂 = shouldChange 链（键入恒字面、回车拆块 → 源块 nodeVersion  bump → 视图重载面成形）；斜杠臂 = `applyInlineSlash` act == "hashtag"（MomentEditorModelSlash.swift:484–527）模型级 `insertRun` 纯文本插入（选区时只插 `#`、无选区插 `#`+语言包占位词，不打 act 标记键）→ nodeVersion bump → 同归重载面；其后用户续打字面/IME 组字与直打臂同链。**两臂成形触发同源（重载面），差异只在文本进入模型的方式**。

**夹具 TV 与拆块 delegate 同一实例（核实）**：场景经 `EditorModel.tvForBlock` 取视图——注册表 tvRegistry 由 `BlockTextView.makeUIView` 自身登记（MomentEditorText.swift:82 `editor?.registerTV(tv, blockId:)`），同一 makeUIView 内 `tv.delegate = context.coordinator` 单点装配。故场景取到的 TV 就是其 Coordinator 执行 splitBlock 的那台视图，不存在「夹具视图与生产 delegate 两套」的可能。

**场景原驱动形态**：hashtag_pill_roundtrip 步 2/3/6 以 `UITextView.insertText` 键入与回车、步 5 以 deleteBackward 删 #、步 7 尾段以 insertText("\n") 拆块留空块；步 7/8 组字段以 setMarkedText + insertText 提交模拟。

## 二、定因（双断点，均 proven）

### 断点 A：场景量法——insertText 绕过 shouldChangeTextIn，回车永不达拆块

`UITextView.insertText` 直写文本存储：didChange 照常触发（模型照常同步入字），但 **shouldChangeTextIn 不被调用**。此非推测——仓内 0.9.76 真机计数器实证成文：MomentBridgeUITestBlocks.swift `typeViaDelegateChain` 头注（「insertText 直写文本存储——didChange 照常触发、模型照常入字，却绕过 shouldChangeTextIn〔真机计数器实证：0.9.76 场景步 7 庚入模而检查点馈入零发生〕……insertText 不是键盘路径的等价物」），MomentBridgeUITestUndoTail.swift:178 同义注。撤销线因此早已立真委托链驱动件 `UITestScenarioUndoRedo.typeViaDelegateChain`（以 selectedRange 直调 delegate 的 shouldChangeTextIn；放行才 replace + 手工 didChange；返假即止——与 UIKit 同序），其场景步 7/8 已用之键入 + 回车拆块并在真机收口。

**本线 117 在装复跑实证**（桥 uitest_run hashtag_pill_roundtrip，runId 023e4b5e-5631，夹具 memo m-c82fa32b-336、块 b-06545f0f）：步 1/2 全过（model_text_synced `#标题`、literal_before_enter 无标记、editor_seat_kept——与「didChange 同步、shouldChange 零发生」逐项吻合）；**步 3 红：source_text_intact 的 actual = `"#标题\n"`**——换行被原生插入并经 didChange 同步进模型文本，这是「没拆块、原生落字」的决定性证据；pill_formed_on_enter=[]、runs_unpolluted 同为 `"#标题\n"`、pill_fragment_class absent、diag_form_logged missing；run 止于步 3。

**Diag 时序对账**（当日 diag_search，块 b-06545f0f 仅 4 行）：

| 时刻（ms） | 记行 | 判读 |
|---|---|---|
| 1796435170751 | `EDIT focus begin` | 场景聚焦夹具块 |
| …170770 | `EDIT md branch … editing` | 进入编辑态 |
| （键入 `#标题` + 回车） | —— 无 `EDIT split`、无 `EDIT insert lines`（当日全库计数皆 0） | 回车未达任何结构支：shouldChange 零调用 |
| …176461（约 5.7s 后） | `EDIT hashtag pills b-06545f0f n=1` | 场景收尾辞焦后，非编辑刷新面（触发面②）才把胶囊涂上——涂装与扫描本体活着 |
| …176492 | `EDIT md branch … source` | 辞焦收口 |

同日 `EDIT hashtag form` 对其他块（内容重载时）正常产出、`EDIT hashtag commit-form` 当日恒 0（场景未及步 7/8）——与主线 09:42 轮（夹具块 b-21fad86e、同形态）互证。前线「非 IME 回车同拍成形」的代码读结论至此更正：其机制描述（拆块 → 源块重建涂装）方向成立，但（i）从未被真委托链验过——场景自 HT236 起步 3 的驱动方式即错；（ii）即便走真链，仍有断点 B 使「同拍」不成立。

### 断点 B：产品重载门——versionChanged 未入触发析取，块末拆块源块不重载

`BlockTextView.updateUIView`（MomentEditorText.swift）的重载门原形态：

```
(tv.text != block.text || typeChanged || epochChanged)
    && tv.markedTextRange == nil
    && (!tv.isFirstResponder || versionChanged)
```

versionChanged（coordinator.lastVersion != block.nodeVersion）的定义注自述意图为「拆/并块后 nodeVersion 变化：即便本视图还持焦点也要按新 runs 重载（否则旧全文残留在已拆块里）」——但条件里它只出现在第一响应者放宽项，**未入触发析取**。回车在块末拆块（光标在末尾、after == ""）时源块 tv.text == block.text、type/epoch 皆不变 → 析取为假 → reloadContent 永不跑；源块成形只能等焦点迁到新块、源视图辞焦后由触发面②（blur 刷新）兜底——本线实证中 pills n=1 出现在收尾辞焦拍正是此兜底。影响面不限 hashtag：一切「版本变而文本/类型/世代不变」的结构变更（块末拆块、并块后同文重排、insertLines 同文情形、撤销恢复同文）同病，hashtag 胶囊是首个可见面；HT236「回车拆块后源块整串重建、涂装同拍落位」的设计声明在最常见情形（标签打在块末）下从未成立。

## 三、根治

1. **重载门触发析取并入 versionChanged**（MomentEditorText.swift，1 行 + 定义注更正记行）：`(tv.text != block.text || typeChanged || epochChanged || versionChanged) && marked == nil && (!tv.isFirstResponder || versionChanged)`。reloadContent 幂等（整串重建、不 bump nodeVersion、无自触发循环）；重载段在 updateUIView 内位于焦点/光标消费支之前（fix_undo_redo_apply 既有前置设计），落点按已重载新文本钳制，撤销/落点面不回归。修后块末拆块：源块在焦点迁走前的同一更新轮即整串重建，`EDIT hashtag form <源块> n=1` 同拍落账。
2. **场景量法更正**（MomentBridgeUITestHashtag.swift，断言逐字不动）：步 2 键入、步 3 回车、步 6 字面 + 回车、步 7 首字 `#` 与尾段拆块、步 8 普通键入，一律改走 `UITestScenarioUndoRedo.typeViaDelegateChain`；步 5 删 # 改以选区 (0,1) + 空替换经委托链投递（与旧 deleteBackward 在落点 (1,0) 的删除逐字等值、但经 shouldChange 真链）。**步 7/8 组字段不动**：setMarkedText + insertText 提交即 UITextInput 的组字投递本体，App 的 IME 处理挂在 didChange 的 wasComposing 消费面、不经 shouldChange——此二处 insertText 是真链本身，非量法错误。场景文件头注与注册表 grades 注（MomentBridgeUITestDriver.swift）同步改判（insertText 非键盘等价物、引 0.9.76 实证与本报告）。
3. **触发集收敛口径**（成文，本线后成形触发恰三面、同调 HashtagPillPaint 单点）：

| 面 | 触发 | Diag | 承接臂 |
|---|---|---|---|
| T1 重载面 reloadContent | 内容/类型/世代/**版本**变更（含拆/并块、斜杠插入、撤销恢复） | `EDIT hashtag form` | 直打回车臂、斜杠臂 |
| T2 非编辑刷新面 | 非第一响应者更新轮（辞焦/外部变更收敛） | `EDIT hashtag pills` | 删 # 溶解、外部改文 |
| T3 IME 提交拍 | didChange 组字提交拍（持焦、无版本变更） | `EDIT hashtag commit-form` | IME 组字臂 |

回车臂自「T2 副作用兜底」归位 T1 同拍，与 commit-form 同属「内容真值变更拍涂装」纪律，不再两套并存。

## 四、四维交代

- **实时性**：拆块/斜杠插入的版本变更拍即触发源块重载，成形同拍落位，不再依赖辞焦或重进页面。
- **准确性**：涂装段集恒由当前文本经 HashtagScan 派生（apply/refresh 同一扫描）；refresh 逐值比对、段集未变不写存储，无呈旧/呈错面。
- **完整性**：正文与 runs 逐字零污染由场景 runs_unpolluted / source_text_intact 断言守（修后 actual 应恰为 `#标题`、无换行混入）；拆块 before/after 分配逻辑未动。
- **可靠性**：三触发面互为兜底（任一面失效，另两面在辞焦/提交拍收敛），且每面各有 Diag 记行、断点可判读；重载门由静态锁 HT245-10 守、量法由 HT245-11 守，回归有确定性红灯。

## 五、R51 断言与门禁账

新增静态组 **[245c] HT245-10..12**（verify_ios.d/11-g200-g217.sh，接 verify_ios_static.sh 同跑）：

- HT245-10：重载门触发析取含 versionChanged（与第一响应者放宽项双在位，缺一即红）。
- HT245-11：桥景回车经 typeViaDelegateChain 投递；负对照——场景内 `insertText("\n")` 与 `deleteBackward()` 零残留（字面量模式以 grep -F 锁定，避免 BRE 转义误判）。
- HT245-12：两臂负对照——斜杠臂仍为模型级纯文本 `insertRun(b, at: s, run: ["text": "#"])`；步 3 断言键 pill_formed_on_enter / source_text_intact / diag_form_logged 逐字在位（量法更正不得弱化断言）。

Diag：本线不新增记行——三面记行（form / pills / commit-form）已在账且 DiagCoverage 已登记，本线只把回车臂的触发归位到既有 T1 记行。
门禁账：改动 Swift 三文件（MomentEditorText / MomentBridgeUITestHashtag / MomentBridgeUITestDriver）以 build-app2 第一遍原参数逐个 primary 真编译（本机兜底）零 error；`verify_ios_static.sh` **STATIC ALL PASS**（含 [245c] 三检）；合流门见收口账（工作树干净后 `verify_ios_merge_gate.sh`）。

## 六、0.9.118 装机判读法

**桥景（必要条件）**：uitest_run hashtag_pill_roundtrip 全 8 步绿。重点：步 3 五断言全过且 Diag 窗口内记行序为 `EDIT split <源块> -> <新块>` 紧随 `EDIT hashtag form <源块> n=1`（diag_form_logged）；步 6 并存断言过；步 7 `ime_diag_commit_form` 过；步 8 负对照过（零成形、零 commit-form 记行）。

**用户真手指两臂（真机终判）**：

1. 直打臂：任意篇正文直打 `#标签` 后回车——胶囊须在回车当拍可见（不辞焦也成形）；Diag 期望序：`EDIT split …` → `EDIT hashtag form <源块> n=1`，两行同拍相邻、无 pills 行先行。
2. 斜杠臂：斜杠菜单选「标签」→ 中文 IME 输入标签词组字提交 → 回车——组字提交拍见 `EDIT hashtag commit-form <块>`，回车拍见 `EDIT split …` + `EDIT hashtag form <源块> n=…`；胶囊成形、正文无 `#` 残字、无占位词残留。

任一臂缺行或成形迟到（辞焦后才现），按本报告 §二对账表定位：split 缺席 = 投递侧、form 缺席而 split 在 = T1 重载面、pills 独行 = 又回落 T2 兜底。
