# 补丁债偿还批五（Web 收口批）偿还报告

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


日期：2026-11-28。worktree `Moment-repay5`，分支 `fix/repay-patch-debt-5`，基线 main `9ab0f2b`（release 0.9.68）。总账 = `docs/reports/audit_patch_debt.md` §九第 5 批。本批只落码、未部署生产（部署归主线）。

## 一、逐项对账表

| 条目 | 处置 | 笔 |
|---|---|---|
| B-1 HTML 转义多实现（core 四份 + web 编辑器内联四处） | **根治落码** | `4c4d6c7` |
| B-2 清单 MIME 查询两份（list 本地复刻） | **根治落码** | `dda7ba9` |
| B-3 分享/下载兜底三实现（含 backup 的 JS-eval 形态） | **根治落码** | `aa1e3f5` |
| B-4 时间/日期基础多实现（now_iso ×2+内联 ×2、days-from-civil ×2、本地戳格式 ×2） | **根治落码** | `acf8d55` |
| B-9 对账哈希两实现（storage 真源 + persist 特征门内复刻） | **根治落码**（总账根治式前半：下沉 core；后半「web 改依赖 storage」与总账自注的 rusqlite 入 wasm 约束冲突，不采——见 §三） | `db5a48d` |

批五名下五条全清，无留账、无实证核销项（账上五条在现行代码逐条复核均为真重复，无一被批一~四或 0.9.67/0.9.68 顺带清偿）。普查附带两件登记于 §四。

## 二、逐项落码与等价账

**B-1**：新单点 `crates/core/src/escape.rs`——`escape_text`（& < > "）/ `escape_attr`（& < > " '），口径 = 原版 escapeHTML 全集（用户裁定转述，总账在案）。整删四份本地实现（inline_html::escape、inline_editor::escape_html、mathml::esc_text/esc_attr、export::esc_html/esc_attr）与 web 编辑器四处内联 replace 链（dispatch 导出、slash 导出标题、render 导出 ×2）。调用点按语境分派：属性面（inline_html 的 href、export 的 img src/alt/download、链接卡 href、图廊 style）走 escape_attr，文本面走 escape_text。等价账：core 两份旧实现逐字节不变（inline_html 本走 attr 超集、inline_editor 本走 text 集）；mathml/export 的文本面新增双引号转义（文本节点解析恒等）、mathml 属性面新增单引号转义（属性以双引号定界、解析恒等）；export 行高塌陷事故的教训注释保留于 export.rs 单点指针处。`escape_link_text` 是 MD 域转义、非 HTML 转义，不计入本单点。单点单测 3 条（含「style 属性值内嵌引号不得截断属性」的事故回归断言）。

**B-2**：list.rs 本地 `manifest_att_type` 与 blocks::att_type_in_manifest 逐字同体，整删；唯一消费点（首页封面 CoverImg）改调 blocks 单点。

**B-3**：新模块 `apps/web/src/share.rs` 收口五件——`js_error_name`（旧逐字两份整删）、`make_js_file`（自 blocks 平移）、`begin_share_file`（同步发起、不跨 await，手势激活口径与旧三处一致）、`share_outcome`（Shared/Cancelled/Failed(名) 分级）、`download_blob`/`download_bytes`（对象 URL → a[download] → revoke 形态单点）。三消费方改调，Diag 证据行逐字不变：blocks 的 ATT 行（shared/cancelled/error \<name\>/download/no-window）、diag 的 export 行（ok/cancelled/err/file-construct/no-window/(download)/download-failed）全保留，tree 探针实证（§五）。backup 的 `try_share_zip` 整段 JS-eval 分享串删除（旧形态在 JS 侧 fetch Blob URL 重建 File、文件名经 JSON 转义拼进脚本串——注入面与往返一并消除），改调 Rust 链，结局口径不变（非取消拒绝 → Fallback → download_bytes）。一处口径差登记：旧 backup 实现多一道 document 在场前置检查（无 document 时分享本不可用、降级下载同为 no-op），收口后由 begin 的 API 在场判定与 download_blob 的 document 判定分别承接，终态等价。

