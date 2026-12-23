# 贡献指南（CONTRIBUTING.md）

感谢关注「此刻」（Moment）。本仓是 iOS 原生端与 Web 端双端笔记应用，产品口径与工程规范以仓内文档为准，本文只指路、不立规。

> 文档索引：[docs/DOCS.md](./docs/DOCS.md)

**本文目录**

- [一、先读什么](#一先读什么)
- [二、报问题](#二报问题)
- [三、提改动](#三提改动)
- [四、安全问题](#四安全问题)

## 一、先读什么

- 按任务场景查只读清单：[docs/DOCS.md](./docs/DOCS.md) 场景路由。
- 自造词释义：[docs/GLOSSARY.md](./docs/GLOSSARY.md)。
- 产品现行口径：[docs/SPEC.md](./docs/SPEC.md)；裁定记录：[docs/DECISIONS.md](./docs/DECISIONS.md)。
- 使用问题先查 [使用说明](./docs/user/guide.md) 与 [故障自救](./docs/user/troubleshooting.md)。

## 二、报问题

- 用 Issue 模板提交，写清：端（iOS / Web）、版本（iOS 包号或 Web 生产戳）、设备与系统版本、复现步骤、期望与实际。
- 附诊断日志时先脱敏：不要贴笔记正文、账号、令牌或完整备份文件。
- 数据丢失类问题优先标注，并说明是否有 ZIP 备份。

## 三、提改动

- 改代码前通读消费方与联动方，修机制不打补丁；规范见 [CONTEXT.md](./CONTEXT.md) 红线与 [DEVELOPMENT.md](./DEVELOPMENT.md)。
- 单个 Swift 文件上限 1000 行；探针与断言锁行为、不锁实现细节。
- 提交信息一句话说清根治了什么；文档随改动同批更新，`bash scripts/verify_docs.sh` 全绿。
- PR 用模板填写：改动面、验证层级（探针/模拟器/云端/真机分别写清）、未验项逐项列明。

## 四、安全问题

安全漏洞不要开公开 Issue，按 [SECURITY.md](./SECURITY.md) 私下报告。
