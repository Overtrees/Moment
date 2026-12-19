// 标题胶囊量测（verify [24] T24-9）：定宽
// 公式 + 帧链模型案例矩阵。期望宽按 Web
// sync_width 公式手算（独立于被测算式）；
// 帧链模型以帧构型为入参双向受验（定宽帧
// 构型归 0、设备坏构型复现实测偏差），非
// 旧 centerDeviation 的恒 0 自证式。
import Foundation

var failures = 0
func runCase(_ name: String, titleW: Double,
             metaW: Double, avail: Double,
             expectW: Double) {
    let w = TitleCapsuleLayout.capsuleWidth(
        titleW: titleW, metaW: metaW,
        avail: avail)
    if abs(w - expectW) > 0.001 {
        failures += 1
        print("FAIL \(name) width got \(w) want \(expectW)")
    }
    // 帧链：行宽由胶囊宽独立导出（内距两侧
    // 对称）；定宽帧构型（原点 = 左内距、
    // 帧宽 = 行宽）下偏差归 0。构型是本式
    // 的输入、不是结论——app 实际构型由
    // T24-10/12 结构锁 + 设备探针守。
    let fw = TitleCapsuleLayout
        .fieldFrameWidth(capsuleWidth: w)
    if abs(fw - (expectW - 40)) > 0.001 {
        failures += 1
        print("FAIL \(name) fieldFrameW got \(fw) want \(expectW - 40)")
    }
    let d = TitleCapsuleLayout
        .inkCenterDeviation(
            capsuleWidth: w,
            fieldFrameX: TitleCapsuleLayout
                .hPad,
            fieldFrameWidth: fw)
    if d > 0.5 {
        failures += 1
        print("FAIL \(name) fixed-frame deviation \(d)")
    }
}

// 坏构型对照（模型双向受验）：帧宽 = 内容
// 进距宽、原点 = 行左缘——0.9.63/0.9.65
// 两次设备实测的字段构型。模型须复现其
// 实测偏差（期望取截图像素量测值；模型按
// 进距宽算得 14.0/13.5，与墨迹量测差
// 1.3/1.2 = 墨迹宽 < 进距宽的口径差，
// 容差 1.6）。
func runBroken(_ name: String,
               capsuleW: Double,
               contentW: Double,
               expectDev: Double) {
    let d = TitleCapsuleLayout
        .inkCenterDeviation(
            capsuleWidth: capsuleW,
            fieldFrameX: TitleCapsuleLayout
                .hPad,
            fieldFrameWidth: contentW)
    if abs(d - expectDev) > 1.6 {
        failures += 1
        print("FAIL \(name) broken-frame deviation got \(d) want ≈\(expectDev)")
    }
}

// 全文态短标题：宽由标题定（70 > meta 40）。
runCase("full-title", titleW: 70, metaW: 40,
        avail: 300, expectW: 111)
// meta 更宽：宽由 meta 定（180），短标题居
// 中于宽胶囊——偏心在此形态最显。
runCase("meta-wider", titleW: 42, metaW: 180,
        avail: 400, expectW: 221)
// 本案数值格（0.9.63 真机）：标题「使用
// 指南」4 字（量测宽 55、非截断、字段形态
// 呈现）× meta「09:56 · 共 147 字」全串
// （宽 82）——宽由 meta 定（123）、行宽
// 83。本格锁：定宽公式在本案数值下同值 +
// 定宽帧构型偏差归 0；同案坏构型（字段帧
// = 内容宽坐行左缘）的实测偏差 15.3 由
// 下方 runBroken 对照复现。
runCase("device-short-title-wide-meta",
        titleW: 55, metaW: 82,
        avail: 300, expectW: 123)
// 无标题占位格（0.9.65 真机）：空标题新建
// 篇——量测串 =「无标题」（进距宽 42），
// meta「13:14 · 共 0 字」宽 68 定胶囊宽
// 109（像素量测互证，见三修报告）。本格
// 锁空标题分流取占位串量宽 + 定宽公式 +
// 定宽帧构型归 0；占位呈现者的段落样式由
// T24-11 锁、同案坏构型实测偏差 14.7 由
// runBroken 对照复现。
runCase("untitled-placeholder",
        titleW: 42, metaW: 68,
        avail: 300, expectW: 109)
// 截断态：titleW = 显示串宽 154（10 字 +
// 省略号），meta 100。
runCase("truncated", titleW: 154, metaW: 100,
        avail: 500, expectW: 195)
// 截断 × meta 更宽：宽由 meta 定（200），显
// 示串 154 居中于 241 宽胶囊——旧覆盖层按
// leading 排布时偏差 (201−154)/2 = 23.5、
// 为偏心最显形态，居中后归 0。
runCase("truncated-meta-wider", titleW: 154,
        metaW: 200, avail: 500, expectW: 241)
// 钳上限：avail 266（坞宽 390 − 124），公式
// 宽 641 钳至 266；行宽 226、定宽帧构型
// 中心仍合。
runCase("clamped-max", titleW: 600, metaW: 100,
        avail: 266, expectW: 266)
// 钳下限：紧凑态 meta 不计（0），公式宽 51
// 抬至下限 66。
runCase("clamped-min", titleW: 10, metaW: 0,
        avail: 300, expectW: 66)
// avail 低于下限：maxW 以 66 兜底。
runCase("avail-floor", titleW: 200, metaW: 50,
        avail: 50, expectW: 66)
// 坏构型对照：两次设备实测构型（内容宽帧
// 坐行左缘）须被同一模型复现。
runBroken("device-0.9.63-short-title",
          capsuleW: 123, contentW: 55,
          expectDev: 15.3)
runBroken("device-0.9.65-placeholder",
          capsuleW: 109, contentW: 42,
          expectDev: 14.7)

if failures == 0 {
    print("TITLE_CENTER_PASS")
} else {
    print("TITLE_CENTER_FAIL \(failures)")
    exit(1)
}
