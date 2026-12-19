# 线 P：Web 光标落点两异常根治（2026-12-17）

状态：证据。分支 `fix/web-caret-landing`，基线合流树 `merge/1.3.8`（f986b87d）。Web 修复 `1a98e674`、iOS 同病修复 `6f586f66`。生产部署随合流入 main 后执行（见「部署与遗留」）。
> 结论状态：现行

## 症状（2026-12-17 云端双栏验证实证）

1. ArrowDown 跨「链接转预览」触发定高时光标行不在视内，随后输入字符未落入光标行——光标落点跳过光标行。
2. 粘贴替换占位段落时吞掉紧随其后的文本段落（光标行丢失 3 次）。

## 复现（探针 `tests/probe_caret_landing.mjs`，真序列）

夹具经备份导入注入；方向键走真键盘序列（点链接预览进源码→End→滚贴底→ArrowDown→续打），粘贴走真选区生成（拖拽/Shift+Down/三击/键盘选）+ 真剪贴板 Ctrl+V（WebKit 以 DataTransfer 派发粘贴事件、选区生成仍真鼠标/键盘）。

修复前（Chromium）：

- A-mdnext（光标行为 md 预览段）三红：ArrowDown 自链接段源码落点跳过 md 光标行段 `cn-caret`，直接落 `cn-after@11`；续打 Z 落后段，光标行段无 Z。与云端症状逐项吻合。
- B-drag、B-shiftdown 各三红：选区终点为光标行段段首元素边界（`pd-caret@0`），粘贴后「粘贴第二行光标行保留段落」并入粘贴末行、段本体消失。
- 光标行为普通段的 A 例（双栏/同栏/块级预览/即时续打）修复前全绿：链接转预览定高本身不丢落点，丢落点只在光标行是 md 预览段时发生。

## 定因

### 异常1（落点映射）

`editableBlocks()`（core.js）只收 `[data-bid]` 且 isContentEditable 的元素；md 预览段是 `.md-hit[data-bids]`（render.rs 非激活 md 段分支），不在列。`crossBlockArrow` 目标恒取 `blocks[idx±1]`，故方向键跨块恒跳过 md 预览段。设计意图本是「聚焦中的 md 分类段呈普通段落形、入游程」（render.rs `is_text_run_member`：md 段 active 时入游程），但键盘导航无路使 md 段成为 active——只能点击经 mdEnter 进源码。云端「光标行不在视内」主因即跳段（光标行段从未被进入）。次要面：reveal 判界只认 visualViewport 带、未与独立滚动栏 rect 求交，栏折叠外光标可误判可见。

### 异常2（替换范围）

原生选区终点落在后段段首（next@0，拖拽至行尾/Shift+Down 至行首的原生终点形态，视觉上后段未被选中）时，`nativeSpan` 给出 ord=[ph@0, caret@0]；`op_replace_range`（ops.rs）以 e_off=0 取 tail=后段全文并入结果末列，后段被吞（段身份/类型丢失、文并入粘贴末行）。块模型无段间字符，段界不应随「终点段首」选区被吞并。单段粘贴路（pasteText/pasteSync）无此病。

## 修复

### Web（`1a98e674`）

- 导航序列 `navTargets()` 按文档序纳入 `.md-hit` 预览段（单段预览+列表组）。落点：目标行中点 y + 会话目标列 gx 经既有 `mdPreviewSrcOffset` 映射单点得源码偏移；单段预览发 focusBlock 激活为普通段落形（焦点转移提交链同拍收口）+ `__mnFocusAtMount` 落点；列表组走 mdEnter 合并单点（与点按同路）。左/右边界跨块同纳入（右→段首、左→段尾）。决策行 `caret nav preview land bid=… dir=… off=… group=…`。
- reveal 判界：独立滚动栏时 vv 带与栏 rect 求交（`effTop/effBottom`）。
- `op_replace_range` 终点段首归一：ordered 后 e_off==0 且跨单元时终点归一至前一可编辑单元段尾，后段经 outside_survives 整段保存；原子在两段间时 K5 按归一后 e_top 计算、原子落外侧保存。回车特例：归一后不立空尾段、光标落原终点段段首（`end_start_bid` 承接，K5 与非 K5 两路同口径）。决策行加 `endnorm=` 标记。复制路 spanParts 不动（原生复制含段界换行语义保留）。
- 门禁：探针入部署必跑档（`verify_live.py` DEFAULT_L1 + `l1_manifest.json` tiers.deploy，ios_slice=linex-c2）；`verify_rustweb.sh` §121 静态锁（导航纳入段/映射单点/判界求交/归一标记/旧序列零残留/探针入册）。

