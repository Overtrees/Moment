# Moment iOS 回收页空态双列（2026-12-10）

> 状态：证据层记录 · 适用端 iOS · 基线 main 97d5bb87 ·
> 分支 fix/recycle-empty-grid（不合 main）· 卡块冻结零触碰。
> 结论状态：已被 docs/reports/fix_subpage_rail_center_20261218.md 取代

## 定因

用户问 iPad 回收页为何未适配双列。截图
`after-ipad-recycle.png` 为空集态（0 篇）：条目双列
网格已落地（`recycleColumns > 1` 时 LazyVGrid），
但空分支在网格判定之前，管理卡与空态卡恒全宽
上下排，大屏看不到双列；子页大屏报告亦登记
「空集态；网格待有条目时验」。非档位判定失效
（返回钮已 46×1.3 大屏档）。

## 修复（融合口径）

- 空态大屏同入双列网格：管理卡与空态卡并排，
  列定义 `recycleGridColumns`、空卡 `emptyCard`
  单点，条目网格共用；compact 逐值不变。
- 两卡与条目卡同手势页网格口径：`maxHeight
  .infinity` 在 glassCard 前填充格高，同行等高、
  玻璃面/圆角 Radius.panel 同族，不硬凑。
- 静态锁 SPB-2：列/空卡单点计数 + 空态文案
  恰一处（负对照全宽旧形态）。

## 验证

- Revyl 27.2 云构建 + iPad 空态/条目态截图
  （见收口汇报）；真机终判归用户。
- verify_ios_select 组 18 单跑在 main 同红
  （CODE unbound，存量 harness 问题），SPB 锁
  以 census 计数核对，合流全量静态段补账。
