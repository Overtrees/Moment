# Web 画廊追加入口改操作条（fix_web_gallery_add_bar）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


线：`fix/web-gallery-add-bar`（worktree `~/workspace/Moment-webaddbar`，基线 main `9ab0f2b`）。用户 2026-11-28 18:45 定案：Web 端与原生同改——格网内添加瓦退役、改格网下方整宽操作条，随下批 Web 部署。**本线只落码 + tree 回归，不部署**（部署随下批 Web 与补丁债批五合并后由主线统一走；与同日 SQLITE 恢复部署严格分开，未混入）。

背景：原生同型已定因办结（fix/gallery-skeleton-spawn，提交 fb54495）：格网内添加瓦与空态骨架瓦同形，2 张图占满首行后添加瓦独占格网新行、形如多出一张空骨架卡；原生报告 §4 登记了 Web 同型（blocks.rs 格网内瓦、编辑态门）。Web 瓦为同日 fix_web_gallery_add 所加（有图态原无任何添加入口的根治），形态问题随本次改判一并收口，添加链本身不动。

## §1 落码（四文件 + 一探针）

- **blocks.rs**：非空 gallery 分支删除格网内添加瓦（`gallery-empty-tile gallery-add-tile`），格网只承载图片本体；格网下方（同 `.atomic` 内、格网之外）新增操作条 `div.gallery-add-bar`（图标 + `media.gallery_add` 文案），呈现门 `if card_editing`——本分支 items 非空恒成立，呈现门与原生 `addEntryShown`（`editing && !items.isEmpty`）同义。空态分支（双占位瓦）逐字未动。
- **styles/editor.css**（全局样式表、无内联）：新增 `.gallery-add-bar` 规则——整宽 flex 居中条，`min-height: 44px`、`margin-top: var(--media-gap)`、底 `var(--fill-subtle)`、圆角 `var(--radius-22)`、前景 `var(--text-secondary)`；子元素 `.gallery-add-bar-icon` / `.gallery-add-bar-label`（`var(--font-12)`）。
- **editor/js/editor.js**（点击桥）：gallery 编辑态分支首位新增 `.gallery-add-bar` 路由——整条直发 `cardPick galleryAdd`（index=None 追加），与空态瓦同链同 op；右 15% 插段区判定对操作条让路（`&& !t.closest('.gallery-add-bar')`，条整条可点、与原生整条命中同口径）；格网非图区兜底注释沿革更新。`galleryAdd` 发送由 2 处变 3 处（空态瓦 / 操作条 / 格网兜底）。
- **scripts/verify_rustweb.sh §23 改判**：见 §3。
- **tests/probe_gallery_add_bar.mjs**（新增）：tree 回归探针，见 §4。未挂 run_all_tests 名单（门禁名单变更不在本线范围）。

消费链零改动：dispatch `cardPick galleryAdd` → `MediaReq::GalleryPick{index: None}` → ops `handle_media_files` 追加、三 input 选后复位等既有行为逐式不变（§23 复位锁保持原样全绿）。

## §2 与原生形态逐项对齐表

| 项 | 原生 addBar（fb54495） | Web 操作条（本线） |
|---|---|---|
| 位置 | 格网下方、VStack 内格网之后 | 格网下方、`.atomic` 内格网之后（不在 `.gallery-grid` 内，探针实证） |
| 呈现门 | `editing && !items.isEmpty` | `card_editing`（非空分支内恒非空，同义；空态编辑态实测无条） |
| 整宽 | `frame(maxWidth: .infinity)` | flex 条块级整宽（实测条宽 = 格网宽 361.0） |
| 高度 | `minHeight 44`（生长式，DT36） | `min-height: 44px`（实测恰 44.0；44px 为原生 minHeight 44 的 Web 等值，.bg-remove 同值先例） |
| 与格网间距 | VStack spacing = gridGap（4） | `margin-top: var(--media-gap)`（4px 单令牌；实测条顶 − 格网底 = 4.0） |
| 底色 / 圆角 | fillSubtle / Radius.cardS（22） | `var(--fill-subtle)` / `var(--radius-22)` |
| 前景 | textSecondary | `var(--text-secondary)` |
| 图标 + 文案 | photo 图标 f15 + `media.gallery_add` f12，HStack 间距 6 | svg image 图标 15 + 同键文案 `var(--font-12)`，`gap: 6px`（.bg-remove 行内间隙同值） |
| 点按消费 | 同一对赋值直达 add 链（applyGalleryAdd 尾附） | 点击桥同发 `cardPick galleryAdd` → GalleryPick{index: None} 尾附 |
| 非编辑态 | 不露 | 不露（探针实证退出编辑态条消失） |

