# Color(hex:) 收编报告（refactor_colorhex_consolidate，拆分附带收编 B17）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


- 分支 `refactor/godfile-split-b17`（worktree `~/workspace/Moment-godfile-b17`），基线 main `418daec`。
- 范围：MomentApp.swift 段 45 开屏族内的 `private extension Color { init(hex:) }`
  与 MomentTokens.swift 的 `T.rgbOf` / `T.colorOf` 三处 hex 解析同源收编（B7 列账项）。
- 纪律：段 45 开屏族「不拆」裁定不动——本笔只删重复解析器、不迁开屏代码；
  只落码 + 自验，**不合流、不推送、不出包**，待合流。

## 一、三处语义对表（落码前通读实证）

| 维度 | 旧 `Color(hex:)`（MomentApp 段 45，private） | `T.rgbOf(_:)`（MomentTokens，B7 单源） | `T.colorOf(_:)`（MomentTokens） |
|---|---|---|---|
| `#` 前缀 | 去至多 1 个（hasPrefix → dropFirst） | trim 后去至多 1 个 | 同 rgbOf |
| 空白 | 不 trim：含空白即整串解析失败 | 先 trim 两端空白 | 同 rgbOf |
| 接受长度 | 任意长度（UInt64 上限 16 位内）：取整值低 24 位分 RGB——3 位不做 CSS 简写展开（如 `FFF` → (0, 15, 255)）、8 位丢最高字节（如 `FF112233` → (0x11, 0x22, 0x33)） | 恰 6 位，其余一律 nil | 同 rgbOf |
| 解析核 | `UInt64(raw, radix: 16)`，大小写不敏感 | `Int(s, radix: 16)`，大小写不敏感 | 同 rgbOf |
| 失败回退 | **0xFFFFFF 白** | nil（调用方自决：memoBgUI 回根背景、SplashBandData 回 (0,0,0)） | **`.clear` 透明** |
| 透明度 | 恒 opacity 1 | 无（只回 RGB 分量） | 恒 1（Color(red:green:blue:) 默认） |
| 色彩空间 | 显式 `.sRGB` | 无（分量值） | Color(red:…) 口径（sRGB） |
| 可见性/消费面 | private、仅同文件段 45 开屏族 9 点 | internal、备忘底色/开屏带数据自答 | internal、编辑面色点 1 点（MomentEditorView） |

关键分叉两处：① 失败回退——旧 init 回白、colorOf 回 `.clear`，**不同值、不可互代**；
② 接受形态——rgbOf 只收规范 6 位，旧 init 对非 6 位（3/8 位、带空白、溢出）另有既定
结果（掩码/回白）。收编必须两处都逐值保住，不许借收编静默改判。

## 二、收编形态与理由

在 MomentTokens.swift 的 `T` 枚举之后、`extension UIColor` 之前立全仓单源：

```swift
extension Color {
    init(hex: String) {
        let raw = hex.hasPrefix("#") ? String(hex.dropFirst()) : hex
        if raw.count == 6, raw.allSatisfy({ $0.isHexDigit }),
           let rgb = T.rgbOf(hex) {
            self.init(.sRGB, red: Double(rgb.0), green: Double(rgb.1),
                      blue: Double(rgb.2), opacity: 1)
            return
        }
        let value = UInt64(raw, radix: 16) ?? 0xFFFFFF
        self.init(.sRGB, red: …, green: …, blue: …, opacity: 1)
    }
}
```

- **双支分派**：规范形（去 # 后恰 6 位且全为十六进制数字——此时无空白、无符号，
  rgbOf 的 trim 与 Int 解析与旧 UInt64 解析逐值同）走 `T.rgbOf` 同一解析核，达成
  「解析核单源」；其余一切形态走旧本体原样的 UInt64 低 24 位掩码支 + 回白
  `0xFFFFFF`，旧行为逐值复刻（3 位不展开、8 位丢高字节、带空白失败回白、超 16 位
  溢出失败回白）。
- 为何不直接 `self = T.colorOf(hex)` 或令单源回 `.clear`：失败回退不同值（见一），
  借收编改判即行为变更，违等价底线。故单源内保回白；`T.colorOf` 的回清分工
  （编辑面色点）保持不动，两入口并存、各守其消费面的既有回退语义。
- 为何规范形支加「全 hex 数字」守卫而不裸调 rgbOf：rgbOf 会 trim 空白且
  `Int(radix:)` 接受符号前缀，裸调会令 `" FF0000"`、`"+FF000"` 类入参由旧的
  失败回白变为解析成功——守卫把这类入参全部留给旧支，rgbOf 支只接其与旧解析
  严格同值的子集。
- 可见性：旧为 private（同文件消费），新单源为 internal（模块内）——消费点全在
  同模块，解析面由「文件私有」升为「全仓单源」，这正是收编目的；无跨模块暴露。
- 构造口径：两支均 `self.init(.sRGB, …, opacity: 1)`，与旧 init 逐项同；刻意不用
  `Color(red:…)` 形，避免扰动 DM45-1 裸色字面普查计数（实测该锁双跑不变）。

