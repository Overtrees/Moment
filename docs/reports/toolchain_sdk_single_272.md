# SDK 合并：构建脚本单点 iPhoneOS27.2（2026-11-29）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


## 目标

构建链只留 iPhoneOS27.2 一份 SDK，删除 27.1 全部副本（用户 2026-11-29 批准，0.9.74 收口后执行）。

## 普查（先查后动）

全仓脚本/文档 + 技能引用面 grep `27.1` 与 `.ios-sdk`，活消费方逐个核：

| 位置 | 内容 | 处置 |
|---|---|---|
| `rust/apps/ios/app/smoke_ios.sh:21` | `CC_aarch64_apple_ios` 的 sysroot 指 `$HOME/.ios-sdk/iPhoneOS27.1.sdk`（FFI 静态库交叉编译的 C 编译器） | **唯一活消费方**，改指 27.2 |
| `docs/WORKFLOW.md` §2.3 | 「SDK 两份」构成说明 | 同步改单份口径 |
| build-app2.sh / build-app.sh / build-ipa.sh / spike | 均已用 `$HOME/ios-native/iPhoneOS27.2.sdk`（含同 `-target` 的 C 编译段） | 不动 |
| verify_ios.sh | 无 SDK 路径钉版检查 | [2] 组新增零残留锁（见下） |
| ios-dev-linux 技能 | 只述 27.2 | 不动 |
| ios-dev 技能 | 真机 iSH 布局（其 `~/.ios-sdk` 指设备侧家目录），与本构建链无关 | 不动 |
| 各 `Moment-*` 陈旧 worktree | 存有旧版 smoke_ios.sh 副本 | 非消费方（线已收官、不再执行），不处理 |

## 行为等价论证

- `CC_aarch64_apple_ios` 只为 FFI 构建中经 cc 编译的 C 源（rusqlite 内置 SQLite 等）提供 sysroot；部署目标由 `-target arm64-apple-ios16.0` 钉住，与 sysroot 版本无关。
- sysroot 只供头文件与 .tbd 桩；被编 C 源不用 iOS 16.0 之后 API，27.2 对 16.0 目标面是 27.1 的超集。
- 仓内其余 C 编译段（build-app2 / build-ipa 的 stub 等）早已以同一 `-target` + 27.2 sysroot 在产，口径有先例实证。

## 落点

- `smoke_ios.sh:21`：sysroot 改 `$HOME/ios-native/iPhoneOS27.2.sdk`，与 build-app2.sh 路径口径统一（两机同构布局，WORKFLOW §2.3）。
- `verify_ios.sh` [2] 工具链组新增「SDK 单点锁」：对五份构建脚本 grep `27\.1|\.ios-sdk`，命中即红。负对照实证：旧版 smoke_ios.sh 文本必命中（锁会红）、改后全脚本零命中（锁过）。
- `docs/WORKFLOW.md` §2.3：改单份口径并登记本锁。

## 验证与删除（收口回填，2026-11-29）

- **tree 27.2 tbd 补丁**：按 release_0.9.74 附注二配方补 UIKitCore.tbd traitOverrides 6 符号，补后 md5 `e21b4e165f70834417f16b868ad7fbfe`（与本机补后文件逐字节一致）；原稿备份在 tree `~/ios-native/tmp/UIKitCore.tbd.orig-0974`（md5 `7b271f622421fb88020cf9dc65ef6e22`）。
- **全量 smoke**：机位 tree（克隆 checkout af9fb97，分支 relsdk272），结果 **ALL GREEN**（退出码 0；verify_ios ALL PASS，含 [65]–[95] 与新增 [2] SDK 单点锁；2/4 FFI 重建即以 27.2 sysroot 实跑通过）。
  - 首跑曾红于 1/4：`moment-storage` 的 `bomb_package_imports_via_staging` 报 `StorageFull (code 28)`——环境因非代码因：tree /data 当时仅余约 1.0–1.2G，该测需在 `target/test-storage-bomb` 下展开 ≥1GiB 暂存 + 落库，峰值逾 2G；失败跑留下 813M 残渣（成功跑自清、失败跑不自清，属该测既有形态）。清残渣 + 可再生缓存（`~/.cache` 486M、swift-cache 291M）后可用回到 2.6G，单测复跑绿（17.2s、跑后自清），全量复跑遂全绿。本笔（脚本/文档）与该红无涉（不触 Rust 代码，本机同版 cargo test 亦全绿）。
  - 运维注记：tree /data 长期紧（删后仍 85%），该炸弹测试在 tree 上需 ≳2.5G 可用余量才稳；再红先查 df 与 `target/test-storage-bomb` 残渣。
- **27.1 删除清单**（冒烟全绿后执行，删后 find 全盘扫零残留）：
  - tree（4 处）：`~/.ios-sdk/iPhoneOS27.1.sdk`、`~/ios-native/iPhoneOS27.1.sdk`（两处皆符号链接 → `tc/sdks-local` 实副本）、`~/tc/sdks/iPhoneOS27.1.sdk`（401M）、`~/tc/sdks-local/iPhoneOS27.1.sdk`（400M）。/data 可用 2.4G → 3.2G。
  - 本机（2 处）：`~/.ios-sdk/iPhoneOS27.1.sdk`、`~/ios-native/iPhoneOS27.1.sdk`（各 382M，零引用已于普查确认）。
- **推送**：af9fb97 + 本收口笔经 PAT 推送，ls-remote 与本地 HEAD 对账一致（收口时记）。
