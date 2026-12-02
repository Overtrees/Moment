# B16 段 8 图像视图族拆分落地报告（refactor_imageviews_split）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


分支 `refactor/godfile-split-b16`，基线 main `418daec`（0.9.75 收口）。
对象：`rust/apps/ios/app/MomentApp.swift` 段 8 图像视图族整段迁出至
新文件 `MomentImageViews.swift`。纯搬移、零行为变更。本批只落码 +
自验，不合流、不推送、不出包（待合流状态见末节）。

## 一、段图

段界（基线 418daec，MomentApp.swift 5,425 行；落刀前自行复核与
主线普查逐值一致）：

- 段本体 = 第 68–787 行（720 行），起于 ZoomableImageView 文档注释
  起首、终于 MultiPhotoPicker 闭合；第 788 行为接缝空行、第 789 行
  为 ShareSheet（B9 定判留置，不在本批范围）。段前段 1（1–67 文件
  头 + Clock）不动。
- 段内地标（基线行号）：ZoomableImageView 74、FaceOwnerBox 271、
  ItemImageView 275、ImageBlockView 488、pickerFileName 660、
  PhotoPicker 675、MultiPhotoPicker 743。顶层声明恰 7 个。
- 段哈希（68–787）：sha256
  `84e49f405ba97eff7c276ba5fe798322952793f69d5778e54c14c379c5450705`。

## 二、段耦合普查

- verify_ios.sh 中该段符号提及：ZoomableImageView 2、FaceOwnerBox 2、
  ItemImageView 21、ImageBlockView 15、PhotoPicker 3、pickerFileName 0、
  MultiPhotoPicker 0。
- 全部从 $SRC 取段点（逐点列账）：IB ×2（R21-6 / S23-7，尾锚原为
  extension MemoItem）、SBZOOM（SB-14）、IXITEM / IXBLOCK（IX83-4/5）、
  TPSEG_IMG（TP70-2）。
