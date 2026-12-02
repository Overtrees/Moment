# 上帝文件拆分 B15 落地记录（refactor_home_split）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


分支 `refactor/godfile-split-b15`，基线 main `418daec`（0.9.75 收口）。
对象：段 30–36 首页冻结区整段迁出至新文件 `MomentHome.swift`，
纯搬移、零行为变更。总图与批序见 `docs/archive/godfile-split/plan_godfile_split.md`
四之十七。

注记（路径）：任务指定 worktree 路径 `~/workspace/Moment-godfile-b15`
在落码时已被图标批 worktree 占用（分支 `refactor/icons-single-source`
@ef30def，未动），故本批 worktree 改置 `~/workspace/Moment-godfile-b15home`，
分支名按指定为 `refactor/godfile-split-b15`（该分支已预建于 418daec）。

## 一、段图（基线 418daec，MomentApp.swift 5,425 行，落刀前复核）

| 段 | 内容 | 基线行 | 行数 |
|----|------|--------|------|
| 30 | MemoItem 首页派生扩展（节注释头 818 起） | 818–1710 | 893 |
| 31 | DinoView | 1711–1787 | 77 |
| 32 | AvatarHolder + AvatarView | 1788–1876 | 89 |
| 33 | Notification.Name 扩展（头像） | 1877–1916 | 40 |
| 35 | HomeScrollProbe / HomeHeaderMath / ScrollOffsetSanitizer | 1917–2234 | 318 |
| 36 | ListView（首页） | 2235–4519 | 2,285 |
| 合计 | | 818–4519 | 3,702 |

- 段界复核更正：任务口径作「819 行 `extension MemoItem {` 起」——818 行
  为该段节注释头（「首页派生」节），按历批惯例（段含节注释头）段起
  点定 818；段止 4519（ListView 闭合），4520 为接缝空行、4521 起
  `@main` 段 44 不动。段前邻 = ShareSheet（789–818 区，B9 定判留置，
  不在本批）+ DragPressEngine 墓碑注释。
- 段哈希：`47521730e1c6c78bb7bfe7126d738bb91e5f5d2a07c8c894c90a0e8b89e64680`
  （818–4519，3,702 行）。

## 二、恒等对账

- 新文件 `MomentHome.swift` 3,713 行 = 文件头 11 行（沿革注释 +
  import Foundation/SwiftUI/UIKit；段内框架符号直用仅此三面，
  WebKit/PhotosUI/AVKit/UniformTypeIdentifiers 等段内实测 0）+
  段原文 3,702 行；新文件第 12 行起尾段 sha256 与段哈希逐值恒等。
- `MomentApp.swift` 5,425 → 1,722 行，git diff 纯删 3,703 行
  （段 3,702 + 接缝空行 1）、零新增；接缝 = Drag 墓碑注释 + 空行 +
  `@main`。
- 构建登记：build-app2.sh 纯增 111 行——全 55 主遍次级输入各加
  MomentHome.swift 一行 + 自有 primary 遍（home.o）+ 主链接行加
  home.o；56 主遍输入集逐遍复算全一致（目录 56 文件 − widget 自持）。
- app 目录 .swift 计数：55 → 56（本批 +1）。

## 三、耦合普查

- verify 中该段符号提及面为全文件最广之一：`$SRC` 取段点中涉本段
  者 27 处（LV13/LV/CAP30/GH30/GRIDH30/AV30/ACT30/EMP30/HSP30/GHX30/
  SHS30/HSPX30/HH57/NC57/BN57/NT57/GS57/GP57/AB57/PFSEG_HOME/CV65/
  GH65/SI65/UNDOSEG 等）；壳面机械扫掠（旧 verify 全部 `$SRC` 模式
  297 条）计数下降逐一对账，终轮扫掠「旧 $SRC 计数 ≠ 新 $SRC +
  $HOMEF 计数」者 0 条——段内每一模式皆被新文件计数恰好承接。
- 段内顶层声明：extension MemoItem / DinoView / AvatarHolder /
  AvatarView / extension Notification.Name / HomeScrollProbe /
  HomeHeaderMath / ScrollOffsetSanitizer / ListView，全仓各恰定义一次。

## 四、桥面普查（B12 先例口径）

- 桥三文件（MomentBridgeUITest/Tools/Scenarios 等）对本段符号的
  引用实测仅 2 处：MomentBridgeUITest 直读 `HomeHeaderMath.compactP(`
  （编译期成员引用）、MomentBridgeSettings 一处注释提及 ListView。
- 桥全文件零 `MomentApp.swift` 文件名引用、无段位置假设 → 桥文件
  不动、无停点。

## 五、派生文本面普查

- MomentIcons.swift 判外注释「DinoView 自持于 MomentApp.swift 首页族」
  随迁改指 MomentHome.swift（唯一一处位置文本面）。
- 其余文件对 MomentApp.swift 的提及皆为各拆分批文件头沿革注释
  （历史出处、非位置假设），不动；Diag/场景文本无本段行号引用。

## 六、断言改指账（verify_ios.sh，新文件变量 HOMEF）

- 计数锁 55→56：条件位 32 处（B16-23/E47-8/X50-7/SB-2/PD71-4/
  PD72-3/TM85-4/CS88/GS93-2/TS95 python/GS96–GS113 各 -2/3），
  带当前基数 ok 串 24 行同步；CS88 沿革链续 B15 句；历史沿革数字
  （E47-8「35」、X50-7「各 37」）不动。
