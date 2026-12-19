# 批七新红修复线报告（2026-12-05）

> 状态：证据层历史记录 · 最近核对 2026-12-06（2026-12-06 主干合并批补标注）
> 结论状态：历史证据

基点 deploy/web-merge-batch7-20261205 @ 1afe1a48（合流尖 daf4a041），分支 fix/web-batch7-reds-20261205。
范围：S5 续跑停线检出的 9 件新红逐件处置。生产未动（仍 e821261e32）；tree 全量复跑与部署归主线另行请用户放行，本线只落码 + 单探针/冒烟复验。

## 通读账（落码前）

- 焦点链：ops 发 focus_req (Signal<Option<(String, usize)>>) → hooks/focus.rs use_focus_requests 消费 → document::eval 调桥 __mnFocus 一次性落焦；editor.js 既有 __mnFocusAtMount（M9 已证站立守卫：MutationObserver 守目标节点重挂载、用户接管才撤防）此前只供 mdsrc 路径。失焦侧：focusout 监听发 blurBlock 清 active_edit，其内部回顶判定已有「节点脱离文档不算用户失焦」守卫、blurBlock 发送无此守卫。
- 游程分段：render.rs is_text_run_member——含 MD 语法的段（para_md）仅在 active 时留在游程内；源段失活即退出游程、整只 .run-host 以新首 bid 为 key 重挂。
- 斜杠行内命令：hooks/slash.rs use_slash_click 三分流（行内 __mnInline / 媒体占位 / strip+op_convert）；行内路写回模型后不恢复 active_edit、不发 focus_req。
- 音乐解析：cards.rs op_music_input 登记 card_caret，spawn_resolve_card 完成后按 focusCaretBelowResolvedCard 补空段并发 focus_req（机制本身完备）。
- 探针侧宿主模型：S2 后段落单元 = .run-host 的段落直子（桥 allUnits/unitOf 为真源），焦点元素恒为宿主、选区锚点才带 data-bid；多件探针仍按逐块 contenteditable 时代的量法读数。

## 逐件处置

### ① probe_bridge_input B-8 —— 探针量法（产品无恙）
定因 proven：页面初载、宿主未聚焦时直接拖拽，无头 Chromium 不在宿主内成形选区（选区飘移、activeElement=BODY），粘贴落普通 caret 路，模型形态被误读为粘贴臂缺陷。自建诊断脚本实证：先点入聚焦后选区成形、Diag `replace range pb8-1@2..pb8-3@2` 逐字正确、结果与原版量测一致；S3 守卫臂与 replaceRange 模型无罪。
处置：spanPaste 补聚焦点击前置 + 进场动画落定等待 + 「B-8 前置：原生跨段选区成形」前置断言（成形失败红在前置、不再误判粘贴面）；模型断言一字未动。
证据：tree 新 dist 复跑 B-8 甲/乙两组全过（['aax','y','','zcc']、['aaXXcc']）。

### ② smoke-rustweb-w3 —— 产品（与 ③ 同根）
定因 proven（定因子线 1879ed83 + 本线复验）：粘贴分流链完好；红在粘贴之前——加粗→Enter 拆段后源块 MD 重分类引发游程重排、刚落焦的新块宿主被替换脱离文档，焦点坠 BODY（Diag 序：focus req applied → focus block → blur block），探针在 activeElement 上派发的合成 paste 不经 #editor-root、永不达监听；真实 Ctrl+V 同路径同样坏，非量法问题。
处置：与 ③ 共用焦点保持整替（见 ③）。
证据：tree 新 dist 复跑 w3 全过（paste html lands / paste text lines split / 其余 15 断言全绿）。

