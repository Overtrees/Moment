# CI 文档索引生成序定因与根治（fix_ci_docs_index_order_20261202）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）

日期：2026-12-02。GitHub Actions 自 ef863b75 起连续 4 红，主线查 CI 日志定点：唯一失败步 = `verify docs` 的 D3「§三生成一致性」——DOCS §三归档段排序与 CI 生成结果不一致（段内第 483 行起：现行 godfile-split 的 `INDEX.md` 在前，CI 生成 slash 在前）。本线根治生成器排序确定性，并同步根治 D3 校验口径（追加裁定：本地门禁自比自生成属假绿，校验须复刻消费方 CI 口径）。

## 一、定因（proven）

- 生成器 `scripts/gen_docs_index.py` 的 `collect()` 对 archive 只以 basename 为排序键：`sorted(rglob("*.md"), key=lambda p: p.name)`。
- docs/archive 六个链目录各有一份 `INDEX.md`，basename 全同。同名项之间无定序键，Python 稳定排序保留 `rglob` 的输入序 = 文件系统目录遍历序（`os.scandir` 序，随文件系统/检出方式而异）。
- 落码机遍历序为 godfile-split → landing → selftest → bridge → slash → audit-batches，提交版 §三即此序；CI（Ubuntu 全新检出）遍历序不同，故 CI 侧生成结果与提交版分叉，D3 判红。reports 段在平铺目录内文件名唯一，不受影响。
- 本地恒绿的原因：校验侧（D3 旧形态）以同进程导入同一生成器、在同一文件系统上复跑生成再比对——生成与校验同环境同遍历序，属自比自生成，本地自洽即绿，异环境（CI）才红。校验口径未复刻消费方，与签名面断言教训同源（DEVELOPMENT 教训沉淀第 28 条）。

## 二、根治落码

1. **生成器全序排序**（`scripts/gen_docs_index.py`）：排序键改显式字节序（UTF-8 字节 = 码点序），不依赖 locale 与遍历序——reports 键 = 文件名字节（平铺唯一、全序）；archive 键 = (文件名字节, 相对路径字节)，同名 `INDEX.md` 以所在目录字节序定序（audit-batches → bridge → godfile-split → landing → selftest → slash）。重跑生成，DOCS §三 diff 仅归档段六行 `INDEX.md` 重排，其余逐字不动。
2. **D3 契约环境交叉比**（`scripts/verify_docs.sh`）：进程内比对保留，另加确定性环境契约复生成——副本树（scripts + docs/reports + docs/archive）按相对路径逆序落盘（目录遍历环境刻意异于原树），子进程固定 `LANG=C` / `LC_ALL=C` / `PYTHONHASHSEED=0` / `PYTHONUTF8=1` 跑生成器 `--print`，输出须与进程内生成逐字一致，分叉即红并点名「生成结果随环境漂移」。
3. **教训沉淀**：DEVELOPMENT 第六章 6.5 新增第 29 条「生成类门禁禁止自比自生成」，与第 28 条签名面口径并列；7.7 门禁条同步补交叉比形态。

## 三、自证账

- **多环境逐字一致**：固定版生成器 `--print` 在 `LANG=C`、`LANG=en_US.UTF-8`、`LANG=zh_CN.UTF-8`、空环境（`env -i`）、`PYTHONHASHSEED=1`、`PYTHONHASHSEED=99` 六种环境下输出 md5 全同（40111dce58a5d66008cae7293d1f8241）；`--check` 绿。
- **负对照 A（手改）**：手改 §三一行（bridge 目录名改 bridgeX）→ D3 判红点名段内第 484 行；还原后绿。
- **负对照 B（假绿复现）**：把生成器临时退回旧 basename 排序并用其重生成 DOCS（生成器自检 `--check` 绿、即连红四轮时的本地自洽态）→ 新 D3 判红，点名段内第 483 行契约/进程内分叉——与 CI 失败行号一致，本地门禁已能复刻 CI 红。还原固定版后 DOCS 与还原前逐字一致（cmp 通过）。
- **verify_docs 本地全项**：D1 ✓、D2 ✓、D3 ✓（含交叉比）、D5 ✓；D4 release 一致性红（release_0.9.103 报告缺失）为并行 0.9.103 组版线在途项（版本 bump 已入仓、release 报告为该线交付物），与本线无关、不在本线处理。
- **CI 回填（提交 b53d698e，run 46854433499）**：`verify docs` 步日志实证 D3 已在 CI 转绿（日志行「§三生成一致性：DOCS §三与生成结果逐字一致（reports 418 份 + archive 49 份）；契约环境交叉比一致」），其余步（cargo test / build / verify_rustweb）全过；该轮唯一余红 = D4（release_0.9.103 报告缺失，并行组版线在途交付物，其 bump 笔 e7a872fd 先行入仓所致的中间态红，组版线 release 报告落笔推送后该轮 CI 应全绿）。连红四轮的 D3 病根至此在消费方环境证绿。

## 四、口径边界

- 交叉比对遍历序的复刻靠「逆序落盘的副本树」：本机实证旧排序在原树与逆序副本树上输出分叉（六份 INDEX 序完全不同），故该腿对遍历序依赖有牙；locale/哈希序依赖由契约变量与进程内随机哈希序的差分覆盖。生成器自身的全序键是第一道防线，交叉比是第二道。
