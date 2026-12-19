# Web 标题胶囊副标题裁切 + 玻璃面黑边厚统一根治（2026-12-15）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。
> 结论状态：已被 docs/reports/fix_web_title_capsule_meta_measure_20261215.md 取代

用户指图（web-prod-e2e-131/callout-parity-prod.png）：标题胶囊副标题
「上午 3:15 · 11字」右缘被裁；同图标题胶囊+返回/更多钮黑边厚与折叠钮
（线 W）同病。iOS 不动。

## 副标题裁切

定因：胶囊定宽公式本为 max(标题宽, meta 宽)+内距+边框（sync_width
单点），但触发集漏 meta 文本变更——meta（时间·字数）随正文编辑/时钟
更新由框架重渲染写回，observer 对 meta 子树变更只豁免外来守卫、
不重定宽。短标题 co-note（51.2px）下 meta 变宽至 71.8px，内容盒
51px、溢出 20.8px 超右内距 20px，右缘被胶囊 overflow:hidden 硬裁。

复现量测（生产戳 759bbd0043，本机 WebKit）：
- 长标题 48 字编辑态：胶囊钳 avail（393→269/320→196），input 原生
  内滚（scrollW 579/clientW 227），无溢出；失焦截断 10+…（176.2）正常；
  横屏 852 编辑态全文装下（619.9）；1280 大屏档 18 字截断正常。
- 短标题 co-note：meta 49.2→54.9（12字）胶囊宽纹丝不动 93.2，证触发缺路；
  夹具量测 meta「上午 3:15 · 11字」rangeW 71.8 vs 内容盒 51。

根治：observer 兼听 meta 子树变更即 sync_width + Diag ph=meta
（与 dockflip 同构、写者仍唯一）；CSS .editor-title-meta 加
overflow:hidden + text-overflow:ellipsis 作可用宽钳制守卫。
修复后公式宽 = 71.8+40+1 = 112.8，meta 右缘 232.4 < 胶囊右缘 252.9，
内距完整（夹具 DSF3 同景图）。

## 玻璃面黑边厚

全面排查账：--glass-shadow 组 16 面（list-item/img-card/action-btn/
page-title.compact/glass-search-panel/glass-search-trigger/editor-fab/
editor-avatar-button/editor-title-capsule/export-back/seg-btn/
recycle-head-capsule/recycle-action-btn/diag-export-btn/multi-bar/
multi-sheet）+ card-menu-panel，逐面 border 0.5px（control .20/
content .16/overlay .18）再叠 shadow 内描边 inset 0 0 0 0.5px
（content .16）双定界相邻，DSF3 合成约 3 设备像素暗带（computed
实证：border 0.333px@DSF3 + inset ring 0.5px）。单层对照面
expand-btn/glass-tag/backup-btn/chip/slash-pill/music-pill 均只有
border、无 ring，故细。拾起面 inset 单层无 border，不在病面。

根治单点令牌：--glass-shadow 整删内描边分量（浅/深两档），
--glass-inner-border 令牌退役零残留；定界只由各面 0.5px border
一层承担，shadow 只留顶缘高光/底缘暗线/极淡外影（玻璃身份保留，
不重蹈 2026-12-11 边缘发糊——高光/卡影仍在）。全玻璃面与标签/
展开钮同栈。

## 锁与验证

- verify §101 改判（内描边退役）、§108 扩全清单（组 16 面在册+
  内描边全 styles 零残留+card-menu 单源）、新增 §117（meta 重定宽
  单点+ellipsis+探针入册）。定向复刻三锁 ALL PASS，bash -n OK。
- tests/probe_title_capsule_meta.mjs：真 CSS 夹具 19 面单层 computed
  + meta ellipsis + 溢出前提，ALL PASS。
- 截图 ~/workspace/your_files/web-title-capsule/：glass-editor-before-dsf3
  （生产）、glass-home-before-dsf3（生产）、glass-editor-after-dsf3
  （修复后夹具同景）、before-meta-updated、393/320/landscape/1280
  长标题三态。
- 未验：整档 verify_rustweb/Web 构建/部署后生产 e2e（合流串行，
  本机 ipa 编译抢 CPU）；真机 Safari 终判归用户（副标题完整、
  顶栏三面边缘与折叠钮同细）。
