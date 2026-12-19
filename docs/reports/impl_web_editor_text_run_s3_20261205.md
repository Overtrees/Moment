# Web 编辑器文本游程化 S3 段报告：原生选点驱动 replaceRange（2026-12-05）

> 状态：证据层历史记录 · 最近核对 2026-12-06（2026-12-06 主干合并批补标注）
> 结论状态：历史证据

分支 `refactor/web-editor-text-run-20261205`，落码笔 `eb375a1e`（基点 32f1a877）。本段：跨段编辑守卫的驱动源由 xsel 虚拟选区换为游程宿主的原生 Selection；既有 replaceRange op 与 K5 契约不变、只换驱动源；同批清探针债 ⑤。xsel 引擎本体未动（S4 整删面），本段不宣称 xsel 退役。

## 一、通读账（落码前实读）

- `editor/js/editor.js`（3218 行）：xsel 引擎全节（端点 = bid + UTF-16 偏移；`nativeEnds()` 读原生锚/焦；`guardSpan` 钳焦点防跨源码态块；`setXsel`；`sendReplace` 发 replaceRange 带 `sync: collectSync()`；`xselText` 段间 `'\n\n'`）；S2 的 selectionchange 跟踪器兼转换接线（`sel native-span->xsel`）；keydown 拦截链为 if/else-if 形态（xsel 臂 → Shift 扩展臂 → Ctrl+A 臂）；paste 监听的 xsel 臂；compositionstart 的 collapseXsel；桥单元口径 `allUnits`/`unitBids`/`unitKind`（run-host 直子展开为单元）。
- `editor/ops.rs` `op_replace_range` 与 `model.rs::outside_survives`：模型侧内部按 editable_units 下标自排端点序；选区内原子块分段存活；fromStart/toEnd 为 Ctrl+A 全文标记，flags=false 时端点外侧块恒存活——原生路端点已全定范围，传 false 与可达状态逐字同果，桥侧零改模型侧。`dispatch.rs` 路由 `"replaceRange"` 原样。
- `tests/probe_run_host.mjs`（S2 探针 28 断言形态）、`probe_drag_sort.mjs` / `probe_drag_pickup.mjs` 的单元模型（bidsOf 只取首 bid、walk 不展开宿主——债 ⑤ 崩因：宿主内非首成员段落漏收、unitEl 对非首段返 null）。
- 设计稿 `plan_web_editor_text_run_20261205.md` 提交文件截断于 §2.2（无 S3 节），本段权威依据 = 派单 + S2 报告 §八登记面。

## 二、落码账（editor.js 九处，全部桥侧）

1. **orderPair(a, f)**：从 xselOrder 抽出共用端点排序（editableBlocks 下标序）；xselOrder 改调它，xsel 行为不变。
2. **nativeSpan()**（守卫驱动源单点，置 nativeEnds/guardSpan 侧）：原生选区折叠/同段/端点不在正文/锚点落源码态块/钳制后与锚点重合 → null（放行原生）；焦点经既有 guardSpan 钳制（复用不新造）；返回 {a, f, ord}。端点映射走 nativeEnds（nodeBlockEl → data-bid + posFromNode 的 UTF-16 偏移），与 S2 的 hostOf/段落口径同源。
3. **spanParts/spanText/copySpan**：xselText 与原生路共用取段循环；xselText 仍 `join('\n\n')`（S4 退役时随 xsel 消失），原生路 spanText 用单 `'\n'`（原生线 D-1 裁定 + 浏览器跨段纯文本序列化同口径，差异项见三账）。
4. **sendReplaceOrd**（replaceRange 发送单点）：xsel 的 sendReplace 与原生路共用，op 字段逐字同形（K5 不变）；**sendReplaceSpan** 附 mnNote 决策记行 `sel native-span edit <why> a=..@.. f=..@.. len=..`，fromStart/toEnd 恒 false（依据见一账）。
5. **nativeEditSpan(e)**（keydown 守卫）：独立判定置于 xsel if/else-if 链之前（`if (!xsel && nativeEditSpan(e)) return;`——不做 else-if 臂，防 return false 吞后续 Shift/Ctrl+A 臂）。先以可编辑键门收窄（Backspace/Delete/Enter、单字键且无 ctrl/meta/alt、Ctrl/Cmd+C/X）才读选区；拦截面与 xsel 臂逐项对齐（复制/剪切/删除/回车/单字覆打）。
6. **nativeSpanBeforeInput(e)**（beforeinput 守卫）：虚拟键盘与系统编辑菜单的编辑动作不经可识别 keydown（iOS 虚拟键盘字母键 keydown 恒 Unidentified、触摸选区覆打走 beforeinput），与 keydown 同拦截面（insertText/insertReplacementText/deleteContent*/insertParagraph/insertLineBreak）；置于 history 臂之后、粘贴事务判定之前；组字中（isComposing）不接管；keydown 已取消的按键不再产生 beforeinput，两路不双发。
7. **paste 守卫臂**：xsel 臂之后同位加原生臂——纯文本 → sendReplaceSpan('paste')；无纯文本（图片粘贴等）→ placeNativeAt(ord[0]) 先收拢再放行下行既有分流（镜像 clearXsel 后果）。
8. **cut/copy 事件臂**（新增监听）：系统编辑菜单（触摸选区调出菜单）的剪切/复制直派事件——剪切 = spanText 同步供剪贴板 + replaceRange 清空，复制 = spanText 直供 clipboardData，均 preventDefault 防原生改 DOM 分叉。此臂为驱动源变更的必然覆盖面：xsel 时代原生选区恒收拢、菜单无跨段面；原生选区存续后菜单成为真实编辑入口，不守即新分叉路。
9. **摘 S2 转换接线**：删 selectionchange 跟踪器内 native-span→xsel 整段；跟踪器余部保留且语义微扩——跨段选区在场时以锚点段为活动段跟踪（编辑落点所在段，与转换前经收拢达成的终态同值、早一拍）。compositionstart 增原生臂：nativeSpan 在场 → 收拢焦端 + 记行（镜像 collapseXsel 的组字前收拢、同侧）。

