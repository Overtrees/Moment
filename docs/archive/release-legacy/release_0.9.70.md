# 组版报告 0.9.70（build 97）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


2026-11-28 组版。基线 6b50d8f（0.9.69 + CI 钉版三笔）→ 五条修复线全并入 + Web 顶行簇单笔 cherry-pick + 合并对账（改号）+ 本 release 笔（与版本号 bump 同笔，CI 不变量）。本版主线：0.9.69 装机实报回收——状态栏三症状（外观切换滞后 / 文本类深色面误判 / 回前台被动纠正）落定收敛根治、玻璃透出再改判三档统一 16%、桥最近调用卡片式、进图卡先闪骨架根治、编辑态选图换面闪白根治（附带 Web 换图恒陈旧真缺陷修复）；另收 0.9.69 遗留的 ae3f722 原生面（已在基线 main 内）与 Web 编辑器顶行簇。合并坐标见 §二。

**推送状态**：GitHub PAT 仍失效（钥匙串令牌被拒、连接器 OAuth 刷新同断），本批**未推送**——本地 main 待有效 PAT 到位后整批快进推送（含 CI 钉版三笔与本版全部合并），CI 转绿待推送后终判。

## 一、本版内容（按批分组）

| # | 批 | 内容 | 定案 |
|---|---|---|---|
| 1 | 玻璃统一 16（ee16b98，fix/glass-showthrough-16，两端） | 用户再改判：三档统一透出 16%（废止 50/40/45 分档）。Web 罩层 alpha 0.84 三档同值（探针压红测点 (255,214,214) 逐值命中）；原生反推 t 浅 0.60 / 暗 0.543（在 Material 面纱上限内、构造可达、无钳制不换构造） | fix_glass_showthrough_16.md |
| 2 | 桥最近调用卡片式（8e80804，fix/bridge-recent-calls-cards） | 每条记录独立玻璃小卡（panelS、内距 16/12、卡间 8）；容器高度随条数自适应、上限与 Diag 当天日志卡同算式（屏高 × 0.52）封顶后内滚、滚动指示器隐藏；数据/排序/20 条上限/空态零改动 | fix_bridge_recent_calls_cards.md |
| 3 | 状态栏落定收敛（d42181b，fix/statusbar-appearance-toggle） | 三症状同源定因 proven：全部 evaluate 触发无一与内容落定绑定、外观时刻采样必采旧帧、缓存无外观维、带面 .failed 立即锁存、设置族 push 页无触发。机制替换：落定收敛帧循环（CADisplayLink、evaluate 单点 armSettle、48ms 节拍连 2 同判停、预算 0.8s）+ 外观确定性复评 + 回前台一等触发 + 托管控制器布局失效 + 采样缓存外观键 + failed pending 化 | fix_statusbar_appearance_toggle.md |
| 4 | 编辑态选图动效（45ec242，fix/card-edit-image-transitions，两端） | 原生：换源不清图保留至新图就绪（deliver 单点替换）、写入侧 prime 预热解码缓存、AnimImageView 交叉淡化单点（0.2）、三面几何换面动画、ItemImageView 占位面令牌化。Web 真缺陷：BlobMedia use_effect 无反应依赖、换图后呈现恒陈旧（探针逐帧实证）——改 use_reactive + 代际守卫 + 保留语义根治 | fix_card_edit_image_transitions.md |
| 5 | 进图卡骨架闪（4424997，fix/image-card-skeleton-flash，两端） | 定因 proven：首帧决策点错位——两端呈现层第一帧都不咨询已就绪缓存。原生：MediaDecode.cachedImage 同步探查置于 load() 异步派发之前（命中同步发布、骨架零可见帧）、SVG 光栅产物回存缓存、viaCache 机制键三面 + 新锚 image.imgtext。Web：MEDIA_URL_CACHE（(fid, gen) 键）+ BlobMedia 同步种子 + 探查先行 + 成功回填 | fix_image_card_skeleton_flash.md |
| 6 | Web 编辑器顶行簇（c26de5e，fix/web-editor-toprow-safearea，仅 Web 面） | 该分支基线为 0.9.68（9ab0f2b）、单笔提交，组版以 cherry-pick 取其单笔：顶行 inset 变量对 --editor-top-inset-left/right = max(16px, env(safe-area-inset-*)) 单点定义，四消费点（fab 左右、面板 right、标题坞两侧 calc(+46px)）全派生；该笔文件面仅 styles/verify/探针/报告，**无原生面改动**，无取舍 | fix_web_editor_toprow_safearea.md |
| 7 | 设置改名续笔原生面（ae3f722，已在基线） | 0.9.69 仅 Web 面入版、原生面结转本版：栏内行「手势速览」（新键 settings.gesture_quick_view）+ 点入页题「手势预览」（gestures.title 改判），随基线 42d5bb5 已在 main、本版 ipa 首次包含 | fix_settings_reorg.md §七/§八 |

