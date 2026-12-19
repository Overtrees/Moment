# IPA 包体积压缩实施报告（2026-12-19）

状态：证据（已交付，保留三项已合入 main，撤项两项在案）。
> 结论状态：现行

审计出处：docs/reports/audit_ipa_size_20261219.md §五排序。用户 2026-12-19
10:55 批准落 #7/#2/#1/#4 四项，每项独立门禁证一比一，过不了单独撤下；
11:22 追加性能门禁，11:24 收紧为「热路径中位耗时超出测量噪声地变差即
撤项」；12:23 口径变更：验证以代码层+本地构建/测试/基准实测为主，景
断言登记、出包时一次跑消费方景。

## 结果总账

| 项 | 结论 | IPA 节省（实测） |
|---|---|---:|
| zip -9 | 落 | 11,138 B |
| MathJax 定制裁剪 | 落 | 6,493 B（deflate 面） |
| 图标源图量化（dark/tintable） | 落 | 70,126 B（car zip 面） |
| Rust opt-level="s" | 撤（性能门） | —（曾实测 551,982 B，放弃） |
| Swift -wmo（实验） | 撤（无体积收益） | —（实测 +762 B） |

保留三项整包：6,109,556 → 6,021,907 B，−87,649 B（−1.43%）。口径：190
包替换新 car/新 MathJax deflate 后 zip -9 重打包实测（Swift/Rust 源码与
190 全等，可执行文件同源）；tree 全管线构建（编译+链接+签名+打包）
通过，可执行 raw 9,685,521 B 与 190 同量级（tree car 编译口径不同，
car 归因以本地 accord 同 10-tail 调用为准）。

## 1. zip -9（落）

`build-app2.d/10-tail.sh` 打包命令 `zip -qr` → `zip -9 -qr`。
门禁：190 包以 -9 重打包，6,109,556 → 6,098,418 B（−11,138）；
两版解包逐文件字节全等（diff -r 无差异）。运行时零影响。

## 2. MathJax 定制裁剪（落）

盘点：生产 bundle 为 mathjax-full 3.2.2 AllPackages 全量。逐包判别
（31 个 TeX 包代表式对生产 bundle 实跑）：

- physics / setoptions / colorv2：被 AllPackages.js 的 require 拖入包
  但未激活——三者宏现行走 noundefined 红色字面路径（实测
  redText=true），属死重。
- configmacros：无用户 TeX 面（配置宏不经用户输入）。
- action：现行即抛错（liteAdaptor 无 addEventListener）；去除后变
  红色字面渲染，非一比一——保留（实测后撤回去除）。
- 其余包现行均可渲且在原生栅格子集内（enclose circle 出 ellipse、
  html href 出 <a>、color 蓝色 fill 为子集外既有形态），保留不动。

定制：`tools/build_mathjax_bundle.mjs` 显式导入保留包配置，去
configmacros 与三死重。产物 JS 1,819,747 → 1,793,200 B（−26,547），
deflate 615,354 → 608,852 B（−6,502）。

门禁：逐包探针哈希与全量包全等（diff 零差异）；语料
`tests/mathcorpus/run_corpus.sh` 111×2 全过（same-render=98
same-fail=10 changed=3 failures=0，与基线同账）。新锁 MJ189-5b
（定制包表在位、死重零残留、action/mhchem 在位）。
`refactor_math_jsc_svg.md:146` 的 AllPackages 锁定约束以「语料复跑
不劣化」为裁剪前提，本线满足。

Web 面：公式走 Rust MathML（core render_mathml），不消费此 JS 资产，
双端无同源面受影响。

性能：35 条公式语料 ×6 轮 ×8 组（tree 实跑）——全量包中位
282.1/270.4 ms，裁剪包 284.0/266.0 ms，输出字节全等（sink 同值），
持平（差值在噪声内）。

## 3. 图标源图量化（落，后撤销）

> 2026-12-19 线 AN：用户目视量化后噪点波浪纹更多，本项整项
> 撤销并改渐变去色带，账见 fix_icon_banding_20261219.md；
> zip-9 与 MathJax 两项保留。以下为当时实施账，保留备查。

