// 公式成像 store（refactor_math_jsc_svg
// §3.3：自 MomentMdViews.swift 迁入，骨架逐
// 字保留——entries/queue/peek/在飞去重/6s
// 看门狗/finishCurrent 唯一收口；作业体由旧
// 快照链整替为「引擎 convert → 原生栅格」）：
// 行内（Marks 贴附）与块级（MomentMathViews）
// 共用同一 store 同一链，块级以 display 维度
// 分键（E13）。成像 = MathJaxEngine（JSC 出
// SVG）→ MathSvgRaster（原生栅格），全程在
// math.render 串行队列（§3.5 线程模型）；
// ready 唯一写入点仍为 finishCurrent，且写
// 入前对栅格成图跑 inkPixels 验墨（ink>0 才
// 准 ready，E3）——ready ⟹ 有墨的构造保证
// 不随机制整替改变。失败 reason 集改判为
// {mjx, raster, blank, timeout, jscinit}
// （E4）。判读面：queued/ready/failed 逐键
// 记行、peek 无副作用读态（行面/场景据此判
// 读，读态不改态）。
// S13 附着点：公式预热 guard 步名 OpsStep
// .mathPreheat 已登记——现无预热调用（entry
// 懒加载、引擎首用才建）；将来新增预热必须
// 先查 OpsDirectives.cached().isDisabled(该
// 步名)。
import Combine
import Foundation
import UIKit

final class MathImageStore: ObservableObject {
    static let shared = MathImageStore()

    enum Entry {
        case ready(UIImage, descent: CGFloat)
        case failed
        case pending
    }

    @Published private(set) var version = 0
    private var entries: [String: Entry] = [:]
    private var queue: [(key: String, tex: String,
                         size: CGFloat, display: Bool,
                         dark: Bool)] = []
    /// 在飞作业（主线程记账）：key + tex +
    /// 代次（看门狗与迟到结果以代次守卫，
    /// E14）。
    private var inFlight: (key: String,
                           tex: String, gen: Int)?
    private var genCounter = 0
    /// 在飞作业看门狗：渲染队列真阻塞时旧形
    /// 态的「回调丢失」在本链的等价形态——6s
    /// 到点强制失败收口 + 记行，停滞从不可见
    /// 变可判读；成功路在 finishCurrent 取消。
    private var jobWatchdog: DispatchWorkItem?
    /// 渲染串行队列（§3.5）：JSC 上下文终身
    /// 禁锢于此；convert + 栅格同队执行。
    private let renderQueue = DispatchQueue(
        label: "math.render", qos: .userInitiated)
    private let engine = MathJaxEngine()

    /// 缓存键单源（entry/peek 共用）：(字号
    /// ×2, 明暗， display, 归一化后 tex)——
    /// 归一化后 tex 为键真源（§3.1.1:同一原文
    /// 恒同键）；entries 仅内存、单进程只有
    /// 一条链，无排版器版本维度（E13）。
    static func cacheKey(tex: String,
                         fontSize: CGFloat,
                         dark: Bool,
                         display: Bool) -> String {
        "\(Int(fontSize * 2))|\(dark ? 1 : 0)"
            + "|\(display ? 1 : 0)|\(tex)"
    }

    // 明暗显式入参（fix_ios_formula_dark_glyph）：
    // 旧形态读 UITraitCollection.current——SwiftUI
    // body 求值不在视图 trait 上下文内，窗口
    // override/系统切换后 ambient 值不随呈现面
    // 更新，键恒落旧明暗、命中旧图（深色面黑字
    // 形量测证伪）。呈现面以自身 colorScheme/
    // traitCollection 为真值显式传入，store 不
    // 再猜外观。
    func entry(tex: String, fontSize: CGFloat,
               dark: Bool) -> Entry {
        entry(tex: tex, fontSize: fontSize,
              display: false, dark: dark)
    }

    func entry(tex: String, fontSize: CGFloat,
               display: Bool, dark: Bool) -> Entry {
        let norm = MathTexNormalize.normalize(tex)
        let key = Self.cacheKey(
            tex: norm, fontSize: fontSize,
            dark: dark, display: display)
        if let e = entries[key] { return e }
        if inFlight?.key != key
            && !queue.contains(
                where: { $0.key == key }) {
            queue.append((key: key, tex: norm,
                          size: fontSize,
                          display: display, dark: dark))
            // 请求记行：每键每进程恰一行（入
            // 队分支唯一），与 ready/failed 行
            // 成链判读。
            DiagLog.shared.log(.trace,
                "MATH inline queued '\(norm)' "
                + "dark=\(dark ? 1 : 0)")
            pump()
        }
        return .pending
    }

    /// 场景前提密封（fix_adjudicate_0993_
    /// cells 格一）：按归一化 tex 摘除全部已
    /// 落定条目 + 未起飞的排队作业——queued/
    /// ready 记行每键每进程恰一次（入队/收口
    /// 单点），断言这两行的场景步必须在步首
    /// 自建冷态前提：同进程此前任一面（用户
    /// 库渲染/他景/同景前轮）已渲染同 tex 时
    /// 缓存直中、两行永不再现，步内事件断言
    /// 必假红（0.9.93 装机判读步 2 实证：'x'
    /// 于 run 前 44s 已渲染落定）。本钩子只
    /// 供场景驱动调用，呈现/加载路径永不调
    /// 用；在飞作业不摘（JSC 作业不可取消、
    /// 其收口行即该键的当轮新鲜行，摘条目反
    /// 而令终态无处落账）。键以「|tex」结尾
    /// 匹配（键格式 size|dark|display|tex、
    /// tex 本身不含 |）。
    func evictAllForTex(_ tex: String) {
        let norm = MathTexNormalize.normalize(tex)
        let suffix = "|" + norm
        entries = entries.filter {
            !$0.key.hasSuffix(suffix)
        }
        queue.removeAll { $0.key.hasSuffix(suffix) }
    }

