//! 导出：面板关闭生命周期（代际语义）、导出字数口径、
//! HTML/PDF 快照导出与语义 Markdown 导出。

use super::*;

/// 导出面板动画相位（export_anim 信号取值）：空闲 / 开场
/// 中（双 rAF 未落）/ 关闭中（220ms 计时未落）。回前台补
/// 完（settle_export_on_resume）据此区分挂起的是开还是
/// 关——export_closing 本身两义，单独看无法区分。
pub(super) const EXPORT_ANIM_IDLE: u8 = 0;
pub(super) const EXPORT_ANIM_OPENING: u8 = 1;
pub(super) const EXPORT_ANIM_CLOSING: u8 = 2;

/// 开场落定后的焦点 + Tab 陷阱安装脚本（open_export 的双
/// rAF 完成段与回前台补完共用同一份，保证两条路径终态一
/// 致）：聚焦第一个导出选项，装 document 级 Tab 循环监听
/// （面板离开 DOM 后自摘除）。
pub(super) const EXPORT_FOCUS_TRAP_JS: &str =
    "const b = document.querySelector('[data-export-format]'); if (b) b.focus({ preventScroll: true }); \
     if (window.__mnExportKeys) document.removeEventListener('keydown', window.__mnExportKeys, true); \
     window.__mnExportKeys = (e) => { \
       const panel = document.querySelector('.editor-export-panel'); \
       if (!panel) { document.removeEventListener('keydown', window.__mnExportKeys, true); window.__mnExportKeys = null; return; } \
       if (e.key !== 'Tab') return; \
       const btns = panel.querySelectorAll('button:not([disabled])'); \
       if (!btns.length) return; \
       const first = btns[0], last = btns[btns.length - 1], active = document.activeElement; \
       if (e.shiftKey && (active === first || !panel.contains(active))) { e.preventDefault(); last.focus(); } \
       else if (!e.shiftKey && (active === last || !panel.contains(active))) { e.preventDefault(); first.focus(); } \
     }; \
     document.addEventListener('keydown', window.__mnExportKeys, true); \
     dioxus.send(null);";

/// 导出面板关闭动画（原版 closeExportPanel 口径）：先置
/// closing 态让 CSS transition 播满 220ms 再卸载面板；
/// back_to_menu=false 时连菜单一起关，并把焦点还给 •••
/// 按钮（原版关后 trigger.focus）。
///
/// 生命周期红线：关闭**永不**被「已在关闭中」吞掉。原版
/// closeExportPanel 是 clearTimeout 后重排 220ms 的幂等重
/// 启语义；旧实现却拿 export_closing（进场动画的视觉态）
/// 作关闭门闩——开场置位后靠双 rAF 清除，rAF 饥饿（页面
/// 被遮挡/隐藏、合成器停摆）时该位永不清除，此后所有关
/// 闭路径（选格式、点遮罩、•••、Esc）全部早退，
/// show_export/menu_open 永置 true，透明 .menu-scrim 与
/// opacity-0 面板永久残留、整页点按被拒（云端 Chromium
/// 实证）。现改为代际语义：每次关闭递增 export_gen 并重
/// 排计时，旧计时回调按代际自动作废；开场的 rAF 回调同
/// 样按代际守卫，不得把关闭中的面板翻回可见。关闭的完
/// 成只依赖 setTimeout，不依赖 rAF。
///
/// 遮挡续修（两层）：setTimeout 在页面被挂起时（切页签
/// 看打印弹窗、WKWebView 打印表单呈现）与 rAF 一样会整
/// 体停摆——云端验收在最新构建上再复现：导出后约 74 秒
/// 「export panel closed」才随弹窗关闭出现；虚拟时间暂
/// 停探针定罪：计时未触发期间面板/遮罩残留且命中被拦
/// 截、回前台事件无人收尾。故①命中拦截在关闭发起瞬间
/// 即释放（渲染层据 export_anim/export_to_menu 给关闭中
/// 的面板与全关时的遮罩加 pointer-events:none，见
/// editor.rs 菜单遮罩渲染处），卸载动画照常走计时；②
/// 回前台由 settle_export_on_resume 按相位直接收尾，不
/// 等计时器。
pub(super) fn animate_export_close(
    mut show_export: Signal<bool>,
    mut export_closing: Signal<bool>,
    mut menu_open: Signal<bool>,
    mut export_gen: Signal<u32>,
    mut export_anim: Signal<u8>,
    mut export_to_menu: Signal<bool>,
    back_to_menu: bool,
) {
    if !*show_export.read() {
        if !back_to_menu {
            menu_open.set(false);
        }
        return;
    }
    let gen = *export_gen.read() + 1;
    export_gen.set(gen);
    export_closing.set(true);
    export_anim.set(EXPORT_ANIM_CLOSING);
    export_to_menu.set(back_to_menu);
    spawn(async move {
        let mut eval = document::eval("setTimeout(() => dioxus.send(null), 220);");
        let _ = eval.recv::<Value>().await;
        if *export_gen.read() != gen {
            // 已被更新的关闭/重开取代，本回调作废（弃置记行，
            // feat_web_diag_decision_coverage：此前静默、面板
            // 不收口时无从分辨是弃置还是丢失）
            diag::log("EDIT", &format!("export close discarded: stale gen {gen} src=editor-export"));
            return;
        }
        show_export.set(false);
        export_closing.set(false);
        export_anim.set(EXPORT_ANIM_IDLE);
        diag::trace("EDIT", "export panel closed");
        // 去向按完成时的信号现值结算而非发起时的参数：关闭
        // 在飞期间点按 ••• 可改道回菜单（editor.rs ••• 处理），
        // 本计时是当前代际的唯一完成者，读现值即采纳改道；
        // 未改道时现值恒等于发起参数，行为不变。
        if !*export_to_menu.read() {
            menu_open.set(false);
            let mut eval2 = document::eval(
                "const t = document.querySelector('.editor-fab.right'); if (t) t.focus({ preventScroll: true }); dioxus.send(null);",
            );
            let _ = eval2.recv::<Value>().await;
        }
    });
}

/// 回前台补完（遮挡续修）：编辑器的 __mnResume 监听在页
/// 面回到前台（visibilitychange 转 visible / pageshow /
/// focus）时调用。按 export_anim 相位直接收尾挂起的开/
/// 关：递增代际让仍挂着的计时/rAF 回调事后作废，关闭按
/// export_to_menu 记录的去向完成（全关连菜单一起关并把
/// 焦点还给 •••，与计时路径终态一致），开场则撤 closing
/// 并补装焦点/陷阱。空闲相位直接返回——本函数会在每次
/// 回前台时被调用，无挂起时无副作用、无日志。
///
/// 关闭中改道（第六批小修）：关闭在飞时点按 ••• 不重排
/// 关闭，只把 export_to_menu 置 true 改道回菜单——原版
/// toggleEditorMenu 与面板状态机解耦、点按永不被吞，合并
/// 架构的等价语义是关闭照常落定、终点落在菜单。计时完成
/// 与本补完都按 export_to_menu 现值结算去向，故改道对两
/// 条完成路径同时生效。
pub(super) fn settle_export_on_resume(
    mut show_export: Signal<bool>,
    mut export_closing: Signal<bool>,
    mut menu_open: Signal<bool>,
    mut export_gen: Signal<u32>,
    mut export_anim: Signal<u8>,
    export_to_menu: Signal<bool>,
) {
    // 先落局部变量：match 判别式直接读信号会让读借用活到
    // 整个 match 结束，臂内 set 触发可变借用冲突（E0502）
    let phase = *export_anim.read();
    match phase {
        EXPORT_ANIM_CLOSING => {
            let gen = *export_gen.read() + 1;
            export_gen.set(gen);
            let back_to_menu = *export_to_menu.read();
            show_export.set(false);
            export_closing.set(false);
            export_anim.set(EXPORT_ANIM_IDLE);
            diag::log("EDIT", "export panel closed on resume src=editor-export");
            if !back_to_menu {
                menu_open.set(false);
                spawn(async move {
                    let mut eval = document::eval(
                        "const t = document.querySelector('.editor-fab.right'); if (t) t.focus({ preventScroll: true }); dioxus.send(null);",
                    );
                    let _ = eval.recv::<Value>().await;
                });
            }
        }
        EXPORT_ANIM_OPENING => {
            let gen = *export_gen.read() + 1;
            export_gen.set(gen);
            export_closing.set(false);
            export_anim.set(EXPORT_ANIM_IDLE);
            diag::log("EDIT", "export open settled on resume");
            spawn(async move {
                let mut eval = document::eval(EXPORT_FOCUS_TRAP_JS);
                let _ = eval.recv::<Value>().await;
            });
        }
        _ => {}
    }
}

/// 打开导出面板（原版 openExportPanel 的面板侧口径）：
/// 挂载即 closing 态，双 rAF 后撤下让 CSS transition 弹
/// 簧入场；入场后聚焦第一个导出选项并装 Tab 焦点陷阱。
/// 菜单侧的 220ms 退场时序由 animate_menu_close 的
/// MenuAfter::Export 承接（原版 openExportPanel 先
/// closeEditorMenu、220ms 后才挂面板），本函数只管面
/// 板挂载后的开场，与 editor.rs 的菜单项共用同一份。
pub(super) fn begin_export_open(
    mut show_export: Signal<bool>,
    mut export_closing: Signal<bool>,
    mut export_gen: Signal<u32>,
    mut export_anim: Signal<u8>,
) {
    let gen = *export_gen.read() + 1;
    export_gen.set(gen);
    show_export.set(true);
    export_closing.set(true);
    export_anim.set(EXPORT_ANIM_OPENING);
    spawn(async move {
        // 双 rAF 为主触发；另加 setTimeout 兜底唤醒——只靠
        // rAF 时出现过唤醒丢失、面板永卡 closing 态（不可
        // 点、点击穿透到遮罩）的实证。两次 send 先到者生效，
        // 后到者对已释放的通道无副作用。
        let mut eval = document::eval(
            "requestAnimationFrame(() => requestAnimationFrame(() => dioxus.send(null))); setTimeout(() => dioxus.send(null), 150);",
        );
        let _ = eval.recv::<Value>().await;
        if *export_gen.read() != gen {
            // 开场期间已被关闭/重开取代：不得把关闭中的
            // 面板翻回可见，也不再装焦点/陷阱（弃置记行，
            // feat_web_diag_decision_coverage）
            diag::log("EDIT", &format!("export open discarded: stale gen {gen} src=editor-export"));
            return;
        }
        export_closing.set(false);
        export_anim.set(EXPORT_ANIM_IDLE);
        diag::trace("EDIT", "export panel opened");
        let mut eval2 = document::eval(EXPORT_FOCUS_TRAP_JS);
        let _ = eval2.recv::<Value>().await;
    });
}

/// 导出字数：2026-12-05 字数口径改判后与编辑页同规——
/// 恒经 model::char_count 单点（定义见该处），导出面
/// （导出文档页眉 meta、多选导出列表副行）与编辑页标题
/// 胶囊、原生三面同值。本入口保留为导出面命名入口，
/// 不再自带公式。
/// 退役账（fix_wordcount_all_text_20261205）：旧实现
/// 复刻原版导出 DOM 口径——handleExportFormat 先
/// parseEditorDOM 再数，link-card 无 data-type 被当
/// paragraph、其渲染 textContent（标题+副标题+来源行）
/// 整段计入（混排夹具旧实测导出 252 = 编辑页 233 +
/// 链接卡 19）。该 quirk 与「原子卡块不计」的统一
/// 口径冲突，随改判整段退役、link_card_count_text
/// 一并删除（grep 零残留）。
/// PDF 单长页打印 JS 单点（2026-12-09 改判）：
/// 整篇合成一页不分页切割。写文档后钉 shell
/// 宽 816px（612pt）+ 边距折入 padding（内容
/// 宽与旧 16mm+16px 口径逐值一致、底色满幅），
/// 等图片/字体落定量高，注入字面量 @page 长页
/// （覆盖共享 CSS 的 size:auto；HTML 文件打印
/// 形态不动）。页高上限 14000pt（PDF 兼容
/// 14400 安全值；用户 2026-12-09 改判超限
/// 策略）：不超限整篇一页 1:1；超限不整体
/// 缩小，@page 封顶 14000pt 由打印分片在
/// 块边界分割多页长页——正文直接子块/卡/
/// 表行 break-inside:avoid 不切块不切卡，
/// 单块超一页时浏览器被迫在行边界分片（不
/// 切行），背景/排版逐页连贯。合并分段：
/// 不超限中和 page-break 整单一份一页；超
/// 限保留篇间分页（逐篇起页、篇内块边界
/// 分割）。旧 Safari（<18.2）忽略 @page
/// size 时回落默认纸分页，为平台限制登记。
/// 承载面（2026-12-31 根治）：同页隐藏 iframe
/// 打印，整替 window.open 打印窗——app 内置
/// 浏览器（WKWebView 类宿主）不给新窗，同步段
/// 开窗亦被拦、用户无路（双路生产实跑实证）；
/// iframe 同源文档 contentWindow.print() 不依
/// 赖弹窗与用户激活时序，桌面打印对话框口径
/// 不变。iframe 宽钉 816px 布局（不 display:
/// none，免浏览器跳过渲染量高为零），opacity
/// 0 + pointer-events none 不呈现不拦截；
/// .mn-print-fit 包裹与缩放口径沿旧（帧宽恒
/// 816 故 s=1，量高与 @page 不变）。打印面
/// @media print 摘除缩放与定位、body 高回
/// auto，输出仍 612pt 单长页。页眉屏面宽收
/// 回 shell 内容宽（原 100vw 在 816 布局内
/// 错位切胶囊），打印面共享 CSS 本就 100%
/// 不动。合并分段多 shell 同钉。帧在
/// afterprint 或 120s 后自摘（代际守卫防摘
/// 新帧），常驻不留整篇文档驻留内存。
pub(crate) fn print_onepage_js(html_json: &str) -> String {
    format!(
        "let wrote = 0; \
         const oldFrame = document.getElementById('mn-print-frame'); \
         if (oldFrame) oldFrame.remove(); \
         const frame = document.createElement('iframe'); \
         frame.id = 'mn-print-frame'; \
         frame.setAttribute('aria-hidden', 'true'); \
         frame.style.cssText = 'position:fixed;right:0;bottom:0;width:816px;height:1px;opacity:0;pointer-events:none;border:0;'; \
         document.body.appendChild(frame); \
         const w = frame.contentWindow; \
         if (w) {{ \
           w.document.open(); \
           w.document.write({html_json}); \
           w.document.close(); \
           wrote = 1; \
           const d = w.document; \
           Array.prototype.forEach.call(d.querySelectorAll('.moment-export-shell'), (sh) => {{ sh.style.width = '816px'; sh.style.maxWidth = 'none'; sh.style.margin = '0'; sh.style.padding = '60.5px 76.5px'; }}); \
           const wrap = d.createElement('div'); \
           wrap.className = 'mn-print-fit'; \
           while (d.body.firstChild) wrap.appendChild(d.body.firstChild); \
           d.body.appendChild(wrap); \
           const pst = d.createElement('style'); \
           pst.textContent = '@media screen{{html,body{{overflow-x:hidden}}.moment-export-header{{width:100%;margin:0 0 28px}}}}@media print{{.mn-print-fit{{transform:none!important;width:auto!important;left:auto!important;margin:0!important}}body{{height:auto!important}}}}'; \
           d.head.appendChild(pst); \
           wrap.style.cssText = 'width:816px;position:relative;left:50%;margin-left:-408px;transform-origin:top center;'; \
           const fit = () => {{ const s = Math.min(1, w.innerWidth / 816); wrap.style.transform = 'scale(' + s + ')'; d.body.style.height = Math.ceil(wrap.offsetHeight * s) + 'px'; }}; \
           fit(); \
           w.addEventListener('resize', fit); \
           const imgs = Array.prototype.slice.call(d.images || []); \
           const imgP = Promise.all(imgs.map((im) => im.complete ? Promise.resolve() : new Promise((res) => {{ const tm = setTimeout(res, 2500); im.onload = im.onerror = () => {{ clearTimeout(tm); res(); }}; }}))); \
           const fontP = (d.fonts && d.fonts.ready) ? d.fonts.ready : Promise.resolve(); \
           const cleanup = () => {{ if (frame.isConnected) frame.remove(); }}; \
           w.addEventListener('afterprint', () => setTimeout(cleanup, 0)); \
           setTimeout(cleanup, 120000); \
           Promise.all([imgP, fontP]).then(() => new Promise((r) => {{ let done = false; const fin = () => {{ if (!done) {{ done = true; r(); }} }}; w.requestAnimationFrame(() => w.requestAnimationFrame(fin)); setTimeout(fin, 300); }})) \
             .then(() => setTimeout(() => {{ \
               if (!frame.isConnected) return; \
               fit(); \
               let h = Math.ceil(wrap.offsetHeight) + 8; \
               const maxH = 18666; \
               const split = h > maxH; \
               const pageH = Math.min(h, maxH); \
               const st = d.createElement('style'); \
               st.textContent = '@page{{size:612pt ' + Math.ceil(pageH * 0.75) + 'pt;margin:0}}' + (split ? ' .moment-export-shell .editor-body>*,.moment-export-header,.export-section .editor-body>*{{break-inside:avoid}} .moment-export-shell li,.moment-export-shell tr{{break-inside:avoid}} .moment-export-shell p{{orphans:2;widows:2}}' : ' .export-section{{page-break-before:auto !important}}'); \
               d.head.appendChild(st); \
               w.focus(); w.print(); \
             }}, 120)); \
         }} \
         dioxus.send(wrote);"
    )
}

pub(crate) fn export_char_count(doc: &[Node]) -> usize {
    super::model::char_count(doc)
}

/// 转义走 core 单点（moment_core::escape_text /
/// escape_attr，补丁债 B-1 收口）：属性面必须用
/// escape_attr 全集——导出文档 <html style="…"> 里钉着
/// --font-family-base 等含引号的值（"SF Pro Display"），
/// 属性面漏转引号会提前终结属性、其后变量整段丢失、
/// font 简写失效、导出全文行高塌成 normal（混排夹具
/// 实测教训；原版 toHTMLDocument 对 style 属性走
/// escapeHTML 全集，export.js:445）。本地旧 esc_html /
/// esc_attr 两份已删，勿再复刻。

/// 导出 HTML：独立网页（原版导出面板的 HTML 路径），PDF 导出
/// 复用同一份 HTML 走同页打印帧。
/// 导出资产（原版 captureEditorSnapshot + captureEditorChrome +
/// collectStyleText + 主题变量的等价物，一次 eval 收齐）：
/// 样式表全文、正文实时 DOM 快照（所见即所得，含 md 预览渲染
/// 结果；checkbox 状态同步、双栏结构保留、blob: 图片/视频/
/// 音频转 data: 内嵌，保证导出文档自包含）、页眉 chrome 快照
/// （真实的返回钮/标题坞/更多钮克隆，剥编辑属性、meta 换成
/// 导出副行、高度实测）、当前主题模式与根元素全部 CSS 变量
/// 的解析值（导出文档里钉死，不依赖打开时的系统主题）、根
/// 字号（当前文字大小档位）与栏布局（single/flow/
/// independent，跟随当前页面）。可见性 pub(crate)：列表多选
/// 导出（list.rs）同链消费、需构造合成资产（字段口径同
/// bare_assets：root_font_size 空、layout "single"）。
pub(crate) struct ExportAssets {
    pub(crate) css: String,
    pub(crate) snapshot_html: Option<String>,
    pub(crate) chrome_html: Option<String>,
    pub(crate) header_height: f64,
    pub(crate) dark: bool,
    pub(crate) vars: Vec<(String, String)>,
    pub(crate) root_font_size: String,
    pub(crate) layout: String,
}

