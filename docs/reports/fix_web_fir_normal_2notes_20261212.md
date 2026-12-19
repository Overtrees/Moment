# fir 正常模式只显 2 篇定因修复（2026-12-12）

> 状态：证据层历史记录 · 适用端 Web ·
> 最近核对 2026-12-12 · 基线 e1ab3102（main）·
> 分支 fix/web-fir-normal-2notes（未合 main）
> 结论状态：现行

用户真机实报：fir 正常模式 Web 只显示《周末小旅行计划》
《阳台小花园手记》2 条，无痕显示 8 条。

## 定因（本机 Chromium 持久 profile 对生产 dist 复现）

三洞同族——呈现集与落盘集分家：

1. **种子样本不落盘**：双后端皆空时 `load_state` 回 None，
   应用以内存样本（8 篇）呈现且永不落盘，每冷启复演
   `load decision: both backends empty`。首笔单篇 delta
   （新建/编辑/置顶/删除）即在空库上造出只含被触篇的
   部分库；冷启后未触种子全消失。复现：fresh 新建一篇
   后冷启 `loaded persisted memos=1`，只剩新篇。
2. **池指纹铸造孤儿化默认池**：`moment_pool_v1` 缺失且
   IDB 无存量（或 IDB open 失败误报无存量）即铸随机指纹
   开新空池，OPFS 默认池完整存量无人探。复现：存量库
   追加后清 LS+IDB（OPFS 保留）冷启铸指纹、只见种子
   样本，存量集不可达。
3. **studio 追加写回漏条件**：加载写回收敛条件含
   `seed_mix_changed` 漏 `seed_studio_changed`，studio
   单独追加不落盘、每冷启重追加。

用户形态与 1+2 叠加一致：正常模式库为部分库（只剩
追加/被触的 mix+studio），无痕全新分区样本 8 篇。

## 修复

- 样本呈现同趟 `save_backup_full` 整集落盘收口，Diag
  `seed sample persisted memos=8`；写门拒绝记 warn 不
  冒充已落。
- 写回收敛条件补 `seed_studio_changed`。
- storage-worker 池候选泛化（db_name/删源/恢复合并）：
  指纹池空 → 探默认池整池搬运（源保留）；指纹池已有
  部分库 → 默认池缺失篇并回（同 id 当前池为准、种子旗
  OR、manifest/avatars 当前优先），源池保留不删，
  `pool renamed:` Diag 留痕。默认池永不入清理删除面。
- 已受影响库恢复路径：升级后首启自动并回默认池缺失
  篇；默认池源保留，可重复幂等。绝不删库/重播种掩盖。

## 数据四维

- 实时：样本落盘与呈现同趟；恢复合并在 init 选池期
  完成，首绘即完整集。
- 准确：并集同 id 当前池为准，不覆盖现行编辑；种子旗
  OR 单调。
- 完整：样本整集、存量缺失篇并回、源池保留三重不丢。
- 可靠：候选装池失败零动作不阻断就绪；搬运校验同既有
  篇数+哈希对账；Diag 记 seed gate/pool renamed/load
  source 篇数，断点可读。

## 验证

探针 `tests/probe_web_fir_2notes.mjs`（L2 nightly）对
新 dist（wasm 4,728,272 B）单跑 9 断言 ALL PASS：
fresh 样本落盘 Diag、新建冷启 memos=9、存量追加写回
memos=8、LS+IDB 分家后池搬运恢复 memos=8 且存量篇
在场、恢复后冷启幂等。负对照同探针对旧戳 dfa457bf2b
归档 6 红：fresh 冷启 memos=1、分家冷启 both backends
empty 只见样本，病签名复现。verify_rustweb ALL PASS、
verify_docs 全绿。

未验：fir 真机终判归用户（升级后首启看存量集是否
并回、Diag `pool renamed`/`loaded persisted memos=`）。
