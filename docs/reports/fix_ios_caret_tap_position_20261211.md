# iOS 光标点按落位（2026-12-11 21:24 用户实报）


状态：证据 · 已合入 main；真机终判未报。
> 结论状态：现行
定因：Q 线 handleEditTap 已聚焦恒 return 靠原生移光标，真机原生点按投递未达（与未聚焦同族），光标不跟随手指。
修复：点按恒显式 closestPosition 落光标（未聚焦落点+落焦、已聚焦 verdict=move 移光标），组字期守卫不干预，双击选词原生第二击接管。Diag 记 caret 偏移。
矩阵：游程普通段/MD 段/混排原子同行、单块 code/MD 编辑态同走 EditorTextView 单点；MD 预览点按进编辑恒落源码末尾（beginMdEdit 既有口径，预览面无源偏移映射，登记未改）；卡块冻结未碰；标题字段原生 UITextField 不在本面。
锁：QTP-5 新增、TF239-1 改判。verify_ios_static ALL PASS。
未验：模拟器落点精度量测、真机点按/双击选词。