### ③ smoke-rustweb-highlight —— 产品（两层）
定因 proven（定因子线 9b49e4a8 + 本线复验）：第一层与 ② 同根——含 ==重点== 的源段被判 para_md，Enter 拆段后源段失活退出游程、整只 .run-host 被移除，focus_req 一次性消费已先行落点、焦点随旧宿主脱落，'/' 落 BODY、面板永不达。第二层（第一层修后暴露）：斜杠高亮（行内命令）写回后块翻 md-hit 预览、光标死——面板点击的 blurBlock 已清 active_edit，行内写回路既不标回编辑态也不复位光标（__mnInline 收尾落点只活在旧 DOM 里）。
处置（整替不打补丁）：
- 焦点消费整替：use_focus_requests 改走 __mnFocusAtMount 站立守卫（目标被重排替换时按原 (bid, off) 在新节点重落，用户接管才撤防），守卫缺席才回落 __mnFocus；verify §79 新增锁。
- focusout 配套：blurBlock/mdDone 发送对「事件目标已脱离文档」的结构性卸载跳过（与同函数回顶判定同口径整段对齐），Diag 记 `focus focusout structural-skip` 决策行。
- 行内写回保态：__mnInline 收尾落点按块内文本偏移暂存旁路全局（直调契约仍返 HTML 串）；use_slash_click 行内路解析 {html, caret} 回包，写回前标回 active_edit、写回后按 caret 发 focus_req 复位（editor.rs 调用点补传 active_edit）。
证据：tree 新 dist 复跑 highlight 冒烟全过（字数 118 ✓ 不动、斜杠高亮键入成 mark ✓、选区包 mark ✓、重载保形 ✓）；w3/run_host 同批复跑无回归。

### ④ probe_run_host §8 —— 探针期望改判（产品无恙）
定因 proven（定因子线 9b49e4a8）：功能钳制全过，唯 Diag 记行读不到——记行在位且落盘，实存行 `... f=rh-li2@4`；探针按旧单块列表模型期望 `f=rh-list@6`。现行 DOM 列表块无 [data-bid]（仅 .list-wrap 宿主），guardSpan 在段落粒度步进，钳点 = 末项 rh-li2、偏移 = 打字后文本长 4。
处置：探针 §8 期望与注释改判 + verify §81 锚同步改判（均注血统，R51）。
证据：tree 复跑 probe_run_host PROBE PASS（新旧 dist 各一次）。

### ⑤ probe_drag_pickup ⑥ 快拖 selLen=0 —— 探针量法（产品无恙；与定因子线结论分歧，见注）
本线定因 proven：探针取段落元素 rect 几何中心作拖拽行——多行段行高（≈27px）远大于字形高（17px），中心 y 落行间空隙；无头 Chromium 对空隙起拖只放光标不建选区（选区日志实证 anchor 随指针漂移、恒折叠）。对照实证：caretRangeFromPoint 在脱离字形行的点位返回段末偏移；沿段首文本行字形 rect 拖拽 selLen 立得（1→4 递增、选区文本正确）；同页注入的普通 contenteditable 在脱离字形行的点位同样 selLen=0、在字形行上正常；CSS display/column-count/user-select 逐项覆盖对照均不改变结果。
注：定因子线 1a10cb3c 曾报「旧多列 CSS 块 × flow grid 块联合致病」的规则级二分结论；本线以探针精确几何复跑 + 命中测试直证未能复现其机制（其变体实验的落点随规则删除发生重排、点位落回字形行可解释其恢复现象）。两说分歧如实记录，判读以本线可复现证据为准；若主线仍疑 CSS 面，可另立探针以固定字形行点位做规则二分复核。
处置：⑥a 拖点改沿段首文本行字形 rect（TreeWalker 取首文本节点 Range 量测）；断言不变。
证据：tree 新 dist 复跑 DRAG PICKUP ALL PASS。

### ⑥ probe_longpress_feel B3 —— 探针构造（产品 veto 无恙）
定因 proven（定因子线 + 本线复跑一致）：B3 对 RunLine 调 u.focus()——S2 后段落自身非可聚焦元素（宿主才 contenteditable），focus() 空转、光标从未进块，按压机 caretInUnit 否决前提真实不成立，拾起是规格行为。对照：真实 tap 落焦同块后再长按 → 不拾起、Diag 记 `drag veto: caret in text unit (touch)`，产品守卫正确。
处置：B3 改真实点入建立编辑态（CDP touch tap → 断言选区锚点在目标块内 → 再长按）；点位取首文本行字形 rect。
证据：tree 新 dist 复跑 LONGPRESS-FEEL ALL PASS（含新增前置断言）。

### ⑦ probe_music_capsule ⑥ —— 探针读法（产品无恙）
定因 proven（定因子线 + 本线加测复跑一致）：解析完成路机制完备——Diag `CARD caret below mc-cap -> <新段>`、`focus req applied <新段>@0` 在位，选区锚点实测恰在新补空段（anchorBid == belowId、activeElement=.run-host）。探针旧读法 `activeElement.dataset.bid` 在宿主模型下恒空，与落点真值无关（定因报告中「焦点坠 BODY」系据此误读，撤回）。
处置：⑥ 焦点断言改读选区锚点 closest('[data-bid]')（与 twocol F8 改判同口径）。
证据：tree 新 dist 复跑 probe_music_capsule 全过。

