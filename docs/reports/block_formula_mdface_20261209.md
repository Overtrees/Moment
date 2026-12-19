# 块公式 MdFace 面 + 标题字阶核账（裁定落地 4+5/5）

状态：证据 · 用户 2026-12-09「按建议处理」裁定落地，分支
fix/block-formula-mdface（基线 main 71f7e02c），未合 main。
真机终判未报，不得记真机通过。
> 结论状态：现行

## 背景核账（落地前实测缺口）

任务39 已落令牌与预览面，但逐面核账发现四处未同值：

| 面 | 落地前 | 缺口 |
|---|---|---|
| Web 预览 .math-block | 极淡面+圆角18，内距 10/14、无边 | 与 iOS 12/14+0.5 边不同值；CSS 规则重复两份 |
| Web 编辑态 | 无 md-edit-math 类，落通用 .md-src 小框（或代码面） | 面消失、编辑/预览跳变 |
| iOS 编辑态 | 游程面饰只有引用/callout | $$ 源码段无面 |
| iOS PDF 自绘 | drawMathBlock 裸绘公式图 | 无面，与 HTML 导出 .math-display 不同 |
| 面底 alpha | Web color-mix 55% 折 .462（有模糊）/.55（无） vs iOS .45 | 双口径 |

## 落地（双端同值，令牌单源）

统一值：极淡面 alpha .45（浅白/深 202024）+ 0.5 边
mdFaceBorder + 圆角 18 + 内距 12/14。

- 令牌：Web `--md-face-math-bg` 直定 rgba .45（浅/深两档，
  退役 color-mix 双口径）、新增 `--md-face-pad-v/h`
  12/14px；iOS 新增 `T.mdFacePadV`（PadH 既有），
  MdMathView 字面量清零改引令牌。
- Web 预览：.math-block 内距改令牌 + 补 0.5 边；重复的
  math-block/math-inline 规则删一份（行为等价）。
- Web 编辑：render.rs `is_math_edit_source` 判定整段 $$
  围栏（含未闭合骨架、单行 $$…$$；混合段不挂）→
  `md-edit-math` 类，CSS 与预览同令牌同几何、收宽居中。
  data-mdkind 回车判定不变。
- iOS 编辑：RunStyle.isMathBlockSource（与 Web 同口径）+
  topPad/bottomPad/缩进走令牌，RunDecor 绘极淡面收宽
  左锚（游程文本左排；预览居中——源码宽≠公式宽，
  面语言与内距同值，位置差为固有）。
- 导出：Web fallback .math-block 内距 12/14+0.5 边；
  iOS HTML .math-display 既有同值；iOS PDF
  PdfDrawTheme 新增 mdFaceMathBg，drawMathBlock 绘
  圆角面（内距令牌、面宽封顶列宽、keepTogether 含面高）。

卡片块/待办/分隔线/列表未动。

## 标题字阶核账 26/21/18（登记关闭）

逐面实测同值，无改码：

| 面 | H1/H2/H3 | 源 |
|---|---|---|
| Web 预览/编辑/blk | 26/21/18 | --md-heading-h1..h3 = 1.625/1.3125/1.125rem，h*/.blk-h*/.md-edit-h* 共引；双栏 clamp 上限同值 |
| Web 导出 fallback | 26/21/18px | --md-heading-h1..h3 直定 |
| iOS 编辑/预览/斜杠 | 26/21/18 | T.mdFaceHeadingSize 单源，Marks.headingPointSize 转调，MdBlockViews 直引；双栏 clamp 上限同值 |
| iOS HTML 导出 | 26/21/18（默认档） | --font-h1..h3 经 headingPointSize 派生 |
| iOS PDF 自绘 | 同编辑梯 | drawHeading 经 Marks 字体派生 |

尾档 H4 17/H5 13/H6 11 双端保留不变。评估报告待裁定
四项全部关闭（md_style_fusion_eval_20261209.md 裁定记录）。

## 断言（锁行为）

- Web 探针 probe_md_style_fusion 扩：公式面内距 12/14+
  0.5 边+alpha .45、编辑/预览公式面逐值相等、编辑态
  标题 26/21/18（浅/深双跑，截图对照）。
- iOS 静态锁 MD40-1..5：pad 令牌、编辑面饰、PDF 面、
  HTML 导出面、标题导出同源。

## 遗留

- iOS 编辑面左锚 vs 预览居中（游程左排约束），面宽随
  源码/公式各自收宽；真机体感待终判。
- Revyl 模拟器/真机终判未报（本线只做定向探针+静态锁+
  编译证据）。
