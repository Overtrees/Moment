# Web 生产天气 key 注入恢复 — 重新部署（fix/web-weather-inject）

> 状态：证据层历史记录 · 最近核对 2026-12-06（2026-12-06 主干合并批补标注）

用户 2026-12-01 16:26 裁定：恢复天气 key 注入并重新部署。分支
`fix/web-weather-inject`（自 `fix/web-popup-safearea` 尖续开）。
内容基线 = 当前生产归档 `releases/7520986879`（含撤销 toast 安全区
修复），不回退任何已上线修复。key 不轮换、用现行值（用户
2026-11-29 已裁暂不换）。按第四节纪律：key 的值、长度、指纹不入
本文档与任何日志，只记结构性事实与来源通道名。

## 门一 · 注入正道（查实）

既定机制（0.9.81 发布记录 + 此后历次部署登记 + `开发规范.md`
第四节，口径一致）：

- 注入物：`window.__APP_CONFIG__` 单脚本块，双键并列——
  `QWEATHER_API_KEY`（和风主路）、`CAIYUN_API_KEY`（彩云兜底），
  与 `weather.rs` 运行时读取字段逐名一致。
- 注入点：部署 staging 副本的 `index.html`，`<head>` 内、应用
  模块脚本之前。仓库与归档一律保持无 key 净版，staging 用后
  销毁（shred）。
- key 来源（部署侧既有通道，只在 shell/管道内流转）：
  和风 ← 本仓 git 历史 `src/app-config.js` 的
  `QWEATHER_API_KEY` 字段；彩云 ← 本仓 git 历史 blob 的
  `cyKey` 字段。本批提取后与历次部署登记的校验特征逐项吻合
  （特征值不落文档），通道无缺失。
- 上次漏注入定性：生产戳 `31d34a597a` 那次部署未走 staging
  注入步，其后安全区批按「与当前生产同口径」部署净版，遂无
  key 状态延续至本批。`verify_live` 只比 sw 戳与 wasm md5，
  结构上抓不到漏注入——这是检查点缺口，门四已补。

## 门二 · 注入与部署

- staging = 归档 `releases/7520986879` 全量副本（仓外临时
  目录），注入后结构核验：`__APP_CONFIG__` 恰 1 处、双键字段
  名与值校验特征全合；staging 与归档 `diff -rq` 仅 index.html
  一文件不同，且该文件剥除注入块后与归档逐字节一致（注入是
  唯一差异）。staging 部署后已 shred 销毁。
- 部署：`deploy_api.py <staging> canopies-moment` →
  **DEPLOYED，deployment `e5b8c326`，env production**；上传
  账：29 文件中仅 1 个需上传（即注入后的 index.html），其余
  28 个哈希已在——部署内容与现行生产除注入外逐字节同源，
  本身即防回退旁证。
- 线上核验：`verify_live.py 7520986879` 输出 **LIVE ==
  ARCHIVE**（sw VERSION 与 wasm md5 逐字一致）；实读线上
  index.html：`__APP_CONFIG__` ×1、双键在位且校验特征与注入
  值一致；线上 index 剥除注入块后与归档逐字节一致，撤销
  toast 安全区修复（`mnSwupdIn` 12px 关键帧）在位、无回退。
- 生产戳不变（仍 `7520986879`——注入只动 index.html，不动
  sw/wasm），CONTEXT.md 地址节已续记本批 deployment。

## 门三 · 天气实证（Simular Box，全量 Chrome）

生产域 `https://canopies-moment.pages.dev`，全新上下文 +
上海坐标地理 mock + box 本机代理：

- **主路实活（proven）**：和风双接口均 200
  （`/v7/weather/now`、`/geo/v2/city/lookup`）；列表新建卡
  天气行真实渲染「21° 上海黄浦 晴」；Diag 落
  `WEATHER fetched provider=qweather 21° 上海黄浦 晴`，
  无 `WEATHER no api key injected` 行。页面内
  `window.__APP_CONFIG__` 在位。
- **备路链实证（链路 proven / 出数 provider 侧未证）**：拦断
  和风域名复跑，Diag 依次落 `WEATHER qweather now failed` →
  `WEATHER caiyun fallback failed` →
  `WEATHER provider=fail (qweather + caiyun)`——彩云兜底链
  按设计触发并携注入 key 发起，失败在 provider 侧（与此前
  登记的彩云免费额度耗尽一致），非注入问题。主路正常时备路
  不触发，为设计内行为。

## 门四 · 沉淀收官

- `开发规范.md` 第四节天气注入纪律条内补核验判据：部署后
  必须实读线上 index 核 `__APP_CONFIG__` 恰 1 处（只核结构
  与键名、不落值），缺失即部署未完成、须补注入重部署——把
  「必须注入」从纪律文本升级为可核验的完成判据，补的正是
  本次漏检的结构性缺口（verify_live 抓不到）。
- `CONTEXT.md` 一行版部署条同步该核验点；地址节生产戳续记
  本批（戳不变、deployment `e5b8c326`）。
- 本报告 + 上述两文档随分支提交推送。

## 终判留格

机制面全证（注入结构、线上逐字节对账、主路真实出数、备路链
触发）。留真机一格：用户 iPhone 上打开 Web 版，天气行出数即
终判（box Chromium 口径已实活，真机定位口径与 box 地理 mock
不同源）。
