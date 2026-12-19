# 时间流分组折叠计数缩写格式化（fix_expand_count_format_20261203）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

日期：2026-12-03。任务源：用户三轮定案（22:35–22:38）——首页卡片
时间流分组折叠态「展开 N 条」的 N 加数字上限：缩写恒保留 1 位小数、
整数部分最多 3 位、单位按语言自动。
分支：原生 fix/expand-count-format-20261203（基点 release/0.9.108 尖
289de701）、Web fix/expand-count-format-web-20261203（基点
deploy/web-merge-batch3-20261203 尖 bedb1c9e）。双分支同文入仓。
归属：原生面进 0.9.109 队列；Web 面进下一轮 Web 合流批。本线只落码 +
定向验证，未跑全量（全量归合流批口径）。

## 一、定案规则（五语逐一）

缩写时**恒保留 1 位小数**（绝不两位）；整数部分**最多 3 位**，再大
跳下一单位；四舍五入到 1 位小数（半进、整数算术 `(n*10 + 除数/2) /
除数`，无浮点误差）。跳档一径：某档四舍五入后整数部分 ≥1000（4 位）
即升档重算。单位按语言自动：

| 语言 | 档位（×步进） | 原样整数上限 | 单位串 |
|---|---|---|---|
| zh-CN | ×10⁴ | <10000 | 万 / 亿 / 兆 |
| zh-TW | ×10⁴ | <10000 | 萬 / 億 / 兆 |
| ja-JP | ×10⁴ | <10000 | 万 / 億 / 兆（日计数习惯） |
| ko-KR | ×10⁴ | <10000 | 만 / 억 / 조（韩计数习惯） |
| en-US | ×10³ | <1000 | k / M / B / T |

代表值：123,456 → 12.3万（zh）/ 123.5k（en）；999,950 → 100.0万
（zh）/ 1.0M（en，999.95k 进位跳档）；9,999,999 → 0.1亿（999.9万+
跳亿，定案示例的机械结果）；99,999,999 → 1.0亿；999,999,999 →
10.0亿（zh）/ 1.0B（en）。0 与个位数、阈下值恒原样整数。未知语言码
回 zh-CN 档（双端同判、底包同源）。

## 二、落码（双端各一单点）

- 原生：`MomentHomeRows.swift` 新增纯核心 `ExpandCountCore.format
  (_ n: Int, lang: String)`（PURE-CORE 段，与折叠派生同文件同源）+
  门面 `ExpandCount.format`（语言取 `LangStore.shared.code`）。
  消费点 `MomentHomeGrid.swift` 两处（squareFoldPill 方卡钮 /
  metaRow meta 行钮）的 `list.expand_n` 裸插值 `"\(total)"` /
  `"\(hint.0)"` 全改走门面，无第二实现。
- Web：新模块 countfmt.rs（Web 侧分支 fix/expand-count-format-web-20261203，随 Web 批合入）——纯函数
  `compact_for(n, lang)` + 门面 `compact(n)`（语言取
  `i18n::current()`）；`main.rs` 注册 `mod countfmt`，唯一消费点
  （子列折叠 MemoRow 的 expand_text）由 `&total.to_string()` 改走
  `countfmt::compact(total as u64)`。
- 文案键 `list.expand_n` 五语本体零改动（只换 {n} 的值源）。

## 三、断言与定向验证（本机实跑）

- 原生新锁 **[222] CF222**（verify_ios.d/11 段尾）：CF222-1 python
  对账（核心定义恰一 + 门面取 LangStore 码 + Grid 两消费点全走格
  式化、无裸插值残留）；CF222-2 抽 PURE-CORE 段以宿主 swiftc 表驱
  动实跑（归 TREE 类，静态抽取器 TREE 集已登记 222）。本线实跑：
  锁块整块 ALL PASS；`verify_ios_static.sh` STATIC ALL PASS（862 基
  线无漂移，[222] 按类不在静态切片）。
- 原生表驱动内容：五语边界逐值 35 例（999/1000/9999/10000/
  123456/999949/999950/亿级与 M 级跳档/0 与个位数）+ 负对照扫掠
  （五语 × 22 量级：缩写形恒「整数 1–3 位 + 恰 1 位小数」、绝不
  出现 1000k/1000万 式未跳档串；小数位计数只认 ASCII 数字——万/
  億等汉字 Unicode isNumber 为真，首版 harness 曾因此误红 43 项、
  定因为量测伪影后改判，formatter 本体逐值例全程未红）。
- 改动 Swift 两文件以构建同款参数（swift-frontend 全文件列表 +
  -primary-file、COMMON 旗标）逐个 primary 真编译零 error（本机
  工具链兜底面；tree 终判归 0.9.109 组版）。
- Web 新锁 **§65**（verify_rustweb.sh）：countfmt 单点/门面/注册/
  消费改走/旧裸串零残留/边界集单测表在位/定义全仓恰一——本线单
  独实跑该节 python 全过。
- Web 单测：`cargo test -p moment-web countfmt` 4/4 过
  （zh_cn / zh_tw_ja_ko / en_us 边界表 + negative_shape_sweep，
  与原生同表同值）；countfmt.rs 零新增 warning。

## 四、数据四维交代

- 实时性：纯呈现派生，渲染时按当前语言码即时格式化，无缓存。
- 准确性：整数算术四舍五入，无浮点漂移；双端同表同值（单测逐值
  对齐）。
- 完整性：消费点全量普查——`list.expand_n` 双端共三处（原生 2 +
  Web 1）全改走单点，旧裸串零残留（CF222-1 / §65 双锁）。
- 可靠性：纯函数无副作用、无失败分支；边界与跳档由表驱动 + 负
  对照扫掠锁定，回归即红。

## 五、未竟面

- 全量 verify（原生组版 verify / Web run_all 与 verify_rustweb 整
  跑）归合流批；装机/线上目检（大计数分组折叠钮实际呈现）归
  0.9.109 装机与 Web 合流批部署后。
- DOCS §三索引按惯例由合流批重生成，本线未动。

## 组版改判注（0.9.109 合流冒烟定因，2026-12-04）

tree 全量 verify 两红同源于本线门面落点：① SD141-4 整文件宿主
编译 MomentHomeRows.swift 时门面引用 LangStore 不在作用域——该
文件有自含契约（派生核心纯 Foundation），门面置此破约；② I5
CJK 门对单位后缀表字面量（萬/億/兆/万/亿）未归类。改判：门面
ExpandCount 迁 MomentHomeGrid.swift（消费文件、语言状态在域
内），HomeRows 只留纯核心；CF222-1 随迁（门面改查 Grid + 新
增 rows-pure 负断言：HomeRows 零 LangStore 引用）；单位后缀按
I5 门既有惯例以文件+值集限定归类（数据值、非界面文案）。行
为逐值不变，CF222-2 边界集口径不动。本地实证：SD141-4 夹具
HOME_ROWS_PASS、I5 段 PASS、CF222-1 OK。
