# Web 多标签占用仍误报 + 占用页页面色（2026-12-11，线 O2）

状态：证据 · 已修复待合入部署；真机 fir 终判未报。
> 结论状态：现行

## 症状

线 O 上线后（只读/导出钮已即时出现）单标签仍卡
「已在另一标签页打开」、重试无效；占用页纯黑、顶部
状态栏与底部浏览器栏浅色，刷新才正常。

## 定因 1：探-停-重装自占用

storage-worker 池解析旧形态：probe_pool 装选定池读
has_library 后 pause_vfs 释放，install_chosen 同
Worker 重装同池。WebKit pause 后同步句柄释放滞后
（同 Worker 拿不到已释放句柄，persist wait_ready 注
有 2026-11-25 真机实证），重装即 handle 步锁冲突名
（InvalidStateError）→ 线 O 的 install_status 判
occupied；reset_bridge 换新 Worker 后探-停-重装同序
复演，单标签永卡占用。矛盾探活无应答与此一致
（持有者即本标签自己的探池句柄）。

修复：resolve_pool 单装口径——选定新名池只 install
一次（默认 VFS 身份）全程持有 util，探库、旧池搬运
落点（migrate_into）、最终 POOL 同一 util；旧池只装
探/搬运毕 pause 不重装。默认池与指纹池统一此路，
probe_pool/install_chosen/resolve_default_pool/
migrate_pool 退役零残留。真他标签持有时首次 install
即锁冲突，占用判定不变；不冒充真值、不写降级标记。

## 定因 2：theme-color 双 meta 同值

distribute_theme_color 把当前 body 计算色同值写入
light/dark 双 meta，scheme 翻转靠 change 事件重分发；
fir 等 WebKit 壳 change 不达时顶/底栏停旧色、刷新才
正。修复：根色 None（回落 --primary-bg）时双 meta
按 media 分值（ROOT_BG_LIGHT #DAE3F0 / ROOT_BG_DARK
#000000，与 tokens.css 逐值对账锁），浏览器按当前
scheme 取生效者即时响应；Some 单值根色双同值不变。

## 验证

- cargo check：storage-worker 与 moment-web wasm
  target 均 Finished。
- verify_rustweb：resolve_pool 在位 + 探-停-重装负
  锁、migrate_into 锁、distribute 签名与 ROOT_BG
  双值 tokens 对账锁。

未验：合入部署后真机 fir 单标签冷启直入、占用页
顶/底栏随 scheme 即时；若仍占用，Diag install 行
step/name 与 contradiction probe 行判读残留形态。
