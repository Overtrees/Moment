# Web 种子混搭呈现同构修复（2026-12-09）


状态：证据 · 第六合流随 1.0.0 合入 main；真机终判未报。
## 症状
> 结论状态：现行

用户对照截图：Web 种子《周末小旅行计划》效果不如
iOS、疑原始语法骨架。逐块对照（web-mix-1/2 对
ios-mix-1/2）：

- 待办三条显字面 `**…**`（真骨架泄漏）；
- 首段 `#旅行` 恒黑，iOS 蓝字标签；
- callout TIP 图标 Web 星形，iOS 灯泡；
- 标题/引用/表格/公式/代码/分隔线/高亮双端同构
  渲染，间距差为视口与字体度量差，非缺陷。

## 定因

种子数据双端同 id 同文逐字一致（mx1..mx13），非
数据问题、非截图编辑态时机：

1. 待办 `**`：结构化 bold bool 打开归一折字面，
   真型块无预览面、编辑涂装未派生标记族——
   `fix/web-todo-bold-literal` 线已定因根治
   （emit_painted 标记族单点），本线不重复落码，
   合流后同批生效。
2. `#旅行` 恒黑：mx1 同步折字面 `**…#旅行**`
   后转 MD Rich 预览，`InlineSegs` 文本段整段纯
   文本不涂标签；编辑面派生涂装（core
   emit_painted）与 iOS 标签扫描均涂蓝字，唯 Rich
   预览面分叉。
3. TIP 星形：Web callout 图标旧原版形，iOS 为
   SF Symbol lightbulb.fill；important 旗形、
   caution X 圆同与 iOS 感叹圆/八角分叉。

## 修复

- `blocks.rs` 新增 `PaintedText`：Rich 文本段按
  core::tag_spans 文法单点切段，标签包
  `mn-tag-text` 同类同值；Text 与 Highlight 消费，
  Strong/Em/Underline 子段递归同路。
- `icons.rs` callout 五变体与 iOS 同语义：tip
  灯泡、warning 三角、important 感叹圆、caution
  感叹八角、note 信息圆；旧星/旗/X 圆退役零残留。
- 探针 `tests/probe_seed_web_parity.mjs`：种子篇
  标签成形/字色、TIP 灯泡、无段落骨架 + 截图。
- verify_rustweb §97 锁涂装单点与图标语义。

## 验证

- Web 构建成功（dist ready，wasm 4,590,590 B；
  多线构建互抢约 33 分钟）。
- 探针 probe_seed_web_parity ALL PASS（标签成形
  rgb(0,91,187)、TIP 灯泡、段落无骨架），截图
  your_files/seed-web-parity/web-mix-parity.png：
  #旅行 蓝字 chip、灯泡图标在位；待办 ** 仍在
  （todobold 线合流后消失，不冒充已修）。
- verify_rustweb §97 静态锁 PASS（整档合流跑）。
- 模拟器 iOS 对照图 ios-mix-1/2 在案（本线未改
  iOS）；云端浏览器生产域交叉验证归主线部署后。
