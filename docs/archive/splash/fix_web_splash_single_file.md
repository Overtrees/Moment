# fix_web_splash_single_file —— 开屏单源收拢（视觉复刻原生、贴合 Rust Web 惯例）

> 状态：证据层历史记录 · 最近核对 2026-12-06（2026-12-06 主干合并批补标注）

用户定案（2026-12-02 两令，后令覆盖先令冲突处）：开屏收回单一职责、
单一事实源——按 Rust Web 自身的做法贴合做，不再返工。目标是**视觉
复刻原生开屏**，不是代码结构移植；恐龙开屏的单点自包含形态为参照
（背景即页面本身、动效骑其上、一处可读全貌）。

基线：feat/web-splash-rust-page @ b93fd60b（生产 b430b1953f，用户真
机实测上下带仍平色 (54,148,246)，未结案——本批不预设带子已治，见 §7
判读表）。

**部署状态：未部署。** 按定调，报告先交主线过目、主线点头才部署；
生产仍为 b430b1953f，其归档留底在 moment-ab/tools/releases/
b430b1953f（已实存核对）。

## 一、贴合对齐表（落码前通读既有页面标准做法后交齐）

参照面：App 组件结构（main.rs）、list/settings 等页面的挂载与根色
交接、styles 全局样式打包口径（build.rs OUT_DIR 剥注释副本、CSS
常量拼接序 tokens→base→editor→panels→splash）。

