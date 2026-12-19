# 部署账：第五合流批 2026-12-09

> 状态：证据层历史记录（部署账）· 适用端 Web · 最近核对 2026-12-09
> 结论状态：历史证据

## 内容

串行合入 main（`7ac2fc5f` 起），逐支删 worktree+分支
（§8.16）；任务 36 在 `fix/attach-no-limit` 上续
（attachlimit/attachstream 两 worktree 保留）、任务 37
独立分支未动：

- `fix/probe-debt`（任务 27）：存量探针债三支定性
  探针过期改锁行为。
- `docs/inline-mix-eval`（任务 29）：自适配块同行
  混排评估（只评估）。
- `docs/inline-atom-gate`（任务 30）：行内原子旧版
  降级止损门实测（不过门）+ 探针。
- `fix/ios-heading-edit-session`（任务 28）：标题/
  引用中文组字自动退出根治、预览点按内容底缘判据
  双端。
- `fix/ios-pickup-preview`（任务 31+34）：拾起预览
  单因子等比、删除双机制评估、拾起手感打磨。
- `fix/atom-fidelity`（任务 32）：旧端未知节点不
  透明原子占位保真双端。
- `fix/attach-no-limit`（任务 35）：附件与导入备份
  无上限、存储不足明确报错。
- `fix/web-pickup-delete`（任务 33）：Web 文本/MD
  族拾起删除菜单接入、打磨参数同值。

冲突处置：verify 锁 RD253-50 组字、51 保真、
52 拾起等比、53 打磨（原 50/50/50/51 顺延）；
verify_rustweb §91 保真、§92 Web 拾起（原双 91
顺延）；atom_gate_probe 取保真版；DOCS 索引重
生成。静态锁对齐一提交：拾起令牌单点改判 13 红、
构建名单补 DragLift、SZ216 两文件拆分
（RunPaste/WidthCappedLayout）。FFI
store_attachment checksum bindgen 重生 27467
（任务 35 注释漂移补齐）。wasm 预算续更
4,527,138（合流实测 4,524,138 +3,000）。

## 验证

- verify_docs 全绿；verify_rustweb ALL PASS；
  verify_ios_static STATIC ALL PASS；cargo
  core/storage/ffi 全过（checksum 补齐后）。
- 生产戳 **87123e40db**（deployment 9f71dde6，
  wasm 4,524,138 B）；staging 天气双 key 注入
  核值通过、staging 已销毁；归档无 key 落
  `~/workspace/moment-releases/87123e40db`。
- verify_live deploy 整档：字节 files ok=25
  bad=0、index 剥 config 逐字节相等、sw VERSION
  一致、双 key 核值通过；探针整档 **34/35**，
  唯一红 probe_md_bistate AL-7 期望与任务 28
  内容底缘新判据冲突（点代码内容下半进编辑、
  非旧过半走下方），探针改锁新判据双分支后
  对归档直跑全过。highlight/w3/gaps 随任务 27
  改判整档复绿。**整档单跑 35/35 未取得，
  如实登记**（改判后未整档复跑）。
- CI 与 0.9.133 出包见 CHANGELOG/release 账。
