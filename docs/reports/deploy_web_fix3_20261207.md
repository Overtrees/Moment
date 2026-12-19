# Web 部署（2026-12-07）：真机三缺陷修复批 + CI 锁面纠错上线

> 状态：证据层历史记录（部署账）· 适用端 Web · 最近核对 2026-12-07
> 结论状态：历史证据

真机三缺陷修复批四笔合入 `main` 并部署上线。生产戳
**`f463ca52d2`**（前戳 `eaa624a2f2` 波次 1 批）。

## 1. 合入与构建账

- 合入：`8ee42c6` 回收页卡、`f653c51` 无痕横幅、
  `e478529` 回车链+AL-5 改判、`f206fac` CI 锁面纠错，
  fast-forward 入 `main` 并推送（`f206fac`）。
- 构建树 = `main` HEAD **f206fac**，`MOMENT_SQLITE=1` +
  release；dist 28 文件，主 wasm **4,425,502 B**，
  sw `VERSION = f463ca52d2`；归档
  `~/workspace/moment-releases/f463ca52d2/`。

## 2. 内容账

- 回车链三断点根治（组字复位单点、beforeinput 主路、
  斜杠保焦）+ AL-5 改判焦点转移提交 + 骨架尾随空格
  吞首字根治；Diag 只记 L1 决策链。账见
  `fix_md_enter_blur_commit_20261207.md`。
- 无痕横幅近实底+阴影、编辑页底部避让。账见
  `fix_ephemeral_banner_20261207.md`。
- 回收页概要卡裁定形态（容量行/分隔线/绿色 toggle/
  说明行，样式变量无内联）。账见
  `fix_recycle_card_20261207.md`。
- CI 纠错：波次 1 两笔 CI 红为锁面未随 C1 改判的假红
  （斜杠定义腿改指 core、MG167 收窄段内），双负对照
  恰红恰绿；本地双门绿不等于 CI 绿，以 CI 为准。

## 3. 门禁与探针账

- verify_rustweb ALL PASS、verify_docs 全绿（675/675）、
  verify_ios_static STATIC ALL PASS 1053 ✓。
- 探针：blur_commit 33/33、banner 24/24、recycle_card
  22/22、below-mid 6/6、卡块护栏 18/18、斜杠 40 绿
  1 红（余 link 登记）、transitions 27/0、bistate 26、
  p0_fence 12/0；CDP 真组字三组全绿。

## 4. 部署与 verify_live

- staging 注入双 key（逐值一致未打印），deploy_api 直传
  production：28 文件、7 增量 / 21 已在位，deployment
  **74c9a544.canopies-moment.pages.dev**。
- 主域 sw 实读 `f463ca52d2`，index 去 config 逐字节
  一致，其余 26 文件 md5 全等。
- 三件生产域线上实测另行回报；真机键盘/组字私有行为
  归装机判读。
