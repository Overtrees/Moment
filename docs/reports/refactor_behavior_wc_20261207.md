# 行为锁 W-c 集成面（2026-12-07）

> 状态：证据层历史记录 · 适用端 Web/桥 · 最近核对 2026-12-07

依据行为锁审计 W-c（G7/G8/G9）。三支新行为测入册，
锁行为不锁代码/日志；真缺陷只登记（编辑会话面与
W1 并行未碰，卡块冻结未动）。

## 1. G7 搜索命中口径 `probe_search_hits`（L2/nightly）

256 行 27 断言，实跑两遍 ALL PASS。18 篇夹具锁：
命中集与序（置顶→updatedAt 降序）、待删排除、
大小写不敏感、词内子串、#标签、%/_ 字面、meta
可搜、空态与清空恢复。双路分叉登记（断言锁 Web
现行，统一时同批改判）：D1 跨段短语存储命中 Web
不命中；D2 跨字段带空格 Web 命中存储不命中；
D3 link-card meta.title Web 命中存储不命中。
搜索态同组折叠是否自动展开待裁定。

## 2. G8 附件失败面 `probe_attachment_failures`（L2/nightly）

194 行 26 断言 ALL PASS。覆盖三 errbadge 支
（非图片/读失败/put 失败）+ 附件路 save_failed、
混合批整批一徽标、重复附件、12MiB。缺陷登记：
无超大文件拒绝面（全量入 IDB，配额耗尽才呈现）、
重复附件不去重（字节线性膨胀）；断言锁现状，
上限/去重口径待裁定后改判。

## 3. G9 桥 scope 负测 + relay 单测

`bridge/relay/worker.test.mjs` 405 行 16 测
（node --test，CI 新增 setup-node 22 + 步）：read-only
配对调 write/ops/uitest 全集逐件 scope_denied 且
设备零收到、层间不互含、配对拒绝路径、转发/限速/
设备挑战恢复/revoke。变异验证：关 scope 门恰红、
还原绿。Swift 面第二道门（MomentBridgeTools
分发器）本机无 iOS 工具链未实跑，登记待 iOS 场景
`bridge_scope_negative`（tree 出包随跑），不假绿。
观察登记：secret 非恒时比对、限速计数在 scope 门
之前、tools/list 不按 scope 过滤、pending 配对
可覆盖、ping 不查 authed。

## 4. probe_drag_sort 量法同步

run-host 展开三处已在树（S3 债⑤）；补 settle
落定轮询（与 probe_b_group 同口径）替撤销/重做
固定 sleep。

## 5. 门禁

verify_rustweb / verify_docs 全绿（见提交账）；
manifest 107 支（新增两支 L2/nightly/behavior）。
