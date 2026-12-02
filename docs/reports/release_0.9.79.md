# 组版报告 0.9.79（build 106）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


2026-11-30 组版（急版）。基线 = 0.9.78 收口尖 `9a0e252`，worktree
Moment-release-0979 / 分支 release/0.9.79。本版为设置页急修专版：合流两线
——设置页点按无呈现急修（fix/settings-tap-dead）+ iOS 部署目标抬 17
（chore/ios-target-17）。**两线不可拆**：急修的直挂 item 形态为 iOS 17+
API，构建面 target 不抬则冒烟构建段必红（0.9.78 双形正是此冲突的临时
产物、本版整组退役）。

**Web 不动**：生产戳保持 `e332c6c04f`，本版无 Web 改动、无部署。

**明确不含**（均进行中、下一版）：撤销历史重构（refactor/undo-history-core）、
头像长按门禁、天气状况 i18n、Web 图片页缩放、搜索胶囊字形对齐
（fix/search-capsule-glyph-size 在本版 merge 步开始前未落码，机会合流
不成立、不等待）。

## 一、本版内容（逐线）

| # | 线 | 内容 | 断言 |
|---|---|---|---|
| 1 | fix/settings-tap-dead | 设置目的地注册回 SettingsView.body 直挂 `.navigationDestination(item:)` 单份表示（转发绑定，与桥线根治原形逐字同）；`SettingsDestinationModifier`（ViewModifier 间接层 + 体内 `#available` 条件双形，含 iOS 16 回退支）整组删除、grep 零残留；目标页构造仍收 `SettingsSubPage` 单点；七页本体/转场/route 写入点/`SET route` 打点逐一未动。定因：0.9.78 装机实报设置页几乎所有行点按无呈现——Diag 证 route 写入全落而无一呈现留存，缺陷专栖目的地注册经间接层 + 条件分支这一全 App 唯一形态（详见 fix_settings_tap_dead.md） | [136] ST136（新组：注册间接层全仓禁入/body 链单点 item 形/段内无可用性分支）、[126] BR126 改判（-1 直挂 + modifier 零残留 / -2 旧形零残留 / -3 构造点计数 2→1；-4/-5/-6 不动） |
| 2 | chore/ios-target-17 | 构建面部署目标 16.0 → 17.0 全量改指（8 文件：build-app2 ×6 / smoke / build-app / build-ipa ×4 / spike ×4 钉值，全仓 grep 零残留）；可用性分支退役 24 处（FontFactory trait 覆盖门、权限面双代 mic/EventKit/liveStatus、LiveOps 16.1/16.2 两组等，target 17 恒真）；设置面冻结段（modifier 本体与 BR126 旧锁）由线 1 落形整体消解（见二） | 部署目标锁（五脚本 16 钉值四形态零残留 + ios17.0 在位）、PC44-2/3 改判、B38-2 改判（判据均不弱化、注沿革） |

各线定因与负对照全账见各自报告：fix_settings_tap_dead.md、
chore_ios_target_17.md。

## 二、合流对账（逐项实测）

- **合流方式**：两线依次 `git merge --no-ff` 入 release/0.9.79（序 设置
  急修 → target-17），**零冲突**（两线文件交叠仅 verify_ios.sh 不同段，
  自动合入后逐段复核在位）。
- **BR126-2 口径对账（target-17 §五预案 vs 线 1 落形）**：预案终态 =
  「旧形零残留」（指纹三件：modifier 名全仓零、`get: { nav.route != nil }`
  全仓零、MomentSettings.swift 内 isPresented/`switch nav.route` 零）；
  合流终树实测三件指纹全零、直挂 item 形恰一处，与预案逐字一致，无残文
  冲突需裁。预案叮嘱的勿误扫两处正用（MomentDiagView.swift:446、
  MomentHome.swift:2119 的 isPresented 目的地）实测各恰一、在位未动。
- **组号**：新增 [136] ST136（线 1）与部署目标锁（线 2），无既有组号
  改判冲突、无需重编号；ALL PASS 汇总行已纳 [136]。
