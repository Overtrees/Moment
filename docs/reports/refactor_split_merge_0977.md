# 拆分三批合流总账（0.9.77：B15 首页 / B16 图像视图 / B17 Color 收编）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


2026-11-29 合流。基线 = 0.9.76 收口尖 `96e1b47`（main 本地 ref 滞后，基线以提交哈希为准）。三批分支（refactor/godfile-split-b15/b16/b17，原基线 418daec）依次 `rebase --onto` 新基线、逐批 ff 合入集成分支 `release/0.9.77`，每批后随一笔合流对账笔。**本合流无任何功能行为变更**：两批纯搬移（段文本以新基线为准逐值恒等）+ 一批解析单源收编（双支逐值等价、9 消费点一字未动）。

## 一、段恒等账（新旧基准对照）

| 批 | 段 | 旧段（418daec 基线） | 新段（96e1b47 基线） | 差异来源 |
|---|---|---|---|---|
| B15 | 段 30–36 首页冻结区 | 3,702 行，sha256 `47521730…` | 3,711 行，sha256 `0788cf08710b10f11a0ef75a53e67aa1837f68a9e0182b45f47d929b3d2b8b0a` | 0.9.76 搜索字重线改段内 searchCapsule 字面 + ListView 段字重行（段内净 +9 行） |
| B16 | 段 8 图像视图族 | 720 行，sha256 `84e49f40…` | 720 行，sha256 `8273afcc15a45723a2b956ccfad926b33c247568d249a96f06ab329cc728ca32` | 段内 2 处字重行（0.9.76 搜索字重线 (a) 类改工厂） |
| B17 | 段 45 private Color(hex:) 扩展 | 删除 14 行 | 新基线同段未被 0.9.76 触及（diff hunk 证），收编笔干净应用 | — |

两批搬移笔在新基线均冲突（段行号/内容漂移），一律以**重构解**处理：以新基线文本重新切段构造新文件（MomentHome.swift = 11 行头 + 新段 3,711 行 = 3,722 行；MomentImageViews.swift = 12 行头 + 新段 720 行 = 732 行），尾段 sha256 与新段逐值恒等后才 add/continue，未取任何一侧整文件。

## 二、计数对齐账

- 文件数：56（96e1b47）→ 57（B15）→ 58（B16）→ 58（B17 不增）。
- 计数锁两轮对齐：56→57（B15 对账笔）、57→58（B16 冲突解 + 对账笔）。凡 `grep -c '<文件>.swift' build-app2.sh` 条件位、TS95 python 计数、CS88 沿革串、GS110–113/GS122/DC120-4 分解注释与 ok 串全部随行对齐；DT46-6 输入集集合对账每批实跑绿。
- 构建输入集补齐两处（B15 对账）：home primary 遍补 MomentPendingDeletion 次级、pendingdeletion primary 遍补 MomentHome 次级；B16 构建笔冲突以 `--ours` 为底 + 脚本变换重构（次级行逐遍插 IMGV + imgviews primary 块以 home 块为模板构造），终判以 DT46-6 为准。
- 棘轮：CNT=406 / FLOOR=34 / PRES=1408，三批全程恒等、未抬帽。

## 三、组号改判账

0.9.76 已用至 [121]（SF116/PF118/LW117/MC119/DC120/UR121），三批新组原同用 [116]，改判至 [122] 起空号：

| 原组 | 改判 | 锁值/判据 |
|---|---|---|
| B15 GS116 | **[122] GS122** | 一字不动 |
| B16 GS116 | **[123] GS123** | 一字不动（与 B15 同名同号，两家以号相分） |
| B17 CH116 | **[124] CH124** | 一字不动 |

各组头加改判沿革注；ALL PASS 清单终值纳 [122][123][124]；变量注释组号同步对齐（HOMEF 注 [122]、IMGV 注 [123]；另 B15 对账顺带修正 PDCORE 变量注释的组号——96e1b47 原文仍写 [116]，系 0.9.76 改判笔 a380437 漏网，本次对齐为 [120]）。全脚本组号唯一性机械扫过：唯一双现 `[73]` 为 PD73 棘轮 python 自扫字面（基线既有、非组重复，与 0.9.76 收口口径一致）。

