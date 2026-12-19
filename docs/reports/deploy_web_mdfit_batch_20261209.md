# 部署账：编辑框收宽+去选择菜单+标签蓝字+标题光标+待办对齐批 2026-12-09

> 状态：证据层历史记录（部署账）· 适用端 Web · 最近核对 2026-12-09
> 结论状态：历史证据

## 内容

五支串行合入 main（`89f5b465`），逐支删 worktree+分支
（§8.16）：

- `fix/md-edit-fit` `affa7e5f`：MD 编辑态框收至文本宽
  fit-content（待办整宽例外）、四边留白负边距补偿
  零跳变，iOS 面饰同步（引用/callout 面宽、H1 底线
  收至文本宽；模拟器判读待 iOS 批）。
- `fix/web-no-selbar` `23074fa1`：正文区选择态菜单栏
  整链退役（呈现/触发/分发/op/桥出口，净删约 400
  行），只保留 / 菜单，卡块菜单不动。
- `fix/web-slash-tag` `a1e2928a`：斜杠标签插入即时
  蓝字（行内路补推派生重涂 + __mnPaint 保选区）。
- `fix/web-heading-caret` `5cdab92b`：插入标题光标锚
  骨架后文本节点，根治绘行末首字跳回。
- `fix/web-todo-align` `7a35eea5`：待办渲染样式对齐
  iOS（单行 34/左内距 6/gap 12/锚首行），导出面同步。

冲突 1 处：`editor.css`（mdfit 的 md 变体+待办整宽
与 noselbar 删浮条 CSS 相邻），取并集——保留编辑框
新形态、浮条 CSS 零残留，断言不削弱。

## 验证

- verify_docs 全绿；verify_rustweb 整档 ALL PASS；
  cargo test moment-core+moment-storage 全绿（183+
  其余组 0 failed）。
- 构建：touch 改动源码防旧缓存（共享 target 烘焙旧
  worktree 路径致 gen-index 读源失败，touch 生成器与
  build.rs 强制重编后通过），wasm 4,478,668 B，
  生产戳 **ed07640802**（deployment 5a516c62）。
- staging 天气双 key 注入核值通过（线上 config 块
  127 B 替换 `MN-APP-CONFIG:INJECT` 占位符、双 key
  与钥匙文件逐值核对、不打印不入仓，staging 用后
  销毁）；归档无 key 干净版落
  `~/workspace/moment-releases/ed07640802`。
- verify_live deploy 档：字节核对 files ok=25 bad=0、
  index 剥 config 逐字节相等、sw VERSION 一致、
  天气双 key 核值通过。探针整档两跑 32/35、34/35，
  红支轮换（gaps/bridge_input/attach_queue →
  dualwatch）且逐支单跑复绿、LIVE == ARCHIVE
  ed07640802，定性并行负载时序红；**整档单跑
  35/35 未取得，如实登记**。
- CI：本账推送后以新 run 为准核。
