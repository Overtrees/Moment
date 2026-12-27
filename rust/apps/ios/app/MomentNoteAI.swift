// Foundation Models 端侧 AI（SZ216 体量拆分自
// MomentIOS27.swift 迁出，纯搬移零行为变更）。
import Foundation
import AppIntents
#if canImport(FoundationModels)
import FoundationModels
#endif

// ── Foundation Models 端侧 AI ───────────────────
// 机型/系统/模型三守卫：不可用返回原因并 Diag
// 记因，调用方按因降级文案，不抛错不阻塞编辑链。
// 原因面（线 AY）：availability 三因（机型/地区不
// 合格、Apple 智能未开启、模型未就绪）+ 生成期语
// 言不支持 + 通用兜底；dialog 文案经本地化表按
// 系统语言解析（键 = 下方英文原文）。
enum AIUnavailableReason {
    case deviceIneligible
    case notEnabled
    case modelNotReady
    case languageUnsupported
    case generic

    // 键为单行字面量（LocalizationValue 只认字面
    // 量，拼接串不作键）——长行勿折。
    var dialog: IntentDialog {
        switch self {
        case .deviceIneligible:
            return IntentDialog(LocalizedStringResource("On-device AI isn't available on this device."))
        case .notEnabled:
            return IntentDialog(LocalizedStringResource("Turn on Apple Intelligence in Settings."))
        case .modelNotReady:
            return IntentDialog(LocalizedStringResource("The model is still downloading. Try again later."))
        case .languageUnsupported:
            return IntentDialog(LocalizedStringResource("On-device AI isn't available for this language yet."))
        case .generic:
            return IntentDialog(LocalizedStringResource("Summarization unavailable."))
        }
    }
}

enum AIOutcome {
    case ok(String)
    case unavailable(AIUnavailableReason)
}

enum NoteAI {
    // 入口可见性口径（线 AY，国行 27.3 实证）：
    // deviceNotEligible 由系统按 SKU/地区判定、
    // SDK 与代码均无法解锁；App 内 AI 入口（标
    // 题/标签 UI 尚未落地）落地时须认本口径——
    // deviceNotEligible 隐藏入口、notEnabled/
    // modelNotReady 显示并引导、available 直通。
    // availability 转 available 后自动生效、无
    // 需改码。现行唯一 AI 入口为 Summarize 意
    // 图（元数据静态不可动态隐藏），以原因
    // dialog 承接。
    static func availabilityNote() -> String {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            return "\(SystemLanguageModel.default.availability)"
        }
        return "os<26"
        #else
        return "framework-absent"
        #endif
    }

    static func summarizeOutcome(_ text: String)
        async -> AIOutcome {
        await generate(
            instructions: "Summarize the note in "
                + "two sentences, in the note's "
                + "language. Output only the summary.",
            prompt: String(text.prefix(4000)),
            kind: "summary")
    }

    private static func generate(
        instructions: String, prompt: String,
        kind: String) async -> AIOutcome {
        guard !prompt.trimmingCharacters(
            in: .whitespacesAndNewlines).isEmpty
        else { return .unavailable(.generic) }
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            let model = SystemLanguageModel.default
            // 资格判定分面（线 AY）：availability 三
            // 因逐一映射 dialog 原因，Diag 记原值
            // （真机 deviceNotEligible 实证：系统资
            // 格判定，非 SDK/代码面）。
            switch model.availability {
            case .available:
                break
            case .unavailable(let why):
                DiagLog.shared.log(.info,
                    "SYS27 ai \(kind) unavailable "
                    + "\(why) src=sys27")
                switch why {
                case .deviceNotEligible:
                    return .unavailable(
                        .deviceIneligible)
                case .appleIntelligenceNotEnabled:
                    return .unavailable(.notEnabled)
                case .modelNotReady:
                    return .unavailable(.modelNotReady)
                @unknown default:
                    return .unavailable(.generic)
                }
            }
            // 语言门（线 AY）：生成前查当前 locale
            // 支持面，不支持直接分面返回，不等生成
            // 抛错（supportsLocale 自 iOS 26 在位）。
            guard model.supportsLocale() else {
                DiagLog.shared.log(.info,
                    "SYS27 ai \(kind) unavailable "
                    + "localeUnsupported "
                    + "locale=\(Locale.current.identifier) "
                    + "src=sys27")
                return .unavailable(
                    .languageUnsupported)
            }
            do {
                let session = LanguageModelSession(
                    model: model,
                    instructions: instructions)
                let response = try await session
                    .respond(to: prompt)
                let out = response.content
                    .trimmingCharacters(
                        in: .whitespacesAndNewlines)
                DiagLog.shared.log(.info,
                    "SYS27 ai \(kind) ok "
                    + "chars=\(out.count) src=sys27")
                return out.isEmpty
                    ? .unavailable(.generic)
                    : .ok(out)
            } catch {
                // 语言不支持分面：27 起错误面为
                // LanguageModelError、26 为
                // GenerationError（27 弃用），两面
                // 同认 unsupportedLanguageOrLocale，
                // 不吞成通用 unavailable。
                var reason: AIUnavailableReason =
                    .generic
                if #available(iOS 27.0, *),
                   let e = error
                       as? LanguageModelError,
                   case .unsupportedLanguageOrLocale
                       = e {
                    reason = .languageUnsupported
                } else if let e = error as?
                    LanguageModelSession
                        .GenerationError,
                    case .unsupportedLanguageOrLocale
                        = e {
                    reason = .languageUnsupported
                }
                DiagLog.shared.log(.warn,
                    "SYS27 ai \(kind) failed "
                    + "reason=\(reason) "
                    + "\(error) src=sys27")
                return .unavailable(reason)
            }
        }
        #endif
        DiagLog.shared.log(.info,
            "SYS27 ai \(kind) unavailable  src=sys27"
            + availabilityNote())
        return .unavailable(.generic)
    }
}
