# Web 替换导入后种子篇复活根治 + iOS 模拟器 CI 连红定因（2026-12-12）

> 状态：证据层历史记录 · 适用端 Web / iOS CI ·
> 最近核对 2026-12-12 · 基线 4afd674b（main）·
> 分支 fix/web-seed-import-toast（未合 main）
> 结论状态：现行

## 症状与定因（probe_seed_placeholder）

生产戳 4c11c0c052 归档单跑确定性红。表面是导入
「已导入」toast 等待超时，实测 toast 正常出现；
真红点是其后 reload 等夹具篇标题进
`.swipe-wrapper` 超时。Diag 决策链：导入
`IMPORT ok memos=1` 后冷启 `seed mix append
changed=true` + `seed studio append changed=true`，
真值库变 3 篇（demo_mix/demo_studio/夹具篇），
夹具篇被顶进今日折叠组未渲染。

根因：`apply_import`（替换导入）对
`seed_demo_backfilled` 无条件盖戳（导入即收口、
换入的库恰为备份内容），但 mix/studio 二旗只在
换入空库时盖戳。旧备份无此二键、旗恒假，非空
旧备份替换导入后冷启被追加两篇种子——与 demo
旗口径不一致，属 seedmix 导入路回归。存量库
（非导入）追加路本身无误。

## 修复

`rust/apps/web/src/settings.rs` `apply_import`：
mix/studio 二旗与 demo 旗同为无条件盖戳，空库
特判退役。合并导入路原为现库/备份旗 OR，不动。
探针 `probe_seed_placeholder` 补行为断言：替换
导入 reload 后真值库只有夹具篇、mix/studio 标题
不在场（负对照即修复前归档：3 篇、整支超时）。

## 验证（分档）

- 修复前：生产戳 4c11c0c052 归档单跑红（本机
  Chromium，标题等待 15s 超时）；诊断版 Diag
  证种子追加 changed=true。
- 修复后：本地 dist（wasm 4,730,595 B）单跑
  ALL PASS（31 断言，含新行为断言）。
- 未验：整档 verify_live、生产域端到端、真机。

## iOS 模拟器 CI 连红定因

- 1d65801b（run 48806974210）：截图步编译失败，
  `MomentSimAuditPlain.swift:867` cannot find
  `activateSearch`（搜索键盘景迁 AuditPlain 跨
  文件不可见）。
- dbb45dd1（run 48810956511）：换景后仍编译
  失败，`MomentSimAuditPlain.swift:884-886`
  cannot find `library`/`nav`/`openLinkedMemo`
  ——滚动景 `openScrollScene` 被迁进
  `extension SimScene` 作用域，而三者是
  `ListView` 成员。尖端 4afd674b 只改 Web
  探针、路径过滤未触发 ios-simulator，故无 run
  未验、缺陷仍在。
- 9bc49131（run 48781871448）：截图步 exit 142
  超时（旧 bootstatus 180s 有界前），与上两轮
  编译错不同因，已被后续有界改动覆盖。

修复：`openScrollScene` 移出 `extension
SimScene`、归 `extension ListView`（同文件内
移位，体量不变）。推送本分支即触发
ios-simulator（fix/** + ios 路径），以该 run
终判为准，未跑前不记 CI 绿。
