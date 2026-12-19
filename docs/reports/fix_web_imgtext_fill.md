# Web 图文卡满宽同查 + 统一根治报告

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


- 日期：2026-11-28
- 分支：fix/web-imgtext-fill（基线 main 9ab0f2b，独立 worktree）
- 背景：原生图文卡「没铺满」已定因办结（fix/imgtextcard-fill-corners，0c6f7bf：旧形高钳反算宽、竖图缩至约 78%；修法 = 卡满宽单点 + 图高按实测卡宽派生 min(卡宽×图高/图宽, 468) + cover，用户补定 468 钳与原高口径不动）。用户指示 Web 同查统一修，不许拿纸面对账关账、以浏览器实测为准。
- 结论先行：**Web 的宽度缺陷在 Chromium 口径四形态实测不复现**（位图卡全满，见 §1）；但深挖命中一个同面真缺陷——**SVG 附件图在编辑器全形态永不解码、图区高塌为 0**（定因 proven，见 §2），已根治。另把卡满宽由「块级默认副产品」提升为显式单点声明，与原生「满宽单点」口径对齐（§3）。只落码 + tree 回归，不部署，随下批 Web 合并上线。

## 1. 实测账（基线 9ab0f2b，tree Chromium headless shell 1255）

探针：tests/probe_itc_fill.mjs（本批新增，已登记 run_all_tests 与 TESTING.md）。夹具 = 一篇备忘含五张图文卡（竖图 900×1600、横图 1600×900、方图 1000×1000、小图 200×150、SVG 800×600，均以附件字节入 IDB）+ 一张图文行（横图）作对照，经备份 ZIP 导入通道（设置 → 备份与恢复 → #file-import）种入。四形态逐卡量测：卡宽 vs .blk-wrap 栏宽（gapL/gapR）、图区宽高、img 宽高、自然尺寸、解码状态。

| 形态 | 视口/栏宽 | 位图四卡 | SVG 卡 |
|---|---|---|---|
| 窄屏 | 393×852 / 361 | 卡宽 == 栏宽（gap 0/0）、图宽 == 图区宽、图高逐值 == min(栏宽×比, 468)：竖 468（钳）、横 203.1、方 361、小 270.8 | 宽满、高 **0**、nat 0×0 |
| 横屏 | 852×393 / 820 | 同上全满；竖/方图高 468（钳） | 宽满、高 **0** |
| 宽屏流式双栏 | 1280×800 / 601.5 | 同上全满；竖 468（钳）、横 338.3、方 468（钳）、小 451.1 | 宽满、高 **0** |
| 宽屏独立双栏 | 1280×800 / 590.7 | 同上全满；竖 468（钳）、横 332.1、方 468（钳）、小 443.0 | 宽满、高 **0** |

补充量测：

- 冷启首帧（图片未解码瞬间采样）：五卡卡宽/图区宽/img 宽仍逐值满宽、gap 0——图片固有尺寸未加载完不塌宽（imgsize 预留几何在位）。
- 小图（200×150）按 cover 语义放大铺满图区宽、高按比例 270.8/451.1/443.0，与原生「cover 铺满」同规。
- 图文行对照：四形态断言全过（行宽 == 栏宽、img 解码且尺寸 >0），其布局与图文卡无关、本批未动。

候选深挖逐项销账：① wrap 包含块——.blk-wrap 为普通块级、无收缩语境，实测栏宽即视口减页面内边距/双栏分栏宽，卡宽逐值跟随；② 解码时序——首帧采样已证不塌；③ 双栏栏宽派生——流式/独立两形态均实测、均满；④ **图片固有尺寸不可得**——命中：SVG 的自然尺寸恒 0×0（见 §2）。

定级：宽度缺陷「Chromium 口径不复现」为 **proven**（四形态 × 五卡 × 首帧/载入后双时点全量量测）。机理上亦自洽：CSS 的 `max-height` 不反算宽度（与原生 SwiftUI 旧形的钳制语义不同），原生病的成因在 Web 无对应物。WebKit 口径未测（tree 无 WebKit 通道）——但本批根治面（§2 的 MIME 修复）对 WebKit 同样成立（SVG 作图像资源须 XML MIME 为规范级要求），宽度结论的 WebKit 终判留真机目检，不以 Chromium 绿冒充。

## 2. 真缺陷定因：SVG 附件图永不解码（proven）

- 现象：SVG 字节的附件图在编辑器内宽满但高 0、图不可见；同一 SVG 在列表封面可正常显示。
- 定因：编辑器图片呈现共用 BlobMedia（blocks.rs），其 Blob URL 经 `idb::blob_url`（idb.rs）以**无 MIME 类型**的 Blob 构造。位图格式浏览器靠字节嗅探可解码，SVG 是文本格式、无类型 Blob 不被嗅探为图像——Chromium 直接不解码（natural 0×0）。idb.rs 中 `blob_url_typed` 的注释早已写明此理（「带 MIME 的 Blob URL——SVG 等文本格式图片必需」），且列表封面（D-21）已用 typed 版；编辑器共用面漏用，属同一机制两处消费一处落空。
- 决定性实验：tests/probe_svg_blob.mjs（本批新增）——同页同 SVG 字节：无类型 Blob URL → 不解码（nat 0×0、complete=true、error）；typed `image/svg+xml` → 立即解码 800×600。单变量对照，机理 proven。
- 影响面：全部 BlobMedia 呈现点——独立图块、gallery、附件图、图文行、图文卡（图文卡只是本次同查的入口）。

