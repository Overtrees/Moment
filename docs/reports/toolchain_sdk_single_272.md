# SDK 合并：构建脚本单点 iPhoneOS27.2（2026-11-29）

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

## 验证与删除（收口回填）

- tree 27.2 SDK 的 UIKitCore.tbd traitOverrides 6 符号补丁（release_0.9.74 附注二配方）：待记。
- 全量 smoke（机位/结果）：待记。
- 27.1 删除清单与 df 前后：待记。