const EXPORT_ASSETS_JS: &str = r##"(async () => {
  let css = '';
  try {
    for (const sh of document.styleSheets) {
      try { for (const r of sh.cssRules) css += r.cssText + '\n'; } catch (e) {}
    }
  } catch (e) {}
  let dark = false;
  try { const dt = document.documentElement.getAttribute('data-theme'); dark = dt === 'dark' ? true : dt === 'light' ? false : !!(window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches); } catch (e) {}
  // 根字号 = 当前文字大小档位（应用以根字号 rem 缩放实现
  // 三档，见 main.rs applyFontSize 等价物）：导出文档须钉
  // 同值，否则导出物在查看端恒按 16px 渲染、档位丢失
  //（audit_export_web_sync_20261203 缺口一）。
  let rootFs = '';
  try { rootFs = window.getComputedStyle(document.documentElement).fontSize || ''; } catch (e) {}
  // 栏布局以当前页面实况为准：宽屏双栏时正文是两个物理
  // .editor-column（流式/独立同形），导出保留双栏不拍平
  //（同上报告缺口二；窄屏单栏时无 .editor-column）。
  let layout = 'single';
  const vars = {};
  try {
    const rs = window.getComputedStyle(document.documentElement);
    for (let i = 0; i < rs.length; i++) {
      const n = rs[i];
      if (n && n.indexOf('--') === 0) {
        const v = rs.getPropertyValue(n).trim();
        if (v) vars[n] = v;
      }
    }
  } catch (e) {}
  let snap = '';
  try {
    const bodyEl = document.querySelector('#editor-root .editor-body');
    if (bodyEl) {
      const clone = bodyEl.cloneNode(true);
      const oc = bodyEl.querySelectorAll('input[type="checkbox"]');
      const cc = clone.querySelectorAll('input[type="checkbox"]');
      for (let i = 0; i < oc.length && i < cc.length; i++) {
        if (oc[i].checked) cc[i].setAttribute('checked', ''); else cc[i].removeAttribute('checked');
      }
      const cols = clone.querySelectorAll(':scope > .editor-column');
      if (cols.length === 2) {
        layout = bodyEl.classList.contains('is-independent-scroll') ? 'independent' : 'flow';
      }
      clone.classList.remove('show-placeholder');
      clone.classList.remove('is-independent-scroll');
      clone.classList.remove('is-flow-columns');
      const imgs = Array.prototype.slice.call(clone.querySelectorAll('img'));
      await Promise.all(imgs.map(async (img) => {
        const src = img.getAttribute('src') || '';
        if (src.indexOf('blob:') === 0) {
          try {
            const b = await (await fetch(src)).blob();
            // 编辑器内的 blob 是无类型 Blob（idb::blob_url 未
            // 带 MIME），直转会得到 data:application/octet-stream，
            // 部分浏览器对 <img> 不嗅探则不渲染；按文件头嗅探
            // 出真实图片类型再转（原版 data URL 恒带真实类型）
            const buf = await b.arrayBuffer();
            const u8 = new Uint8Array(buf);
            let mime = b.type || '';
            // text/plain：无类型 Blob 经 fetch 后部分环境报成
            // text/plain（非空/非 octet-stream），旧条件漏嗅探会写出
            // data:text/plain;base64,+PNG 头。
            if (!mime || mime === 'application/octet-stream' || mime === 'text/plain') {
              if (u8[0] === 0x89 && u8[1] === 0x50) mime = 'image/png';
              else if (u8[0] === 0xFF && u8[1] === 0xD8) mime = 'image/jpeg';
              else if (u8[0] === 0x47 && u8[1] === 0x49 && u8[2] === 0x46) mime = 'image/gif';
              else if (u8[0] === 0x52 && u8[1] === 0x49 && u8[8] === 0x57) mime = 'image/webp';
              else if (u8[0] === 0x42 && u8[1] === 0x4D) mime = 'image/bmp';
            }
            const typed = mime && mime !== b.type ? new Blob([buf], { type: mime }) : b;
            const du = await new Promise((res) => { const r = new FileReader(); r.onload = () => res(String(r.result || '')); r.onerror = () => res(''); r.readAsDataURL(typed); });
            if (du) img.setAttribute('src', du);
          } catch (e) {}
        }
      }));
      // 视频/音频同理：blob: 是会话级 URL，导出文档里必
      // 死——一并转 data: 内嵌（audit_export_web_sync
      // _20261203 缺口三；此前只转 img、video 块在导出
      // HTML/PDF 中恒为坏链）。MIME 以 Blob 类型为准，
      // 无类型时按文件头嗅探常见视频/音频格式。
      const mediaEls = Array.prototype.slice.call(clone.querySelectorAll('video, audio, source'));
      await Promise.all(mediaEls.map(async (el) => {
        const src = el.getAttribute('src') || '';
        if (src.indexOf('blob:') !== 0) return;
        try {
          const b = await (await fetch(src)).blob();
          const buf = await b.arrayBuffer();
          const u8 = new Uint8Array(buf);
          let mime = b.type || '';
          if (!mime || mime === 'application/octet-stream' || mime === 'text/plain') {
            if (u8[4] === 0x66 && u8[5] === 0x74 && u8[6] === 0x79 && u8[7] === 0x70) mime = 'video/mp4';
            else if (u8[0] === 0x1A && u8[1] === 0x45 && u8[2] === 0xDF && u8[3] === 0xA3) mime = 'video/webm';
            else if (u8[0] === 0x4F && u8[1] === 0x67 && u8[2] === 0x67 && u8[3] === 0x53) mime = 'video/ogg';
            else if (u8[0] === 0x49 && u8[1] === 0x44 && u8[2] === 0x33) mime = 'audio/mpeg';
            else if (u8[0] === 0xFF && (u8[1] & 0xE0) === 0xE0) mime = 'audio/mpeg';
          }
          const typed = mime && mime !== b.type ? new Blob([buf], { type: mime }) : b;
          const du = await new Promise((res) => { const r = new FileReader(); r.onload = () => res(String(r.result || '')); r.onerror = () => res(''); r.readAsDataURL(typed); });
          if (du) el.setAttribute('src', du);
        } catch (e) {}
      }));
      snap = clone.innerHTML;
    }
  } catch (e) {}
  let chromeHtml = '';
  let headerHeight = 0;
  try {
    const back = document.querySelector('.editor-fab.left');
    const dock = document.querySelector('.editor-title-dock');
    const more = document.querySelector('.editor-fab.right');
    if (back && dock && more) {
      const cb = back.cloneNode(true);
      const cd = dock.cloneNode(true);
      const cm = more.cloneNode(true);
      [cb, cm].forEach((b) => { b.setAttribute('aria-hidden', 'true'); b.setAttribute('tabindex', '-1'); });
      const fi = cd.querySelector('#file-avatar');
      if (fi) fi.remove();
      const meta = cd.querySelector('.editor-title-meta');
      if (meta) { meta.textContent = __SUBTITLE_JSON__; meta.style.display = 'block'; }
      const ti = cd.querySelector('#editor-title-text');
      if (ti) {
        // 标题元素现为原生 input：导出快照是静态文档，
        // 克隆换成同类名的静态 div 承载显示文本（与原版
        // captureEditorChrome 的标题形态一致——innerText/
        // 打印/页眉量测都以文本节点为准）；文本取 live
        // 元素的实时 value（展示态即展示文本，截断态就
        // 是截断文本），全文仍只进 title 属性。
        const liveTi = document.querySelector('#editor-title-text');
        const snap = document.createElement('div');
        snap.id = 'editor-title-text';
        snap.className = 'editor-title-input';
        snap.textContent = liveTi ? liveTi.value : '';
        snap.setAttribute('title', __TITLE_JSON__);
        snap.style.cursor = 'default';
        ti.replaceWith(snap);
      }
      cd.querySelectorAll('button').forEach((b) => b.setAttribute('tabindex', '-1'));
      cd.style.flexDirection = 'column';
      cd.style.alignItems = 'center';
      cd.style.justifyContent = 'center';
      cd.style.flexWrap = 'nowrap';
      cd.style.gap = '6px';
      const holder = document.createElement('div');
      holder.appendChild(cb);
      holder.appendChild(cd);
      holder.appendChild(cm);
      chromeHtml = holder.innerHTML;
      const mh = (el, fb) => { if (!el) return fb; try { const r = el.getBoundingClientRect(); if (r && r.height > 0) return r.height; } catch (e) {} return fb; };
      let top = 7;
      try { const r = dock.getBoundingClientRect(); if (r && r.top > 0) top = r.top; } catch (e) {}
      const pill = cd.querySelector('.editor-title-capsule');
      headerHeight = Math.ceil(top + mh(dock.querySelector('.editor-avatar-button'), 72) + 6 + mh(pill, 66) + 6 + mh(dock.querySelector('.editor-title-meta'), 12) + 16);
    }
  } catch (e) {}
  dioxus.send(JSON.stringify({ css: css, dark: dark, vars: vars, snap: snap, chromeHtml: chromeHtml, headerHeight: headerHeight, rootFs: rootFs, layout: layout }));
})();"##;

pub(super) async fn collect_export_assets(subtitle: &str, title: &str) -> ExportAssets {
    let js = EXPORT_ASSETS_JS
        .replace(
            "__SUBTITLE_JSON__",
            &serde_json::to_string(subtitle).unwrap_or_else(|_| "\"\"".to_string()),
        )
        .replace(
            "__TITLE_JSON__",
            &serde_json::to_string(title).unwrap_or_else(|_| "\"\"".to_string()),
        );
    let mut eval = document::eval(&js);
    let raw = eval.recv::<String>().await.unwrap_or_default();
    let v: Value = serde_json::from_str(&raw).unwrap_or(Value::Null);
    let vars = v
        .get("vars")
        .and_then(|m| m.as_object())
        .map(|m| {
            let mut pairs: Vec<(String, String)> = m
                .iter()
                .filter_map(|(k, val)| {
                    val.as_str().map(|s| (k.clone(), s.trim().to_string()))
                })
                .filter(|(k, val)| k.starts_with("--") && !val.is_empty())
                .collect();
            pairs.sort();
            pairs
        })
        .unwrap_or_default();
    let snap = v
        .get("snap")
        .and_then(|s| s.as_str())
        .filter(|s| !s.trim().is_empty())
        .map(|s| s.to_string());
    let chrome = v
        .get("chromeHtml")
        .and_then(|s| s.as_str())
        .filter(|s| !s.trim().is_empty())
        .map(|s| s.to_string());
    ExportAssets {
        css: v
            .get("css")
            .and_then(|s| s.as_str())
            .unwrap_or("")
            .to_string(),
        snapshot_html: snap,
        chrome_html: chrome,
        header_height: v.get("headerHeight").and_then(|n| n.as_f64()).unwrap_or(0.0),
        dark: v.get("dark").and_then(|b| b.as_bool()).unwrap_or(false),
        vars,
        root_font_size: v
            .get("rootFs")
            .and_then(|s| s.as_str())
            .unwrap_or("")
            .trim()
            .to_string(),
        layout: v
            .get("layout")
            .and_then(|s| s.as_str())
            .filter(|s| matches!(*s, "flow" | "independent"))
            .unwrap_or("single")
            .to_string(),
    }
}

/// 导出附件解析结果（原版 files 表的等价物）：导出文档/Markdown
/// 里的图片与附件都以 data: URL 自包含呈现。可见性 pub(crate)：
/// 列表多选导出（list.rs）与编辑页导出同链、经本模块 pub(crate)
/// 函数消费本型（签名含本型，类型可见性须与函数面齐平）。
pub(crate) struct ExportFile {
    name: String,
    mime: String,
    data_url: String,
    size: usize,
}

/// 画廊条目中的附件 id（收集导出文件用；{url} 条目不产生文件）。
/// 条目解析走全应用唯一实现 blocks::gallery_items（只认归一
/// 对象形；导出侧原 export_gallery_items 复制已于去兼容第二
/// 步删除，旧形收紧于第四步）。
fn export_gallery_ids(node: &Node) -> Vec<String> {
    crate::blocks::gallery_items(node)
        .into_iter()
        .filter_map(|i| match i {
            crate::blocks::GalleryItem::File(id) => Some(id),
            crate::blocks::GalleryItem::Url(_) => None,
        })
        .collect()
}

/// 文档引用附件 id 全集（导出收集与体积估算共
/// 用单点）：文件承载块 + 画廊条目，去重保序。
pub(crate) fn export_doc_file_ids(doc: &[Node]) -> Vec<String> {
    let mut ids: Vec<String> = Vec::new();
    let mut push_id = |id: Option<String>| {
        if let Some(id) = id {
            if !ids.contains(&id) {
                ids.push(id);
            }
        }
    };
    for node in doc {
        match node.node_type.as_deref().unwrap_or("") {
            // video（文件形）与 musicCard（带 fileId 的音频
            // 附件走文件行）同为文件承载块，须一并收集——
            // 此前漏收，兜底渲染无文件可查、块直接消失
            //（audit_export_web_sync_20261203 缺口三）。
            "image" | "imgTextCard" | "imageTextRow" | "attachment" | "video" | "musicCard" => {
                push_id(crate::blocks::file_id(node))
            }
            "gallery" => {
                for id in export_gallery_ids(node) {
                    push_id(Some(id));
                }
            }
            _ => {}
        }
    }
    ids
}

/// 单文件 MD 体积引导（线 AO）：core 估算单源
/// + 谓词，字节数只读 Blob 大小不读字节本体；
/// 序列化失败回 (0,false) 并记 Diag（无引导
/// 回落不静默）。
pub(crate) async fn md_single_file_recommend(doc: &[Node]) -> (u64, bool) {
    md_single_file_recommend_docs(&[doc.to_vec()]).await
}

/// 多篇版（多选面板）：选中篇合计估算（合并形
/// 逐篇内嵌同口径，core 走查对文档数组同认）。
pub(crate) async fn md_single_file_recommend_docs(
    docs: &[Vec<Node>],
) -> (u64, bool) {
    let mut sizes: std::collections::HashMap<String, u64> =
        std::collections::HashMap::new();
    for doc in docs {
        for id in export_doc_file_ids(doc) {
            if sizes.contains_key(&id) {
                continue;
            }
            if let Some(blob) = crate::persist::get_attachment_blob(&id).await {
                sizes.insert(id, crate::blobio::blob_size(&blob) as u64);
            }
        }
    }
    let doc_value = match serde_json::to_value(docs) {
        Ok(v) => v,
        Err(e) => {
            crate::diag::log(
                "EXPORT",
                &format!("export md estimate serialize err {e:?} src=export"),
            );
            return (0, false);
        }
    };
    let bytes = moment_core::estimate_single_file_md_bytes(&doc_value, &sizes);
    (bytes, moment_core::md_recommend_bundle(bytes))
}

/// 收集文档引用的全部附件并解析为 data: URL（IDB 字节 +
/// manifest 的 name/type）。缺失字节的附件不入表，渲染侧走
/// 原版的占位/纯文本口径。
pub(crate) async fn collect_export_files(
    doc: &[Node],
    manifest_raw: &str,
) -> std::collections::HashMap<String, ExportFile> {
    let manifest: Value = serde_json::from_str(manifest_raw).unwrap_or(Value::Null);
    let ids = export_doc_file_ids(doc);
    let mut out = std::collections::HashMap::new();
    for id in ids {
        let entry = manifest
            .get("attachments")
            .and_then(|a| a.get(&id))
            .cloned()
            .unwrap_or(Value::Null);
        let name = entry
            .get("name")
            .and_then(|n| n.as_str())
            .unwrap_or(&id)
            .to_string();
        let mime = entry
            .get("type")
            .and_then(|n| n.as_str())
            .unwrap_or("application/octet-stream")
            .to_string();
        // Blob 分块读 + base64 增量编码（任务36）：
        // 附件字节不整份驻留，data: 文本本体是导出物
        // 固有形态。读失败按缺失口径不入表。
        if let Some(blob) = crate::persist::get_attachment_blob(&id).await {
            let mut data_url = format!("data:{mime};base64,");
            let mut enc = moment_core::base64::Encoder::new();
            let mut reader = crate::blobio::BlobReader::new(&blob);
            let mut read_ok = true;
            loop {
                match reader.next().await {
                    Ok(Some(chunk)) => enc.push(&chunk, &mut data_url),
                    Ok(None) => break,
                    Err(e) => {
                        crate::diag::log(
                            "EXPORT",
                            &format!("export file read err {id}: {e:?}"),
                        );
                        read_ok = false;
                        break;
                    }
                }
            }
            if read_ok {
                enc.finish(&mut data_url);
                out.insert(
                    id,
                    ExportFile {
                        name,
                        mime,
                        data_url,
                        size: crate::blobio::blob_size(&blob) as usize,
                    },
                );
            }
        }
    }
    out
}