- $SRC 直查/计数落段点：SVG42-5（fit 基准式）、K22-2（缩放上限式）、
  K22-13（旋转复位三件）、M33-5 两腿（loadFileRepresentation /
  UTType.movie.identifier，段内各恰 2、全文件仅此）、IPAD39-7
  PHPicker 计数（恰 2、全在段内）、IMG55-3（块钩段内各 1 + 瓦面
  双钩 onChange fileId/urlString 各 1）、MD64-3（AnimImageView(
  段内 2）、MD64-4（带桶 maxPixel 段内 6 = Item 3 + 图块 3）、
  SB-14 imagePoint 腿、SB-19 inputChanged（段内去注释 5）、
  IX83-4 swapID 定义计数（段内恰 2）。
- python 普查源落段点：TM85（ImageBlockView 段归属 + 全文
  imageFaceHit 合计）、SK89（body ItemImageView / ImageBlockView）、
  DV90（body ItemImageView）、BF87A（anchorScope 声明/组合 +
  ItemImageView( 调用合计）、SF84B（"viaCache" 键段内 2）、
  IF114（整组普查本体在段内）。
- 派生文本面：$CODE（五文件去注释拼接）——段内全部消费模式实测
  含量恒 0（Section/@State 宏/PhotosPicker/VideoPlayer/frame366/
  Color(red:/linkBlueUI/launchMark( 等逐项为 0；段内 PhotosPicker
  与 @State 字面仅在注释行、去注释后为 0），扩面零计数影响；
  SBAPP2（$SRC 去注释面）由 SB-19 合计式处置（见改指账）。
- 文件名限定分类面：I5 CJK 门——段内 CJK 字面量仅注释文本、无
  文件名限定豁免命中（AUTONYMS/平台名/timing/failNote/kw/此刻
  备份_ 六面段内实测零命中），FUNC_SPANS 全文件口径自动归类，
  实跑绿（见双跑对账）。
- DT46-7：段内 @ScaledMetric 恰 1（ImageBlockView，relativeTo:
  .subheadline）、scaledSize/fontHub 皆 0——want_tot 须随迁守恒。
- DT46-6：段内 fontHub 观察点 0，观察点名集不变；新文件经目录
  派生集合对账自动在册。

## 三、恒等对账

- 新文件 MomentImageViews.swift 732 行 = 文件头 12 行（沿革注释 +
  import Foundation/SwiftUI/UIKit/PhotosUI/UniformTypeIdentifiers）
  + 段原文 720 行；尾段（第 13 行起）sha256 与段哈希逐值恒等。
- MomentApp.swift 5,425 → 4,704 行，git diff 纯删 721 行（段 720 +
  接缝空行 1）、零新增；接缝 = Clock 闭合 + 空行 + ShareSheet。
- 迁出符号全仓恰定义一次；消费面引用（MomentApp 内 ItemImageView
  调用 2 点 + 他文件同模块引用）不断裂（同模块编译、无 import）。

## 四、桥面普查

- 桥文件对本段符号提及：MomentBridgeUITest 仅 1 处注释提及
  ImageBlockView（LiftFrame 挂点同值注释），Tools / Scenarios /
  其余桥文件皆 0——全为编译期/注释面，零类型/成员直读。
- 桥全文件零 `MomentApp.swift` 文件名引用、无段位置假设 → 桥
  文件不动、无停点。
- **image.item 注册面专列**：ItemImageView 的 FaceOwnerBox / IF
  注册表构造面（0.9.75 红格一根治面）整段随迁、文本一字不动
  （段哈希恒等即证据）；其专锁 [114] IF114 的普查本体改读
  $IMGV（计数口径逐值不变：构造恰一、registerFace 出现 4、
  unregisterFace 出现 2、Diag 行各恰一），双跑绿。BF87-1 键
  空间锁（anchorScope 声明/域组合/调用点 5/带域 4）普查源扩
  $IMGV 拼接、计数期望不变，双跑绿。

## 五、构建登记

- build-app2.sh 纯增 110 行、零删改：全 55 主遍次级输入各加
  MomentImageViews.swift 一行 + 自有 primary 遍（imgviews.o，
  置 icons primary 遍之后）+ 主链接行加 imgviews.o；各文件提及
  数齐 56。
- DT46-6 同口径本地复算：56 主遍输入集全 == 目录派生期望集 E
  （56 文件 + moment_ffi.swift），widget 两遍以输入集判别未动。
- 计数锁：基线 55 个 .swift → 本批 56（+1 恰为新文件）。

## 六、verify 改指账（锁内容逐字不变、逐处注沿革）

新文件变量 IMGV（定义块置 ICONS 之后，落码前普查与全部文件
变量/取段变量无同名）。

- 计数锁 55→56：grep -c 条件位 30 处 + TS95 python `!= 55` 与
  消息 + ok 串「55 遍」25 处；CS88 ok 串沿革链续「拆分 B16 增
  imgviews 遍 55→56」、B16-23 后置注释续 B16 句；E47-8「35」、
  X50-7「各 37」等历史沿革数字与各 GS 组创建时基数注释照前批
  先例不动。
- 取段改指 $SRC → $IMGV：IB ×2（尾锚由 extension MemoItem 改判
  段内后继 pickerFileName，段本体口径不变）、SBZOOM、IXITEM、
  IXBLOCK、TPSEG_IMG（段界锚不变）。
- 直查改指 $IMGV：SVG42-5、K22-2、K22-13 三腿、M33-5 两腿、
  IPAD39-7 PHPicker 腿、IMG55-3 瓦面双钩两腿、SB-14
  StatusBarPixel.imagePoint 腿、IX83-4 swapID 定义计数。
- 合计改判（同行算术和式、不增棘轮存量）：IMG55-3 块钩四文件
  合计恒 3；MD64-3 AnimImageView( 消费四文件合计恒 5；MD64-4
  带桶四文件合计恒 10；SB-19 inputChanged 三文件去注释合计
  恒 8（$IMGV 项以同式 grep -v 管道计）。
- python 普查源扩：TM85 / SK89 / DV90 / BF87A / SF84B 拼接
  +$IMGV（段归属与计数期望不变）；IF114 普查改读 $IMGV；
  DT46-7 argv 增 $IMGV（17→18 文件、切片 [1:18]→[1:19]、
  want_tot 首项 1→0、尾加 1——$SRC 的 @ScaledMetric 恰 1 本
  就在段内、随段守恒，want_sm 的 ImageBlockView 恰 1 由新文
  件计入、总量不变）。
- $CODE 派生面扩为六文件拼接（+$IMGV），段内消费模式含量恒
  0、禁区牙口不变。
- 判外注记（机械扫掠计数下降而锁语义在段外、has 恒立）：
  .frame(maxWidth: .infinity)（FIELDSEG 锁在 TitleTextField）、
  ?? "none"（BR115 锁在桥场景文件）、preferredFilenameExtension
  （MD64-5 锁读 $VIDEO）、showsHorizontalScrollIndicator
  （锁读 $MDVIEWS）、EDT-63（登记在覆盖文档）、DiagLog 提及
  （段内 2 处皆调用点、$DIAG 定义锁不动）、Icons.* 4 点
  （GS113 普查为目录 glob、随文件自动入册）。
- 新断言组 [116] GS116：-1 图像视图族迁出单点 + 原文件零残留
  （七锚 $SRC 恒 0 / $IMGV 恒 1）、-2 构建接线（56 遍 +
  imgviews.o ×2 + primary 在位）；ALL PASS 清单同步增 [116]。

## 七、负对照（落码前文件副本回植、禁 git checkout）

- 锚回植：`struct ItemImageView` 桩回植 MomentApp.swift →
  GS116-1 恰红（842 ✓；SK89-1 / DV90-2 连带红——其 body 提取
  在拼接源中先遇桩体、属机制耦合，同 B9 先例口径，非锁缺陷）。
- 摘构建登记：摘除一遍 MomentImageViews.swift 次级登记
  （56→55）→ GS116-2 + DT46-6 恰红（843 ✓）。
- 两件还原后 sha256 复验恒等、终跑与首跑逐值一致。

## 八、双跑对账

- 基线（同置新 worktree @418daec，无产物环境）：843 ✓ / 6 ✗。
- 本批终跑（两跑一致）：845 ✓ / 6 ✗；红集逐字一致（6 红皆产
  物缺失类环境红：ipa/Assets.car/开屏向量 ×2/语言包/SG49-4）；
  绿差集恰 = CS88 沿革串续句 + GS116 新组 2 绿（其余绿行差
  仅计数 ok 串 55→56 改判），零新红。
- 棘轮两侧逐字一致 CNT=406 / FLOOR=34 / PRES=1408，不抬帽。
- I5 CJK 门实跑绿（全量 CJK 门 ✓、未归类零）。
- swiftc -parse 两文件（MomentImageViews.swift + MomentApp
  .swift）全过；Swift 真编译归组版 smoke，同前批口径。

## 九、提交链与待合流项

- 提交（分支 refactor/godfile-split-b16）：20d3e46 搬移 →
  fc03f61 构建登记 → ab9b73c 断言改指 → 本笔报告。
- **待合流状态：本批未合流、未推送、未出包。** 组版尖落 main
  后须 rebase 至新基线：段恒等对新基线重跑（段界按符号锚重
  定）、计数锁随实数再对齐——0.9.76 组版另有文件数变动在飞
  （B17 首页族拆分同基线并行，组号 [116] 与计数基数合流时
  按序叠加/再对账，属预期）。
- 证据留存：~/workspace/.scratch/b16（落码前三文件备份、段
  文本、基线/首跑/复跑/负对照/终跑输出、扫掠与登记脚本）。