## §3 断言改判（verify_rustweb §23）与负对照

§23 锁由「添加瓦在位」改判为五件事：瓦形零残留（`gallery-add-tile` 在 web src/styles 全域 grep 归零）、操作条形态/呈现门（blocks.rs `.gallery-add-bar` 恰一处 + `grep -B4` 挂 `if card_editing`、CSS 规则串锁 min-height 44px 与 margin-top 走令牌）、路由同源（galleryAdd 恰 3 发、操作条分支 -A2 内含 galleryAdd、右区让路串在位、格网兜底在位）、三 input 复位（原样）、几何令牌（`--media-gap` 定义恰一、消费由 2 改 3——新增条 margin-top 一处；36px 零残留等原样）。

实跑：本线 dist（本地默认旗标构建，AF `ce5e1bf49b`，仅供回归未部署）下 **VERIFY RUSTWEB ALL PASS**（含 §23 与 dist 级锁）。

负对照（/tmp 变异副本抽 §23 实跑，两组恰红）：
- NC-A 复活添加瓦（条类名改回 `gallery-empty-tile gallery-add-tile`）→ 红三条：瓦零残留、操作条恰一处、呈现门。
- NC-B 摘呈现门（条的 `if card_editing` 改 `if true`）→ 红一条：呈现门。

编译级自检：`cargo check -p moment-web` 通过（仅存量警告）。

## §4 tree 回归证据（Chromium 口径）

探针 `tests/probe_gallery_add_bar.mjs`，tree Chromium（headless shell 1255、移动视口 393×852、CDP 真实触摸 + touchscreen.tap 真点），本线 dist 静态服务（tree `/data/home/webaddbar/dist`，serve_headers 8097）。夹具 = 备份 ZIP 导入（段 / 空画廊 / 段），全程真 tap：

- 基线块清单 `[gab-p1:paragraph, gab-gal:gallery, gab-p2:paragraph]`；空态双占位瓦在位、无操作条；长按菜单→编辑入态后空态仍无条（呈现门含非空，实证）。
- 点空瓦（空态入口原链）→ 选图 → items=1 落盘；操作条出现且不在格网内、格网恰 1 图。
- 点操作条 → 选图 → items=2（尾附序恒定）；**首行满后格网仍恰 2 图、格网子元素全为 IMG（无第三行瓦形物）**；操作条仍在且位于格网下方（条顶 580.2 ≥ 格网底 576.2，间距实测 4.0）、条高 44.0、条宽 = 格网宽 361.0。
- 再点操作条 → items=3（前缀恒定）；条仍在、格网恰 3 图。
- 点卡外退出编辑态 → 操作条消失、3 图仍在。
- 终局块清单与基线逐值恒等（**块数恒等断言 Web 实测面**，与原生 EDT-63 扩断言同款）。

结果：**24 断言 ALL PASS**（probe.log 存 tree `/data/home/webaddbar/probe.log`）。

## §5 结论分级与交付注记

- **proven**：瓦退役零残留（grep + §23 锁 + 负对照）、操作条呈现门/形态/路由（源码锁 + tree 真 tap 全程）、块清单恒等与尾附序（IDB 落盘回读实测）、空态入口与消费链未动（同链同 op + §23 复位锁全绿）。
- **口径注记**：回归为 tree Chromium 口径，真机 WebKit 终判归下批部署后主线复测面（与既往 Web 批同规）。
- **部署待主线合并**：本分支与补丁债批五同为 Web 待合并面，合并时注意文件交叠——本线动 `rust/apps/web/src/blocks.rs`、`rust/apps/web/src/editor/js/（W1 六拆，时为 editor.js）`、`rust/apps/web/styles/editor.css`、`scripts/verify_rustweb.sh`、新增 `tests/probe_gallery_add_bar.mjs`；批五若同动 editor.css/verify § 面，按合并对账口径逐项核（§23 已改判、--media-gap 消费基数已变 3）。