## 四、冲突裁决要录（逐处人工对账，无整文件取舍）

- **B15 verify 笔（3 处）**：变量块 PDCORE/HOMEF 双留；CS88 ok 串拼接两沿革链且计数落 57；尾部大冲突取 HEAD 侧（[120]/[121] 组与 ALL PASS 至 [121]），GS 组以新组段插入。
- **B16 verify 笔（40 处）**：变量块三留（PDCORE/HOMEF/IMGV）；$CODE 扩至七文件（SRC/SETVIEWS/LIBRARY/EVIEW/EMODEL/HOMEF/IMGV，闭合形在对账笔修正）；计数冲突一律以 HEAD 57 为底解为 58；IB 取段两处从 B16（改读 $IMGV、尾锚 pickerFileName）；DT46-7 argv 并集 19 入参（…$EMODEL $HOMEF $IMGV）、切片 [1:19]→[1:20]、want_tot 以终态文件实测复算（@ScaledMetric(relativeTo 非注释行口径，HOMEF 两处字面均在注释内计 0）= [0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 7, 23, 0, 0, 0, 27, 0, 0, 1]（19 元，序 = argv 序，尾两元 HOMEF 0 / IMGV 1）；SK89/BF87A argv 并集后 python 语料同步扩 $IMGV（argv[7]/argv[4] 拼接行补齐）；SB-19 noteHomeScrolled 两腿从 HEAD（$SBAPP2H，ListView 已迁）、inputChanged 合计式并入 $IMGV 项（四项恒 8，终态实测）；MD64-3 AnimImageView 合计并入 $IMGV（四文件恒 5）、`Image(uiImage:` 腿从 HEAD（$HOMEF）；SF116-1 搜索段已于 B15 改读 MomentHome（searchCapsule 随 ListView 迁出，锁值不变）。
- **B16 docs 笔**：plan 四之十七/四之十八同位追加，按序叠加（HEAD 段 + THEIRS 段）。
- **B17 verify 笔（1 处）**：CH 组以改判 [124] 插入尾部（HEAD 全留），ALL PASS 纳 [124]。
- **B15/B16 搬移笔与 B16 构建笔**：见 §一重构解与 §二。

## 五、终态账

- MomentApp.swift：5,440（96e1b47）→ 1,728（B15）→ 1,007（B16）→ **993**（B17，−14）。残留构成逐项：文件头 + Clock 67 行（1–67）/ ShareSheet 29 行（68–96，B9 定判留置）/ 段 44 @main 入口 192 行（97–288，含 0.9.76 看门狗前台计时 +6）/ 段 45 开屏族 705 行（289–993）。
- app .swift 文件数：**58**。
- 拆分链全程：MomentApp.swift 26,021 行（拆分前）→ 993 行残留，残留皆为定判留置面。

## 六、验收（本机侧）

- swiftc -parse 全 58 文件过（本机 Swift 6.4.2 全路径调用）。
- verify_ios.sh 双跑：基线（96e1b47）853 ✓ / 6 ✗ → B15 后 855 ✓ → B16 后 857 ✓ → 终态 **859 ✓ / 6 ✗**；每阶段红集 md5 恒为 `5c1020d6efdfd02177877958a289fe1c`（6 红 = ipa 不存在、Assets.car、开屏 light/dark json、语言包、SG49-4 样本，皆产物缺失环境红，tree 构建后自清），**对新基线源码面零新红**；绿增量恰为三新组六件（GS122×2 + GS123×2 + CH124×2）。
- 证据留存：~/workspace/.scratch/b18-merge/（verify_base1/2、B15/B16/终态双跑日志、b16_hunks.txt 冲突全量对照）。

## 七、停点与后续

本机全验已过。用户已于 2026-11-29 22:01 批准直接走完组版：bump 0.9.77 / build 104 与 release_0.9.77.md 同笔 → bundle 同步 tree → smoke_ios.sh 全量 ALL GREEN 出包 → ipa 拉回核对 → 经典 PAT 推 main（远端 == 本地尖为完成判据）。组版结果登记于 release_0.9.77.md 收口附注。Web 不动，生产戳仍 `484a669af1`。
