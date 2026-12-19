# Web wasm 体积根治（govern/wasm-size）报告

> 状态：证据层历史记录 · 最近核对 2026-12-06（2026-12-06 主干合并批补标注）
> 结论状态：现行

用户 2026-12-04 10:50 令「根治优化下体积问题」。背景：§8 预算
连批告急——批三余 784 B、批四靠归因续更抬顶后余 5,675 B、批五
预估余量仅约 0.6–2.4 KB。本线基点 = 批五合流尖 69ebfe79，分支
`chore/wasm-size-govern-20261204`，独立推进、不阻塞批四上线与
批五续行；归属随后合流批（批六或并入批五续行，主线裁）。

## 一、归因普查（实测分级）

### 段级（Dec-1 生产产物 4,235,810 B，twiggy 实测）

| 段 | 字节 | 占比 |
|---|---|---|
| code | ≈3,561,000 | 84% |
| data | ≈655,000 | 15% |
| import/elem/type/export 等 | ≈44,000 | 1% |

code 段是大头且无单点热点（最大单函数 181 KB、其后平滑衰减，
4,700+ 函数长尾）——属「全量代码生成质量」问题、非某模块膨胀，
治理面在构建链后优化段，不在删功能。

### 资产级（data 段内嵌，批五源实测）

| 资产 | 现行入包形态 | 字节 |
|---|---|---|
| CSS 五模块 | build.rs 剥注释后 | 135,807 |
| editor.js | 原样 include_str! | 145,197 |
| zh-CN.json | build.rs 紧凑重序列化后 | ≈24,000 |
| splash SVG 等常量 | 源码常量 | ≈28,000 |

### 依赖级

- `cargo tree -d` 重复版本仅 dioxus 内部小件（const-serialize
  双版、rustc-hash 1/2、syn 2/3，多为 proc-macro/宿主面），无
  可收敛的大头重复实现。
- dioxus 默认组白带（devtools/logger）已于 chore_web_wasm_slim
  清除；fat LTO + codegen-units=1 + strip 已在位（Lane T 口径）。

### 构建链级（根因）

**构建链缺后优化段**：§8 注释自批 13 起登记「build.sh 加
wasm-opt -Oz 待启用、须链尾冒烟背书后固化」，多年未落；CSS
空白折叠杠杆在 chore_web_wasm_slim 审计中已全程验证可走
（原型 −56 KB 含注释面），亦因「够用即止」未落。两项皆属
「量过、验过、没固化」——每批新功能只能靠抬顶续命，此为
连批告急的结构性根因。

## 二、可削清单与处置

| # | 项 | 实测收益 | 处置 |
|---|---|---|---|
| 1 | wasm-opt -Oz 后优化（主 wasm） | −11.8%（Dec-1 产物 4,235,810→3,735,894） | **落码**（build.sh + CI） |
| 2 | wasm-opt -Oz（Worker wasm） | −8.7%（2,373,595→2,167,205） | **落码**（同笔） |
| 3 | CSS 空白折叠（build.rs） | −15,448 B（批五源） | **落码** |
| 4 | wasm-opt 开 --enable-gc 的额外增益 | 再 −52,183 B | 不取：优化器可发集须限于 rustc 目标可发集 + 读侧许可；gc 非读侧必需，开之则未来代码可能令其发出 GC 构造、引入引擎尾部风险。产物实测零 GC 构造、纯属优化自由度红利——按红线「行为等价为底线」不拿尾部风险换 52 KB |
| 5 | editor.js 真 minifier（注释面 ≈30 KB + 空白面） | 估 −40~70 KB | 不落：需新增构建期供应链（JS minifier 本体），且 145 KB 编辑器桥脚本的变换等价验证成本高；两项已落杠杆腾出 ~590 KB 后不再吃紧。列为下轮第一候选，触发条件 = §8 余量再 <50 KB |
| 6 | opt-level = "s"/"z" | 未测 | 不落：以编辑器响应速度换体积，非等价变换（chore 审计旧裁维持） |
| 7 | panic 策略 | — | 不动：profile 为 iOS FFI 共用面，Lane T 旧裁维持 |
| 8 | zip/zopfli 摘除 | — | 不动：上游 feature 接线锁死（chore 审计 §2 旧案），独立立项面 |

wasm-opt 安全性实证（Dec-1 产物、node 24）：三方（原/narrow/gc）
均可编译；exports 集合**逐名恒等**（无丢无增）；imports 仅剪
10 个从未被调用的 web-sys 死绑定（height/width/lastModified/
pressure/scroll/setData/set_behavior/set_left/set_top/
tangentialPressure——feature 统一点亮的产物），胶水侧全量提供、
实例化不受影响。中途一次 node 报「import kind 0x7f」经查为
本机 /tmp（512 MB tmpfs）被量测大文件撑满后的读损坏、非产物
问题，落盘重测即消失——如实记账，不算产物缺陷。

gzip 传输面附测：1,329,305 → 1,305,981 B（−1.75%），§8 的
原始字节口径之外传输亦不亏。

## 三、落码（三笔、各自独立可回滚）

