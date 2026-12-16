# 0.9.121 发布报告

> 状态：证据层历史记录（发布账）· 适用端· 最近核对 2026-12-05

## 一、内容

单线合流：fix/run-decor-carrier-20261205 @ afb6520e（代码层故障清单 F-1..F-5、核心操作普查 19 项、补丁层普查 P-1..P-13、呈现单点 presentFromModel、片段工厂契约修通、快照片段直绘+墨量断言、enter_split 新景、断言 [250]/[249] 改判）。版本 0.9.121 / build 148。

## 二、验证账

- 合流门：MERGE GATE PASS（head 7aaff055；首轮仅红 DOCS 索引计数、重生成后过）。
- tree 冒烟四阶（Moment-108 @ 7aaff055）：**SMOKE ALL GREEN ✗0**。首轮 [1/4] 唯一红 = moment-storage 炸弹测（开跑时 /data 仅余 1.1G、环境因）；清盘后单跑同测 PASS（58.39s）、整趟重跑全绿——磁盘环境因定性（119/120/121 三度同型）。
- ipa：15,076,775 B，md5 ac4ad5ab3420691163255de89ca6491e，双侧一致；交付 ~/workspace/your_files/Moment-0.9.121.ipa。
- MD 双态落码已于发布同日收口（feat/editor-md-dual-state-20261205 @ 370ee693），归 0.9.122。

## 三、装机判读（发布硬门，逐项消费）

- 桥景四景实跑全步：enter_split（新立）/ slash_menu_flow / editor_selection_crossline / hashtag_pill_roundtrip。
- export_probe 112 项（红集应仅旧账四项 PDF 阶段二）。
- Diag 对账：EDIT hashtag pilldraw 计数 >0（胶囊真绘制）、EDIT todo present 整串重建记行、EDIT drag snap ink 墨量达标 ok=1、presentFromModel miss/deferred 非事件记行零出现。
- 用户真手指：普通段落回车换行、待办点勾即时灰+删除线、拾起浮层实文、输 #标签成胶囊。
- MD 双态模型不在本版（设计账已过主线审、落码随 0.9.122）。