**B-4**：新模块 `apps/web/src/timeutil.rs` 收口三组——`now_iso`（settings/editor::model 两定义 + main.rs 两处内联同式整删；editor.rs 改自单点导入，dispatch 经 `super::*` 消费不变）、`days_from_civil`（settings day_number / list day_num 算法逐字同体，旧名连同注释提及一并清零）、`format_local_datetime`（diag stamp_of / settings format_history_ts 的 YYYY-MM-DD HH:MM 同式；两消费方保留各自入口名与语义——diag 的 ms 入口、settings 的空串短路）。年份位取 `{:04}`：两处文档口径均为 YYYY 四位，settings 旧 `{}` 形仅在年份 <1000 时不同、不可达。days_from_civil 已知值单测（纪元/闰年/负纪元 + 相邻日单调性）。

**B-9**：新模块 `crates/core/src/hash.rs`——`fnv1a_64` + `library_hash` 自 storage 平移（实现逐字不变）。搬家前以 storage 现行实现实测捕获金值并钉入单点测试（fnv 空串/「a」标准向量 + "moment"/中文金值、library_hash 金值/顺序无关/内容敏感）。storage 本地两定义整删、改 `pub use moment_core::{fnv1a_64, library_hash}` 保名再出口——ffi / storage-worker / phase2 测试的 `moment_storage::` 路径与签名不变、消费方零改动；web persist 在 sqlite-backend 特征下的逐字复刻整删，唯一调用点与向量测试改调单点（测试改名 `fnv1a_matches_core_vectors`）。

## 三、B-9 根治式取舍说明

总账根治式写「收口 core、web 改依赖 storage」。后半与总账同条自注的约束（web 包不依赖 storage、避 rusqlite 入 wasm）直接冲突：web 一旦依赖 storage，rusqlite 即入主 wasm。实际落码取前半（实现下沉双方共同依赖的 core），storage 保名再出口使全部既有消费路径不变，单点目标（改一处口径不再静默分叉）已达。后半不采，理由如上，登记于此供总账修订时对齐。

## 四、普查附带（登记，不在本批动工）

1. **editor/model.rs `wiki_source_fingerprint`**：与 fnv1a_64 同算法族（同素数），但为会话内反向链接缓存的增量续算指纹——值不出会话、无跨侧对账面，与总账 §七排除口径同型，**登记排除**、不并入 core 单点；§24 的素数常量锁范围据此限定为对账面三文件（core/hash.rs、storage/src/lib.rs、persist.rs）。
2. **export 链接卡 style 构造**：`<div class="link-card" style="...{card_style}">` 处 card_style 以分号结尾、其后紧跟自带分号的 border 段，形成 `;;` 双分号——本批前既有形态（CSS 解析容忍、渲染无差），非 B-1 引入，不在本批范围，登记备查。

## 五、验证数字

