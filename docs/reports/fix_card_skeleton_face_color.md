# 卡骨架/占位面颜色统一（fix_card_skeleton_face_color）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


用户 2026-11-29 定（附截图圈图文卡图区占位、图文行图占位、画廊空瓦三处，
并明示未圈全、要求排查覆盖）：卡片类块的骨架/占位面与卡面不同色（泛灰/
泛蓝灰 patch），须统一为卡面同一变量。原生 + Web 两端同办。基线 main
1bec417（0.9.71），分支 fix/card-skeleton-face-color，只落码 + 自检、
随 0.9.72 组版。

## 一、卡面变量认定（普查先行）

- **原生编辑器内卡面** = `ContentCard` 修饰器 → `T.contentBg`
（dyn 浅 0xFFFFFF / 暗 0x202024，Web `--glass-content-bg` 实色段）。
- **原生首页卡面** = `GlassCard` 合成：`.ultraThinMaterial` 面纱 +
`T.glassTint` 罩层（浅 0xFFFFFF/0.60、暗 0x202024/0.543，统一透出 16%
的补偿值）。与编辑器卡面是**两族面**——骨架面须随各自所在卡面同源，
不许一刀切成同一个实色令牌。
- **Web 卡面变量** = `--glass-content-bg`（tokens.css 单点：基础实色
#ffffff/#202024；@supports backdrop-filter 段同变量转 rgba 0.84 半透，
与原生面纱+罩层合成等价）。编辑器卡与首页.img-card 同引此变量。

占位旧令牌：`T.fillSubtle`（黑 3%/白 4% 叠备忘底 → 浅色下呈蓝灰，
即截图 patch 的成因）、`T.fillSubtle2`、`T.borderSoft`（边色令牌被借作
面色）、`T.pressBg`（按下态令牌被借作占位面，属误用）。

## 二、普查全表（原生，MomentApp.swift @1bec417 行号）

| 面 | 改前供色 | 与卡面差 | 改后 |
|---|---|---|---|
| ItemImageView 占位（加载/失败）——画廊瓦、链接卡封面、附件单图三处调用（编辑器族） | fillSubtle | 灰 patch | `T.contentBg`（默认支） |
| ItemImageView 占位——首页方卡封面、首页行卡封面两处调用（玻璃族） | fillSubtle | 灰 patch | `GlassCompositeFace` 玻璃合成（glassFace: true） |
| ImgTextBlockView 图区占位（高 160） | fillSubtle | 灰 patch | `T.contentBg` |
| ImgTextBlockView 图半：加载/失败 | pressBg（误用） | 灰 patch | `T.contentBg` |
| ImgTextBlockView 图半：空态 | fillSubtle | 灰 patch | `T.contentBg` |
| GalleryBlockView 空瓦 ×2 | fillSubtle / fillSubtle2 双底交替 | 蓝灰 patch ×2 | 两瓦同引 `T.contentBg`（交替退役） |
| GalleryBlockView 操作条（addBar） | fillSubtle | 灰 patch | `T.contentBg`【决定②】 |
| CardBlockView 链接/音乐卡封面衬底（未成图期间） | borderSoft | 边色作面色 | `T.contentBg` |
| CardBlockView 音乐骨架封面 | borderSoft | 同上 | `T.contentBg` |
| VideoBlockView 加载面 / 失败面 | borderSoft | 同上 | `T.contentBg` |

