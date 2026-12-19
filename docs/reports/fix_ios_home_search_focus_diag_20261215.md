# 首页搜索胶囊弹不出键盘日志定性（2026-12-15）


> 状态：证据（2026-12-15）
> 结论状态：已被 docs/reports/audit_ios_home_search_chain_20261215.md 取代
用户日志 2026-12-15_22-02.log（2001 行，18:13–22:02）零条 search 行。
定因：搜索链 Diag（tap/open/close/verdict）全为 trace 档，trace 默认关
（MomentDiag.swift log() 首行过滤），决策点误入流水档——日志无法区分
点按未达 / arm 未调 / 窗口内未点。20:10 真机图搜索键盘曾正常升起，
22:01:50 回首页后无搜索证据行。
修复：全链升 info 常开 + arm 行（kbVisible），compact 命中门边沿同升；
verify F30-11 加 info 邻接锁。真机复现后日志可三段定位：
无 tap=命中未达（查 compact/overlay），有 tap 无 open=置焦未立，
有 open verdict=retry/failed=系统吞焦（验证门已重试一次）。
模拟器真点按两形态（竖屏 inline/横屏胶囊）待 audit 轮次验证，
未验不得记达标。

## 日志其他异常定性
- HOME avatar press attach timeout ×15：头像长按识别器锚视图 5s 未入窗
  （离屏/预渲染实例），该实例长按换图可能失效，点按进设置不受影响。
- EDIT run layout empty segs=1 ×31：游程段帧首帧为空后恢复（recover
  行 trace 不可见），warn 刷屏，功能未证受损。
- focus claim skip no-window ×3：焦点认领时视图未入窗，有界重试兜底。
- atom tap miss 22:01:38：点引用面外 89pt，verdict=focus 正常落光标。
- IMG pin costMB=16：两图 pin 驻留 16MB，设计内。
- BRIDGE socket=down：桥未连接常态（live=off），非异常。
