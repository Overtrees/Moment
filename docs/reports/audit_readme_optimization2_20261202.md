# README 再优化审计（第二轮）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）

日期：2026-12-02。定位：对 README.md 与 README.en.md 全文通读后的第二轮优化审计。要求沿用既定框架——简洁 / 明了 / 准确 / 完整 / 可靠；README 是功能与产品亮点总览、细节走链接、正文不逐处标端、入口不重复、用户向不显示状态行。

## 一、准确对账（逐条实测，全部通过）

| 声称 | 出处 | 实测 |
|---|---|---|
| 斜杠命令 22 种 | README 记节 / guide | `SLASH_CMDS` 数组实数 22 条 ✓ |
| 笔记背景色 8 色 | README 调节 | sheets.rs 色板数组 8 个色值 ✓ |
| Dioxus 0.7 | EN 开发者节 | Cargo.toml `dioxus = "0.7"` ✓ |
| 首页 3 列、1280px 起 4 列 | EN 看节 | base.css：≥768px 或横屏矮屏 3 列、≥1280px 4 列 ✓ |
| 天气 GPS 失败走 IP 兜底 | EN 隐私节 | weather.rs：GPS 5s 超时 → ipapi.co 兜底 ✓ |
| 代理域名 mynote.overtrees.workers.dev | EN 隐私节 | cards.rs / blocks.rs 实际请求该域名 ✓ |
| 背景色 8 / 开屏 1.5s / 双写观察期至 2026-12-12 | 两版开发者节 | 与现行定案一致 ✓ |

未发现过期或夸大的事实声称。

## 二、本批直接落码（无争议，2 处文字错误）

1. README.md 引言「无需选择**模版**」→「模板」（用字规范）。
2. README.en.md "🚇 **A idea** hits you" → "An idea"（冠词错误）。

## 三、优化点清单（文体/结构取舍，待用户裁，附主线倾向）

- **O1 中英开发者节仍不对齐（完整）**：EN 独有「Repository layout」整节、生产形态段（Service Worker 预缓存、首次缓存后离线可编辑）、iOS 分发具体信息段（版本号 0.9.102 / build 129 / Team ID）、网络服务离线说明段；ZH 全部没有。倾向：① ZH 补仓库布局节（与 EN 同构）；② 「离线可用」是产品亮点，ZH 应在功能总览或开发者节补一句；③ EN 的 Team ID 与 build 号属过细且易过期（同版本号写死门面的旧病），倾向 EN 删 Team ID、版本号只留一处现行口径。
- **O2 EN 无「先看这几页」独立节（明了）**：ZH 是独立节（带一句话说明），EN 把三份指南链接塞在引言的版本 blockquote 里，无说明。倾向：EN 对齐为独立 "Start here" 节，与 ZH 同构。
- **O3 隐私节代理域名两版不一致（准确/完整）**：EN 点名 `mynote.overtrees.workers.dev`，ZH 只说「代理服务」。倾向：ZH 补域名，两版一致（域名已在源码中公开、无敏感性）。
- **O4 EN 隐私节混入开发者细节（简洁/分层）**：天气条尾句 "needs network access and API configuration injected at deploy time" 是部署细节，出现在用户向隐私节突兀，ZH 无此句。倾向：删该半句。
- **O5 首页列数颗粒度两版不同（准确口径取舍）**：ZH 只说「多列方卡」，EN 给 3 列 / 4 列 / 1280px 具体数字（已实测属实）。倾向：保持现状——总览层 ZH 的模糊口径更耐漂移，EN 数字属实可留；仅登记备查。
- **O6 EN「看」节条目次序与 ZH 微差（明了，低）**：置顶/展开收起在 ZH 并入首条、EN 独立成条且位置在形态条之后。倾向：随 O2/O1 对齐时顺手同序，不单独成批。

## 处置账（2026-12-02 用户裁「做」，按上倾向落码）

- **O1 已落码**：① ZH 开发者向末尾补「仓库布局」节，与 EN Repository layout 同构（目录事实经 `ls` 实测：crates 为 core/ffi/storage，apps 为 web/storage-worker/ios/sqlite-spike，spike 仅余 SPIKE_REPORT.md）；② ZH「存」节补「离线可用」一条，按 EN 生产形态段口径（Service Worker 预缓存、首次缓存后离线可编辑）落为用户向亮点句，并注明联网功能除外；③ EN iOS 分发段删 Team ID（ZP7KP7TN22）。**版本/build 号判据**：0.9.102 (build 129) 与 bundle id 保留——依据元信息线既定口径「英文版 Technical overview 内的 iOS 版本号属开发者向现状信息」，且版本号是分发状态的识别锚、与 Team ID 的纯内部标识性质不同；Team ID 删除后该段仍完整表述分发状态。
- **O2 已落码**：EN 三份指南链接从引言 blockquote 拆出（blockquote 只留版本句），在「What problem does it solve?」之后新设独立 "Start here" 节，与 ZH「先看这几页」同构（四条：三份指南各带一句话说明 + 中文版回链；三份指南为中文文档，条目逐条标 (in Chinese)）。
- **O3 已落码**：ZH 隐私节代理条补点名域名 `mynote.overtrees.workers.dev`（卡片与图片代理同一域名）。域名落字前已与源码实请求对账：cards.rs `/meta`、blocks.rs `/img` 均请求该域名，与本报告第一节对账一致。
- **O4 已落码**：EN 隐私节天气条尾句 "This needs network access and API configuration injected at deploy time." 整句删除（该半句属部署细节、用户向隐私节不承载）。
- **O5 已裁不改**：用户裁「做」按倾向执行，倾向为保持现状——ZH「多列」模糊口径与 EN 具体列数并存，仅登记备查，本批未动。
- **O6 已落码**：EN「看」节由 6 条重排合并为 5 条，与 ZH 同序同构：置顶/展开收起并入首条；横屏多列形态与双栏编辑合并为第二条（EN 原具体列数 3 列/1280px 起 4 列按 O5 口径保留在该条内）；补 ZH 第三条「图片页」（点图看原图、双击/捏合缩放、GIF 自动播放，EN 原缺）；文件类型识别、返回滑入顺序随 ZH。

## 四、查过不改（留账防重查）

- 截图排布：五图全宽渲染、首页长图为全页长截图——前批定案口径，不动。
- 对比表「外观：iOS 原生感」：产品定案表述，不动。
- 生产站链接多处出现（图标/徽章/版本句）：语境各异，前批已判保留。
- `?v=20261202` 五图同值、徽章编码完整（在线体验已补全编码）：本批复查通过。