    /// 无副作用判读：只读缓存/在飞态，绝不入
    /// 队——行面 math 状态与场景据此读态而不
    /// 改态。未请求过回 nil。
    func peek(tex: String, fontSize: CGFloat,
              dark: Bool) -> Entry? {
        peek(tex: tex, fontSize: fontSize,
             display: false, dark: dark)
    }

    func peek(tex: String, fontSize: CGFloat,
              display: Bool, dark: Bool) -> Entry? {
        let norm = MathTexNormalize.normalize(tex)
        let key = Self.cacheKey(
            tex: norm, fontSize: fontSize,
            dark: dark, display: display)
        if let e = entries[key] { return e }
        if inFlight?.key == key
            || queue.contains(
                where: { $0.key == key }) {
            return .pending
        }
        return nil
    }

    private func pump() {
        guard inFlight == nil, !queue.isEmpty
        else { return }
        let job = queue.removeFirst()
        genCounter += 1
        let gen = genCounter
        inFlight = (key: job.key, tex: job.tex,
                    gen: gen)
        // 喂色与倍率在主线程按作业明暗解析
        // （E12）：栅格在渲染队列执行，trait
        // 上下文不随队迁移，故在此定格。
        let trait = UITraitCollection(
            userInterfaceStyle: job.dark
                ? .dark : .light)
        let color = T.textMainUI.resolvedColor(
            with: trait)
        let scale = UIScreen.main.scale
        // 看门狗：6s 未收口 = 渲染队列阻塞，
        // 强制失败收口（代次守卫防误伤新作业）。
        let wd = DispatchWorkItem { [weak self] in
            guard let self,
                  self.inFlight?.gen == gen else {
                return
            }
            DiagLog.shared.log(.warn,
                "MATH inline timeout '\(job.tex)' src=md-math")
            self.finishCurrent(
                nil, reason: "timeout")
        }
        jobWatchdog = wd
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 6, execute: wd)
        renderQueue.async { [weak self] in
            guard let self else { return }
            let entry: Entry?
            var reason = "mjx"
            var ink = 0
            switch self.engine.convert(
                tex: job.tex, display: job.display,
                fontSize: job.size) {
            case .failure(.jscInit):
                entry = nil
                reason = "jscinit"
            case .failure(.mjx):
                entry = nil
                reason = "mjx"
            case .success(let msvg):
                if let img = MathSvgRaster
                    .rasterize(msvg, color: color,
                               scale: scale) {
                    ink = Self.inkPixels(img)
                    if ink > 0 {
                        entry = .ready(
                            img,
                            descent: msvg.descent)
                    } else {
                        // 栅格零墨：确定性链无重
                        // 拍（旧重拍守的是绘制时
                        // 序、本链无此面）——记
                        // blank 行（改记 raster
                        // 墨值）+ 终败 reason=
                        // blank 落红码。
                        DiagLog.shared.log(.warn,
                            "MATH inline blank "
                            + "'\(job.tex)' "
                            + "raster=\(ink)")
                        entry = nil
                        reason = "blank"
                    }
                } else {
                    entry = nil
                    reason = "raster"
                }
            }
            DispatchQueue.main.async {
                // 迟到结果以代次守卫丢弃（看门
                // 狗已收口或作业已被顶替时不写
                // 账，E14）。
                guard self.inFlight?.gen == gen
                else { return }
                self.finishCurrent(
                    entry, reason: reason, ink: ink)
            }
        }
    }

    /// 作业收口单点：终态入缓存 + 记行 + 看
    /// 门狗取消 + version 发布 + 泵下一件。
    /// ready 只从本点写入、且调用方已过验墨
    /// 门（ink>0)——全仓唯一的 ready 写入点。
    private func finishCurrent(
        _ entry: Entry?, reason: String = "mjx",
        ink: Int = 0) {
        guard let cur = inFlight else { return }
        jobWatchdog?.cancel()
        jobWatchdog = nil
        let key = cur.key
        let tex = cur.tex
        entries[key] = entry ?? .failed
        switch entry {
        case .ready(let img, let descent):
            DiagLog.shared.log(.trace,
                "MATH inline ready '\(tex)' "
                + "\(Int(img.size.width))x"
                + "\(Int(img.size.height)) "
                + "d=\(String(format: "%.1f", descent)) "
                + "ink=\(ink) via=jsc")
        case .failed, nil:
            DiagLog.shared.log(.warn,
                "MATH inline failed '\(tex)' "
                + "reason=\(reason) src=md-math")
        case .pending:
            break
        }
        version += 1
        inFlight = nil
        pump()
    }

    /// 墨迹计数（验墨件，旧链单口径保留）：
    /// 成图不透明像素数（alpha>16，预乘 RGBA
    /// 末通道，经 CGContext 绘制归一）。ready
    /// 的内容证明——无墨图不得入 ready。
    static func inkPixels(_ img: UIImage) -> Int {
        guard let cg = img.cgImage else { return 0 }
        let w = cg.width, h = cg.height
        guard w > 0, h > 0 else { return 0 }
        var px = [UInt8](repeating: 0,
                         count: w * h * 4)
        guard let ctx = CGContext(
            data: &px, width: w, height: h,
            bitsPerComponent: 8, bytesPerRow: w * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo
                .premultipliedLast.rawValue) else {
            return 0
        }
        ctx.draw(cg, in: CGRect(x: 0, y: 0,
                                width: w, height: h))
        var n = 0
        var i = 3
        while i < px.count {
            if px[i] > 16 { n += 1 }
            i += 4
        }
        return n
    }
}
