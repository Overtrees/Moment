# 登记遗留批一（2026-12-08）：搜索分叉 / 附件口径 / relay 五项

> 状态：证据层历史记录 · 适用端 Web/桥 · 最近核对 2026-12-08
> 结论状态：现行

依据 `refactor_behavior_wc_20261207.md` 登记三组，
三线并行落码、统一验证。卡块冻结零触碰。

## 1. 搜索双路分叉 D1–D3 统一

精确并集口径：core 双形态 haystack——`spaced`
（标题+文本类字段空格拼接，旧 Web 形态）∪ `plain`
（doc 节点 text 无分隔拼接，旧存储形态），查询
trim+Unicode 小写后任一形态子串命中。D1 跨段、
D2 跨字段带空格、D3 link-card meta.title 全命中；
「甲乙」无空格跨字段两旧口径皆不命中、统一后仍
不命中（负对照保留）；附件名、卡片顶层 url、
attrs.href 不扩入。

- 新增 `rust/crates/core/src/search.rs` 单源判定
  （字段收集逐字迁移旧 Web walk），6 单测。
- Web `list.rs` 删本地 walk 消费 core；storage 索引
  双形态落列+FTS 双列，`search` 改候选生成+core
  复验，旧库单事务迁移重建（版本戳 1，失败回退
  全扫不阻断开库），NUL→U+FFFD 防截断漏候选。
- 契约测 29 查询 storage vs core 同集同序；
  `probe_search_hits` D1 断言改判注血统。
- 遗留：iOS Swift 补充扫描成冗余额外面，退役归
  iOS 线（tree 出包验）。

## 2. 附件超大拒绝 + 去重

全仓无单件上限口径（导入包限额 2026-11-29 已裁
全删），以 **12MiB 为界：>12MiB 拒绝、恰 12MiB
接受**，只管新增入店三入口，导入路不设门。

- 新增 `rust/apps/web/src/attach.rs` 单漏斗
  `store_attachment`：超大拒绝→内容去重→put+
  manifest 登记（hash=core FNV-1a64）；媒体/附件/
  粘贴三入口全接入，先 File.size 预检。
- 用户面新键 `attach.too_large` 五包同步，errbadge
  同既有式，媒体路整批只提示一次。
- 去重同 (hash,size,name,type) 候选回读逐字节
  复核才复用 fid；异名同字节各存（manifest 兼
  呈现标签，登记口径）；多块共引孤儿判定认引用
  集，W-b 对账口径不变。
- 探针断言 26→35 锁拒绝/去重/负对照。
- 遗留：iOS 原生入口未同步上限/去重，双端同规
  待排期。

## 3. relay 五观察项

- secret 恒时比对：mcp/revoke 改走 `hashEqualHex`
  单点，无 `===` 残留。
- 限速移到 scope 门后：被拒不耗配额。
- tools/list 按 scope 过滤（与受理门共用
  `requiredScope`）；manifestHash 仍全量 47 件。
  注意：非全 scope 配对清单变短。
- pending 不可覆盖：异身份 409、同身份幂等、
  过期/吊销可重开。
- ping 查 authed：未认证不回 pong 不刷新、不断连。
- worker.test.mjs 16→21 测逐项锁，变异抽验恰红。

## 4. 验证账

- cargo test --workspace 全绿（475 通过口径）；
  relay node --test 21/21。
- 本地 dist（MOMENT_SQLITE=1，主 wasm
  4,476,263 B，预算续更 4,479,263 注归因）：
  probe_search_hits ALL PASS、
  probe_attachment_failures 35/35 ALL PASS。
- verify_rustweb ALL PASS、verify_docs 全绿。
