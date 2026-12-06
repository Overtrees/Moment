# 0.9.124 发布报告（0.9.123 编辑页闪退热修）

> 状态：证据层历史记录（发布账）· 适用端 iOS · 最近核对 2026-12-06

## 一、故障与定因

- 装机实报（2026-12-06 10:14）：0.9.123 点开任意备忘进编辑页直接闪退。
- Diag 定性：崩溃会话（s1002）首页全正常，用户点开昨日组一篇后记行止步于 `APP row expand tap`；下一会话看门狗行「上次会话未正常收尾（停在：场景·编辑页）」——死于编辑页构造期、零 EDIT 记行。
- 代码层 proven：0.9.123 件 4 待办锚新量测 `computeSegmentFrames`（MomentEditorRunLayout.swift）对每段首行做 `tv.textStorage.attribute(.font, at: s, effectiveRange: nil)` 无守卫读。备忘尾随空行片段的起点偏移 s == 存储长度；`runMap.locate(s)` 钳制后回末段（非 nil）不拦截；`attribute(at: 长度)` 抛 NSRangeException 必崩。凡正文以空段/换行收尾的备忘（常态）点开即死。
- 同类扫描：123 变更面全部 `.attribute(`/`substring(with:`/NSRange 读逐处核——Inline 交集读（length>0 才读）、Hashtag scope 自有范围并集，皆界内；无守卫末尾偏移读仅此一处。

## 二、修复

- `MomentEditorRunLayout.swift`：字体读加长度守卫 `s < tv.textStorage.length`，越界走既有回落链（视图字体）——量测语义不变（末尾空行段首行字体本即回落字体口径）。
- 新锁 [258] CR258-1：守卫在位 + 该文件 `.attribute(` 恰一处（负对照防再引入无守卫读），入静态段随门禁同跑。
- 版本 0.9.123 → 0.9.124、build 150 → 151（MomentSettings.swift + build-app2.d/10-tail.sh）。

## 三、验证账

- 合流门：见本线收口笔（verify_ios_merge_gate.sh）。
- 冒烟：tree 四阶（cargo test / FFI / 构建 / verify_ios.sh 全量），结果回填本节。
- 装机判读（交付后）：点开任意备忘（含尾随空段者）不崩、编辑页正常；桥景五件（md_dual_state step 8 定谳 / md_dual_state_cycles 首跑 / hashtag 改判期望 / enter_split step 5 改判步 / export_probe 127 项）+ Diag 对账（EDIT md route、EDIT run todo anchor 三值、DRAG converge kb-suppress）随本版一并消费——0.9.123 未跑的装机硬门顺延至此。
