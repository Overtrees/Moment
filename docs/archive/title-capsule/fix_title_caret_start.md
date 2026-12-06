# 标题 caret 环改判：空占位光标回开头位（指标纠正，撤销强制居中）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


## 一、裁定与症状（用户 2026-11-28 18:28，proven）

0.9.68 装机后用户实拍（新篇空标题、键盘已起）：光标停在占位串「无
标题」字形中间（「无」与「标」之间）。用户裁定：标题胶囊在占位显
示时，光标不要被强制居中——插在占位字中间很怪异，应回正常开头位
（占位串起始缘，即系统原行为）；同时重申短文本（≤6 字）不居中才
是要解决的问题，该问题已由字形环（五修，fix_title_glyph_center，
提交 2c2c38e）解决且设备验过，不在本批范围。

## 二、复盘：错在指标，不在行为

沿革回溯：0.9.67 桥自办占位格首测，`caret_centered` 以**胶囊中心**
为参照量光标，实测偏差 23.2 判红；0.9.68 据此落 TitleField 的
caretRect 覆盖（fix_title_caret_center，提交 6f8fdc6），空文本时把
插入点 x 钉到文本矩形中点，装机后果如首图：光标居占位串正中。

复盘结论：原系统行为本就是用户要的「开头位」。前代报告的机制定案
仍然成立——空文本时插入点落居中占位行的一缘（行首），与字段中心
的偏差恰为占位串宽之半（23.2 × 2 = 46.4 = 「无标题」设备宽）；
换言之光标一直精确站在占位字形块的**起始缘**上，只是验收指标拿
胶囊中心作参照，才把正确的开头位读成 23.2 的「偏差」。修法跟着
错误指标走，又把开头位改成了字中间。本批处置 = 修法与指标一起
纠正：撤销覆盖（行为回系统原样）、占位格量法改以占位字形块为
参照（指标回行为语义）。

字形环不受影响的证据：五修的设备实证在 0.9.67 桥自办行内——短编
辑格 `glyph_centered` 偏差 1.0 ✓、同轮短展示/长截断格皆正，其量法
（字形块对胶囊中心）与断言（T24-11/13、glyph_centered）本批逐字
未动；被改判的只有占位格的光标量法一格。

## 三、落码

1. **撤销覆盖**（TitleTextField.swift）：TitleField 的
   `caretRect(for:)` 覆盖及其论证注释整段删除，系统 caretRect 全
   直通。全 app Swift `override func caretRect` grep 零命中（零残
   留）；类内只留一行沿革注记交代撤销出处。帧环、字形环（段落样
   式构造单点 applyFont）、落点映射（TitleTapCaret 走非空路径、本
   不经此覆盖的空支）逐字未动。
2. **探针补占位块两缘**（同文件 titleGeometryString）：空文本支新
   增 `p=<l>,<r>`——占位字形块左右缘（窗口坐标）。占位墨迹无文本
   输入面可量，块缘由绘制同体派生：占位属性串（applyFont 单点构
   造、与绘制同一实例）的实测宽 + 文本矩形中心（占位段落居中、
   textRect 与帧同心为历轮设备实证）。桥探针 title_geometry 解析
   p= 并透出 placeholderL / placeholderR / placeholderW；旧键
   （含 caretDev）逐字保留、只作读数，场景不再以之判占位格。
3. **占位格量法改判**（MomentBridgeUITest.swift，
   UITestScenarioTitleCenter）：measureStep 的占位支参数改名
   caret → placeholderCaret（其余三格调用点同步、断言逐字不变）；
   断言 caret_centered（|caretX − 胶囊中心| ≤1.0）退役，新断言
   **placeholder_caret_at_block_start**：|caretX − placeholderL|
   ≤1.0（caretX 为 caretRect 设备真读、placeholderL 为占位块起始
   缘）。短编辑格 edit_caret_on_glyph_block 与探针 s= 保留复用、
   不随改判。

自检矩阵（plan_selftest_coverage.md）EDT-62 行已核：其占位判读措
辞为「帧偏差 + 插入点 + 段落样式锁合成判读」，未钉死旧期望，与
新量法兼容，不改。

## 四、断言改判

**T24-14**（verify_ios.sh [24] 组）由「锁覆盖在位」改判为「锁口径
改判在位」，仍为 python 派生普查形态（弱形态计点为零、不入 [73]
棘轮存量）：

1. 全 app Swift 中 `override func caretRect` 恒零（覆盖回潮即红）；
2. 几何串发 `;p=` 段且经 attributedPlaceholder 派生（占位块两缘
   读源在位）；
3. 探针透 `payload["placeholderL"]`、场景断言
   placeholder_caret_at_block_start 在位且以 `num("placeholderL")`
   为参照；
4. 旧断言名 caret_centered 在场景文件零残留（退役锁）。

**负对照实做**（同体 census 脚本逐字跑）：NC-1 把 caretRect 覆盖
加回 TitleField → 恰红（override census 1 ≠ 0）；NC-2 量法参照
漂移（场景 `num("placeholderL")` 改回 `num("capsuleCenterX")`）→
恰红（block-start metric missing/drifted）；复原 → 绿，且两文件
与备份 cmp 逐字节一致。

**棘轮对账**：改判前后 verify 全量断言集排序 diff 恰一行（T24-14
换代），PD73 存量逐值守恒（CNT 406 / PRES 1408 / FLOOR 34，帽
不动）。

## 五、验证分账（worktree 干净树，基线 main 9ab0f2b）

- swiftc -parse：TitleTextField.swift、MomentBridgeUITest.swift
  均过（本机 swift-6.4.2 工具链）；Swift 类型级编译门留 tree 组版
  smoke（既定分工）。
- verify_ios.sh 全量同条件对账（同机 pristine 9ab0f2b 对照跑）：
  基线 **755 ✓ / 6 ✗** → 改后 **755 ✓ / 6 ✗**；6 红逐字相同、全
  为构建产物缺失类（ipa / Assets.car / 开屏 vector ×2 / 产物语
  言包 / SG49-4 样本），tree 构建自清；断言集 diff 恰 T24-14 一
  行换代，零计数增量。
- 本批零 Rust 改动，cargo 未跑（diff 仅 3 个 Swift/脚本文件 +
  本报告）。

## 六、验收格登记（0.9.69 装机桥自办）

1. title_center_geometry 四格全跑：占位格新断言
   placeholder_caret_at_block_start 应绿（光标在占位块起始缘、
   |c − blockL| ≤1.0）；短展示 / 短编辑（含 edit_caret_on_glyph_
   block）/ 长截断三格不回退。
2. 用户目检：新篇空标题聚焦，光标在「无」字之前（开头位），不
   再插在占位字中间。

本笔在分支 fix/title-caret-start（基线 9ab0f2b），待主线合并组版。
