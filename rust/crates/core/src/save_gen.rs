//! 保存世代状态机（C2 保存世代单源，2026-12-07）。
//!
//! 原意图与竞速面：双端保存语义此前各一套隐含约定——
//! Web 每笔 persist 独立 spawn 异步落盘（SQLite 主写
//! await 后再写 IDB 镜像），并发笔交错时旧笔的镜像段
//! 可在新笔之后落地、旧内容覆盖新内容；导入替换
//! （save_all）与在途旧会话保存竞速时旧篇可复活。
//! iOS persist 为同步串行（主线程直写 FFI），天然无
//! 交错，但语义未成文、与 Web 无共同判据。
//!
//! 本机把语义写成纯状态机，双端落盘队列只作适配层：
//! - 世代号 gen：每笔提交单调递增，终态以最高 gen 为
//!   准，旧 gen 永不在新 gen 之后落地。
//! - 同键合并：排队中同键旧笔被新笔取代（作废），新
//!   笔占旧笔队列位——连打只落最后一笔终态。
//! - 异键 FIFO：不同键按提交序串行落地，互不越位。
//! - 屏障作废（对账/导入替换）：屏障提交即推进 epoch，
//!   排队中旧 epoch 普通笔全作废（旧会话不复活）；运行
//!   中笔不抢占，屏障在其后落地。屏障后新提交属新
//!   epoch，正常排队。
//! - 保序笔（ordered，附件 put/delete）：内容不被屏障
//!   快照覆盖（字节增删是增量事实、非整表快照），故屏
//!   障不作废保序笔——其保留队列位在屏障之前落地，
//!   屏障的整表替换（导入清附件店）随后收口，提交序
//!   即落地序。保序笔不参与同键合并（put 后 delete 同
//!   id 两笔都须落地、终态由序决定，合并作废会让调用
//!   方误以为已存/已删）；普通笔亦不合并保序笔。
//! - 串行单飞：任一时刻至多一笔 Running，complete
//!   推进下一笔；作废笔永不进入 Running。
//! - 取消推进（A3，2026-12-11）：写面 future 在 await
//!   点被卸载取消时 complete 永不执行，运行位永久占
//!   用、后续保存整会话静默不落盘。适配层票据守卫
//!   Drop 时 cancel 本笔：运行笔取消即推进队首、排
//!   队笔取消即摘除出队，已作废/已完成笔 cancel 为
//!   Absent 无-op（不误推队列）。取消笔可能已部分落
//!   地，推进只解堵不回滚——底层写序由平台串行面
//!   （IDB 事务创建序 / SQLite Worker 队列）保持。
//!
//! 消费方：Web persist 门面串行适配（save_memo_delta /
//! save_backup_full / save_all / save_manifest 普通/屏障
//! 笔 + put_attachment / delete_attachments 保序笔全经
//! 本机排队）；iOS 同步串行天然满足本机语义，适配为
//! 语义对照（静态门锁 persist 同步直写、无异步队列）。

use std::collections::VecDeque;

/// 一笔保存的票据：id 全机唯一，gen 世代号，epoch
/// 屏障代，key 合并键（篇 id / manifest / envelope /
/// attach:{id}），barrier 是否屏障笔（全量/导入替换），
/// ordered 是否保序笔（附件 put/delete，屏障不作废、
/// 不合并，见模块头）。
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct SaveTicket {
    pub id: u64,
    pub gen: u64,
    pub epoch: u64,
    pub key: String,
    pub barrier: bool,
    pub ordered: bool,
}

