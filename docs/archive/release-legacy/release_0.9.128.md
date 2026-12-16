# 0.9.128 出包账（2026-12-08）

> 状态：证据层历史记录（release 报告）· 适用端 iOS · 最近核对 2026-12-08

本机环境出包（用户 2026-12-08 指示先用本机，不等 tree）：
0.9.128 build 156，ipa 14M，Bridge 测试面符号缺席已核。

内容：双端重构全波次（FFI 90、搜索/附件/wiki/任务/天气/
导出 core 单源）、附件界与去重保序、诊断浮点去除改 toast、
Bridge 测试面隔离、PDF 自绘全链路、I1 编辑会话单源。

真编译抓修：PDF 链接注释 API 改 setURL、linkCount 跨文件
扩展可见性；出包链系统 llvm 依赖改 home 持久层
（Swift 工具链 clang/ld64.lld/llvm-ar），doctor 17/17。

未验：装机判读（PDF 呈现、below-mid 体感、toast、搜索
命中、超大附件拒绝）。
