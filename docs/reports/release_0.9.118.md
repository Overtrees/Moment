# 0.9.118 发布报告（build 145，现行版）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-03）

## 一、本版内容

基线 `release/0.9.117` 尖 `d78c1ee4`。**三线合流批**：117 装机判读（export_probe 102/106、跨行桥景 10/10、hashtag 列表面全绿）的三处未收口逐项根治——编辑面回车成形桥景步 3 红、用户升级口径的导出一比一复刻、跨行选择跨不了空行（用户真手指实报）。版本笔 0.9.118 / build 145 与本报告同笔落（D4 提交顺序不变量）。合流账见 merge_09118_20261205.md；tree 冒烟归主线直执（组版账 §二回填）。

| 件 | 内容 |
|---|---|
| 回车成形双断点根治（b0273cad） | 117 在装桥景复跑定因：断点 A 量法——场景以 UITextInput insertText 键入回车、直写文本存储绕过 shouldChangeTextIn，回车永不达拆块（自 HT236 场景即错法）；断点 B 产品——BlockTextView.updateUIView 重载门 versionChanged 未入触发析取，块末拆块时源块文本/类型/世代皆不变、reloadContent 永不触发，成形靠辞焦刷新副作用兜底，真键盘同病（最常见「标签在块末」情形同拍成形从未成立）。根治：触发析取并入 versionChanged（一行 + 定义注更正）；场景键入/回车/删 # 改走真委托链 typeViaDelegateChain（步 3 断言逐字未动）；成形触发收敛三面单点（T1 重载面 / T2 非编辑刷新面 / T3 IME 提交拍）；新组 [245c] HT245-10..12 |
| 跨行选择跨空段交接（7d842aa8） | 定因 proven（非空段守卫）：触摸跨块交接从未实现——逐块 UITextView 原生选区被平台钳在宿主块内（用户实报篇首块 243 字、Diag 选区 loc=2 len=241 恰封顶块尾、6 次 pan 锁滚齐全）；F-09 虚拟选区只有全选/键盘 Shift 两驱动面、文件头明载触摸跨块拖选缓做；117 拖动相只补观测+锁滚。根治：新文件 MomentEditorSelDrag 边缘交接——识别器 .changed 窗口点转发，拖点越出宿主块行盒即建会话（锚 = 原生选区固定端、与键盘面同源），焦点经跨块命中测试落位（空段恒落零位被 span 连续跨越、原子块走 xselRowCovered），setXSel 单点立选；终态跨块保 xsel 并收拢原生选区于锚、回块内交还原生；会话期对账暂停单点收口。复制沿既有 F-09 面（空段 = join 空串 part 恰一分隔，未动）。桥景增 xdrag 六步 + .selGap 夹具（跨单空段/焦点落空段/连续两空段/回拖还原，复制逐字 exact + 负对照）；新组 [247] SD247-1..7；MS218-8 计数改判注血统（逐文件 189 / 总 191） |
| 导出一比一复刻（1465deda） | 定因：双量尺并存——屏面编辑页绝对 px 无病，打印面/自绘面沿 116 打印管线推导（纸面列内缩 10.02% vs 编辑页 4.07%、列宽 79.95% vs 91.86%），117 探针期望以同管线为锚、「达标」属量尺自证。根治：导出几何单点收敛编辑页比例制（基准宽 393）——格式化器 shell 内缩两面统一 4.0712%、页眉 chrome 与各块行内量全比例化、自绘 margin = pageW×16/393 + scaleK 单点；393 屏面逐值还原编辑页（行为等价）、宽面自动同构；附带清首块顶死白（223/213 → 155 与编辑页逐值相等）。33 项对表：未达标已修 21（列内缩/列宽/待办四量/引用·提示·代码·附件·图文卡内距/列表与嵌套/双栏净距/画廊间隙/chrome 全系/首块顶），达标跳过 12（玻璃令牌、标题截断与 meta、字号字重派生、背景四维——自定义色/图 cover/面纱均与编辑页同点派生未动）；页眉返回/更多钮为静态复刻呈现（无交互、只呈样式，已明示定性）；纵向块距沿字体流逐值对齐登记归阶段二/专项。量测更正：编辑页待办文字起点真值 78.0pt = 19.85%（代码 + 用户截图像素双证；此前 22.0% 系 visual_grounding 估测误差约 8pt，117 待办线报告同载此误值、判读锚已改判）。export_probe 总项不变（106），9 项几何期望改按编辑页比例改判注血统（列内缩带 [0.031, 0.051]、列宽 [0.899, 0.939]、todoGeoExpect 换编辑页绝对期望），三负对照复核不变；新锁 PR234-27 编辑页比例制总锁 |

## 二、组版与冒烟账

- **合流硬门终局**：`MERGE GATE PASS head=6172302f`（版本笔；合流树静态段 STATIC ALL PASS——三线新组 [245c] HT245-10..12 / [247] SD247-1..7 / PR234-27 与 PR234 改判组全绿，合流冲突解账见合流账）。
- tree 同步 / 冒烟 / 出包（主线直执，2026-12-05）：开工前清理已收口线旧克隆四件（Moment-bgseam / Moment-webtag / Moment-base / Moment-b5，共约 2.3G，分支均在本机工作区留存）使 /data 余量回到 4.6G；bundle 单段（^db489c8e，80,341 B）同步后 `smoke_ios.sh` 四阶 **SMOKE ALL GREEN**（cargo test --workspace / FFI 静态库重建 / ipa 构建 / verify_ios.sh 全量，含三线新断言组与 export_probe 夹具面全绿）。
- ipa `Moment-0.9.118.ipa` 14,958,190 B、md5 255e1791eabc962c8f3cc8db6baf8672（tree 与本机拉回逐值一致）。

## 三、装机后待验清单（WORKFLOW 8.6 增量包）

- 固定包：export_probe（应 106 项；旧账四红归阶段二不判）；几何新锚——列内缩 ≈0.041、列宽 ≈0.919、待办文 ≈0.198、圆 ≈0.089；用户同篇《装修踩坑清单》PDF/HTML 重导目检（页眉含返回/更多钮复刻、首块顶无死白）。
- hashtag：桥景 hashtag_pill_roundtrip **全 8 步**（步 3 期望 Diag 序 `EDIT split` 紧随 `EDIT hashtag form n=1`；步 7 commit-form、步 8 负对照）；用户真手指两臂——直打 #标签回车当拍成形、斜杠选标签后拼音组字提交 + 回车成形。
- 跨行选择：桥景 editor_selection_crossline 含 xdrag 六步全绿；用户真手指拖过空段六步 Diag 时序（engage → focus 经空段 @0 → end state=xsel → 复制逐字；回拖 end state=native）。
- 117 遗留补跑：UITest 面景六件（slash_menu_flow / undo_redo_roundtrip / bg_sheet_remove_refresh / home_surface_roundtrip / settings_surface_roundtrip / editor_body_tap_focus，117 判读时 app 退后台未跑）；snapshot_restore_drill 待用户点头武装（armRestore）后跑。
- 阶段二启动门：本版增量包全过后，PDF 自绘阶段二线（B1–B5）按计划启动（顺延自 117 门）。
