# 任务22 iOS 路：斜杠项多设备动态适配验证与根治（2026-12-09）

> 状态：证据层历史记录 · 适用端 iOS · 最近核对 2026-12-09 ·
> 基线 9df0522b · 分支 fix/ios-multidevice-slash（已合 main）
> 结论状态：历史证据

设备（Revyl 模拟器，同一构建复用）：iPhone 18 Pro / iOS 27.0（402×874）、
iPad Pro 13-inch (M4) / iOS 26.2（1032×1376）、iPhone Duo / iOS 27.1
展开（951×669）。样本：长中文/长英文/长 URL/多行混排，覆盖 heading1/2/3、
paragraph、quote、todo、divider、bold、italic、highlight、hashtag、
codeBlock、bulletList、numberList、callout、link、code、strikethrough、
formula、mathBlock + 音乐卡胶囊呈现；斜杠面板（全量/过滤）与大小胶囊位置。

## 缺陷与根治

1. **宽屏双栏下 MD 代码块只显一行**（iPad/Duo 复现，iPhone 单列正常）：
   代码/表格横滚容器纵向可压缩，双栏 HStack 有限高提议下被压至一行、
   余行裁掉不可达。根治：`MomentMdBlockViews` Code/Table 横滚容器加
   `.fixedSize(horizontal: false, vertical: true)` 取内容自然高。
2. **斜杠面板过滤后不收缩**（iPhone/Duo 复现：过滤剩 2 行仍占满
   320/cap 高、大片空白遮内容）：旧 `frame(maxHeight:)` 任 ScrollView
   贪高撑满 cap，且实测高量外层渲染高自我 perpetuate。根治：与菜单面板
   `menuPanelH` 同机制——面板内 VStack 内容高实测回写 `slashPanelH`，
   帧高 = min(内容高, cap)；链接表单同病同治；探针 renderedH 改
   min(contentH, cap) 派生。
3. 静态锁 MD22-1..3 入 `verify_ios.d/11-g200-g217.sh`。

## 矩阵结论

- 三设备逐项文本均正常换行、无截断/溢出/变形；长英文单词断行、
  长 URL 断行、行内公式与混排基线正常；quote/callout 内距、todo
  勾选槽、列表标记间距、divider、mathBlock 居中均正常。
- 宽屏（≥768×600 或 ≥1100）双栏：栏宽约半屏，文本钳 640 仅在
  >~1350 宽生效；单 MD 块整块落一栏、另一栏空（块粒度分界，
  iPad 落左栏、Duo 落右栏），属既有机制非缺陷。
- 斜杠面板宽恒 360、左缘钳 12；胶囊居中贴键盘上，编辑末行时
  浮压末行/音乐胶囊下缘（既有形态）。
- 卡片块仅验呈现：音乐 input 胶囊整宽正常；ready/err/urlPill
  代码层 lineLimit 截断为设计口径，未实机构造（需真实解析元数据）。

## 未验分档

- 真机终判未验（模拟器层级）；Duo 折叠态已于 2026-12-09 补验销项（folded 启动
  单列全项正常，duo_folded_verify_20261209.md）；iPad 横屏未验；
  卡片 ready 态（封面 2.4:1）未实机构造；任务21 Web 矩阵未出
  结论（分支仅探针文件），宽度结论未复用、亦未重复量测 Web。

## 修复复验断点

修复构建 e7253d20 云构建成功（Swift 全量编译过）；设备复验因 Revyl
两设备槽被其他线占用、排队约 10 分钟未获槽，按调度指令先交代码层
结论、取消排队。iPad 代码块多行全显已于 2026-12-09 尾巴2 补跑
销项（流式+独立双栏四行全显，ipad_codeblock_verify_20261209.md）；
iPhone 斜杠过滤面板收缩已于第四合流 iPad 截图实证
（deploy_web_merge4_batch_20261209.md）。
