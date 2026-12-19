# 历史归档日期卡片改版（feat_diag_archive_date_cards）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


2026-11-29 落码。基线 main 1bec417（0.9.71），分支
feat/diag-archive-date-cards。用户定案：历史归档改
为一行一个日期卡片、卡片右侧放当日总计条数、超
过 10000 使用 10k 式紧缩并保留一位小数。只落码 +
自检，不出包不推送（随 0.9.72）。

## 一、现状普查

- **原生**（DiagView 历史节）：归档以 FlowLayout
  胶囊横向流式排列，每枚胶囊只显归档戳
  「YYYY-MM-DD HH:mm」，点按经 route .archive(idx)
  进 DiagLogPage 看当日明细。归档面本身无删除/导
  出动作（导出在明细页与「导出全部日志」钮，本批
  未动）。
- **Web**（DiagView 历史节）：同构——.diag-archives
  flex wrap + .diag-capsule 按钮，只显 stamp_of，
  点按构造 LogViewReq 进日志视窗页。
- **数据口径（未改）**：一份归档 = 一天的日志。
  原生 loadIfNeeded 按 dayKey 分组冻结、freezeToday
  冻结当日，戳 = 该日最后一条的时刻；Web Archive
  同为按天冻结。「条」= 日志条数：原生 arch.entries
  .count、Web a.lines.len()。本批只改分组呈现与计
  数格式，计数口径一字未动。

## 二、格式规格（单点）

全端无既有紧缩格式先例，本批定式并收成单点：

- 原生 `Fmt.count(_:)`（MomentApp.swift Fmt 枚举内）；
- Web `diag::count_label(n)`（diag.rs）；
- 两端同式：n < 10000 原数；n ≥ 10000 紧缩为
  x.xk，**一位小数恒显（含 .0）**——用户口径「保留
  一位数」按「保留一位小数」字面落，10000 → 10.0k
  （不省略 .0），全端一致；
- 实现走整数算术 `(n * 10 + 500) / 1000` 取 k 的
  十分位（四舍五入），无浮点，两端逐值恒等；
- 不设 M 档：999950 → 1000.0k（满千进位按同式，
  用户未定更高档、恒式优先）。

边界表（Rust 侧抽已提交源码本体编译实证，全过）：

| n | 输出 | n | 输出 |
|---|---|---|---|
| 0 | 0 | 10500 | 10.5k |
| 999 | 999 | 10999 | 11.0k |
| 9999 | 9999 | 999949 | 999.9k |
| 10000 | 10.0k | 999950 | 1000.0k |
| 10449 | 10.4k | 1234567 | 1234.6k |
| 10499 | 10.5k | | |

同一边界表以 `#[cfg(test)]` 测试提交于 diag.rs
（count_label_tests），随仓 cargo test 守。

## 三、落点

- **原生 DiagView 历史节**：FlowLayout 胶囊块 →
  VStack(spacing: 8) 纵列，一归档一卡：Button
  （route .archive(idx) 不变）+ HStack（左
  Text(arch.stamp) f14 主色、Spacer、右
  Text(Fmt.count(arch.entries.count)) f14 次色），
  内距 16/12（同页行口径）、glassCard(Radius.
  panelS)（与同页导出行同式）、CardPressStyle。
  计数与 route 同 idx 同 arch——右侧计数与点入
  当日明细条数恒等为构造性成立。
- **Web main.rs**：同块改 .diag-archive-card 按钮
  （左 span.diag-archive-date、右 span.diag-
  archive-count = diag::count_label(a.lines.
  len())，req 构造不变）。
- **Web panels.css**：.diag-archives 改 flex 纵列
  gap 8；新 .diag-archive-card（glass-content 面、
  radius-20 与原生 panelS 同值、padding 12px
  16px、space-between 两端分置、字 14、:active
  压感沿旧胶囊式）+ .diag-archive-count 次级色；
  **.diag-capsule 三规则随唯一消费面退役删除**
  （全仓 grep 零残留）。
- **i18n**：计数为纯数字呈现，无新增文案，五语
  语言包零新增键；日期戳格式两端未动。

## 四、断言

- **verify_ios [81] DC81 改判**（原锁胶囊几何）：
  ① DiagView 段内 VStack 纵列在位、FlowLayout 零
  残留；② 块内 route/Fmt.count(arch.entries.
  count)/Text(arch.stamp) 各恰一、glassCard
  panelS 恰一、内距 16/12 各恰一、胶囊面与横距
  18 零残留；③ Fmt.count 定义恰一（阈值/整数式/
  模板空白归一判）、全文件消费恰一。
- **verify_rustweb §26 改判**（原锁胶囊几何）：
  (i) diag-capsule 全文零残留；(ii) 容器纵列无
  wrap；(iii) 卡面五项 + 计数次级色；(iv) 渲染
  单点、count_label(a.lines.len()) 恰一；(v)
  count_label 定义恰一、同式、边界测试表关键行
  在位。
- **R31-3 计数锚改判**：glassControl pill 消费随
  胶囊退役 −1，锚 16 → 15（注释沿革已记）。
- **负对照（双向实跑）**：原生把 Fmt.count 改回
  原数直显 → DC81 恰红（阈值/整数式/模板三报）；
  Web 把 count_label 改回直显 → §26 恰红一条
  （阈值/整数式漂移）、边界实证断言同红；还原
  后全绿。

## 五、对账

- verify_ios：基线（主仓）788 ✓ / 2 ✗（ipa 陈旧
  + 语言包，产物陈旧类）；本批 worktree 780 ✓ /
  6 ✗——6 红全为产物缺失类（新鲜 worktree 无
  build 产物：ipa/Assets.car/splash/语言包/
  SG49-4 样本），✓ 差 8 项逐项为产物在位类检查
  （需构建产物方能绿），源码面零新增红。棘轮
  CNT 406 / PRES 1408 / FLOOR 34 逐值同基线、
  零增量。
- verify_rustweb：基线 ALL PASS；本批 §26 五项
  全绿，总判红仅 dist 缺失 14 项（worktree 无构
  建产物 dist/，同产物缺失类），其余节全过。
- Web crate 编译级自检：见下方回填。

- cargo check -p moment-web（wasm32-unknown-
  unknown）与 --tests 均 Finished 通过；21 条
  warning 全为既有存量类（blocks.rs doc comment
  等），本批文件零新增 warning。count_label 边
  界行为另经抽本体 rustc 实证（见 §二）。

## 六、留账

- **FlowLayout 暂留**：其唯一 App 消费方（归档
  胶囊流）已退役，但 verify_ios 两处以其声明行
  为 DiagLog 段界地标（DIAGBODY/DIAGSEG 抽取），
  且属通用布局原语；本批保留并在声明注释登记
  沿革，删除须连地标迁移一并处理（另批）。
- **装机目检格**已登记自检矩阵 SET-11：一行一
  卡纵列、右计数与点入明细条数一致、大数紧缩
  呈现，归 0.9.72 装机自办。
- 桥自检面 settings.diag 的归档计数读数走
  DiagLog 数据面，未受呈现改版影响。
