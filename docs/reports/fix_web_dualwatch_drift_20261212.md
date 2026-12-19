# probe_dualwatch drift=1 定因修复（2026-12-12）

> 状态：证据层历史记录 · 适用端 Web ·
> 最近核对 2026-12-12 · 基线 93e56188（main）·
> 分支 fix/web-dualwatch-drift（未合 main）
> 结论状态：历史证据

## 现象

生产戳 dfa457bf2b verify_live 整档高负载 31 PASS/3 FAIL，probe_dualwatch 确定性红：boot2 首对账 drift=1、后续 equal 累增 drift 恒 1、3 断言红。旧戳 7e2950f68c 同法单跑 ALL PASS drift=0；dfa 归档低负载单跑亦 ALL PASS。

## 复现与定因（proven）

对 dfa 归档本地起服：单跑绿；4 路并行高负载旧探针 2/4 红（boot2 drift=1）。Diag 决策链 + IDB 内容直读实证：

- boot1 点首行实际触发「row new tap」建新篇，首个 `save_memo upserted … mirror=ok` 是建篇笔（空正文，IDB memos 店实读 text=""）。
- 打字笔排在其后：保险丝 + C2 保存队列 + Worker RPC（高负载 490–792ms）。
- 旧探针以任一 save_memo Diag 行为落定信号，建篇笔一落即导航卸载；打字笔 SQLite 主写已落、IDB 镜像被卸载截断。
- boot2 对账 `reconcile drift put=1 del=0`，收敛写回后 IDB 为打字正文（updatedAt 晚于建篇笔），后续冷启全等、drift 恒 1。

结论：探针量法竞态，非本批改动（看门狗两段标记/SW 首装判据/斜杠 pointerup）引入，非种子追加面（boot2 seed mix/studio append changed=false settled=true，与 fir 线种子样本不落盘/池孤儿化结论无冲突、本线未改其面）。产品侧双写顺序（SQLite 主写 → IDB 镜像）下卸载截断镜像是对账如实计 drift 并收敛、无数据丢失，dualwatch 计数语义不变；probe_dualwrite_drift 注入面继续锁 drift 不计 equal。

## 修复

tests/probe_dualwatch.mjs boot1 落定信号改锁行为：轮询 IDB memos 店含打字内容「双写观察探针落盘」（双写两面皆落盘）才冷启，断言 settled 态全等不变。产品代码零改动，纯 SQLite 口径（IDB 只降级/救援、镜像冻结）不回退，dual 显式形态计数面不变。

## 验证

- 负对照：旧探针对 dfa 归档 4 路并行 2/4 红，drift 签名同整档。
- 修复后对 dfa 归档 4 路并行 4/4 ALL PASS，boot2 equal=1 drift=0。
- 旧戳 7e2950f68c 归档单跑 ALL PASS。
- verify_docs / verify_rustweb 见合流前门禁账。

## 未验

整档 verify_live（合流统一跑）、生产域、真机终判。