/// 导出文档的兜底样式（原版 export.js fallbackStyles
/// 为底；任务39 MD 面融合值同步（--md-face-* 令牌+
/// 引用/代码/callout/表格/公式/行内面，实色回落同
/// tokens 口径）；另一处改判：.atomic gallery/image 的
/// margin 已随应用内现行口径（styles/editor.css
/// 2026-11-28 改判 8px 0、36px 缩进退役）对齐为
/// 8px 0——audit_full_20261129 F-3，导出物不再与
/// 应用内呈现分叉）。未解析音乐骨架（2026-12-09
/// 裁定）：.note-link-card 卡面 + .link-card-
/// skeleton* 几何与编辑页 styles/editor.css 骨
/// 架同值（封面 2.4/1+接缝线、体垫 10/14/12、
/// 三行高 12/距 8/圆角 6），静态文档无脉冲；
/// lkc-* span 块级化与 iOS 导出样式同构（此前
/// 兜底面缺失、span 内联塌陷）。
const EXPORT_FALLBACK_CSS: &str = r#":root{color-scheme:light dark;--primary-bg:Canvas;--text-main:CanvasText;--text-secondary:GrayText;--border-color:GrayText;--glass-content-bg:Canvas;--glass-content-border:GrayText;--fill-subtle:Canvas;--color-accent:LinkText;--md-face-bg:Canvas;--md-face-code-bg:Canvas;--md-face-nested-bg:Canvas;--md-face-math-bg:Canvas;--md-face-border:GrayText;--md-face-radius:18px;--md-face-inline-radius:8px;--md-face-callout-chip-inline:18px;--md-face-chip-radius:999px;--md-face-quote-text-x:34px;--md-face-quote-mark-x:13px;--md-face-quote-mark-y:9px;--md-table-font-size:14px;--md-table-head-size:13px;--md-table-line-height:1.75;--md-table-cell-pad-v:9px;--md-table-cell-pad-h:12px;--md-table-min-w:160px;--md-table-cell-max-w:288px;--md-table-margin-v:.8em;--md-table-separator-w:1px;--md-table-separator:var(--border-color);--md-face-highlight-bg:rgba(255,204,0,.30);--callout-note-bg:rgba(0,122,255,.07);--callout-warning-bg:rgba(255,149,0,.09);--callout-tip-bg:rgba(52,199,89,.09);--callout-important-bg:rgba(175,82,222,.08);--callout-caution-bg:rgba(224,67,58,.07);--callout-note-icon:#005bbb;--callout-warning-icon:#ad5f00;--callout-tip-icon:#1c7a34;--callout-important-icon:#8436aa;--callout-caution-icon:#b3261e;--font-callout-title:15px;--math-fail:#c0392b;--md-face-tag-bg:Canvas;--glass-label-accent:LinkText;--glass-control-fg:CanvasText;--md-heading-h1:26px;--md-heading-h2:21px;--md-heading-h3:18px;--md-text-muted:GrayText;--md-checkbox-border:#73737a;--md-checkbox-checked:#0066cc;--md-checkbox-check:#ffffff;--font-family-base:-apple-system,BlinkMacSystemFont,"Segoe UI","PingFang SC",sans-serif;--font-family-mono:ui-monospace,Menlo,Consolas,monospace;--font-11:11px;--font-12:12px;--font-13:13px;--font-14:14px;--font-24:24px;--font-weight-normal:400;--font-weight-bold:700;--radius-10:10px;--radius-12:12px;--radius-14:14px;--radius-18:18px;--radius-22:22px;--radius-32:32px;--radius-6:6px;--radius-999:999px;--radius-circle:50%;--color-icon-muted:#8A9BB0;--dino-stroke-width:22px;--dino-outline-width:30px;--dino-outline-color:#fff}
@media(prefers-color-scheme:dark){:root{--primary-bg:Canvas;--text-main:CanvasText;--text-secondary:GrayText;--glass-content-bg:Canvas;--glass-content-border:GrayText;--border-color:GrayText;--fill-subtle:Canvas;--md-face-highlight-bg:rgba(255,204,0,.35);--md-checkbox-border:#b5b5bb;--md-checkbox-checked:#0a84ff;--color-icon-muted:#E5E7EB;--dino-stroke-width:12px;--dino-outline-width:12px;--dino-outline-color:transparent}}
*{box-sizing:border-box}html{background:var(--primary-bg);color:var(--text-main);font:16px/1.75 var(--font-family-base)}body{margin:0;background:var(--primary-bg);color:var(--text-main);overflow-wrap:anywhere}.editor-body{min-height:0}.editor-body p{margin:0 0 .5em}.editor-body h1,.editor-body h2,.editor-body h3,.editor-body h4{line-height:1.28;margin:.65em 0 .3em}.editor-body h1{font-size:var(--md-heading-h1)}.editor-body h2{font-size:var(--md-heading-h2)}.editor-body h3{font-size:var(--md-heading-h3)}.editor-body blockquote{position:relative;width:fit-content;max-width:100%;margin:.65em 0;padding:12px 14px 12px var(--md-face-quote-text-x);border:.5px solid var(--md-face-border);border-radius:var(--md-face-radius);background:var(--md-face-bg);font-size:15px}.editor-body blockquote::before{content:'\201C';position:absolute;left:var(--md-face-quote-mark-x);top:var(--md-face-quote-mark-y);color:var(--glass-label-accent);font-size:20px;font-weight:var(--font-weight-bold);line-height:1}.editor-body pre{position:relative;width:fit-content;max-width:100%;overflow:auto;padding:12px 14px;border:.5px solid var(--md-face-border);border-radius:var(--md-face-radius);background:var(--md-face-code-bg)}.editor-body pre[data-lang]{padding-right:76px}.editor-body pre[data-lang]::after{content:attr(data-lang);position:absolute;top:8px;right:10px;padding:1px 8px;border-radius:var(--md-face-chip-radius);color:var(--md-text-muted);font-size:11px}.editor-body code{font-family:var(--font-family-mono);font-size:.88em;background:var(--fill-subtle);padding:.12em .4em;border-radius:var(--md-face-inline-radius)}.editor-body pre code{background:transparent;padding:0}.editor-body .callout{width:fit-content;max-width:100%;border-radius:var(--md-face-radius);padding:12px 14px;margin:.65em 0}.editor-body .callout-header{display:flex;align-items:center;gap:8px;margin-bottom:5px}.editor-body .callout-icon{display:inline-flex;flex:0 0 auto;width:24px;height:24px;align-items:center;justify-content:center;border-radius:var(--md-face-chip-radius);background:var(--glass-control-bg);border:.5px solid var(--glass-control-border);font-size:13px;font-weight:var(--font-weight-bold);line-height:1}.editor-body .callout-icon svg{display:block;width:14px;height:14px}.editor-body .note-callout .callout-header{margin-bottom:4px}.editor-body table{width:max-content;min-width:var(--md-table-min-w);border-collapse:separate;border-spacing:0;font-size:var(--md-table-font-size);line-height:var(--md-table-line-height)}.editor-body th{text-align:left;font-weight:var(--font-weight-bold);padding:var(--md-table-cell-pad-v) var(--md-table-cell-pad-h);font-size:var(--md-table-head-size);color:var(--text-main);background:var(--fill-subtle);border-bottom:var(--md-table-separator-w) solid var(--md-table-separator);vertical-align:middle;overflow-wrap:anywhere;max-width:var(--md-table-cell-max-w)}.editor-body .mn-al-l{text-align:left}.editor-body .mn-al-c{text-align:center}.editor-body .mn-al-r{text-align:right}.editor-body td{padding:var(--md-table-cell-pad-v) var(--md-table-cell-pad-h);border-bottom:var(--md-table-separator-w) solid var(--md-table-separator);vertical-align:middle;overflow-wrap:anywhere;max-width:var(--md-table-cell-max-w)}.editor-body .math-block{width:fit-content;max-width:100%;margin:.75em auto;padding:12px 14px;text-align:center;background:var(--md-face-math-bg);border:.5px solid var(--md-face-border);border-radius:var(--md-face-radius)}.editor-body .moment-highlight{padding:1px 3px;border-radius:6px;background:var(--md-face-highlight-bg);color:var(--text-main);font-weight:var(--font-weight-bold)}.editor-body .mn-tag-text{color:var(--glass-label-accent);background:var(--md-face-tag-bg);border-radius:var(--md-face-chip-radius);padding:1px 7px}.editor-body .img-text-card,.editor-body .img-text-row,.editor-body .link-card-block,.editor-body .link-card-err,.editor-body .attachment-file{margin:8px 0;overflow:hidden;border:1px solid var(--glass-content-border);border-radius:var(--radius-22);background:var(--glass-content-bg)}.editor-body .itc-img-wrap img,.editor-body .lkc-cover img{display:block;width:100%;max-width:100%;height:auto;object-fit:cover;margin:0;border-radius:0}.editor-body .itc-text{padding:12px 14px;font-size:var(--font-14);white-space:pre-wrap}.editor-body .img-text-row{display:flex;min-height:181px;max-height:196px}.editor-body .itr-img{flex:0 0 50%;overflow:hidden}.editor-body .itr-img img{width:100%;height:100%;object-fit:cover;margin:0;border-radius:0;display:block}.editor-body .itr-text{flex:1;overflow:hidden;padding:10px 14px;font-size:var(--font-14);white-space:pre-wrap}.editor-body .atomic[data-type="gallery"]{margin:8px 0}.editor-body .atomic[data-type="image"]{margin:8px 0}.editor-body .atomic.attachment img{max-width:100%;border-radius:var(--radius-22)}.editor-body .attachment-file{display:flex;align-items:center;gap:10px;padding:16px 20px}.editor-body .att-name{flex:1;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}.editor-body .attachment-card{margin:8px 0;overflow:hidden;border:1px solid var(--glass-content-border);border-radius:var(--radius-32);background:var(--glass-content-bg)}.editor-body .attachment-card a,.editor-body .attachment-card-inner{display:flex;align-items:center;gap:10px;padding:16px 20px;text-decoration:none;color:inherit}.editor-body .attachment-icon{flex:0 0 auto}.editor-body .attachment-info{flex:1;overflow:hidden}.editor-body .attachment-name{display:block;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}.editor-body .attachment-meta{display:block;font-size:var(--font-small);color:var(--text-secondary)}.editor-body .attachment-hint{flex:0 0 auto;font-size:var(--font-small);color:var(--text-secondary)}.editor-body .lkc-cover{width:100%;aspect-ratio:2.4/1;overflow:hidden}.editor-body .lkc-body{padding:10px 14px 12px}.editor-body .lkc-title{font-size:var(--font-14);font-weight:var(--font-weight-bold);line-height:1.4}.editor-body .lkc-subtitle,.editor-body .lkc-source{font-size:var(--font-12);color:var(--text-secondary)}.editor-body .todo-checkbox{accent-color:var(--color-accent)}.editor-body .mn-atom-quote,.editor-body .mn-atom-callout{display:inline-block;box-sizing:border-box;max-width:100%;vertical-align:baseline;white-space:pre-wrap;overflow-wrap:anywhere;border-radius:var(--md-face-inline-face-radius);padding:3px 10px;margin:0 4px;position:relative}.editor-body .mn-atom-quote{background:var(--md-face-bg);border:.5px solid var(--md-face-border);padding-left:24px}.editor-body .mn-atom-quote::before{content:'\201C';position:absolute;left:8px;top:0;color:var(--glass-label-accent);font-weight:var(--font-weight-bold)}.editor-body .mn-atom-callout{padding-left:34px;font-size:14px}.editor-body .mn-atom-callout::before{position:absolute;left:10px;top:50%;transform:translateY(-50%);width:var(--md-face-callout-chip-inline);height:var(--md-face-callout-chip-inline);display:inline-flex;align-items:center;justify-content:center;border-radius:var(--md-face-chip-radius);background:var(--glass-control-bg);border:.5px solid var(--glass-control-border);font-weight:var(--font-weight-bold);font-size:10px;line-height:1}.editor-body .mn-atom-callout-note{background:rgba(0,122,255,.07)}.editor-body .mn-atom-callout-note::before{content:'i';color:var(--callout-note-icon)}.editor-body .mn-atom-callout-warning{background:rgba(255,149,0,.09)}.editor-body .mn-atom-callout-warning::before{content:'!';color:var(--callout-warning-icon)}.editor-body .mn-atom-callout-tip{background:rgba(52,199,89,.09)}.editor-body .mn-atom-callout-tip::before{content:'\2713';color:var(--callout-tip-icon)}.editor-body .mn-atom-callout-important{background:rgba(175,82,222,.08)}.editor-body .mn-atom-callout-important::before{content:'\2605';color:var(--callout-important-icon)}.editor-body .mn-atom-callout-caution{background:rgba(224,67,58,.07)}.editor-body .mn-atom-callout-caution::before{content:'\2715';color:var(--callout-caution-icon)}.editor-body .mn-atom-code{display:inline-block;box-sizing:border-box;max-width:100%;vertical-align:baseline;white-space:pre-wrap;overflow-wrap:anywhere;border-radius:var(--md-face-inline-radius);padding:1px 8px;margin:0 2px;background:var(--md-face-code-bg);border:.5px solid var(--md-face-border);font-family:var(--font-family-mono);font-size:.88em}.editor-body .mn-atom-code code{background:transparent;padding:0}.editor-body .mn-atom-code[data-lang]:not([data-lang=""])::after{content:attr(data-lang);margin-left:6px;padding:0 6px;border-radius:var(--md-face-chip-radius);color:var(--md-text-muted);font-size:11px}.editor-body .mn-atom-heading,.editor-body .mn-atom-todo,.editor-body .mn-atom-bullet,.editor-body .mn-atom-number,.editor-body .mn-atom-formula,.editor-body .mn-atom-math,.editor-body .mn-atom-imagetextrow{display:inline-block;box-sizing:border-box;max-width:100%;vertical-align:baseline;white-space:pre-wrap;overflow-wrap:anywhere;margin:0 2px}.editor-body .mn-atom-heading{font-weight:var(--font-weight-bold);line-height:1.28}.editor-body .mn-atom-heading1{font-size:var(--md-heading-h1)}.editor-body .mn-atom-heading2{font-size:var(--md-heading-h2)}.editor-body .mn-atom-heading3{font-size:var(--md-heading-h3)}.editor-body .mn-atom-todo,.editor-body .mn-atom-bullet,.editor-body .mn-atom-number{position:relative;padding:1px 8px 1px 26px;border-radius:var(--md-face-inline-radius);background:var(--fill-subtle)}.editor-body .mn-atom-todo::before{content:"";position:absolute;left:7px;top:.32em;width:13px;height:13px;border:1.5px solid var(--text-secondary);border-radius:50%;box-sizing:border-box}.editor-body .mn-atom-bullet::before{content:"\2022";position:absolute;left:10px;top:0;font-weight:var(--font-weight-bold)}.editor-body .mn-atom-number::before{content:attr(data-num) ".";position:absolute;left:7px;top:0;color:var(--text-secondary);font-weight:var(--font-weight-bold)}.editor-body .mn-atom-formula,.editor-body .mn-atom-math{background:var(--md-face-math-bg);border:.5px solid var(--md-face-border);border-radius:var(--md-face-inline-radius);padding:1px 8px;font-style:italic}.editor-body .mn-atom-divider{display:inline-block;width:72px;max-width:40%;height:1px;vertical-align:middle;margin:0 6px;background:var(--border-color)}.editor-body .mn-atom-image,.editor-body .mn-atom-gallery{display:inline-block;box-sizing:border-box;max-width:100%;vertical-align:baseline;margin:0 2px;padding:10px 14px;border:.5px dashed var(--glass-content-border);border-radius:var(--radius-22);background:var(--glass-content-bg);color:var(--text-secondary)}.editor-body .mn-atom-imagetextrow{padding:6px 12px;border:1px solid var(--glass-content-border);border-radius:var(--radius-22);background:var(--glass-content-bg)}.editor-body .md-table-wrap{width:fit-content;max-width:100%;overflow-x:auto;overscroll-behavior-x:contain;margin:var(--md-table-margin-v) 0;font-size:var(--md-table-font-size);line-height:var(--md-table-line-height);border-radius:var(--md-face-radius);background:var(--md-face-bg);border:.5px solid var(--md-face-border)}.editor-body thead tr th:first-child{border-top-left-radius:var(--md-face-radius)}.editor-body thead tr th:last-child{border-top-right-radius:var(--md-face-radius)}.editor-body tbody tr:last-child td:first-child{border-bottom-left-radius:var(--md-face-radius)}.editor-body tbody tr:last-child td:last-child{border-bottom-right-radius:var(--md-face-radius)}.editor-body tbody tr:last-child td{border-bottom:none}.editor-body .note-media{margin:8px 0}.editor-body .note-link-card{overflow:hidden;border:1px solid var(--glass-content-border);border-radius:var(--radius-32);background:var(--glass-content-bg)}.editor-body .lkc-link{display:block;text-decoration:none;color:inherit}.editor-body .lkc-card,.editor-body .lkc-cover,.editor-body .lkc-body,.editor-body .lkc-title,.editor-body .lkc-subtitle,.editor-body .lkc-source{display:block}.editor-body .link-card-skeleton{display:block}.editor-body .link-card-skeleton-cover{display:block;width:100%;aspect-ratio:2.4/1;background:var(--glass-content-bg);box-shadow:inset 0 -1px var(--border-color)}.editor-body .link-card-skeleton-body{padding:10px 14px 12px;display:flex;flex-direction:column;gap:8px}.editor-body .link-card-skeleton-line{display:block;height:12px;border-radius:var(--radius-6);background:var(--border-color)}.editor-body h4{font-size:17px}.editor-body h5{font-size:13px;line-height:1.28;margin:.65em 0 .3em}.editor-body h6{font-size:11px;line-height:1.28;margin:.65em 0 .3em}.editor-body s,.editor-body del{background:rgba(127,127,127,.06);padding:0 2px}.editor-body ul{margin:.3em 0;padding-left:1.2em}.editor-body ol{margin:.3em 0;padding-left:1.4em}.editor-body li{padding:2px 0}.editor-body hr{border:0;height:1px;margin:.85em 0;background:linear-gradient(to right,transparent,var(--border-color),transparent)}.editor-body a{color:var(--color-accent);text-decoration:underline;text-decoration-thickness:.08em;text-underline-offset:.16em}.editor-body .wiki-link{text-decoration:underline dotted;text-underline-offset:.18em}.editor-body pre{font-family:var(--font-family-mono);font-size:13px;line-height:1.6;margin:.65em 0;white-space:pre}.editor-body .math-inline{display:inline-flex;align-items:baseline;line-height:1;padding:2px 0;overflow-x:auto}.editor-body .callout-note{background:rgba(0,122,255,.07)}.editor-body .callout-warning{background:rgba(255,149,0,.09)}.editor-body .callout-tip{background:rgba(52,199,89,.09)}.editor-body .callout-important{background:rgba(175,82,222,.08)}.editor-body .callout-caution{background:rgba(224,67,58,.07)}.editor-body .md-footnotes{border-top:1px solid var(--border-color);margin-top:1.2em;padding-top:.7em;font-size:13px;color:var(--text-secondary)}.editor-body .note-callout{width:fit-content;max-width:100%;margin:.65em 0;padding:12px 14px;border-radius:var(--md-face-radius);font-size:14px}.editor-body .note-callout .callout-title{font-weight:var(--font-weight-bold);font-size:var(--font-callout-title);line-height:1.2;color:var(--text-main)}.editor-body .math-display{display:block;width:fit-content;max-width:100%;text-align:center;margin:.75em auto;padding:12px 14px;overflow-x:auto;background:var(--md-face-math-bg);border:.5px solid var(--md-face-border);border-radius:var(--md-face-radius)}.editor-body .math-source{color:var(--math-fail);font-family:var(--font-family-mono)}.editor-body .md-fn{margin:3px 0}.editor-body .md-fn-num{margin-right:6px}.editor-body .md-fn-back{color:var(--color-accent);margin-left:5px}.editor-body .md-image{max-width:100%}img{max-width:100%}@media (prefers-color-scheme:dark){:root{--callout-note-icon:#72b7ff;--callout-warning-icon:#ffbd66;--callout-tip-icon:#75e29a;--callout-important-icon:#d39bed;--callout-caution-icon:#ff8178}}@media print{body{print-color-adjust:exact;-webkit-print-color-adjust:exact}}"#;

/// 导出外壳/页眉/打印样式（原版 snapshotStyles 的固定部分）。
/// 打印面内容横向总内缩与原生收敛规格同值（fix_export_geo_converge2，
/// §73 锁）：@page 16mm 边距量 + 打印 shell 横向 padding 16px = 61.35
/// （612 纸宽口径，与原生 MomentExportStyles calc(16mm + 16px) 同账）；
/// 屏面 padding 24px 16px 40px 与窄屏面不在此列、不许随改。
/// 双栏中分隔线（2026-12-28 与编辑面栏界只认中线对齐）：
/// flow/independent 导出壳同画法——等宽两栏 + gap 对称围绕
/// 容器中线，唯一区分 = .export-cols 居中 1px 渐变线；
/// independent 旧左栏 padding-right:16px+border-right /
/// 右栏 padding-left:16px 单侧堆叠（线偏中线、栏净宽不等）
/// 整替退役，栏自身零内距零边框。文档面内距基准（屏面
/// 24px 16px 40px / 打印 0 16px）是文档几何、不随编辑面
/// 横屏形态改（不认 852 横屏缘距 66/内距 7）。
/// 标题胶囊 -webkit- 滤镜字面量前置（fix_web_glass_frost：
/// WebKit 前缀版对 var() 静默失效，字面量 = control 档
/// 浅色首定义，verify §24 锁）。
const EXPORT_SHELL_CSS: &str = r#".moment-export-shell{box-sizing:border-box;container-type:inline-size;width:min(100%,1120px);margin:0 auto;padding:24px 16px 40px;color:var(--text-main,CanvasText)}
.moment-export-shell math{font-family:"STIX Two Math","Cambria Math","Latin Modern Math","Noto Sans Math",math,serif}
.moment-export-header{position:relative;box-sizing:border-box;display:block;width:100vw;height:185px;margin:0 0 28px calc(50% - 50vw);padding:0}
.moment-export-header>.editor-fab,.moment-export-header>.editor-title-dock{position:absolute!important;top:calc(env(safe-area-inset-top) + 7px)!important}
.moment-export-header>.editor-fab.left{left:16px!important}
.moment-export-header>.editor-fab.right{right:16px!important}
.moment-export-header>.editor-title-dock{left:62px!important;right:62px!important;flex-direction:column!important;align-items:center!important;justify-content:center!important;flex-wrap:nowrap!important;gap:6px!important}
.moment-export-header .editor-title-meta{display:block!important}
.moment-export-header .editor-title-input,.moment-export-header .editor-avatar-button{cursor:default!important}
.moment-export-control{box-sizing:border-box;position:absolute;top:7px;display:grid;place-items:center;width:46px;height:46px;border:0.5px solid var(--glass-control-border,var(--border-color,rgba(0,0,0,.14)));border-radius:50%;background:var(--glass-control-bg,Canvas);color:var(--glass-control-fg,CanvasText)}
.moment-export-back{left:16px}.moment-export-more{right:16px}
.moment-export-dock{position:absolute;top:7px;left:62px;right:62px;display:flex;flex-direction:column;align-items:center;gap:6px}
.moment-export-avatar{box-sizing:border-box;width:72px;height:72px;overflow:hidden;border:0.5px solid var(--glass-control-border,var(--border-color,rgba(0,0,0,.14)));border-radius:50%;background:var(--glass-control-bg,Canvas);display:flex;align-items:flex-end;justify-content:center}
.moment-export-avatar img{display:block;width:100%;height:100%;object-fit:cover}
.moment-export-avatar-fallback{display:flex;width:100%;height:100%;align-items:flex-end;justify-content:center;overflow:hidden}
.moment-export-title-pill{box-sizing:border-box;display:flex;align-items:center;justify-content:center;min-width:66px;max-width:100%;height:66px;overflow:hidden;padding:0 20px;border:0.5px solid var(--glass-control-border,var(--border-color,rgba(0,0,0,.14)));border-radius:var(--radius-33,33px);background:var(--glass-control-bg,Canvas);-webkit-backdrop-filter:blur(16px) saturate(1.5);backdrop-filter:var(--glass-control-filter)}
.moment-export-title-pill .note-title{box-sizing:border-box;max-width:100%;margin:0;color:var(--text-main,CanvasText);font:700 14px/1.3 var(--font-family-base,-apple-system,BlinkMacSystemFont,sans-serif);letter-spacing:-.2px;text-align:center;overflow-wrap:anywhere}
.moment-export-meta{width:100%;color:var(--text-secondary,GrayText);font:var(--font-10,10px)/1.2 var(--font-family-base,-apple-system,BlinkMacSystemFont,sans-serif);text-align:center;white-space:nowrap}
@media(max-width:560px){.moment-export-shell{padding:18px 14px 32px}.moment-export-header{margin-bottom:24px}}
.moment-export-shell .editor-body{box-sizing:border-box;min-height:0;padding:4px 0;color:var(--text-main,CanvasText);font:var(--md-font-body,16px)/var(--md-line-height,1.75) var(--font-family-base,-apple-system,BlinkMacSystemFont,sans-serif);overflow-wrap:anywhere}
.moment-export-shell .editor-body>*:first-child{margin-top:0}
.moment-export-shell .editor-body>*:last-child{margin-bottom:0}
.moment-export-shell .editor-body.export-cols>.editor-column{min-width:0}
.moment-export-shell .editor-body.export-cols>.editor-column>*:first-child{margin-top:0}
@media(min-width:768px) and (min-height:600px),(min-width:1100px){
.moment-export-shell .editor-body.export-cols{display:grid;grid-template-columns:minmax(0,1fr) minmax(0,1fr);gap:clamp(28px,3.2vw,52px)}
.moment-export-shell .editor-body.export-cols{background-image:linear-gradient(to right,transparent calc(50% - .5px),var(--border-color) calc(50% - .5px),var(--border-color) calc(50% + .5px),transparent calc(50% + .5px));background-repeat:no-repeat}
.moment-export-shell .editor-body.export-cols .blk-wrap,.moment-export-shell .editor-body.export-cols .atomic,.moment-export-shell .editor-body.export-cols .img-text-card,.moment-export-shell .editor-body.export-cols .img-text-row,.moment-export-shell .editor-body.export-cols .link-card-block,.moment-export-shell .editor-body.export-cols .attachment-file{break-inside:avoid}
}
@page{size:auto;margin:16mm}
@media print{html,body{print-color-adjust:exact;-webkit-print-color-adjust:exact}body{padding:0}.moment-export-shell{width:100%;max-width:none;margin:0;padding:0 16px}.moment-export-header{width:100%;height:185px;margin:0 0 22px;break-inside:avoid}.moment-export-shell .editor-body{min-height:0}.note-title{break-after:avoid}}
/* 待办行收敛编辑页 .todo-row 规格（styles/editor.css 单点：左内距 6、44 槽、圆径 22、gap 12 → 文字 +62、锚首行、单行 34、已办变灰+删除线）；导出 markup 为 .note-todo span 结构、编辑面 [data-type] 规则匹配不上，此处为导出面唯一规格落点（§76） */
.moment-export-shell .editor-body .note-todo{display:flex;align-items:flex-start;gap:12px;min-height:34px;margin:0;padding:3px 8px 3px 6px}
.moment-export-shell .editor-body .note-todo .todo-checkbox{box-sizing:border-box;width:44px;height:44px;flex:0 0 44px;display:grid;place-content:center;border-radius:50%;font-size:0;margin:-8px 0;transform:translateY(1.25px)}
.moment-export-shell .editor-body .note-todo .todo-checkbox::before{content:"";grid-area:1/1;box-sizing:border-box;width:22px;height:22px;border:1.75px solid var(--md-checkbox-border,#73737a);border-radius:50%}
.moment-export-shell .editor-body .note-todo .todo-checkbox.is-checked::before{background:var(--md-checkbox-checked,#0066cc);border-color:var(--md-checkbox-checked,#0066cc)}
.moment-export-shell .editor-body .note-todo .todo-checkbox.is-checked::after{content:"✓";grid-area:1/1;justify-self:center;align-self:center;font-size:12px;line-height:1;color:var(--md-checkbox-check,#fff)}
.moment-export-shell .editor-body .note-todo .todo-text{flex:1;min-width:0;overflow-wrap:anywhere}
.moment-export-shell .editor-body .note-todo.is-checked .todo-text{color:var(--md-text-muted,GrayText);text-decoration:line-through}
/* MD 任务列表（快照路 MdPreview 为 li>input[type=checkbox]，编辑面无圆涂装；导出面与 .note-todo 同 44 槽/22 圆，勾叠圆上） */
.moment-export-shell .editor-body li:has(> input[type="checkbox"]){display:flex;align-items:flex-start;gap:12px;min-height:34px;padding:3px 8px 3px 6px}
.moment-export-shell .editor-body input[type="checkbox"]{appearance:none;-webkit-appearance:none;box-sizing:border-box;width:44px;height:44px;flex:0 0 44px;margin:-8px 0;padding:0;border:0;background:transparent;display:grid;place-content:center;border-radius:50%;vertical-align:middle;transform:translateY(1.25px)}
.moment-export-shell .editor-body input[type="checkbox"]::before{content:"";grid-area:1/1;box-sizing:border-box;width:22px;height:22px;border:1.75px solid var(--md-checkbox-border,#73737a);border-radius:50%}
.moment-export-shell .editor-body input[type="checkbox"]:checked::before{background:var(--md-checkbox-checked,#0066cc);border-color:var(--md-checkbox-checked,#0066cc)}
.moment-export-shell .editor-body input[type="checkbox"]:checked::after{content:"✓";grid-area:1/1;justify-self:center;align-self:center;font-size:12px;line-height:1;color:var(--md-checkbox-check,#fff)}"#;

/// 无头像时的恐龙兜底（原版 dinosaurAvatarMarkup 逐字路径；
/// path 数据与应用内头像共用 icons::DINO_PATHS 单一出处）。
fn export_avatar_fallback() -> String {
    // 双层描边与应用内同单点（线 N 双档令牌，变量随
    // 导出钉死；独立回退 CSS 亦带双档值）。
    format!("<span class=\"moment-export-avatar-fallback\" aria-hidden=\"true\"><svg viewBox=\"0 0 512 512\" width=\"60\" height=\"60\" fill=\"none\" stroke-linecap=\"round\" stroke-linejoin=\"round\" style=\"transform:translateY(10px)\">{}</svg></span>", crate::icons::dino_stroke_groups())
}

/// exportTheme 导出主题消费（docs/EXPORT-THEME.md）：
/// 生效令牌认 export_theme_hosts 单点（选择键
/// 所指件）；色板/字阶在变量钉入单点覆写
/// （变量钉 html 内联、CSS 层叠不胜内联），
/// 页边距认 data-export-theme-margin 属性 +
/// core EXPORT_THEME_CSS（基准 --export-margin-
/// base 认 Web shell 现行 16px）。默认令牌
/// 全不覆写、导出逐字不变。
fn themed_vars(
    vars: &[(String, String)],
    root_font_size: &str,
    dark: bool,
    theme: moment_core::ExportThemeTokens,
) -> (Vec<(String, String)>, String) {
    let mut out: Vec<(String, String)> = vars.to_vec();
    for (k, v) in theme.palette_vars(dark) {
        if let Some(slot) =
            out.iter_mut().find(|(key, _)| key == k)
        {
            slot.1 = v.to_string();
        } else {
            out.push((k.to_string(), v.to_string()));
        }
    }
    let factor = theme.type_factor();
    let scale_px = |value: &str| -> String {
        match value
            .strip_suffix("px")
            .and_then(|n| n.parse::<f64>().ok())
        {
            Some(n) if factor != 1.0 => {
                format!("{:.2}px", n * factor)
            }
            _ => value.to_string(),
        }
    };
    if factor != 1.0 {
        for (k, v) in out.iter_mut() {
            if k.starts_with("--font-")
                || k.starts_with("--md-heading-")
                || k == "--md-table-font-size"
                || k == "--md-table-head-size"
            {
                *v = scale_px(v);
            }
        }
    }
    if theme.margin != "regular" {
        out.push((
            "--export-margin-base".to_string(),
            "16px".to_string(),
        ));
    }
    (out, scale_px(root_font_size))
}

fn theme_margin_attr(
    theme: moment_core::ExportThemeTokens,
) -> String {
    if theme.margin == "regular" {
        String::new()
    } else {
        format!(
            " data-export-theme-margin=\"{}\"",
            theme.margin
        )
    }
}

/// 导出 HTML 文档（原版 toHTMLDocument + visualSnapshotMarkup
/// 口径）：正文优先用实时 DOM 快照（所见即所得），快照缺失才
/// 退回 block_html 模型渲染；页眉优先用 chrome 快照（真实坞
/// 克隆 + 实测高度），缺失才用手工页眉；主题模式与全部 CSS
/// 变量解析值钉在 <html> 上（原版 exportThemeAttributes）；
/// body 带页面底色（原版 pageBackgroundColor，调用方已按
/// effective_bg 口径算好）。
pub(crate) fn doc_to_html(
    title: &str,
    doc: &[Node],
    subtitle: &str,
    avatar_url: Option<&str>,
    page_bg: &str,
    assets: &ExportAssets,
    files: &std::collections::HashMap<String, ExportFile>,
    att_names: &std::collections::HashMap<String, String>,
    cols_anchor: Option<&moment_core::MemoLayout>,
    image_opts: moment_core::ExportImageOptions,
) -> String {
    let name = {
        let t = title.trim();
        if t.is_empty() {
            crate::i18n::t("editor.untitled")
        } else {
            t.to_string()
        }
    };
    let name = name.as_str();
    // 栏布局跟随当前页面（assets.layout 为快照实况）：快照
    // 正文自带双栏结构；兜底模型渲染按同一分界（编辑器
    // column_boundary 单点）把块分进两个物理栏，不再压平
    // 成单列（audit_export_web_sync_20261203 缺口二）。
    let two_col = matches!(assets.layout.as_str(), "flow" | "independent");
    let content = match &assets.snapshot_html {
        // 快照面 data 图经重压缩单点（线 AS；
        // PDF 调用方传关、恒原图）。
        Some(s) => moment_core::recompress_html_data_images(
            s,
            image_opts,
        ),
        None => {
            let mut c = String::new();
            let boundary = if two_col && doc.len() >= 2 {
                column_boundary(doc, cols_anchor)
            } else {
                doc.len()
            };
            if boundary >= 1 && boundary < doc.len() {
                c.push_str("<div class=\"editor-column\" data-editor-column=\"left\">");
                for n in &doc[..boundary] {
                    block_html(n, files, att_names, image_opts, &mut c);
                }
                c.push_str("</div><div class=\"editor-column\" data-editor-column=\"right\">");
                for n in &doc[boundary..] {
                    block_html(n, files, att_names, image_opts, &mut c);
                }
                c.push_str("</div>");
            } else {
                for n in doc {
                    block_html(n, files, att_names, image_opts, &mut c);
                }
            }
            c
        }
    };
    let body_class = if two_col {
        format!("editor-body export-cols export-cols-{}", assets.layout)
    } else {
        "editor-body".to_string()
    };
    let header = match &assets.chrome_html {
        Some(chrome) => {
            let h = if assets.header_height > 0.0 {
                assets.header_height
            } else {
                185.0
            };
            format!(
                "<header class=\"moment-export-header\" aria-label=\"{}\" style=\"height:{}px\">{}</header>",
                moment_core::escape_attr(&crate::i18n::t("export.header_label")),
                (h.max(160.0)) as i64,
                chrome
            )
        }
        None => manual_header_html(name, subtitle, avatar_url),
    };
    // cardLayout 变体 CSS（core 单源）：只认非
    // 默认令牌类，无声明导出逐像素不变。
    let card_css = moment_core::EXPORT_CARD_LAYOUT_CSS;
    let theme = crate::export_theme_hosts::active_tokens();
    let theme_css = moment_core::EXPORT_THEME_CSS;
    let css = if assets.css.trim().is_empty() {
        format!("{EXPORT_FALLBACK_CSS}\n{EXPORT_SHELL_CSS}\n{card_css}\n{theme_css}")
    } else {
        format!("{}\n{}\n{}\n{}", assets.css, EXPORT_SHELL_CSS, card_css, theme_css)
    };
    let mode = if assets.dark { "dark" } else { "light" };
    let (themed, themed_root_fs) = themed_vars(
        &assets.vars,
        &assets.root_font_size,
        assets.dark,
        theme,
    );
    let mut html_style = format!("color-scheme:{mode}");
    for (k, v) in &themed {
        html_style.push_str(&format!(";{k}:{v}"));
    }
    // 根字号钉当前档位：应用字号是根字号 rem 缩放，导出
    // 文档不钉则在查看端恒按默认 16px 渲染（缺口一）。
    // 置于变量段之后：保持 color-scheme + 变量段的既有
    // 序列化前缀形态（导出冒烟的主题钉死口径按此锚）。
    if !themed_root_fs.is_empty() {
        html_style.push_str(
            &format!(";font-size:{}", themed_root_fs));
    }
    let page_bg = theme.page_bg(assets.dark).unwrap_or(page_bg);
    let body_style = format!(
        " style=\"background-color:{};color:var(--text-main,CanvasText)\"",
        moment_core::escape_attr(page_bg)
    );
    format!(
        "<!doctype html>\n<html lang=\"{}\" data-export-theme=\"{mode}\"{} style=\"{}\"><head><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width,initial-scale=1\"><meta name=\"color-scheme\" content=\"{mode}\"><title>{}</title><style>{}</style></head><body{}><main class=\"moment-export-shell\">{}<div class=\"{}\">{}</div></main></body></html>",
        moment_core::escape_attr(&crate::i18n::current()),
        theme_margin_attr(theme),
        moment_core::escape_attr(&html_style),
        moment_core::escape_text(name),
        css,
        body_style,
        header,
        body_class,
        content
    )
}

/// 模型渲染正文（合并分段专用：列表路径无实时快照与
/// 栏布局语境，恒单列模型渲染；doc_to_html 自身的回退
/// 支为栏布局感知版、独立在位于其函数内，不共用本点）。
fn blocks_content_html(
    doc: &[Node],
    files: &std::collections::HashMap<String, ExportFile>,
    att_names: &std::collections::HashMap<String, String>,
    image_opts: moment_core::ExportImageOptions,
) -> String {
    let mut c = String::new();
    for n in doc {
        block_html(n, files, att_names, image_opts, &mut c);
    }
    c
}

/// 手工页眉（chrome 快照缺失时的回退支本体，
/// doc_to_html 与合并分段共用单点）：头像过图片
/// 白名单、长标题字号按 UTF-16 单元数判（原版口径）。
fn manual_header_html(name: &str, subtitle: &str, avatar_url: Option<&str>) -> String {
    // C-30：页眉头像 src 过图片白名单，被拦回落
    // 默认头像（原版导出页眉同走 safeImageUrl 口径）
    let avatar_markup = match avatar_url {
        Some(u) => {
            let safe = moment_core::safe_image_url(u);
            if safe.is_empty() {
                export_avatar_fallback()
            } else {
                format!("<img src=\"{}\" alt=\"avatar\">", moment_core::escape_attr(&safe))
            }
        }
        None => export_avatar_fallback(),
    };
    // 原版口径：String.length（UTF-16 单元数）判长标题
    let title_size = if name.encode_utf16().count() > 5 { "11px" } else { "14px" };
    format!(
        "<header class=\"moment-export-header\" aria-label=\"{}\" style=\"height:185px\">\
         <span class=\"moment-export-control moment-export-back\" aria-hidden=\"true\">{}</span>\
         <div class=\"moment-export-dock\"><div class=\"moment-export-avatar\">{avatar_markup}</div>\
         <div class=\"moment-export-title-pill\"><h1 class=\"note-title\" style=\"font-size:{title_size}\">{}</h1></div>\
         <div class=\"moment-export-meta\">{}</div></div>\
         <span class=\"moment-export-control moment-export-more\" aria-hidden=\"true\">{}</span></header>",
        moment_core::escape_attr(&crate::i18n::t("export.header_label")),
        crate::icons::export_back_markup(),
        moment_core::escape_text(name),
        moment_core::escape_text(subtitle),
        crate::icons::export_dots_markup()
    )
}

/// 合并分段的定位与分隔口径（merged_doc_to_html
/// 注入）：section 自成块、篇间分隔线 + 间距；打印
/// 时逐篇起新页（首篇不分页，PDF 合并经同页打印帧同
/// 文档直用）。
const EXPORT_SECTION_CSS: &str = ".export-section{position:relative;overflow:hidden}.export-section+.export-section{border-top:1px solid var(--border-color,GrayText);margin-top:8px}@media print{.export-section{page-break-before:always}.export-section:first-child{page-break-before:auto}}";

/// 合并分段（多选导出「合并为一份」Web 口径，
/// impl_list_multiselect）：单篇 section——内联本
/// 篇底色、承载本篇手工页眉与正文（列表路径无实
/// 时快照，恒走模型渲染回退支，与单篇同体）。各
/// 篇底色互不污染（不共用一套底，保真不为合并
/// 牺牲，与原生 mergedDocument 同口径）。
pub(crate) fn doc_section_html(
    title: &str,
    doc: &[Node],
    subtitle: &str,
    avatar_url: Option<&str>,
    page_bg: &str,
    dark: bool,
    files: &std::collections::HashMap<String, ExportFile>,
    att_names: &std::collections::HashMap<String, String>,
    image_opts: moment_core::ExportImageOptions,
) -> String {
    let name = {
        let t = title.trim();
        if t.is_empty() { crate::i18n::t("editor.untitled") } else { t.to_string() }
    };
    let name = name.as_str();
    let theme = crate::export_theme_hosts::active_tokens();
    // 色板页底覆写分段底（模式认调用方合并
    // 文档模式，与 merged_doc_to_html 同套）。
    let page_bg = theme.page_bg(dark).unwrap_or(page_bg);
    format!(
        "<section class=\"export-section\" style=\"background-color:{};color:var(--text-main,CanvasText)\"><main class=\"moment-export-shell\">{}<div class=\"editor-body\">{}</div></main></section>",
        moment_core::escape_attr(page_bg),
        manual_header_html(name, subtitle, avatar_url),
        blocks_content_html(doc, files, att_names, image_opts)
    )
}

/// 合并文档（多选导出「合并为一份」）：壳组装与
/// doc_to_html 同口径（模式/变量钉入 <html>、CSS
/// 回退支 + 分段 CSS），body 为逐篇 section 顺序
/// 拼接、底色取首篇（section 各带本篇底色，body
/// 底只作分段外露边）。
pub(crate) fn merged_doc_to_html(
    title: &str,
    sections: &[String],
    page_bg: &str,
    assets: &ExportAssets,
) -> String {
    let name = {
        let t = title.trim();
        if t.is_empty() { crate::i18n::t("editor.untitled") } else { t.to_string() }
    };
    let name = name.as_str();
    let card_css = moment_core::EXPORT_CARD_LAYOUT_CSS;
    let theme = crate::export_theme_hosts::active_tokens();
    let theme_css = moment_core::EXPORT_THEME_CSS;
    let css = if assets.css.trim().is_empty() {
        format!("{EXPORT_FALLBACK_CSS}\n{EXPORT_SHELL_CSS}\n{EXPORT_SECTION_CSS}\n{card_css}\n{theme_css}")
    } else {
        format!("{}\n{}\n{}\n{}\n{}", assets.css, EXPORT_SHELL_CSS, EXPORT_SECTION_CSS, card_css, theme_css)
    };
    let mode = if assets.dark { "dark" } else { "light" };
    let (themed, _) = themed_vars(
        &assets.vars,
        &assets.root_font_size,
        assets.dark,
        theme,
    );
    let mut html_style = format!("color-scheme:{mode}");
    for (k, v) in &themed {
        html_style.push_str(&format!(";{k}:{v}"));
    }
    let page_bg = theme.page_bg(assets.dark).unwrap_or(page_bg);
    let body_style = format!(
        " style=\"background-color:{};color:var(--text-main,CanvasText)\"",
        moment_core::escape_attr(page_bg)
    );
    format!(
        "<!doctype html>\n<html lang=\"{}\" data-export-theme=\"{mode}\"{} style=\"{}\"><head><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width,initial-scale=1\"><meta name=\"color-scheme\" content=\"{mode}\"><title>{}</title><style>{}</style></head><body{}>{}</body></html>",
        moment_core::escape_attr(&crate::i18n::current()),
        theme_margin_attr(theme),
        moment_core::escape_attr(&html_style),
        moment_core::escape_text(name),
        css,
        body_style,
        sections.join("\n")
    )
}

/// 导出图片元素（原版 imageElement 口径）：无可用文件时是
/// 「图片未能导出」占位。
fn export_img_html(
    file: Option<&ExportFile>,
    class: &str,
    image_opts: moment_core::ExportImageOptions,
    out: &mut String,
) {
    match file {
        Some(f) => out.push_str(&moment_core::export_img_html(
            class,
            &moment_core::recompress_data_url(&f.data_url, image_opts),
            &f.name,
        )),
        None => out.push_str(
            &moment_core::export_media_placeholder_html(
                &crate::i18n::t("export.img_failed"),
            ),
        ),
    }
}

/// cardLayout 声明供数（二期导出认声明）：只供
/// 选择键所指实际生效件（card_layout_hosts
/// effective_declaration 单点，与详情提示/正文
/// 同认；仅安装多件未选不进导出）；无生效件
/// 回 "[]"（默认骨架逐字不变）。纯函数供锁测。
fn card_layouts_from_installed(
    installed_json: &str,
    selected: Option<&str>,
) -> String {
    match crate::card_layout_hosts::
        effective_declaration(installed_json, selected)
    {
        Some(raw) => Value::Array(vec![raw]).to_string(),
        None => "[]".to_string(),
    }
}

fn active_card_layouts_json() -> String {
    // 存储面认 card_layout_hosts 单点（非 wasm
    // 回 None，与缺失/坏账同形，不触 js-sys）。
    match crate::card_layout_hosts::
        effective_declaration_from_storage()
    {
        Some(raw) => Value::Array(vec![raw]).to_string(),
        None => "[]".to_string(),
    }
}

/// 链接/音乐卡（下沉 A：模板与统一判定单源
/// core `export_link_card_html`，本面只抽 meta
/// 字段与本地化回退标签；未解析骨架判定先行；
/// 二期认 cardLayout 声明走 styled 臂）。
fn export_link_card_html(node: &Node, is_music: bool, out: &mut String) {
    // 未解析音乐卡（用户 2026-12-09 裁定）：判
    // 定与模板走 core 单源，已解析卡不入本支。
    if is_music
        && moment_core::music_card_export_is_skeleton(
            node.status.as_deref().unwrap_or(""),
            node.meta
                .as_ref()
                .and_then(|m| m.get("title"))
                .and_then(|v| v.as_str())
                .unwrap_or(""),
            node.url.as_deref().unwrap_or(""),
            crate::blocks::file_id(node).is_some(),
        )
    {
        out.push_str(&moment_core::export_music_skeleton_html(
            node.url.as_deref().unwrap_or(""),
        ));
        return;
    }
    let meta = node.meta.clone().unwrap_or(Value::Null);
    let mget = |k: &str| {
        meta.get(k)
            .and_then(|v| v.as_str())
            .unwrap_or("")
            .to_string()
    };
    out.push_str(&moment_core::export_link_card_html_styled(
        is_music,
        node.url.as_deref().unwrap_or(""),
        &mget("title"),
        &mget("name"),
        &mget("subtitle"),
        &mget("source"),
        &mget("type"),
        &mget("cover"),
        &crate::i18n::t("export.music_link"),
        &crate::i18n::t("export.web_link"),
        &active_card_layouts_json(),
    ));
}

/// 文件卡（下沉 A：模板与 meta 拼法单源 core
/// `export_file_card_html`，本面只查文件表与
/// 节点名）。
fn export_file_card_html(
    node: &Node,
    files: &std::collections::HashMap<String, ExportFile>,
    att_names: &std::collections::HashMap<String, String>,
    out: &mut String,
) {
    let f = crate::blocks::file_id(node).and_then(|id| files.get(&id));
    // 名回退链与编辑页文件行同源：节点名 → 清单
    // 名（字节缺失时清单名在位不丢，线 AE）→
    // 本地化回退词（core 模板承接末级）。
    let node_name = node
        .name
        .as_deref()
        .filter(|s| !s.is_empty())
        .or_else(|| {
            crate::blocks::file_id(node)
                .and_then(|id| att_names.get(&id))
                .map(String::as_str)
        })
        .unwrap_or("");
    out.push_str(&moment_core::export_file_card_html(
        f.is_some(),
        f.map(|x| x.name.as_str()).unwrap_or(""),
        f.map(|x| x.mime.as_str()).unwrap_or(""),
        f.map(|x| x.size as i64).unwrap_or(0),
        f.map(|x| x.data_url.as_str()).unwrap_or(""),
        node_name,
        &crate::i18n::t("export.att_name"),
        &crate::i18n::t("export.att_download"),
    ));
}

/// 视频块（下沉 A：文件优先 + http(s) 白名单 +
/// preload/aria-label 单源 core
/// `export_video_html`，本面只查文件表与 URL）。
fn export_video_html(
    node: &Node,
    files: &std::collections::HashMap<String, ExportFile>,
    out: &mut String,
) {
    let f = crate::blocks::file_id(node).and_then(|id| files.get(&id));
    out.push_str(&moment_core::export_video_html(
        f.is_some(),
        f.map(|x| x.name.as_str()).unwrap_or(""),
        f.map(|x| x.data_url.as_str()).unwrap_or(""),
        node.url.as_deref().unwrap_or(""),
        &crate::i18n::t("export.video_failed"),
    ));
}

/// 行内原子导出面（引用+callout+二期短代码）：core
/// inlines_to_html 对 typed 子节点递归压平（保字无
/// 面），Web 导出在此给 quote/callout 原子包
/// span.mn-atom-* 面（类名与编辑/只读面单口径
/// blocks::atom_face_class，样式 EXPORT_FALLBACK_CSS
/// 与活样式 editor.css 同值），其余节点逐个走 core
/// 行内渲染不变。MD 导出仍 core 压平保字序（扩展
/// 语法归 core 路，未自创）。
fn inlines_to_html_atoms(nodes: &[Node]) -> String {
    let mut out = String::new();
    for n in nodes {
        if matches!(
            n.node_type.as_deref(),
            Some(
                "quote" | "callout" | "codeBlock" | "heading" | "todo"
                    | "bulleted-list" | "numbered-list" | "divider"
                    | "formula" | "mathBlock" | "image" | "gallery"
                    | "imageTextRow"
            )
        ) {
            let cls = crate::blocks::atom_face_class(n);
            // 短代码内文是字面：包 <code> 与 core HTML 保真
            // 面同形，标记形逐字不解析。文本型原子内文
            // 递归行内渲染（highlight 字段/字面双读与
            // bold 等标记不被 plain_text 压平，I1）；
            // 列表/媒体/公式等维持纯文本面。
            if n.node_type.as_deref() == Some("codeBlock") {
                let text = moment_core::escape_text(&n.plain_text())
                    .replace('\n', "<br>");
                // 语言 data-lang chip 面（I2，core
                // inline_html 同形）；无语言恒旧形。
                match moment_core::code_lang(n) {
                    Some(l) => out.push_str(&format!(
                        "<span class=\"{cls}\" data-lang=\"{l}\"><code class=\"language-{l}\">{text}</code></span>"
                    )),
                    None => out.push_str(&format!(
                        "<span class=\"{cls}\"><code>{text}</code></span>"
                    )),
                }
            } else if matches!(
                n.node_type.as_deref(),
                Some("formula" | "mathBlock")
            ) {
                // 公式原子面渲染 MathML（线 AE：旧纯
                // 文本面出裸 tex，与编辑页公式面分
                // 叉；core 公式面单源）。
                let display =
                    n.node_type.as_deref() == Some("mathBlock");
                out.push_str(&format!(
                    "<span class=\"{cls}\">{}</span>",
                    moment_core::export_math_html(
                        &n.plain_text(),
                        display
                    )
                ));
            } else if matches!(
                n.node_type.as_deref(),
                Some("quote" | "callout" | "heading" | "todo")
            ) {
                let inner = inlines_to_html_atoms(
                    n.children.as_deref().unwrap_or(&[]),
                );
                let inner = if inner.is_empty() {
                    moment_core::escape_text(&n.plain_text())
                        .replace('\n', "<br>")
                } else {
                    inner
                };
                out.push_str(&format!("<span class=\"{cls}\">{inner}</span>"));
            } else {
                let text = moment_core::escape_text(&n.plain_text())
                    .replace('\n', "<br>");
                out.push_str(&format!("<span class=\"{cls}\">{text}</span>"));
            }
        } else {
            out.push_str(&inlines_to_html(std::slice::from_ref(n)));
        }
    }
    out
}

/// 列表 HTML 递归单点（与 iOS listHTML 同构）：
/// 项内容 = 非列表子节点行内渲染 + 嵌套子列表
/// 递归入 li；项自身 text 在首。
fn list_html(
    node: &Node,
    files: &std::collections::HashMap<String, ExportFile>,
    att_names: &std::collections::HashMap<String, String>,
) -> String {
    let ty = node.node_type.as_deref().unwrap_or("");
    let items: Vec<String> = node
        .children
        .as_deref()
        .unwrap_or(&[])
        .iter()
        .map(|it| {
            let mut kids: Vec<Node> = Vec::new();
            if let Some(t) = &it.text {
                kids.push(Node {
                    text: Some(t.clone()),
                    ..Default::default()
                });
            }
            let mut nested = String::new();
            for k in it.children.as_deref().unwrap_or(&[]) {
                match k.node_type.as_deref() {
                    Some("bulleted-list" | "numbered-list") => {
                        nested.push_str(&list_html(k, files, att_names));
                    }
                    _ => kids.push(k.clone()),
                }
            }
            format!("{}{}", inlines_to_html_atoms(&kids), nested)
        })
        .collect();
    moment_core::export_list_html(
        ty == "numbered-list",
        list_start(node) as i64,
        &items,
    )
}

/// MD 源段落导出渲染（core 解析树单源）：文件表
/// 转 core 形、标注标题双键（变体名与
/// md.callout.* 键）同填语言包值。
fn md_tree_html(
    text: &str,
    files: &std::collections::HashMap<String, ExportFile>,
    image_opts: moment_core::ExportImageOptions,
) -> String {
    let core_files: std::collections::HashMap<
        String,
        moment_core::ExportMdFile,
    > = files
        .iter()
        .map(|(fid, f)| {
            (
                fid.clone(),
                moment_core::ExportMdFile {
                    name: f.name.clone(),
                    mime: f.mime.clone(),
                    data_url: f.data_url.clone(),
                },
            )
        })
        .collect();
    let mut titles = std::collections::HashMap::new();
    for v in ["note", "tip", "important", "warning", "caution"] {
        titles.insert(
            v.to_string(),
            crate::i18n::t(&format!("callout.{v}")),
        );
    }
    // 解析树默认标题键（md.callout.* 语言包同键
    // 直填，含白名单外样式的默认题）。
    for k in [
        "abstract", "bug", "caution", "danger", "example",
        "failure", "important", "info", "note", "question",
        "quote", "success", "tip", "todo", "warning",
    ] {
        titles.insert(
            format!("md.callout.{k}"),
            crate::i18n::t(&format!("md.callout.{k}")),
        );
    }
    moment_core::export_md_tree_html_with_options(
        text,
        &core_files,
        false,
        false,
        &moment_core::ExportMdTreeLabels {
            img_failed: crate::i18n::t("export.img_failed"),
            callout_titles: titles,
        },
        image_opts,
    )
}

fn block_html(
    node: &Node,
    files: &std::collections::HashMap<String, ExportFile>,
    att_names: &std::collections::HashMap<String, String>,
    image_opts: moment_core::ExportImageOptions,
    out: &mut String,
) {
    let ty = node.node_type.as_deref().unwrap_or("paragraph");
    let inner = inlines_to_html_atoms(node.children.as_deref().unwrap_or(&[]));
    match ty {
        "heading" => {
            // 审计 E-16：原版 renderBlock 结构——
            // div.note-text.note-heading 包 hN，level 钳
            // 1..6、缺省 2（导出局部钳制，不动编辑器
            // heading_level 的 C-03 无上限口径）；内容
            // renderInline ≈ 行内标记渲染，沿用
            // inlines_to_html(children)。
            out.push_str(&moment_core::export_heading_html(
                crate::blocks::heading_level(node),
                "note-text note-heading",
                &inner,
            ));
        }
        "quote" => {
            // 行内标记保真（线 AE 与 iOS 同改判）：编
            // 辑页引用面渲染标记，兜底走行内渲染单
            // 点（旧纯文本压平丢粗/斜/码/高亮）。
            out.push_str(&moment_core::export_quote_html(&inner, true));
        }
        "callout" => {
            // 变体卡单源（线 AE 统一：旧 note-markdown
            // 裸 div 丢变体标题/底色，与编辑页标注
            // 卡分叉；core 模板 + 变体标题语言键与
            // 编辑面同源）。
            let v = crate::blocks::callout_variant(node);
            out.push_str(&moment_core::export_callout_html(
                v,
                &crate::i18n::t(&format!("callout.{v}")),
                &inner,
            ));
        }
        "todo" => {
            // 结构同 E-16；正文行内标记保真（同
            // quote 臂改判）。
            let c = crate::blocks::todo_checked(node);
            // 勾形分叉：Web 裸 ✓（iOS span 包裹），
            // core 模板 check_html 入参承接。
            out.push_str(&moment_core::export_todo_html(c, "✓", &inner));
        }
        "paragraph" => {
            // MD 源段落分发（线 AE，与编辑页预览同
            // 门：无行内原子 ∧ md_classify 在位）：
            // 双态 MD 内容存储形 = paragraph + MD
            // 源文本，编辑页经解析树呈现；兜底旧分
            // 发按 runs 直出、表格/公式/标题源符号
            // 字面入导出（列表多选导出恒走本路）—
            // 改走 core MD 解析树单源渲染。
            let plain = node.plain_text();
            if !crate::blocks::has_inline_atom(node)
                && crate::blocks::md_classify(&plain).is_some()
            {
                out.push_str(&md_tree_html(&plain, files, image_opts));
            } else {
                out.push_str(&moment_core::export_paragraph_html(
                    "note-text note-paragraph",
                    &inner,
                ));
            }
        }
        "image" => {
            let f = crate::blocks::file_id(node).and_then(|id| files.get(&id));
            let mut img = String::new();
            export_img_html(f, "standalone-image", image_opts, &mut img);
            out.push_str(&moment_core::export_figure_html(
                "note-media note-image",
                &img,
            ));
        }
        "gallery" => {
            let items = crate::blocks::gallery_items(node);
            let mut inner = String::new();
            if items.is_empty() {
                inner.push_str(
                    &moment_core::export_media_placeholder_html(
                        &crate::i18n::t("export.gallery_empty"),
                    ),
                );
            } else {
                for item in &items {
                    match item {
                        crate::blocks::GalleryItem::File(id) => {
                            export_img_html(files.get(id), "gallery-image", image_opts, &mut inner)
                        }
                        // C-08/C-30：{url} 条目按原版 imageHtml
                        // 口径——过图片白名单，非空直出 img，
                        // 被拦出「图片未能导出」占位
                        crate::blocks::GalleryItem::Url(u) => {
                            let safe = moment_core::safe_image_url(u);
                            if safe.is_empty() {
                                inner.push_str(
                                    &moment_core::export_media_placeholder_html(
                                        &crate::i18n::t("export.img_failed"),
                                    ),
                                );
                            } else {
                                inner.push_str(&moment_core::export_img_html(
                                    "gallery-image",
                                    &moment_core::escape_attr(
                                        &moment_core::recompress_data_url(
                                            &safe, image_opts,
                                        ),
                                    ),
                                    &crate::i18n::t("export.img_alt"),
                                ));
                            }
                        }
                    }
                }
            }
            out.push_str(&moment_core::export_gallery_html(
                &crate::i18n::t("export.gallery_label"),
                &inner,
            ));
        }
        "attachment" => {
            let f = crate::blocks::file_id(node).and_then(|id| files.get(&id));
            match f {
                Some(file) if file.mime.starts_with("image/") => {
                    out.push_str("<figure class=\"note-media note-attachment-image\">");
                    export_img_html(Some(file), "standalone-image", image_opts, out);
                    out.push_str("</figure>");
                }
                _ => export_file_card_html(node, files, att_names, out),
            }
        }
        // 图文卡/行（下沉 A：图片链与模板单源 core
        // `export_img_text_html`，本面只查文件表与
        // attrs.url；URL 回退补齐跨端存量图）。
        "imgTextCard" | "imageTextRow" => {
            let f = crate::blocks::file_id(node).and_then(|id| files.get(&id));
            out.push_str(&moment_core::export_img_text_html(
                ty == "imageTextRow",
                &node.plain_text(),
                &crate::i18n::t("export.card_text_hint"),
                &crate::i18n::t("export.img_failed"),
                &moment_core::recompress_data_url(
                    f.map(|x| x.data_url.as_str()).unwrap_or(""),
                    image_opts,
                ),
                f.map(|x| x.name.as_str()).unwrap_or(""),
                node.attrs.url.as_deref().unwrap_or(""),
            ));
        }
        "link-card" => export_link_card_html(node, false, out),
        "musicCard" => {
            // 带 fileId 的 musicCard 在编辑器里是音频附件
            // 文件行（blocks.rs 同口径），导出走文件卡
            // （字节缺失亦文件行、名走清单回退，线
            // AE）；其余才是链接/音乐卡。
            if crate::blocks::file_id(node).is_some() {
                export_file_card_html(node, files, att_names, out)
            } else {
                export_link_card_html(node, true, out)
            }
        }
        "video" => export_video_html(node, files, out),
        // 块级公式 typed 形：公式面单源（裸 tex
        // 直出与编辑页公式面分叉，线 AE）。
        "mathBlock" => {
            out.push_str(&format!(
                "<div class=\"note-text\">{}</div>",
                moment_core::export_math_html(&node.plain_text(), true)
            ));
        }
        "formula" => {
            out.push_str(&format!(
                "<div class=\"note-text\">{}</div>",
                moment_core::export_math_html(&node.plain_text(), false)
            ));
        }
        "codeBlock" => {
            // 分叉：Web <pre> 直包（iOS <pre><code>），
            // core nested_code 入参承接。
            out.push_str(&moment_core::export_code_block_html(
                &node.plain_text(),
                false,
                node.attrs.lang.as_deref(),
            ));
        }
        // 分叉：Web 裸 <hr>（iOS 渐变类），core
        // note_class 入参承接。
        "divider" => out.push_str(&moment_core::export_divider_html(false, true)),
        "decorative_divider" => {
            let t = node
                .attrs
                .text
                .clone()
                .unwrap_or_else(|| {
                    let raw = node.plain_text();
                    raw.trim_start_matches('-').trim_end_matches('-').trim().to_string()
                });
            out.push_str(&moment_core::export_decorative_divider_html(&t));
        }
        "bulleted-list" | "numbered-list" => {
            // E-17 ①：start>1 出 <ol start="N">（marked
            // 口径，core export_list_html 单源）；嵌套
            // 子列表递归入 li（线 AE：旧行内原子面
            // 把子列表压成芯片、与编辑页嵌套结构
            // 分叉，与 iOS listHTML 同构）。
            out.push_str(&list_html(node, files, att_names));
        }
        _ => {
            if !inner.is_empty() {
                out.push_str(&format!("<p>{inner}</p>"));
            }
        }
    }
}

/// manifest 附件名表单点（fileId → 名）：MD/HTML
/// 双导出共用——文件字节缺失时名回退链的清单
/// 面（编辑页文件行同源，线 AE 补 HTML 面）。
pub(crate) fn manifest_att_names(
    manifest_raw: &str,
) -> std::collections::HashMap<String, String> {
    let manifest: Value =
        serde_json::from_str(manifest_raw).unwrap_or(Value::Null);
    manifest
        .get("attachments")
        .and_then(Value::as_object)
        .map(|atts| {
            atts.iter()
                .filter_map(|(fid, e)| {
                    e.get("name")
                        .and_then(Value::as_str)
                        .map(|n| (fid.clone(), n.to_string()))
                })
                .collect()
        })
        .unwrap_or_default()
}

/// 语义 Markdown 导出门面（导出整链下沉批）：文档
/// 导出图片选项持久化（线 AS）：localStorage
/// 单键 JSON（core `ExportImageOptions` 同形），
/// 编辑面板与多选面板同源读写；缺省/非法回关。
pub(crate) fn load_export_image_options(
) -> moment_core::ExportImageOptions {
    #[cfg(not(target_arch = "wasm32"))]
    {
        return moment_core::ExportImageOptions::default();
    }
    #[cfg(target_arch = "wasm32")]
    web_sys::window()
        .and_then(|w| w.local_storage().ok().flatten())
        .and_then(|st| {
            st.get_item("moment_export_image_opts_v1").ok().flatten()
        })
        .map(|s| moment_core::ExportImageOptions::from_json(&s))
        .unwrap_or_default()
}

pub(crate) fn store_export_image_options(
    opts: moment_core::ExportImageOptions,
) {
    #[cfg(not(target_arch = "wasm32"))]
    let _ = opts;
    #[cfg(target_arch = "wasm32")]
    if let Some(st) = web_sys::window()
        .and_then(|w| w.local_storage().ok().flatten())
    {
        let _ = st.set_item(
            "moment_export_image_opts_v1",
            &opts.to_json(),
        );
    }
}

/// 拼装单源在 core `export_md::memo_to_markdown`
/// （原版 export.js toSemanticMarkdown 口径与分叉
/// 裁定见 core 模块头），本面只做平台注入——文件
/// 表/附件名表（manifest）/本地化文案/卡块预渲染。
/// 卡臂已下沉 core（下沉 A）：五型臂单源
/// core `card_block_md`，本面不再预渲染注入。
pub(crate) fn memo_to_markdown(
    title: &str,
    doc: &[Node],
    files: &std::collections::HashMap<String, ExportFile>,
    manifest_raw: &str,
    image_opts: moment_core::ExportImageOptions,
) -> String {
    let (core_files, att_names, labels, doc_value) =
        core_export_inputs(doc, files, manifest_raw);
    moment_core::memo_to_markdown_with_options(
        title,
        &doc_value,
        &core_files,
        &att_names,
        &labels,
        image_opts,
    )
}

/// MD 资产包导出门面（线 AM）：core
/// `memo_to_markdown_asset_bundle_prefixed` 单源，
/// 本面只做平台注入（与单文件面同输入组装）。
pub(crate) fn memo_to_markdown_asset_bundle(
    title: &str,
    doc: &[Node],
    files: &std::collections::HashMap<String, ExportFile>,
    manifest_raw: &str,
    asset_prefix: &str,
    image_opts: moment_core::ExportImageOptions,
) -> moment_core::MdAssetBundle {
    let (core_files, att_names, labels, doc_value) =
        core_export_inputs(doc, files, manifest_raw);
    moment_core::memo_to_markdown_asset_bundle_prefixed_with_options(
        title,
        &doc_value,
        &core_files,
        &att_names,
        &labels,
        asset_prefix,
        image_opts,
    )
}

/// 资产包 zip 组装（线 AM）：MD 在前、资产按
/// 首次引用序，core `build_zip` 确定性单源。
pub(crate) fn md_bundle_zip(
    md_name: &str,
    bundle: &moment_core::MdAssetBundle,
) -> Option<Vec<u8>> {
    let mut entries: Vec<(String, Vec<u8>)> = vec![(
        md_name.to_string(),
        bundle.markdown.clone().into_bytes(),
    )];
    for asset in &bundle.assets {
        entries.push((asset.path.clone(), asset.bytes.clone()));
    }
    moment_core::zip_store::build_zip(&entries)
        .ok()
        .filter(|zip| !zip.is_empty())
}

fn core_export_inputs(
    doc: &[Node],
    files: &std::collections::HashMap<String, ExportFile>,
    manifest_raw: &str,
) -> (
    std::collections::HashMap<String, moment_core::ExportMdFile>,
    std::collections::HashMap<String, String>,
    moment_core::ExportMdLabels,
    Value,
) {
    let att_names = manifest_att_names(manifest_raw);
    let core_files: std::collections::HashMap<
        String,
        moment_core::ExportMdFile,
    > = files
        .iter()
        .map(|(fid, f)| {
            (
                fid.clone(),
                moment_core::ExportMdFile {
                    name: f.name.clone(),
                    mime: f.mime.clone(),
                    data_url: f.data_url.clone(),
                },
            )
        })
        .collect();
    let labels = moment_core::ExportMdLabels {
        image_named: crate::i18n::t("export.md_image_named"),
        image_plain: crate::i18n::t("export.md_image_plain"),
        img_alt: crate::i18n::t("export.img_alt"),
        att_name: crate::i18n::t("export.att_name"),
        caption: crate::i18n::t("export.md_caption"),
        callout_note: crate::i18n::t("callout.note"),
        callout_tip: crate::i18n::t("callout.tip"),
        callout_warning: crate::i18n::t("callout.warning"),
        callout_important: crate::i18n::t("callout.important"),
        callout_caution: crate::i18n::t("callout.caution"),
    };
    let doc_value = match serde_json::to_value(doc) {
        Ok(v) => v,
        Err(e) => {
            // 序列化失败即整篇无从导出：决策记行、
            // 以空文档面回落（标题行仍出），不静默。
            diag::log(
                "EDIT",
                &format!("export md doc serialize failed: {e} src=editor-export"),
            );
            Value::Array(Vec::new())
        }
    };
    (core_files, att_names, labels, doc_value)
}

/// 浏览器下载一段文本（原版下载口径：a[download] 挂进 body
/// 再 click、随后移除，object URL 延迟 1s 才撤销——游离锚点
/// 的 click 在 Safari 上可能不触发下载，同步撤销也会掐断
/// 刚启动的下载）。
pub(crate) fn download_text(filename: &str, text: &str, mime: &str) {
    let Some(window) = web_sys::window() else {
        return;
    };
    let Some(document) = window.document() else {
        return;
    };
    let parts = js_sys::Array::new();
    parts.push(&wasm_bindgen::JsValue::from_str(text));
    let opts = web_sys::BlobPropertyBag::new();
    opts.set_type(mime);
    let Ok(blob) = web_sys::Blob::new_with_str_sequence_and_options(&parts, &opts) else {
        return;
    };
    download_blob(filename, &blob, &window, &document);
}

/// 浏览器下载一段字节（多选 ZIP 容器出口，与
/// download_text 同锚点口径：挂 body 再 click、
/// object URL 延迟 1s 撤销）。
pub(crate) fn download_bytes(filename: &str, bytes: &[u8], mime: &str) {
    let Some(window) = web_sys::window() else {
        return;
    };
    let Some(document) = window.document() else {
        return;
    };
    let arr = js_sys::Uint8Array::from(bytes);
    let parts = js_sys::Array::new();
    parts.push(&arr);
    let opts = web_sys::BlobPropertyBag::new();
    opts.set_type(mime);
    let Ok(blob) = web_sys::Blob::new_with_u8_array_sequence_and_options(&parts, &opts) else {
        return;
    };
    download_blob(filename, &blob, &window, &document);
}

/// 下载尾段单点（文本/字节共用）：object URL →
/// 隐藏锚点 click → 1s 后撤销。
fn download_blob(
    filename: &str,
    blob: &web_sys::Blob,
    window: &web_sys::Window,
    document: &web_sys::Document,
) {
    let Ok(url) = web_sys::Url::create_object_url_with_blob(blob) else {
        return;
    };
    if let Ok(a) = document.create_element("a") {
        if let Ok(a) = a.dyn_into::<web_sys::HtmlAnchorElement>() {
            a.set_href(&url);
            a.set_download(filename);
            let _ = a.set_attribute("style", "display:none");
            if let Some(body) = document.body() {
                let _ = body.append_child(&a);
            }
            a.click();
            a.remove();
            let revoke = wasm_bindgen::closure::Closure::once_into_js(move || {
                let _ = web_sys::Url::revoke_object_url(&url);
            });
            let _ = window.set_timeout_with_callback_and_timeout_and_arguments_0(
                revoke.unchecked_ref(),
                1000,
            );
        }
    }
}

/// 编辑器副行时间格式（对齐原版 timeAgo 今日形态：24h 设备
/// H:mm，否则上午/下午 h:mm）。
pub(crate) fn time_label(ms: i64) -> String {
    let d = js_sys::Date::new(&wasm_bindgen::JsValue::from_f64(ms as f64));
    let h = d.get_hours();
    let m = d.get_minutes();
    if crate::list::is_24h() {
        return format!("{h}:{m:02}");
    }
    let (ap, h12) = if h < 12 {
        ("上午", if h == 0 { 12 } else { h })
    } else {
        ("下午", if h == 12 { 12 } else { h - 12 })
    };
    format!("{ap} {h12}:{m:02}")
}

#[cfg(test)]
mod tests {
    /// exportTheme 变量覆写：色板换值、字阶缩放
    /// 字号变量与根字号、边距基准注入；默认
    /// 令牌逐字不变（负对照）。
    #[test]
    fn themed_vars_palette_type_margin() {
        use super::{theme_margin_attr, themed_vars};
        let vars = vec![
            ("--text-main".to_string(), "#000".to_string()),
            ("--md-heading-h1".to_string(), "26px".to_string()),
            ("--radius-22".to_string(), "22px".to_string()),
        ];
        let theme = moment_core::resolve_export_theme(
            &serde_json::json!({"version": 1,
                "palette": "sepia", "typeScale": "large",
                "margin": "wide"}),
        );
        let (out, root) =
            themed_vars(&vars, "16px", false, theme);
        let get = |k: &str| {
            out.iter()
                .find(|(key, _)| key == k)
                .map(|(_, v)| v.as_str())
        };
        assert_eq!(get("--text-main"), Some("#3d2f23"));
        assert_eq!(get("--page-bg"), Some("#f7f0e3"));
        assert_eq!(get("--md-heading-h1"), Some("29.25px"));
        assert_eq!(get("--radius-22"), Some("22px"));
        assert_eq!(get("--export-margin-base"), Some("16px"));
        assert_eq!(root, "18.00px");
        assert_eq!(
            theme_margin_attr(theme),
            " data-export-theme-margin=\"wide\""
        );
        let (out, root) = themed_vars(
            &vars,
            "16px",
            false,
            moment_core::ExportThemeTokens::default(),
        );
        assert_eq!(out, vars);
        assert_eq!(root, "16px");
        assert_eq!(
            theme_margin_attr(
                moment_core::ExportThemeTokens::default()
            ),
            ""
        );
    }

    /// cardLayout 导出供数：只供选择键所指生效
    /// 件；多件已装启用未选/停用/坏账不入
    /// （负对照：旧全启用件供数形态必红）。
    #[test]
    fn card_layouts_from_installed_extracts_enabled() {
        use super::card_layouts_from_installed;
        let installed = r#"{
          "b.style":{"enabled":true,"manifest":{"id":"b.style","cardLayout":{"version":1,"variants":[{"layout":"row"}]}}},
          "a.off":{"enabled":false,"manifest":{"id":"a.off","cardLayout":{"version":1,"variants":[{"layout":"compact"}]}}},
          "c.plain":{"enabled":true,"manifest":{"id":"c.plain"}}
        }"#;
        assert_eq!(
            card_layouts_from_installed(
                installed, Some("b.style")),
            r#"[{"variants":[{"layout":"row"}],"version":1}]"#
        );
        assert_eq!(
            card_layouts_from_installed(installed, None),
            "[]");
        assert_eq!(
            card_layouts_from_installed(
                installed, Some("a.off")),
            "[]");
        assert_eq!(
            card_layouts_from_installed(
                "not json", Some("b.style")),
            "[]");
        assert_eq!(
            card_layouts_from_installed(
                "{}", Some("b.style")),
            "[]");
    }

    /// E-16：快照缺失时 block_html 兜底四臂 + callout
    /// 与原版 renderBlock 结构同构。（清单去重/E-13
    /// 文件名截断测已随 export_text 下沉迁 core，
    /// 孤儿文档注释合流时清理。）
    #[test]
    fn fallback_block_html_matches_render_block() {
        use super::{doc_to_html, ExportAssets};
        use moment_core::Node;
        let doc: Vec<Node> = serde_json::from_str(
            r#"[
              {"type":"paragraph","children":[{"text":"正文"}]},
              {"type":"heading","attrs":{"level":3},"children":[{"text":"标题"}]},
              {"type":"heading","attrs":{"level":9},"children":[{"text":"超界"}]},
              {"type":"quote","children":[{"text":"引\n言"}]},
              {"type":"todo","attrs":{"checked":true},"children":[{"text":"待办"}]},
              {"type":"todo","attrs":{"checked":false},"children":[{"text":"未办"}]},
              {"type":"callout","children":[{"text":"提示"}]}
            ]"#,
        )
        .unwrap();
        let assets = ExportAssets {
            css: String::new(),
            snapshot_html: None,
            chrome_html: None,
            header_height: 0.0,
            dark: false,
            vars: Vec::new(),
            root_font_size: String::new(),
            layout: "single".to_string(),
        };
        let html = doc_to_html(
            "t",
            &doc,
            "",
            None,
            "",
            &assets,
            &std::collections::HashMap::new(),
            &std::collections::HashMap::new(),
            None,
        moment_core::ExportImageOptions::default(),
        );
        assert!(html.contains(
            "<div class=\"note-text note-paragraph\">正文</div>"
        ));
        assert!(html.contains(
            "<div class=\"note-text note-heading\"><h3>标题</h3></div>"
        ));
        // level 钳 1..6（原版 renderBlock 口径）
        assert!(html.contains("<h6>超界</h6>"));
        assert!(html.contains(
            "<div class=\"note-text\"><blockquote>引<br>言</blockquote></div>"
        ));
        assert!(html.contains(
            "<div class=\"note-text note-todo is-checked\"><span class=\"todo-checkbox is-checked\" aria-hidden=\"true\">✓</span><span class=\"todo-text\">待办</span></div>"
        ));
        assert!(html.contains(
            "<div class=\"note-text note-todo\"><span class=\"todo-checkbox\" aria-hidden=\"true\"></span><span class=\"todo-text\">未办</span></div>"
        ));
        // callout 变体卡单源（线 AE）：变体底色 +
        // 标题（callout.note）+ 正文，与编辑页标
        // 注卡同形；负对照旧 note-markdown 裸 div
        // 不复现。
        assert!(html.contains(
            "<div class=\"note-callout\" style=\"background:var(--callout-note-bg)\"><div class=\"callout-header\"><span class=\"callout-icon\" aria-hidden=\"true\" style=\"color:var(--callout-note-icon)\">i</span><span class=\"callout-title\">注意</span></div><div class=\"callout-body\">提示</div></div>"
        ));
        assert!(!html.contains("note-markdown")); 
    }

    /// E-17 ②③：真实列表节点导出——与 measure_e17_list_export
    /// 同夹具（有序三项 + 无序父项含加粗/链接、二级嵌套两子项、
    /// 次项）。行内标记须按源文本口径保留（原版列表块存全量
    /// 源文本、blockToMarkdown 直出），嵌套子项只在自身行出现、
    /// 不得拼进父项行尾。本夹具的 numbered-list 无 attrs.start
    /// → 按 1 起编（① 的 start 承载见
    /// list_export_honors_attrs_start）。
    #[test]
    fn list_export_keeps_inline_marks_and_nested_items_on_own_lines() {
        use super::memo_to_markdown;
        use moment_core::Node;
        let doc: Vec<Node> = serde_json::from_str(
            r#"[
              {"type":"numbered-list","id":"la","children":[
                {"type":"list-item","id":"la1","children":[{"text":"甲项"}]},
                {"type":"list-item","id":"la2","children":[{"text":"乙项"}]},
                {"type":"list-item","id":"la3","children":[{"text":"丙项"}]}
              ]},
              {"type":"bulleted-list","id":"lb","children":[
                {"type":"list-item","id":"lb1","children":[
                  {"text":"父项"},
                  {"text":"粗体","bold":true},
                  {"text":"与"},
                  {"type":"link","url":"https://example.com","children":[{"text":"链接"}]},
                  {"type":"bulleted-list","id":"lb1s","children":[
                    {"type":"list-item","id":"lb1s1","children":[{"text":"子项一"}]},
                    {"type":"list-item","id":"lb1s2","children":[{"text":"子项二"}]}
                  ]}
                ]},
                {"type":"list-item","id":"lb2","children":[{"text":"次项"}]}
              ]}
            ]"#,
        )
        .unwrap();
        let md = memo_to_markdown(
            "列表实测",
            &doc,
            &std::collections::HashMap::new(),
            "{}",
            moment_core::ExportImageOptions::default(),
        );
        assert_eq!(
            md,
            "\u{feff}# 列表实测\n\n1. 甲项\n2. 乙项\n3. 丙项\n\n- 父项**粗体**与[链接](https://example.com)\n  - 子项一\n  - 子项二\n- 次项\n"
        );
    }

    /// E-17 ①：attrs.start 全链——存储 JSON 带 start=3 的
    /// numbered-list（measure 夹具有序三项）导出逐字 3/4/5；
    /// 序列化往返 start 不丢；无 start 的存量节点序列化不
    /// 冒出 start 字段（字节不变）、导出按 1 起编；嵌套子
    /// 列表各用自身 start。
    #[test]
    fn list_export_honors_attrs_start() {
        use super::memo_to_markdown;
        use moment_core::Node;
        let raw = r#"[
          {"type":"numbered-list","id":"la","attrs":{"start":3},"children":[
            {"type":"list-item","id":"la1","children":[{"text":"甲项"}]},
            {"type":"list-item","id":"la2","children":[{"text":"乙项"}]},
            {"type":"list-item","id":"la3","children":[{"text":"丙项"}]}
          ]},
          {"type":"numbered-list","id":"ln","children":[
            {"type":"list-item","id":"ln1","children":[
              {"text":"外层"},
              {"type":"numbered-list","id":"ln1s","attrs":{"start":5},"children":[
                {"type":"list-item","id":"ln1s1","children":[{"text":"内一"}]},
                {"type":"list-item","id":"ln1s2","children":[{"text":"内二"}]}
              ]}
            ]}
          ]}
        ]"#;
        let doc: Vec<Node> = serde_json::from_str(raw).unwrap();
        // 存储往返：start 字段逐字保留
        let back = serde_json::to_string(&doc).unwrap();
        assert!(back.contains(r#""start":3"#), "roundtrip lost start: {back}");
        assert!(back.contains(r#""start":5"#), "roundtrip lost nested start: {back}");
        let md = memo_to_markdown(
            "列表实测",
            &doc,
            &std::collections::HashMap::new(),
            "{}",
            moment_core::ExportImageOptions::default(),
        );
        assert_eq!(
            md,
            "\u{feff}# 列表实测\n\n3. 甲项\n4. 乙项\n5. 丙项\n\n1. 外层\n   5. 内一\n   6. 内二\n"
        );
        // 无 start 存量节点：序列化不回写多余字段、导出按 1
        let plain: Vec<Node> = serde_json::from_str(
            r#"[{"type":"numbered-list","id":"lx","children":[
              {"type":"list-item","id":"lx1","children":[{"text":"首项"}]}
            ]}]"#,
        )
        .unwrap();
        let back2 = serde_json::to_string(&plain).unwrap();
        assert!(!back2.contains("start"), "phantom start written: {back2}");
        assert!(!back2.contains("attrs"), "phantom attrs written: {back2}");
        let md2 = memo_to_markdown("", &plain, &std::collections::HashMap::new(), "{}", moment_core::ExportImageOptions::default());
        assert_eq!(md2, "\u{feff}1. 首项\n");
    }

    /// E-17 ① HTML 导出：start>1 出 <ol start="N">（marked
    /// 口径），start=1/缺失只出 <ol>。
    #[test]
    fn list_html_export_honors_attrs_start() {
        use super::{doc_to_html, ExportAssets};
        use moment_core::Node;
        let doc: Vec<Node> = serde_json::from_str(
            r#"[
              {"type":"numbered-list","id":"la","attrs":{"start":3},"children":[
                {"type":"list-item","id":"la1","children":[{"text":"甲项"}]}
              ]},
              {"type":"numbered-list","id":"lb","children":[
                {"type":"list-item","id":"lb1","children":[{"text":"首项"}]}
              ]}
            ]"#,
        )
        .unwrap();
        let assets = ExportAssets {
            css: String::new(),
            snapshot_html: None,
            chrome_html: None,
            header_height: 0.0,
            dark: false,
            vars: Vec::new(),
            root_font_size: String::new(),
            layout: "single".to_string(),
        };
        let html = doc_to_html(
            "t",
            &doc,
            "",
            None,
            "",
            &assets,
            &std::collections::HashMap::new(),
            &std::collections::HashMap::new(),
            None,
        moment_core::ExportImageOptions::default(),
        );
        assert!(html.contains("<ol start=\"3\">"), "missing start attr: {html}");
        assert!(html.contains("<ol><li>首项</li></ol>"), "start=1 must stay bare: {html}");
    }

    /// G3：真 codeBlock 导出补围栏——围栏长 = 正文最长
    /// 连续反引号串 + 1（下限 3），与 MD 源段落臂分开。
    #[test]
    fn true_code_block_exports_fenced() {
        use super::memo_to_markdown;
        use moment_core::Node;
        let doc: Vec<Node> = serde_json::from_str(
            r#"[
              {"type":"codeBlock","id":"c1","children":[{"text":"let s = \"``\";\nlet t = 1;"}]},
              {"type":"codeBlock","id":"c2","children":[{"text":"内含 ``` 围栏"}]}
            ]"#,
        )
        .unwrap();
        let md = memo_to_markdown("", &doc, &std::collections::HashMap::new(), "{}", moment_core::ExportImageOptions::default());
        assert_eq!(
            md,
            "\u{feff}```\nlet s = \"``\";\nlet t = 1;\n```\n\n````\n内含 ``` 围栏\n````\n"
        );
    }

    /// G3：真 callout 导出补变体头——五变体逐一、未知/
    /// 缺失归一 NOTE；正文逐行 > 前缀。
    #[test]
    fn true_callout_exports_variant_header() {
        use super::memo_to_markdown;
        use moment_core::Node;
        let doc: Vec<Node> = serde_json::from_str(
            r#"[
              {"type":"callout","id":"k1","calloutType":"warning","children":[{"text":"小心\n两行"}]},
              {"type":"callout","id":"k2","calloutType":"tip","children":[{"text":"诀窍"}]},
              {"type":"callout","id":"k3","calloutType":"important","children":[{"text":"重要"}]},
              {"type":"callout","id":"k4","calloutType":"caution","children":[{"text":"警示"}]},
              {"type":"callout","id":"k5","calloutType":"weird","children":[{"text":"未知变体"}]},
              {"type":"callout","id":"k6","children":[{"text":"缺失变体"}]}
            ]"#,
        )
        .unwrap();
        let md = memo_to_markdown("", &doc, &std::collections::HashMap::new(), "{}", moment_core::ExportImageOptions::default());
        assert_eq!(
            md,
            "\u{feff}> [!WARNING]\n> 小心\n> 两行\n\n> [!TIP]\n> 诀窍\n\n> [!IMPORTANT]\n> 重要\n\n> [!CAUTION]\n> 警示\n\n> [!NOTE]\n> 未知变体\n\n> [!NOTE]\n> 缺失变体\n"
        );
    }

    /// G3 回归：MD 源段落（paragraph 存源码）导出仍原文
    /// 直出——默认臂只剩段落一义，不被真型两臂误伤。
    #[test]
    fn md_source_paragraph_still_exports_raw() {
        use super::memo_to_markdown;
        use moment_core::Node;
        let doc: Vec<Node> = serde_json::from_str(
            r#"[
              {"type":"paragraph","id":"s1","children":[{"text":"```\nlet x = 1;\n```"}]},
              {"type":"paragraph","id":"s2","children":[{"text":"> [!NOTE]\n> 提示"}]}
            ]"#,
        )
        .unwrap();
        let md = memo_to_markdown("", &doc, &std::collections::HashMap::new(), "{}", moment_core::ExportImageOptions::default());
        assert_eq!(md, "\u{feff}```\nlet x = 1;\n```\n\n> [!NOTE]\n> 提示\n");
    }

    /// E-17 ② 补充：列表项内其余行内标记的源形折回——斜 *、
    /// 删 ~~、行内码 `（与 core 字面折叠规范同口径）；链接
    /// url 含 ) 时用尖角形（原版 inline_link 插入口径）。
    #[test]
    fn list_export_folds_other_inline_marks() {
        use super::memo_to_markdown;
        use moment_core::Node;
        let doc: Vec<Node> = serde_json::from_str(
            r#"[
              {"type":"bulleted-list","id":"lb","children":[
                {"type":"list-item","id":"lb1","children":[
                  {"text":"斜","italic":true},
                  {"text":"删","strikethrough":true},
                  {"text":"码","code":true},
                  {"type":"link","url":"https://example.com/a(b)","children":[{"text":"链"}]}
                ]}
              ]}
            ]"#,
        )
        .unwrap();
        let md = memo_to_markdown(
            "",
            &doc,
            &std::collections::HashMap::new(),
            "{}",
        moment_core::ExportImageOptions::default(),
        );
        assert_eq!(
            md,
            "\u{feff}- *斜*~~删~~`码`[链](<https://example.com/a(b)>)\n"
        );
    }

    /// 行内原子导出面：quote/callout/codeBlock 原子出 mn-atom-*
    /// 面 span 与同行文本混排、变体类随 calloutType，
    /// 未知变体回落 note；负对照普通文本不带原子面。
    #[test]
    fn inline_atom_export_face() {
        use super::doc_to_html;
        use moment_core::Node;
        let doc: Vec<Node> = serde_json::from_str(
            r#"[{"id":"p1","type":"paragraph","children":[
              {"text":"前文"},
              {"id":"q1","type":"quote","children":[{"text":"引文"}]},
              {"text":"中段"},
              {"id":"c1","type":"callout","calloutType":"warning","children":[{"text":"小心"}]},
              {"id":"c2","type":"callout","calloutType":"weird","children":[{"text":"未知"}]},
              {"id":"k1","type":"codeBlock","children":[{"text":"let x = **字面** <tag>"}]},
              {"text":"尾文"}]}]"#,
        )
        .unwrap();
        let html = doc_to_html(
            "t", &doc, "", None, "", &bare_assets(),
            &std::collections::HashMap::new(), &std::collections::HashMap::new(), None,
        moment_core::ExportImageOptions::default(),
        );
        assert!(html.contains("<span class=\"mn-atom mn-atom-quote\">引文</span>"), "{html}");
        assert!(html.contains("mn-atom-callout mn-atom-callout-warning"), "{html}");
        assert!(html.contains("mn-atom-callout mn-atom-callout-note"), "{html}");
        assert!(html.contains(".mn-atom-quote"), "fallback css atom face: {html}");
        // 二期短代码：mn-atom-code 面 + <code> 包裹、字面
        // 标记不解析、尖括号转义；兜底 CSS 同步在位。
        assert!(
            html.contains(
                "<span class=\"mn-atom mn-atom-code\"><code>let x = **字面** &lt;tag&gt;</code></span>"
            ),
            "{html}"
        );
        assert!(html.contains(".mn-atom-code"), "fallback css code face: {html}");
        // 语言面（I2）：原子 data-lang chip + 块级 pre
        // data-lang/language- 类；无语言旧形见上负对照。
        let doc_lang: Vec<Node> = serde_json::from_str(
            r#"[{"id":"p1","type":"paragraph","children":[
              {"id":"k1","type":"codeBlock","attrs":{"lang":"rust"},
               "children":[{"text":"let x = 1;"}]}]},
             {"id":"c1","type":"codeBlock","attrs":{"lang":"swift"},
              "children":[{"text":"let a = 1"}]}]"#,
        )
        .unwrap();
        let html_lang = doc_to_html(
            "t", &doc_lang, "", None, "", &bare_assets(),
            &std::collections::HashMap::new(), &std::collections::HashMap::new(), None,
        moment_core::ExportImageOptions::default(),
        );
        assert!(
            html_lang.contains(
                "<span class=\"mn-atom mn-atom-code\" data-lang=\"rust\"><code class=\"language-rust\">let x = 1;</code></span>"
            ),
            "{html_lang}"
        );
        assert!(
            html_lang.contains(
                "<pre data-lang=\"swift\" class=\"language-swift\">let a = 1</pre>"
            ),
            "{html_lang}"
        );
        let plain: Vec<Node> = serde_json::from_str(
            r#"[{"id":"p1","type":"paragraph","children":[{"text":"纯文本"}]}]"#,
        )
        .unwrap();
        let html2 = doc_to_html(
            "t", &plain, "", None, "", &bare_assets(),
            &std::collections::HashMap::new(), &std::collections::HashMap::new(), None,
        moment_core::ExportImageOptions::default(),
        );
        assert!(!html2.contains("<span class=\"mn-atom"), "{html2}");
        // 扩集逐型导出面（2026-12-12）：heading/todo/列表/
        // divider/formula/image 同行 mn-atom 单集类名，
        // 无 mn-atom-inline 分叉残留。
        let doc3: Vec<Node> = serde_json::from_str(
            r#"[{"id":"p1","type":"paragraph","children":[
              {"text":"前"},
              {"id":"h1","type":"heading","attrs":{"level":1},"children":[{"text":"题"}]},
              {"id":"t1","type":"todo","attrs":{"checked":false},"children":[{"text":"办"}]},
              {"id":"b1","type":"bulleted-list","children":[{"id":"i1","type":"list-item","children":[{"text":"项"}]}]},
              {"id":"d1","type":"divider"},
              {"id":"f1","type":"formula","children":[{"text":"x^2"}]},
              {"id":"g1","type":"image","attrs":{"fileId":""}},
              {"text":"后"}]}]"#,
        )
        .unwrap();
        let html3 = doc_to_html(
            "t", &doc3, "", None, "", &bare_assets(),
            &std::collections::HashMap::new(), &std::collections::HashMap::new(), None,
        moment_core::ExportImageOptions::default(),
        );
        for cls in [
            "mn-atom-heading1", "mn-atom-todo", "mn-atom-bullet",
            "mn-atom-divider", "mn-atom-formula", "mn-atom-image",
        ] {
            assert!(html3.contains(cls), "{cls}: {html3}");
        }
        assert!(!html3.contains("mn-atom-inline"), "{html3}");
    }

    fn bare_assets() -> super::ExportAssets {
        super::ExportAssets {
            css: String::new(),
            snapshot_html: None,
            chrome_html: None,
            header_height: 0.0,
            dark: false,
            vars: Vec::new(),
            root_font_size: String::new(),
            layout: "single".to_string(),
        }
    }

    /// 缺口一（audit_export_web_sync_20261203）：根字号须
    /// 钉进导出 <html>——应用字号是根字号 rem 缩放，不钉
    /// 则导出物在查看端恒按默认 16px 渲染、当前档位丢失。
    /// 负对照：未采集到根字号时不冒出 font-size。
    #[test]
    fn export_html_pins_root_font_size() {
        use super::doc_to_html;
        use moment_core::Node;
        let doc: Vec<Node> =
            serde_json::from_str(r#"[{"type":"paragraph","children":[{"text":"正文"}]}]"#)
                .unwrap();
        let mut assets = bare_assets();
        assets.root_font_size = "19px".to_string();
        let html = doc_to_html(
            "t",
            &doc,
            "",
            None,
            "",
            &assets,
            &std::collections::HashMap::new(),
            &std::collections::HashMap::new(),
            None,
        moment_core::ExportImageOptions::default(),
        );
        let hs = html.find("<html").unwrap();
        let tag_end = hs + html[hs..].find('>').unwrap();
        assert!(
            html[..tag_end].contains("font-size:19px"),
            "root font size not pinned: {}",
            &html[..tag_end]
        );
        let html2 = doc_to_html(
            "t",
            &doc,
            "",
            None,
            "",
            &bare_assets(),
            &std::collections::HashMap::new(),
            &std::collections::HashMap::new(),
            None,
        moment_core::ExportImageOptions::default(),
        );
        let hs2 = html2.find("<html").unwrap();
        let tag_end2 = hs2 + html2[hs2..].find('>').unwrap();
        assert!(
            !html2[..tag_end2].contains("font-size:"),
            "phantom font-size pinned: {}",
            &html2[..tag_end2]
        );
    }

    /// 缺口二：兜底模型渲染在双栏实况下按分界分进两个
    /// 物理栏（与编辑器 DOM 同形），不再压平；负对照：
    /// 单栏实况零栏 div 直出。
    #[test]
    fn export_fallback_keeps_two_columns() {
        use super::doc_to_html;
        use moment_core::Node;
        let doc: Vec<Node> = serde_json::from_str(
            r#"[
              {"type":"paragraph","id":"a","children":[{"text":"甲"}]},
              {"type":"paragraph","id":"b","children":[{"text":"乙"}]},
              {"type":"paragraph","id":"c","children":[{"text":"丙"}]},
              {"type":"paragraph","id":"d","children":[{"text":"丁"}]}
            ]"#,
        )
        .unwrap();
        let mut assets = bare_assets();
        assets.layout = "independent".to_string();
        let html = doc_to_html(
            "t",
            &doc,
            "",
            None,
            "",
            &assets,
            &std::collections::HashMap::new(),
            &std::collections::HashMap::new(),
            None,
        moment_core::ExportImageOptions::default(),
        );
        assert!(
            html.contains("editor-body export-cols export-cols-independent"),
            "wrapper class missing: {html}"
        );
        let left = html
            .find("<div class=\"editor-column\" data-editor-column=\"left\">")
            .unwrap();
        let right = html
            .find("<div class=\"editor-column\" data-editor-column=\"right\">")
            .unwrap();
        assert!(left < right);
        let between = &html[left..right];
        assert!(between.contains("甲"), "left column lost blocks: {between}");
        assert!(!between.contains("丁"), "right block leaked left: {between}");
        // 负对照：single 时无栏结构
        let html1 = doc_to_html(
            "t",
            &doc,
            "",
            None,
            "",
            &bare_assets(),
            &std::collections::HashMap::new(),
            &std::collections::HashMap::new(),
            None,
        moment_core::ExportImageOptions::default(),
        );
        assert!(
            !html1.contains("<div class=\"editor-column\""),
            "phantom columns: {html1}"
        );
        assert!(
            !html1.contains("class=\"editor-body export-cols"),
            "phantom cols class: {html1}"
        );
    }

    /// 双栏中分隔线单一区分（2026-12-28）：flow 与
    /// independent 导出壳同认 .export-cols 居中 1px
    /// 渐变线（等宽栏 + gap 对称围绕中线），旧
    /// independent 单侧内距/边框零残留；文档面内距
    /// 基准不随横屏改（屏面 24/16/40、打印 0 16，
    /// 无 852 横屏 66/7）。负对照：单栏实况无栏
    /// 结构、线规则无消费面。
    #[test]
    fn export_cols_center_divider_single() {
        use super::{doc_to_html, EXPORT_SHELL_CSS};
        use moment_core::Node;
        let line = ".moment-export-shell .editor-body.export-cols{background-image:linear-gradient(to right,transparent calc(50% - .5px),var(--border-color) calc(50% - .5px),var(--border-color) calc(50% + .5px),transparent calc(50% + .5px));background-repeat:no-repeat}";
        assert_eq!(EXPORT_SHELL_CSS.matches(line).count(), 1);
        for old in [
            "export-cols-independent>",
            "export-cols-flow{",
            "padding-right:16px;border-right",
            "export-cols-independent>.editor-column[data-editor-column=\"right\"]{padding-left:16px}",
            "852",
        ] {
            assert!(
                !EXPORT_SHELL_CSS.contains(old),
                "old divider/padding residue {old}: {EXPORT_SHELL_CSS}"
            );
        }
        // 间距对称账：等宽 1fr/1fr + 单一 gap，线在
        // 容器 50% 即 gap 中心，两侧净距恒等。
        assert!(EXPORT_SHELL_CSS.contains(
            "grid-template-columns:minmax(0,1fr) minmax(0,1fr);gap:clamp(28px,3.2vw,52px)"
        ));
        // 文档内距基准不变（不认横屏 66/7）。
        assert!(EXPORT_SHELL_CSS
            .contains("margin:0 auto;padding:24px 16px 40px"));
        assert!(EXPORT_SHELL_CSS
            .contains(".moment-export-shell{width:100%;max-width:none;margin:0;padding:0 16px}"));
        let doc: Vec<Node> = serde_json::from_str(
            r#"[
              {"type":"paragraph","id":"a","children":[{"text":"甲"}]},
              {"type":"paragraph","id":"b","children":[{"text":"乙"}]}
            ]"#,
        )
        .unwrap();
        for layout in ["flow", "independent"] {
            let mut assets = bare_assets();
            assets.layout = layout.to_string();
            let html = doc_to_html(
                "t",
                &doc,
                "",
                None,
                "",
                &assets,
                &std::collections::HashMap::new(),
                &std::collections::HashMap::new(),
                None,
                moment_core::ExportImageOptions::default(),
            );
            assert!(
                html.contains(line),
                "{layout} missing center divider: {html}"
            );
            assert!(
                !html.contains("padding-right:16px;border-right"),
                "{layout} old independent divider residue: {html}"
            );
        }
        // 负对照：单栏无栏结构（线规则在壳内但无消费面）。
        let html1 = doc_to_html(
            "t",
            &doc,
            "",
            None,
            "",
            &bare_assets(),
            &std::collections::HashMap::new(),
            &std::collections::HashMap::new(),
            None,
            moment_core::ExportImageOptions::default(),
        );
        assert!(!html1.contains("class=\"editor-body export-cols"));
    }

    /// 缺口三：video 块与带 fileId 的 musicCard 在兜底
    /// HTML/MD 中须有实形——HTML 出可播放 <video> / 文件
    /// 卡，MD 出 📎 名；此前两臂皆缺、块直接消失。
    #[test]
    fn export_video_and_music_file_arms() {
        use super::{doc_to_html, memo_to_markdown, ExportFile};
        use moment_core::Node;
        let doc: Vec<Node> = serde_json::from_str(
            r#"[
              {"type":"video","id":"v","attrs":{"fileId":"v1"}},
              {"type":"musicCard","id":"m","attrs":{"fileId":"a1"}},
              {"type":"video","id":"vu","url":"https://example.com/clip.mp4"}
            ]"#,
        )
        .unwrap();
        let mut files = std::collections::HashMap::new();
        files.insert(
            "v1".to_string(),
            ExportFile {
                name: "录像.mp4".to_string(),
                mime: "video/mp4".to_string(),
                data_url: "data:video/mp4;base64,AAAA".to_string(),
                size: 3,
            },
        );
        files.insert(
            "a1".to_string(),
            ExportFile {
                name: "歌.mp3".to_string(),
                mime: "audio/mpeg".to_string(),
                data_url: "data:audio/mpeg;base64,BBBB".to_string(),
                size: 3,
            },
        );
        let html = doc_to_html("t", &doc, "", None, "", &bare_assets(), &files, &std::collections::HashMap::new(), None, moment_core::ExportImageOptions::default());
        // 下沉 A 统一：双形带 preload="metadata"
        // （core export_video_html 单源），断言锁
        // 行为（可播 + preload + 源）不锁属性序。
        assert!(
            html.contains("<video controls")
                && html.contains("preload=\"metadata\"")
                && html.contains("src=\"data:video/mp4;base64,AAAA\""),
            "video file arm missing: {html}"
        );
        assert!(
            html.contains("src=\"https://example.com/clip.mp4\""),
            "video url arm missing: {html}"
        );
        assert!(
            html.contains("attachment-card") && html.contains("歌.mp3"),
            "music file arm missing: {html}"
        );
        let md = memo_to_markdown("t", &doc, &files, "{}", moment_core::ExportImageOptions::default());
        assert!(md.contains("📎 录像.mp4"), "md video missing: {md}");
        assert!(md.contains("📎 歌.mp3"), "md music file missing: {md}");
        assert!(
            md.contains("[https://example.com/clip.mp4](https://example.com/clip.mp4)"),
            "md video url missing: {md}"
        );
    }

    /// 导出分臂批：core 模板消费后 Web 各臂逐字不变
    /// （code <pre> 直包 / divider 裸 hr / 装饰线 /
    /// 图片 figure+占位 / 画廊网格+空占位 / 无序列表）。
    #[test]
    fn export_arms_golden_after_core_sink() {
        use super::doc_to_html;
        use moment_core::Node;
        let doc: Vec<Node> = serde_json::from_str(
            r#"[
              {"type":"codeBlock","children":[{"text":"a<b"}]},
              {"type":"divider"},
              {"type":"decorative_divider","attrs":{"text":"节一"}},
              {"type":"image","id":"i","attrs":{"fileId":"gone"}},
              {"type":"gallery","id":"g","attrs":{"items":[]}},
              {"type":"bulleted-list","children":[
                {"type":"list-item","children":[{"text":"甲"}]}
              ]}
            ]"#,
        )
        .unwrap();
        let html = doc_to_html(
            "t",
            &doc,
            "",
            None,
            "",
            &bare_assets(),
            &std::collections::HashMap::new(),
            &std::collections::HashMap::new(),
            None,
        moment_core::ExportImageOptions::default(),
        );
        // 占位文案经语言键拼期望（§55 兜底字面门：
        // 期望不写死译文，锁模板形 + 键解析双面）。
        let img_ph = format!(
            "<figure class=\"note-media note-image\"><div class=\"media-placeholder\">{}</div></figure>",
            crate::i18n::t("export.img_failed")
        );
        let gal_ph = format!(
            "<div class=\"media-placeholder\">{}</div>",
            crate::i18n::t("export.gallery_empty")
        );
        for want in [
            "<pre>a&lt;b</pre>",
            "<div class=\"note-text\"><hr></div>",
            "<div class=\"note-text note-decorative-divider\"><hr><span>节一</span></div>",
            img_ph.as_str(),
            "gallery-grid",
            gal_ph.as_str(),
            "<ul><li>甲</li></ul>",
        ] {
            assert!(html.contains(want), "missing {want}: {html}");
        }
        // 负对照：iOS 分叉形不得串入 Web 导出。
        assert!(!html.contains("<pre><code>"), "ios code form leaked: {html}");
        assert!(!html.contains("note-divider"), "ios divider form leaked: {html}");
    }

    /// 种子音乐卡未解析骨架（用户 2026-12-09 裁
    /// 定）：种子形（loading + meta null + URL）
    /// 模型导出出编辑页同构骨架（封面占位+三行
    /// 75/50/35），URL 只入锚、不充标题；已解
    /// 析卡同篇并存仍出标题卡（不回退负对照）；
    /// error 态维持既有 URL 卡（本裁定只对齐骨
    /// 架面）；兜底 CSS 带骨架几何规则。
    #[test]
    fn export_unresolved_music_card_is_skeleton() {
        use super::doc_to_html;
        use moment_core::Node;
        let doc: Vec<Node> = serde_json::from_str(
            r#"[
              {"type":"musicCard","id":"dm7","url":"https://163cn.tv/7ceoWN8","meta":null,"status":"loading"},
              {"type":"musicCard","id":"ok","url":"https://music.example.com/s/1","meta":{"title":"歌名","subtitle":"歌手","source":"示例音乐"},"status":"ready"},
              {"type":"musicCard","id":"err","url":"https://music.example.com/s/2","meta":null,"status":"error"}
            ]"#,
        )
        .unwrap();
        let html = doc_to_html(
            "最近在听的歌",
            &doc,
            "",
            None,
            "",
            &bare_assets(),
            &std::collections::HashMap::new(),
            &std::collections::HashMap::new(),
            None,
        moment_core::ExportImageOptions::default(),
        );
        // 骨架恰一份、三行齐、锚保留链接本体。
        assert_eq!(
            html.matches("link-card-skeleton-cover").count(),
            2,
            "skeleton dom + css rule: {html}"
        );
        for want in [
            "style=\"width:75%\"",
            "style=\"width:50%\"",
            "style=\"width:35%\"",
            "href=\"https://163cn.tv/7ceoWN8\"",
            ".link-card-skeleton-cover{display:block;width:100%;aspect-ratio:2.4/1",
            ".link-card-skeleton-body{padding:10px 14px 12px",
            ".link-card-skeleton-line{display:block;height:12px",
        ] {
            assert!(html.contains(want), "missing {want}: {html}");
        }
        // 负对照：未解析 URL 不作标题文本；已解析
        // 标题卡与 error URL 卡照旧。
        assert!(
            !html.contains(">https://163cn.tv/7ceoWN8<"),
            "unresolved url as title text: {html}"
        );
        assert!(html.contains("歌名"), "resolved card regressed: {html}");
        assert!(
            html.contains(">https://music.example.com/s/2<"),
            "error card arm changed: {html}"
        );
    }

    /// 缺口四：兜底文案走语言包（宿主单测以 zh-CN 内嵌
    /// 包解析）——出译文不出键名。
    #[test]
    fn export_fallback_strings_resolve_via_lang_pack() {
        use super::doc_to_html;
        use moment_core::Node;
        let doc: Vec<Node> = serde_json::from_str(
            r#"[
              {"type":"image","id":"i","attrs":{"fileId":"gone"}},
              {"type":"gallery","id":"g","attrs":{"items":[]}}
            ]"#,
        )
        .unwrap();
        let html = doc_to_html(
            "t",
            &doc,
            "",
            None,
            "",
            &bare_assets(),
            &std::collections::HashMap::new(),
            &std::collections::HashMap::new(),
            None,
        moment_core::ExportImageOptions::default(),
        );
        assert!(html.contains("图片未能导出"), "img placeholder: {html}");
        assert!(html.contains("空画廊"), "gallery placeholder: {html}");
        assert!(!html.contains("export.img_failed"), "raw key leaked: {html}");
        assert!(!html.contains("export.gallery_empty"), "raw key leaked: {html}");
    }

    /// 导出样式 parity（2026-12-12）：FALLBACK CSS
    /// 高亮须带字色+字重（mark UA 默认黑字，深色
    /// 导出黑字压黄底为用户实报缺陷）；删除线底/
    /// 列表/分隔线/链接/h4-h6 规则在场，负对照
    /// 无 color 的旧 mark 规则不得复现。
    #[test]
    fn fallback_css_md_style_parity() {
        let css = super::EXPORT_FALLBACK_CSS;
        for want in [
            ".moment-highlight{padding:1px 3px;border-radius:6px;background:var(--md-face-highlight-bg);color:var(--text-main);font-weight:var(--font-weight-bold)}",
            ".editor-body s,.editor-body del{background:rgba(127,127,127,.06);padding:0 2px}",
            ".editor-body ul{margin:.3em 0;padding-left:1.2em}",
            ".editor-body hr{border:0;height:1px",
            ".editor-body a{color:var(--color-accent)",
            ".editor-body h4{font-size:17px}",
            ".editor-body .callout-note{background:rgba(0,122,255,.07)}",
            ".editor-body .math-inline{display:inline-flex",
        ] {
            assert!(css.contains(want), "missing {want}");
        }
        assert!(
            !css.contains("background:var(--md-face-highlight-bg)}"),
            "mark without color regressed"
        );
    }

    /// 线 AE 导出抽验：全块型样本（含卡片混排）
    /// 导出 HTML 兜底 + MD 逐块对照样本块清单
    /// ——完整性（每块在位）、顺序（与样本序一
    /// 致）、字段（卡题/副题/来源/封面/文件名）
    /// 逐项断言；负对照：源符号字面泄漏、整块
    /// 消失、清单名丢失均判红。样本产物同时落
    /// 盘供报告截图（AE_EXPORT_DIR 环境变量在位
    /// 时写 HTML/MD 两份）。
    #[test]
    fn export_card_sample_crosscheck() {
        use super::{doc_to_html, memo_to_markdown, ExportAssets, ExportFile};
        use moment_core::Node;
        let doc: Vec<Node> = serde_json::from_str(
            r#"[
              {"type":"heading","attrs":{"level":2},"children":[{"text":"抽验标题"}]},
              {"type":"paragraph","children":[{"text":"正文含 "},{"text":"粗体","bold":true},{"text":" 尾"}]},
              {"type":"paragraph","children":[{"text":"公式 "},{"type":"formula","children":[{"text":"x^2"}]},{"text":" 尾"}]},
              {"type":"paragraph","children":[{"text":"| 名称 | 数值 |\n| --- | ---: |\n| 甲 | 1 |\n| 乙 | 2 |"}]},
              {"type":"paragraph","children":[{"text":"$$E=mc^2$$"}]},
              {"type":"mathBlock","children":[{"text":"a^2+b^2=c^2"}]},
              {"type":"table","children":[{"text":"格一"},{"text":"格二"}]},
              {"type":"quote","children":[{"text":"引","bold":true},{"text":"言"}]},
              {"type":"todo","attrs":{"checked":true},"children":[{"text":"办","bold":true},{"text":"完"}]},
              {"type":"callout","calloutType":"warning","children":[{"text":"注意这行"}]},
              {"type":"codeBlock","attrs":{"lang":"rust"},"children":[{"text":"let x = 1;"}]},
              {"type":"bulleted-list","children":[
                {"type":"list-item","children":[{"text":"父项"},
                  {"type":"bulleted-list","children":[
                    {"type":"list-item","children":[{"text":"子项"}]}]}]},
                {"type":"list-item","children":[{"text":"次项"}]}]},
              {"type":"link-card","url":"https://example.com/a","meta":{"title":"示例站","subtitle":"副标题文","source":"Example","type":"article","cover":"https://img.example/c.png"},"children":[{"text":"卡文"}]},
              {"type":"musicCard","url":"https://music.example/s","meta":{"title":"歌名","subtitle":"歌手","source":"网易云"},"children":[]},
              {"type":"musicCard","attrs":{"fileId":"gone1"},"children":[]},
              {"type":"musicCard","attrs":{"fileId":"aud1"},"url":"https://music.example/t","children":[]},
              {"type":"imgTextCard","attrs":{"fileId":"img1"},"children":[{"text":"图注文"}]},
              {"type":"imageTextRow","attrs":{"url":"https://img.example/r.png"},"children":[{"text":"行图注"}]},
              {"type":"embedCard","children":[{"text":"嵌入文"}]},
              {"type":"video","url":"https://example.com/clip.mp4"},
              {"type":"gallery","attrs":{"items":[{"fileId":"img1"},{"url":"https://img.example/g.png"}]}},
              {"type":"attachment","attrs":{"fileId":"pdf1"}},
              {"type":"divider"},
              {"type":"paragraph","children":[{"text":"尾段"}]},
              {"type":"paragraph","children":[{"type":"callout","calloutType":"warning","children":[{"text":"单行提示"}]}]},
              {"type":"paragraph","children":[{"text":"前文"},{"type":"callout","calloutType":"note","children":[{"text":"多行提示第一行\n第二行"}]},{"text":"后文"}]}
            ]"#,
        )
        .unwrap();
        let mut files = std::collections::HashMap::new();
        files.insert("img1".to_string(), ExportFile { name: "图.png".into(), mime: "image/png".into(), data_url: "data:image/png;base64,AAA=".into(), size: 3 });
        files.insert("aud1".to_string(), ExportFile { name: "歌.mp3".into(), mime: "audio/mpeg".into(), data_url: "data:audio/mpeg;base64,BBBB".into(), size: 4 });
        files.insert("pdf1".to_string(), ExportFile { name: "报告.pdf".into(), mime: "application/pdf".into(), data_url: "data:application/pdf;base64,CCCC".into(), size: 2048 });
        let manifest = r#"{"attachments":{"gone1":{"name":"丢失的歌.mp3","type":"audio/mpeg"}}}"#;
        let assets = ExportAssets {
            css: String::new(), snapshot_html: None, chrome_html: None,
            header_height: 0.0, dark: false, vars: Vec::new(),
            root_font_size: String::new(), layout: "single".to_string(),
        };
        let html = doc_to_html("抽验篇", &doc, "", None, "", &assets, &files, &super::manifest_att_names(manifest), None, moment_core::ExportImageOptions::default());
        let md = memo_to_markdown("抽验篇", &doc, &files, manifest, moment_core::ExportImageOptions::default());
        if let Ok(dir) = std::env::var("AE_EXPORT_DIR") {
            std::fs::create_dir_all(&dir).unwrap();
            std::fs::write(format!("{dir}/sample.html"), &html).unwrap();
            std::fs::write(format!("{dir}/sample.md"), &md).unwrap();
        }
        // HTML 逐块在位 + 字段 + 顺序（认正文区，
        // 样式表同名类不入序账）。
        let html = html
            .split("<div class=\"editor-body\">")
            .nth(1)
            .unwrap_or("")
            .to_string();
        let html_wants = [
            "<h2>抽验标题</h2>",
            "<b>粗体</b>",
            "mn-atom-formula\"><span class=\"math-inline\"><math",
            "<table class=\"md-table\">",
            "<td style=\"text-align:right\">1</td>",
            "math-display",
            "math-display",
            "格一格二",
            "<blockquote><b>引</b>言</blockquote>",
            "<span class=\"todo-text\"><b>办</b>完</span>",
            "var(--callout-warning-bg)",
            "<span class=\"callout-icon\" aria-hidden=\"true\" style=\"color:var(--callout-warning-icon)\">!</span><span class=\"callout-title\">警告</span>",
            "<pre data-lang=\"rust\" class=\"language-rust\">let x = 1;</pre>",
            "<li>父项<ul><li>子项</li></ul></li>",
            "lkc-cover-image\" src=\"https://img.example/c.png\"",
            "lkc-title\">示例站</span>",
            "lkc-subtitle\">副标题文</span>",
            "lkc-source-text\">Example</span>",
            "lkc-title\">歌名</span>",
            "attachment-name\">丢失的歌.mp3</span>",
            "attachment-name\">歌.mp3</span>",
            "itc-text\">图注文</figcaption>",
            "itr-image\" src=\"https://img.example/r.png\"",
            "itr-text\">行图注</figcaption>",
            "<p>嵌入文</p>",
            "<video controls preload=\"metadata\" src=\"https://example.com/clip.mp4\"",
            "gallery-image\" src=\"https://img.example/g.png\"",
            "attachment-name\">报告.pdf</span>",
            "attachment-meta\">application/pdf · 2.0 KB</span>",
            "<hr>",
            "尾段",
            "mn-atom-callout-warning",
            "单行提示",
            "mn-atom-callout-note",
            "多行提示第一行",
        ];
        let mut last = 0usize;
        for w in html_wants {
            let p = html[last..]
                .find(w)
                .map(|o| last + o)
                .unwrap_or_else(|| panic!("HTML missing/out-of-order {w}"));
            last = p;
        }
        for banned in ["| ---", "$$E=mc^2$$", "[!WARNING]", "attachment://", "mn-atom-bullet", "note-markdown", "<p>a^2+b^2=c^2</p>"] {
            assert!(!html.contains(banned), "HTML leaked {banned}");
        }
        // $$ 段与 typed mathBlock 两处块公式都在位。
        assert!(html.matches("math-display").count() >= 2, "{html}");
        // MD 逐块在位 + 顺序。
        let md_wants = [
            "## 抽验标题",
            "正文含 **粗体** 尾",
            "$x^2$",
            "| 名称 | 数值 |",
            "$$E=mc^2$$",
            "$$a^2+b^2=c^2$$",
            "格一格二",
            "> **引**言",
            "- [x] **办**完",
            "> [!WARNING]",
            "```rust",
            "- 父项\n  - 子项",
            "[示例站](https://example.com/a)",
            "[歌名](https://music.example/s)",
            "📎 丢失的歌.mp3",
            "📎 歌.mp3",
            "说明：图注文",
            "![图片](https://img.example/r.png)",
            "说明：行图注",
            "嵌入文",
            "[https://example.com/clip.mp4](https://example.com/clip.mp4)",
            "![图片](https://img.example/g.png)",
            "📎 报告.pdf",
            "---",
            "尾段",
            "> [!WARNING]",
            "单行提示",
            "**注意** 多行提示第一行 第二行",
        ];
        let mut last = 0usize;
        for w in md_wants {
            let p = md[last..]
                .find(w)
                .map(|o| last + o)
                .unwrap_or_else(|| panic!("MD missing/out-of-order {w}:\n{md}"));
            last = p;
        }
        assert!(!md.contains("data:audio"), "MD leaked audio data: {md}");
    }
}
