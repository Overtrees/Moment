# B-2 附件覆盖校验根治（导入覆盖门 + ATTACH_DIRTY + 冷启附件面对账）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-03）
> 结论状态：现行
> 定位：外部复核 B-2 项（导入不验附件覆盖、冷启对账不触附件集）的根治记录。
> 事实源：验真报告 docs/reports/audit_external_review_verify_20261203.md §B-2；分支 fix/b2-attachment-coverage。

## 一、病灶（验真 proven，基点 main cf612eb9）

1. 导入解析不对 manifest 附件键与 ZIP 实有条目做覆盖校验：manifest 声明而条目缺失的包可导入成功，留下悬空引用（core backup_zip.rs read_package 只按条目建 attachments 集，不与 manifest.attachments 键集比对）。
2. Web 冷启对账只比备忘哈希、收敛只写备忘（persist.rs run_reconcile），附件集永不比对：SQLite 新备忘 + IDB 旧附件可长期分叉而无任何记账。
3. 全仓无 ATTACH_DIRTY 概念：双写第二段（附件镜像段）失败只记一行 WARN，无落盘标记、无后续复查入口。

## 二、根治形态（不叠补丁：校验下沉解析单点、标记进 kv、对账扩面）

### ① 导入覆盖门（core 解析面单点计账 + 落库前同判据门）

- core `backup_zip::read_package` 在解析面单点计算缺口：manifest 声明键 − ZIP 实有条目键（**只查此向**；未声明的多余条目是现行合法形态——如炸弹形包 manifest 声明空集而条目在册——不算缺口，方向由单测锁定）。
- `BackupPackage::missing_attachments: Vec<String>`（升序）+ `stats.missing_attachments` 计账；`require_complete()` 为统一覆盖门，不齐返回新错误变体 `BackupZipError::IncompleteAttachments(Vec<String>)`（Display 点名缺失 id）。
- 落库前同门（三导入面一致）：storage `import_backup` / `import_backup_bytes` 在 apply/swap 前、ffi `validate_backup` 在校验段、Web settings 导入链在校验段与 apply 前各一道（同一 `require_complete` 判据，非另写一份）。
- Web 用户面：缺口非空走新五语键 `status.import_incomplete`（「导入失败：备份附件不完整，请重新导入（现有数据未动）」）+ Diag 记 missing 数与 id 表 + 导入历史失败条；不进确认弹窗、不落库。
- 真实样本回归口径：moment-zip-acceptance 两包（real_backup / flutter_export）manifest 声明集与条目集逐一全等（17=17），门不误伤真实旧备份；storage pipeline 旧形 manifest 合成夹具原无实体条目，已补 a1 实体条目（其测试意图是 manifest 形态归一，非缺口容忍）。

### ② ATTACH_DIRTY 落盘标记

- idb kv 新键 `attach_dirty`（load/save/clear 三函数，形态与既有 FALLBACK_MARKER 同构）。
- 置位点收口于 persist sqlite 段 `mark_attach_dirty`：双写第二段（import seg2）失败时置位——第二段失败即附件面与已提交新库分叉，备忘收敛救不了附件；对账检出 missing 时置位。
- 清除点收口于 `clear_attach_dirty`：import seg2 成功、对账附件集全等（含 extra 收敛后全等）时清除；置位/清除成对入 Diag，分叉生命周期可审计。

### ③ 冷启对账扩入附件集

- `run_reconcile` 改组：备忘收敛与附件对账共用同一次 `load_all` 回读（memos_json + manifest_raw）。
- 新增 `reconcile_attachments`：真源集 = SQLite 现行库 manifest 声明键 ∪ 存续备忘引用集（引用扫描单点复用 core `attachment_refs_in_memo_json`，与原生孤儿回收同一判据——被备忘引用的 id 永不误删）；实有集 = IDB ATT 店 (id, 字节 FNV 哈希)，集指纹入账。
- 收敛动作：extra（旧库残留）逐 id 删除入账；missing 的字节不在本机、无从恢复——置 ATTACH_DIRTY + WARN 逐 id 记账，待重新导入补齐后由本面对账清除，**绝不静默当作全等**。
- 真源解析不成（manifest/memos 坏形）→ 本轮跳过不动刀（判据不全不下刀，同原生回收跳过口径），Diag 记 skipped 行。

## 三、断言与验证

