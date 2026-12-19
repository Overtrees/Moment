# Web 卡片/按钮边缘发糊核实修复（2026-12-11）

> 状态：证据 · 修复报告。用户实报所有卡片含按钮边缘
> 不明显发糊、浅色尤甚，问完整样式机制是否失效。
> 结论状态：现行

## 核实结论：机制在位、边缘三件套被整批移除

- 分档模糊与兜底仍在位：`tokens.css` 语义玻璃三档
  （overlay blur28/内容 blur24/控件 blur12，浅深两套
  saturate），`@supports` 半透明启用与不支持实色兜底、
  `prefers-reduced-transparency` 兜底均在 `base.css`。
- 边缘高光/内黑线确已失效：原机制 2026-11-17
  `e8977ef0`「Refine glass styling and platform
  fallbacks」同批引入 `--inset-glass`（顶缘白高光
  inset 0 1px 1px rgba(255,255,255,.5) + 底缘暗线
  inset 0 -1px 1px rgba(0,0,0,.06)；深色 .14/.45）、
  `--glass-inner-border`（inset 0 0 0 .5px 内描边）、
  卡影；同日 `51989a86`「Remove glass highlights and
  card shadows」整批移除，令牌恒 `none`、消费面清零，
  此后只剩 0.5px border 定界。浅底 #DAE3F0 上白卡
  .84 半透明 + 0.5px rgba(0,0,0,.16) 描边读作发糊，
  与实报吻合。非令牌覆写/选择器误罩/构建顺序问题。
- 附带：`.card-menu-panel` 引未定义
  `--glass-overlay-shadow`，computed 恒 none。

## 修复

- `tokens.css` 恢复历史值单源：`--inset-glass`/
  `--glass-highlight`/`--glass-inner-border`/
  `--glass-shadow`（高光+内描边+0 1px 3px 极淡卡影，
  深色镜像值）。
- `base.css` 玻璃面分组规则一处消费：首页卡片
  （.list-item/.img-card）、按钮/胶囊（.action-btn/
  紧凑标题/搜索触发与面板/展开钮/编辑 fab/头像/
  标题胶囊/导出返回/分段钮/回收钮/诊断钮/多选条与
  表）统一 `box-shadow: var(--glass-shadow)`，与
  0.5px border 双定界；多选描边等自有规则在后覆写。
- `.card-menu-panel` 改引 `--glass-shadow` + 浮层影。
- 竖向布局零改动；断言 verify_rustweb §101 +
  `probe_web_edge_blur_style`（浅/深 computed 三件套
  +0.5px 描边，l1_manifest nightly/L2/behavior）。

## 验证

见提交说明（dist 探针浅/深截图与门禁结果）。
未验：合入部署后生产域与真机 Safari 观感归用户终判。
