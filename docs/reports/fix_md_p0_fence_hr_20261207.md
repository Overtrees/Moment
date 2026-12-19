# MD 交互链 P0 两件修复（/code 围栏落点 + `---` 分割线焦点）

> 状态：证据层历史记录（修复）· 适用端 Web（iOS 静态核实不同病）· 最近核对 2026-12-07
> 结论状态：现行
> 执行环境：本机 Chromium headless 1187；修复前主检出 dist（生产同版）、
> 修复后 worktree dist（`feat/editor-state-overhaul`）；iOS 未真机执行，
> 结论标注 [静态]。卡块机制未触碰。

## 一、定因

### P0-1 `/code` 光标落围栏内、首字破坏围栏

审计定位（`md_source_for` 返回 `tok_pos`）不成立：`md_source_for`
（`rust/apps/web/src/editor/ops.rs` codeBlock 臂）落点恒为
`4 + tok_pos`，即源码坐标下围栏间空行，构造正确。故障在桥侧
坐标系分叉：

- 生产方（Rust `md_source_for`、斜杠 `slashAt`、Rust
  `plain_len`）用**源码坐标**（`\n` 计 1）；
- 消费方 `__mnFocus` 用只走文本节点的 TreeWalker（`<br>` 计 0），
  且无法表达空行位置（需元素边界定位）。落点 4 被映射到闭合
  围栏第 1 字后，首字输入把围栏切碎（主检出 dist 实测：
  光标前文本 ` ```\n\n` + 反引号、输入后
  ` ```\n\n` + 反引号 + `let z = 9;` + 双反引号）。
- 同分叉面：`caretInfo.offset`（`Range.toString()` 不计 `<br>`）、
  `posFromNode`（跨段选区端点回 Rust）、`stripSlash`（令牌删除
  文本游走）——多行块越往后偏越多。
- 附带同链缺陷：`mdTextUpto` 光标在根元素边界（空行落点形态）
  时整块文本被误计为光标前文本；块尾 `\n` 补位与尾换行剥离把
  行首光标误读成上一行行尾；代码围栏内回车放行原生
  `insertParagraph` 时生成 `<div><br>闭合围栏</div>` 且光标停
  原行尾，空行位置不可达、空行提交永不成立（AL-3 在主检出
  dist 实测红、本修复后转绿）。

原意图与消费方：`rangePoint` 已是源码坐标的正确换算单点
（`<br>` 计 1、空行落元素边界），但只被跨段选区
`placeNativeAt` 消费；`__mnFocus` 另有一套文本游走实现，
两套机制并存即分叉源。

### P0-2 输入 `---` 段被清空丢内容

审计的「hr 节点为 0」在现行主检出 dist **未复现**：中段/末段/
独段三变体实测 hr 均在位（`blk-wrap[data-wtype=divider]` 内
`hr.blk-hr`）。实形是焦点承接缺失：智能前缀把段落原地换成
真型 divider（原子块、无 `data-bid`、不可编辑），焦点请求仍
指向 divider 本身（原版单宿主 contenteditable 内光标可停其
侧，现行架构不可），落空后选区回落前段末尾——续打串入前段
（实测「分割线前段续打」），独段时焦点落 BODY、输入全丢。
用户视角即「打三个减号，段落消失、内容没了」。

原意图与消费方：智能前缀家族（heading/quote/todo/divider）
保留真型转换；斜杠 divider 已于 2026-12-06 入双态集。原子块
承接形态已有单规（斜杠 S7 尾随空段、媒体占位补段聚焦），
智能前缀 divider 是唯一不补承接段的原子块产出路。

## 二、修法（整替机制，不打补丁）

### P0-1：桥偏移坐标系统一为源码文本

`rust/apps/web/src/editor/js/（W1 六拆，时为 editor.js）` 四处同机制替换，删除
第二套文本游走：

1. `__mnFocus` 落点换算改走 `rangePoint` 单点（空行落元素
   边界时记 Diag 决策行 `focus boundary bid=… off=…`；
   `usize::MAX` 末尾口径由越界钳制保持）。
2. `caretInfo.offset`、`posFromNode` 改走 `mdTextUpto` 单点
   （与 `innerText`/Rust `plain_text` 同坐标）。
3. `stripSlash` 令牌删除改 `rangePoint` 双端点区间删除。
4. `mdTextUpto` 补根元素边界情形、块尾补位加 `!done` 守卫，
   三处 upto 尾换行剥离摘除（行首光标坐标保真）。
