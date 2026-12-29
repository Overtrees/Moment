// 块级公式呈现面（refactor_math_jsc_svg
// §3.3/§3.4，待裁 B 同换主形态）：块级 tex 走
// 与行内同一 store 同一链（display 维度，em
// 恒 16——旧块级 HTML body 字号恒 16px、不随
// Dynamic Type，逐值保留），栅格图居中呈现；
// 长公式以横滚容器承接（旧路内横滚的「长公
// 式可达」等价点）；高度由 SVG 度量在 ready
// 时直给（旧路高度回读的时滞与 28→真高跳变
// 消除、终局高度 = 图高 + 4 逐值保留旧填充
// 量）；失败红码形态逐字保留旧形态。
import SwiftUI
import UIKit

struct MdMathView: View {
    var tex: String
    /// 渲染态点公式图回编辑态（设计 §5.9②）：
    /// 宿主块与模型在位时挂点按 → beginMdEdit
    /// 落 TeX 区间；nil = 纯呈现面（无宿主口
    /// 径处）。
    var editor: EditorModel? = nil
    var block: BlockState? = nil
    /// 源区间直入（公式源区间线 2026-12-05）：
    /// 段内 display 组由 MdSegsView 以解析树
    /// Math 段的 start/openLen 传入，点按走区
    /// 间入口（命中被点段本身）；nil = 块级
    /// MdBlock::Math 面，走 mathTex 扫描入口
    /// （既有口径不回退）。
    var srcStart: Int? = nil
    var srcOpenLen: Int = 2
    @ObservedObject private var store =
        MathImageStore.shared
    // 外观失效（fix_ios_formula_trait_flash）：
    // 图色烘焙、键含明暗，读 colorScheme 使切
    // 换即以新键请图（MdBlockView 单点之外的
    // 直挂面同口径）。
    @Environment(\.colorScheme) private var colorScheme
    // 失败文案字号（旧形态同值：body 相对
    // ScaledMetric 14）。
    @ScaledMetric(relativeTo: .body)
    private var f14: CGFloat = 14

    var body: some View {
        Group {
            if let editor, let block {
                content.onTapGesture {
                    if let srcStart {
                        editor.beginMdEdit(
                            block, mathStart: srcStart,
                            openLen: srcOpenLen, tex: tex)
                    } else {
                        editor.beginMdEdit(block,
                                           mathTex: tex)
                    }
                }
            } else {
                content
            }
        }
    }

    // 块公式极淡玻璃面（任务39 融合默认开）：
    // mdFaceMathBg + 0.5 mdFaceBorder + 圆角
    // 18、内距 12/14，面随内容收宽居中。
    // pending 不上面（fix_ios_formula_trait_
    // flash）：旧形态空面（面底+描边+28 高）
    // 在提交渲染期闪成编辑态胶囊长条约 1 秒
    // （用户实报）——未就绪只留高、面随图同
    // 拍出现；提交交接另有预取（endEditing
    // ToPreview）使常态直达 ready。
    private var content: some View {
        let _ = colorScheme
        let state = store.entry(
            tex: tex, fontSize: 16,
            display: true,
            dark: colorScheme == .dark)
        let faced: Bool
        if case .pending = state {
            faced = false
        } else {
            faced = true
        }
        return faceContent(state)
            .padding(.vertical, T.mdFacePadV)
            .padding(.horizontal, T.mdFacePadH)
            .background(
                faced ? T.mdFaceMathBg : Color.clear,
                in: RoundedRectangle(
                    cornerRadius: T.mdFaceRadius))
            .overlay {
                RoundedRectangle(
                    cornerRadius: T.mdFaceRadius)
                    .strokeBorder(
                        faced ? T.mdFaceBorder
                            : Color.clear,
                        lineWidth: 0.5)
            }
            // 面帧入墨迹账（体检线3 A6）：面本体
            // 居中收宽、宿主帧满宽，拾起框认面帧
            // 不认满宽帧。坐标系 mdPreview 由
            // MdPreviewView 定义（本面唯一宿主面）。
            .onGeometryChange(for: CGRect.self) {
                geo in
                ScrollPerfBuckets.geoTransform(
                    "geoTransform-mathFace") {
                    geo.frame(in: .named("mdPreview"))
                }
            } action: { frame in
                guard let block,
                      frame.width > 0 else { return }
                block.mdMathFaceFrames[
                    "\(tex)|\(srcStart ?? -1)"] = frame
            }
            .frame(maxWidth: .infinity,
                   alignment: .center)
    }

    @ViewBuilder
    private func faceContent(
        _ state: MathImageStore.Entry) -> some View {
        switch state {
        case .ready(let img, _):
            // 面随图宽收窄封顶（WidthCappedLayout
            // 与代码面同口径），超宽横滚。
            WidthCappedLayout {
                ScrollView(.horizontal,
                           showsIndicators: false) {
                    Image(uiImage: img)
                }
                .fixedSize(horizontal: false,
                           vertical: true)
            }
            .frame(height: img.size.height + 4)
        case .failed:
            Text(tex)
                .font(.system(size: f14,
                              design: .monospaced))
                .foregroundStyle(T.mathFail)
                .frame(maxWidth: .infinity,
                       alignment: .center)
                .padding(.vertical, 6)
        case .pending:
            // 占位高 28（旧高度盒初始值逐值保
            // 留）；ready 后帧高直达图高 + 4。
            Color.clear
                .frame(height: 28)
        }
    }
}