合规/判外（逐项查实、不动）：
- ImageBlockView 空态 = glassCard 本体（即玻璃卡面合成）✓；加载/失败
无面填充（spinner/文案直挂）——无面即无错色。
- CardBlockView/AttachmentRow 各成卡面 = contentCard ✓；首页幽灵叠卡
已引 contentBg ✓（叠卡为实色装饰面、非占位面，不在本令射程）。
- **骨架文字线**（音乐骨架三线，原生 borderSoft / Web --border-color
脉冲）**不改**【决定①】：线是面上的字形占位、非面本身；改同面色则
骨架不可见、加载读性全失。
- MdImageView 占位 fillSubtle **判外**【决定③】：MD 行内嵌图、非卡类
块、无卡面对照面；为全文件唯一保留的 fillSubtle 面消费点，SK89-6
以「恰 1 处且在 MdImageView 段内」入锁、圈定射程。
- MD 表格 cardBg、代码 codeBg、引用 quoteBg = 内容面专令，非骨架。
- borderSoft 作边框/分隔线/渐变线的全部用法、斜杠链接输入框
fillSubtle 底（输入面）、设置/诊断等非卡类页面 = 非骨架面，不动。
- fillSubtle 本体保留（斜杠输入框消费）；**fillSubtle2 改后两端零消费，
按尾巴清零规矩删除**（原生令牌 + Web --fill-subtle-2 浅/深两定义 +
.gallery-empty-tile.alt 背景规则），grep 零残留（仅沿革注释提及）。

## 三、普查全表（Web）

| 面 | 改前 | 改后 |
|---|---|---|
|.itc-placeholder（图文卡图区） | var(--fill-subtle) | var(--glass-content-bg) |
|.itr-img（图文行图区） | var(--fill-subtle) | var(--glass-content-bg) |
|.gallery-empty-tile /.alt | --fill-subtle / --fill-subtle-2 | 两瓦同引 --glass-content-bg（.alt 背景规则退役） |
|.gallery-add-bar | var(--fill-subtle) | var(--glass-content-bg)【决定②】 |
|.lkc-cover（链接卡封面衬底） | var(--border-color) | var(--glass-content-bg) |
|.link-card-skeleton-cover | --border-color + 脉冲动画 | --glass-content-bg、退出脉冲（线保留脉冲，决定①配套） |
|.img-cover（首页封面衬底，base.css） | var(--border-color) | var(--glass-content-bg) |

合规：.link-card-skeleton 本体、.atomic-placeholder（图块/视频/附件占位
共用）、.img-card 本体已引 --glass-content-bg ✓；Web 画廊有图瓦为
BlobMedia/img、无占位面（透明、几何预留），无错色可改；导出面
export.rs 的自带 CSS 不在本线范围（其 --fill-subtle 为导出文档独立
令牌系）。

## 四、改判沿革与判断项

- 本令覆盖 fillSubtle 族「图文行图区/空瓦底」的旧令牌口径（令牌注释
已同步改写：fillSubtle 现只供斜杠链接输入框；borderSoft 注释改判为
边色/分隔/骨架线条）。
- pressBg 退出占位面：其本义为按下/选中态（编辑器行 .background、
画廊选中瓦条件 .fill 的瞬时反馈），借作静态占位面属误用，本批收口
后其静态面消费清零（SK89-6 锁 `.fill(T.pressBg)` 直填形为零；条件
式按下/选中消费为本义、不在锁面）。
- 【决定①】骨架线条保留旧色：定性为字形占位非面。Web 骨架封面原与线
共用脉冲，封面改判后退出脉冲、线保留——两侧读性分工以 §33/SK89-5
入锁。
- 【决定②】画廊操作条纳入口径：条与空瓦同属画廊块「未成图呈现面」
族、同截图 patch 观感，父任务普查面明列「操作条区」，故同收卡面
变量；若用户终判条应异色，一词可翻（单点改回）。
- 【决定③】MdImageView 判外：非卡类块。若用户要求 MD 嵌图占位也随
篇面收口，属另一口径（篇面非卡面），不在本令射程。

## 五、落点

