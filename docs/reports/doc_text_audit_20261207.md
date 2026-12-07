# 文档文本审计（2026-12-07）

> 状态：证据层历史记录（审计账）· 适用端双端 · 最近核对 2026-12-07

依据重构方案 Phase 3 原义（文档文本审计；代码文本下沉
另账 `refactor_phase3_text_20261207.md`）。工作区
`~/workspace/Moment-doc`，分支 `feat/doc-audit` @
`ea94001`；只改此 worktree，未部署、未推送、未合
`main`。历史报告不改原文，仅现行文档过期表述直接
替换、不留双口径。

## 一、对账基准（代码/归档现状）

- Web 生产现行戳 `b2f873ae86`（部署树 HEAD
  `a3df839`，归档 `~/workspace/moment-releases/` 最新）：
  L1 红修复 + 横幅形态 + C2 保存世代 + PDF 全链路。
- FFI 契约 52 项（Phase 3，33→52，checksum 契约表）。
- deploy 档 30 支（W-b 数据面五支升档）；注：本树
  `tests/l1_manifest.json` 仍 25 支，W-b 分支 manifest
  为 30 支，合流时以 W-b 为准，文档先行对齐 30。
- known-red 基线清零（`tests/l1_known_red.txt` 无登记
  红，存量 4 红已根治）。
- 双端复用率 12.88%（Phase 3 后，Phase 0 基线 11.2%）。
- 波次状态：Phase 0 / 波次 1 / 三缺陷 / 波次 2 / C2 /
  PDF 已上线；W-a/W-b/W-c/W-d、known-red 根治、W1、
  I1、Phase 2、Phase 3 已合入 `main` 待部署/出包，
  不得记为已上线。

## 二、改动账

| 文件 | 过期表述 → 现行口径 |
|---|---|
| `CONTEXT.md` | 生产戳 `a383121819`「待合入部署」→ `b2f873ae86` + 波次状态全账（deploy 30、known-red 清零、FFI 52、复用率 12.88%）；待办「已登记红仍维持 / B-12 仍红」→ 根治清零；PDF「已落码」→ 已随戳上线、iOS 待出包 |
| `CHANGELOG.md` | 新增 `b2f873ae86` 现行生产戳条目（含待部署波次清单）；`a383121819` 去「现行 / L1 14 红修复中」→ 已随后批修复 |
| `TESTING.md` | 新增分级现行账（deploy 30 支五升档名单、known-red 清零、FFI 52、复用率 12.88%）；最近核对 → 2026-12-07 |
| `DESIGN.md` | 横幅「近实底 + 阴影」→ 近实底、无阴影无警告黄边（与第六节同口径）；最近核对 → 2026-12-07 |
| `DEVELOPMENT.md` | R41 横幅例外同上改判；最近核对 → 2026-12-07 |
| `docs/WORKFLOW.md` | 「PDF 阶段二启动门」→ 已落码上线、iOS 待出包终判；队列指针截至日 → 2026-12-07 |
| `ARCHITECTURE.md` | 最近核对 → 2026-12-07（FFI 52、Phase 3 四模块此前已同步，复核无误） |
| `PLATFORM.md` | 悬空引用清零：删「开屏报告尚在分支待合流」两处；盘点表对账日 → 2026-12-07 |
| `docs/DOCS.md` | §三索引重生成（本报告入册） |

## 三、悬空引用与复核

- 现行文档相对链接/反引号引用以 `verify_docs.sh`
  为准：审计前基线全绿（154 链接、2109 引用、
  reports 544 + archive 147）；改后复跑见下。
- 语义悬空（脚本查不到）：PLATFORM 分支待合流引用
  已删；CONTEXT/CHANGELOG 生产戳双口径已收单点；
  横幅阴影口径 DESIGN/DEVELOPMENT 与代码
  （`panels.css` 无阴影、无警告黄边）对齐。
- 历史报告原文未动；其状态标注此前各批已同步，
  本批未再改。

## 四、验证

- `bash scripts/verify_docs.sh`：改后全绿（见提交账）。
- 未跑产品门禁（纯文档批）；deploy 30 与本树
  manifest 25 的差已在 §一明示，W-b 合流后消解。