- core 单测 +2：缺口计账 + 门拒 + 迁移通道同口径；未声明多余条目不算缺口（方向锁）。
- storage 单测 +1：`incomplete_attachment_package_rejected_library_untouched`——三导入面全拒、活库哈希不动、补齐后可导。
- persist 纯函数单测 +1：`attachment_drift_counting`（missing/extra 计数 + 集指纹与序无关）。
- i18n 深检全过（新键五包齐备且有消费点，无僵尸键）。
- 本机：moment-core / moment-storage / moment-ffi 全套绿（storage 33 含 bomb、pipeline 4 含 legacy 归一）；moment-web 单测绿（默认 117 + sqlite feature 120，含新 drift 测）；wasm 双 feature（默认 / sqlite-backend）check 绿。
- tree：cargo test（core+storage+ffi）14 套件全绿，唯 storage `bomb_package_imports_via_staging` 两次红于 **ENOSPC**（panic 明文 DiskFull，发生在 sqlite 写入段——已越过本线覆盖门；tree 根分区被多线并行构建挤至 ~1G 余量，炸弹用例需 ≥1.15GiB 展开空间）。本机同用例绿。属环境项、非代码项，口径如实登记。
- 浏览器演练探针 `tools/sqlite_bench/probe_attach_reconcile.mjs`（新增）：A1 制造分叉（manifest 声明 {a1,a2}、ATT 店只有 a1+幽灵 ghost）→ A2 冷启对账检出 drift（missing=[a2]、extra_removed=1、ghost 删除、kv attach_dirty=1 落盘、Diag 有账）→ A3 补齐 a2 后冷启全等（attach reconcile ok、dirty 清除记账、ATT 集与声明集全等）→ A4 缺条目 zip 导入在校验段即拒（Diag validate incomplete 行、无确认弹窗）。Chromium 口径。

- 探针实跑（本机构建 dist，官方 build.sh 口径，Chromium 口径）：**ALL PASS**——A2 对账 drift 行 `missing=1 [a2] extra_removed=1`、`attach dirty set: attach reconcile missing`、ghost 删除、kv `attach_dirty=1`；A3 补齐后 `attach reconcile ok atts=2` + `attach dirty cleared: attach reconcile converged`、kv 标记清除、ATT 集 {a1,a2} 全等；A4 `IMPORT validate incomplete attachments missing=1 ids=a9` 且无确认弹窗。
- 回归探针 probe_sqlite_phase3：仅 T1「Diag 迁移成功行」一条红，已定性为**探针量法竞态**（该项用单次 diagHas 读 localStorage，而 Diag 落盘有节拍；同轮后续 waitDiag 项「收敛镜像行/加载源」全过）——单独 boot 夹具落定后 dump 实证 `SQLITE migrate ok memos=302 hash=8150782089912133320 atts_idb=2` 在账，产品无回归。其余 T 项全过（T5/T5b 未提供夹具跳过）。
- verify_rustweb：ALL PASS。i18n 深检：全过。

## 六、部署状态（待主线合流协调，本线未直传）

- 生产分支 feat/web-splash-rust-page **未合入 main**（含 P-04 等生产专属 Web 内容，本分支 lang 无 data_risk_note 键可证）。本线 dist 若直传生产将回退已上线内容，故**不单独部署**：请主线将本分支两笔（5cbd365b、df431e4f）合入生产分支后随下一 Web 部署批统一构建上线（lang/settings 可能有小冲突：P-04 在 settings 备份视图与 lang 追加键，本线在 settings 导入段与 lang 追加 status.import_incomplete，段位不同、预期可控）。上线后复验口径：线上开设置页导入缺条目包应见「附件不完整」toast、Diag 有 validate incomplete 行。

## 四、数据四维交代

- **实时性**：导入覆盖门在解析/落库前同步判定，无延迟窗口；ATTACH_DIRTY 置位即落盘，冷启对账必复查附件面，分叉不再跨冷启静默存续。
- **准确性**：对账真源集 = 现行库 manifest 声明 ∪ 备忘引用（双源并集、判据单点复用原生同源函数）；实有集带字节哈希与集指纹入账，比对结果可复算。
- **完整性**：缺条目包整包拒绝、活库零改动（断言锁哈希不动）；extra 删除只删双源皆不认的 id，被引用的 id 永不误删；missing 不伪造、不静默，记账待补齐。
- **可靠性**：置位本身失败只记行——附件集比对不依赖标记也会在冷启重新检出分叉并补置，标记非单点依赖；真源坏形跳过不动刀；收敛删除失败整轮报错上抛，不半收敛装全等。

## 五、残留与边界

- missing 附件的字节恢复只能靠用户重新导入完整备份（本机无源可恢复），产品面以 toast + Diag 记账明示，不承诺自动修复。
- 本线未动：worker 的 replace_library（迁移/导入库通道）非 ZIP 导入面，不设覆盖门（已核）；B-8 的 Web 导入附件 Vec 克隆属线外项，未顺手改。
