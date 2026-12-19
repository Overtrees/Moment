# fix_image_edit_gate_uniform — 图片添加/更新统一门禁收口（原生 + Web）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


分支 `fix/image-edit-gate-uniform`（worktree `~/workspace/Moment-directadd`，基线 main `1bec417` / 0.9.71）。只落码 + 自检，不出包不推送，随 0.9.72。

## 一、改判沿革

- 本线最初的派单是反向的：用户实报「图片卡插入后要长按→菜单→『编辑』进卡编辑态才能加图、路径过深」，派单要求扩三语境（常态浏览 / 篇编辑中 / 卡编辑态）、篇编辑中点空图区直达选图。本子任务曾按此落码（三档 resolve + EDT-65 扩 8 腿 + TM85 语境锁），未提交、未出包。
- **用户 2026-11-29 改判钉死（覆盖前令）**：分流两档语境（常态 / 卡编辑态）不是病根、是设计本身——添加/更新图片必须先经长按弹出菜单进入卡编辑态才能做，目的是防误触；常态点空图区绝不开选图器。原「篇编辑中直达加图」方案作废。
- 本批处置：三语境落码在同一未提交工作区内整段撤销（resolve 恢复二谓词、EDT-65 直达腿与语境置位全撤、TM85/CE86 相关锁回滚基线形），git 历史中不留直达批；转而按新规则做全卡统一性普查与收口（下文）。MEMORY「图片添加/更新门禁」条已由父线同步改判。

## 二、语义定案（严格统一规则）

对每个带图面的卡块、每个图面：

- (a) **非卡编辑态**点图面：有源 → 图片页（看图，非添加路径）；无源 → **恒无动作**（不开选图器、不进任何添加路径），无面例外。
- (b) **卡编辑态**点图面：恒出本面选图器（添加 / 更新）。
- 空态文案随态属实：卡编辑态内示动作类文案（点击添加类）；非卡编辑态下图片类卡块空态统一示新键「长按编辑添加」（§五）。

## 三、两端普查全表与偏离收口

### 原生（分流单点 `ImageFaceRoute.resolve` + 六入口）

| 面 | 非卡编辑态（改前 → 改后） | 卡编辑态 | 判定 |
|---|---|---|---|
| 单图块（image） | 有源 page；**无源 picker（例外谓词 `emptyOpensPicker`）→ 无源 none** | picker | **偏离 (a)，已收口** |
| 画廊瓦（有源项） | page | picker（换该张） | 合规 |
| 画廊瓦（退化无源项） | **resolve 出 none 仍强开空图片页 → 恒无动作** | picker（可修复该项） | **偏离，已收口**（该项实际不可达：瓦由 items 派生、项恒带 fid 或 url；行为面无感） |
| 画廊空瓦 | none | picker（加图） | 合规 |
| 画廊操作条 | 不呈现（呈现门 = 卡编辑态） | picker（追加） | 合规（缺席 chrome 而非死面，Web 同门） |
| 图文卡图区（imgTextCard） | 有源 page、无源 none；失败态有源 page | picker | 合规 |
| 图文行图区（imageTextRow） | 同上 | picker | 合规 |
| 附件单图面 | page（单图全屏） | ——（附件不入 `editCardTypes`、无卡编辑态） | 合规：附件文件在插入时经系统选图器加入，图面点按只看图、无添加路径可绕 |
| 视频块 | 无图面点按入口（三态皆无） | ——（不入 `editCardTypes`） | 非图面：源在插入时选定，无空态加图动作，不适用本规则 |
| musicCard 输入胶囊 | 全语境直达输入（聚焦 URL 输入） | 菜单「编辑」为即时输 URL 动作、无持续编辑态 | 非图面：不是图片添加路径，不适用 |
| embedCard / link-card | 无空态加图动作 | —— | 非图面，不适用 |

### Web（editor.js 委托分流 + blocks.rs 呈现）

| 面 | 非卡编辑态 | 卡编辑态 | 判定 |
|---|---|---|---|
| 单图块 | 空态点按落 selectBlock（无选图器）；成图经 BlobMedia 开图片页 | cardPick 出选图器 | 合规（Web 本无直达例外） |
| 图文卡图区 | 成图开图片页、空态无动作 | cardPick | 合规 |
| 画廊瓦 / 空瓦 | 瓦开图片页；空瓦无 cardPick 分支（仅选块） | cardPick（换/加） | 合规 |
| 画廊操作条 | 不呈现（`if card_editing` 门） | galleryAdd 选图链 | 合规 |
| 附件图面 | 开图片页 | —— | 合规（同原生论证） |

Web 行为面零偏离，本批只动其文案键（§五）。

### 文案面偏离（行为合规、文案不属实，一并收口）

- 原生单图块空态：恒示「点击添加图片」，而非卡编辑态点按（改前）开选图器、与新规则下惰性皆不属实 → 改状态感知（卡编辑态 `media.add_image` / 非卡编辑态 `media.edit_add_hint`），与 Web `add_image_key` 同式——该面此前是原生唯一未做状态感知文案的图面。
- 原生图文卡空态：同上问题（恒示「点击添加图片」而常态点按惰性）→ 同式收口。
- 画廊空瓦：原用自有键 `media.gallery_add_hint` → 统一新键。

