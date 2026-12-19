# 1.1.6 出包账（2026-12-13）

> 状态：证据层历史记录（release 报告）· 适用端 iOS · 最近核对 2026-12-13
> 结论状态：历史证据

用户定版 1.1.6（build 175）。汇总：原子点按单识别器分流、光标手感六项（组字底探/点按进空段重建/affinity/点按刷 typing/typing 字体单源/followCaret 双向）、横屏编辑首行顶距随页眉坞高、导出 MD 样式 parity、首行骨架升格混排。

门禁：verify_ios_static 全绿；横屏矩阵 run 48987380363 success。量测债：caret-feel 四态真点量测未取得（景内真点后 App 退出，二分排除签名/刷 typing/followCaret，剩余嫌疑与景自身问题待查），不冒充已验。真机终判归用户，覆盖勿删旧 App。

CI 账补记（2026-12-13 纠正披露缺口）：出包时 iOS 模拟器 CI 在 main 为红——cb647333 run 48999938224 failure，挂「模拟器启动+多场景截图」步；交付消息只报量测债、漏报 CI 红。定因（日志实证）：runner 冷 daemon，bootstatus 60s 超时后强行 install（124s）、TCC 预授 Operation not permitted、core-home launch 30s alarm 142 整步退出；非 caret 量测景（push 核心景不跑该景）、非产品代码证据。根治：launch_app 60s+terminate 后重试一次（audit/core/matrix 同源），verify_gate_hygiene 冷 daemon 不变量锁（含负对照）。注：首版 boot_ready 等满硬门被 run 49035717048 证伪——bootstatus -b 在此 runner 恒 alarm 142（成功轮 48988512161 亦然），已撤硬门、install 本身即预热。重跑结果见后续提交账。
重跑终账：main 6407dd0c workflow_dispatch run 49037079874 **success**（严格 27.2，核心景全过），iOS CI 绿证恢复；量测债与真机终判未报仍如前，分开记。
