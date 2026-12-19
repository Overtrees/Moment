# 首行回车抖动/移位 + 偶发块式灰面（2026-12-11）

> 状态：证据层历史记录（fix 报告）· 适用端 iOS · 最近核对 2026-12-11
> 结论状态：现行

用户真机 1.0.7 实报：新建笔记首行输入回车，该行轻微上下抖动后
上移或下移一行；后续行无此问题；首行偶发灰底圆角块式面
（照片：首行灰面裹文、余行纯文本，顶栏玻璃已显形）。

## 灰面定因（代码层 proven）

灰面形态 = 按压充能带（RunRow pressingId 面，T.pressBg、
previewRadius、墨迹外扩留白），非编辑面误分类：首行纯文本
editFace=nil，面宽随文收宽与充能带同形。

孤儿两路（DragPressEngine）：

1. shouldReceive 新触点认领直接覆写 targetId/armed——已 arm
   旧会话 pressingId 无人 pressEnd；未命中路 targetId=nil 同病。
   充能面残留至下次同 id 终局，偶发。
2. arm 延迟任务（0.15s）不查识别器状态——触点已终局而回调
   未达时，无手指点亮充能面。

修复：新触点认领前终局旧会话（已 arm 必 pressEnd、记
`DRAG gesture=press verdict=end-superseded`，不翻 isEnabled
防复位新触点）；arm 只在 recognizer.state==.possible（触点
仍在）时点亮。锁 RD253-71（负对照旧直覆写形）。
Web 对照：drag.js pointerdown 先 clearPress()，无此孤儿，
双端不对称已消除。

## 抖动/移位量测（Actions 严格 27.2）

新场景 first-line-enter（新建空篇初始落焦→首行输入→回车
分发真路径→二行→回车，逐拍 Diag 量测，run 48715057639
success）：

- 首段 winY 全程 226、segY=2、tv contentOffset=0、编辑
  scrollY=-62 恒定，press=nil——合成路径首行零移位。
- tvH：首行落定 37 → 回车后 71（空二段整行高）→ 二回车
  落定 110。高度两拍落定（回车同拍旧高、≤150ms 新高），
  首行顶锚不变。
- insertText("\n") 不走分发（组字守卫放行原生插入、块数
  不增），场景改直调 shouldChange 分发后块数 1→2→3。

合成路径未复现真机抖动：真机含中文组字提交+回车键+
键盘动画/kbPad 落定，模拟器 insertText 无组字序列。
抖动未定因登记，不冒充已修；真机终判：新建首行回车
抖动是否仍在、灰面是否消失，Diag 对账
end-superseded 行与 pressing 残留。

## 验证

- verify_ios_static STATIC ALL PASS（含 RD253-71）。
- Actions 严格 Xcode/SDK 27.2 三跑 success
  （48707856819 / 48710406033 / 48715057639），截图
  first-line-enter 场景首行无灰面、行距正常。
- 未验：真机抖动终判、真触摸按压孤儿复现（合成不冒充）。
