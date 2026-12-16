# 组版报告 0.9.69（build 96）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


2026-11-28 组版。基线 9ab0f2b（0.9.68）→ 十三条分支全并入 + 合并对账（改号）+ 本 release 笔（与版本号 bump 同笔，CI 不变量 WORKFLOW §3.2）。本版主线：0.9.68 装机实报四线回收（状态栏带下内容、画廊骨架卡、标题空光标、图文卡满宽接缝）+ 首页组内间距定因根治 + 玻璃透出率改判（用户定档 50/40/45；原生按 Material 面纱上限出、装机实测再定，系用户已裁）+ 设置页重组与「使用技巧」改名 + 诊断归档胶囊几何 + Web 偿还批五与四条 Web 单线（画廊操作条、图文卡/SVG、救援安区、浮动面收口）同版合并部署。合并坐标见 §二。

## 一、本版内容（按批分组）

| # | 批 | 内容 | 定案 |
|---|---|---|---|
| 1 | 状态栏带下内容（1d01508，fix/statusbar-band-content） | 带区采样器 bandStrip：带下可为媒体内容的面改由带下实际亮度驱动、三态语义，数据仅兜底；触发接通编辑滚动、双栏右栏、首页收敛单点。桥取证 proven：0.9.68 当日编辑滚动从未触发像素采样 | fix_statusbar_band_content.md |
| 2 | 画廊骨架/操作条（fb54495，fix/gallery-skeleton-spawn） | 定因 = 0.9.68 有图态添加瓦与空骨架同形；添加瓦退役、改格网下方整宽操作条（addBar，仅卡编辑态呈现），点按仍走原 add 链；EDT-63 块清单对账 | fix_gallery_skeleton_spawn.md |
| 3 | 标题空光标（d0b9245，fix/title-caret-start） | 0.9.68 的 caretRect 居中覆盖整段撤销，光标回占位起始缘（系统原行为）；断言改判 placeholder_caret_at_block_start，短标题字形环不动 | fix_title_caret_start.md |
| 4 | 图文卡满宽接缝（0c6f7bf + 1e757ba，fix/imgtextcard-fill-corners） | 卡满栏宽；成图/骨架/空态/失败态接缝收回同一裁切点（顶角随卡圆角、接缝底角直角）；高度按原有（468 钳/占位 160 不动），HeightCappedLayout 同步派生、首帧不钳高特例退役 | fix_imgtextcard_fill_corners.md |
| 5 | 玻璃普查 + 透出改判（2470301 + 9c85c54，fix/glass-blur-census） | 原生根治：罩层按 Material 面纱反推式重算、OverlayCard 入玻璃栈、overlayBg 清零。改判（用户 2026-11-28 定档）：卡面透出 50% / 控件 40% / 浮层 45%，两端同改、覆盖 parity 26/10/16。Web 真值命中（探针逐值过）；**原生构造上限**：Material 面纱自身透出上限浅 40% / 暗 35%，罩层钳 0 后封顶 40/40/40（浅）、35/35/35（暗），50/45 两档现构造不可达——用户裁定先按上限出、装机实测面纱值再定是否换分数模糊构造 | fix_glass_blur_census.md（含改判节 §七） |
| 6 | 首页间隔行（ab2d46e，fix/home-spacer-minrow） | 定因 proven 至算术界：SwiftUI List 默认最小行高（≈52.4）把 6pt 间隔行钳到 52.47，组内图→文实测 58。根治 = 首页 List 本体 `.environment(\.defaultMinListRowHeight, 0)` 单点；被钳五行逐项核无一靠钳高撑形 | fix_home_spacer_minrow.md |
| 7 | 设置重组 + 改名（1cf9126 + b447978，fix/settings-reorg，两端） | 外观［文字大小、语言］→ 数据［备份、诊断、桥、权限、天气（末位）］→ 手势评估独立栏 → 关于；天气单独栏退役零残留；Web 同构（Web 本无天气卡，已对账）。叠笔：手势栏标签改「使用技巧」——组头新键 settings.tips（五语），行保留 gestures.title | fix_settings_reorg.md |
| 8 | 归档胶囊（bfc3c2a，fix/diag-archive-capsule，两端） | 诊断页历史归档胶囊：贴合内容 + 左右恒等内距（18/12 单点同值、字 f14、无固定宽），本体调大对齐同页导出钮口径 | fix_diag_archive_capsule.md |
| 9 | 批五偿还（fix/repay-patch-debt-5，六笔） | escape / 清单 MIME / share / timeutil 单点化 + fnv1a 下沉 core（B-1/B-2/B-3/B-4/B-9）；偿还总账 §九第 5 批销账 | repay_patch_debt_5.md |
| 10 | Web 画廊操作条（e4e7c10，fix/web-gallery-add-bar） | 与原生 addBar 同构：格网下整宽条（min-height 44、呈现门 editing && 非空、空态不动）；§23 改判，tree 真 tap 探针 24 断言全过 | fix_web_gallery_add_bar.md |
| 11 | Web 图文卡/SVG（1d8508f，fix/web-imgtext-fill） | 「没铺满」Web 四形态实测不复现（proven，Chromium 口径）；真缺陷 = SVG 附件图经无类型 Blob URL 永不解码、图区高塌 0——imgsize.rs 字节嗅探 is_svg + BlobMedia 建 URL 单点 typed 分流根治；卡 width:100% 提升为显式单点 | fix_web_imgtext_fill.md |
| 12 | 救援安区（8164752，fix/rescue-safearea-census，仅 Web，用户裁定原生不做） | 救援条/面板顶底 env 本对；硬伤在左右写死——横屏条端钻挖孔区 43px。改：条两侧 max(16px, env)、面板四边逐边 calc(env+20px)；竖屏改前改后逐值相同零回归 | fix_rescue_safearea_census.md |
| 13 | Web 浮动面收口（a1e05c9，fix/web-float-safearea-sides） | 救援普查 §3 层外同病八面（swupd 条 / toast / 只读横幅 / 手势提示条 / storage-blocked / 错误徽章/面板 / 诊断导出钮）两侧改 max/calc env 公式，写死零残留；备份底表已定案公式不动 | fix_web_float_safearea_sides.md |

