# 重构 Phase 3b 后续下沉（2026-12-08）

> 状态：证据层历史记录（落码账）· 适用端双端 · 最近核对 2026-12-08
> 结论状态：现行

基线 `b5eec8d`，分支 `feat/p3b`。三线并行落码后合流：
A4 wiki 反链（`821b0b5`）、A5 任务翻转（`6865324`）、
A6 天气+导出可达件（`d9e7e51`）。卡块冻结零触碰，
未部署、未推送、未合 `main`。

## 一、A4 wiki 反链

core 新模块 `wiki.rs`（682 行含单测）：键归一/反链键/
导航命中派生/源文本收集/剥除扫描/目标集/源指纹/
反链派生单源。Web `wiki.rs` 504→50 行、指纹本地实现
整删、导航改 core 派生； iOS `MomentLibraryLinks`
868→709 行改 FFI 批量派生，接口不变。产品面净 −647。
FFI +2：`wikiBacklinkIdsJson`（7006）、
`wikiNavMatchIdJson`（65033），契约测锁 FFI==core。
分叉取 core/Web 口径：`#` 首位键空、trim 取
Pattern_White_Space、无标题导航可命中同名篇、导航
标题侧不剥 `#`（反链键仍剥，两键分工）、collect
不走 `attrs.items`。候选集口径（待删过滤）本批不动
登记待裁定。

## 二、A5 任务翻转

core `md_toggle_task(text, ordinal)` 复用既有解析
原语（围栏/列表/任务切分/标题/分隔线/引用剥层），
不另立文法。Web 直调 core，iOS 只留平台适配
（历史/runs 改写/落盘/Diag），签名不变。双端产品面
净删 347 行。FFI +1：`mdToggleTaskJson`（8607），
miss 回 nil，契约测锁 FFI==core。分叉取 core 解析
口径：勾选尾随（正文/NBSP/制表均计）、有序续项
逐项计、围栏缩进与 info 规则、数学区仅 `$$` 独占行、
边界原语、有序数字仅 ASCII、引用剥层每层 ≤3 空格；
Web Diag `done` 改取翻转项本身。顺带恢复
`text_sink_ffi_contract` 丢失的 `#[test]`。
近似面遗留（缩进子任务/脚注/setext 等）错向恒落
miss 不误翻，登记待裁定。

## 三、A6 天气 + 导出整链评估

core 新模块 `weather.rs`：skycon→状况键（22 码→20
键）、英转中城名表 60 条、和风 lang、城市合成、
彩云 JSONP/和风 now·geo/ipapi 解析（按因细分结果
承接双端 Diag）。网络/定位/key 注入/缓存/呈现留
平台，key 未触碰。分叉：彩云先 trim 取 Web、和风
text 缺失判 BadText 取 iOS（Web 行为变更）、浮点
temp 判 BadTemp 取 Web（iOS 收紧）。FFI 天气 +8。
导出整链可达 5 件落码：ZIP 写出改 core
`zip_store::build_zip`（iOS 自持 STORED+CRC 退役，
解压内容等价）、`md_wrap_marks`、`md_quote_lines`、
`join_md_document`、`safe_http_only_url`，FFI +5。
不可达登记：块臂整链 MD/HTML（输入模型与分叉未
裁定）、HTML 壳/CSS、文件收集成员分叉、单端面
（sniffMime/ExportMathSplit）、PDF 自绘族、面板
生命周期。

## 四、合流与 FFI 账

FFI 56→72（A4 +2、A5 +1、A6 +13），合流后 bindgen
对宿主 cdylib 重生回拷 bindings，diff 纯增量，
checksum 契约表 72 项，[6] 双向核对。门禁计数面
（WORKFLOW 4.4/ARCHITECTURE/TESTING/verify_ios
[6]/DB208-4）同步 72。

## 五、复用率

Phase 0 同口径实测：共核 20,010→22,479，产品面
148,948→147,268，**13.43%→15.26%（+1.83pp）**。

## 六、验证

- `cargo test --workspace`：479 过 / 0 败 / 1 ignored（含测试编译、FFI 契约四测）。
- `verify_rustweb`：ALL PASS（生产构建 wasm 4,466,075 B）。
- `verify_ios_static`：STATIC ALL PASS。
- `verify_docs`：全绿（DOCS 索引重生成）。
- Swift 本机仅 parse，不等于 iOS 真编译。

## 七、遗留

- wiki 候选集待删口径、任务翻转近似面、导出块臂
  整链分叉：待裁定。
- iOS 真编译/装机待 tree 出包；Web 线上验证待
  合流部署。
- 摘要回退分叉（Phase 3 §二.10）仍待裁定。