### ⑧ probe_lift_surface —— 探针量法（产品无恙）
定因 proven（定因子线 a9a09881 量法复审账）：__findUnit 只枚举 body 直子且 bid 只认首个后代——宿主内 lm-head/todo/quote 永不可达、lm-para 几何量到整宿主（361×202，实际拾起的是 todo-row）。桥 allUnits 口径：宿主展开为段落单元、mn-lifted 加在段落单元上；按压本行中心时拾起与 Diag 串全在位。
处置：__findUnit 按桥 allUnits/unitBids 同口径重写（展开 .run-host、bid 解析序逐字同序）。
证据：tree 复跑 LIFT SURFACE ALL PASS（对未改产品 dist 即全过，产品零改动）。

### ⑨ probe_twocol_flow_span —— 探针量法（产品无恙）
定因 proven（定因子线 a9a09881 量法复审账）：snapTwo 按栏直子取首 bid，游程宿主合一后 15 块只见 11（F3/F4/F6a/F7e/F9 同源伪影）；栏内逐 bid 枚举与 CANON 逐块全等、落盘模型序全过，产品切分/重排正确。F8 双重错位：点位公式被视口钳到末块本体（非空白点、canvas 路由按设计不接管）、焦点读 activeElement 恒 null；真空白点（.editor-pad）点击后锚点落 p9 且 Diag 记 `canvas focus -> p9 (detailbg)`，落焦路由产品真好。
处置：snapTwo 与窄屏枚举改栏内逐 bid 展开（run-host 段落条目 + .md-hit 取 data-bids 首 id）；F8 点位改自末块底向下扫描首个命中空白面（body/栏/pad 且不在块内）的点（扫描下限只受视口约束，pad 区同属落焦面）、焦点判读改选区锚点。
证据：tree 复跑 FLOWSPAN ALL PASS。

## 范围外发现（如实上报，不在本线处置）

- probe_bridge_input D-1 对照（正常斜杠查询仍弹面板）：本线复验期间在当前 tree 环境高频失败（点击空块后 activeElement=BODY、键入落空）。二分实证其与本线全部改动无关：pristine 基线 dist（wasm 4,223,320 B）+ pristine 探针同样复现、本线探针与基线探针互换结果不一致呈时序 flake 特征（同组合曾各有一次通过）；S5 时段该项为绿。定性：既有探针时序脆弱在当前机器负载下暴露，非批七引入、非本线九件。建议主线在 tree 空闲时段单独复跑定性，或另立探针时序加固项（与 B-8 就绪门口径统一）。
- probe_bridge_input B-12：既有立项（批后独立立项、按既定性维持红不计引入），本线未动。

## 数据四维交代

- 实时性：焦点保持改走站立守卫，结构重排后一拍内按原落点收敛，不靠重进页面；其余探针侧改判不涉数据通路。
- 准确性：focus_req 仍以 (bid, 偏移) 为真值单源，守卫只在目标节点身份变化时重落同值；行内写回落点由 __mnInline 实测偏移回传，不另估算。
- 完整性：blurBlock 结构性跳过只挡「节点已脱离文档」的伪失焦，真失焦（目标在文档内）记账不变；探针断言除 ④ 期望改判（注血统）外一字未动，量法修正均加前置断言防假绿。
- 可靠性：守卫撤防条件沿 M9 既有口径（用户 pointerdown/keydown/组字即撤），无新竞态面；全部修复经 tree 新 dist 单探针/冒烟实跑复验（见逐件证据），全量 run_all 与部署归主线请用户放行后执行。

## 改动清单

产品：editor/hooks/focus.rs（focus_req 改走 __mnFocusAtMount）、editor/js/editor.js（focusout 结构性跳过 + __mnInline 落点回传）、editor/hooks/slash.rs（行内写回保态 + 落点复位）、editor.rs（调用点传 active_edit）。
断言：scripts/verify_rustweb.sh §79 新锁（focus.rs 须走 __mnFocusAtMount）、§81 锚改判（rh-li2@4，注血统）。
探针：probe_bridge_input（B-8 量法）、probe_run_host（§8 期望）、probe_drag_pickup（⑥a 拖点）、probe_longpress_feel（B3 构造）、probe_music_capsule（⑥ 读法）、probe_lift_surface（__findUnit）、probe_twocol_flow_span（枚举 + F8）。
