# 插件死循环进程隔离预研

插件脚本死循环的隔离路线预研与裁定登记；宿主 API 分期口径见 [HOST-API-UPGRADE.md](HOST-API-UPGRADE.md)。

> 文档索引：[DOCS.md](DOCS.md)

**本文目录**

- [1 裁定](#1-裁定)
- [2 现行面](#2-现行面)
- [3 路线一：WKWebView 宿主](#3-路线一wkwebview-宿主)
- [4 路线二：App Extension 独立进程](#4-路线二app-extension-独立进程)
- [5 对照](#5-对照)
- [6 未证项与远期触发条件](#6-未证项与远期触发条件)

## 1 裁定

2026-12-27 裁定：进程隔离真机小包未批准，登记远期，不进当前分期。短期收口为超时即持久停用该插件、用户手动再启用（见宿主 API 升级方案一期第 4 项）。远期启动任一路线前，须先完成第 6 节对应未证项的真机验证并另行批准。

## 2 现行面

iOS 宿主在主进程 JavaScriptCore 内运行插件，utility 队列单并发闸、5 秒 watchdog、deadline 门、200 次调用配额、256KB 回包上限。注入面为 `moment.call/log/confirm/capabilities/ui`，其中 `confirm` 同步阻塞等用户，迁移时与 `call` 同格处理。JavaScriptCore 无公开中断 API：纯计算死循环线程无法强杀，deadline 门只拒后续调用，单并发闸被占至线程退出或 App 重启。Web 端插件跑在 Worker 内，可 `terminate()` 强杀，无此问题。

## 3 路线一：WKWebView 宿主

结论：买到宿主存活与可换新实例，买不到强杀回收 CPU。

- 脚本跑独立 WebContent 进程，死循环只钉死该进程，宿主主线程与界面存活，watchdog 与超时横幅可靠触发。
- 公开 API 无 terminate；reload、stopLoading、丢弃实例都不保证回收 CPU，进程可保持无响应残留。`didTerminate` 是事后通知，无证据纯 CPU 死循环会触发。
- 同步语义保全只有 `prompt()` 同步桥一条现实通道（脚本同步阻塞、宿主 delegate 回 JSON 字符串）；风险为字符串-only、256KB 往返未证、离屏 WebView delegate 触发未证、无官方背书。改异步 API 干净但属破坏性变更，存量插件与双端同改。
- 量级：冷启到可执行约 0.4–0.6 秒（须预热池），空页 WebContent 约 15MiB，包体积增量近零；桥往返耗时须现代真机实测。
- 附带代价：插件进入完整 Web 平台（fetch、WebSocket、storage、DOM），须 CSP 与导航拦截封锁，攻击面大于现行裸 JavaScriptCore；进程共享不可控，须独立 non-persistent data store 并真机验证不连带 App 其他 Web 内容。

## 4 路线二：App Extension 独立进程

结论：技术正解存在（ExtensionFoundation Generic Extension，iOS 26+），生死门在签名与现行改包名口径，未做真机验证前不能作唯一路线立项。

- 传统扩展类型均不适配：containing app 无权主动拉起自己的扩展。Generic Extension 由主 App 自定扩展点、`AppExtensionProcess` 拉起、XPC 双向通信，Apple 示例场景正是把潜在危险代码放隔离进程运行；XPC 同步 reply 可保全 `moment.call` 同步语义，插件无感知。
- 强杀未证：`invalidate()` 文档口径矛盾，死循环忙线程是否真终止、多久终止，无证据。
- 内存上限 Apple 不公布，Generic Extension 无公开数据，须实测基线。
- 签名冲突：扩展 Bundle ID 须以主 ID 为前缀，扩展代码硬编码 host 主 ID；现行签名口径在重签时改主 ID，host 绑定与扩展点文件不随改，扩展发现即失败。解法只有构建期主 ID 直接用签名值（与现行包名口径冲突，须裁定）或实证重签工具行为。
- iOS 门槛 26+，现行部署目标更低：要么双轨（新系统隔离、旧系统 watchdog 兜底），要么抬部署目标，均须裁定。
- 对齐成本：授权判定留主 App 逐次复核、扩展按不可信对待；扩展被杀时「call 已执行、reply 未达」未知态须序号、幂等键与事务日志对账；诊断由主 App 写并补 killed 终局行；`confirm` 跨进程语义重定。

## 5 对照

| 面 | 路线一 WKWebView | 路线二 Generic Extension |
|---|---|---|
| 死循环宿主存活 | 主线程与界面全活 | 主进程全活 |
| CPU 强杀回收 | 无公开强杀，进程残留 | 未证，终止语义矛盾 |
| 同步语义 | `prompt()` 桥或改异步 | XPC 同步 reply 保全 |
| 插件改写法 | 桥方案无感知；异步方案全改 | 无感知 |
| 启动 | 冷启约 0.4–0.6 秒，须预热 | 冷拉起未实测 |
| 系统门槛 | 无新增 | iOS 26+，双轨或抬目标 |
| 签名与改包名 | 不受影响 | 与现行口径正面冲突，未证 |
| 攻击面 | 完整 Web 平台须封锁 | 扩展不可信、主 App 复核 |
| 成本量级 | 桥、预热池与封锁，约一周内 | 验证 1–2 人日；通过后生产化 1–2 周 |

## 6 未证项与远期触发条件

路线一未证：真机死循环后进程残留时长与连发累积、纯 CPU 是否触发 `didTerminate`、离屏 `prompt()` delegate 与 256KB 往返、独立 data store 进程不共享、现代真机往返与启动量测、跨源隔离与审核面。

路线二未证：现行证书与改名口径下 Generic Extension 包能否安装、扩展是否被剥、profile 类型、改名后扩展发现、`invalidate()` 强杀与重启拉起、内存上限与基线、冷拉起与同步 XPC 总耗时、包体积增量、模板 entitlement 要求。

远期触发条件：个人开发者证书与正式签名落地后，优先验证路线二生死项（安装、扩展发现、强杀、同步耗时、内存基线），任一判死则降级；路线一仅在验收标准定为「宿主存活且后续可用」时成立，验收若定为「CPU 必回收」则不达标。异步 API 可作长期退路并行评估，不作隔离前置。
