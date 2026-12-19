# iOS 首页搜索链路通读审计（2026-12-15）


> 状态：证据（2026-12-15）
> 结论状态：现行
用户实报：搜索胶囊偶发弹不出键盘，挂掉 App 重进点击正常。要求通读链路看问题点/脆弱点/可优化点。
证据层级：代码通读定因（日志零 search 行已由 Diag trace 档定因，见 fix_ios_home_search_focus_diag_20261215）；模拟器/真机终判未取得，不得记达标。

## 脆弱点逐项账

1. **keyboardVisible 陈旧真（主嫌）**：SearchFocusGate 单例在位账只认 willShow/willHide 通知。久置期间 willHide 丢失（切后台、系统收键盘、转场吞通知）后恒真；arm 预置 keyboardSeen=keyboardVisible，verify 误判 ok 不重试，点按死且无账。杀 App 重进单例重置恢复，与实报形态吻合。
2. **FocusState 残留 true**：scrollDismissesKeyboard(.interactively)/系统收键盘只辞第一响应者，不保证回写 FocusState；胶囊停展开态、触发钮（!focused 才入层级）不回来，点胶囊空白无键盘。
3. **failed 留死胶囊**：两试皆吞后旧机制不辞焦，展开态死胶囊无从再点。
4. **verdict=retry 仍 trace 档**：上一修全链升 info 漏此行，决策行仍被默认关吞。
5. **桥 blur/submit 不 cancel 验证门**：在途 verify 重试可把已辞焦的键盘抢回（0.5s 窗）。
6. **见证口径弱**：willShow 是升起意图，呈现中断（切后台）也记在位。
7. 登记不改：compactP 命中门依赖 scroll.offset 真值，offset 陈旧 >30 时搜索整隐（症状为胶囊缺席非点按无键盘，Diag compact 行可判）；形态切换双字段短暂共存同绑 FocusState（分支互斥、过渡窗短）；activateSearch 闭包捕获 ListView 值拷贝写 FocusState（现行可用，身份迁移面靠重挂 arm 兜底）。

## 根治（本提交）

- 见证改 keyboardDidShow；切后台清在位账；arm 不预置 seen（见证只认 arm 后新升起）。
- verify 认第一响应者实查（sendAction 响应链，UITextField 持焦即 ok），通知账只作辅助，陈旧账冒充不了成功。
- failed 辞焦复原触发钮（verdict=failed-reset），下一次点按走全新链。
- retry 行升 info。
- 键盘落下 0.4s 宽限后焦点仍 true 且键盘未回升、非重试内部辞焦，经 resignSearch(src:"kbhide") 单点收敛，查询词保留。
- 桥 blur/submit 改走 resignSearch 单点（cancel 验证门同收）。
- 锁 F30-28（五件缺一红），F30-27 见证改判 didShow 注血统。静态整档 STATIC ALL PASS。

## 未验

模拟器严格 27.2 home-search-kb 真点按两形态（竖屏 inline/横屏胶囊）+ 久置脱钩模拟（后台清账/kbhide 收敛）待 audit；真机终判归用户（复现时日志三段定位：tap/arm/verdict）。