| 开屏的面 | 参照的既有页面做法 | 同形? |
|---|---|---|
| 组件与相位状态 | 各页 = 独立 .rs 组件（list.rs/settings.rs 同形态），App 以信号相位条件挂载（page/selected 驱动）；页面不自管根色 | ✅ SplashPage 在 splash.rs、App 以 splash_phase 挂载/卸载，与各页同形 |
| 根色交接 | 全站唯一写者 = App 派生 effect → apply_root_bg 共用单点；页面只提供状态、不直写根 | ✅ 退出同拍派生翻 apply_root_bg，本批未改它、未造分发变体；开屏期渐变态是根机制的另一取值（背景 = 渐变），写者 splash::apply_root_gradient 由派生 effect 调用 |
| 样式 | styles/*.css 全局表分节、组件内无内联样式（动态值走变量/类） | ✅ splash.css 保留为全局表开屏分节（上一令「并入 rs」作废，改判依据 = 贴合 Rust Web 惯例：本仓无任何页面把样式塞进 .rs） |
| 规格常量 | 各页规格常量居其组件 .rs（editor 尤甚） | ✅ 渐变/衔接/脸图常量自 splash_art.rs 并入 splash.rs 单源（本批收拢点） |
| 监听清理 | 具名清理槽 + 同步摘除（编辑器 __mnSchemeCleanup/__mnEdScroll 同口径） | ✅ __mnSplashFgCleanup + use_drop 同步清理（b430 已落，本批未动） |
| 静态背板 | index.html = gen-index 生成产物、禁手改；背板是 WASM 前首帧的同值预绘 | ✅ 生成器保留（管整个 index 非开屏专属）；背板渐变改自 splash.rs 常量读取派生（见 §三） |

不同形处：仅一处且为开屏固有——开屏期根背景是渐变形态（其余页面
为单值色或无），这是「背景只是取值不同」的同一机制，不是第二套
结构；写者归开屏文件、交接归共用单点，已如上对齐。

## 二、与上一版（b430）结构差异总账

| 面 | b430 形态 | 本批形态 |
|---|---|---|
| 渐变/衔接/脸图常量 | 独立生成文件 splash_art.rs（gen-index 写出、禁手改） | splash.rs 内常量单源（手维护）；splash_art.rs **删除** |
| 开屏期根渐变写者 | main.rs 内 apply_root_gradient（开屏专属段寄居根机制文件） | 迁回 splash.rs；main.rs 派生 effect 只留调用点 `splash::apply_root_gradient()` |
| 静态背板渐变数值 | gen-index 自原生矢量 JSON 派生、同时写进 index 与 splash_art（生成器是数值源） | gen-index **自 splash.rs 常量读取**派生背板；原生矢量派生值降为 --check 对账面（逐字不等即红） |
| gen-index 产物 | index.html + splash_art.rs 两件 | 只剩 index.html 一件（--apply 不再写 splash_art.rs） |
| 样式 | styles/splash.css 全局分节 | **不变**（改判：贴合惯例保留） |
| 时序/交接/清理 | 500ms+1s、退出 = 动效结束 ∧ boot_ready、apply_root_bg 交接、fg 具名清理 | **逐值不变**（行为等价底线） |

main.rs 净减 76 行（3820 → 3744）；splash.rs 257 → 360 行（常量与
根渐变写者迁入）；index.html 与 b430 **逐字节相同**（背板取数源换
人、数值未动，--check 实证）。

## 三、落码清单

1. `rust/apps/web/src/splash.rs`：文件头改写为单源声明；新增常量
   SPLASH_GRADIENT_LIGHT/DARK、SPLASH_JOIN_LIGHT/DARK（逐值搬运）；
   SPLASH_SVG_HTML 自 splash_art.rs 原样并入（文末）；apply_root_
   gradient 自 main.rs 迁入（函数体逐值不变，仅常量改本文件直读、
   根助手改 crate:: 前缀）。
2. `rust/apps/web/src/splash_art.rs`：**删除**（git 历史可溯）。
3. `rust/apps/web/src/main.rs`：删 `mod splash_art;`；删 apply_root_
   gradient 整段（文档注释 + 函数，−80/+4）；派生 effect 调用点改
   `splash::apply_root_gradient()`。
4. `rust/tools/gen-index`：main.rs 重写产物面——新增 SplashConsts
   读取（自 splash.rs 提取四常量字面量、缺失即 panic 停产）、
   build_root_fragment 改用读取值、build_splash_art 整删、--apply
   只写 index.html、--check = index 逐字节 + Δ≤1 + 「splash.rs 常量
   ↔ 原生矢量派生值逐字同值」单源断言；vector.rs 的 splash_art_
   path 改 splash_rs_path。face.rs 仅 --report 仍用（包含性量测）。
5. `rust/apps/web/build.sh`：溯源门注释改指新单源（门本体不变：
   build 前 --check）。
6. `scripts/verify_rustweb.sh` §51 等强改判：art 规格常量改自
   splash.rs 读 + splash_art.rs 不得存在（存在即红）；apply_root_
   gradient/body 持渐变等 token 改锁 splash.rs；main.rs 锁改
   「只留调用点」+ mod/use/路径形态零残留负锁；§8 归因注补并入
   沿革（字节面不变、预算不动）。
7. `tests/smoke-rustweb-misc.mjs`：注释改指 splash.rs（行为不变）。

## 四、视觉规格对照表（原生开屏 ↔ Web 落点）

| 原生规格 | Web 落点 | 值 |
|---|---|---|
| 浅色背景渐变（原生矢量轴） | splash.rs SPLASH_GRADIENT_LIGHT + 背板同值 | linear-gradient(-14.2262deg, #1462C4 0.044% … #3898F8 100%)，与矢量源数值验证 Δ=0.0004 |
| 深色背景 = 近黑灰阶 | SPLASH_GRADIENT_DARK + splash.css 深色脸切换 | #131315 → #29292B |
| 图标（logo 矢量 + 呼吸） | SPLASH_SVG_HTML 脸画布（viewBox 1179×2556、slice 全铺）+ splash.css 呼吸动画 | 500ms 静止 + 1s progress（46% 回弹 1.035、cubic-bezier(0.4,0,0.2,1)） |
| 标语「此刻，值得被记住。」（五语随语言包的脸图字形） | 脸画布标语字形（fg 锚 (0.5, 0.69)、宽视口封顶重锚） | 浅色 fill #FFFFFF / 深色 #F5F5F7（splash.css） |
| 驻留节奏 | 退出 = 动效结束 ∧ boot_ready、260ms ease-out 淡出、减动效即时退 | **有意分叉明示**：Web 总时长 ≈1.5s 含就绪（原生驻留口径不同，2026-12-01 定案分叉不动） |
| 背景铺满 | body 持根渐变 + 背板同值预绘 + cover（viewport-fit=cover） | body 根模型（用户定案，本批不动） |

## 五、验证账（一次完整链）

- gen-index --check：✓ index 逐字节一致、Δ=0.0004、单源同值。
- cargo check（moment-web + moment-gen-index，wasm32）：✓ 零 error
  （警告为存量面）。
- 完整构建 build.sh（带旗标生产口径）：✓ dist ready，主 wasm
  **4,364,300 B = b430 逐值相同**（常量搬家不改字节面）；§8 预算
  4,385,049 不动、未触顶。
- verify_rustweb：**213 项 ALL PASS**（exit 0），§51 新锁面全过。
- probe_splash_replica：**ALL PASS**（含 S12 body 渐变在位/html
  透明、S12d 宽视口 fg 封顶）。
- probe_splash_frames：**ALL PASS**（定版样本 convT−exitT = 8/8ms、
  违规计数全 0）。量法注记：本机并行线负载下曾测得 ~90ms 样本，
  以归档 b430 dist 同机对照复测亦同签名（light 83ms 红/dark 过）
  ——同拍容差 50ms 在高负载下为环境量法面、非本批回归（双 dist
  同签名 + 低负载样本双双 8ms 为据）；探针判据未动。
- smoke-rustweb-misc：**ALL PASS**（ERRORS: none；须外部伺服
  8096，与既有口径同）。

## 六、负对照（如实账）

1. 第二份渐变数值：splash.rs 常量改一位（#3898F8 → #3898F9）→
   gen-index --check **exit 1**（index 不一致 + 单源断裂双行）；
   改回即绿。证明背板只认 splash.rs 单源、无第二数值藏身处。
2. 旧五文件形态：自 git 复原 splash_art.rs → verify §51 **恰 1
   红**（存在性锁）；删回即 213 全绿。

## 七、真机判读表（部署后、用户冷启截图终判，本批不自结案）

| 读数 | 判 |
|---|---|
| 顶带呈渐变上边缘场值、底带呈下边缘深值 (21,100,199) 近域 | 全治结案 |
| 仍平色 (54,148,246) | 未治——如实报，不预设下一修法 |

## 八、文件账汇总

改 7 删 1：splash.rs（+119 行面）、main.rs（−76 净）、gen-index
main.rs/vector.rs、build.sh、verify_rustweb.sh、smoke-rustweb-misc
.mjs、报告本文件新增；splash_art.rs 删除。index.html、splash.css、
dist 产物数值面与 b430 全等。
