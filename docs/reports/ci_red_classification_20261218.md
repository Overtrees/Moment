# CI 红分类账（线 AB 第一步）

> 状态：证据层历史记录（分类账）· 适用端 iOS · 最近核对 2026-12-18
> 结论状态：已被 docs/reports/ci_red_rootcause_20261218.md 取代

窗口：2026-12-17 00:00 CST 至 2026-12-18 16:02 CST 取数。ios-simulator 共 380 轮（success 126、failure 160、cancelled 87、进行中 7）；本账逐轮分类取数时已终局的 143 轮 failure（其后新轮次属在跑线，未入本账）。近 60 轮基线：25 绿、19 红、9 取消、7 进行中。

## 结论

143 轮红中真红 45 轮（31.5%）、假红 98 轮（68.5%）。真红构成：产品缺陷 22（景捕获真缺陷，景的价值所在）、编译错 20（产品文件 6、景文件 14）、workflow 脚本错 2、文档门 1。假红机制类：景驱动 26（idb 派发失败/点按时序/目标未就绪）、景量测 25（量测文件未生成、cat 判红、实测帧未取得）、基础设施-取消 10（job 取消而 run 记 failure）、基础设施 9（display port、截图通道、BlobNotFound）、构建产物校验缺失 8（构建步 RC=0 但 .app 缺 bundle ID）、景判读 8（像素/AX 读未落定状态）、探针判读 7（export-probe 判读口径）、环境漂移 3（PEP668 pillow）、等待窗 2（落定窗 25s 小于实测延迟）。

同头分叉 60 轮中 45 轮为假红、15 轮为真红（产品竞态：面板焦点 link-cancel fr=0 与上推落定复检缺口同头时红时绿）——同头分叉不能一律归假红，须带 trace 定向轮定性。

## 非消费方景红与非消费方执行

- 红场景非消费方：特性分支 105 轮红中仅 1 轮（49975275929 selfverify-editor-landscape，PEP668 环境假红）。audit 清单派发已定向（平均 2.4 景/轮），红污染不在 audit 清单。
- 非消费方执行（耗时与红风险敞口）：push 与 dispatch 每轮恒跑核心 8 景。特性分支 push 135 轮核心景槽位 1080 中非消费方 294（27.2%，86 轮含至少 1 个）；dispatch 177 轮核心槽位 1416 中非消费方 408（28.8%）。statusbar-flip 非消费方 86 轮居首。kb-corner2 三景在 98/135 轮 push 触发。
- 单 job 串行累积：核心景+kb 景+audit 景同 job 串行，景步累计超 job 上限与并发取消（87 轮 cancelled）放大等待。

## 假红机制根因（日志证据）

1. 景驱动（26）：`idb tap/swipe/longpress FAILED`、kbTop=0 时点按、景目标首行序变化、重排动画期靶漂移。点按坐标与派发无落定前置。
2. 景量测（25）：`cat: audit-md-<scene>.txt: No such file`——景未写 DONE 或量测文件缺失即整轮红，量测通道无「未生成」与「判红」区分。
3. 取消记红（10）：job 被并发取消/超时取消后 run 结论 failure，无失败步，误读为红。
4. 构建产物（8）：`Failed to get bundle ID` / IXErrorDomain code=13——构建步 RC=0 但 .app 不完整，构建门未校验产物，红推迟到 install 步。
5. 判读未落定（8+7）：dino-coverage dark=0.000、landscape ratio=0.000、export-probe pdf_text missing 文本与后续 PASS 同文——判读采样在落定标记之前或判读口径漂移。
6. 环境（3）：`externally-managed-environment` PEP668，pillow 三种安装写法散写。
7. 等待窗（2）：`落定超时 25s（ready=）`，窗小于 hinge/启动实测延迟；idb 派发停滞实证上界 113s（线 S）远超多处硬编码窗。

## 真红清单（景捕获，须产品线处置）

产品缺陷 22 轮集中在四面：面板焦点 link-cancel fr=0（8 轮，线 S 已根治）、上推段帧/落定复检（4 轮，线 W 已根治）、背景色与 pop 窗（5 轮，线 H/N 已根治）、撤销选区截断（3 轮，线 X C2 已根治）、Duo 展开竖编辑页竖栏钮（1 轮，线 Z 在跑）、linex-b code 面过冲（1 轮，线 S 已根治）。编译错 20 轮为落码期未本地编译即推送（景文件 14 轮居多）。

## 逐轮账

