# 斜杠 20 项+卡片多设备适配（任务22 Web路，2026-12-09）

> 状态：证据层历史记录 · 适用端 Web · 最近核对 2026-12-09 ·
> 基线 ae1a3b11 · 分支 fix/slash-multidevice-web（d6a8845b，未合 main）
> 结论状态：历史证据

## 覆盖与实测

新探针 `tests/probe_slash_multidevice.mjs`（l1_manifest nightly、L2、
live=true）：393 真按键构造斜杠 20 项混排样本（长中文/62 字长英文
单词/长 URL/多行）+ 卡片夹具（图文卡/图文行/链接卡/链接错误卡/
音乐卡/画廊/附件，只验呈现入栏、判定与编辑冻结），同页 resize 扫
flow 11 档（344/360/393/768/820/884/1024/1280/1440/1920/2560）+
独立双栏 8 档（768–2560，菜单开关真点击切换）。每档量测：页面
横溢、逐元素越栏、块级 scrollWidth 溢出（pre/math/table 内滚设计
面只验本体入栏）、块间重叠、双栏等宽、待办几何（圆 22/槽 44/
文起点 62）、编辑框 fit-content（短标题收缩/待办整宽/标题编辑与
渲染字号一致）、斜杠面板入视口与行无横溢、20 项+7 卡在场入栏。

实测（本机 WebKit、本地 dist wasm f535b36dc7）：19 档 854 断言
ALL PASS、零 pageerror。栏宽账：flow 双栏 768→354/354、
820→380、884→412、1024→480、1280→604、1440→681、
1920/2560→678（正文宽封顶 1408）；独立双栏 768→368/368（内容
352）、1024→496、1440/1920/2560→704（内容 659 封顶）；单栏
344→312、360→328、393→361。docSW 逐档 == 视口宽，minGap=0。
标题 h1 字号：单栏/1280+ 为 28px、768–884 双栏 23px、1024 为
24.576px，编辑态与渲染态逐档一致（ae1a3b11 阶段修复）。

定向回归：`probe_slash_e2e` 206 断言 ALL PASS；
`scripts/verify_rustweb.sh` 218 项 ALL PASS（含新增 mdCaretLine
剥锚静态锁）。`probe_twocol_flow_span` 26 过 3 红（F8 点右栏末块
下方空白焦点落新建尾随段而非 p9，连带 F6b/F6c 切分复原与 layout
名单含新段；两跑同形）。该探针夹具无公式、点击面为 canvas 落焦，
与本批改动面（mdsrc 回车路由、math-inline 呈现）无交集；是否
ae1a3b11 前既有未在本线复核（未回退构建对照），交主线定性。

## 缺陷一：行内公式回车破对、不渲染（长短式同病）

复现：斜杠 formula 插入 `$$` 骨架、光标居两 `$` 间打字
（短式 `E=mc^2` 与长式 `E=mc^2+alpha+…+kappa` 同样）→ 回车续行
→ 空行提交，渲染为字面文本 `$E=…` 换行 `$`，无 `.math-inline`。
core 侧分类/切分/MathML 渲染对同一源码全通（独立小工具实证），
故障在桥提交链。

定因（proven）：空骨架光标锚为零宽空格节点（caretAnchorAfterSkel，
77fdb804 标题光标根治引入），打字后光标停闭合 `$` 前、与之隔
零宽锚。`mdTextUpto` 偏移剥除零宽锚，但 `mdCaretLine` 行文本
取 innerText 未剥——光标后后缀实为 `\u200b$`，公式续行「紧贴
闭合标记先跨过」判定 `suffix==='$'` 永不命中，续行 `<br>` 把
闭合 `$` 劈到下一行，行内公式同行闭合规则下整对破裂转纯文本。
Diag 实证：回车路由 newline 后 kind 由 formula 变 none。

根治（机制整替、非消费方补丁）：`mdCaretLine` 行文本同剥零宽锚，
与 offInLine 统一源码坐标系（全部 5 个消费方同受益）；跨标记
步进不写死步数，以源码偏移达标记之后为目标步进（character 步
是否吞锚随引擎而异，上限 8 防环）。verify_rustweb 新增静态锁
token；行为锁为本探针逐档 formula 在场入栏 + slash_e2e formula
全链。修复后长/短式最小复现均渲染 `.math-inline`，Diag 回车
第二拍 kind=formula 空行提交。

## 缺陷二：长行内公式撑爆窄屏/双栏（缺陷一修复后暴露）

公式恢复渲染后，长式 MathML 宽 556px（WebKit）/559px（Chromium）
单行不折（MathML 不在运算符处折行、overflow-wrap:anywhere 无效，
双引擎对照实证），344–1024 各档页面横溢/越栏。根治：
`.math-inline` 改 inline-block + max-width:100% + overflow-x:auto
内滚入栏，与 `.math-block` 同为内滚设计面；line-height:1 +
padding:2px 0 使段高与随文形态逐值一致（312 栏宽对照：长式段高
84==84、短式 28==28，双引擎同值；vertical-align:middle，baseline
形态段高 +8 已排除）。探针内滚排除面同步纳入 `.math-inline`
（只验本体入栏，与 pre/math-block/table 同口径）。

## 768 段落 scrollWidth +2.2/+4.2px 定性：行尾空格悬挂，非裁字

flow 768 栏宽 354 段落 sw=356、独立 768 内容宽 352 sw=356。
逐字量测：超宽行 = 22 个汉字恰 352px + 行尾空格 4.2px
（pre-wrap 下 WebKit 计入 scrollWidth、Chromium 不计，Chromium
同文 maxRect 恰 354、sw==cw）。末字右缘在栏内，无字形裁切；
越界部分仅不可见行尾空格。word-break 对照（WebKit 354 栏）：
anywhere 与 break-word 逐值相同（maxRect 356.2）；break-all 同
356.2 且英文长词/URL 折行点变差；keep-all maxRect 352.8 但中文
行变参差（99/352/244.2，汉字串成块折行）美学更差。不改 CSS；
探针 scrollOut 改判非空白字形越界（逐字量右缘），行尾空格悬挂
不判红，字形真越界仍判红（负对照面保留）。

## 附带观察（只登记）

行内长 URL 打字丢字重排：构造账中 strikethrough 项 URL 落字为
`https:/eample…`（丢字+重排），与任务19 软换行重涂同族嫌疑；
本线未定因，登记待专项。独立双栏开关点击曾因菜单重渲节点
detach 超时一次，探针已加真点击重试（断言未放宽）。

## 遗留

- twocol_flow_span F8/F6b/F6c 3 红交主线定性（见上）。
- 真机终判未做：多设备形态以桌面 WebKit resize 量测为准，
  折叠屏/平板真机与 iOS Safari 终判待用户装机判读。
- 满宽/自适配评估归任务21，本报告栏宽账供其复用。