- 取段改指 $HOMEF：上列 27 处取段（含 LV/LV13/PFSEG_HOME/EMP30
  尾锚 @main 改判抽至 $HOMEF 文件尾）；IB 两处（R21-6/S23-7 共用
  定义）尾锚由 extension MemoItem 改判后继 struct ShareSheet
  （段 8 留 $SRC、锁内容不变）。
- has 直查改指 $HOMEF：41 腿（H1/H2/小差 6/9/11/12/7/10、J1-8、
  T15-1/T15-6 listpass、T17-10、R19-11、HR69 系列、GS113-2
  DinoView 腿等，机械判据 = $SRC 计数归零且 $HOMEF 承接）。
- 计数改指/合计改判（同行算术和式、总量不变）：R13-7 skip 合计
  增 $HOMEF 项；R31-2 panel 合计增 $HOMEF + 清零腿扩；R31-3 pill
  合计增 $HOMEF、controlS 腿改指；R31-5 CornerRect 合计增
  $HOMEF；R31-8 Capsule/Circle 合计增 $HOMEF；DM45-2 onAccent
  合计增 $HOMEF；SB-19 inputChanged 合计增 SBAPP2H（$HOMEF 去注
  释面）、noteHomeScrolled 两腿改自 SBAPP2H；IPAD39-6 toast 合
  计 $SRC 项换 $HOMEF 项；DT36-8/9、F30-19/20、HM65-2、SB-9、
  HG57-1、MD64-3 头像残留腿、PD71-3、HR69-1/4/5/7、H3 计数、
  F30-10 置焦计数等逐项改指 $HOMEF。
- python 普查改指/扩面：I3 块（MemoItem/ListView 两段改自
  $HOMEF、增第四入参）；R13-17 配对扫描增 $HOMEF 第四入参
  （weatherRefresh skip 行随迁）；R19-15b 消费普查入参改
  $HOMEF；F30-2 点名集入参改 $HOMEF；F30-24 常数入参改
  $HOMEF；F30-25 入参改 $HOMEF + ListView 段尾改判文件尾；
  HM65-5 入参改 $HOMEF；GA77-4 首页图区计数面改读 $HOMEF；
  SK89 普查源增 $HOMEF（glassFace 调用点随迁）；BF87 普查源
  增 $HOMEF；HB91 普查源改 $HOMEF；FW94 searchCapsule 段改读
  MomentHome.swift 文本；DT46-6 观察点普查增 $HOMEF（ListView
  fontHub 观察点随迁、名集不变）；DT46-7 普查增 $HOMEF 为第
  18 入参、want_tot 尾加 0（段内 ScaledMetric(relativeTo 实测
  0、ListView scaledSize 派生 14 与 fontHub 观察 1 经全文件
  普查自动归名、守恒）。
- $CODE 派生面扩为六文件拼接（+$HOMEF；段内禁区消费模式实测
  恒 0）；T17-6 置位计数改判 $SRC+$HOMEF 去注释合计恒 1
  （[13] 处 $CODE 重定义为 $SRC-only 的既有口径下，置位点随
  ListView 迁出须双文件计）。
- WDOGSEG 订正：看门狗浮条本体在 @main 段（留 $SRC），首轮改
  指误伤后已改回 $SRC（UNDOSEG 在 ListView 内、改指 $HOMEF
  不变）——扫掠与全跑双证。
- I5 CJK 门：FUNC_SPANS 全文件口径下段内函数随迁自动归类，
  实跑绿（见双跑）；I3 块白名单口径不变。
- 新组 [116] GS116：-1 首页族迁出单点 + 原文件零残留（八锚
  $SRC 恒 0 / $HOMEF 恒 1）、-2 构建接线（56 遍 + home.o ×2 +
  primary 在位）；ALL PASS 清单同步增 [116]（[114]/[115] 已被
  IF114/BR115 占用，顺延取 116）。

## 七、负对照（落码后文件副本突变、还原 sha256 恒等，禁 git checkout）

1. `struct ListView: View {}` 桩回植 MomentApp.swift → GS116-1
   恰红（844 ✓），余红集不变；还原后 sha256 恒等。
2. 摘除 build-app2.sh 一遍 MomentHome.swift 次级登记（56→55）
   → GS116-2 + DT46-6 恰红（843 ✓）；还原后 sha256 恒等。

## 八、双跑对账

- 基线（独立 worktree @418daec，同置 ~/workspace 下、无产物环境）：
  843 ✓ / 6 ✗（ipa/Assets.car/开屏向量 ×2/语言包/SG49-4 产物缺失
  类环境红）。
- 本批终跑：845 ✓ / 6 ✗；红集与基线逐字一致；绿差集恰 = 计数锁
  ok 串改判（55→56）+ GS116 新组 2 绿，源码面零新红。
- 棘轮两侧同值 CNT=406 / FLOOR=34 / PRES=1408，不抬帽。
- swiftc -parse 全 56 文件全过；Swift 真编译归组版 smoke（历批
  同口径）。

## 九、待合流对账项（重要）

- **待合流**：0.9.76 组版线正在合流六分支（其中搜索字重线动过
  本段内的 searchCapsule 字面）。本批只落码 + 自验，不合流、
  不推送、不出包；组版尖落 main 后 rebase，段恒等以新基线
  （搜索字重改后文本）为准重跑（段哈希、改指账、双跑对账按新
  基线复核）。
- **计数对账**：0.9.76 组版另有 +1 文件在飞；合流 rebase 时 app
  目录 .swift 实数若为 57，计数锁（55→56 本批口径）与 GS116-2
  遍数须以新尖实数再对齐。
