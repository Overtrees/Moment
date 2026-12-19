# P-04 备份页常驻数据风险提示（2026-12-03）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

> 状态：已落地并部署（Web 生产戳 de2ff882ec）；原生面同批落码于
> fix/data-risk-note-native，随下个组版出包生效。

## 一、问题（audit_product_dimensions P-04）

「清浏览器站点数据 = 笔记全部丢失」这一警示此前只写在救援层
边界文案（index.html rescue boundary）里，只有应用无响应、救援
条出现时才可见；备份页（用户最可能采取备份动作的页面）无任何
常驻风险说明。原生备份页同样无等价常驻提示。

## 二、落码

### 文案（两键、五语、单一真源 rust/apps/web/lang/*.json）

Web 口径键 `backup.data_risk_note`（站点数据语境）：

- zh-CN：笔记只保存在此浏览器的站点数据中，清除站点数据将全部丢失且无法恢复。请定期导出备份，并把备份文件存到浏览器之外。
- zh-TW：筆記只保存在此瀏覽器的網站資料中，清除網站資料將全部遺失且無法復原。請定期匯出備份，並把備份檔案存到瀏覽器之外。
- en-US：Your notes live only in this browser's site data. Clearing site data will erase them all, with no way to recover them. Export a backup regularly and keep the file outside the browser.
- ja-JP：メモはこのブラウザのサイトデータ内にのみ保存されます。サイトデータを消去するとすべて失われ、復元できません。定期的にバックアップをエクスポートし、ファイルはブラウザの外に保管してください。
- ko-KR：메모는 이 브라우저의 사이트 데이터에만 저장됩니다. 사이트 데이터를 지우면 모두 삭제되어 복구할 수 없습니다. 정기적으로 백업을 내보내고 파일은 브라우저 밖에 보관하세요.

原生口径键 `backup.data_risk_note_app`（本机存储语境，删 App 即失）：

- zh-CN：笔记只保存在这台设备上，删除 App 将全部丢失且无法恢复。请定期导出备份，并把备份文件存到设备之外。
- zh-TW：筆記只保存在這台裝置上，刪除 App 將全部遺失且無法復原。請定期匯出備份，並把備份檔案存到裝置之外。
- en-US：Your notes live only on this device. Deleting the app will erase them all, with no way to recover them. Export a backup regularly and keep the file somewhere off this device.
- ja-JP：メモはこの端末内にのみ保存されます。Appを削除するとすべて失われ、復元できません。定期的にバックアップをエクスポートし、ファイルは端末の外に保管してください。
- ko-KR：메모는 이 기기에만 저장됩니다. 앱을 삭제하면 모두 사라져 복구할 수 없습니다. 정기적으로 백업을 내보내고 파일은 기기 밖에 보관하세요.

措辞口径：与既有 backup.* 文案同风格（陈述事实 + 建议动作、
无内部术语）；「站点数据 / 删除 App」为两端各自的真实丢失路径，
不共用一键（防文案与平台事实不符）。

### Web（fix/web-data-risk-notice 61eac443 → 合入生产分支 ae7b2acb）

- `rust/apps/web/src/settings.rs`：BackupView 导出/导入卡下方、
  icloud_note 之前加常驻行 `div.backup-note.warn`。
- `rust/apps/web/styles/panels.css`：新增 `.backup-note.warn`
  变体，只换文字色为既有令牌 `--color-warning`（与超期横幅同
  警示色），不另起卡面形态、不写内联样式。
- 生产分支 iOS 树（旧结构 MomentSettings.swift）同位补原生行，
  保该分支深检僵尸键门不红。

### 原生（fix/data-risk-note-native 9e403b94，off main）

- `MomentSettingsBackup.swift`：icloud_note 之前同位补一行，
  版式与 Web .backup-note 对齐（13px/行距 7/横距 4/顶距 10），
  色走 T.warning。
- Web 侧 settings.rs/panels.css 同改动随落本分支（单一真源仓内
  两分支同形，main 深检要求 Web 键在本分支有引用面）。
- 文件 613 行，SZ216 内。

## 三、断言账

- `scripts/i18n_deep_check.py`：双分支均 exit 0（533/532 键零
  僵尸、占位符齐平；两新键各有真实消费面）。
- Web `scripts/verify_rustweb.sh` 新增 **§56**：渲染点在位
  （backup-note warn + 键引用）/ 样式变体走 --color-warning /
  两键五语齐备非空 / 原生消费面字面引用。负对照：删 en-US
  的 app 键 → §56 恰红点名。
- 原生 `verify_ios.sh` 在 S4/S5 备份段后加 **P-04 锁**：
  BackupView 段内 `Lang.t("backup.data_risk_note_app")` 在位 +
  两键五包齐备非空；本机以同法拼合读面实跑通过（全量 verify
  随组版面复跑）。
- tree 定向探针 probe_p04（临时探针、跑后已删）：备份页中文
  文案在位且居 icloud 说明之前、计算色 rgb(255,149,0) =
  --color-warning 落值、切 en-US 后文案跟随、reload 后常驻，
  五项全 PASS。

## 四、部署账（Web）

- tree 以生产分支 ae7b2acb 构建（生产口径 MOMENT_SQLITE=1，
  dist 7.2M、wasm 4,390,826 B），`verify_rustweb.sh` 全量
  **ALL PASS**（含 §56）。
- dist 分片回传本机 md5 逐字一致（9e3c903059ee…），归档新戳
  **de2ff882ec**（wasm md5 de2ff882ecfee650…）。
- staging 注入线上现行 index 的 __APP_CONFIG__ 块（127 B、
  计数恰 1、落位与线上逐字同形）后 deploy_api 部署：
  deployment bf52d0d6.canopies-moment.pages.dev、env=production。
- `verify_live` 主域 + 部署子域双 **LIVE == ARCHIVE**；线上
  lang 三包实读两键在位；线上 index __APP_CONFIG__ 计数 1。

## 五、四维交代

- 实时性：纯静态文案随包发布，无运行时状态面。
- 准确性：文案与两端真实存储事实逐端核对（Web 站点数据 /
  原生本机沙盒），不共用、不夸大（未承诺云端副本存在）。
- 完整性：五语两键全齐、双端同位落点，救援层原文案保留不删
  （故障面与常驻面双通道）。
- 可靠性：§56 / P-04 锁 + 深检三面守恒，删键或摘渲染点即红。
