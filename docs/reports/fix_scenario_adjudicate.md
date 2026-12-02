# 场景量法定罪修正（fix_scenario_adjudicate）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


0.9.89 装机桥跑（2026-11-30 21:00，主线执行，boot 5D33D282）两红一疑，本线逐项定罪并只修量法侧：**产品代码零改动**。分支 fix/scenario-adjudicate，基线 main ed0a3d9c（0.9.89），随 0.9.91 车。

## §1 红一：image_bigset_pin_direct 重进取色（run a10f83bf，step 5）

**证据**：reentry_block_tone actual=fd0100 / expected=ff0000；reentry_itc_tone actual=0001fd / expected=0000ff。同相 via（pin/cache）与 hasImage、探针 12/12 全过，温相（step 2）成立——呈现与驻留机制无恙，红只在取色断言的逐值相等。

**定罪（量法，proven）**：夹具图为无损 PNG 纯色（UITestFixtureTemplate.bigPNG），期望色即源色；偏差双向（255→253、0→1）且 ≤2/通道，是解码/色彩转换管线（2048×1536 解码 → 桶缩放 → imgToneHex 以 1x1 DeviceRGB 上下文整图重采样）的舍入形态，不是串色（串色会跳到另一夹具色、偏差以百计）。子因落点（色彩管理往返 vs 派生缩略往返）标 inferred，不影响修法：逐值相等对该采样链构造上不成立。

**修法**：新增 `UITestFixtureTemplate.toneMatches(_:_:)` 为取色身份单点口径——逐通道 |Δ| ≤ 8，hex 解析失败（空/nil）恒不命中；大图集重进两断言改走此口径，期望文案标注 `±8/ch`。容差来源：实测偏差分布 ≤2（本跑两面四通道），Web 封面探针逐通道 ≤4 先例（probe_list_cards.mjs，彼为单像素直读；本面为整图重采样故放宽一档至 8）。**身份仍锁死**：夹具色板（mediaColors/bigColors）最小非零通道距 = 127，±8 带宽远小于色距——行为对照（同逻辑离线复算）：fd0100≈ff0000 命中、0001fd≈0000ff 命中、ff0000 vs 0000ff 不命中、最近色对 (255,128,0) vs (255,0,0) 不命中。其余场景的取色断言（EDT-60/61 等，同会话直读面、历版未红）本线不动，toneMatches 立为后续统一口径。

## §2 红二：home_scroll_perf frames_flowed（run 6eafe34d，count=13，step 4）

**同跑量测**：frames=39（期望 >50）、driveDownPt=275.7、contentHeightPt=1034.7、parseMs=7.2、firstFrameSettleMs=103、bucket_sbEval 合计 4.48ms、bucket_sbSample 合计 4.41ms。

**定罪 = (a) 驱动口径（proven，源码构造 + 真机数自洽）**：perfDrive 按 16ms 步进推进 contentOffset（900pt/s × 0.016 ≈ 14.4pt/步）；13 档内容高 1034.7pt、可滚行程仅 275.7pt，双向行程 = 2 × ⌈275.7 / 14.4⌉ ≈ 40 步 ≈ 0.64s。帧量测器记的是该窗内 CADisplayLink 拍数——满帧（60Hz 节拍不丢一拍）也只有 ≈39–40 帧。实测 39 帧恰在节拍上限，**驱动构造上不可能达到 >50**；>50 是按长行程档（100/1000 档行程 6000pt、≈417 步/程）隐含标定的档位盲常量。

**(b) 真掉帧排除（强旁证）**：若主线程真掉帧，帧数必显著低于节拍上限且长帧桶必有构成——实测帧数达上限、两状态栏桶全窗合计 <9ms、parse/首帧落定均正常。完整结果包与 SCROLLPERF 行回读时 app 已离线，未能逐行复核 gt33/maxMs，故 (b) 排除定级为「旁证成立、逐行复核顺延 0.9.91 重跑判读格」，不在本线冒充逐行 proven。

**修法（帧率口径）**：断言改判「驱动窗内显示链跟上驱动节拍」——新增 measurements driveElapsedMs / driveFps（帧数 ÷ 驱动全程时长），frames_flowed 判据 = driveFps ≥ 50 且 frames ≥ 20，跨档恒等（1000 档 13.3s 驱动同门）；行程 <50pt 的退化驱动按 note 豁免（与 count=0 档 skipped 同式），防小内容档假红。性能裁决本体仍归帧账量测（gt16/gt33/maxMs/p95/六桶）的装机判读，frames_flowed 只作「驱动真流过」 sanity 门——与原设计意图一致。

## §3 疑点：footprintAfterSeedMB=712.7（基线 footprintStartMB=79.1）

**核查（量法问题 proven；真实驻留 unknown）**：footprintMB 读的是进程 phys_footprint（OS 口径本身无误），但采样点紧贴三重瞬态——step 1 的全库快照组装、step 2 的 12 张 1200×900 图渲染/JPEG 编码与落库、种子落库后首页首轮重渲（封面解码）。phys_footprint 峰后不即释（freed 页未受压不回收），峰值窗读数不能归因为种子驻留；以此数判「种子占用 633MB」不成立。反之，仅凭本读数也不能证明落定后无真实驻留——本线不冒充洗清。

**修法**：原读保留并注释为瞬态账；在 step 3（rows sync 落定后）增 `footprintAfterSettleMB` 落定复读，与 footprintStartMB（首页静息）同口径可比。**判读法（0.9.91 重跑格）**：落定值回归基线量级 ⇒ 瞬态说成立、本疑点销账；落定值仍远超基线 ⇒ 种子驻留为真实占用，按缺陷登记另派根治线（候选面：快照保留、种子图解码驻留、封面缓存），不在本线顺手改产品码。

## §4 改动与断言

改动三文件，均为场景/断言侧：MomentBridgeUITest.swift（toneMatches + 重进两断言）、MomentBridgeScenarios.swift（driveFps 口径 + footprint 双读）、verify_ios.sh（新组 **[180] SA180** 四锁）。SA180 隔离直跑全绿；变异负对照四项恰红：容差改 0 → SA180-1 红；重进调用点回退逐值直比 → SA180-2 红；恢复 `snap.frames > 50` → SA180-3 红；摘 footprintAfterSettleMB → SA180-4 红。

组号沿革：本线基于 0.9.89 基线自编 [180]；0.9.90 组版已定 MD/DC 顺延 [180]/[181]，0.9.91 合流时本组再顺延（预计 [182]），锁值与判据不动。

## §5 验证与未尽

- 本地：SA180 隔离全绿 + 负对照四项恰红 + 改动文件括号平衡。本机无 swiftc（工具链在 tree），两 Swift 文件的 parse/类型检随 0.9.91 tree 冒烟终检——改动均为断言级（新助手函数 + 判据替换 + 量测增记），无新类型面。
- 0.9.91 装机判读格（主线桥跑）：① image_bigset_pin_direct 重跑——重进两 tone 绿、actual 仍呈 ≤2 偏差形态（证容差带工作、非放水）；② home_scroll_perf count=13 重跑——frames_flowed 绿且 driveFps ≈ 60、SCROLLPERF 行 gt33/maxMs 逐行复核补 (b) 排除的逐行证据；③ footprintAfterSettleMB 回读按 §3 判读法销账或立缺陷。