legacy 母版生成脚本 `icon-src/gen_legacy_icon.py` 加量化步。现行门：
SSIM180 ≥ 0.99962 且 maxdiff ≤ 7（对预渲染基线）。

- any（蓝渐变）：四种量化器（MEDIANCUT 0.998973/44、MAXCOVERAGE
  0.997506/4、FASTOCTREE 0.992926/14、LIBIMAGEQUANT 0.999256/61）
  均不过门，不量化。
- dark：MAXCOVERAGE 过门（0.999650/7），123,530 → 51,460 B。
- tintable：MEDIANCUT 过门（0.999996/7），86,161 → 53,729 B。

car 重编（accord 同 10-tail 调用）：802,040 → 732,904 B（−69,136）。
moment.icon 图层栈 PNG 未动（icon-src/README 明规原样保真编译）。
差分证据图（旧/新/×16 差分三联）：`icon-diff-dark.png`、
`icon-diff-tintable.png`（your_files/ipaslim-20261219/）。

运行时零影响（图标为静态资产）。

## 4. Rust opt-level="s"（撤，性能门）

`rust/Cargo.toml` profile.ios 单变量加 opt-level="s" 后实测撤回。
热路径基准（opt3 与 opt-s 双构建交错 6 轮、每轮内 15 次取中位；
opt3 轮间噪声 ±1.3%）：

| 热路径 | opt3 中位 | opt-s 中位 | 差值 |
|---|---:|---:|---:|
| MD 解析 | 1.33 ms | 1.66 ms | +25% |
| 导出 HTML | 2.47 ms | 2.79 ms | +13% |
| 搜索 FTS | 12.6 ms | 14.2 ms | +13% |
| 搜索 LIKE | 7.13 ms | 8.03 ms | +13% |
| 导出 MD | 0.018 ms | 0.026 ms | +44%（微秒级） |

两组分布零重叠，超出噪声变差，按 11:24 裁定撤项（revert 提交在案）。
体积面曾实测：Rust .a text −288,083 B（dead-strip 前），含 opt-s 整
包 5,557,574 B（−551,982/−9.0%）——收益放弃，性能优先。
cargo test workspace 全绿（唯一红 stream_store_100mib 为 /tmp tmpfs
512M 满，TMPDIR 指工作区后通过，环境问题与改动无关）。

## 5. Swift -wmo 实验（撤，无体积收益）

单调用 WMO 编译可行，但整包实测无收益：可执行 raw +401,216 B
（__text +289,404 内联复制、__swift5_typeref +163,510，元数据省
约 40K 部分抵消），IPA zipΔ +762 B。WMO 曾致 AppIntents 六类型被
死消除（10-tail 断言拦下）。构建重构已全部回滚。撤项理由：体积
目的未达（审计估 −35–85KB，实测 +0.8KB）+ AppIntents 保留面风险。

## 6. 门禁账

- verify_ios 静态全量：本地跑 835+ ✓，两红均为环境面（SCALAR-1 为
  /tmp tmpfs 满、FFI parity 为本地 build 产物残缺）；tree 侧
  verify --ipa 复跑：SCALAR-1 与 FFI parity 均绿，唯一红为 tree
  accord 未打补丁的 car 形态（tree 环境既有面，本地 accord 同
  10-tail 调用产出正确合并 car 732,904 B，CI 管线用补丁版）。
- verify_rustweb：仅 dist 缺失类红（本 worktree 未建 Web dist）；
  Web 代码零改动，CI Web job 覆盖。
- 景断言登记（12:23 口径，出包时一次跑消费方景）：图标主屏同景
  （dark/tintable 量化后目视）、公式景（定制包表渲染目视）、冷启
  SMOKE（zip/car/mathjax 三项均不触启动路径，登记为出包常规项）。
- 真机终判点：主屏图标目视（深色/着色两档）、公式渲染目视。

## 7. 后续建议（审计 §六）

出包固定包增 IPA 分项账；单版未压缩增量超 150KB 逐项归因。
panic=abort（审计 #5）行为面待用户裁定，未做。
