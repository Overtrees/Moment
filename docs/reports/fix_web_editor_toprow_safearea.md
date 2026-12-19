# 编辑器顶行簇安全区收口（fix_web_editor_toprow_safearea）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


用户 2026-11-28 批准立线。来源：浮动面线
（fix_web_float_safearea_sides）报告 §5 表外登记——编辑器顶行
簇同病（两侧写死、不消费安全区）且带对齐耦合，未在该线擅动，
建议另线按簇整体办理。本线即该整体办理：只落码 + tree 自检，
不部署不推送，随下一批 Web 上线。

## 1. 改前耦合账（源码账，editor.css）

| 面 | 声明 | 值 |
|---|---|---|
| `.editor-fab` 本体 | width/height | 46px / 46px |
| `.editor-fab.left` | left | **16px 写死**（top = `calc(env(safe-area-inset-top) + 7px)` 已消费安全区） |
| `.editor-fab.right` | right | **16px 写死**（top 同上） |
| `.editor-menu-panel, .editor-export-panel` 共享规则 | right | **16px 写死** |
| `.editor-title-dock` | left / right | **62px 写死** |

- 对齐关系：面板 right 16 与右 fab right 16 同值 → 面板右缘
  与右 fab 右缘对齐差 **0**（靠各处同数巧合成立，无构造保证）。
- dock 预留构成式：**62 = 16（fab 边距）+ 46（fab 宽）**，
  两侧同值、坞心居两 fab 之间。
- 纵向：三面 top 均为 `calc(env(safe-area-inset-top) + 7px)`
  （面板另 +46+6），已 env 消费——按工单口径不在本线，
  未动一字。
- 完成胶囊定性：Web 编辑器**无** •••/✓ 完成胶囊元素（该
  形态为原生 0.9.56 规格）；Web 右 fab 本体即 ••• 菜单钮，
  已在簇内（editor.rs:676），无额外定位面遗漏。
- `.editor-fab.left` 同时被子页面页头复用（main.rs PageHead、
  settings.rs 返回钮）——同类同改：其 left 同引变量，横屏下
  子页面返回钮同步避让刘海，与本簇口径一致，非副作用外溢。

簇外登记（只登记、不在本线改）：

- `src/editor/export.rs` 的 `EXPORT_SHELL_CSS`：原版逐字导出
  文档样式（独立导出文档、无 tokens 令牌环境、env 无设备
  语义），其 fab 16 / dock 62 为导出快照固定值，改之即改
  导出产物行为——不在本锁面。
- `panels.css` `.editor-export-panel` 的
  `max-width: calc(100vw - 32px)`：原版内联出处的值上限
  （宽度钳、非边距），与 right 派生不冲突，不动。
- `.editor-pad` 横向 16px：正文流内内距（非固定顶行簇），
  不动。
- `.slash-panel`：fixed 但位置由光标处内联给出，不锚顶行，
  不动。

## 2. 派生设计（单一派生点）

tokens.css「尺寸与安全区」段新增变量对（与 `--safe-bottom`
同段、`--editor-*` 既有编辑器令牌家族命名）：

```css
--editor-top-inset-left:  max(16px, env(safe-area-inset-left));
--editor-top-inset-right: max(16px, env(safe-area-inset-right));
```

四消费点全改派生（editor.css）：

| 消费点 | 改后 |
|---|---|
| `.editor-fab.left` left | `var(--editor-top-inset-left)` |
| `.editor-fab.right` right | `var(--editor-top-inset-right)` |
| 面板共享规则 right | `var(--editor-top-inset-right)` |
| `.editor-title-dock` left / right | `calc(var(--editor-top-inset-left) + 46px)` / `calc(var(--editor-top-inset-right) + 46px)` |

对齐由构造保持：面板与右 fab 同引同一变量，横屏同移、
对齐差恒 0；dock 预留 = inset + fab 宽 46 的 calc 派生，
inset 增大时预留同步增、坞心恒居两 fab 之间。不再靠各处
同数巧合。

## 3. tree 探针实测（Chromium，探针 tests/probe_editor_toprow_safearea.mjs）

方法与浮动面线同：CDP `Emulation.setSafeAreaInsetsOverride`
注入 iPhone 15 Pro 级 inset（竖屏 L/R 0、横屏 L59/R59），
合成元素挂真实样式级联（tokens→base→editor→panels），
env 探针逐跑对账注入值全 OK。

| 量 | before 竖屏 | before 横屏 | after 竖屏 | after 横屏 |
|---|---|---|---|---|
| fab 左距 / 右距 | 16 / 16 | 16 / 16 | 16 / 16 | **59 / 59** |
| 菜单面板右距 | 16 | 16 | 16 | **59** |
| 导出面板右距 | 16 | 16 | 16 | **59** |
| 面板−fab 对齐差（菜单/导出） | 0 / 0 | 0 / 0 | 0 / 0 | **0 / 0** |
| dock 预留 左 / 右 | 62 / 62 | 62 / 62 | 62 / 62 | **105 / 105** |

- 病灶 proven：改前横屏与竖屏逐值相同——整簇不消费 inset，
  横屏 fab/面板压在挖孔区内（59 − 16 = 43px）。
- 修复 proven：改后横屏 fab 59/59、面板 59、对齐差恒 0、
  dock 105（= 59 + 46，派生同步）。
- 竖屏零回归 proven：改前 = 改后逐值相同（inset 0 时
  max/calc 恒等于原写死值）。PROBE PASS。

## 4. 断言（verify_rustweb §32）与负对照

编号：本树（基线 9ab0f2b）末节为 §23；§24/§25 已被在飞的
批五/玻璃/设置与浮动面线占用，故取 **§32**（0.9.70 组版合并时按合并序顺延，原 §26）；合并时若再撞号
按合并序顺延（节头注释已注明预案）。

§32 锁四件事（python 作用域提取、先剥注释）：

1. 变量对在 tokens.css 恰一定义、值恒
   `max(16px, env(safe-area-inset-*))`，其余三样式文件零定义；
2. 三类消费方声明全走变量派生（dock 为 calc(变量 + 46px)）；
3. 簇内四规则块 left/right 写死数值零残留；
4. 消费计数：left 变量恰两处、right 变量恰三处。

负对照（/tmp 变异副本实跑断言本体，未变异绿）：

| 变异 | 结果 |
|---|---|
| fab.right 回 `right: 16px`（连带面板同串） | 恰红（消费形态 + 残留 + 计数） |
| 面板共享规则 right 回 16px（定点） | 恰红该面 |
| dock left 回 62px | 恰红该项 |
| fab.left 回 16px | 恰红该项 |
| 变量值漂移（去 max 下限） | 恰红该项 |
| editor.css 内二次定义变量 | 恰红该项 |

本机 verify 对账：改前 151 ✓ / 14 ✗ → 改后 **152 ✓ / 14 ✗**，
红集逐字同基线（全为 dist 未构建类），新增 §32 一 ✓（原 §26，组版改号），
棘轮零增量。行为零改动：diff 仅四处横向声明与注释，
菜单/导出面板显隐、胶囊形态、标题坞行为未动。

## 5. 留账

- 真机格（WebKit 终判）：部署后 iPhone 横屏开编辑页目检
  ——左右 fab 不入挖孔区、••• 菜单与导出面板右缘与右 fab
  对齐、标题坞居中；Chromium 口径 ≠ WebKit 终判。
- 本支随下一批 Web 合并部署（总成线 0.9.69 批次不含本支）。
- tree /data 磁盘 94.4% 告警为环境存量（探针在 /tmp 跑、
  不受影响），仅登记。