### iOS 同病核查与修复（`6f586f66`）

- 异常2 同病实证：`replaceRunSpan`/`collapseSpanToJunction`/`replaceRunSpanRuns` 在选区终点落后段段首时把后段全文并入首段/插入末行并删段。三面同口径归一（尾归零、后段原样保存、删除面只到其前一段），决策行加 `endnorm=`；回车支终点段首时不切分、整段替换归一支直接落后段段首。
- 异常1 iOS 面：预览段在导航序列内不跳段（`textUnits()` 含预览段），但兜底落点旗恒 false 使 ↑ 入预览段落源码段首（错行）——改按方向置（↑ 段尾、↓ 段首），AU129-2 改判。目标列精确映射待预览承载命中面暴露给导航，登记遗留、不冒充已达 Web 同等精度。
- 景：linex-c2 新增案7（终点段首×多行/回车/单行）与案8（方向键入预览段），CARETLAND 静态锁入册，workflow PASS 门槛 24→37。

## 验证账

- 探针双引擎全绿（Chromium + WebKit，修复后 dist）：A 面 7 例（双栏/即时/同栏/块级/md 光标行/栏折叠/ArrowUp 入预览/右边界入预览）、B 面 8 例（三击/拖拽/Shift+Down/键盘选/md 光标行/空占位/回车/单行）全过；决策行对账 `caret nav preview land … off=13`、`replace range … endnorm=1`（drag/shiftdown/enter/single 四路）。
- 负对照双向实证：摘 core.js 导航纳入段复红 A-mdnext×3/A-mdup×3/A-mdedge×2（B 面绿）；摘 ops.rs 终点归一复红 B-drag×3/B-shiftdown×3/B-enter×2/B-single×2（A 面绿）；双修复在位全绿。
- 整档：`verify_rustweb.sh` ALL PASS（含 §121）；iOS `verify_ios_static.sh` STATIC ALL PASS（含 CARETLAND-1..4、AU129-2 改判）。
- iOS 模拟器景：push CI 50011212721 success（32m20s，核心景+KB 触发景）；audit dispatch 50017017145 success，LINEX-C2 PASS 46（案7 endseg-multi/enter/single 九项、案8 arrow-up/down 四项逐项 PASS，DONE fails=0）。
- 截图：`~/workspace/your_files/web-caret-landing/`（A-mdnext-typed、A-mdup-typed、A-mdedge-landed、B-drag-pasted、B-enter-entered、B-single-pasted 等修复后图；修复前证据为负对照日志落点账）。

## 部署与遗留

- 分支基于合流树 `merge/1.3.8`（f986b87d）：生产部署须随合流入 main 后执行（直接部署分支 dist 会连带未合流的合流树 Web 改动上生产）。合入后部署链：`build.sh` → `verify_rustweb.sh` → 归档 `~/workspace/moment-releases/<wasm md5 前 10>` → staging 注入天气 key → `deploy_api.py` → `verify_live.py --stamp <戳>`（部署必跑档含 probe_caret_landing）→ 生产域复测探针。
- 遗留：iOS 方向键入预览段的目标列精确映射（待预览承载命中面暴露）；真机 Safari 终判（方向键跨预览落点、粘贴替换后段存活）归用户一趟清单。