- **计数锁/棘轮**：app .swift 恒 **58 个**（两线均未增删文件）；棘轮
  CNT=406 / FLOOR=34 / PRES=1408 逐值同基线、未抬帽（线 2 部署目标锁
  首版曾使 PRES +2，已按棘轮纪律改派生普查形态收口、存量零增量）。
- **机会合流核查**：merge 步开始前 `fix/search-capsule-glyph-size`
  相对 9a0e252 为 0 笔（未落码）——按组版口径不等待，[138] 留下一版。

## 三、本机验证（合流终态）

- swiftc -parse：全 58 文件过（本机 Swift 6.4.2）。
- verify_ios.sh 双跑：**873 ✓ / 6 ✗** 两跑一致；6 红与 9a0e252 基线
  逐字同集（ipa/Assets.car/开屏 json×2/语言包/SG49-4 样本，皆产物缺失
  环境红，tree 构建后自清）；绿增量恰两行 = [136] ST136 + 部署目标锁
  （基线 871 → 873），两跑绿集唯一差异为版本行自身（0.9.78/105 →
  0.9.79/106，bump 自指）。
- 类型面终验在 tree 冒烟构建段（本版含 target 变更与 item 形 API 门，
  构建段为第一道关；见收口附注）。

## 四、装机后验收清单（§四格单）

1. **设置页呈现（本版主格）**：桥景 `settings_surface_roundtrip` **全 7
   步**复跑全过（步 4 桥腿回根为线 1 与桥线共同收口点）；同窗 Diag 对读
   `SET route ->bridge` → `SET route ->(root)` 迁移序完整。
2. **手指逐行真点（场景不可代）**：设置根页逐行点入七页（备份/诊断/桥/
   权限/天气/语言/手势）各进各回一次，Diag 应见每腿 `->x` 与回根
   `(root)` 成对、无连写无呈现窗（0.9.78 的 1 秒 4 连 route 形态不得
   复现）。若再现无呈现，按 fix_settings_tap_dead.md §五三分口径续查。
3. **target-17 等价面抽查**（可用性退役皆 target 17 恒真支，行为应逐值
   不变）：权限页麦克风/日历/提醒行读数与请求路径、桥页 Live Activity
   状态行、字体面（FontFactory trait 覆盖）在 iOS 17+ 设备各过一眼；
   **最低系统升至 iOS 17**——iOS 16 设备自本版起不可装，属用户裁定
   （2026-11-30），非缺陷。
4. **0.9.78 §四结转项**（三指撤销重构未入本版、三指实滑对账、胶囊两
   格、权限页四景、图片 disk hit 判读、审计 §五复验 8 条等）继续结转，
   不在本版口径内冒充已验。

## 收口附注

- **tree 冒烟**：bundle 通道同步（基点取 tree 实存尖 9fb6bd9——0.9.78
  收口附注笔未同步 tree、克隆停在冒烟尖，属既往形态，本版 delta bundle
  据此为基，md5 对账一致；/data 余 6.5G、未触发清理），`smoke_ios.sh`
  全量 **ALL GREEN**（cargo test → FFI 重建 → ipa 构建 → verify 组
  [65]–[136] ALL PASS）。构建段一次过——target 17.0 与直挂 item 形
  API 门自洽，无组版构建门修复笔（对照 0.9.78 两笔）。
- **ipa 账**：`~/workspace/your_files/Moment-0.9.79.ipa`，12,581,255 B，
  md5 `16d40f4ca8ed311445d4a82788b26af2`（与 tree 原文件逐值一致），
  无 PlugIns。
- **机会合流两线均留下一版（0.9.80）**：胶囊字形对齐
  （fix/search-capsule-glyph-size，[138] CP138）与撤销历史重构
  （refactor/undo-history-core，[137]）均在本版 tree 冒烟开跑**之后**
  才回报落码，按组版口径不回炉；§四格单相应两格（胶囊两格、
  undo_redo_roundtrip 全 8 步 + 三指实滑对账）随 0.9.80 列入，本版
  §四第 4 条结转口径不变。
- **Web 腿**：不动，生产戳保持 `e332c6c04f`。
- **推送尖**：见本笔提交后的 main 尖（ls-remote 核远端 == 本地尖为
  准）；CI 结果以 github-mail-watch 邮件为准、本报告不冒充已验。
