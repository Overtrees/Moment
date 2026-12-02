# 组版报告 0.9.77（build 104）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


2026-11-29 组版。基线 = 0.9.76 收口尖 `96e1b47`，worktree Moment-release-0977 / 分支 release/0.9.77。本版内容单一：**上帝文件拆分续批 B15/B16/B17 三批 rebase 合流**（B15 首页冻结区 → MomentHome.swift、B16 图像视图族 → MomentImageViews.swift、B17 Color(hex:) 收编 MomentTokens 单源），拆分链至此收官。**本版无任何功能行为变更**：两批纯搬移（段文本以新基线为准逐值恒等）、一批解析单源收编（双支逐值等价、9 消费点一字未动）。合流对账全账见 refactor_split_merge_0977.md 与 plan_godfile_split.md 四之二十。

**Web 不动**：本版无 Web 生产代码改动，不重部署，生产戳仍 `484a669af1`。

## 一、本版内容

| # | 批 | 内容 | 定案 |
|---|---|---|---|
| 1 | B15 首页批 | 段 30–36（MemoItem 派生/DinoView/Avatar/HomeHeaderMath/ListView 等首页冻结区，3,711 行 @新基线）整段迁 MomentHome.swift；新组 GS122 | refactor_home_split.md（四之十七） |
| 2 | B16 图像视图批 | 段 8（ZoomableImageView/ItemImageView/ImageBlockView/PhotoPicker 等图像视图族，720 行 @新基线）整段迁 MomentImageViews.swift；IF114 专锁改读 $IMGV 在新基线复核绿；新组 GS123 | refactor_imageviews_split.md（四之十八） |
| 3 | B17 Color 收编 | MomentApp 段 45 private Color(hex:) 扩展删除（−14 行），收编 MomentTokens 的 T.rgbOf 解析核 + 旧 UInt64 低 24 位支保回白 0xFFFFFF 等价；`init(hex:` 全仓恰 1；新组 CH124 | refactor_colorhex_consolidate.md（四之十九） |

## 二、合并对账（逐项实测，详账见合流总账）

- **合流方式**：三批依次 `rebase --onto 96e1b47`（序 B15 → B16 → B17，后者基前者合流尖），逐批 ff 合入 release/0.9.77 + 各一笔合流对账笔；冲突逐处人工对账，无整文件取舍（搬移/构建笔冲突以重构解：新基线文本重切段、构建以模板重构输入集）。
- **段恒等**：B15 段 sha256 `47521730…`（旧）→ `0788cf08…`（新，3,711 行，差 = 0.9.76 搜索字重段内改动）；B16 段 `84e49f40…` → `8273afcc…`（720 行，差 = 段内 2 处字重行）；两新文件尾段哈希与新段逐值恒等。
- **计数锁**：文件数 56 → 57 → 58（B17 不增）；计数锁两轮对齐（56→57、57→58），分解注释/ok 串/CS88 沿革链随行；DT46-6 集合对账逐批绿。
- **组号改判**：三批 [116] 撞号收口——GS116(B15) → [122] GS122、GS116(B16) → [123] GS123、CH116 → [124] CH124；锁值/判据一字不动，ALL PASS 纳 [122][123][124]；全脚本组号唯一性机械扫过（[73] 双现为棘轮自扫字面、基线既有）。
- **棘轮**：CNT=406 / FLOOR=34 / PRES=1408，合流后逐值同基线、零抬帽。
- **终态账**：MomentApp.swift 5,440 → **993 行**（残留 = 文件头 + Clock 67 / ShareSheet 29 / 段 44 @main 192 / 段 45 开屏族 705，皆定判留置面）；app .swift **58 个**；拆分链全程 26,021 → 993。
- **本机 verify 合流树对账**：双跑 **859 ✓ / 6 ✗**，红集 md5 与 96e1b47 基线双跑逐字一致（6 红全为产物缺失环境红：ipa/Assets.car/开屏 json×2/语言包/SG49-4 样本，tree 构建后自清），源码面零新红；绿增量恰为三新组六件。swiftc -parse 全 58 过。

## 三、验证

- **冒烟 / ipa**：合流树经 bundle 通道同步 tree，smoke_ios.sh 全量 ALL GREEN 才出包、才推送（用户 2026-11-29 22:01 批准本线直走组版全程）。结果登记于收口附注。
- **Web**：不重部署，戳仍 `484a669af1`。

## 四、装机后验收清单

本版无功能行为变更，无本版新增真机终判项；装机冒烟口径 = 0.9.77 正常启动、首页/图片类卡面呈现与 0.9.76 一致即可。**0.9.76 §四未闭环项全量结转**（六线真机终判：音乐卡 hydrate 四条 resolve、撤销三指手势与桥景 undo_redo_roundtrip、连删桥景 delete_burst_roundtrip、图片 IMG prefetch/hit/load ok 打点、搜索粗体两态；及 0.9.75 结转的红格一 gallery 三景、红格二 settings_surface_roundtrip、safe_mode 受限集余项、EDT-62/66、home 回环、像素格目检），归主线装机后自跑。

## 收口附注

- **tree 冒烟**：合流树经 bundle 通道同步 tree（bundle md5 `a87bce239d28fc6b229dafe373a3d23c`，tree 克隆自 2ab4da0 fetch 入 release/0.9.77 切 dc5c8c4），smoke_ios.sh 全量一跑 **ALL GREEN**（cargo test 全过 → FFI 重建 → ipa 构建 → verify ALL PASS，含新组 [122][123][124]；本轮无类型错误拦停、无小修笔）。
- **ipa**：~/workspace/your_files/Moment-0.9.77.ipa，**12,544,633 B，md5 `b061ff6e663293395f58a8cf60b42edf`**，与 tree 原文件逐值核对一致；包内 PlugIns 零（卖家路线关闭口径不变）。
- **推送**：本收口笔即推送尖，经典 PAT 快进推 main（禁 force）；远端 == 本地尖为完成判据，推送后以 ls-remote 核验。Web 不重部署，生产戳仍 `484a669af1`。
- **tree 容量**：/data 余 6.5G，全程未告急，未触发清理（旧 r0975/r0976 bundle 留置未动）。
