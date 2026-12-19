// AUD-E-05① 引擎事件序列表驱动（verify [54] AU54-3）。
import Foundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}

// 同键连馈 → dedup 事件恰一（第二馈命中）
var events: [String] = []
var h = UndoHistoryCore<String>()
h.eventSink = { events.append($0) }
_ = h.recordOpBoundary(payload: "A", key: "A",
                       sel: nil)
_ = h.recordOpBoundary(payload: "A", key: "A",
                       sel: nil)
check(events.count == 1
      && events[0].hasPrefix("dedup side=undo"),
      "dedup event")

// 101 条相异馈入 → clamp 事件恰一（逐出 1）
events = []
var h2 = UndoHistoryCore<String>()
h2.eventSink = { events.append($0) }
for i in 0...100 {
    _ = h2.recordOpBoundary(payload: "k\(i)",
                            key: "k\(i)", sel: nil)
}
check(events.count == 1
      && events[0].hasPrefix("clamp side=undo n=1"),
      "clamp event")

// 空栈步进 → step-empty 事件（undo/redo 各一）
events = []
var h3 = UndoHistoryCore<String>()
h3.eventSink = { events.append($0) }
_ = h3.performUndo(currentPayload: "x",
                   currentKey: "x", currentSel: nil)
_ = h3.performRedo(currentPayload: "x",
                   currentKey: "x", currentSel: nil)
check(events == ["step-empty side=undo",
                 "step-empty side=redo"],
      "step-empty events")

if failures == 0 {
    print("UNDO_SINK_PASS")
} else {
    print("UNDO_SINK_FAIL \(failures)")
    exit(1)
}
