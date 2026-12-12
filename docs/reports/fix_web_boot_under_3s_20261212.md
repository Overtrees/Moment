# Web 启动 3 秒内根治（2026-12-12）

> 状态：证据层历史记录 · 适用端 Web ·
> 最近核对 2026-12-12 · 基线 e1ab3102（main）·
> 分支 fix/web-boot-under-3s（未合 main）

已修复待合入部署；本机 Chromium/WebKit 量测，
fir 真机终判归用户（预期含开屏动效 3 秒内，品牌
驻留地板 1.5s 不缩短）。

用户实报：fir 浏览器 Web 启动 6 秒以上（含开屏），
预期 3 秒内（含开屏）。

## 分段量测（修复前，生产戳 dfa457bf2b 归档）

本机 dist/归档 + Chromium/WebKit，冷启空库/热启
存量（同 context 二启），可交互 = 搜索展开成功：

- Chromium：冷启可交互约 1.9–2.8s，热启约
  1.9–2.6s（本机负载口径，轮间方差大）；SPLASH
  pace dwell 约 1.51–1.62s（地板 1.5s 为主段），
  data 就绪约 t=1.1–1.7s。
- WebKit 冷启：splash show t=2523、data t=3027、
  可交互 4150ms——主 wasm（4.73MB）下载/编译到
  App 挂载约 2.5s 为最大段；热启 show t=855、
  data t=1216、可交互 2102ms。
- Chromium CPU 限速 4x（模拟手机算力）：冷启
  show t=2067、data t=2991、可交互 3438ms；热启
  show t=916、data t=2083、可交互 2548ms。
  show→data 尾段约 0.5s（本机）至 1.2s（限速）：
  Worker SAHPool install/开库/migration_status/
  load_all 全在 App 挂载后串行起跑——预热此前只
  并行编译 Worker wasm（2.30MB），install 与读库
  未并行。
- 导航段：SW 导航网络优先竞速上限 1000ms，慢链
  路每启白等近 1s 才回缓存 index。
- wasm 体积：主 4,732,982 B（gzip 1.65MB）、
  Worker 2,296,218 B；wasm-opt -Oz 已在位，
  -O3/-Os 对已优化产物无体积收益（实测
  4,741,578 / 4,716,770 B），不动档位。

真机 6s+ 构成推定（分档：量测段 + 链路推定）：
导航竞速约 1s + 主 wasm 编译约 2s + Worker 串行
尾段约 1s + 开屏地板/淡出与首渲染余段。地板与
编译段重叠、非全串行叠加。

## 修复

1. **Worker 预 init+预载**（worker.js + build.sh
   预热脚本）：spawn 后立即带存量池 id
   （localStorage moment_pool_v1，判据与主线程
   resolve_pool_id 存量分支同形：default 或合法
   指纹；无存量值不预 init）发 preinit，Worker
   解析期即 SAHPool install+开库，ready 后预载
   migration_status+load_all 缓存回复。主线程同
   pool 的 init/status/load_all 取缓存（init 原
   回复不丢 renormalize/renamed 字段，Diag 记
   `preinit hit` 行与 boot segments 对账）。缓存
   失效单点：任一写命令清 status/load_all 缓存，
   真值快照不吃陈旧。preinit occupied/unavailable
   原回复回首个 init（wait_ready 重试换新 Worker，
   不在本 Worker 重装）；协议抛错回源真跑。池选
   择语义零改动（同值同判据，不动选池/种子面）。
2. **导航竞速 1000→300ms**（sw.js NAV_TIMEOUT_MS）：
   快链路仍拿新 index，慢链路 300ms 回缓存本启、
   后台回源更新缓存下启生效，更新提示链不变。

## 验证

- 新 dist 量测：Chromium 热启 preinit hit 实证，
  可交互 1933/2311ms vs 旧戳同条件交替
  2083/2590ms（负载口径，只作方向证据）。
- probe_web_boot_budget 扩 ④⑤：存量热启含开屏
  可交互 2614ms <3000 本机口径、preinit hit 记
  行、写后真值含新篇（缓存失效）、再启仍含；
  ①②③ 原断言同跑 ALL PASS。
- 未验：fir 真机冷/热启计时与 Diag boot
  segments/pace 段账（终判归用户）；WebKit 无头
  OPFS 不可用走 IDB 降级，非预载面；生产域端到
  端归合入部署后。

## 登记（并行数据线面，本线未动）

量测中空库种子每启走 seed path（both backends
empty，种子写回未读回，旧戳同现、非本线回归），
与 fir 正常模式只显 2 篇同属选池/落盘面，归并
行数据线定因；本线未动选池/种子追加语义。
