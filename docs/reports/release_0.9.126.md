# 0.9.126 发布报告（iOS build 153 + 导出 MIME 嗅探 + 消费方套马收口）

> 状态：证据层历史记录（发布账）· 适用端 双端 · 最近核对 2026-12-06

## 一、本版范围

版本 0.9.125 / build 152 → 0.9.126 / build 153。本版新账限于组版后、尚未推上 `origin/main` 的这几笔：iOS 版本迭代、导出 HTML/PDF 图 blob 的 MIME 嗅探补洞，以及三条消费方套马收口。已在 `ea7639eb`（0.9.125 线上主干）落地的 Web 待办翻勾、分割线、块级公式、导出圆勾选、落点与光标等，不在本版重复记为新内容。

## 二、处置

- **iOS 版本迭代**：`MomentSettings.swift` 展示串与 `build-app2.d/10-tail.sh` 的 `CFBundleShortVersionString` / `CFBundleVersion` 同步为 0.9.126 / 153。产品交互相对 0.9.125 无新改动。
- **导出 MIME 嗅探**：HTML/PDF 内嵌图（及音视频）对无类型 Blob 经 fetch 后的 MIME 补认 `text/plain`。旧条件只处理空类型与 `octet-stream`，部分环境把无类型 Blob 报成 `text/plain`，漏嗅探会写出 `data:text/plain;base64`（PNG 头仍在，消费方断言要 `data:image/`）。Markdown 导出走 manifest 类型，不受影响。
- **消费方套马收口**（只改探针，不改产品逻辑）：
  - 斜杠代码块两行：Enter 会拆成两段、斜杠只包第一行，改为 Shift+Enter 软换行同进一段再提交。
  - 设置页语言行：外观组语言行是 `.list-item`（非旧 `.set-row`），选择器改准；切回中文的同步求值同时认两种类名。
  - 块编辑方向键 / callout：游程宿主下 `activeElement` 是 run-host（无 `data-bid`），跨块方向键实际已通，旧断言读错焦点节点；callout 失焦不提交符合既有 AL-5，断言改认仍留编辑态。
  - 诊断页：去掉对已退役「复制全部 / 刷新 / 清空」与 `.diag-actions` 的依赖，改对当前日志卡与日志视窗页「导出」。

## 三、验证账

- iOS 出包：adhoc arm64 `Moment-ios.ipa`，15,115,651 B，md5 `3168f24ee32bc0f207b2a1793d37c182`；包内 `CFBundleShortVersionString` 0.9.126、`CFBundleVersion` 153，与源码展示串一致。装机需重签。
- 导出 MIME：相关导出静态探针已过。斜杠代码 / 语言行 / 块编辑套马按上节改断言后探针全绿；诊断页套马对齐当前 UI。
- 文档门：本报告补入以满足现行版本须有对应发布报告；`docs/DOCS.md` §三随本文件由生成器入册。

## 四、部署与交叉引用

- Web 生产现行戳 `8af50a7820`（HEAD `a6ba3d1a`），部署账见 `deploy_web_batch8_20261206.md`。
- 双态 / 待办翻勾 / 导出圆勾选等已在 `ea7639eb` 线上主干落地的能力，口径见 `DESIGN.md` 编辑器节；本报告不重复记为 126 新交互。
- 可复用分诊与锁面收口：`docs/WORKFLOW.md` §8.13–8.14。