- **verify_rustweb 全量 ALL PASS**（§1–§24；本地跑：dist 面借主仓现行 dist（与生产 bdf062c 同树、Web 自 0.9.68 未动），源码面为本 worktree）。新增 §24「Web 收口单点锁（批五）」含 B-1/B-2/B-3/B-4/B-9 五段：单点在位 + 旧份零残留 + 关键面在位（转义分派面、Diag 结果行字面、素数恰一等）。
- **负对照 ×5**（每段一做，scratch 回植旧形态 → §24 恰红点名对应条目）：B-1 回植本地 esc_text + 内联 replace 链；B-2 回植 manifest_att_type；B-3 回植 diag 本地 js_error_name；B-4 回植 day_num；B-9 回植 persist 复刻。
- **cargo test --workspace：252 passed / 0 failed**（本批新增单测：escape 3、hash 2、timeutil 1）。
- **cargo check -p moment-web 双特征全过**（默认 + sqlite-backend，后者覆盖 persist 对账面）；tree release 构建 warnings 20（改前 22，孤儿 import 等随收口净减）。
- **verify_ios 棘轮零增量**：本 worktree 实测 CNT=406（帽 406）/ PRES=1408（帽 1408）/ FLOOR=34，与 0.9.68 基线逐值一致；全脚本 754 ✓、7 红与在 pristine `9ab0f2b` 临时 worktree 的同环境基线**逐条相同**（5 产物缺失 + B25-10 相对路径 sed 的 worktree 环境红 + SG49-4 产物红），本批零新增红。本批未动 verify_ios.sh 与原生面，PD73 帽与沿革注记无需变更。
- **tree 浏览器真实路径回归**（本批未部署，dist 由 tree 以本分支源码现构建：AF `e9da981b4a`、wasm 4,127,561 B；serve_headers 8097；Chromium headless shell-1255 + playwright-core，探针为仓内现行版）：
  - `probe_attachment_open` **ALL PASS**（19 断言）：PDF/音乐附件行经 share 单点以正确 File 发起（canShare 先行、title=文件名）、Diag ATT 行 `-> shared` / `-> download` 逐字、canShare=false 降级下载以文件名触发、图片附件开图片页不回归、菜单→BgSheet 链不回归。（B-3 主面 + B-2 清单文件名面）
  - `probe_diag_ui` **ALL PASS**：视窗导出 ⑥ share 调 1 次、文件名 = 视窗标题、Diag 落 `export ok` 行（B-3）；② 自动删除胶囊日期 `2026-11-26 10:44`、⑤⑦ 视窗标题日期（B-4）。
  - `probe_backup_fresh` **ALL PASS**：副文案「上次备份 11/26 上午 10:45 · 2 天前」、超期警示与横幅（B-4 相对日 + 格式面）。
  - `smoke-rustweb-list` 全 ✓：日期分组（今天/昨天/过去7天/过去30天）渲染（B-4 day 序）、图片卡封面渲染（B-2 相邻面）、折叠/标签/滑动删除/置顶不回归。
  - `smoke-rustweb-export` 全 ✓（ERRORS: none）：HTML 导出往返可编辑、无 pageerror；PDF 拦截/饥饿夹具与打印文档检查不回归（B-1 导出面端到端）。其「原版对照」一腿 SKIP（对照服务未起，属探针可选腿）。
  - `smoke-rustweb-settings` 全 ✓：设置结构、备份 hero/行、导出底表、Diag 视窗（B-3/B-4 相邻面）。
  - B-9 无 UI 面（默认构建不含 sqlite-backend），其运行时面由单测金值 + 双特征编译 + storage/phase2 测试全绿承接。

## 六、提交链（分支 fix/repay-patch-debt-5，基线 9ab0f2b）

- `4c4d6c7` B-1 转义收口 core 单点
- `dda7ba9` B-2 清单 MIME 收口 blocks 单点
- `acf8d55` B-4 时间基础收口 timeutil 单点
- `aa1e3f5` B-3 分享/下载收口 share 模块单点（§24 的 B-3/B-4 两段随本笔同入：两批共用 diag.rs/main.rs/verify 三文件、按 hunk 分笔，B-4 笔记已注记）
- `db5a48d` B-9 对账哈希收口 core hash 单点
- 本报告笔

## 七、留给主线

- 本批不部署：Web 上线须走主线部署序（tree/生产 dist 以合并后源码重构建，AF 将异于生产现行 `19fdfe520f`，属预期）。
- 总账 §九第 5 批五条建议销账；§三 B-9 根治式后半的修订、§四两件登记（model 指纹排除、export 链接卡双分号备查）供总账下轮修订取用。

- **合并改号落定（0.9.69 组版）**：本批 verify_rustweb 锁自带号 §24，合并时 §24 玻璃 / §25 设置 / §26 胶囊先到、本锁改号 **§27**（脚本节头与索引注释已同步）；文中 §24 指本批锁处一律以 §27 读。