## 四、根治落点（分流单点，不在消费方打补丁）

- `MomentImageFace.swift`：`resolve` 收为二谓词体——`if cardEditing { return .picker }; return hasSource ? .page : .none`；例外谓词 `emptyOpensPicker` 及其全部入参删除（零残留、TM85 锁）；`tapGalleryTileFace` 的 `.none` 支由「仍开页」改 `break`。四入口调用点只换签名、不动呈现映射。
- `MomentApp.swift`：三空态面（图块 / 图文卡图区 / 画廊空瓦）文案改状态感知三元（`isCardEditing` 单点谓词，与 CE86 同源），非卡编辑态支统一引新键。
- Web `blocks.rs`：`add_image_key` / `gallery_add_key` 的非编辑态支由旧两键改新键（行为零改动）。
- 语言包五件：新增 `media.edit_add_hint`；`media.add_image_hint` / `media.gallery_add_hint` 消费方清零后整键删除（僵尸键硬门禁 §7b 不留豁免），键总数 466 → 465。

## 五、空态文案五语定稿

新键 `media.edit_add_hint`（非卡编辑态下全部图片类卡块空态统一）：

| 语言 | 值 |
|---|---|
| zh-CN | 长按编辑添加 |
| zh-TW | 長按編輯添加 |
| en-US | Long-press to edit & add |
| ja-JP | 長押しで編集して追加 |
| ko-KR | 길게 눌러 편집 후 추가 |

五值按改判派单给定文逐字落。标注一处供复核：en 值含 `&`，现行词库英文文案以完整句为主、无 `&` 先例——按派单原文采用，未擅改。卡编辑态内文案不动：`media.add_image`（点击添加图片类）、`media.gallery_add`（点击添加类）保持。图文行空态两端皆无文字（仅图标），保持 parity 不加。

## 六、断言账

- **EDT-65 场景（24 腿，零增减）**：`image_empty_normal` 期望由 `.replacePicker` 改判 `.none`（旧例外腿退役）；其余 23 腿逐值与基线一致——常态各空面 none 腿（gallery/card/row）全保留、卡编辑态 picker 腿全保留、成图/失败 page 腿不变。
- **verify [85] TM85 新增锁**：① resolve 体形锁（函数体内 `.picker` 恒恰 1、`hasSource ? .page : .none` 在位、`emptyOpensPicker` 零残留）；② `image_empty_normal` 腿期望 `.none` 锚；③ 文案统一锁（原生 `media.edit_add_hint` 恰 3 面、旧两键在原生与 Web 消费面零残留、五包新键在位旧键已删）。CE86 消费计数回滚基线双项形（改判前扩入的语境派生族已随直达批撤销）。
- **负对照（突变副本喂 TM85 普查实跑）**：NC1 resolve 非编辑支改回 `.picker` → 恰红（picker branches x2 + non-edit branch drift）；NC2 一面文案改回旧键 → 恰红（计数 2≠3 + 旧键残留）；NC3 `image_empty_normal` 腿改回 `.replacePicker` → 恰红（leg not none）；NC4 恢复 `emptyOpensPicker` 谓词 → 恰红（exception residue）；正对照真树普查 OK。
- **全量对账**：worktree `verify_ios.sh` = 780 ✓ / 6 ✗，6 红与基线 worktree 逐字一致、全为产物缺失类（ipa / Assets.car / splash ×2 / 产物语言包 / SG49-4 样本），无源码面红；棘轮（CNT/PRES/FLOOR）零增量。`scripts/i18n_deep_check.py` 单跑全绿（465 键、僵尸键零、占位符齐平、7c 豁免集不变）；基线同检 466 键，差 −1 与「删 2 加 1」逐项吻合。Swift 三文件结构平衡对账：括号增减成对（Face −1 对 = resolve 由 switch 改 if 的实差）。
- plan_selftest_coverage.md：EDT-65 行与 §7 行口径同步改判 + 文件头增改判注。

## 七、留账

- **装机格（归 0.9.72 桥/真机自办）**：EDT-65 改判腿真机复跑（image_empty_normal 期望 none）；逐格真实手指 tap 终判——非卡编辑态点空图块/图文卡/画廊空瓦恒无动作且 Diag 记 `IMG face tap <面> route=none edit=0`、卡编辑态逐面出选图器；空态文案五语目检（非编辑态三面示「长按编辑添加」对应译文、编辑态示点击添加类）。
- **Web 全量**：`verify_rustweb.sh` 与 Web 构建归 tree 随 0.9.72 跑（本批 Web 改动仅 blocks.rs 两处键字面量 + 五包 JSON，TM85 已对 Web 消费面做键级普查、i18n 深检已单跑全绿）。
- 本批开始时父线并行批 `fix/bridge-verify-followups` 同基线在跑，未触本批文件面。