**不含**：玻璃分数模糊换构造（16% 已在现构造可达，不需要）、小组件/iCloud/APNs（等个人 Developer 账号）、批六登记表（未开）、0.9.69 装机桥自办清单十项（归装机后自办，与本版装机格并行）。

## 二、合并对账（逐项实测）

- **合并方式**：主 worktree 逐支 --no-ff 合并（合并提交：335bca1 玻璃 / e310a1a 桥卡片 / 1b68923 状态栏 / 166e0c6 选图动效 / 7b7e725 骨架闪）+ 顶行簇 cherry-pick 8db6c38。文本冲突五处，全在共享面：自检矩阵（行取并集、玻璃行取 16% 现行版）、verify_ios 尾段（组顺序拼接）、verify_rustweb 头索引与尾段、MomentApp.swift 的 MediaDecode/ImageLoader、Web blocks.rs 的 BlobMedia——后两处为双线同触的机制叠合，逐项核对见下。
- **改号总账**：
  - verify_ios [82] 三方占用（BC82 桥卡片 / IX82 选图动效 / SF82 骨架闪）：按合并序 BC82 留 **[82]**、选图动效改 **[83] IX83**、骨架闪改 **[84] SF84**。同步面：两组组头 + 沿革注 + 全部锁名（IX82→IX83、SF82→SF84）、ALL PASS 清单补 [83][84]、fix_card_edit_image_transitions.md 与 fix_image_card_skeleton_flash.md 的组号引用、自检矩阵 EDT-64 行（IX83）与 EDT-62 行（SF84）。
  - verify_rustweb §30 双占（选图动效 / 骨架闪）：选图动效留 **§30**、骨架闪改 **§31**；顶行簇自带 §26 与现行 §26（归档胶囊）撞号，改 **§32**。同步面：各节节头 + 沿革注、文件头索引补 §30/§31/§32 三条、两份报告（skeleton_flash / editor_toprow）的节号引用。
- **双线机制叠合核对**（MomentApp.swift / MomentImageLoad / blocks.rs，合并后逐项在位）：
  - MediaDecode：cachedImage 同步探查全文件**恰一定义**（两线同名同体，取一留一）、prime 预热（选图线）与 store 回存（骨架线）各恰一、SVG 守卫在位。
  - ImageLoader.load()：两线的缓存直达块合成为单块——viaCache 先复位、命中置真 + logOnce「img:cachehit」+ reload 分账行「IMG reload cache」全保留；reload 不清图保留语义在位（loader 段 `image = nil` 计数 0，IX83-1 锁）；探查点先于两条异步派发（SF84-1/2/3 锁）。
  - Web BlobMedia：同步种子（cached_media 初值）+ use_reactive fid 反应式重载 + load_serial 代际守卫 + 成功回填 record_media 四机制同函数共存（§30/§31 双锁同过）；保留语义（加载期不清 media）不变。
