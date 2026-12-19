# Web 部署（2026-12-07）：重构波次 1 合入上线

> 状态：证据层历史记录（部署账）· 适用端 Web · 最近核对 2026-12-07
> 结论状态：历史证据

重构波次 1 三线（C1 规则单源、C3 数据面、H 卫生清零）合入
`main` 并部署上线。生产戳 **`eaa624a2f2`**
（前戳 `eed8f4d225` Phase 0 批）。

## 1. 合入与构建账

- 合入：`feat/editor-state-overhaul` 三笔（`44fc220` C1、
  `579d5e5` C3、`237749e` 卫生）fast-forward 入 `main` 并
  推送，远端与本地逐字一致（`237749e`）；53 文件
  +2,036/−81,306（删除大头为临时验证残留出仓）。
- 构建树 = `main` HEAD **237749e**，口径 `MOMENT_SQLITE=1`
  + release。产物 dist 28 文件，主 wasm **4,407,020 B**，
  `moment-web.b9e427eecf.js`，sw `VERSION = eaa624a2f2`。
- 归档：`~/workspace/moment-releases/eaa624a2f2/`（干净无 key）。

## 2. 内容账（详见各线报告）

- C1：`looks_like_math` 三处归一 core 单源（iOS 改 FFI
  消费）；斜杠规格下沉 core 双表（面板+源码构造），Web/iOS
  消费派生，九字段×25 项对账零差异；FFI 契约 33→35；
  链接白名单补 15 例契约测。报告
  `refactor_c1_rule_single_source_20261207.md`。
- C3：七项核实四根治（附件对账 Sqlite 形态补跑、
  renormalize_on_open 双端单点+闸侧自锁修复、合并导入
  覆盖门双落点、search 排序与待删过滤）三销账（整库克隆
  保存、RPC 无超时、差集删除无闸均已在树有锁）。报告
  `fix_c3_data_plane_20261207.md`。
- H：12 件垃圾出仓+ignore 规则；lang 五包各 4 重复键清零
  立 7d 硬门；过期注释 7 处校正；`bench_import_zip` 加
  活库闸；D-1 对账消解。报告
  `chore_hygiene_wave1_20261207.md`。

## 3. 门禁与部署账

- 合流树 `verify_rustweb` ALL PASS、`verify_docs` 全绿
  （671/671 状态标注）、`cargo test --workspace` 全绿
  （协调者复跑，主代理复跑双门）。
- staging 注入线上 `__APP_CONFIG__`（双 key 逐值一致未
  打印），`scripts/deploy_api.py` 直传 production：28 文件、
  16 增量上传 / 12 已在位，deployment
  **ad5811e4.canopies-moment.pages.dev**；staging 用后销毁。

## 4. verify_live 与消费方验证

| 项 | 证据 | 结论 |
|---|---|---|
| 主域切版 | 主域 `/sw.js` 实读 `VERSION = eaa624a2f2` | ✓ |
| LIVE == ARCHIVE | index 去 config 逐字节一致；其余 26 文件 md5 全等 | ✓ |
| 消费方探针（归档 dist） | P0 12/12、below-mid 6/6、双态 26/26、卡块护栏 18/18 ALL PASS | ✓ |
| 关联面 | 斜杠 35 绿 6 红与基线逐项相同，无新增无掩盖 | ✓ 登记 |

## 5. 遗留

- iOS 改动（斜杠派生、公式 FFI、归一 Diag）待 tree 全量
  构建 + verify_ios + smoke + 装机判读。
- 真机三缺陷修复批已开工（回车链+焦点转移提交、无痕横幅、
  回收页样式），排本批之后合入部署。
- wasm 余量薄，后续批次复测；骨架构造执行层未消费源码
  规格表，登记待裁定。