## 3. 根治（两件）

1. **SVG 走 typed Blob URL（根源单点）**：imgsize.rs 新增 `pub fn is_svg(bytes)`——字节级嗅探（去 BOM/前导空白后 `<svg` 起头（带边界字节校验防 `<svgx` 伪命中）、或 `<?xml` 起头且前 1024 字节内含 `<svg`），含单测 `svg_sniff`（四正例/四反例）。blocks.rs 的 BlobMedia 建 URL 单点分流：SVG 字节走 `idb::blob_url_typed(&bytes, "image/svg+xml")`，位图仍走无类型（嗅探可靠、D-22 已实证，行为不变）。
2. **卡满宽显式单点**：editor.css `.img-text-card` 补 `width: 100%;`。此前满宽是「块级 div 默认行为」的副产品——实测虽满，但口径上与兄弟规则（.img-text-row、.itc-text 均显式 width:100%）不一致，且一旦卡被置入收缩语境（如 flex 子项）即会重演原生同型病。改后满宽是声明式单点规则，与原生「卡满宽单点」同构。468 钳、cover、占位高 160 均原值未动（用户补定口径）。

## 4. 两端对齐表（原生 0c6f7bf ↔ Web 本批）

| 项 | 原生 | Web | 同规同值 |
|---|---|---|---|
| 卡宽 | 满宽帧单点（frame maxWidth） | `width: 100%` 显式单点（editor.css） | ✓ 同规（声明式满宽） |
| 图高派生 | min(实测卡宽 × 图高/图宽, 468) | min(图区宽 × 自然高宽比, 468)（CSS aspect-ratio + max-height，实测逐值合） | ✓ 同式同值 |
| 高钳 | 468 | 468（.img-text-media 与其 img 双处同值） | ✓ |
| 填充 | cover（.fill + 裁切） | object-fit: cover | ✓ |
| 空态占位高 | 160 | 160 | ✓ |
| SVG 附件图 | 原生图像管线自理（不经 Blob URL） | typed Blob URL（本批根治） | 平台差异：缺陷为 Web Blob 机制特有，原生无对应物 |

## 5. 验证账

- probe_itc_fill：基线 65 pass / 8 fail（红恰为 SVG 四形态解码+高度 8 项）→ 修复后 **73 pass / 0 fail**（SVG 图高逐值：窄屏 269.3、横屏 468 钳、流式 451.1、独立 443.3）。
- probe_svg_blob：修复前对照实验定因（无类型不解码 / typed 解码），作为常驻判据保留。
- cargo test -p moment-web（tree）：**87 passed**（含新增 svg_sniff）。
- verify_rustweb：新增 **§24 图文卡满宽与 SVG 解码锁**（卡 width:100% 显式 / 图区 468 钳双处同值 / img 几何四件（width/height 100% + cover + block）/ BlobMedia SVG typed 恰一处 + is_svg 在位），全量 ALL PASS。注：补丁债批五分支亦占用 §24 号，合并时按先例后到者改号。
- 负对照（均实做、红点名准确）：
  - NC1 摘卡 width:100% → §24 红。**首轮 NC1 曾假绿**——判据裸串 `width: 100%;` 命中同规则 `max-width: 100%;` 子串；已改判据为声明边界锚定（卡 `'; width: 100%;'`、图区 wrap `'{ width: 100%;'`）并在 §24 注释登记此坑，复跑恰红。
  - NC2 改 MIME 串 image/svg+xml → image/svg → §24「typed 须恰一处」红。
  - 两 NC 后文件逐字节复原、终验 ALL PASS。
- 回归：probe_img_reserve 对新 dist 实断言 16 项全过（其基线对照臂因同 dist 充当基线、「基线应 20/20 解码」前提不成立而红 1 项——对照臂口径问题、非产品回归；双角色服务同 dist 时该臂不可判读，如实登记）。
- 落盘回读：探针 B 段导入 → C 段同 profile 重开备忘，五卡几何逐值与 B 段一致（宽/高/nat 全等），回读面无漂移。
- 截图账（tree /tmp）：itc_a_narrow.png / itc_b_landscape.png / itc_c_wide_flow.png / itc_d_wide_indep.png（修复后四形态）。

## 6. 改动清单

- rust/apps/web/styles/editor.css：.img-text-card 补 width: 100%（+注释）。
- rust/apps/web/src/imgsize.rs：新增 is_svg + 单测。
- rust/apps/web/src/blocks.rs：BlobMedia 建 URL 单点按 is_svg 分流 typed。
- scripts/verify_rustweb.sh：新增 §24。
- tests/probe_itc_fill.mjs、tests/probe_svg_blob.mjs：新增探针；tests/run_all_tests.sh 登记；TESTING.md 登记一行。

- **合并改号落定（0.9.69 组版）**：本线 verify_rustweb 锁自带号 §24，合并时 §24 玻璃 / §25 设置 / §26 胶囊 / §27 批五先到、本锁改号 **§28**（脚本节头与索引注释已同步）；文中 §24 指本线锁处一律以 §28 读。
