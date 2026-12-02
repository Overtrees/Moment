# GitHub 推送流程（经典 PAT，批 13 P-D9 固化；钥匙串口径 2026-11-26 改判）

> **文档元信息**：状态【现行】· 适用端【双端】· 最近核对 2026-12-02
> 定位：GitHub 推送流程：经典 PAT 的 shell 取用与逐批推送口径。
> 事实源：推送流程以本文为准（钥匙串总口径见 WORKFLOW 2.4）；更新触发：推送通道或钥匙串口径变更时。


适用面：【双端 · 同治】——Web 与 iOS 代码同仓、共用同一 PAT
推送通道，两端同文适用。

仓库在 Overtrees 名下，日常推送走经典 PAT 通道：令牌存于
钥匙串文件 `~/workspace/user/files/1.txt`（按标签登记），
只在 shell 内提取使用，不入库、不进日志、不读入对话。
**文件留存不销毁**（2026-11-26 裁定：分别登记、文件留在
文件区、shell 用；原「一次性、用后即毁」口径已退役，与
`docs/WORKFLOW.md` 钥匙串节统一）。
每批落码在部署核对后即推送，不攒批（P-D9 立规矩的背景：
曾积压多笔、远端长期停在更早批次）。

## 流程

1. **令牌来源**：钥匙串文件 `~/workspace/user/files/1.txt`
   常驻（按标签登记 GitHub PAT，前缀 `ghp_`），推送时直接
   按标签提取，不需用户逐次提供。
2. **shell 内提取，不读入上下文**：只在 shell 里用模式匹配把
   令牌取进变量，禁止把文件内容读进对话/日志/提交信息：

   ```bash
   TOKEN=$(grep -o 'ghp_[A-Za-z0-9]*' ~/workspace/user/files/1.txt | head -1)
   ```

3. **推送**（远端 URL 不落令牌，令牌只出现在进程参数里）：

   ```bash
   cd ~/workspace/Moment
   git push "https://$TOKEN@github.com/Overtrees/Moment.git" main
   ```

   输出回显前先过滤令牌形态（如 `sed -E 's/ghp_[A-Za-z0-9]+/ghp_***/g'`），
   防止令牌随命令输出进入任何记录。
4. **核对**：`git ls-remote` 查远端 main 的哈希，必须与本地
   `git rev-parse HEAD` 完全一致才算推送完成：

   ```bash
   git ls-remote "https://$TOKEN@github.com/Overtrees/Moment.git" main
   ```

5. **留存**：推送与核对完成后钥匙串文件原样保留（不 shred、
   不复制到别处），下批推送继续按标签提取。

## 红线

- 令牌不得写入仓库任何文件（含本文档）、提交信息、脚本或记忆；
  本文档只写流程与占位描述，不写任何真实令牌示例。
- 令牌不得改作他用（不调其他 API、不做验证之外的操作）。
- 推送失败先报告失败原因与远端现状，不换通道重试、不自行
  生成新令牌。