## 三、行为等价对照账（xsel 驱动版 → 原生驱动版）

| 路径 | xsel 驱动（S2 态） | 原生驱动（S3） | 判读 |
|---|---|---|---|
| 跨段键入单字 | sendReplace(char) | keydown type 臂 / beforeinput type-bi 臂同 op | 等价（探针 §4） |
| 跨段 Backspace/Delete | sendReplace('') | del / del-bi 臂同 op | 等价（探针 §4b） |
| 跨段 Enter | sendReplace('', enter) | enter / enter-bi 臂同 op | 等价 |
| 跨段粘贴纯文本 | paste 监听 xsel 臂 | paste 监听原生臂（同位） | 等价（探针 §10） |
| 粘贴无文本（图片等） | clearXsel 后落 caret 路径 | 收拢 ord[0] 后同路径 | 等价 |
| Ctrl+C / Ctrl+X | copyXsel（段间 `'\n\n'`）+ sendReplace | copySpan（段间单 `'\n'`）+ sendReplaceSpan | 删除动作等价；**复制文本段间分隔有差异**——单 `'\n'` 依原生线 D-1 裁定与浏览器原生跨段序列化口径，xsel 的 `'\n\n'` 随 S4 退役消失 |
| 系统菜单剪切/复制 | 无原生选区、菜单无跨段面 | cut/copy 事件臂守卫 | S3 新增覆盖（见二账 8） |
| 组字开始 | collapseXsel（焦端收拢） | placeNativeAt（焦端收拢） | 等价、同侧 |
| 跨空段 | op 模型侧统一处理 | 同 op | 等价（探针 §10 空段被消费断言） |
| 跨游程边界（宿主间） | 端点走 editableBlocks 全局序 | 同一全局序 + 同一 guardSpan | 等价（探针 §8：焦点钳回列表宿主末端、替换跨 run-host→list-wrap 落地） |
| 源码块钳制 | guardSpan（setXsel 内） | guardSpan（nativeSpan 内，同一函数） | 逐字同口径（探针 §8 记行焦端 rh-list@6） |
| 原子块边界 | 鼠标路 pointBlock 就近钳相邻可编辑块 | 端点落原子块内时 bid 不在 editableBlocks → orderPair null → 放行 | 生成面差异：原生选区端点由浏览器落在文本节点、天然不停原子块内；触摸/编程面无 pointBlock 对应物，列为口径差异非缺陷 |
| 全文标记 fromStart/toEnd | Ctrl+A 路置真 | 原生路恒假 | 经 outside_survives 证明同果（端点全指定时 flags 的附加效果不可达） |
| 选区呈现 | CSS Highlight 画钳后跨度 | 浏览器原生选区画实际跨度 | **差异**：钳制场景下可见跨度大于生效跨度，op 落地重渲后收敛；xsel 时代画钳后跨度系虚拟选区自有能力，原生路无对应画法 |
| 未拦截键（方向收拢/Esc） | collapseTo/清选区等桥内动作 | 放行浏览器原生收拢/保留 | **差异**：选区本体归浏览器后收拢即原生行为，与原版单宿主同形；Esc 不再清跨段选区（保选区待后续动作） |
| Shift+方向扩展 | xselExtend 步进 | 仍 xselExtend 承接（原生跨度在其内转 xsel 后步进） | 与 S2 同路未动，S4 退役面——本段中间态不宣称该面已原生化 |
| 鼠标拖拽生成选区 | pointer 接管转 xsel | 未动 | S4 面 |

