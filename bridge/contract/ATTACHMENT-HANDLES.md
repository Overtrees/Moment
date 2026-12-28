# 附件句柄契约（二期·线 D）

宿主 API 二期附件句柄面真源（分期口径见
`docs/HOST-API-UPGRADE.md` §4.4，对齐规格见
`WEB-HOST.md`）。276 Web 启用批已翻开：
Worker 注入 `moment.attachments`、面板钩子
接 Rust 真存储；282 iOS 注入批（线 K）翻
开：JSC 注入同形脚本面、注册表接 Library
真存储，`features.attachments` 双端认声明
∩宿主在位，不回假成功。

## 形态

脚本只见不透明句柄，字节不进脚本（分块
读为唯一例外，见下）：

```js
moment.attachments.open({noteId, attachmentId,
  purpose})        // -> {handle, name, mime,
                   //     bytes, expiresAt}
moment.attachments.stat(handle)
                   // -> {name, mime, bytes,
                   //     purpose, expiresAt}
moment.attachments.readChunk(handle,
  {offset, maxBytes})
                   // -> {dataB64, offset,
                   //     returnedBytes, nextOffset?}
moment.attachments.close(handle)  // -> {closed}
moment.attachments.beginWrite({noteId, name,
  mime, totalBytes})   // -> {uploadId, expiresAt}
moment.attachments.writeChunk(uploadId,
  {seq, dataB64})      // -> {receivedBytes}
moment.attachments.commitWrite(uploadId)
                   // -> {attachmentId, blockId}
moment.attachments.abortWrite(uploadId)
                   // -> {aborted}
```

- `handle`/`uploadId` 为宿主铸造的随机不透
  明串（`att_`/`upl_` 前缀 + 128 位随机），
  不编码 noteId/attachmentId/pluginId，脚本
  不得解析、不得跨运行复用。
- `purpose` ∈ `net`/`share`/`ai`/`read`：
  句柄铸造时绑 purpose，消费方 purpose 不
  符回 `attachment_purpose_mismatch`。
  net/share/ai 面消费句柄时由宿主内部解析
  （host-only `consume`，不注入脚本），字节
  直达目标面、不经脚本中转。
- `readChunk` 为确需字节时的分块路：单块
  上限 65536B（base64 后仍在回包上限内），
  `offset`/`nextOffset` 续读达全集，越界回
  `invalid_params`，超块回
  `attachment_chunk_too_large` 不截断冒充。

## 权限校验（声明 ∩ 授权 ∩ 目的）

每次 open/read/write 全核，不只铸造时核：

1. 功能开关：Web 已启用（模块
   `FEATURE_ENABLED=true`）；无钩子/未注入端
   一切入口先回
   `attachment_feature_disabled`，不查附件
   存在性（不作存在性探针）。
2. 声明：插件须声明附件面（manifest
   `attachments:true`，签名载荷 `att:1` 段
   绑定，段序 cfg 后 icon 前，索引同字段
   对账；声明不构成授权），未声明回
   `scope_denied`。
3. 授权：open/stat/readChunk/consume 须
   read 授权，beginWrite 须 write 授权，
   未授回 `scope_denied`。net/share/ai
   purpose 另须对应面授权（各面落地时核，
   本批 purpose 绑定先行）。
4. 属主：句柄绑 `pluginId` + `runId`；跨
   插件或跨运行使用回
   `attachment_handle_not_found`（不泄存在
   性，与 queue/events owner 口径同）。
5. 锁定篇：锁定笔记附件默认不可读——
   open/stat/readChunk/consume 一律回
   `note_locked`，不回 name/mime/bytes；
   open 后笔记被锁，下一次消费复核即拒并
   吊销句柄。写入锁定篇同拒 `note_locked`。

## 生命周期

- 句柄/上传会话 TTL 300 秒且不超本次运行：
  运行结束、插件停用/卸载/吊销时宿主
  `revokeAll(pluginId)` 全清；过期回
  `attachment_handle_expired` 并清除。
- 配额：单运行句柄上限 16、并发上传上限
  4、单附件上限 33554432B（32MiB），超限
  回 `attachment_too_large` /
  `plugin_quota_exceeded`。
- 写入原子性：begin/chunk/commit 三段，
  chunk 按 seq 连续到达（乱序/重 seq 回
  `invalid_params`），commit 时总字节与
  `totalBytes` 不符回
  `attachment_upload_incomplete` 且不落块；
  commit 成功才经宿主回调原子落附件块，
  abort/过期/吊销丢弃暂存不落块。

## 错误码（双端同名）

`attachment_feature_disabled`、`scope_denied`、
`note_locked`、`attachment_not_found`、
`attachment_handle_not_found`、
`attachment_handle_expired`、
`attachment_purpose_mismatch`、
`attachment_too_large`、
`attachment_chunk_too_large`、
`attachment_upload_not_found`、
`attachment_upload_incomplete`、
`invalid_params`、`plugin_quota_exceeded`。

## capabilities

`features.attachments` Web 认声明∩面板钩子、
iOS 认注入开关∩声明（缺一回 false 不缺键，
read/write 授权逐 op 判）；`limits` 加
`attachmentChunkBytes:65536`、
`attachmentMaxBytes:33554432`、
`attachmentHandleTtlMs:300000`、
`attachmentMaxHandles:16`、
`attachmentMaxUploads:4`，双端同值。

## 落码与验证层

- Web：`rust/apps/web/plugin-host/attachment-handles.js`
  独立模块（宿主回调注入 resolve/commit，
  字节留宿主侧）；host.js parsePackage/签名
  att 段/capabilities/dispatcher/Worker 注入、
  panel.js 注册表钩子（预取刷新锁定态）、
  connection.js 通道、plugin_host.rs 真存储
  （篇属主引用校验、锁定只回 locked、commit
  经入店漏斗原子落块）276 全接线，资产
  `plugin-attachment-handles.js` 懒加载。
- iOS：`MomentBridgeToolSets.swift` 内
  `BridgeAttachmentHandles` 同形状态机 +
  manifest attachments 声明/att 签名段/索引
  对账；282 注入批 `MomentBridgePlugin
  Attachments.swift` 接线（JSC
  `moment.attachments` 同形注入、声明∩配对
  read/write 分层、resolve 篇属主引用校验+
  锁定只回 locked、commit 经入店漏斗原子落
  image/attachment 块、在席编辑篇 memo_busy
  拒写、预授权默认拒、运行结束 revoke 全
  清）。`featureEnabled` 常量翻转与
  conformance 断言改判随 G2 合并（本批显式
  enabled:true 构造）。桥面媒体引用插入
  （editor_insert_block image/gallery/
  attachment 认已入店 fileId、在店+锁定独占
  校验）在 `MomentBridgeBodyTools.swift`。
- conformance：`bridge/contract/conformance.mjs`
  附件句柄节实跑 Web 模块向量（开关翻开/关
  负对照、不透明、跨属主、purpose、锁定、
  过期、分块重组、写入原子）+ Web 注入向量
  （声明/签名段序/capabilities/dispatcher/
  索引/接线）+ iOS 常量/错误码/声明静态
  对账。iOS 行为实跑待注入批景。