**不含**：编辑器顶行簇线（未开）、批六登记表（B-5/B-6/B-7/B-10/M-3 + M-1/M-2，未开）、玻璃分数模糊换构造（待装机实测面纱值后由用户再裁）、小组件/iCloud/APNs（等个人 Developer 账号）、**设置改名续笔 ae3f722 的原生面**（行「手势速览」新键 settings.gesture_quick_view + 页题 gestures.title 改判「手势预览」）——该笔落码时 0.9.69 ipa 已构建定版（构建源 = c256676 + c9edb55 冒烟修复笔），按主线口径不回炉重冒烟，**仅 Web 面随本批并入**（合并 42d5bb5），原生面随下一版补发。

**补入（清单外，生产口径保全）**：fix/sqlite-caliber-restore（cfc059f，合并 e6dd6ea）——生产 Web 现行戳 ff075cf0a1 即此笔部署（含新鲜度门 library_epoch 与 build.sh 默认 MOMENT_SQLITE=1 防呆），但该笔未入 main；若 Web 部署以 main 为基将丢新鲜度门、重回旧库直读口径（用户已定案否决），故随本版补入。它与批五同触 persist.rs 而区域不重叠（原笔已注记合并归主线），合并零冲突。

## 二、合并对账（逐项实测）

- **合并方式**：独立 release worktree 逐支 --no-ff 合并（合并提交：0632d11 带下内容 / 2c20579 画廊操作条 / edf8d18 标题光标 / 4425806 图文卡 / 2344bf3 玻璃 / 654314b 间隔行 / 75cee39 设置重组 / 905d49d 归档胶囊 / b673ad5 批五 / a8e6e10 Web 画廊操作条 / 5e10a08 Web 图文卡 / 5cf18ca 救援安区 / 2aa33aa 浮动面）。文本冲突仅 verify 两文件与自检矩阵：S23-4 沿革注释双段并存（代码下限 4 = 图文卡口径自动合对）；自检矩阵表格行取并集；verify 节段冲突一律「先到整段保留 + 后到整段顺延改号续排」，无整段取舍。
- **改号总账**：
  - verify_ios [79] 三方占用（IT79 图文卡 / GL79 玻璃 / DC79 归档胶囊）：按合并序 IT79 留 **[79]**、玻璃改 **[80] GL80**、胶囊改 **[81] DC81**。同步面：verify 组头与全部锁名（GL79→GL80、DC79→DC81）、ALL PASS 清单补 [80][81]、MomentApp.swift 玻璃注释引用、fix_glass_blur_census.md 与 fix_diag_archive_capsule.md 组号说明、自检矩阵玻璃行（GL80）。
  - verify_rustweb §24 五方占用（玻璃 / 设置重组 / 归档胶囊 / 批五 / Web 图文卡）+ 浮动面 §25：按合并序落位——玻璃 **§24**、设置 **§25**、胶囊 **§26**、批五 **§27**、Web 图文卡 **§28**、浮动面 **§29**。同步面：各节节头 + 沿革注、文件头索引注释（§24–§29 六条全量重写）、四份报告（settings/repay/web-imgtext/web-float）文末改号落定注、胶囊报告 §26、verify 内 §26 诊断胶囊锁点名串。