MomentApp.swift 侧：`private extension Color` 整段删除（原 5034–5048，14 行），
9 个消费点文本一字未动（新单源签名同形 `init(hex: String)`）。

## 三、9 消费点列账（全在 MomentApp.swift 段 45 开屏族）

| # | 基线行 | 收编后行 | 入参 | 形状 | 收编后支 |
|---|---|---|---|---|---|
| 1 | 4824 | 4824 | `resource.tagline.fill`（运行时，捆绑资源） | 实查 light/dark 两包：`#FFFFFF` / `#F5F5F7`，规范 6 位 | rgbOf 支 |
| 2 | 4839 | 4839 | `"#F2F2F7"`（字面，降级件） | 规范 6 位 | rgbOf 支 |
| 3 | 4990 | 4990 | `stop.color`（运行时，渐变停点） | 实查两包 background 33×2 + logo gradient 17×2 = 100 值，全 `#RRGGBB` 规范 6 位 | rgbOf 支 |
| 4 | 5250 | 5236 | `"#2A2A2C"` | 规范 6 位 | rgbOf 支 |
| 5 | 5251 | 5237 | `"#222225"` | 规范 6 位 | rgbOf 支 |
| 6 | 5252 | 5238 | `"#131316"` | 规范 6 位 | rgbOf 支 |
| 7 | 5276 | 5262 | `"#39B7FC"` | 规范 6 位 | rgbOf 支 |
| 8 | 5277 | 5263 | `"#248EF2"` | 规范 6 位 | rgbOf 支 |
| 9 | 5278 | 5264 | `"#0870E8"` | 规范 6 位 | rgbOf 支 |

现行全部消费入参均为规范 6 位、全部走 rgbOf 支；旧支只为资源未来形态与异常
入参保既有语义（回白/掩码），属行为等价的防御面、非新增行为。资源 JSON 本笔未动。

## 四、残留 grep

- `init(hex:` 全仓恰 1 处：MomentTokens.swift:417（单源定义）。
- `private extension Color` 全仓 0。
- `Color(hex:` 消费恰 9 处、全在 MomentApp.swift（行号见三）。
- MomentApp.swift 5425 → 5411 行（−14）；MomentTokens.swift 803 → 841 行（+38，
  含沿革注释）。

## 五、断言与负对照（verify_ios.sh 新增 [116] CH116）

既有涉面锁清点：涉及 rgbOf/colorOf 的既有锁只有 DM45-1（裸色字面普查的注释
白名单提及 T 工厂，计数式为 `Color(red:` / `UIColor(red:` 合计）——本笔实现
刻意避开该字面形，DM45-1 计数与判据**无需改指、双跑不变**；其余 B7 的 T 面锁
（GS105 等）不涉 hex 解析，未动。棘轮不抬帽：CNT=406 / FLOOR=34 / PRES=1408
四跑（pre/post/两负对照）全程同值。

新增一组（锁机制而非锁文本巧合）：

- CH116-1 定义单源：`init(hex:` 全仓恰 1 且在 $TOKENS、$SRC 恒 0；
  `private extension Color` 全仓恒 0；`Color(hex:` 消费在 $SRC 恒 9。
- CH116-2 等价语义：单源段内（`extension Color` → `extension UIColor` 取段）
  规范形支引 `T.rgbOf(hex)`、旧支字面 `UInt64(raw, radix: 16) ?? 0xFFFFFF`
  与 `opacity: 1` 在位；`T.colorOf` 回 `.clear` 腿恒在（分工不互代）。

负对照两件（各恰红一锁、其余红集不变）：

1. MomentApp.swift 尾回植旧 `private extension Color` 整段 → 844 ✓ / 7 ✗，
   新增红恰 CH116-1（全仓定义=2、SRC 定义=1）；已 checkout 还原。
2. 单源回退值 `0xFFFFFF` 改坏为 `0x000000` → 844 ✓ / 7 ✗，新增红恰
   CH116-2；已 checkout 还原。

## 六、双跑对账

| 跑 | ✓ | ✗ | 红集 |
|---|---|---|---|
| 基线 pre（418daec） | 843 | 6 | 产物缺失类 6（ipa/Assets.car/双开屏 JSON/语言包/SG49-4 样本） |
| 收编+断言 post ×2 | 845 | 6 | 与基线逐字一致（diff 校验 REDSET_IDENTICAL），绿差集恰 CH116-1/2 |
| 负对照 1 / 2 | 844 | 7 | 基线 6 + 恰 CH116-1 / 恰 CH116-2 |

- `swiftc -parse`：app 目录全部 .swift 文件全过（本机 Swift 6.4.2 工具链）。
- 真编译/组版 smoke 不在本笔（合流纪律：本笔只落码 + 自验），随合流批组版验。
- 证据：`~/workspace/.scratch/b17/`（verify_pre/post1/post2/nc1/nc2 日志、parse 误差文件）。
- 提交分笔：收编 `08463dc` / 断言 `df07479` / 本报告笔。
