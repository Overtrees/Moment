# 0.9.97 发布报告（build 124）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


## 一、本版内容（三线合流 + 一笔冒烟抓出的补登增量）

基线 main b6bdf1b6（0.9.96）。组号 [65]–[200]（[197]–[200] 新立）；五语键 516→522。

| 线 | 内容 | 组 |
|---|---|---|
| fix/i18n-live-refresh @ fdf87782 | 语言切换刷新案：14 面补 LangStore 观察（根因 = 文字大小三 View 读 Lang.t 未声明观察、子树被跳过重演）+ 键值覆盖普查全清 + 系统常规跟随审计 + 场景 languageLiveRefreshStep | IL [197][198] |
| fix/seed-placeholder-i18n @ 46b8c3ac | 图文卡种子占位文双端走键（写入时经语言包解析落盘）：media.imgtext_seed / media.imgtext_row_seed（516→518） | SP [199] |
| fix/factory-seed-i18n-2 @ 56f0ff93 | 工厂种子第二批 4 串走键：editor.callout_seed / list_seed / inline_seed / link_seed（518→522）；伴生修 i18n::t 主机单测 panic（t() 单点 Runtime 守） | FS [200] |
| fix/i18n-live-refresh 增量 @ 91ab3ca5 | DC181 补登：新判读面 settings.textsize 登记进 MomentDiagCoverage.swift 覆盖清单（surfaces 一条 + readout 12 键）——tree 首趟冒烟 DC181-2 抓出 | DC [181] 守恒 |

### i18n 线要点（fix_i18n_live_refresh.md）

- 定因 proven：MomentTextSize 三 View 在 body 内经 Lang.t 现读文案却未持 LangStore 观察，父级重演算时入参零变更、子树被 SwiftUI 跳过，文案冻结旧语言；Diag 时间线证 hub 发布正常。普查 34 个 Lang.t 结构、14 面缺观察全补（各加一行 @EnvironmentObject，与既有惯例同式），余皆有据豁免。
- 键值覆盖：五语等集、值非空无未译残留、占位符全一致、双端引用 ⊆ 表、死键 0。系统常规审计：LangStore 与 FontHub 零耦合，字重两档/字号档切换不扰动（构造 proven）。
- 种子两批形态定案：写入时解析落盘（渲染期解析会误换用户真打同串、且分裂导出/搜索语义）；存量文档字面量不迁移不改写。en/ja/ko 译文待用户抽核。

## 二、组版与冒烟账

- 合流（release/0.9.97，基线 b6bdf1b6）：i18n merge 240c12d6（verify 尾部 [197][198] 原文段逐字追加、余自动合入）→ 工厂批 merge 71292e72（[199][200] 同法追加、语言包零冲突）→ bump 3c652e3f（0.9.97/build 124）→ DC181 补登增量 merge 1a0e8c5a（仅 MomentDiagCoverage.swift +13 与 i18n 报告追记 +10，零冲突）。组版代码修复零笔。
- tree 同步：bundle 均走 tree-sync push_small.py 脚本通道（首包 51,067 B md5 ea00d854…；补登增量包 54,201 B md5 c93df5ce…，基点 c2c57493，双向对账一致）；cp -al 克隆 Moment-release-0997 硬链接复用 0996 的 rust/target，终尖 HEAD = 1a0e8c5a。macho-entitle 先核现行版 c2cf6bb7。
- 首趟冒烟两红（均已定因处置）：
  1. cargo 红 2 测 = 硬链接继承的旧语言包 build-script 产物（516 键）被 workspace 特征统一复用 → 新键断言假红；`cargo clean -p moment-web` 后全绿，产品无罪。
  2. verify 唯一红 DC181-2 = settings.textsize 漏登覆盖清单（i18n 线本地 verify 在 [116] 门后不可达、全量过门留待冒烟，按设计被抓）；补登合入后重冒烟。
- **组版流程沉淀：语言包键集变更的版本，tree 新克隆冒烟前先 `cargo clean -p moment-web`**（本段照此执行，首清 285 文件/171.1MiB）。
- tree 重冒烟（smoke_ios.sh 全量，克隆 Moment-release-0997 @ 1a0e8c5a）：cargo **312 passed / 0 failed（22 suites）**；verify **1107 ✓ / 0 ✗，组 [65]–[200] ALL PASS**。计数对账：0.9.96 的 1092 + [9] 深检动态认领新增 5 行（languageLiveRefreshStep 新增 group.pinned/today/yesterday/week/month 五键 D1 认领、动态解析 118→123，僵尸键扫描行实证）+ 新组 10 锁（IL197×3 + IL198×1 + SP199×2 + FS200×4）= 1107，逐项闭合（组版任务书预估 1102 系未计深检认领增长）。
- 产物：[Moment-0.9.97.ipa](sandbox://workspace/your_files/Moment-0.9.97.ipa) — 13,993,084 B，md5 `1f309c91432f9ac76cb2ae4a3b717e2c`（分片拉取与 tree 原件双向一致）；包内实读 0.9.97 / build 124 / com.canopies.moment / MinimumOSVersion 17.0 / 无 PlugIns / 包内五语言包各 522 键、键集等集 / 高刷声明键 CADisableMinimumFrameDurationOnPhone = true 在位。
- 推送：main 已推 GitHub，远端 = 本地（ls-remote 核对一致，含本报告收口笔）。

## 三、装机判读序（0.9.97）

1. **原报路径**：设置页展开文字大小块保持打开，语言 zh→ko→zh 来回切换，整页（含展开块七处文案、滑杆两端、无障碍链接）逐跳即时全量跟随，无冻结残留。
2. **场景**：settings_surface_roundtrip 全绿含新步 languageLiveRefreshStep（七槽两跳对账 + 首页组头 + 手势首行 + FontHub 三读不漂移）。
3. **系统跟随目检**：系统开「粗体文本」下切语言来回，目检字重两档不丢、不串；FontFactory 派生行与场景 fontLegibility 回读对账（需用户配合开系统粗体）。
4. **抽查新补观察面**：编辑页头（EditorHeaderView）、桥设置页、救援看门狗条各一处，语言切换后即时跟随。
5. **种子六串抽验**：各语言下新建图文卡（imgtext_seed / imgtext_row_seed）与 callout / 列表 / 行内命令 / 链接（callout_seed / list_seed / inline_seed / link_seed），写入文案为当前语言解析串；存量旧文档字面量保持原样（不迁移口径）。
