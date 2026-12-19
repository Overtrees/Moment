# 1.0.1 出包账（2026-12-10）

> 状态：证据层历史记录（release 报告）· 适用端 iOS · 最近核对 2026-12-10
> 结论状态：历史证据

修复批 1.0.1 build 163。内容：1.0.0 全部 +
表格回车丢格根治（.md-src pre-wrap 保空格，
云端浏览器生产域实测发现）+ 代码语言 chip
压字修复（spread/导出壳尾距）+ verify_docs
两红修复（DOCS 索引重生成、斜杠表格报告
状态标注）+ verify_live 探针债九支改锁行为
（demo_mix 种子追加计数、md-hit 夹具集、
bold strong 形态）+ probe_bridge_input B-8
就绪门（探针量法漂移定因，非产品回归）。

验证分档：verify_docs 全绿、九支探针逐支
实跑全绿、B-8 对归档 dist 两轮 ALL PASS；
CI/部署/verify_live 整档结论见部署账补记。
真机终判归用户。覆盖安装，不要删旧 App。

## 部署账补记（2026-12-10）

CI：606310a9 run 48361640790 failure
（verify ios static 六红，断言未随合流
机制改判，定因修复见
fix_ci_red_101_20261210.md）；修复后
1d38511f run 48363856672 success；
括号补正笔 CI 结论随终局推送复核。

Web：部署戳 ee3bac5d1c（wasm
4,634,786 B，deployment 48fe9851），
归档 ~/workspace/moment-releases/
ee3bac5d1c 无 key，staging 天气双 key
注入核值过、用后销毁；verify_rustweb
ALL PASS；verify_live deploy 整档
35/35、字节 ok=25 bad=0、天气双 key
matches、末行 LIVE == ARCHIVE
ee3bac5d1c。

iOS：Moment-1.0.1.ipa 14,611,769 B，
build-app2 生产包（Bridge 测试面不
编入），FFI checksum parity 双门各
96 项一致，AppIntents 元数据硬门过
（3 actions/entity/query/2 shortcuts
入包），Info.plist 1.0.1/163，符号表
UITestScenario/ExportProbe 0。
覆盖安装，不要删旧 App；真机终判
归用户。
