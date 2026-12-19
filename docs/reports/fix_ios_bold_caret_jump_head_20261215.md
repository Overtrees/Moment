# fix_ios_bold_caret_jump_head（线G，2026-12-15）

> 状态：证据层历史记录（修复报告）· 适用端 iOS · 最近核对 2026-12-15
> 结论状态：现行

用户真机（1.3.0/180）：正文插入文本、标题后插入加粗渲染，光标跳第一行引用块并自动进编辑态。日志 `2026-12-15_08-43.log`。

## 时间线还原（Diag 证据）

- 08:38:56 点按 b-3553a01c 段 caret=68，键入 sel=69。
- 08:39:01 `md apply heading2` 原子插入同段，deliver caret=69 pending=7。
- 08:39:08 `md apply bold` 种子选中 src=0，deliver caret=69 pending=7，`sel run loc=7 len=2 lines=5-5`——加粗落点本身正确。
- 08:39:09 无打字/回车/点按步日志，`md enter b-3bbf8c68`（首行引用段）+ skeleton + focus claim + deliver caret=6 + `session land b-3bbf8c68 from=b-a2bb7fa3 via=sel-transfer` + quote 面。beginMdEdit 唯一生产入口是预览点按面（SpatialTap/字符点按/公式点按），且旧形态点按决策只记 trace（导出日志不可见）——空白带点按被整盒 contentShape 吞入、字符下标被 characterIndex 钳制到最近字符，是会话被劫持到首行的可达机制。
- 08:40:41–50 同族尾巴：mark edit open bold at=4+2 后 sel 87→85→84，`mark edit commit drift` 后旧形态直接返回不恢复落焦，陈旧 focusBlockId 可被更新轮认领跳他段。
- didBeginEditing 会话归属旧形态认 sel 定位、sel 陈旧 0 落首段、无定位回落 members.first，持焦转移拍可拽首行。

## 修复

- 预览点按墨迹判据单点 `mdPreviewTapVerdict`：子块帧外扩 8/6pt 内才 edit，底缘下 below，余空白 miss 不动作不劫持会话；决策记 info 行（x/y/bottom/edit/verdict）。
- 字符点按字形命中守卫：落点须在字符行片段外扩 8/6pt 内，空白钳制映射记 `EDIT md char tap miss` 不进编辑。
- mark commit drift 弃写后落焦回原段钳位，意图显式不留陈旧认领。
- didBeginEditing 会话归属认 focus 意图/既有编辑段优先，不再 sel 陈旧落首段。
- 卡块零触碰；合法点按引用预览墨迹仍进编辑、below 路不变。

## 验证

- 静态锁 CARETJUMP-1..6 入 verify_ios.d/11，单跑 OK，bash -n OK，改动 Swift 文件均 ≤1000 行、括号平衡。
- 模拟器景 `caret-jump-head`（workflow audit verdict 10/10）：墨迹判据三态、首行引用+文本+标题+加粗真序列断言 editing 恒目标段且无面板自动开、五标记同序、drift 落焦回原段。主线 dispatch：Actions ios-simulator workflow_dispatch targets 含 `caret-jump-head`（iphone）。
- 未验：Swift 编译/整档 verify_ios/模拟器实跑（本地内存约束，留 Actions 严格 27.2）；真机终判归用户（加粗后空白点按不跳首行、点引用墨迹仍进编辑）。
