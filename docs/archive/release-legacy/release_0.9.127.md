# 0.9.127 发布报告（iOS build 155 + MD 预览 P1/P2/P3 十项）

> 状态：证据层历史记录（发布账）· 适用端 双端 · 最近核对 2026-12-07

## 一、本版范围

版本 0.9.126 / build 153 → 0.9.127 / build 155。本版为编辑页 MD 排查
（2026-12-07）的整改批次：P1/P2 四项对齐（上一版工作树内已完成、未
单独发版）+ P3 四项边界根治。改动主体在 `crates/core`（双端共源），
Web 与原生只在渲染/接线侧各接单点。

明细见：

- `fix_md_parity_p1p2_20261207.md`（P1-1 脚注双向、P1-2 代码块横滚、
  P2-3 链接协议白名单复用 core 单源、P2-4 斜杠表双端统一）
- `fix_md_parity_p3_20261207.md`（P3-1 行末 `\` 硬换行、P3-2 价格式
  误判、P3-3 Callout 标题入语言包、P3-4 `==` flanking）

## 二、处置

- **版本三处对账**：`MomentSettings.swift` 展示串 0.9.127、
  `build-app2.d/10-tail.sh` 的 `CFBundleShortVersionString` 0.9.127 与
  `CFBundleVersion` 155，与包内实测一致。
- **FFI 面**：新增 `safe_http_url` 导出（P2-3），bindgen 0.28.3 重生
  三件回拷、契约 checksum `60498` 入表（导出面 33 项）。
- **语言包**：新增 `md.callout.{15 类}`（五语 591 → 606）。
- **门禁**：`verify_ios.sh` 补统一收口（此前 [11] 段的红被尾部 `exit 0`
  掩盖，输出与退出码不一致）；RD253-8 新增双端斜杠表契约断言。

## 三、验证账

- iOS 出包：adhoc arm64 `Moment-stage2.ipa` → 交付名 `Moment-0.9.127.ipa`，
  15,349,114 B，md5 `bb05064d4692a414259f96775050cb9c`；包内
  `CFBundleShortVersionString` 0.9.127、`CFBundleVersion` 155，与源码
  展示串三处一致。装机需重签。
- 单测：`cargo test --workspace` 26 组全绿。
- Web 门禁：`verify_rustweb.sh` ALL PASS（0 红）；部署后生产域 `probe_p3` 5/5 全过。
- iOS 门禁：`verify_ios.sh` 全绿（产物语言包一项随本包重建转绿）。
- i18n 深检：606 键零僵尸、同值 117 对全登记（新增 D8 前缀族认领）。
- Web 探针（本机 headless）：`probe_md_bistate` / `probe_md_todo_toggle`
  ALL PASS；`probe_slash_anchor` 38 绿 6 红，红集与
  `probe_drift_rootfix_20261206.md` 记载的既有红逐项一致（不属本版）。

## 四、部署与交叉引用

- **Web 已同批上线**：部署树 HEAD `9e90614`、生产戳 `f900a221d2`、
  deployment `b9863b4a`，verify_live LIVE == ARCHIVE，四项改动的线上
  实证 5/5 全过。部署账见 `deploy_web_p1p3_20261207.md`（前批
  `deploy_web_batch8_20261206.md`）。
- MD 预览现行口径见 `DESIGN.md` 编辑器节；排查原始矩阵为工作区交付件、
  未入仓。
