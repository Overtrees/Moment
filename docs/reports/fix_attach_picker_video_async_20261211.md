# 附件选择/视频异步落地（2026-12-11）


状态：证据 · 已合入 main；真机终判未报。
分支 fix/ios-attach-picker-video-async，基线 9bc49131。
> 结论状态：现行

## 1 DocumentPicker 桥
- 新增 DocumentPicker（UIViewControllerRepresentable，UIDocumentPickerViewController asCopy、allowsMultipleSelection），整替编辑页附件与设置备份导入两处 .fileImporter，仓内零残留（ATT-1 锁）。
- 编辑页多选逐个入异步管线；dialog 退场 0.4s 后呈现杜绝竞态；备份导入单选 zip 接既有 stageImportAsync。
- Diag：ATTACH picker present/pick count=/cancel。

## 2 视频占位+异步
- PhotoPicker 视频通道改 URL：loadFileRepresentation 回调内拷贝自有临时文件，不再 Data(contentsOf:) 整读。
- EditorModel.pendingImports 占位队列（不落盘）：选中即占位面（封面/比例/进度/文件名体积/取消，失败重试/移除），封面抽帧+流式入店全后台（storeAttachmentFileBackground 只跑 FFI，名字登记回主线程），完成原位换 video/attachment 块；取消/切篇守卫。
- Diag：ATTACH import start/done ms=/failed/cancel/drop cross-memo。
- 新键 attach.import_failed 五语。

## 验证
- 静态锁 ATT-1..6 入 verify_ios.d。
- 模拟器/真机终判见合流回报（Files 多选圆标、真视频导入不冻结）。
