# 部署账：slash 菜单全项样式审计批 2026-12-08

> 状态：证据层历史记录（部署账）· 适用端 Web · 最近核对 2026-12-08
> 结论状态：历史证据

## 内容

- slash 全项 UI 量测根治 `c65c98bb`（合入 `f3e6acd3`）：
  标题/引用正文不可见、公式续行破对、列表种子选中、
  分隔线对比度；新探针 probe_slash_ui_styles 入册。
- 同批含 iOS 光标双条/文本下移根治合入与 release
  报告命名合规（`2dac83ec`），Web 产物只受 slash 批影响。

## 验证

- 构建：touch 改动源码防旧缓存，wasm 4,492,138 B，
  生产戳 **7afd4704cd**（deployment bddc96a6）。
- staging 天气双 key 注入核值通过（不打印、不入仓）；
  deploy_api.py 部署 canopies-moment production，
  sw 实读新戳（首查为传播延迟，复查已切换）。
- verify_live deploy 档首跑 32/34：probe_idb_split、
  probe_dualwatch 负载时序红，单跑复跑双绿；
  整档复跑 **34/34 全绿、LIVE == ARCHIVE 7afd4704cd、
  files ok=25 bad=0、零登记红**。
- CI：2dac83ec 红于 iOS 静态段（先行在案）；
  本账推送后以新 run 为准核。
