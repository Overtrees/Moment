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
//!   排队中旧 epoch 笔全作废（旧会话不复活）；运行中
//!   笔不抢占，屏障在其后落地。屏障后新提交属新
//!   epoch，正常排队。
//! - 串行单飞：任一时刻至多一笔 Running，complete
//!   推进下一笔；作废笔永不进入 Running。
//!
//! 消费方：Web persist 门面串行适配（save_memo_delta /
//! save_backup_full / save_all / save_manifest 全经本
//! 机排队）；iOS 同步串行天然满足本机语义，适配为
//! 语义对照（静态门锁 persist 同步直写、无异步队列）。

use std::collections::VecDeque;

/// 一笔保存的票据：id 全机唯一，gen 世代号，epoch
/// 屏障代，key 合并键（篇 id / manifest / envelope），
/// barrier 是否屏障笔（全量/导入替换）。
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct SaveTicket {
    pub id: u64,
    pub gen: u64,
    pub epoch: u64,
    pub key: String,
    pub barrier: bool,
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
    /// 本次提交顺带作废的排队笔（屏障作废旧 epoch 全
    /// 集；普通提交恒空）。适配层逐笔唤醒收口。
    pub invalidated: Vec<SaveTicket>,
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

    /// 提交普通笔（同键合并 + 异键 FIFO）。
    pub fn submit(&mut self, key: &str) -> SubmitOutcome {
        self.next_id += 1;
        self.next_gen += 1;
        let ticket = SaveTicket {
            id: self.next_id,
            gen: self.next_gen,
            epoch: self.epoch,
            key: key.to_string(),
            barrier: false,
        };
        if self.running.is_none() {
            self.running = Some(ticket.clone());
            return SubmitOutcome {
                ticket,
                decision: SubmitDecision::Run,
                invalidated: Vec::new(),
            };
        }
        // 同键排队旧笔被取代：新笔占其队列位（FIFO 位
        // 置不漂移），旧笔作废永不落地。
        if let Some(pos) = self.queue.iter().position(|t| t.key == key && !t.barrier) {
            let replaced = self.queue.remove(pos).expect("pos in queue");
            self.queue.insert(pos, ticket.clone());
            return SubmitOutcome {
                ticket,
                decision: SubmitDecision::Coalesced { replaced },
                invalidated: Vec::new(),
            };
        }
        self.queue.push_back(ticket.clone());
        SubmitOutcome {
            ticket,
            decision: SubmitDecision::Queued,
            invalidated: Vec::new(),
        }
    }

    /// 提交屏障笔（全量写回/导入替换）：推进 epoch，
    /// 排队中旧 epoch 笔全作废；运行中笔不抢占，屏障
    /// 排其后。屏障自身不参与同键合并。
    pub fn submit_barrier(&mut self, key: &str) -> SubmitOutcome {
        self.epoch += 1;
        self.next_id += 1;
        self.next_gen += 1;
        let ticket = SaveTicket {
            id: self.next_id,
            gen: self.next_gen,
            epoch: self.epoch,
            key: key.to_string(),
            barrier: true,
        };
        let invalidated: Vec<SaveTicket> = self.queue.drain(..).collect();
        if self.running.is_none() {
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
    fn generations_monotonic_across_barrier() {
        let mut m = SaveGenMachine::new();
        let g1 = m.submit("a").ticket.gen;
        let g2 = m.submit_barrier("import").ticket.gen;
        let g3 = m.submit("a").ticket.gen;
        assert!(g1 < g2 && g2 < g3);
    }
}