## 四、探针账

- **probe_run_host 改判**（R51 注血统于探针头注）：夹具加空段 rh-pe（p3 与 p4 间，全篇 11 块）；§1 游程二期望改 `['rh-p3','rh-pe','rh-p4']`；§4 改写为 §4a（选区保持原生不转 xsel + 原生端点未被收拢 + 守卫记行断言 + 键入落模型与 S2 逐字同果、块数 11→9）+ §4b（跨段 Backspace：q@2→todo@2 合并 = 「引用事项」、块数 9→8）；新增 §8 跨源码块钳制臂（callout@2→p3@2、记行焦端钳为 rh-list@6、codeBlock 原样、p3 未及、callout = 提示Z；排 §7 后因其消费列表块）；§10 跨空段粘贴臂（合成 ClipboardEvent 派发宿主：p3 = 「尾段 贴中间态ZZZ」、块数 7→5、paste 记行断言）。原 §8 组字延后顺延 §9，断言不变。
- **债 ⑤ 清账**：probe_drag_sort 的 domUnits/unitEl/mouseDrag 内 settle 采样 find 三处、probe_drag_pickup 的 unitEl 与 §③ flip evaluate 两处——单元 walk 一律按桥 allUnits 口径展开 .run-host 直子为单元（bidsOf 分辨率与桥 unitBids 同序：data-bids > data-bid/data-wrapbid > 首个 [data-bid] 后代），宿主内非首成员段落（tc03/tc04/tc09 等）可被定位，S2 验证时两探针的崩点后断言本段起可达。

## 五、断言账（verify_rustweb.sh）

- **§79 改判**（R51）：原「跨段转 xsel 在位」锁随机制退役改判为残留负对照（`native-span->xsel` 字面在位即红），节首与通过文案同步注血统指向 §81。
- **§81 新节**：锁 nativeSpan/nativeEditSpan/nativeSpanBeforeInput/sendReplaceSpan/sendReplaceOrd/orderPair/spanText 在位（驱动源单点）；守卫接线五点（keydown 先行判定字面、cut/copy 监听、组字收拢记行、paste 臂调用形）；负对照两条（`native-span->xsel`、`setXsel(ends.a` 缺席）；K5 不变两条（dispatch 路由 + op 签名原样）；探针改判五锚。
- 本地自查：editor.js 与三探针 `node --check` 全过；§79/§81 两段 python 本地单跑全绿；verify 脚本 `bash -n` 过。全量 verify 与构建归 S5 合流批（本机内存面不硬跑 cargo）。

## 六、数据四维

- **实时性**：守卫在编辑动作事件点同步直读原生端点发 op，无转换中间态、无轮询；选区状态恒为浏览器当前真值（selectionchange 只做锚点段跟踪、不改选区本体）。
- **准确性**：端点映射单点 nativeEnds/posFromNode（UTF-16 口径与 caretInfo/collectSync 同源）、排序单点 orderPair、发送单点 sendReplaceOrd、钳制单点 guardSpan 复用——无第二套映射/排序/发送路径。
- **完整性**：replaceRange 模型语义零改（原子块分段存活、outside_survives 不变）；xsel 引擎本体与其余生成面（拖拽/Shift 步进/Ctrl+A）零改动；S2 转换接线整段摘除、grep 与 §81 负对照双证零残留。
- **可靠性**：守卫全臂 preventDefault 防原生改 DOM 与模型分叉；端点异常/源码锚点一律放行原生而非吞键；决策记行覆盖 type/del/enter/cut/paste/copy-ev/compose-collapse（mnNote 通道）；断言随行（§81 + §79 改判 + 探针 §4/§4b/§8/§10）。

## 七、验证账与未竟面

- 本段静态面已验（见五账）；**运行面验证归 S5 合流批**（tree 构建 + verify 全量 + probe_run_host + drag 两探针），本段未抢 tree（队列纪律）。
- 已知风险登记：① 探针三条 Diag 记行断言的落盘时序属债 ④ 同类（动作后 500ms 读窗承接），tree 若单独红先按 ④ 定性复核、不直接判守卫坏；② 真机 WebKit 面（触摸手柄选区、系统编辑菜单 cut/copy/paste、虚拟键盘 beforeinput）无头 Chromium 覆盖不到，候 S5 部署后真机抽验；③ Shift+方向扩展与鼠标拖拽仍 xsel 驱动（S4 面），双形态并存为已列账中间态。
- 收口停等主线放行 S4（xsel 引擎整删：拖拽接管改原生、xselExtend/selectAllXsel 退役、CSS Highlight 与 `__mnXSel` 探针面清零）。