1. **a19508d6 build.rs CSS 空白折叠**：剥注释后加字符串感知
   折叠（空白串压单空格、摘 {};, 相邻空格、摘 } 前 `;`）。
   与 Python 双胞胎实现在五模块上**逐字节一致**；等价不变量
   （括号计数、字符串多重集、url( 计数、圆括号计数）全过。
   开发者读源形态不变（加工只在 OUT_DIR 副本）。
2. **8dfb6122 build.sh wasm-opt 段 + CI 钉版**：主/Worker 两
   处 bindgen 产物在指纹（VER/AF）计算之前过 -Oz。定位序
   `$WASM_OPT` → PATH → `~/tools/binaryen-133`；**缺失即停
   建**（不静默跳过——静默跳过会让 §8 误以为治理在位，重蹈
   旗标漂移静默降级覆辙）。特性开关 = 目标可发集五项 +
   reference-types（读侧冗余保险，实测同字节）。CI 同笔加
   binaryen 133 安装步（官方 release、sha256 在案）。
3. **§8 预算重定标**（本报告同批）：见 §四。

binaryen 机器面：本机与 tree 均已装 `~/tools/binaryen-133`
（官方 version_133 tarball，sha256
2dc9c7813f5375db93d96ead4b78222fcc3e2677bbb832297af4797782a37489，
双机对账一致；`wasm-opt version 133 (version_133)`）。

## 四、实测账（tree 同机构建、生产口径 MOMENT_SQLITE=1）

| 口径 | 治理前 | 治理后 | Δ |
|---|---|---|---|
| 主 wasm | 4,772,590（批四合并实测） | **4,185,903** | **−586,687（−12.3%）** |
| Worker wasm | 2,373,595（Dec-1 产物口径） | 2,251,835 | −121,760 |
| dist 总计 | 7,880,998（批四实测） | 7,067,908 | −813,090 |

归因对账：wasm-opt 主面 ≈ −571 KB（Dec-1 产物 −11.8% 同比
折算）+ CSS 折叠 −15,448，与实测 −586,687 同量级互证（批五
自身增量已含在基线估算内，残差为构建环境差量级）。

**§8 重定标**：WASM_BUDGET 4,778,265 → **4,399,104**
= ceil(实测 4,185,903 × 1.05 / 8192) × 8192，恢复 §8 立门时
「实测 +5%、取整」的原始定标口径（近年逐批 8 KiB 续加是
增长期的临时形态）；治理后余量 **213,201 B**（≈5.1%，覆盖
同源跨机构建环境差 ±33 KB 量级有余）。DIST_BUDGET 未触顶
不动。此后任何抬顶须先过本报告 §二的候选清单（先治理、
后定标），不许以放宽预算吸收功能增长或工具漂移——工具链
（rustc 1.99.0）与 binaryen（133）双钉版同理。

## 五、验证账

- **verify_rustweb（tree、治理 dist）**：旧预算口径 ALL PASS；
  重定标后新预算口径复跑 **ALL PASS、零红**，§8 行：
  `✓ wasm 体积 4185903 B ≤ 预算 4399104 B`。
- **cargo test -p moment-web（tree）**：146 passed / 0 failed
  （批五预备线因本机内存水位未跑的合流树单测，本线在 tree
  补齐）。
- **接口恒等（node 24）**：见 §二——exports 逐名恒等、imports
  仅剪 10 死绑定。
- **run_all（tree）**：首跑全红经定因**为环境面、非治理引入**
  ——新工作树缺 node_modules（`Cannot find package
  'playwright-core'`，套件未及启动浏览器）且当时 /data 被
  挤至 0.6 G 空闲（本线 target 2.4 G 已回收、回 3.1 G）；
  同跑 cargo 段 moment-storage 1 红同属该时段磁盘挤压
  （大夹具类测试对空闲敏感）。基线对照 = 批四 run_all2
  同机红集（15 冒烟全过、30 探针为 tree 环境红集；关键
  探针多选/多选禁选/长按/卡面对齐在基线为绿）。补链
  node_modules 后重跑结果：15/15 冒烟全过；探针红集
  **26 项 ⊂ 批四基线 30 项**（同机同口径），多出基线的
  仅 probe_rescue / probe_longpress_feel 两项——治理 dist
  单跑复验**双 ALL PASS（exit 0）**，定性为 packed run_all
  期间的负载抖动（长按三项迟滞 +60~130 ms 为帧节奏被拉伸
  的一致签名；rescue 的 .out 本身即 ALL PASS、败在退出码
  面）。cargo 段 storage 1 红点名
  `avatar_tests::bomb_package_imports_via_staging`，死因
  Sqlite **DiskFull**（/data 一度仅 1.4 G 空闲）；腾至
  3.9 G 后单跑通过——环境因、与治理及批五代码均无关
  （该夹具的 staging 残渣问题为既有留账项）。
  **结论：治理零新增红、行为等价成立。**
- **任务点名关键探针**：导出（smoke-rustweb-export)、
  搜索（冒烟组覆盖）、多选（probe_multiselect /
  probe_multiselect_selection / probe_ms_check_left)、
  长按（probe_longpress_feel 单跑）、对齐
  （probe_card_face_align）——全绿。

## 六、衔接与未竟

- 批五续行若先于本线合入部署，其 §8 仍按旧预算 4,778,265
  过门（预估余量 0.6–2.4 KB）；本线合入后按新预算执行。
- 链尾全量冒烟/run_all 的浏览器面按合流批口径在合流树上
  再跑一次为最终背书（本线 tree 实测见 §五）。
- editor.js minifier 候选（§二 #5）留档待触发。