- **UniFFI 导出面**：合并树对基线 `git diff -- rust/crates/ffi` 零变更，bindings 不动、契约 checksum 不受影响。
- **本机门对账**（合并树 vs 干净基线 9ab0f2b 同机实跑）：verify_ios **766 ✓ / 6 ✗**（基线 755 ✓ / 6 ✗），6 红逐字相同、全为产物缺失类（ipa/Assets.car/开屏向量/产物语言包/SG49-4 样本），tree 构建自解；verify_rustweb **163 ✓ / 14 ✗**（基线 151 ✓ / 14 ✗），14 红逐字相同、全为 dist 未构建类，构建后自解。新增 ✓ 全部来自新锁（SB-19 扩、IT79、GL80×4、DC81、SR 锁、F30-25、§24–§29 各节），无一红新增。
- **棘轮重算**（合并树实测）：CNT **406** / PRES **1408** / FLOOR **34**，与基线逐值一致、**零增量**，帽不调整。
- **构建遍数**：build-app2.sh 全遍 34 不变（bump 仅改 Info.plist 版本两键 + 关于页版本串一处）。

## 三、验证

- **tree 冒烟 / CI / ipa / Web 部署戳**：结果登记于组版回报（与 0.9.64–0.9.68 口径同：报告不再为此二次改动，以免破坏 bump 同笔不变量）。出包门 = smoke_ios.sh 全量（cargo test 全仓 → FFI 重建 → build → verify_ios 全量）全绿；组版前已核 tree 的 macho-entitle md5 = c2cf6bb7118512690c7692e0cc31014f（现行版）。
- **Web 部署**：build.sh 默认 MOMENT_SQLITE=1；部署前守卫 dist 必含 storage-worker；天气双 key staging 注入、部署后 shred；Pages API 部署 + verify_live 戳比对；CONTEXT.md 戳记同步。

## 四、装机后桥自办清单（归主线装机后自跑；用户目检项单列）

1. **home_geometry 复量三格**（同数据同屏）：组内 img→txt cardGap ≈**12**（改前 58.47）；跨组 cardGap（文卡→次组首卡，含组头）≈**51.5**（改前 58.33）；列表底部留白 ≈**20**（改前 ≈55.5）。（guide 判别格已作废——用户 2026-11-28 裁定置顶的不要动，不量不改。）
2. **玻璃实测面纱格**：与 18:19 截图同位复拍（红封面压编辑页眉钮/完成胶囊）——期望钮面明显透出图色（浅约四成、暗约三成半）；若实测明显高于账面（近 Web 五成观感），以截图/Diag 回报按实测重算面纱 m、恢复三档分差；标题胶囊压图、首页头部压封面、浮层菜单/底表压内容同判。
3. **带采样 src=pixel 终判**：编辑页滚深色封面过带翻白字/滚回浅色复黑字（桥读 surface=editor src=pixel 行 + lum 对账）；首页 surface=root src=pixel 同格；图片页采样四格不回退（surface=image defer/fallback 读数逐字形）。
4. **画廊操作条四断言**：桥景 gallery_add_append 首跑四断言全绿（块清单四点对账）；原生目检——空画廊进卡编辑态加满 2 张恰 2 图无骨架行、操作条在格网下方，退出编辑态操作条消失，再进经操作条加第 3 张同链可达。
5. **标题占位格**：title_center_geometry 四格全跑——占位格 placeholder_caret_at_block_start 应绿（|c − blockL| ≤1.0），短展示/短编辑/长截断三格不回退；用户目检新篇空标题光标在「无」字之前。
6. **图文卡空态接缝格**：竖图卡宽 == 栏宽、高 = min(栏宽/比例, 468) 钳高 cover 居中；横图卡满宽不钳；空态/加载态占位面底角与成图同位——接缝直角、无露白缺口（本批终判格）；双栏一格 + 横屏一格；混排卡/音乐骨架/画廊瓦角位回归子集。
7. **设置四栏序目检**：外观［文字大小、语言］→ 数据［备份、诊断、桥、权限、天气末位］→ 使用技巧［手势评估］→ 关于；三行点按路由与改前一致（语言→语言页、天气→天气页、手势→手势页）；桥 settings_surface_roundtrip 景 sections 断言随新串跑通。
8. **归档胶囊目检**：原生诊断页历史归档胶囊视觉平衡（左右对称、本体调大后不空）；Web 真机 WKWebView 下归档区同格。
9. **快照 drill**：snapshot_restore_drill 在删过备忘的库上连跑（计数面与恢复不复活回归抽查）。
10. **Web 真机格**：① ?rescue=1 横屏格——Safari/PWA 语境开救援面板 + 横屏救援条，目检 + 量测四边（条端不入挖孔区）；② 浮动面横屏格——逐面触发 swupd 更新条 / toast / 只读横幅 / storage-blocked / 诊断导出钮，条端不入挖孔区；③ SVG 图格——含 SVG 附件图的备忘在真机 WKWebView 中图正常解码显示（编辑器 + 列表封面）；④ Web 图文卡宽度 WebKit 终判目检一格。
