# 1.1.3 出包账（2026-12-12）

> 状态：证据层历史记录（release 报告）· 适用端 iOS · 最近核对 2026-12-12
> 结论状态：历史证据

1.1.2/173 后汇总（build 174，用户 2026-12-12 定版 1.1.3）：

- 斜杠插入同行原子整行接管根治：组字查询选单段内
  有他文走原子混排不整行替换（Web 分流、iOS 套用前
  清 marked 查询），空段维持块级本体；真斜杠序列
  plain/marked 双轮模拟器验证。
- 胶囊块首次插入盖上行根治：有面段游程首段有上行
  时顶距补账落 textContainerInset，首插/预览/二次
  三态量测。
- 种子同行块点不进编辑根治：原子点按改 layout
  characterIndex 主命中、面帧兜底。
- 键盘胶囊图标：Aa 大小替斜杠菜单字形（仅 iOS）。
- 回车第二行光标顶上行/输入抖动根治：空段光标顶
  对齐首字光标顶（差 0.3pt），聚焦空段不钳行高，
  光标高原生 36pt。

门禁：cargo/verify_docs/verify_rustweb/verify_ios_static
全绿；严格 27.2 模拟器 audit-md-slashseq dispatch
run 48966400231 success，main CI 双绿（sim 首轮
runner 冷 daemon 落定超时、重跑 attempt2 success）；
Web 新戳 c5a20a2fdf 部署，verify_live 字节全等、
整档 34/35（slash_enter_webkit pageerror 为 ipapi
外网 CORS 抖动，断言全过、单跑复绿）。真机终判归
用户，覆盖勿删旧 App。