5. 代码/公式围栏内续行由桥 `insertLineBreak` 插 `<br>`
   （与列表 next-item 同为桥单点插入），不放行原生
   `insertParagraph` 的 div 形态；记 Diag 决策行
   `md enter code newline`。

`rust/apps/web/src/editor/model.rs`：`plain_len` 坐标口径注释
随机制更新。

### P0-2：divider 补尾随承接段

`rust/apps/web/src/editor/ops.rs` `apply_smart_prefix` divider
臂：原地换型后，下一块是现成空段则聚焦之，否则补一个空段
并聚焦行首（与斜杠原子块 S7 同规）；Diag 记行带承接段 id
（`smart prefix -> divider {bid} focus {focus_id}`）。

改动面：`editor.js`、`ops.rs`、`model.rs`（注释）、回归探针
`tests/probe_char_p0_fence_hr.mjs`（登记入
`tests/run_all_tests.sh`）。卡块判定/呈现/编辑/拾起/菜单/
防误触守卫零触碰。

## 三、双端核实 [静态]

iOS 不同病，不改 Swift：

- `/code`：`MomentEditorModelSlash.swift` forgeMd codeBlock
  落点按行累积且每行 `+1` 计换行（`caretLine = tokLine + 1`），
  `pendingCaretOffset` 经 `MomentEditorText.swift` 字符→UTF-16
  换算落 `UITextView.selectedRange`，文本含 `\n`、坐标同源，
  无 `<br>` 分叉面。审计所指 `beginMdEdit` 光标落源码末尾是
  预览点击进入语义，Web `enter_md_source` 同为末尾口径，
  属双端一致的设计形态、非本 P0。
- `---`：iOS 无智能前缀真型转换产出路（`SmartPrefix` 全仓
  grep 零命中），手打 `---` 留段落源码、经分类入双态预览；
  斜杠 forge divider 落点 3。无焦点落空面。

## 四、验证账

回归探针 `tests/probe_char_p0_fence_hr.mjs`（真实点击 +
真实键盘，负对照 `--` 不成线、补齐第三 `-` 成线）：

| 阶段 | 结果 |
|---|---|
| 修复前（主检出 dist） | 7 红：/code 与 /mathBlock 光标落闭合围栏内、首字切碎围栏、空行提交不成立、--- 焦点落空且续打串入前段；负对照绿 |
| 修复后（worktree dist） | 12/12 ALL PASS，exit 0 |

既有探针（worktree dist 实跑）：

- `probe_md_bistate` ALL PASS；`probe_gap_below` ALL PASS。
- `probe_slash_anchor` 6 红（K5 跨卡选区删除）与主检出 dist
  逐条相同，存量问题非本线回归（卡块冻结面，不在本线处置）。
- `probe_char_md_transitions`（他线特征探针）主检出 4 红 →
  本树 3 红，AL-3 空行提交由本修复转绿；余 3 红（AL-4 空项
  残留 ×2、跳焦缺陷钉）与主检出逐条相同。

单元与门禁：

- `cargo test -p moment-web md_source` 14 passed（含测试编译）。
- `PATH="$HOME/.cargo/bin:$PATH" bash scripts/verify_rustweb.sh`
  → VERIFY RUSTWEB ALL PASS。
- Web 构建 `bash rust/apps/web/build.sh`：主 wasm 构建成功；
  环境重启后本机 `clang` 缺失，storage-worker 步（sqlite 旗标）
  在 clang 检查处退出——探针 dist 为 `MOMENT_SQLITE=0` 本地
  调试构建（产物禁部署口径），合入后统一部署前须在 clang
  在位环境以默认旗标重建全量 dist 复验。

数据四维：实时性——落点/焦点同消息内收敛，无延时等待；
准确性——偏移坐标单源（源码文本），生产/消费同口径；
完整性——围栏与邻段内容逐字保全，探针断言锁定；可靠性——
越界钳制、现成空段优先不重复补段，Diag 决策行可审计。

## 五、遗留

- 点击代码预览进入编辑态光标落源码末尾（双端一致的设计
  形态）：在闭合围栏后直接打字仍会追加在围栏外，是否改
  落围栏内属产品裁定，不在本 P0 范围。
- P1-3（围栏首行当语言标识吞字）、四套成型时机统一、
  render-edit 第三态：审计建议项，未动。
- `probe_slash_anchor` K5 六红、transitions 余三红为存量，
  待各自归属线处置。
- clang 缺失下 sqlite 全量 dist 未在本线产出，见验证账。