原生（MomentApp.swift）：
- `ItemImageView` 新增 `glassFace: Bool = false` 面族参数：默认支引
`T.contentBg`；首页两调用点（squareImageCard、memoRow）传 true 走
玻璃合成。面族由调用点按所在卡面声明、视图不自判。
- **玻璃合成抽单点**：新增 `GlassCompositeFace<S: Shape>`（面纱 +
罩层 overlay、control 三元分派），`GlassCard` 本体改委托该件、
ItemImageView 玻璃支同引。动因：初版占位内手写第二份玻璃栈触发
GL80-1/GL80-4（玻璃栈单点纪律）——抽件后全 App Material 采样层仍
恰 2 处（本件 + OverlayCard）、罩层令牌消费仍恰 1 处，**GL80 全组
零迁移保绿**（GCSEG 段界恰含本件）。合成形态与旧 GlassCard 内联式
逐项等价（同形、同填充、同序）。
- ImgTextBlockView 三面、GalleryBlockView 空瓦 + 操作条、CardBlockView
封面衬底 + 骨架封面、VideoBlockView 两面：逐面改引 `T.contentBg`，
沿革注释随面落。
- 令牌：fillSubtle2 删除；fillSubtle/borderSoft 注释改判。

Web（styles/）：editor.css 五面 + base.css.img-cover 改引
--glass-content-bg；tokens.css 删 --fill-subtle-2 两定义；注释沿革
同步。几何/圆角/接缝（统一值 4 等）一字未动，只改供色来源。

## 六、断言与负对照

- verify_ios 新增 **[89] SK89**（0.9.72 组版改号，原 [87]；花括号配平段提取）：SK89-1 ItemImageView
双支 + 玻璃合成单点（GlassCompositeFace 配方 + GlassCard 委托）；
SK89-2 图文卡三面；SK89-3 画廊瓦 + 操作条；SK89-4 视频两面；
SK89-5 链接卡封面/衬底 + 骨架线分工（borderSoft 恰 3 = 三线）；
SK89-6 散写灰全域清零（fillSubtle 恰 1 处且在 MdImageView 段内、
pressBg.fill 零、fillSubtle2 零）。IX83-5 随改判迁移（fillSubtle →
contentBg 口径、带沿革注）。ALL PASS 清单补 [89]（组版改号后）。
- verify_rustweb 新增 **§33**：七面逐条锁 background 变量身份 + 旧供色
零残留 + 封面退出脉冲/线条保留脉冲分工 + --fill-subtle-2 退役清零。
- **负对照已验**：原生空瓦改回 fillSubtle → SK89-3/6 恰红；Web
.itr-img 改回 --fill-subtle → §33 点名该面恰红；还原后复绿。
- 本机对账：verify_ios 781 ✓（基线 780 + SK89 净增 1）/ 红 6 = 基线
产物缺失类逐字同集；verify_rustweb 167 ✓（基线 166 + §33）/ 红 14
= 基线 dist 缺失类逐字同集。[73] 棘轮 CNT/PRES/FLOOR 零增量。

## 七、装机采样格（留格）

- 原生像素终判登记 plan_selftest_coverage.md **EDT-67**（编辑表）+
§7 像素取色行：0.9.72 装机后桥截图逐面采样——编辑器各面比
contentBg 实色、首页封面加载面比玻璃合成、深浅两态、无 patch 残留。
本机无截图面，本线不冒充像素结论；供色同源性由 SK89 结构锁在构建
期成立（同一令牌/同一合成件引用 ⇒ 同源为构造性事实，待采样格证
栅格化层无意外）。
- Web 探针同理：§33 锁变量身份（同变量引用 ⇒ 计算值同值、构造性
成立）；tree 浏览器对占位面 getComputedStyle 取色与卡面同值断言
随 0.9.72 部署后在 tree 抽验补格（本线未部署、不先行声称）。

## 八、留账

- EDT-67 装机采样未跑（随 0.9.72）。
- Web tree 探针取色格未跑（随部署）。
- 决定①②③为本线判断项，已显著标注，待用户/主线终判；②③翻判均为
单点小改。
- 与 fix/image-direct-add 线同域不同面：本线只动供色，彼线管分流与
文案；若组版时同文件相遇，按各自落点对账（本线未动任何文案与
分流代码）。
