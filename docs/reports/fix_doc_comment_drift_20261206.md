# 注释错位与目录描述漂移根治（fix_doc_comment_drift_20261206）

> 状态：证据层历史记录（修复账）· 适用端 双端 · 最近核对 2026-12-06
> 结论状态：历史证据

## 一、缘起

按 R52（测试测不出的，读代码找问题）通读全仓时，在 web 编辑器与 FFI 缝上发现同一形态的缺陷：**整段设计文档被挂到了相邻函数头上**——前一个函数吃掉后一个函数的说明，被说明的函数自己无注释。同时 `docs/WORKFLOW.md` 的目录描述停在拆分前。四处错位、一处漂移，均属测试与探针覆盖不到的面（注释不进编译器语义，但本仓以"注释即设计记录"为 R01 的前提），按 R52 同批落码。

## 二、清单（文件 / 行号为改前位置）

| # | 位置 | 现象 | 修法 |
|---|---|---|---|
| 1 | `docs/WORKFLOW.md:84` | 称 `MomentApp.swift`（主体，约 1.7 万行）；实测 302 行，`app/` 下 199 个 Swift 文件、单文件上限 1107 行 | 改准为"199 个 Swift 文件、按域拆分、单文件上限约 1100 行"，并补"新增文件须同时登记 `build-app2.d/*.sh` 与 `push_small.py`" |
| 2 | `rust/crates/ffi/src/lib.rs:180` | `attachment_data` 头上挂着 `search_ids_json` 的"中文子串检索（FTS5 trigram…）"两行；`search_ids_json`（266 行）反而无注释 | 两行移回 `search_ids_json` 上方；`attachment_data` 只留自己的"单个附件原始字节"说明 |
| 3 | `rust/apps/web/src/editor/ops.rs:1922` | `md_source_for` 的整段构造口径（含 §2.5 形态、双态往返保真两节，21 行）全挂在 `strip_math_block_fence` 上；`md_source_for`（1965 行）无注释 | 整块移回 `md_source_for` 上方；公式围栏剥离只留自有三行说明 |
| 4 | `rust/apps/web/src/editor/ops.rs:2060` | `op_md_apply` 的五行的说明挂在 `apply_source_to_loc` 上，与后者自有文档连成一块，读起来像同一个函数的文档 | 五行移回 `op_md_apply` 上方；`apply_source_to_loc` 只留"源码落形单点"一段 |
| 5 | `rust/apps/web/src/editor/export.rs:1820` | `download_text` 的四行说明（a[download] 挂 body、object URL 延迟 1s 撤销）挂在 `dedupe_filenames` 上；后者自有文档紧随其后 | 四行移回 `download_text` 上方 |

四处错位同形：一次插入新函数时，文档块整体留在原位、函数体插到了文档块之后，于是说明与实现错开一位。**只移动注释，函数体一行未动**。

## 三、UniFFI checksum 账（第 2 项的连带）

UniFFI 0.28 的 checksum 把导出函数的文档注释一并计入哈希，改注释即改契约。改后实测：

| 方法 | 改前 | 改后 |
|---|---|---|
| `attachment_data` | 31517 | **25960** |
| `search_ids_json` | 4028 | **39728** |

同步动作三件，缺一不可：

1. `crates/ffi/src/lib.rs` 的 `checksum_contract_matches_bindings` 断言改为新值（该测试带血统注：0.9.17 真机实证——绑定不重生，首次 FFI 调用即在 `uniffiEnsureInitialized` 断言闪退）。
2. 用 `uniffi_bindgen 0.28.3` 对 host cdylib 重生成 Swift 三件（`moment_ffi.swift` / `moment_ffiFFI.h` / `moment_ffiFFI.modulemap`），回拷 `rust/apps/ios/bindings/`。重生成须先以 `strip=false` 重编 host 库——release profile 的 `strip=true` 会把 UniFFI 元数据剥掉，bindgen 读出来是空表（本次实证）。
3. 比对生成物：`moment_ffi.swift` diff 共 60 行，仅四处注释归位 + 两个 checksum 常量，无签名/类型变化；`.h` 与 `.modulemap` 零差异。

## 四、验证

| 项 | 结果 |
|---|---|
| `cargo test -p moment-ffi` | 10/10 通过（含 checksum 契约） |
| `cargo check -p moment-web` | 通过（仅既有 42 条警告，无新增） |
| 全链出包 `build-app2.sh` | 成功：0.9.126 / build 153，`Moment-stage2.ipa` 15,329,151 字节 |
| ipa 核包 | arm64 / iOS 17.0 / Assets.car 5.66 MB（三外观 + LaunchBackground）/ 五语 InfoPlist.strings / 五语语言包 / mathjax 3.2.2 / entitlements 已嵌入并通过 AMFI 校验 |
| 工作树改动 | 5 文件 +50/−45 行，仅注释与文档移动 + 两 checksum 常量 |

出包机为 Linux 云机（无 Mac），adhoc 签名；`BUNDLE_WIDGET_EXT=0` 故 appex 未捆入（0.9.61 起的既定过渡处置），天气 key 仓外文件缺失故包内无 `weather-keys.json`（天气链按无 key 静默）。

## 五、遗留（本次未修，建议单独一笔）

`rust/apps/ios/tools/patch_uikitcore_tbd.py` 第 76 行把 `args.dry_run` 写成了 `args.dry-run`（属性表达式），任何一次真正打补丁都会在写完文件后抛 `AttributeError` 崩掉。本次出包为绕开它临时修正后已还原，未入工作树。修法：改 `--dry-run` 分支的引用为 `args.dry_run`，或去掉该分支。