| run | 时间(UTC) | 分支 | 头 | 失败景 | 分类 | 机制 | 定性证据 |
|---|---|---|---|---|---|---|---|
| 49846889437 | 12-16 16:30 | fix/ios-search-rotate-tap | 44009423 | job-cancelled | 假红 | 基础设施-取消 | job 被取消而 run 记 failure（并发取消/超时取消），无失败步 |
| 49854547194 | 12-16 17:05 | merge/1.3.7-187 | 2f2d5c0d | install/core | 假红 | 构建产物校验缺失 | 构建步 RC=0 但 .app 缺 bundle ID，install 判红；构建门未校验产物完整性 |
| 49864994302 | 12-16 17:54 | merge/1.3.7-187 | 9634912e | job-cancelled | 假红 | 基础设施-取消 | job 被取消而 run 记 failure（并发取消/超时取消），无失败步 |
| 49869101805 | 12-16 18:13 | merge/1.3.7-187 | 9634912e | job-cancelled | 假红 | 基础设施-取消 | job 被取消而 run 记 failure（并发取消/超时取消），无失败步 |
| 49881109405 | 12-16 19:10 | merge/1.3.7-187 | 9634912e | install/core | 假红 | 基础设施 | simctl io 无 LCD display port（hinge/截图通道） |
| 49900465903 | 12-16 20:44 | main | 0a4d31bf | install/core | 假红 | 基础设施 | simctl io 无 LCD display port（hinge/截图通道） |
| 49951933767 | 12-17 01:35 | fix/ios-editor-bgcolor | ad22d2a1 | bg-color-hold | 真红-产品 | 产品缺陷 | bgcolor c0 applied FAIL bg=nil 背景色未生效（线 H 缺陷） |
| 49956474623 | 12-17 02:06 | verify/selfbatch-1217 | 28922774 | selfverify-dark | 假红 | 景判读 | selfverify-dark anchor/title-field 判读时序 |
| 49956524947 | 12-17 02:07 | verify/selfbatch-1217 | 28922774 | install/core | 假红 | 基础设施 | simctl io 无 LCD display port（hinge/截图通道） |
| 49958010791 | 12-17 02:17 | fix/ios-editor-bgcolor | 3de1486f | bg-color-hold | 真红-产品 | 产品缺陷 | bgcolor c2 applied FAIL bg=#e8e0d4 色值不符 |
| 49958178852 | 12-17 02:18 | fix/linex-c1 | 67039f4d | install/core | 真红-编译 | 编译错-产品 | MomentEditorHeader.swift:339 linkFieldFocused 不在作用域 |
| 49958184808 | 12-17 02:18 | fix/linex-c1 | 67039f4d | install/core | 假红 | 构建产物校验缺失 | 构建步 RC=0 但 .app 缺 bundle ID，install 判红；构建门未校验产物完整性 |
| 49959494383 | 12-17 02:27 | verify/selfbatch-1217 | bef76e07 | selfverify-dark | 假红 | 景判读 | selfverify-dark anchor/title-field 判读时序 |
| 49959579766 | 12-17 02:28 | verify/selfbatch-1217 | 04b4f4cc | matrix | 假红 | 等待窗 | 落定超时 25s（ready 空），等待窗小于启动/铰链实测延迟 |
| 49960463371 | 12-17 02:34 | fix/linex-c1 | 18fe73ee | linex-c1 | 假红 | 景量测 | 量测文件未生成（景未写 DONE/文件缺失），cat 判红 |
| 49961807088 | 12-17 02:44 | feat/grid-2col | 4d6e93fc | install/core | 假红 | 构建产物校验缺失 | 构建步 RC=0 但 .app 缺 bundle ID，install 判红；构建门未校验产物完整性 |
| 49961832189 | 12-17 02:44 | feat/grid-2col | 4d6e93fc | install/core | 假红 | 构建产物校验缺失 | 构建步 RC=0 但 .app 缺 bundle ID，install 判红；构建门未校验产物完整性 |
| 49962900583 | 12-17 02:52 | fix/linex-c1 | 1bbcc87f | linex-c1 | 真红-产品 | 产品缺陷 | link-cancel fr=0 面板焦点竞态（线 S 定因） |
| 49963308906 | 12-17 02:55 | verify/selfbatch-1217 | a0f9ce86 | selfverify-avatar | 假红 | 景判读 | dino/glass 像素扫描 dark=0.000：判读读错图/未落定采样 |
| 49963344224 | 12-17 02:55 | fix/linex-c2 | 2d5acdcb | linex-c2 | 真红-产品 | 产品缺陷 | plain-undo-sel sel=2+0 orig=0+0 撤销选区截断 |
| 49967634727 | 12-17 03:26 | fix/linex-b | b22559f1 | linex-b | 假红 | 景驱动 | idb 派发失败（tap/swipe/longpress FAILED） |
| 49970025070 | 12-17 03:43 | verify/selfbatch-1217 | 9738bf63 | selfverify-editor-landscape | 假红 | 景驱动 | idb 派发失败（tap/swipe/longpress FAILED） |
| 49970292908 | 12-17 03:45 | fix/linex-c1 | 2c7a5f5a | linex-c1 | 真红-产品 | 产品缺陷 | link-cancel fr=0 |
| 49970425297 | 12-17 03:46 | fix/linex-c2 | 01ffc4fe | linex-c2 | 真红-产品 | 产品缺陷 | card-undo-sel sel 不符 |
| 49971647997 | 12-17 03:56 | fix/linex-b | 2dacc13b | linex-b | 假红 | 景量测 | 量测文件缺失 |
| 49974299691 | 12-17 04:16 | fix/linex-c1 | 91a4c6a5 | linex-c1 | 真红-产品 | 产品缺陷 | link-cancel fr=0 |
| 49975275929 | 12-17 04:23 | verify/selfbatch-1217 | a9dce19f | selfverify-editor-landscape | 假红 | 环境漂移 | PEP668 pillow 安装被拒（runner 环境） |
| 49976627708 | 12-17 04:33 | fix/linex-b | 02849bc7 | linex-b | 真红-产品 | 产品缺陷 | linexb code 面 caret 过冲（线 S 定因） |
| 49976795319 | 12-17 04:34 | fix/linex-c2 | 1106bb6d | linex-c2 | 真红-产品 | 产品缺陷 | list-undo items 未恢复 |
| 49978782645 | 12-17 04:50 | fix/linex-tails | 3c2344cf | linex-b | 假红 | 景量测 | 量测文件缺失 |
| 49979514672 | 12-17 04:55 | merge/1.3.8 | 7b07b348 | install/core | 假红 | 构建产物校验缺失 | 构建步 RC=0 但 .app 缺 bundle ID，install 判红；构建门未校验产物完整性 |
| 49980288293 | 12-17 05:01 | verify/selfbatch-1217 | 5b0deb37 | selfverify-editor-landscape | 假红 | 环境漂移 | PEP668 pillow 安装被拒（runner 环境） |
| 49980465626 | 12-17 05:03 | fix/bg-pop-flush | 0cbdbb0b | install/core | 真红-编译 | 编译错-景代码 | 景文件编译错：/Users/runner/work/Moment/Moment/rust/apps/ios/app/MomentSimBgPopFlush.sw |
| 49980476908 | 12-17 05:03 | fix/bg-pop-flush | 0cbdbb0b | install/core | 假红 | 构建产物校验缺失 | 构建步 RC=0 但 .app 缺 bundle ID，install 判红；构建门未校验产物完整性 |
| 49981515062 | 12-17 05:10 | fix/linex-c1 | 6287d87e | linex-c1 | 假红 | 景驱动 | panel-open FAIL：驱动未打开面板 |
| 49982654649 | 12-17 05:18 | fix/linex-b | 5aa3ee62 | install/core | 真红-编译 | 编译错-景代码 | 景文件编译错：/Users/runner/work/Moment/Moment/rust/apps/ios/app/MomentSimLineXB.swift: |
| 49982658583 | 12-17 05:18 | fix/linex-b | 5aa3ee62 | install/core | 真红-编译 | 编译错-景代码 | 景文件编译错：/Users/runner/work/Moment/Moment/rust/apps/ios/app/MomentSimLineXB.swift: |
| 49982749003 | 12-17 05:19 | fix/linex-tails | bf7fccf6 | install/core | 真红-编译 | 编译错-景代码 | 景文件编译错：/Users/runner/work/Moment/Moment/rust/apps/ios/app/MomentSimLineXB.swift: |
| 49985169398 | 12-17 05:37 | verify/ipad-icon-fallback | 7ee5bafa | install/core | 假红 | 基础设施 | simctl io NSPOSIX code=3，截图缺失 sim-ipad-springboard.png |
| 49985429887 | 12-17 05:39 | feat/grid-2col | ff286b19 | install/core | 假红 | 基础设施 | simctl io 无 LCD display port（hinge/截图通道） |
| 49985939848 | 12-17 05:43 | fix/bg-pop-flush | 0cbdbb0b | install/core | 假红 | 构建产物校验缺失 | 构建步 RC=0 但 .app 缺 bundle ID，install 判红；构建门未校验产物完整性 |
| 49987401976 | 12-17 05:54 | merge/1.3.8 | 726dc824 | launch-underlay-top | 假红 | 景驱动 | launch-underlay 前置景失败连带（量测/驱动链） |
| 49988489027 | 12-17 06:02 | verify/ipad-icon-fallback | 9018945c | icon-fallback | 假红 | 景判读 | sharpness 判读量错对象（prod-icon-not-located），后销账生产图标在位 |
| 49990005948 | 12-17 06:12 | fix/bg-pop-flush | 3b564c18 | install/core | 真红-编译 | 编译错-景代码 | 景文件编译错：/Users/runner/work/Moment/Moment/rust/apps/ios/app/MomentSimHomeGrid.swif |
| 49990006324 | 12-17 06:12 | fix/bg-pop-flush | 3b564c18 | install/core | 假红 | 构建产物校验缺失 | 构建步 RC=0 但 .app 缺 bundle ID，install 判红；构建门未校验产物完整性 |
| 49993063357 | 12-17 06:34 | merge/1.3.8 | 2bcc39c6 | bg-color-hold | 假红 | 景量测 | 量测文件缺失 |
| 49993769406 | 12-17 06:39 | verify/ipad-icon-fallback | 460c5707 | icon-fallback | 假红 | 景判读 | sharpness 判读量错对象（prod-icon-not-located），后销账生产图标在位 |
| 49994881617 | 12-17 06:46 | fix/bg-pop-flush | 1f614a8f | bg-pop-flush | 真红-产品 | 产品缺陷 | remove-persisted FAIL stored=#d4e8d0 移除未落盘（pop 窗） |
| 49997748534 | 12-17 07:06 | fix/bg-pop-flush | b6ee3591 | kb-corner2-weather | 假红 | 景量测 | 量测文件未生成（景未写 DONE/文件缺失），cat 判红 |
| 49997760803 | 12-17 07:06 | fix/bg-pop-flush | b6ee3591 | bg-pop-flush | 真红-产品 | 产品缺陷 | BG-POP-FLUSH FAIL 同上 |
| 49998358912 | 12-17 07:10 | merge/1.3.8 | f986b87d | bg-color-hold | 假红 | 景量测 | 量测文件缺失 |
| 50000881629 | 12-17 07:27 | fix/bg-pop-flush | 15e1afac | kb-corner2-weather | 假红 | 景量测 | 量测文件未生成（景未写 DONE/文件缺失），cat 判红 |
| 50000886598 | 12-17 07:27 | fix/bg-pop-flush | 15e1afac | bg-pop-flush | 真红-产品 | 产品缺陷 | remove-persisted FAIL |
| 50001414404 | 12-17 07:31 | feat/grid-2col | 7871a089 | matrix | 假红 | 基础设施 | simctl io 无 LCD display port（hinge/截图通道） |
| 50002836213 | 12-17 07:40 | merge/1.3.8 | ee264592 | bg-color-hold | 假红 | 景量测 | 量测文件缺失 |
| 50004109349 | 12-17 07:49 | fix/web-slash-insert-reveal | 57d3202c | kb-corner2-weather-dark | 假红 | 景量测 | 量测文件未生成（景未写 DONE/文件缺失），cat 判红 |
| 50004880111 | 12-17 07:54 | feat/grid-2col | ae187dfd | matrix | 假红 | 基础设施 | simctl io 无 LCD display port（hinge/截图通道） |
| 50008581530 | 12-17 08:17 | merge/1.3.8 | bbae7e87 | install/core | 真红-流程 | workflow 脚本错 | workflow shell syntax error near elif（景驱动脚本真红） |
| 50008741814 | 12-17 08:18 | fix/web-slash-insert-reveal | f787a22d | kb-slash-insert | 假红 | 景驱动 | kbTop=0 时点按，键盘未落定即驱动（时序） |
| 50011478020 | 12-17 08:34 | merge/1.3.8 | 871c7b8b | install/core | 真红-流程 | workflow 脚本错 | workflow shell syntax error near elif |
| 50011501716 | 12-17 08:34 | merge/1.3.8 | 427aa779 | bg-color-hold | 假红 | 景量测 | 量测文件缺失 |
| 50013013887 | 12-17 08:43 | feat/grid-2col | 148d761d | matrix | 假红 | 基础设施 | simctl io 无 LCD display port（hinge/截图通道） |
| 50013505596 | 12-17 08:46 | fix/web-slash-insert-reveal | 5dbd568b | kb-slash-insert | 假红 | 景驱动 | kbTop=0 时点按，键盘未落定即驱动（时序） |
| 50018082251 | 12-17 09:13 | merge/1.3.8 | 273ebb49 | bg-color-hold | 假红 | 景量测 | 量测文件缺失 |
| 50019251729 | 12-17 09:19 | fix/web-slash-insert-reveal | 91c27aea | kb-slash-insert | 假红 | 景驱动 | kbTop=0 时点按，键盘未落定即驱动（时序） |
| 50024190599 | 12-17 09:47 | merge/1.3.8 | e6a23193 | bg-color-hold | 假红 | 景量测 | 量测文件缺失 |
| 50025295107 | 12-17 09:53 | fix/web-slash-insert-reveal | 12c7a973 | kb-slash-insert | 假红 | 景驱动 | kbTop=0 时点按，键盘未落定即驱动（时序） |
| 50030099753 | 12-17 10:19 | merge/1.3.8 | c2296da7 | bg-color-hold | 假红 | 景量测 | 量测文件缺失 |
| 50037584257 | 12-17 11:01 | merge/1.3.8 | 9006c856 | bg-color-hold | 假红 | 景量测 | 量测文件缺失 |
| 50043618063 | 12-17 11:35 | merge/1.3.8 | 56f25c9b | bg-color-hold | 假红 | 景量测 | 量测文件缺失 |
| 50049829039 | 12-17 12:11 | merge/1.3.8 | af29a820 | kb-corner2-weather | 假红 | 景量测 | 量测文件未生成（景未写 DONE/文件缺失），cat 判红 |
| 50050217749 | 12-17 12:13 | merge/1.3.8 | ef8f9d17 | bg-color-hold | 假红 | 景驱动 | 合流树 BG-COLOR-HOLD：量测缺失/dots 未落定（线 R 三层定性） |
| 50057246846 | 12-17 12:52 | merge/1.3.8 | f0e6741a | job-cancelled | 假红 | 基础设施-取消 | job 被取消而 run 记 failure（并发取消/超时取消），无失败步 |
| 50057418249 | 12-17 12:53 | merge/1.3.8 | f0e6741a | job-cancelled | 假红 | 基础设施-取消 | job 被取消而 run 记 failure（并发取消/超时取消），无失败步 |
| 50057479381 | 12-17 12:53 | merge/1.3.8 | f0e6741a | build | 真红-编译 | 编译错-景代码 | 景文件编译错：/Users/runner/work/Moment/Moment/rust/apps/ios/app/MomentSimNext.swift:98 |
| 50057486140 | 12-17 12:53 | merge/1.3.8 | f0e6741a | build | 真红-编译 | 编译错-景代码 | 景文件编译错：/Users/runner/work/Moment/Moment/rust/apps/ios/app/MomentSimNext.swift:98 |
| 50057493374 | 12-17 12:53 | merge/1.3.8 | f0e6741a | build | 真红-编译 | 编译错-景代码 | 景文件编译错：/Users/runner/work/Moment/Moment/rust/apps/ios/app/MomentSimNext.swift:98 |
| 50057499912 | 12-17 12:53 | merge/1.3.8 | f0e6741a | build | 真红-编译 | 编译错-景代码 | 景文件编译错：/Users/runner/work/Moment/Moment/rust/apps/ios/app/MomentSimNext.swift:98 |
| 50058093872 | 12-17 12:57 | merge/1.3.8 | 5349e238 | linex-c1 | 假红 | 景量测 | 量测文件缺失 |
| 50058100298 | 12-17 12:57 | merge/1.3.8 | 5349e238 | wrap-tap-real | 假红 | 景驱动 | launch-underlay 前置景失败连带（量测/驱动链） |
| 50058502040 | 12-17 12:59 | merge/1.3.8 | 5349e238 | kb-avoid-tail | 假红 | 景驱动 | launch-underlay 前置景失败连带（量测/驱动链） |
| 50068487145 | 12-17 13:51 | merge/1.3.8 | 9fab689a | linex-b | 假红 | 景量测 | 量测文件缺失 |
| 50068608869 | 12-17 13:52 | merge/1.3.8 | 9fab689a | linex-b | 假红 | 景驱动 | launch-underlay 前置景失败连带（量测/驱动链） |
| 50074426966 | 12-17 14:21 | merge/1.3.8 | 2ca210b8 | build | 真红-编译 | 编译错-景代码 | 景文件编译错：/Users/runner/work/Moment/Moment/rust/apps/ios/app/MomentSimLineXB.swift: |
| 50076706858 | 12-17 14:32 | merge/1.3.8 | e40d88e4 | linex-b | 假红 | 景量测 | 量测文件缺失 |
| 50084028708 | 12-17 15:06 | merge/1.3.8 | 38f5b969 | linex-b | 假红 | 景量测 | 量测文件缺失 |
| 50089290645 | 12-17 15:31 | merge/1.3.8 | 6d284365 | linex-b | 假红 | 景量测 | 量测文件缺失 |
| 50095407102 | 12-17 16:00 | merge/1.3.8 | 63afcb37 | linex-b | 假红 | 景量测 | 量测文件缺失 |
| 50101919224 | 12-17 16:31 | merge/1.3.8 | e61a0ee4 | linex-b | 假红 | 景量测 | 量测文件缺失 |
| 50108847210 | 12-17 17:03 | fix/linex-b-budget | 769c591b | linex-b | 假红 | 景量测 | 量测文件缺失 |
| 50114608700 | 12-17 17:30 | fix/linex-b-budget | 75caa61e | job-cancelled | 假红 | 基础设施-取消 | job 被取消而 run 记 failure（并发取消/超时取消），无失败步 |
| 50124101881 | 12-17 18:17 | fix/linex-b-budget | 75caa61e | linex-c1 | 假红 | 景量测 | 量测文件缺失 |
| 50134263672 | 12-17 19:07 | fix/linex-b-budget | 92fd776d | linex-c1 | 假红 | 景判读 | save-focus caret=-1 want=5 fr=1：景注册表失配 |
| 50141657847 | 12-17 19:44 | fix/linex-b-budget | fb952f39 | linex-c1 | 真红-产品 | 产品缺陷 | link-cancel fr=0 |
| 50148602035 | 12-17 20:19 | fix/linex-b-budget | 7fa28abf | build | 真红-编译 | 编译错-景代码 | 景文件编译错：/Users/runner/work/Moment/Moment/rust/apps/ios/app/MomentSimLineXC1.swift |
| 50151057696 | 12-17 20:32 | fix/linex-b-budget | 0a07d739 | linex-c1 | 真红-产品 | 产品缺陷 | link-cancel fr=0 |
| 50156369926 | 12-17 20:59 | fix/linex-b-budget | 1ead9873 | linex-c1 | 真红-产品 | 产品缺陷 | link-cancel fr=0 |
| 50161368926 | 12-17 21:25 | fix/linex-b-budget | dc5be29d | linex-c1 | 真红-产品 | 产品缺陷 | link-cancel fr=0 |
| 50161368687 | 12-17 21:25 | fix/linex-b-budget | dc5be29d | job-cancelled | 假红 | 基础设施-取消 | job 被取消而 run 记 failure（并发取消/超时取消），无失败步 |
| 50166729517 | 12-17 21:53 | fix/linex-b-budget | a2be13e4 | linex-c1 | 真红-产品 | 产品缺陷 | link-cancel fr=0 |
| 50172450726 | 12-17 22:24 | fix/linex-b-budget | d2846476 | job-cancelled | 假红 | 基础设施-取消 | job 被取消而 run 记 failure（并发取消/超时取消），无失败步 |
| 50178291808 | 12-17 22:58 | fix/linex-b-budget | d2846476 | job-cancelled | 假红 | 基础设施-取消 | job 被取消而 run 记 failure（并发取消/超时取消），无失败步 |
| 50178297910 | 12-17 22:58 | fix/linex-b-budget | d2846476 | job-cancelled | 假红 | 基础设施-取消 | job 被取消而 run 记 failure（并发取消/超时取消），无失败步 |
| 50181002215 | 12-17 23:14 | fix/linex-b-budget | d2846476 | selfverify-avatar | 假红 | 景判读 | dino/glass 像素扫描 dark=0.000：判读读错图/未落定采样 |
| 50197064565 | 12-18 00:58 | fix/grid-card-menu | 0ef6e0ca | home-grid-swipe | 假红 | 景驱动 | 景目标缺失（首行序/靶未就绪） |
| 50201079759 | 12-18 01:26 | fix/grid-card-menu | bc3d9542 | home-grid-swipe | 假红 | 景驱动 | gridswipe reveal/verify：idb swipe 时序与重排动画期靶漂移，settled 在位而 verify 判红 |
| 50204279683 | 12-18 01:48 | fix/grid-card-menu | 6934b1d0 | home-grid-swipe | 假红 | 景驱动 | idb 派发失败（tap/swipe/longpress FAILED） |
| 50204963012 | 12-18 01:54 | fix/linew-log-triage | 7b65580b | kb-avoid-emptytail | 真红-产品 | 产品缺陷 | 空段段帧缺失，reveal 永不执行（线 W 定因） |
| 50206468219 | 12-18 02:05 | fix/linew-log-triage | a7bd710e | build | 真红-编译 | 编译错-产品 | 产品文件编译错：/Users/runner/work/Moment/Moment/rust/apps/ios/app/MomentLibrary.swift:7 |
| 50206874233 | 12-18 02:08 | fix/linew-log-triage | cfa57ff7 | build | 真红-编译 | 编译错-产品 | 产品文件编译错：/Users/runner/work/Moment/Moment/rust/apps/ios/app/MomentLibraryLoad.swi |
| 50206885748 | 12-18 02:08 | fix/linew-log-triage | cfa57ff7 | build | 真红-编译 | 编译错-产品 | 产品文件编译错：/Users/runner/work/Moment/Moment/rust/apps/ios/app/MomentLibraryLoad.swi |
| 50207576957 | 12-18 02:13 | fix/grid-card-menu | 20e33045 | home-grid-swipe | 假红 | 景驱动 | gridswipe reveal/verify：idb swipe 时序与重排动画期靶漂移，settled 在位而 verify 判红 |
| 50207925177 | 12-18 02:15 | fix/linew-log-triage | 5e469670 | kb-avoid-emptytail | 真红-产品 | 产品缺陷 | 同上，修复前复现 |
| 50208378925 | 12-18 02:18 | fix/grid-landscape-3col | 5d6a34a2 | matrix | 假红 | 等待窗 | 落定超时 25s（ready 空），等待窗小于启动/铰链实测延迟 |
| 50210899725 | 12-18 02:37 | fix/grid-card-menu | 154f1406 | home-grid-swipe | 假红 | 景驱动 | gridswipe reveal/verify：idb swipe 时序与重排动画期靶漂移，settled 在位而 verify 判红 |
| 50211283120 | 12-18 02:40 | fix/linew-log-triage | f00cb37a | build | 真红-编译 | 编译错-产品 | 产品文件编译错：/Users/runner/work/Moment/Moment/rust/apps/ios/app/MomentEditorRunLayout |
| 50211284135 | 12-18 02:40 | fix/linew-log-triage | f00cb37a | build | 真红-编译 | 编译错-产品 | 产品文件编译错：/Users/runner/work/Moment/Moment/rust/apps/ios/app/MomentEditorRunLayout |
| 50213393596 | 12-18 02:57 | fix/grid-card-menu | 949e4a58 | home-grid-swipe | 假红 | 景驱动 | 景目标缺失（首行序/靶未就绪） |
| 50213949607 | 12-18 03:01 | fix/linew-log-triage | 3d1fae22 | kb-avoid-emptytail | 假红 | 景驱动 | 空白点误焦标题（notfocused），点按落点时序 |
| 50216451236 | 12-18 03:20 | fix/grid-landscape-3col | a0f35e5e | matrix | 假红 | 基础设施 | Duo hinge/display 通道失败 |
| 50216545229 | 12-18 03:21 | fix/liney-bridge-sim | 6ec3e6fd | bridge-export-probe | 假红 | 探针判读 | export-probe/桥景判读：pdf_text missing 文本与后续 PASS 同文，判读口径（TOTAL 行/OCR）未对齐 |
| 50216639313 | 12-18 03:22 | fix/grid-card-menu | 8b540a35 | build | 真红-编译 | 编译错-景代码 | 景文件编译错：/Users/runner/work/Moment/Moment/rust/apps/ios/app/MomentSimHomeGrid.swif |
| 50217885557 | 12-18 03:32 | fix/linew-log-triage | 62697a82 | kb-avoid-emptytail | 真红-产品 | 产品缺陷 | verified 后布局增长再压光标 gap=30，落定复检缺口（线 W） |
| 50221075326 | 12-18 03:58 | fix/grid-card-menu | 27ed33d7 | home-grid-swipe | 假红 | 景驱动 | idb 派发失败（tap/swipe/longpress FAILED） |
| 50223301976 | 12-18 04:15 | fix/linew-log-triage | 2b6f4cd1 | kb-avoid-emptytail | 真红-产品 | 产品缺陷 | 同上 |
| 50223517323 | 12-18 04:17 | fix/liney-bridge-sim | c29a9467 | bridge-scenario-selection-crossline | 假红 | 探针判读 | export-probe/桥景判读：pdf_text missing 文本与后续 PASS 同文，判读口径（TOTAL 行/OCR）未对齐 |
| 50225879592 | 12-18 04:36 | fix/grid-card-menu | 563f12cc | home-grid-swipe | 假红 | 景驱动 | gridswipe reveal/verify：idb swipe 时序与重排动画期靶漂移，settled 在位而 verify 判红 |
| 50228080682 | 12-18 04:53 | fix/liney-bridge-sim | e8f3f495 | selfverify-export-fail | 假红 | 探针判读 | export-probe/桥景判读：pdf_text missing 文本与后续 PASS 同文，判读口径（TOTAL 行/OCR）未对齐 |
| 50230409568 | 12-18 05:12 | fix/grid-card-menu | 115dc16c | home-grid-swipe | 假红 | 景驱动 | gridswipe reveal/verify：idb swipe 时序与重排动画期靶漂移，settled 在位而 verify 判红 |
| 50234032396 | 12-18 05:40 | main | 0d3750c9 | docs | 真红-文档 | 文档流程 | verify_docs 门红（main） |
| 50234347852 | 12-18 05:43 | fix/grid-card-menu | 3276e4e9 | home-grid-swipe | 假红 | 景驱动 | idb 派发失败（tap/swipe/longpress FAILED） |
| 50234696480 | 12-18 05:45 | fix/liney-bridge-sim | 104e4dc6 | selfverify-export-fail | 假红 | 探针判读 | export-probe/桥景判读：pdf_text missing 文本与后续 PASS 同文，判读口径（TOTAL 行/OCR）未对齐 |
| 50236786444 | 12-18 06:02 | fix/liney-bridge-sim | 289c13fb | bridge-uitest-enter-split | 假红 | 探针判读 | export-probe/桥景判读：pdf_text missing 文本与后续 PASS 同文，判读口径（TOTAL 行/OCR）未对齐 |
| 50237305321 | 12-18 06:06 | fix/grid-card-menu | 5be234b6 | home-grid-swipe | 假红 | 景驱动 | gridswipe reveal/verify：idb swipe 时序与重排动画期靶漂移，settled 在位而 verify 判红 |
| 50240185381 | 12-18 06:27 | fix/liney-bridge-sim | 90ca42ef | build | 真红-编译 | 编译错-景代码 | 景文件编译错：/Users/runner/work/Moment/Moment/rust/apps/ios/app/MomentBridgeUITestHash |
| 50240185180 | 12-18 06:27 | fix/liney-bridge-sim | 90ca42ef | build | 真红-编译 | 编译错-景代码 | 景文件编译错：/Users/runner/work/Moment/Moment/rust/apps/ios/app/MomentBridgeUITestHash |
| 50240482863 | 12-18 06:30 | fix/liney-bridge-sim | 221d9c75 | bridge-uitest-enter-split | 假红 | 探针判读 | export-probe/桥景判读：pdf_text missing 文本与后续 PASS 同文，判读口径（TOTAL 行/OCR）未对齐 |
| 50241288229 | 12-18 06:36 | fix/duo-unfolded-portrait-rail | 7f70dc25 | matrix | 真红-产品 | 产品缺陷 | DUO-UNFOLDED-EDITOR railbtns：展开竖编辑页竖栏钮未入栏（线 Z 景捕获） |
| 50241298226 | 12-18 06:36 | fix/duo-unfolded-portrait-rail | 7f70dc25 | selfverify-editor-landscape | 假红 | 环境漂移 | PEP668 pillow 安装被拒（runner 环境） |
| 50241459528 | 12-18 06:37 | fix/grid-card-menu | 75df3d79 | home-grid-swipe | 假红 | 景驱动 | gridswipe reveal/verify：idb swipe 时序与重排动画期靶漂移，settled 在位而 verify 判红 |
| 50244599175 | 12-18 07:01 | fix/liney-bridge-sim | fac2f6a8 | bridge-uitest-hashtag-pill | 假红 | 探针判读 | export-probe/桥景判读：pdf_text missing 文本与后续 PASS 同文，判读口径（TOTAL 行/OCR）未对齐 |
| 50246720273 | 12-18 07:16 | fix/grid-card-menu | 7c454d34 | home-grid-swipe | 假红 | 景驱动 | 景目标缺失（首行序/靶未就绪） |
| 50248637232 | 12-18 07:30 | fix/duo-unfolded-portrait-rail | 74df7428 | selfverify-editor-landscape | 假红 | 景判读 | landscape-back-topleft ratio=0.000：像素判读认旧落点，未随 rail 布局更新期望 |