- **UniFFI 导出面**：合并树对基线 `git diff -- rust/crates/ffi` 与 bindings 零变更，bindgen 不需回拷、契约 checksum 不受影响（已核实）。
- **本机门对账**（合并树本机实跑）：verify_ios **784 ✓ / 2 ✗**，2 红全为产物陈旧类（ipa 早于源码、产物语言包——本机旧产物，tree 构建自解），源码面零红；新组 [82] BC82 / [83] IX83-1..5 / [84] SF84-1..4 / SB-20 / GL80-2（16% 新值）全过。verify_rustweb **181 ✓ / 0 ✗**（含 §30/§31/§32、§24 玻璃 0.84），cargo check -p moment-web 通过（23 warnings 存量）。
- **棘轮重算**（合并树实测）：CNT **406** / PRES **1408** / FLOOR **34**，与基线逐值一致、**零增量**，帽不调整。

## 三、验证

- **tree 冒烟 / ipa / Web 部署戳**：结果登记于组版回报（与 0.9.64–0.9.69 口径同：报告不再为此二次改动，以免破坏 bump 同笔不变量）。出包门 = smoke_ios.sh 全量（cargo test 全仓 → FFI 重建 → build → verify_ios 全量）全绿；组版前核 tree 的 macho-entitle 为现行版、构建前清旧 tgz（/data 偏紧）。
- **Web 部署**：合并树 build.sh（默认 MOMENT_SQLITE=1、storage-worker 守卫、天气双 key staging 注入后 shred）→ Pages 部署 → verify_live 戳比对（LIVE == ARCHIVE）；CONTEXT.md 戳记同步笔随部署后补（PAT 失效不影响 Pages 通道）。

## 四、装机后桥自办清单（归主线装机后自跑；用户目检项单列）

1. **状态栏四格**（fix_statusbar_appearance_toggle）：① 外观双向零滚动翻转——桥探针 statusbar_appearance：两相 flipped 皆真、latencyMs ≤ 500、appearanceFlipLines ≥ 1，实测延迟入账；② 冷进日志视窗即时答对——statusbar_band 仲裁格：回采样 lum / sampleStyle 决议 / 引擎现答三者对账（**带内玻璃离屏合成色的 unknown 格以此为终判**：若落定采样仍测浅，属口径问题回用户裁）；③ 回前台往返稳定性——往返后无迟到翻转、现答与往返前一致；④ 精度四格——稀疏亮字黑底（日志面）/ 混合带半图半字 / 渐变半透明罩 / 深浅临界带，逐格 band 回读对账 + 目检，误判一例即不算收口。
2. **EDT-62 骨架格**：桥景 image_reentry_cache_direct 首跑——冷进预热 → 关篇 → 重进，图块与图文卡两面 hasImage ∧ viaCache=true ∧ tone 身份逐值对；用户目检重进无骨架闪。
3. **EDT-64 选图动效格**（真机终判）：逐卡型加图/换图——单图块空图加图与换图、画廊操作条多选加图逐张上屏、画廊瓦换图、图文卡/图文行图区加图与换图、附件单图加图，全程无闪白、无高度跳、交叉淡化顺滑。
4. **SET-06 桥卡片格**：桥设置页最近调用——少条时容器自矮、多条（近 20 条）时封顶（与日志卡同高感）内滚、无滚动条、卡片观感与内滚/页滚手势嵌套顺畅。
5. **玻璃 16 面纱复核格**：与 18:19 截图同位复拍（红封面压编辑页眉钮/完成胶囊）——原生实测透出对 16% 账面核；偏离则按实测 m 同式重算 t；标题胶囊压图、首页头部压封面、浮层菜单/底表压内容同判。Web 侧真机 WKWebView 同格。
6. **改名原生面目检**：设置页使用技巧栏内行显「手势速览」、点入页题显「手势预览」（0.9.69 遗留格，本版关闭）。
7. **顶行簇 Web 格**：横屏下编辑器 fab 左右 / 菜单面板右 / 标题坞两侧不入挖孔区（探针 tree 口径已过，真机 WKWebView 目检一格）。
