# 诊断页历史归档胶囊横向留白优化（fix_diag_archive_capsule）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：已被 docs/reports/feat_diag_archive_date_cards.md 取代


用户 2026-11-28 实报 + 截图（Web 诊断页历史归档区）：日期胶囊
右侧留白明显大于左侧、视觉失衡。用户口径：右侧与左侧间距对
齐、可适当调大胶囊本体保视觉平衡、允许更优 UIUX 调优；Web
与原生两端都要优化。

## 一、现行机理（定因，证据分级）

**数值面 proven：两端现行实现本已「贴合内容 + 左右对称」，
不存在拉伸源。**

- Web：容器 `.diag-archives` 为 `display:flex; flex-wrap:wrap;
  gap:8px`（panels.css），胶囊 `.diag-capsule` 为流内 button，
  `padding: 10px 16px` 对称、flex 子项默认 `0/1/auto` 贴合内
  容。tree 基线 dist 实测（Chromium/393px，探针
  tests/probe_diag_capsule.mjs，4 枚不同数字构成归档）：
  四枚 capW 全等 151.16、txtW 117.16、**L=R=17.00**（16 内距
  + 0.5 边框 + 量测 0.5）、|L−R|=0.00。
- 原生：FlowLayout(spacing: 8) 流式 wrap，胶囊 = Text +
  `.padding(.horizontal, 16)` + `.padding(.vertical, 10)` +
  glassControl(pill)，SwiftUI 按钮标签贴合内容、内距对称。
- 用户截图（WKWebView）复量：三枚胶囊 L/R ≈ 16.7/16.7、
  15.8/17.5、16.7/16.7 pt——对称（±1.7 在 JPEG 边缘检测误
  差内），与源码账一致。

**失衡感定因 inferred：药丸端半圆的光学放大 + 本体偏小。**
全圆角药丸右端是半径 ≈19pt 的半圆，左对齐文字右侧的留白区
呈整块半圆面，视觉权重远大于同数值的左侧直边留白；且本体
偏小（视觉高 38.89、字 13、横距 16），文字对胶囊的填充率
低，右侧空白更显。此归因与用户自述处方（「调大胶囊本体保
障视觉平衡」）互证。结论：不改对称性构造（本已成立），按
用户口径放大本体——字号与内距同步放大后文字填充率上升、
左右留白在更大的本体上回落到平衡观感。

## 二、取值普查与出处

同页/同族药丸口径（改前）：

| 面 | 横距 | 纵距/高 | 字 |
|---|---|---|---|
| .diag-capsule（本件，改前） | 16 | 10 / 视觉高 38.9 | 13 |
| .diag-export-btn（同页族导出钮） | 18 | 高 46 | 14 |
| .seg-btn（同页等级选项） | 12 | 高 32（::after 命中 44） | — |
| .music-input-pill（glass-control 药丸） | 18 | 12 | 14 |

新值取同页既有单源、不新造裸值：**横距 18**（.diag-export-btn
与 .music-input-pill 同值）、**字 14**（同上）、**纵距 12**
（.music-input-pill 同值）→ 视觉高实测 44.19，本体自身即达
≥44 可点高（原 ::after 命中外扩保留不动）。

## 三、两端改法（行为零改动）

- Web（styles/panels.css `.diag-capsule` 单点）：`padding:
  10px 16px` → `12px 18px`、`font-size: var(--font-13)` →
  `var(--font-14)`。padding 两值简写使左右内距恒等为**构造
  性成立**（单点同值、非逐边调数），五语/各日期串下不依赖
  内容。
- 原生（MomentApp.swift DiagView 归档块单点）：font f13 →
  f14、`.padding(.horizontal, 16)` → 18、`.padding(.vertical,
  10)` → 12；`.padding(.horizontal:)` 单值为左右恒等构造。
  FlowLayout wrap + gap 8 两端均未动。
- 行为面：点按开归档、归档数据、文案 key 全不动；Web 既有
  probe_diag_ui.mjs 在改后 dist 全量 ALL PASS 为据。

## 四、断言与负对照

- Web verify_rustweb 新增 **§26**（本线自带号 §24，0.9.69 合并改号 §26；派生普查）：① padding
  须两值简写「12px 18px」；② 字 var(--font-14) 且规则内无
  width/min-width/flex 声明；③ 容器保持 flex+wrap+gap 8px
  且无 grid 声明。负对照（/tmp 变异副本）：四值不对称
  padding → 红 (i)；加 `width:160px` → 红 (ii)；容器改
  grid 两列 → 红 (iii) 两条；干净树绿。
- 原生 verify_ios 新增 **[81] DC81-1**（本线自带号 [79] DC79-1，0.9.69 合并改号 [81] DC81-1；派生普查、不入
  [73] 棘轮存量）：DiagView 归档块内 18/12 各恰一处、旧值
  16/10 零残留、字 f14、无固定宽 frame、FlowLayout
  (spacing: 8) 在位。负对照：改回旧值组 → 红四项；加
  `.frame(width: 160)` → 红一项；干净树绿。
- 对账：verify_rustweb 本机 151 ✓/14 红 → 153 ✓/14 红
  （红集逐字一致、全为本地无 dist 的产物缺失类，tree 构
  建自解）；verify_ios 本机 755 ✓/6 红 → 756 ✓/6 红（红
  集逐字一致、全产物缺失类）；PD73 棘轮 406/1408/34 改
  前改后同值、零增量。

## 五、tree 实测（Chromium/393px，probe_diag_capsule.mjs）

| 指标 | 改前 | 改后 |
|---|---|---|
| capW | 151.16 | 164.17 |
| capH（视觉高） | 38.89 | 44.19 |
| L / R（4 枚全） | 17.00 / 17.00 | 19.00 / 19.00 |
| \|L−R\| | 0.00 | 0.00（--assert 全过） |
| padding / 字 | 16/16、10/10、13px | 18/18、12/12、14px |

排列仍 2 枚/行流式换行，gap 8 不变。

## 六、留账

- 装机目检格（0.9.69 组版后）：真机原生诊断页归档胶囊视
  觉平衡目检；Web 真机 WKWebView 下归档区目检（Chromium
  口径已证构造与数值，WebKit 终判归真机，同既有口径）。
- 原生 Swift 编译归 0.9.69 组版 tree 冒烟（本机无工具链，
  本线只落码 + verify 对账）。
- 本线未部署未推送：Web 随下批合并上线，原生随 0.9.69 出包。
