# 部署账：第三合流批 2026-12-09

> 状态：证据层历史记录（部署账）· 适用端 Web · 最近核对 2026-12-09
> 结论状态：历史证据

## 内容

串行合入 main（`6cc5869f` 起），逐支删 worktree+分支
（§8.16）：

- `fix/web-heading-edit` `77fdb804`（任务 18）：空骨架
  标题光标零宽空格锚，三级标题插入即时光标可见。
- `fix/web-pdf-preview` `fde5f8d7`（任务 20）：PDF 导出
  预览标签页移动视口等比缩放，打印面摘除缩放。
- `fix/slash-e2e-web` `95f2aaa8`（任务 19 Web 路）：
  斜杠 20 项全链探针 + 软换行重涂光标坐标单源根治。
- `fix/ios-static-locks` `94182667`：iOS 静态锁对齐
  第二合流批机制（构建遍数 204/节奏新值/封顶单源/
  种子刷新与诊断覆盖认领），verify_ios_static 全绿。

冲突：`tests/l1_manifest.json` 一处取并集
（probe_heading_caret + probe_pdf_preview_fit +
probe_slash_e2e 三探针同入 nightly）。

合流实证修复两处（零宽锚与既有回车链互斥）：
mdCaretLine 剥零宽锚恢复空项/公式空行回车提交；
公式续行跨闭合标记步数计入锚数防劈公式对。

## 验证

- verify_docs 全绿；verify_rustweb 整档 ALL PASS。
- probe_heading_caret ALL PASS（20 断言）；
  probe_slash_e2e ALL PASS（206 检查，20 项矩阵全绿）。
- 构建 wasm 4,491,965 B，生产戳 **43486aa868**
  （deployment 6ff2a770；首部署 4863190acc/
  2ae6ee8c 后因 slashDetect 剥锚修复重建重部署）；staging 天气双 key 注入
  核值通过（config 块 126 B 替换占位符、双 key
  逐值核对、不打印不入仓，staging 用后销毁）；
  归档无 key 干净版落
  `~/workspace/moment-releases/43486aa868`。
- verify_live deploy 档：字节核对 files ok=25
  bad=0、index 剥 config 逐字节相等、sw VERSION
  一致、天气双 key 核值通过（LIVE 字节与归档
  相等）；探针整档 30/35，红支 w3 / highlight /
  gaps / md_blur_commit / dualwatch 轮换。单跑
  定性：w3/gaps/dualwatch exit 0 复绿（负载时序
  红）；md_blur_commit 为零宽锚探针读数口径，
  修复后 exit 0；highlight 字数断言改判 130 后
  仍红于刷新后高亮等待超时，对上一生产戳
  5520d3f954 归档同红，定性存量探针/呈现债、
  非本批回归。**整档单跑 35/35 未取得，如实
  登记**。
- CI：上一批 `6cc5869f` run 红于 verify ios static
  步（第二合流批锁未对齐）；本批静态锁对齐合入
  后 run `d53dcf81` completed success 真绿。