/// 提交裁决：Run 立即落地；Queued 排队等推进；
/// Coalesced 同键排队旧笔被本笔取代（replaced 为被
/// 作废旧票，适配层须唤醒其等待方按「已被新笔覆盖」
/// 收口，不得让其落地）。
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum SubmitDecision {
    Run,
    Queued,
    Coalesced { replaced: SaveTicket },
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct SubmitOutcome {
    pub ticket: SaveTicket,
    pub decision: SubmitDecision,
    /// 本次提交顺带作废的排队笔（屏障作废旧 epoch 普
    /// 通笔全集；普通/保序提交恒空）。适配层逐笔唤醒
    /// 按 Superseded 收口。
    pub invalidated: Vec<SaveTicket>,
}

/// 取消裁决：Advanced 运行笔被取消、队首已推进为
/// Running（适配层唤醒之，None = 队列排空回空闲）；
/// RemovedQueued 排队笔被取消摘除、其余 FIFO 不动；
/// Absent 票据不在机内（已被合并/屏障作废或已完成），
/// 无-op 不误推队列——守卫 Drop 与作废收口竞速时靠
/// 此收敛。
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum CancelOutcome {
    Advanced(Option<SaveTicket>),
    RemovedQueued,
    Absent,
}

/// 保存世代状态机（纯逻辑，无 IO）。
#[derive(Default)]
pub struct SaveGenMachine {
    next_id: u64,
    next_gen: u64,
    epoch: u64,
    running: Option<SaveTicket>,
    queue: VecDeque<SaveTicket>,
}

impl SaveGenMachine {
    pub fn new() -> Self {
        Self::default()
    }

    pub fn epoch(&self) -> u64 {
        self.epoch
    }

    pub fn running(&self) -> Option<&SaveTicket> {
        self.running.as_ref()
    }

    pub fn queued_len(&self) -> usize {
        self.queue.len()
    }

    fn mint(&mut self, key: &str, barrier: bool, ordered: bool) -> SaveTicket {
        self.next_id += 1;
        self.next_gen += 1;
        SaveTicket {
            id: self.next_id,
            gen: self.next_gen,
            epoch: self.epoch,
            key: key.to_string(),
            barrier,
            ordered,
        }
    }

    fn enqueue(&mut self, ticket: SaveTicket, invalidated: Vec<SaveTicket>) -> SubmitOutcome {
        // 直跑前提：无运行笔且队列空——屏障保留保序笔时
        // 队列非空，屏障必须排保序笔之后，不得越位直跑。
        if self.running.is_none() && self.queue.is_empty() {
            self.running = Some(ticket.clone());
            SubmitOutcome {
                ticket,
                decision: SubmitDecision::Run,
                invalidated,
            }
        } else {
            self.queue.push_back(ticket.clone());
            SubmitOutcome {
                ticket,
                decision: SubmitDecision::Queued,
                invalidated,
            }
        }
    }

    /// 提交普通笔（同键合并 + 异键 FIFO）。合并只取代
    /// 排队中的普通笔——保序笔内容不被整表快照覆盖，
    /// 永不被合并作废。
    pub fn submit(&mut self, key: &str) -> SubmitOutcome {
        let ticket = self.mint(key, false, false);
        if self.running.is_none() {
            return self.enqueue(ticket, Vec::new());
        }
        // 同键排队旧笔被取代：新笔占其队列位（FIFO 位
        // 置不漂移），旧笔作废永不落地。
        if let Some(pos) = self
            .queue
            .iter()
            .position(|t| t.key == key && !t.barrier && !t.ordered)
        {
            let replaced = self.queue.remove(pos).expect("pos in queue");
            self.queue.insert(pos, ticket.clone());
            return SubmitOutcome {
                ticket,
                decision: SubmitDecision::Coalesced { replaced },
                invalidated: Vec::new(),
            };
        }
        self.enqueue(ticket, Vec::new())
    }

    /// 提交保序笔（附件 put/delete）：不合并、不被合并、
    /// 屏障不作废——与一切写面同队 FIFO，提交序即落地
    /// 序。调用方等待的即真实落地（永不 Superseded），
    /// 「已存/已删」回执不撒谎。
    pub fn submit_ordered(&mut self, key: &str) -> SubmitOutcome {
        let ticket = self.mint(key, false, true);
        self.enqueue(ticket, Vec::new())
    }

    /// 提交屏障笔（全量写回/导入替换）：推进 epoch，
    /// 排队中旧 epoch 普通笔全作废，保序笔保留队列位
    /// 在屏障之前落地（其增量事实先落、整表替换收口）；
    /// 运行中笔不抢占，屏障排其后。屏障自身不参与同
    /// 键合并。注意屏障只在队列空（无运行笔且无保序
    /// 笔保留）时直跑，否则排队等推进。
    pub fn submit_barrier(&mut self, key: &str) -> SubmitOutcome {
        self.epoch += 1;
        let ticket = self.mint(key, true, false);
        let mut invalidated = Vec::new();
        let mut retained = VecDeque::new();
        for t in self.queue.drain(..) {
            if t.ordered {
                retained.push_back(t);
            } else {
                invalidated.push(t);
            }
        }
        self.queue = retained;
        // 不变式：运行位空 ⇒ 队列空（submit 直跑 /
        // complete 推进队首），故保留保序笔时必有运行
        // 笔推进，屏障排保序笔后不死锁。
        self.enqueue(ticket, invalidated)
    }

    /// 运行笔完成：推进队首为 Running 并返回之（适配
    /// 层唤醒其等待方落地）；队列空返回 None。完成 id
    /// 与运行笔不符时不推进（防重复/错位 complete 把
    /// 队列推乱），返回 None。
    pub fn complete(&mut self, id: u64) -> Option<SaveTicket> {
        match &self.running {
            Some(t) if t.id == id => {}
            _ => return None,
        }
        self.running = self.queue.pop_front();
        self.running.clone()
    }

    /// 取消一笔（写面 future 被卸载取消，适配层守卫
    /// Drop 调用）：运行笔取消等同 complete 推进队首
    /// （解堵，取消笔不回滚）；排队笔取消摘除出队、
    /// 永不进入 Running；不在机内返回 Absent 无-op。
    pub fn cancel(&mut self, id: u64) -> CancelOutcome {
        if self.running.as_ref().map(|t| t.id) == Some(id) {
            self.running = self.queue.pop_front();
            return CancelOutcome::Advanced(self.running.clone());
        }
        if let Some(pos) = self.queue.iter().position(|t| t.id == id) {
            self.queue.remove(pos);
            return CancelOutcome::RemovedQueued;
        }
        CancelOutcome::Absent
    }

    /// 票据是否仍可落地（适配层落地前自检）：必须是
    /// 当前 Running 且 epoch 未被屏障越过（运行笔 epoch
    /// 可小于现行 epoch——屏障只作废排队笔，运行笔照
    /// 常落地后屏障再落，序仍单调）。
    pub fn is_runnable(&self, ticket: &SaveTicket) -> bool {
        self.running.as_ref().map(|t| t.id) == Some(ticket.id)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn run_ids(m: &mut SaveGenMachine, first: &SaveTicket) -> Vec<u64> {
        // 模拟适配层：逐笔 complete 并收集落地序。
        let mut order = vec![first.id];
        let mut cur = first.id;
        while let Some(next) = m.complete(cur) {
            order.push(next.id);
            cur = next.id;
        }
        order
    }

    #[test]
    fn single_submit_runs_immediately() {
        let mut m = SaveGenMachine::new();
        let o = m.submit("memo-a");
        assert_eq!(o.decision, SubmitDecision::Run);
        assert_eq!(o.ticket.gen, 1);
        assert!(m.is_runnable(&o.ticket));
        assert_eq!(m.complete(o.ticket.id), None);
        assert!(m.running().is_none());
    }

    #[test]
    fn same_key_queued_coalesces_latest_wins() {
        // 连打交错：A1 运行，A2/A3 排队同键——A2 作废、
        // 只落 A1→A3，终态为最高 gen（旧写不覆盖新写）。
        let mut m = SaveGenMachine::new();
        let a1 = m.submit("a").ticket;
        let a2 = m.submit("a");
        assert_eq!(a2.decision, SubmitDecision::Queued);
        let a3 = m.submit("a");
        match &a3.decision {
            SubmitDecision::Coalesced { replaced } => {
                assert_eq!(replaced.id, a2.ticket.id);
            }
            d => panic!("expected coalesced, got {d:?}"),
        }
        assert_eq!(m.queued_len(), 1);
        assert_eq!(run_ids(&mut m, &a1), vec![a1.id, a3.ticket.id]);
        assert!(a3.ticket.gen > a2.ticket.gen);
    }

    #[test]
    fn different_keys_fifo_no_overtake() {
        let mut m = SaveGenMachine::new();
        let a = m.submit("a").ticket;
        let b = m.submit("b").ticket;
        let c = m.submit("c").ticket;
        assert_eq!(run_ids(&mut m, &a), vec![a.id, b.id, c.id]);
    }

    #[test]
    fn coalesce_keeps_fifo_position() {
        // a 运行，b 排队，a2 排队后 a3 取代 a2 占其位：
        // 落地序 a→b→a3，异键 b 不被合并笔越位。
        let mut m = SaveGenMachine::new();
        let a = m.submit("a").ticket;
        let b = m.submit("b").ticket;
        let _a2 = m.submit("a").ticket;
        let a3 = m.submit("a").ticket;
        assert_eq!(run_ids(&mut m, &a), vec![a.id, b.id, a3.id]);
    }

    #[test]
    fn barrier_invalidates_queued_old_epoch() {
        // 导入替换：旧会话排队笔全作废不复活，屏障在运
        // 行笔后落地，屏障后新笔属新 epoch 正常排队。
        let mut m = SaveGenMachine::new();
        let a1 = m.submit("a").ticket;
        let a2 = m.submit("a").ticket;
        let b1 = m.submit("b").ticket;
        let bar = m.submit_barrier("import");
        assert_eq!(bar.decision, SubmitDecision::Queued);
        assert_eq!(bar.ticket.epoch, 1);
        let inv: Vec<u64> = bar.invalidated.iter().map(|t| t.id).collect();
        assert_eq!(inv, vec![a2.id, b1.id]);
        let c1 = m.submit("c").ticket;
        assert_eq!(c1.epoch, 1);
        assert_eq!(run_ids(&mut m, &a1), vec![a1.id, bar.ticket.id, c1.id]);
    }

    #[test]
    fn barrier_on_idle_runs_and_bumps_epoch() {
        let mut m = SaveGenMachine::new();
        let bar = m.submit_barrier("full");
        assert_eq!(bar.decision, SubmitDecision::Run);
        assert_eq!(m.epoch(), 1);
        assert!(bar.invalidated.is_empty());
    }

    #[test]
    fn complete_mismatch_does_not_advance() {
        // 重复/错位 complete 不得把队列推乱（负对照）。
        let mut m = SaveGenMachine::new();
        let a = m.submit("a").ticket;
        let b = m.submit("b").ticket;
        assert_eq!(m.complete(b.id), None);
        assert_eq!(m.running().map(|t| t.id), Some(a.id));
        assert_eq!(m.complete(a.id).map(|t| t.id), Some(b.id));
        assert_eq!(m.complete(a.id), None);
        assert_eq!(m.running().map(|t| t.id), Some(b.id));
    }

    #[test]
    fn ordered_survives_barrier_and_lands_before_it() {
        // 附件 put 排队中遇导入屏障：普通笔作废、保序
        // 笔保留队列位先落、屏障整表替换随后收口——
        // put 不得在导入清店之后落地复活孤儿。
        let mut m = SaveGenMachine::new();
        let a1 = m.submit("memo-a").ticket;
        let put = m.submit_ordered("attach:f1");
        assert_eq!(put.decision, SubmitDecision::Queued);
        let stale = m.submit("memo-b").ticket;
        let bar = m.submit_barrier("import");
        assert_eq!(bar.decision, SubmitDecision::Queued);
        assert_eq!(
            bar.invalidated.iter().map(|t| t.id).collect::<Vec<_>>(),
            vec![stale.id]
        );
        let after = m.submit_ordered("attach:f2").ticket;
        assert_eq!(
            run_ids(&mut m, &a1),
            vec![a1.id, put.ticket.id, bar.ticket.id, after.id]
        );
    }

    #[test]
    fn barrier_after_ordered_fifo_no_deadlock() {
        // 保序笔运行+排队时屏障排其后逐笔推进收口，
        // 终态运行位与队列双空（不死锁）。
        let mut m = SaveGenMachine::new();
        let put = m.submit_ordered("attach:f1").ticket;
        let del = m.submit_ordered("attach-del:f1").ticket;
        let bar = m.submit_barrier("import");
        // put 运行中：屏障排 del 后。
        assert_eq!(run_ids(&mut m, &put), vec![put.id, del.id, bar.ticket.id]);
        assert!(m.running().is_none() && m.queued_len() == 0);
    }

    #[test]
    fn ordered_same_key_never_coalesces() {
        // 同 id put→delete→put 三笔全落地、序定终态；
        // 合并任一笔都会让调用方回执撒谎（负对照）。
        let mut m = SaveGenMachine::new();
        let first = m.submit("memo-a").ticket;
        let p1 = m.submit_ordered("attach:f1");
        let d1 = m.submit_ordered("attach:f1");
        let p2 = m.submit_ordered("attach:f1");
        for o in [&p1, &d1, &p2] {
            assert_eq!(o.decision, SubmitDecision::Queued);
        }
        assert_eq!(m.queued_len(), 3);
        assert_eq!(
            run_ids(&mut m, &first),
            vec![first.id, p1.ticket.id, d1.ticket.id, p2.ticket.id]
        );
    }

    #[test]
    fn normal_submit_does_not_coalesce_ordered() {
        // 同键普通笔不得取代排队保序笔（键空间本不重
        // 叠，机制层仍锁死）。
        let mut m = SaveGenMachine::new();
        let first = m.submit("memo-a").ticket;
        let put = m.submit_ordered("attach:f1").ticket;
        let n1 = m.submit("attach:f1");
        assert_eq!(n1.decision, SubmitDecision::Queued);
        assert_eq!(run_ids(&mut m, &first), vec![first.id, put.id, n1.ticket.id]);
    }

    #[test]
    fn cancelled_write_future_without_cancel_advance_stalls_queue() {
        // A3 复现（负对照前提）：写面 future 持票跨 await
        // 落盘、正常路径才 complete 推进；组件卸载取消
        // = drop future，complete 永不执行。运行位永久
        // 占用，其后异键笔排队永不落地，同键新笔合并
        // 作废排队旧笔按 Ok 收口——调用方误以为已存，
        // 整会话静默不落盘。守卫修复路径见 cancel_* 测：
        // 同场景 drop 时 cancel 推进则队列恢复。
        use std::future::Future;
        use std::pin::Pin;
        use std::sync::Arc;
        use std::task::{Context, Poll, Wake};
        struct Noop;
        impl Wake for Noop {
            fn wake(self: Arc<Self>) {}
        }
        let mut m = SaveGenMachine::new();
        let a = m.submit("a").ticket;
        let a_id = a.id;
        let b = m.submit("b").ticket;
        // 写面 future：持票跨落盘 await，complete 在
        // await 之后（旧适配层 seq_finish 形态）。
        let mut write_face = Box::pin(async move {
            let _ticket = a;
            std::future::pending::<()>().await;
        });
        let waker = Arc::new(Noop).into();
        let mut cx = Context::from_waker(&waker);
        assert_eq!(Pin::as_mut(&mut write_face).poll(&mut cx), Poll::Pending);
        // 卸载取消：future 被 drop，complete 永不执行。
        drop(write_face);
        // 后续保存全堵死：异键 c 排队不落地。
        let c = m.submit("c");
        assert_eq!(c.decision, SubmitDecision::Queued);
        assert!(!m.is_runnable(&b));
        assert!(!m.is_runnable(&c.ticket));
        // 同键新笔合并作废排队旧笔（适配层按 Ok 收口
        // 的假象），队列仍堵死不恢复。
        let b2 = m.submit("b");
        match &b2.decision {
            SubmitDecision::Coalesced { replaced } => {
                assert_eq!(replaced.id, b.id);
            }
            d => panic!("expected coalesced, got {d:?}"),
        }
        assert_eq!(m.running().map(|t| t.id), Some(a_id));
        assert_eq!(m.queued_len(), 2);
        assert!(!m.is_runnable(&b2.ticket));
    }

    #[test]
    fn cancel_running_advances_next_and_session_recovers() {
        // A3 修复行为：运行笔取消（守卫 Drop）推进队
        // 首落地，其后新笔正常排队/直跑，整会话恢复
        // ——与负对照堵死场景同构、只差 cancel 推进。
        let mut m = SaveGenMachine::new();
        let a = m.submit("a").ticket;
        let b = m.submit("b").ticket;
        assert_eq!(m.cancel(a.id), CancelOutcome::Advanced(Some(b.clone())));
        assert!(m.is_runnable(&b));
        let c = m.submit("c").ticket;
        assert_eq!(run_ids(&mut m, &b), vec![b.id, c.id]);
        assert!(m.running().is_none() && m.queued_len() == 0);
        // 排空后取消运行笔回空闲，下一笔直跑不堵。
        let d = m.submit("d").ticket;
        assert_eq!(m.cancel(d.id), CancelOutcome::Advanced(None));
        let e = m.submit("e");
        assert_eq!(e.decision, SubmitDecision::Run);
        assert!(m.is_runnable(&e.ticket));
    }

    #[test]
    fn cancel_queued_removes_without_disturbing_fifo() {
        // 排队笔取消摘除、永不落地，其余笔 FIFO 序
        // 不动；同键新笔不再合并已摘除的取消笔。
        let mut m = SaveGenMachine::new();
        let a = m.submit("a").ticket;
        let b = m.submit("b").ticket;
        let c = m.submit("c").ticket;
        assert_eq!(m.cancel(b.id), CancelOutcome::RemovedQueued);
        assert_eq!(m.queued_len(), 1);
        let b2 = m.submit("b");
        assert_eq!(b2.decision, SubmitDecision::Queued);
        assert_eq!(run_ids(&mut m, &a), vec![a.id, c.id, b2.ticket.id]);
    }

    #[test]
    fn cancel_absent_is_noop_negative_control() {
        // 负对照：已作废（合并/屏障）、已完成、未知 id
        // 的 cancel 一律 Absent，运行位与队列纹丝不动
        // ——守卫 Drop 迟到不得误推队列或误杀运行笔。
        let mut m = SaveGenMachine::new();
        let a = m.submit("a").ticket;
        let b = m.submit("b").ticket;
        let b2 = m.submit("b").ticket;
        assert_eq!(m.cancel(b.id), CancelOutcome::Absent);
        assert_eq!(m.cancel(9999), CancelOutcome::Absent);
        assert_eq!(m.running().map(|t| t.id), Some(a.id));
        assert_eq!(m.queued_len(), 1);
        assert_eq!(m.complete(a.id).map(|t| t.id), Some(b2.id));
        assert_eq!(m.cancel(a.id), CancelOutcome::Absent);
        assert_eq!(m.running().map(|t| t.id), Some(b2.id));
        // 屏障作废笔同理。
        let stale = m.submit("stale").ticket;
        let bar = m.submit_barrier("import").ticket;
        assert_eq!(m.cancel(stale.id), CancelOutcome::Absent);
        assert_eq!(run_ids(&mut m, &b2), vec![b2.id, bar.id]);
    }

    #[test]
    fn cancel_queued_barrier_and_ordered_keep_semantics() {
        // 排队屏障取消：epoch 已推进不回退、已作废旧
        // 笔不复活，运行笔完成后后续笔正常落地。排队
        // 保序笔取消同摘除（附件写面卸载取消不堵队）。
        let mut m = SaveGenMachine::new();
        let a = m.submit("a").ticket;
        let stale = m.submit("stale").ticket;
        let put = m.submit_ordered("attach:f1").ticket;
        let bar = m.submit_barrier("import");
        assert_eq!(
            bar.invalidated.iter().map(|t| t.id).collect::<Vec<_>>(),
            vec![stale.id]
        );
        assert_eq!(m.cancel(bar.ticket.id), CancelOutcome::RemovedQueued);
        assert_eq!(m.epoch(), 1);
        let after = m.submit("after").ticket;
        assert_eq!(after.epoch, 1);
        assert_eq!(run_ids(&mut m, &a), vec![a.id, put.id, after.id]);
        // 保序笔运行中取消同样推进。
        let p1 = m.submit_ordered("attach:f2").ticket;
        let p2 = m.submit_ordered("attach:f2").ticket;
        assert_eq!(m.cancel(p1.id), CancelOutcome::Advanced(Some(p2.clone())));
        assert!(m.is_runnable(&p2));
    }

    #[test]
    fn generations_monotonic_across_barrier() {
        let mut m = SaveGenMachine::new();
        let g1 = m.submit("a").ticket.gen;
        let g2 = m.submit_barrier("import").ticket.gen;
        let g3 = m.submit("a").ticket.gen;
        assert!(g1 < g2 && g2 < g3);
    }
}
