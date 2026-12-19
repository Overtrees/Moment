# 附件写删入保存世代队列（2026-12-08）

> 状态：证据层历史记录（落码账）· 适用端 Web（core
> 语义双端）· 最近核对 2026-12-08
> 结论状态：现行

基线 `84a9c96`，分支 `feat/attachq`。承 C2 保存世代
遗留「附件 put/delete 未入世代队列」。卡块冻结零触
碰，未部署、未推送、未合 `main`。

## 一、评估：该入队，但不能按普通笔入队

旧形态 `put_attachment` / `delete_attachments` 绕队
列直写 IDB，竞速面三处：

1. put 与导入屏障交错：put 提交在导入前、IDB 事务
   创建（open_db 时序）在导入清附件店后落地，复活
   无引用孤儿字节。
2. delete 与导入交错：定删回收 delete 提交在导入
   前、落地在替换后，删掉导入字节成悬空引用。
3. 同 id 写删交错终态由事务创建序而非提交序决定。

但普通笔语义不适配附件：同键合并作废会让 put 调用
方拿到 Ok 却字节未存（随后插块成悬空引用）；屏障
作废同理——附件字节增删是增量事实，不被整表快照
覆盖，作废即撒谎。故新增第三笔类。

## 二、机制：保序笔（ordered）

core::save_gen `submit_ordered`：不合并、不被合并、
屏障不作废保留队列位在屏障之前落地（增量先落、整
表替换收口），与四整表面同队 FIFO，提交序即落地
序，等待即真实落地（永不 Superseded）。Web 门面六
写面全经 seq_acquire（memo/manifest 普通、full/
import 屏障、attach put/delete 保序，键
`attach:{id}` / `attach-del:{首id}+{n}`）。

代价登记：大附件 put（≤12MiB IDB 写）在队期间后续
memo 保存排队等待——串行一致性换延迟，IDB 单写通
常毫秒级；杀页时排队 put 丢失与调用方流程同亡，
manifest/块未登记，终态一致（孤儿由冷启对账回收，
既有不变式不变）。

## 三、manifest 登记收进漏斗

put 入队拉长 await 窗口，旧调用方「await 前读整表、
await 后整表 set+save」并发覆盖丢登记面放大。
`store_attachment` 签名改持 manifest 信号：字节落
地后新鲜重读、同步段插入条目 set、再落盘
（register_manifest 单点）；去重回填同路且候选条目
已被并发回收时不复活。三入口（媒体/附件/粘贴）删
整表持有。媒体批内逐文件登记落盘（同键合并只落最
新整表，最新含先到条目）。

## 四、失败用户面

- put：调用方既有 `attach.*_save_failed` 文案徽标
  保留（行为锁 probe_attachment_failures），门面只
  记 Diag 不重复投；粘贴路此前只有 Diag 无用户面，
  补 `attach.save_failed` 徽标。
- delete：此前调用方 `let _ =` 静默吞，门面同四整
  表面口径投 `errbadge.save_write`。
- 冷启对账删字节不入队不投徽标（登记）：快照裁决
  （三重守卫+双读复核）刚完成，入队延后只放大快
  照陈旧窗口；失败记账下次冷启重试。

## 五、证据

- core save_gen 转移测 8→12：保序笔屏障存活先落、
  同键不合并、普通笔不合并保序笔、保序+屏障 FIFO
  不死锁。
- 新探针 probe_attach_queue（L1 deploy，行为锁）：
  并发双插入双登记、插入+打字同落盘、并发插入杀
  页三不变式、delete 失败徽标+字节残留。
- verify_rustweb §88 扩六写面接线锁。
- 门禁数字见提交信息（cargo workspace /
  verify_rustweb / 相关探针实测）。

## 六、登记残留

- 并发同内容去重竞速：两路同字节同名并发入店都未
  见登记时各存一份（去重命中率问题，非一致性；终
  态双块双字节自洽）。
- 定删回收快照陈旧：reclaim_after_purge 以删后快
  照算孤儿，与并发插入交错时新字节可能被误判孤儿
  （SessionRegistry 在途集未被该路消费）；队列只定
  序不治快照，另批处理。
- iOS 同步串行天然满足语义，无 FFI 变更。
