# MD 回车链三断点 + AL-5 焦点转移提交（修复批线 1）

> 状态：证据层历史记录（修复）· 适用端 Web · 最近核对 2026-12-07
> 结论状态：现行
> 基线：`feat/editor-state-overhaul @ c0b6eec`；本机 Chromium
> headless + CDP 真组字序列验证；未部署、未推送、未合 main。
> 卡块机制冻结未触碰。AL-5 用户 2026-12-07 改判：焦点转移即
> 提交（落不同 bid/新建段/离页提交原块；同块内移动、斜杠面板/
> 工具栏交互、Shift+Enter 不提交），原「失焦不提交」作废。

## 一、定因（真机日志全程 mdDone 与回车决策行 0 次）

1. **组字标志卡死**：桥 `composing` 只在 `compositionend` 复位，
   `focusout` 不重置。斜杠点选失焦后 iOS 可能不补发
   `compositionend`，标志恒 true，keydown 入口守卫吞所有键、
   input 监听吞同步。
2. **回车无路可达**：iOS 虚拟键盘 keydown `key=Unidentified`，
   只剩 `beforeinput insertParagraph` 一路，且被 `isComposing`
   一票否决。
3. **套用落焦不在手势链**：斜杠套用异步 `dom_set → __mnFocus`，
   iOS 不拉键盘，日志 apply 后约 3 秒键盘收起。
4. 附带同链：骨架尾随空格被首字吞（`# `+题 → `#题`、不分类
   不成型，slash_items 基线红 5）；CDP 微实证 contenteditable
   尾随普通空格上屏即吞、`&nbsp;` 不吞。

## 二、修法（根治）

- **组字复位单点** `resetComposing`：`focusout`、斜杠套用各入口
  （行 pointerdown / keydown 套用 / `__mnStripSlash` /
  `__mnInlineSrc` / `__mnSetHtml`）强制复位；keydown/input
  陈旧标志（桥 true、事件 false 且键可识别）自愈复位。
- **beforeinput 回车主路**：mdsrc 内 `insertParagraph` 不再
  isComposing 一票否决。marked text 在场判据 = 桥组字会话在本块
  （`composing && composingBid===bid`）→ 让 IME 先确认、不提交
  并取消原生落字；桥无会话（事件独报组字/陈旧标志已复位）按
  提交。keydown 辅路保留，`mdDone` Rust 侧幂等防双发。普通段
  split、列表/代码/公式续项续行、Shift+Enter 分界不变。
  CDP 实证修正判据：IME 确认回车的 keydown `isComposing=true`、
  紧随 beforeinput `isComposing=false`，单看事件会误提交。
- **斜杠保焦**：`.slash-row` pointerdown `preventDefault`，套用
  全程焦点留原块、键盘不收，click 照常套用；同拍复位组字。
- **焦点转移提交**：桥 focusout 按 relatedTarget 判定（他块明确
  落点立即提交；同块/面板/工具栏不提交；落他块 md-hit 走单槽
  移交不先行提交，防重渲摘 click 目标；relatedTarget 空延后
  150ms 复核防瞬时重挂载误提交）；Rust dispatch
  `commit_md_on_focus_transfer` 兜底 focusBlock（折叠光标才提，
  非折叠选区锚点不提、防收拢选区毁浮条）/insertPara/
  canvasFocus/selectBlock/slashClose 对账，面板为原块开着时守卫
  不提。`mdCommit` 自行 blur 以标记防重复。
- **骨架空格**：`push_skel_span` 尾随空格以 `&nbsp;` 承载，
  dispatch `mdText` 臂归一回普通空格落模型，源码真值不变。
- **智能前缀扫描面收口**：只扫本消息改动的块。旧全 doc 扫描在
  单槽移交后提交引用块时把无关 `# 标题` 渲染块劫持成真型
  heading 并夺焦（Diag 实证）。
- **Diag L1 决策链**（分级覆盖，不记每键到达/健康流水）：
  回车路由判定、组字复位、焦点转移提交判定、守卫吞键原因、
  marked text 让行、提交去向，句式「事件 → 判定 → 去向+原因」，
  带 bid + 单调 seq 防 mnNote 去重吞行。

## 三、探针红绿对照

新探针 `tests/probe_md_blur_commit.mjs`（登记 run_all，33 断言
全绿）：heading/todo/codeBlock 斜杠打字后点下方段/他块提交
渲染；负对照同块移动/开面板/Shift+Enter 不提交；iOS 模拟
Unidentified/229 + insertParagraph（isComposing true/false 两
组）提交；compositionstart 无 compositionend 套用后回车不卡
死；套用后焦点在 mdsrc 且不点击直接回车提交；todo/code 非空
续项续行、空项空行提交；单槽移交；斜杠 bold 保焦包裹；CDP
真组字三组（组字中斜杠点选套用→真组字上屏→回车提交内容不
丢；组字确认回车不误提交、上屏后回车转渲染；marked text 负
对照）；Diag 覆盖自检（组字中点他块失败路径后读 Diag，断言
守卫吞键/marked 让行/路由/提交/focusout 判定/组字复位六环
可读）。

关键 Diag 证据（CDP 组字确认回车链）：

```
md链 keydown key=Enter → 组字守卫吞键、不提交（原因：组字中 isComposing=true composing=true）
md链 beforeinput 回车 → marked text 在场 → 让 IME 先确认、不提交
md链 回车到达（via keydown）→ 路由判定 commit（整块提交）
md链 提交（via keydown）→ mdDone 发出、原块转渲染
```

回归：`probe_char_md_transitions` 27 绿 0 红（基线 23/4，
AL-5 断言改判注血统）；`probe_md_bistate` 26 绿 ALL PASS；
`probe_char_p0_fence_hr` 12 绿；`probe_char_slash_items`
基线 35 绿 6 红（首字吞空格 5 + link 1），本线后首字吞空格
5 红转绿（余 link 1 为既有登记缺陷，非本线面）；
`smoke-rustweb-blocks` AL-5 断言改判。verify_rustweb §83
断言改判（焦点转移提交 + 组字复位/保焦/决策链 + 新探针登记）。

数据四维：实时——mdText 逐键同步不变、提交即落盘；准确——
nbsp 归一单点、源码真值不变；完整——组字文本套用后不丢
（探针断言）；可靠——mdDone 幂等、延后复核、面板/选区守卫，
每环 Diag 决策行。

## 四、真机未实证项（明示）

以下为 iOS Safari 私有行为，Chromium/CDP 无法实证，待用户
真机判读：程序化 focus 是否拉起键盘（保焦后键盘不收的真机
时序）；失焦是否补发 `compositionend` 的真机时序；虚拟键盘
回车在真机 Safari 的确切事件形态。组字序列本身已以 CDP
`Input.imeSetComposition/insertText/dispatchKeyEvent` 真模拟
验证，不在此列。
