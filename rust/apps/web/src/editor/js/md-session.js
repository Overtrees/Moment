  // ═══ MD 双态回车分界（web-md-bistate 甲线 §2.3）═══
  // 源码编辑态（mdsrc）的回车语义单点：kind 取元素
  // data-mdkind（Rust 侧按 md_classify 下传、随重渲刷
  // 新）。路由四值：
  //   commit     整块提交（mdDone、退出编辑态）
  //   newline    源码内换行（放行原生续行/软换行）
  //   next-item  列表续下一项（insertText \n + 同型骨架）
  //   drop-commit 删空项行后提交（列表空项退出）
  // 分界（AL-3/AL-4 + 2026-12-08 公式改判）：code/
  // formula 非空行续行、空行提交；list 非空项续项、
  // 空项删行提交；余 kind 一律
  // 提交（与光标位置无关）。Shift+Enter 恒 newline
  // （源码内软换行、留在编辑态）。AL-5 2026-12-07
  // 用户改判：焦点转移即提交（焦点落不同 bid/新建段/
  // 离页提交原块；同块内移动、斜杠面板/工具栏交互、
  // Shift+Enter 不提交）——提交路 = 本节回车两路
  // （keydown 辅 / beforeinput 主，共用 mdEnterKey）+
  // focusout 判定 + Rust dispatch focusBlock/insertPara
  // 臂兜底，mdDone 在 Rust 侧幂等（MdEdit==id 为门），
  // 多路不双发。
  // 光标前源码文本（mdCaretLine / caretInfo / posFromNode
  // 共用单点）：按文档序累积文本节点、<br> 与块边界折
  // \n，与 mdText 用的 innerText 同口径。偏移坐标系全桥
  // 统一为源码文本（<br> 计 1，fix_md_p0_fence_hr）。
  function mdTextUpto(el, node, offset) {
    let out = '';
    let done = false;
    const walk = (n) => {
      if (done) return;
      if (n === node) {
        if (n.nodeType === 3) out += n.data.slice(0, offset);
        else for (let i = 0; i < offset && i < n.childNodes.length; i++) walk(n.childNodes[i]);
        done = true;
        return;
      }
      if (n.nodeType === 3) { out += n.data; return; }
      if (n.nodeName === 'BR') { out += '\n'; return; }
      const isBlock = n.nodeType === 1 && /^(DIV|P|LI)$/.test(n.nodeName);
      const before = out.length;
      // 与 innerText 同口径：块级前若上文未折行则先补 \n。
      // 缺此步时，列表续项 insertText 生成的「首行 inline +
      // 后续 <div> 行」会把第二行光标误判回首行，空项
      // drop-commit 永远走不成、只会反复 next-item（W2
      // 「待办提交后不渲染」本机根因，2026-12-06）。
      if (isBlock && out.length > 0 && !out.endsWith('\n')) out += '\n';
      for (const ch of n.childNodes) { walk(ch); if (done) break; }
      // 光标在本块内（done）时不补块尾 \n：补了会把行首
      // 光标误读成上一行行尾，空行回车提交永不成立
      // （fix_md_p0_fence_hr_20261207）。
      if (!done && isBlock && out.length > before && !out.endsWith('\n')) out += '\n';
    };
    // 光标在 el 本身的元素边界（空行落点 rangePoint 产
    // [el, idx] 形）：只累积 offset 之前的子节点——旧走
    // 法只遍历子节点、永不命中 el 本身，整块文本被误计
    // 为光标前文本（fix_md_p0_fence_hr_20261207）。
    // 零宽空格是空骨架光标锚（caretAnchorAfterSkel），不
    // 入源码坐标：偏移剥除与 Rust normalize_md_src_text
    // 落模型剥除同口径，rangePoint 逆映射恒等。
    if (node === el) {
      for (let i = 0; i < offset && i < el.childNodes.length; i++) walk(el.childNodes[i]);
      return out.replace(/\u200b/g, '');
    }
    for (const ch of el.childNodes) { walk(ch); if (done) break; }
    return out.replace(/\u200b/g, '');
  }
  function mdCaretLine(el) {
    // 零宽光标锚不入源码坐标（同 mdTextUpto 剥除口径）：
    // 不剥则空项/空行 body 含锚、trim 不去 U+200B，回车
    // 空项提交与公式空行提交永不成立；行文本与 offInLine
    // 不同坐标系则光标后后缀带锚前缀，公式闭合标记判定
    // suffix==='$' 永不命中、公式对破裂（双实证）。
    const text = (el.innerText || '').replace(/\u200b/g, '').replace(/\n$/, '');
    const lines = text.split('\n');
    let li = lines.length - 1;
    let offInLine = (lines[li] || '').length;
    const sel = window.getSelection();
    if (sel && sel.rangeCount && el.contains(sel.anchorNode)) {
      const upto = mdTextUpto(el, sel.anchorNode, sel.anchorOffset);
      li = Math.min(upto.split('\n').length - 1, lines.length - 1);
      offInLine = upto.length - (upto.lastIndexOf('\n') + 1);
    }
    return { lines, li, line: lines[li] || '', offInLine };
  }
  // 列表项行解析：命中返回 {nextPrefix, body}（任务项
  // 的 nextPrefix 恒未勾选；有序项序号自增）；不合项
  // 形（编辑中间态）返回 null。
  function mdItemOf(line) {
    let m = line.match(/^\s*- \[[ xX]\]\s?(.*)$/);
    if (m) return { nextPrefix: '- [ ] ', body: m[1] };
    m = line.match(/^\s*-\s?(.*)$/);
    if (m) return { nextPrefix: '- ', body: m[1] };
    m = line.match(/^\s*(\d+)\.\s?(.*)$/);
    if (m) return { nextPrefix: (parseInt(m[1], 10) + 1) + '. ', body: m[2] };
    return null;
  }
  function mdEnterRoute(el, shiftKey) {
    if (shiftKey) return 'newline';
    const kind = el.dataset.mdkind || 'none';
    if (kind === 'code' || kind === 'formula') {
      return mdCaretLine(el).line.trim() === '' ? 'commit' : 'newline';
    }
    if (kind === 'table') {
      // 表格回车：表头/分隔行回车落首数据行首格
      // （不劈行破表）；数据行回车在其下加新行；
      // 空行/空单元格行回车提交转渲染。
      const line = mdCaretLine(el).line;
      const emptyCells = /^\|[\s|]*\|$/.test(line.trim());
      return (line.trim() === '' || emptyCells) ? 'drop-commit' : 'table-row';
    }
    if (kind === 'list') {
      const item = mdItemOf(mdCaretLine(el).line);
      if (!item) return 'newline';
      return item.body.trim() === '' ? 'drop-commit' : 'next-item';
    }
    return 'commit';
  }
  // 正在提交的块：mdCommit 自行 blur 触发的 focusout 不
  // 得再走焦点转移提交（防同块重复 mdText/mdDone）。
  const mdCommitting = new Set();
  function mdCommit(el, via, nextFocus) {
    // 提交前以当前 DOM 文本终同步一次（mdText 逐事件
    // 已同步、此为恒等保险），再发 mdDone；退出焦点
    // 令块按态谓词重渲。
    mdCommitting.add(el.dataset.bid);
    dioxus.send(JSON.stringify({ op: 'mdText', id: el.dataset.bid, text: el.innerText || '' }));
    dioxus.send(JSON.stringify({ op: 'mdDone', id: el.dataset.bid, next: !!nextFocus }));
    mdNote('md链 提交（via ' + via + '）→ mdDone 发出、原块转渲染'
      + (nextFocus ? '、焦点落下一段续写' : '') + ' bid=' + el.dataset.bid);
    if (el.blur) el.blur();
    setTimeout(() => mdCommitting.delete(el.dataset.bid), 0);
  }
  function mdDropItemAndCommit(el, via) {
    const cl = mdCaretLine(el);
    const kept = cl.lines.filter((_, i) => i !== cl.li);
    dioxus.send(JSON.stringify({ op: 'mdText', id: el.dataset.bid, text: kept.join('\n') }));
    mdCommitting.add(el.dataset.bid);
    dioxus.send(JSON.stringify({ op: 'mdDone', id: el.dataset.bid, next: true }));
    mdNote('md链 空项回车（via ' + via + '）→ 删空项行后提交、转渲染、焦点落下一段 bid=' + el.dataset.bid);
    if (el.blur) el.blur();
    setTimeout(() => mdCommitting.delete(el.dataset.bid), 0);
  }
  // 回车执行单点：keydown 与 beforeinput 两路共用。
  // 返回 true = 已处理（已 preventDefault）；newline
  // 路由返回 false、放行原生续行。
  // 重入守卫：桥合成插入（续项/续行）在 WebKit 会同步
  // 派发 beforeinput insertParagraph 回到本单点——
  // execCommand insertText('\n- ') 真机实证递归爆栈
  // （Maximum call stack at mdEnterKey、「-」行暴增，
  // 2026-12-08）。合成插入期间嵌套回车一律吞掉并记
  // Diag，续项本体改 Range 直插（见下）不再经
  // execCommand 的 beforeinput 重入面。
  let mdEnterBusy = false;
  // 同物理回车双路去重：WebKit 光标在 <div> 行内时
  // keydown 已 preventDefault 处理、beforeinput
  // insertParagraph 仍到达（真机/探针实证：列表第二
  // 项回车 keydown 续项后 beforeinput 重入、合成重复
  // 递归爆栈「- - - …」同行暴增）。50ms 内同块异路
  // 到达、或 beforeinput 合成重复到达，一律吞掉并
  // 续窗；iOS beforeinput 单路正常回车间隔远超窗。
  let mdEnterLast = { bid: null, via: null, t: 0 };
  // 源码态文本直插单点（续项/粘贴共用）：Range 插入
  // <br> 分行 + 文本节点，手动派发 input 走既有同步
  // 管线；不经 execCommand（WebKit 合成 insertText
  // 含 \n 时同步派发 insertParagraph 重入回车链递归
  // 爆栈，真机 2026-12-08）。尾随空格 nbsp 承载。
  function mdInsertTextRange(el, text) {
    const sel = window.getSelection();
    let range = null;
    if (sel && sel.rangeCount && el.contains(sel.anchorNode)) {
      range = sel.getRangeAt(0);
      range.deleteContents();
    } else {
      range = document.createRange();
      range.selectNodeContents(el);
      range.collapse(false);
    }
    const frag = document.createDocumentFragment();
    let lastNode = null;
    text.split('\n').forEach((line, i) => {
      if (i > 0) { lastNode = document.createElement('br'); frag.appendChild(lastNode); }
      if (line) {
        lastNode = document.createTextNode(line.replace(/ $/, '\u00a0'));
        frag.appendChild(lastNode);
      }
    });
    range.insertNode(frag);
    if (lastNode && lastNode.nodeType === 3) {
      range.setStart(lastNode, lastNode.textContent.length);
    } else if (lastNode) {
      // 尾节点为 <br>（粘贴以换行结尾）：其后元素边界
      // 无几何锚，走文本锚单点（扩大审计同族）。
      const [pn, po] = caretAnchorAfterEl(lastNode);
      range.setStart(pn, po);
    }
    range.collapse(true);
    if (sel) { sel.removeAllRanges(); sel.addRange(range); }
    el.dispatchEvent(new InputEvent('input', {
      bubbles: true, inputType: 'insertText', data: text,
    }));
  }
  // 留编辑态回车（table-row/next-item/围栏续行）的
  // 焦点存续守卫（体检线2 A1）：插入派发 input 同步
  // 模型后重渲在宽屏 spread+前置代码块时把焦点元
  // 素摘除/移位，activeElement 落 BODY，focusout
  // commit-leave 延后复核误判真离开而提前提交
  // （1440 前置代码块确定性实证，移动视口不现）。
  // 整替口径复用既有落点守卫 __mnFocusAtMount
  // （M9/批七站立机制）：以回车后光标源码偏移武
  // 装，目标被重挂载即对新节点重落焦点+光标，用户
  // 按键/点按/组字/焦点转他块即撤防——不与用户抢
  // 焦点，延后复核见焦点回本块自然取消提交。
  function mdArmStayFocus(el, route) {
    const sel = window.getSelection();
    if (!sel || !sel.rangeCount || !el.contains(sel.anchorNode)) return;
    const off = mdTextUpto(el, sel.anchorNode, sel.anchorOffset).length;
    if (typeof window.__mnFocusAtMount === 'function') {
      window.__mnFocusAtMount(el.dataset.bid, off);
      mdNote('md链 回车留编辑态（' + route + '）→ 武装落点守卫防重渲摘焦误提交 bid='
        + el.dataset.bid + ' off=' + off);
    }
  }
  function mdEnterKey(el, shiftKey, via, ev) {
    if (mdEnterBusy) {
      ev.preventDefault();
      mdNote('md链 回车嵌套到达（via ' + via + '）→ 合成插入重入守卫吞掉、不再递归 bid=' + el.dataset.bid);
      return true;
    }
    const nowMs = Date.now();
    if (mdEnterLast.bid === el.dataset.bid && nowMs - mdEnterLast.t < 50
        && (via !== mdEnterLast.via || via === 'beforeinput')) {
      ev.preventDefault();
      mdEnterLast.t = nowMs;
      mdNote('md链 回车双路重复到达（via ' + via + '）→ 去重守卫吞掉 bid=' + el.dataset.bid);
      return true;
    }
    const route = mdEnterRoute(el, shiftKey);
    const routeWhy = { commit: '整块提交', 'drop-commit': '删空项提交',
      'next-item': '列表续下一项、不提交', newline: '源码内续行/软换行、不提交' }[route] || route;
    mdNote('md链 回车到达（via ' + via + '）→ 路由判定 ' + route + '（' + routeWhy + '）'
      + ' kind=' + (el.dataset.mdkind || 'none') + ' shift=' + !!shiftKey + ' bid=' + el.dataset.bid);
    if (route !== 'newline' || ['code', 'formula', 'table'].includes(el.dataset.mdkind || '')) {
      mdEnterLast = { bid: el.dataset.bid, via, t: nowMs };
    }
    if (route === 'newline') {
      // 代码/公式围栏内续行由桥 insertLineBreak 插 <br>（与列表
      // next-item 同机制），不放行原生 insertParagraph：
      // 原生在围栏末行回车生成 <div><br>闭合围栏</div> 且
      // 光标停在原行尾，空行位置不可达、空行提交永不
      // 成立（fix_md_p0_fence_hr_20261207 实测）。
      if (['code', 'formula', 'table'].includes(el.dataset.mdkind || '')) {
        ev.preventDefault();
        // 行内公式骨架光标居 $…$ 内、打字后停闭合 $ 前：
        // 续行直插 <br> 会把闭合标记劈到下一行、公式对
        // 破裂转纯文本（2026-12-08 全项量测实证）。光标
        // 紧贴行尾闭合标记时先跨过标记再续行，公式对
        // 完整保留、续行落标记之后。
        if (el.dataset.mdkind === 'formula') {
          const cl = mdCaretLine(el);
          const suffix = cl.line.slice(cl.offInLine);
          if ((suffix === '$' || suffix === '$$')
              && cl.line.slice(0, cl.offInLine).includes('$')) {
            const sel = window.getSelection();
            if (sel && sel.modify && sel.rangeCount) {
              // 步数不写死：光标与闭合标记之间隔零宽锚节
              // 点，character 步进是否吞锚随引擎而异——以
              // 源码偏移达标记之后为目标步进（上限防环）。
              const target = mdTextUpto(el, sel.anchorNode, sel.anchorOffset).length
                + suffix.length;
              for (let i = 0; i < 8; i++) {
                if (mdTextUpto(el, sel.anchorNode, sel.anchorOffset).length >= target) break;
                sel.modify('move', 'right', 'character');
              }
              mdNote('md链 公式续行光标紧贴闭合标记 → 先跨过 '
                + suffix + ' 再续行、公式对不破 bid=' + el.dataset.bid);
            }
          }
        }
        mdEnterBusy = true;
        try { document.execCommand('insertLineBreak'); } finally { mdEnterBusy = false; }
        mdArmStayFocus(el, 'newline');
        return true;
      }
      return false;
    }
    ev.preventDefault();
    if (route === 'commit') { mdCommit(el, via, true); return true; }
    if (route === 'drop-commit') { mdDropItemAndCommit(el, via); return true; }
    if (route === 'table-row') {
      // 表格行进：列数自表头竖线数派生。表头/分隔
      // 行只移光标至首数据行首格（无数据行则补一
      // 行）；数据行在行尾下加空行、光标落首格。
      const cl = mdCaretLine(el);
      const cols = Math.max(1,
        (cl.lines[0].match(/\|/g) || []).length - 1);
      const row = '|' + '  |'.repeat(cols);
      const lineStart = (i) => cl.lines.slice(0, i)
        .reduce((a, l) => a + l.length + 1, 0);
      mdEnterBusy = true;
      try {
        if (cl.li <= 1) {
          if (cl.lines.length > 2) {
            selectRange(el, lineStart(2) + 2, 0);
          } else {
            selectRange(el, lineStart(cl.lines.length - 1)
              + cl.lines[cl.lines.length - 1].length, 0);
            mdInsertTextRange(el, '\n' + row);
            const c2 = mdCaretLine(el);
            selectRange(el, lineStart(c2.lines.length - 1) + 2, 0);
          }
        } else {
          selectRange(el, lineStart(cl.li) + cl.line.length, 0);
          mdInsertTextRange(el, '\n' + row);
          const c2 = mdCaretLine(el);
          selectRange(el, lineStart(cl.li + 1) + 2, 0);
          void c2;
        }
      } finally { mdEnterBusy = false; }
      mdNote('md链 表格回车行进 li=' + cl.li
        + ' cols=' + cols + ' bid=' + el.dataset.bid);
      mdArmStayFocus(el, route);
      return true;
    }
    // next-item：Range 直插 <br> + 下一项目骨架（其后
    // 文本随之成新项正文），手动派发 input 经
    // processInput 的 mdText 同步落模型。不用
    // execCommand insertText('\n' + 骨架)：WebKit 在
    // 合成插入内同步派发 beforeinput insertParagraph
    // 回 mdEnterKey 递归爆栈（真机 2026-12-08 实证，
    // 探针 probe_slash_enter_webkit 锁）。骨架尾随空格
    // 以 nbsp 承载防上屏吞（与 push_skel_span 同口径，
    // mdText 臂归一回普通空格）。
    const item = mdItemOf(mdCaretLine(el).line);
    if (!item) return false;
    mdEnterBusy = true;
    try { mdInsertTextRange(el, '\n' + item.nextPrefix); }
    finally { mdEnterBusy = false; }
    mdArmStayFocus(el, route);
    return true;
  }

  // 预览面聚焦的选区键例外（线 M）：Ctrl/Cmd+A 一次全选
  // 全篇，全选后 Ctrl+C/X 与退格/删除经 nativeSpan 守卫
  // 消费；其余击键不处理、归 Dioxus 进入单点。
  function mdHitKey(e) {
    const mod = e.ctrlKey || e.metaKey;
    if (mod && !e.altKey && (e.key === 'a' || e.key === 'A')) {
      if (!document.getElementById('slash-panel') && selectAllDoc(null)) {
        e.preventDefault();
      }
    } else if (((mod && (e.key === 'c' || e.key === 'C' || e.key === 'x' || e.key === 'X'))
      || e.key === 'Backspace' || e.key === 'Delete') && nativeSpan()) {
      nativeEditSpan(e);
    }
  }

  root.addEventListener('keydown', (e) => {
    // MD 双态渲染态热区（.md-hit）键盘进入归 Dioxus onkeydown
    // 单点（enter_md_source）：热区已聚焦时击键不得经选区回落
    // 劫给上一编辑段（2026-12-06 双态合流批探针实证：聚焦
    // 代码预览按回车，列表编辑态被续项、代码态进不去）。
    // 选区键例外走 mdHitKey（线 M，见上）。
    if (e.target && e.target.closest && e.target.closest('.md-hit')) return mdHitKey(e);
    const el = editableOf(e);
    if (!el) return;
    // 组合输入守卫必须最先（原版 editor.js:2026 同口径）：面板
    // 开着时用拼音打过滤词，组合中的回车/方向键是给输入法的，
    // 绝不能被面板分支抢走应用命令（编辑态审计 D3）。keyCode
    // 229 是 IME 处理中击键的兜底信号（批 1 B-11：部分 WebKit
    // isComposing 缺失时靠它识别组字击键）。
    // 陈旧标志自愈：桥标志 true 而事件 isComposing=false
    // 且 key 可识别（Enter）= compositionend 已丢、标志
    // 与事件不一致——复位后放行本键（回车辅路），不再
    // 一票吞键。Unidentified/229 仍吞（iOS 回车主路在
    // beforeinput insertParagraph）。
    if (composing && !e.isComposing && e.key === 'Enter' && e.keyCode !== 229) {
      resetComposing('keydown-stale', el.dataset.bid);
    }
    if (composing || e.isComposing || e.keyCode === 229) {
      // 决策行只认回车拍（提交被吞的分叉点）；逐键流水
      // 跨 WASM 边界发 Diag 是组字热路径重活（229 同族）。
      if (el.dataset.btype === 'mdsrc' && e.key === 'Enter') {
        mdNote('md链 keydown key=' + e.key + ' → 组字守卫吞键、不提交'
          + '（原因：组字中 keyCode=' + e.keyCode + ' isComposing=' + !!e.isComposing
          + ' composing=' + composing + '）bid=' + el.dataset.bid);
      }
      return;
    }
    // 纵向目标列会话（B-12）：非 Up/Down 的击键即散会话。
    if (e.key !== 'ArrowUp' && e.key !== 'ArrowDown') resetArrowGoal();
    const panel = document.getElementById('slash-panel');
    if (panel) {
      if (e.key === 'ArrowDown') { e.preventDefault(); moveSel(panel, 1); return; }
      if (e.key === 'ArrowUp') { e.preventDefault(); moveSel(panel, -1); return; }
      if (e.key === 'Home') { e.preventDefault(); selEdge(panel, false); return; }
      if (e.key === 'End') { e.preventDefault(); selEdge(panel, true); return; }
      if (e.key === 'Enter') {
        e.preventDefault();
        const sel = panel.querySelector('.slash-row.sel') || panel.querySelector('.slash-row');
        if (sel) {
          const act = sel.dataset.act;
          if (act === 'link') {
            slashFollowBid = el.dataset.bid;
            dioxus.send(JSON.stringify({ op: 'slashLink', id: el.dataset.bid }));
          } else if (INLINE_ACTS.indexOf(act) >= 0) {
            if (el.dataset.btype === 'mdsrc') {
              // 源码态行内命令（双态套用批 §2.8③）：
              // 字面标记包裹、经 mdText 落源码模型
              // （元素包裹 + pasteSync 会把标记解析成
              // 行内节点、腐蚀源码形态）。
              applyInlineSource(act, el);
              dioxus.send(JSON.stringify({ op: 'mdText', id: el.dataset.bid, text: el.innerText || '', stripText: window.__mnInlineStrip ? window.__mnInlineStrip.text : null, stripPos: window.__mnInlineStrip ? window.__mnInlineStrip.pos : 0 }));
            } else {
              // applyInline 内部先捕获选区再剥离令牌（顺序反了选区会失效）
              const html = applyInline(act, el);
              dioxus.send(JSON.stringify({ op: 'pasteSync', id: el.dataset.bid, html, stripHtml: window.__mnInlineStrip ? window.__mnInlineStrip.html : null, stripPos: window.__mnInlineStrip ? window.__mnInlineStrip.pos : 0 }));
            }
            dioxus.send(JSON.stringify({ op: 'slashClose' }));
          } else {
            resetComposing('slash-apply-keydown', el.dataset.bid);
            stripSlash(el);
            // D-11：令牌起点随消息带回，转换后落点 = 起点
            //（原版 commandCaretOffset = tokenStart），不再
            // 恒落全文末尾。__mnStrip.pos 是剥离切分点。
            const spos = el.__mnStrip ? el.__mnStrip.pos : 0;
            dioxus.send(JSON.stringify({ op: 'slashApply', id: el.dataset.bid, act, html: el.innerHTML, pos: spos, comp: el.__mnStrip && el.__mnStrip.compTail > 0 ? 1 : 0 }));
          }
        }
        return;
      }
      // Esc 关斜杠面板归 Rust 全局 Esc 优先级链单一路径
      // （审计 E-15：一次只关一层），桥侧只吞键、防落入
      // 下方选区/编辑处理，不再另发 slashClose。
      if (e.key === 'Escape') { return; }
    }
    // 原生跨段选区守卫（S3）：原生选区跨段在场时编辑键直
    // 读原生端点走 replaceRange（nativeEditSpan），置于其
    // 余编辑分支之前判定。
    if (nativeEditSpan(e)) return;
    // Ctrl/Cmd+A 全选全篇接管（fix_web_select_all_doc +
    // 线 M 混合块，selectAllDoc 单点）：原生全选作用域 =
    // 焦点宿主（本游程/左栏/源码块），全选语义不随栏界/
    // 游程界/块形态变化。斜杠面板开着时不接管（过滤词
    // 编辑归原生）；单次即全篇，源码态块同（渐进退役）。
    if (!panel && (e.ctrlKey || e.metaKey) && !e.altKey
        && (e.key === 'a' || e.key === 'A') && selectAllDoc(el)) {
      e.preventDefault();
      return;
    }
    // Shift+方向扩展自 S4 起归浏览器原生：宿主内原生扩展
    // 的作用域即本游程（W 登记口径）；跨段编辑动作仍由上
    // 方守卫在动作点拦截。纯方向键对
    // 非折叠选区的收拢亦原生（crossBlockArrow 只对折叠
    // 选区生效、非折叠恒放行），Esc 不再清跨段选区（与原
    // 版单宿主同形，S3 对照账已登记）。
    if ((e.metaKey || e.ctrlKey) && !composing && !e.isComposing) {
      const k = e.key.toLowerCase();
      if (k === 'z' || k === 'y') {
        // 撤销/重做必须由应用接管（编辑态审计 D2）：放行浏览器
        // 原生 undo 只会改当前块 DOM、与模型脱节，随后 autosync
        // 还会把脱节结果落库。随消息带上全量同步与当前光标，
        // Rust 侧压栈回退并恢复焦点（D4）。事件打标供 doc 级
        // 兜底监听（B-10）防双发。
        e.preventDefault();
        e.__mnUndoHandled = true;
        const c = caretInfo(el);
        dioxus.send(JSON.stringify({
          op: (k === 'y' || e.shiftKey) ? 'redo' : 'undo',
          id: el.dataset.bid, off: c.offset, sync: collectSync(),
        }));
        return;
      }
      let cmd = null;
      if (k === 'b') cmd = 'bold';
      else if (k === 'i') cmd = 'italic';
      else if (k === 'u') cmd = 'underline';
      else if (k === 's' && e.shiftKey) cmd = 'strikeThrough';
      if (cmd) { e.preventDefault(); document.execCommand(cmd); return; }
    }
    if (e.key === 'ArrowLeft' || e.key === 'ArrowRight' || e.key === 'ArrowUp' || e.key === 'ArrowDown') {
      // 块边界处跨块（见 crossBlockArrow）；块内/首末行之外
      // 返回 false 放行原生行内移动
      if (crossBlockArrow(e, el)) return;
    }
    // 游程宿主内原生 Home/End 会落到整宿主首/末（邻块），
    // 收口为当前 [data-bid] 段首/段末（AL-7 旁路；w3 夹具
    // caretToBlockEnd 仍可保留作稳定锚点）。
    if ((e.key === 'End' || e.key === 'Home') && !e.shiftKey && !e.altKey && !e.ctrlKey && !e.metaKey) {
      e.preventDefault();
      setCaretEdge(el, e.key === 'End');
      return;
    }
    if (el.dataset.btype === 'musicInput') {
      // 音乐输入胶囊（原版 resolvePendingMusicUrl 口径）：单行
      // URL 入口。回车 = 以当前文本尝试解析；段首退格 = 只把
      // 焦点移回上一可编辑块末尾、胶囊保留（键盘删块收口
      // K4：键盘永不直接删除非文本块，删胶囊走卡片菜单）；
      // 其余按键一律原生编辑，输入事件走 musicInput 复检
      // （含 URL 即解析），绝不落 split/merge。
      if (e.key === 'Enter') {
        e.preventDefault();
        dioxus.send(JSON.stringify({ op: 'musicInput', id: el.dataset.bid, text: el.innerText || '' }));
      } else if (e.key === 'Backspace') {
        const c = caretInfo(el);
        if (c.collapsed && c.offset === 0) {
          e.preventDefault();
          dioxus.send(JSON.stringify({ op: 'musicFocusPrev', id: el.dataset.bid }));
        }
      } else if (e.key === 'Delete') {
        // 块末前向删除（K4 镜像）：只把焦点移到下一可
        // 编辑块块首、胶囊保留，绝不落 merge。
        const c = caretInfo(el);
        if (c.collapsed && textAfterCaret(el) === '') {
          e.preventDefault();
          dioxus.send(JSON.stringify({ op: 'musicFocusNext', id: el.dataset.bid }));
        }
      }
      return;
    }
    if (el.dataset.btype === 'codeBlock' || el.dataset.btype === 'mdsrc') {
      // md 源码/代码块（编辑态审计 B11）：段首退格要能合并/删块
      //（与普通段一致），不能被「直接放行原生」吞掉——原生在
      // 块首无前文可删只会无操作。回车分界：codeBlock 真型块
      // 恒块内换行（存量形态、不入双态）；mdsrc 走双态分界单
      // 点 mdEnterKey（提交/续项，newline 路由不拦截、由本臂
      // return 时放行原生续行）。
      if (el.dataset.btype === 'mdsrc' && e.key === 'Enter') {
        mdEnterKey(el, e.shiftKey, 'keydown', e);
        return;
      }
      if (e.key === 'Backspace') {
        const c = caretInfo(el);
        if (c.collapsed && c.offset === 0) {
          e.preventDefault();
          const esc = (el.innerText || '')
            .replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
            .replace(/\n/g, '<br>');
          dioxus.send(JSON.stringify({ op: 'merge', id: el.dataset.bid, html: esc }));
        }
      }
      if (e.key === 'Delete') {
        // 块末前向删除同理（B-05）：原生在块末无后文
        // 可删只会无操作，须在此发 mergeForward。
        const c = caretInfo(el);
        if (c.collapsed && textAfterCaret(el) === '') {
          e.preventDefault();
          const esc = (el.innerText || '')
            .replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
            .replace(/\n/g, '<br>');
          dioxus.send(JSON.stringify({ op: 'mergeForward', id: el.dataset.bid, html: esc }));
        }
      }
      return;
    }
    if (e.key === 'Enter') {
      e.preventDefault();
      if (e.shiftKey) {
        // Shift+Enter = 块内软换行（原版口径）：插入 <br> 后把
        // 本块 HTML 同步进模型（\n 落文本，见 core 的 Br 处理）
        document.execCommand('insertLineBreak');
        dioxus.send(JSON.stringify({ op: 'pasteSync', id: el.dataset.bid, html: el.innerHTML }));
        return;
      }
      const c = caretInfo(el);
      dioxus.send(JSON.stringify({ op: 'split', id: el.dataset.bid, before: c.beforeHtml, after: c.afterHtml }));
    } else if (e.key === 'Backspace') {
      const c = caretInfo(el);
      if (c.collapsed && c.offset === 0) {
        e.preventDefault();
        dioxus.send(JSON.stringify({ op: 'merge', id: el.dataset.bid, html: el.innerHTML }));
      }
    } else if (e.key === 'Delete') {
      // 块末前向删除并块（B-05，与段首退格对称）：
      // 折叠光标且其后无文才发 mergeForward；块内
      // 有后文时放行原生删下一字。
      const c = caretInfo(el);
      if (c.collapsed && textAfterCaret(el) === '') {
        e.preventDefault();
        dioxus.send(JSON.stringify({ op: 'mergeForward', id: el.dataset.bid, html: el.innerHTML }));
      }
    }
  });

  // 实时高亮（realtimeHighlight 事件包元素路）已退役
  // （web-editor-text-run S1）：==高亮== 与 #标签胶囊改
  // 由 core 派生涂装单点产出——inputSync 落模型后 Rust
  // 经 __mnPaint 回推涂装版 HTML，成形不再依赖 input
  // 事件时机；本桥不再就地包任何行内元素。

  // 标题编辑会话已整段迁至 Rust 侧 TitleController
  // （title_controller.rs，web-sys 直注监听）：桥不再持有
  // 任何标题状态/监听，标题输入事件在本桥 input 处理里经
  // editableOf 落空（无 data-bid）自然跳过。

  // 打字增量同步（批 4 B-4，与原版 handleEditorInput 的
  // 80ms 防抖落模型同构）：processInput 每次调用把该块标
  // 脏并重置全编辑器单例防抖，停顿 80ms 后只把脏块的当前
  // 内容以 inputSync 增量 map 发出（Rust 侧落真 doc
  // 信号 + coalesce 合并压栈，doc 派生随之即时刷新）。增
  // 量而非全量：未动块不经 apply_sync_map 重解析（其对 md
  // 相关块的归一非幂等前科，少碰即少风险）。不预置基线：
  // 只发真打过字的块；发火时块已不存在则跳过。MD 源码
  // 块同入脏集（AL-5 杀页根治）：值 = 源码前缀 + innerText
  // 纯文本（Rust apply_sync_map 按前缀分形直落单文本节
  // 点，不经 HTML 重解析）；其模型已由逐键 mdText 同步
  // 并当笔落盘，本路主要给下方卸载保险丝供尾巴，迟发
  // inputSync 对模型恒等 no-op。结构 op / 撤销自带全量
  // sync 对齐模型，脏块迟发只会恒等 no-op。
  const inputDirty = new Set();
  let inputSyncTimer = null;
  // 首脏时刻（最大等待封顶，体检线7 裁定5）：80ms 防抖
  // 连打恒重置、flush 可无限顺延，落盘真值与编辑态的
  // 差距无上界。封顶 600ms：首脏后至多 600ms 必发一
  // 笔，连续输入时落盘滞后有界（与 iOS scheduleSave
  // 0.6s 防抖同量级），停顿 80ms 的常规发火不变。
  let inputFirstDirtyAt = 0;
  // 待发尾巴保险丝（批 4 链尾产品红根治 + 体检线7
  // 裁定5 前移）：原仅 pagehide/hidden 同步暂存，覆盖
  // 关页/切后台；渲染进程崩溃/被杀无 pagehide，连打
  // 尾巴全丢。现逐键同步暂存（大块分档节流见
  // scheduleInputSync），flush 后不摘除——落盘在途崩
  // 溃同样靠它恢复；条目带暂存戳 t，Rust 侧
  // recover_pending_input 以本篇落盘 updated_at
  // 对账，戳不晚于落盘的陈旧条目只摘除不应用（删字
  // 不复活），戳晚于落盘的才是未落盘尾巴。格式
  // {bid: {h, t}}，h 为 innerHTML（MD 源码块为
  // MD_SRC_SYNC_PREFIX + 源码纯文本），t 为 ISO 串，
  // 两端同约定（ops.rs）。
  const PENDING_INPUT_KEY = 'moment_pending_input_v1';
  // 与 Rust ops.rs MD_SRC_SYNC_PREFIX 同名同格式。
  const MD_SRC_SYNC_PREFIX = '\u0000mdsrc\u0000';
  function collectInputSyncMap() {
    const map = {};
    inputDirty.forEach((dbid) => {
      const cur = root.querySelector('[data-bid="' + dbid + '"]');
      if (!cur) return;
      // 重复 bid 决策行（线 AU）：同 bid 多元素 = DOM 已与
      // 模型分叉（浏览器克隆段），同步只取首段会静默丢行；
      // 输入边界已收口多行直送，此行作残余路径的可见账。
      const dupN = root.querySelectorAll('[data-bid="' + dbid + '"]').length;
      if (dupN > 1) {
        mnNote('sync dup-bid bid=' + dbid + ' n=' + dupN + ' src=editor-js-bridge');
      }
      if (cur.dataset.btype === 'musicInput') return;
      // 组字段落延后与 collectSync 同口径（S2 陷阱 1）。
      if (composing && composingBid && dbid === composingBid) return;
      map[dbid] = cur.dataset.btype === 'mdsrc'
        ? MD_SRC_SYNC_PREFIX + (cur.innerText || '')
        : cur.innerHTML;
    });
    return map;
  }
  // 保险丝按块 id 分条持有（多篇备忘可各存其尾）：本代
  // 只动自己脏块的条目——暂存即合并，他篇条目原样保
  // 留，等其本篇打开 / 下次启动时按戳对账恢复或摘除。
  // 内存镜像免逐键 parse 全表（大条目时 parse 与写同
  // 量级）；Rust 恢复侧对 localStorage 的摘除与镜像的
  // 差只会让陈旧条目多留一轮，恢复对账按戳判陈旧，
  // 不复活。
  let stashMirror = null;
  let lastStashAt = 0;
  let stashTrailTimer = null;
  function stashPendingInput() {
    if (!inputDirty.size) return;
    const map = collectInputSyncMap();
    try {
      if (!stashMirror) {
        try { stashMirror = JSON.parse(localStorage.getItem(PENDING_INPUT_KEY) || '{}') || {}; }
        catch (_) { stashMirror = {}; }
      }
      const nowIso = new Date().toISOString();
      inputDirty.forEach((dbid) => {
        if (dbid in map) stashMirror[dbid] = { h: map[dbid], t: nowIso };
        // 组字块不在 map 内（collect 排除）：保留其组字
        // 前尾巴条目，崩溃恢复到组字前态（组字未上屏
        // 本不落模型）；块已消失的删除尾才摘条目。
        else if (!(composing && dbid === composingBid)) delete stashMirror[dbid];
      });
      if (Object.keys(stashMirror).length) {
        localStorage.setItem(PENDING_INPUT_KEY, JSON.stringify(stashMirror));
      } else {
        localStorage.removeItem(PENDING_INPUT_KEY);
      }
      lastStashAt = Date.now();
    } catch (_) {}
  }
  // 逐键暂存的节流档（量测：localStorage setItem
  // 100B≈0.07ms、10KB≈1.0ms、50KB≈4.9ms/次，探针
  // probe_flush_window ⑥）：小块逐键零窗；大块逐键写
  // 占帧比过高，按脏块内容量分档节流，尾随定时器保
  // 证最后一次键入至多迟一档入保险丝（崩溃丢失面
  // ≤档宽，仅大块），失焦/hidden/pagehide/桥拆除
  // 恒立即暂存不走节流。
  function stashThrottled() {
    let bytes = 0;
    inputDirty.forEach((dbid) => {
      const cur = root.querySelector('[data-bid="' + dbid + '"]');
      if (cur) bytes += (cur.innerHTML || '').length;
    });
    const gap = bytes > 16384 ? 100 : bytes > 2048 ? 50 : 0;
    const wait = gap - (Date.now() - lastStashAt);
    if (wait <= 0) { stashPendingInput(); return; }
    if (!stashTrailTimer) {
      stashTrailTimer = setTimeout(() => {
        stashTrailTimer = null;
        stashPendingInput();
      }, wait);
    }
  }
  function flushInputSync() {
    if (inputSyncTimer) clearTimeout(inputSyncTimer);
    inputSyncTimer = null;
    inputFirstDirtyAt = 0;
    if (!inputDirty.size) return;
    const map = collectInputSyncMap();
    inputDirty.clear();
    // 保险丝不随发送摘除（裁定5）：发送≠落盘，落盘在
    // 途崩溃靠保留条目恢复；落盘已成后条目按戳判陈
    // 旧摘除（ops.rs partition_pending_input）。
    if (Object.keys(map).length) {
      // caret 随行：智能前缀转换按剥离量映射落点保相对
      // 位置（段首打「# 标题」于后文前不跳段尾，dispatch
      // 同账）；选区不在脏块内不带该块 caret。
      const carets = {};
      const sel = window.getSelection();
      Object.keys(map).forEach((dbid) => {
        const cur = root.querySelector('[data-bid="' + dbid + '"]');
        if (cur && sel && sel.rangeCount && cur.contains(sel.anchorNode)) {
          carets[dbid] = caretInfo(cur).offset;
        }
      });
      dioxus.send(JSON.stringify({ op: 'inputSync', map, carets }));
    }
  }
  bridgeDisposers.push(() => {
    // 桥拆除时仍有未发尾巴 → 落保险丝（go_back 已先行
    // __mnSyncAll 全量落盘，此处同内容重写无害，恢复时
    // 按戳对账：落盘已成则陈旧摘除）。
    stashPendingInput();
    if (inputSyncTimer) clearTimeout(inputSyncTimer);
    inputSyncTimer = null;
    if (stashTrailTimer) clearTimeout(stashTrailTimer);
    stashTrailTimer = null;
    inputFirstDirtyAt = 0;
    inputDirty.clear();
  });
  // 离页保险丝：pagehide 是整页卸载的同步最后时机；
  // hidden 同写一份并即时 flush（部分浏览器卸载前只
  // 给 visibilitychange，且移动端切后台后页面可能被
  // 回收、不再给 pagehide；flush 发送若赶上冻结前落
  // 盘则真值即新，赶不上保险丝兜底）。
  onGlobal(window, 'pagehide', stashPendingInput);
  onGlobal(document, 'visibilitychange', () => {
    if (document.visibilityState === 'hidden') {
      stashPendingInput();
      flushInputSync();
    }
  });
  function scheduleInputSync(el) {
    const bid = el.dataset.bid;
    if (!bid) return;
    if (!inputDirty.size) inputFirstDirtyAt = Date.now();
    inputDirty.add(bid);
    // 逐键同步保险丝（大块分档节流）：崩溃/被杀无
    // pagehide 时尾巴已在 localStorage。
    stashThrottled();
    if (inputSyncTimer) clearTimeout(inputSyncTimer);
    // 80ms 防抖与 600ms 最大等待取早者。
    const capWait = inputFirstDirtyAt + 600 - Date.now();
    inputSyncTimer = setTimeout(flushInputSync, Math.max(0, Math.min(80, capWait)));
  }

  root.addEventListener('input', (e) => {
    resetArrowGoal();
    const el = editableOf(e);
    if (!el) return;
    // 陈旧组字标志自愈：input 事件 isComposing=false 而
    // 桥标志 true = compositionend 已丢，复位后照常同步
    // （旧口径在此吞掉全部后续输入同步）。inputType 带
    // Composition 的是组字自有更新（部分 Safari 该拍
    // isComposing 可为 false），误复位会让 processInput/
    // 同步/重涂在 marked text 中途介入、扰动组字选区
    // （九宫格组词光标压字排查同族守卫），不复位。
    if (composing && e.isComposing === false
        && !/Composition/.test(e.inputType || '')) {
      resetComposing('input-stale', el.dataset.bid);
    }
    if (composing) return;
    processInput(el);
  });

  // 输入管线本体（批 1 B-11 起具名化）：input 监听与组字
  // 结束重放共用同一入口。先走 B-9 错位粘贴回收（命中即
  // 还原该块并转交胶囊、跳过常规管线，与原版 resolve 后
  // return 同口径），其余分支与原监听同序。
  // 斜杠令牌侦测单点（普通段与 MD 源码段共用，双态
  // 套用批 §2.8③ 起 mdsrc 同路）：触发面（斜杠审计
  // S2，原版 token 模型）——光标之前最后一个 '/' 起、
  // 到光标为止不含空白，即为斜杠令牌，块内任意位置
  // 可触发、不限块首；锚点用光标 rect 而非块 rect
  // （长块里面板要贴着光标，不是贴着块底）。触发抑
  // 制（批 1 D-1，原版 use-slash 口径）：含当前 '/'
  // 的非空白 token（剥前导括号引号）以 http(s)://
  // 或 www. 开头时，该 '/' 是手打 URL 的一部分、不
  // 是命令触发；查询超过 30 字同样不触发。
  // URL 抑制完备化（fix/long-url-typing，任务22 遗
  // 留实证）：旧口径只认 token 起首的 scheme/www，
  // 裸域名路径（example.com/very/long/…）与中文前
  // 缀 scheme（链接：https://…，token 起首非
  // scheme）漏判——面板随打字常开，Enter 执行过滤
  // 命中的命令剥 token/转块（丢字），且每键双 rAF
  // 焦点恢复把光标拽回陈旧偏移（重排，见下）。抑
  // 制判据整替为「token 是 URL 形」：①内嵌 ://
  // （任意 scheme、任意前缀，与 iOS 同口径）或半
  // 截 https?:/{0,2}（打字中途单斜杠拍，第六合流
  // verify_live D-1 竞态实证：单斜杠拍开面板、关
  // 面消息与后续键入竞序致面板残留）；②链接
  // 目标开界 ](（相对目标 a/b 同属）；③裸域名路
  // 径：token 首个 '/' 前的尾随 host 段为多标签域
  // 名（末标签纯字母 ≥2 或全标签纯数字=IPv4，可
  // 带 :port）或单标签 host:port（localhost:8080
  // 形）。v1.2/todo（末标签单数字）、a.b/c（末标
  // 签单字母）不抑制、命令触发照常——判据锁行为
  // 边界由 probe_long_url_typing 正负对照守。
  function isUrlSlashToken(tok) {
    // 闭合链接字面后的新斜杠是命令令牌（link×B 菜单无
    // 行根治）：[文](url)/ 的末斜杠在 ) 之后，不属 URL。
    if (/\]\([^)]*\)\/[^/]*$/.test(tok)) return false;
    if (tok.includes('://') || tok.includes('](')) return true;
    if (/(?:^|[^\w-])(?:https?:\/{0,2}|www\.)/i.test(tok)) return true;
    const firstSlash = tok.indexOf('/');
    if (firstSlash <= 0) return false;
    const m = tok.slice(0, firstSlash)
      .match(/([A-Za-z0-9.-]+)(?::(\d+))?$/);
    if (!m) return false;
    const labels = m[1].split('.');
    if (labels.some((s) => !s)) return false;
    if (labels.length === 1) return !!m[2] && /[A-Za-z]/.test(m[1]);
    const last = labels[labels.length - 1];
    return (/^[A-Za-z]{2,}$/.test(last)
      || labels.every((s) => /^\d+$/.test(s)));
  }
  function slashDetect(el) {
    // 真实打字上下文恒清入口③的无令牌标记（防残留
    // 标记压掉真令牌的剥离）。
    delete el.dataset.slashNone;
    // 令牌出标记元素（混排矩阵样式丢根治）：行内种子
    // 选中打字后光标仍在 mark/code/strong/em/s 元素内，
    // 续打 /令牌 落元素内——B 套用嵌套进 A 面、涂装派生
    // 不成形（highlight×strikethrough/code×formula 实
    // 证）。令牌在元素尾时把令牌文本节点移到最外标记
    // 元素之后、光标随之，B 与 A 成同级混排。令牌不在
    // 元素尾（标记中段打 /）不搬、保持原语义。
    {
      const sel0 = window.getSelection();
      if (sel0 && sel0.rangeCount && sel0.isCollapsed) {
        const anchor = sel0.anchorNode;
        const markEl = anchor && anchor.parentElement
          ? anchor.parentElement.closest('mark,code,strong,em,s,b,i,u,a') : null;
        if (markEl && el.contains(markEl) && anchor.nodeType === 3) {
          const upto = anchor.textContent.slice(0, sel0.anchorOffset);
          const slashIx = upto.lastIndexOf('/');
          const tail = slashIx >= 0 ? upto.slice(slashIx) : '';
          if (tail && !/\s/.test(tail)
              && markEl.textContent.endsWith(tail)
              && sel0.anchorOffset === anchor.textContent.length) {
            let outer = markEl;
            while (outer.parentElement && outer.parentElement !== el
                && /^(MARK|CODE|STRONG|EM|S|B|I|U|A)$/.test(outer.parentElement.tagName)) {
              outer = outer.parentElement;
            }
            const tokenNode = anchor.splitText(slashIx);
            outer.parentNode.insertBefore(tokenNode, outer.nextSibling);
            const r = document.createRange();
            r.setStart(tokenNode, tokenNode.textContent.length);
            r.collapse(true);
            sel0.removeAllRanges();
            sel0.addRange(r);
            mnNote('slash token lifted out of mark bid=' + el.dataset.bid);
          }
        }
      }
    }
    // 零宽光标锚剥除与 caretInfo 偏移坐标同口径，
    // 否则标题尾打 / 时 query 混入锚、面板过滤无项。
    const t = (el.innerText || '').replace(/\u200b/g, '').replace(/\n$/, '');
    const panel = document.getElementById('slash-panel');
    const c = caretInfo(el);
    const before = t.slice(0, c.offset);
    const slashAt = before.lastIndexOf('/');
    const query = slashAt >= 0 ? before.slice(slashAt + 1) : null;
    let urlToken = false;
    if (slashAt >= 0) {
      // token = 光标前非空白串全段（非只到当前斜
      // 杠）：首斜杠前的 host 段与内嵌 scheme 都在
      // 其中，判据见 isUrlSlashToken。
      const tokMatch = before.match(/\S+$/);
      const tok = tokMatch ? tokMatch[0].replace(/^[([{<"'"‘]+/, '') : '';
      urlToken = isUrlSlashToken(tok);
    }
    if (query !== null && !/\s/.test(query) && query.length <= 30 && !urlToken) {
      el.dataset.slashPos = String(slashAt);
      el.dataset.slashLen = String(query.length + 1);
      const a = slashCaretAnchor(el);
      slashFollowBid = el.dataset.bid;
      slashFollowLast = a;
      dioxus.send(JSON.stringify({ op: 'slash', id: el.dataset.bid, filter: query, x: a.x, y: a.y, b: a.b }));
      // 面板入树触发 Dioxus 重渲时，mdsrc 可能短暂失焦并
      // 落到邻接 .run-host；后续过滤词打进错块、面板被关
      // （MB-C「编辑态内打 / 开菜单」失败根因）。双 rAF 等
      // 重渲落定后夺回令牌末光标。
      // 陈旧恢复守卫（fix/long-url-typing 重排根
      // 因）：旧守卫只认 activeElement===cur，游程
      // 段的 activeElement 恒为 .run-host 宿主、守
      // 卫永不命中——每键的双 rAF 恢复都在约两帧后
      // 把光标拽回该键时刻的 keepOff，打字间隔小
      // 于两帧时后续字插进已打文本中间（/heading1
      // 快打成 /headn1gi、长 URL 段内重排实证）。恢
      // 复只在光标确已离开本块时才成立：选区锚点
      // 仍在本块 = 键入正落对位置，恢复即破坏，跳
      // 过并记 Diag 决策行（同 bid 只报一次）。
      const keepBid = el.dataset.bid;
      const keepOff = slashAt + 1 + query.length;
      requestAnimationFrame(() => {
        requestAnimationFrame(() => {
          const cur = root.querySelector('[data-bid="' + keepBid + '"]');
          if (!cur || document.activeElement === cur) return;
          const sel = window.getSelection();
          if (sel && sel.rangeCount && sel.anchorNode
              && cur.contains(sel.anchorNode)) {
            mnNote('slash focus restore skipped caret-in-block bid=' + keepBid + ' src=editor-js-bridge');
            return;
          }
          if (typeof window.__mnFocus === 'function') window.__mnFocus(keepBid, keepOff);
          else focusHost(cur);
        });
      });
    } else if (panel || el.dataset.slashPos) {
      // slashPos 在位 = slash op 已发未关，面板或
      // 尚在 dioxus 队列未入 DOM，关面照发不丢。
      delete el.dataset.slashPos;
      dioxus.send(JSON.stringify({ op: 'slashClose' }));
    }
  }

  function processInput(el) {
    if (musicPasteRecover(el)) return;
    if (el.dataset.btype === 'mdsrc') {
      dioxus.send(JSON.stringify({ op: 'mdText', id: el.dataset.bid, text: el.innerText || '' }));
      // 编辑态内再套用（双态套用批 §2.8③）：源码块
      // 内打 / 同开斜杠菜单——换项经 op_convert 的
      // strip-then-wrap 换骨架、paragraph 脱骨架、
      // 行内命令走字面标记包裹（keydown 面板分支与
      // __mnInlineSrc 分流）。
      slashDetect(el);
      // 标脏入打字增量同步/卸载保险丝（AL-5 杀页根
      // 治）：mdText 已逐键落模型并当笔落盘，脏集给
      // 的是 pagehide/hidden 同步保险丝尾巴——杀页
      // 时异步落盘赶不上的最后键入靠它恢复，与普通
      // 段同口径。
      scheduleInputSync(el);
      return;
    }
    if (el.dataset.btype === 'musicInput') {
      // 音乐输入胶囊：文本只作待解析 URL 复检，绝不进斜杠
      // 检测（URL 里的 '/' 会误触面板）也不落模型
      dioxus.send(JSON.stringify({ op: 'musicInput', id: el.dataset.bid, text: el.innerText || '' }));
      return;
    }
    // 批 4 B-4：自此以下分支（代码块早退 / 常规打字）全
    // 部纳入打字增量同步调度——标脏 + 80ms 防抖，停顿后
    // 落模型。mdsrc 已在上方标脏后返回（逐键 mdText 落
    // 模型+落盘、脏集供保险丝），musicInput（不落模
    // 型）不经此点。高亮/胶囊成形
    // 自 S1 起由落模型后的派生重涂承担（__mnPaint），本
    // 处不再有事件成形分支。
    scheduleInputSync(el);
    if (el.dataset.btype === 'codeBlock') return;
    slashDetect(el);
    // 智能前缀不在桥侧单独触发（批 4 笔 3 清理）：打字已
    // 由上方 scheduleInputSync 以同一 80ms 防抖落模型，
    // Rust 侧在 inputSync 消息尾以 apply_smart_prefix 扫
    // 全文转换（与原版「落模型后同尾扫前缀」同构，面板/
    // 链接表单守卫在 Rust 侧）。旧桥侧模式门控 pasteSync
    // 防抖与之同内容重复，已删。
  }

  root.addEventListener('focusin', (e) => {
    const el = editableOf(e);
    if (el) {
      // 游程段落的 focusin 只到宿主、活动段由光标段跟踪
      // 器发 focusBlock（陷阱 3）；本监听只接管自带宿主
      // 的块（hostOf(el) === el：codeBlock/mdsrc/胶囊）。
      if (hostOf(el) !== el) return;
      lastFocusBid = el.dataset.bid;
      dioxus.send(JSON.stringify({ op: 'focusBlock', id: el.dataset.bid }));
    }
  });

  // 最近一次指针是否落在编辑区内（S8 判定用）：分块架构下
  // 点原子块会让焦点落到 body，单看 activeElement 分不清
  // 「还在编辑区里点按」与「点外面收键盘」；原版单宿主靠焦
  // 点包含关系区分，这里用最近指针位置合成同一判定。
  let lastPointerInEditor = 0;
  root.addEventListener('pointerdown', (e) => {
    resetArrowGoal();
    lastPointerInEditor = e.target && e.target.closest && e.target.closest('.editor-body, .editor-title-dock') ? Date.now() : 0;
    // 点原子块同样刷新「最近聚焦」标记（B-9 engaged 判定用：
    // 点别的块即解除音乐胶囊的 engaged，与原版点击清
    // activeMusicInputId 同口径；点胶囊本尊经其 blk-wrap
    // 刷新为胶囊自身 bid，与 focusin 的落值一致、engaged
    // 不解除）。
    const wrap = e.target && e.target.closest ? e.target.closest('.blk-wrap') : null;
    if (wrap) lastFocusBid = wrap.getAttribute('data-wrapbid');
  }, true);

  root.addEventListener('focusout', (e) => {
    let el = editableOf(e);
    if (!el && caretBid && e.target && e.target.closest && e.target.closest('[contenteditable]')) {
      // 宿主失焦且选区已撤（部分 WebKit blur 后选区即空，
      // editableOf 无从解析）：离焦段 = 跟踪器记的光标段，
      // blurBlock 与下方失焦回顶判定以它为准（陷阱 3 的
      // 失焦侧）。
      el = root.querySelector('[data-bid="' + caretBid + '"]');
      if (el) mnNote('focus host-focusout bid=' + caretBid);
    }
    if (el) {
      if (el.dataset.bid === caretBid) caretBid = null;
      // 结构性卸载不算用户失焦（批七修复线，与下方回顶判
      // 定同口径整段对齐）：宿主/块被重渲染替换时浏览器对
      // 脱离文档的节点补发 focusout，若照发 blurBlock 会把
      // active_edit 误清——焦点存续由落点守卫
      // （__mnFocusAtMount）与随后的 focusBlock 记账，不靠
      // 这次伪失焦。判据 = 事件目标已不在文档内（真失焦时
      // 目标恒在文档内、blur 先于任何结构变更发生）。
      // 组字标志随失焦强制复位（iOS 失焦可能不补发
      // compositionend，卡 true 会吞后续全链）。
      resetComposing('focusout', el.dataset.bid);
      // 失焦即时 flush（裁定5 关键节点）：不等 80ms 防
      // 抖，脏尾巴当拍落模型并发起落盘；保险丝同步刷
      // 新戳（组字已复位，collect 不再排除本块）。
      stashPendingInput();
      flushInputSync();
      // AL-5 改判（用户 2026-12-07）：焦点转移即提交。
      // 桥侧判定面：relatedTarget 明确落不同 bid / 他块
      // md-hit / 离开编辑面（null、标题 input 等）→ 提
      // 交原 mdsrc 块；同块内移动、斜杠面板交互不提交；落游程宿主
      // （relatedTarget 无 bid 的 contenteditable）时桥
      // 判不出目标段， defer 给 Rust focusBlock 臂按新
      // 焦点 bid 兜底（面板开着时该臂有守卫，见
      // dispatch.rs）。结构性卸载（目标已脱离文档）不
      // 算用户失焦、不提交。mdCommit 自行 blur 以
      // mdCommitting 标记防重复提交。
      if (!document.contains(e.target)) {
        mnNote('focus focusout structural-skip bid=' + el.dataset.bid + ' src=editor-js-bridge');
      } else {
        dioxus.send(JSON.stringify({ op: 'blurBlock', id: el.dataset.bid }));
        if (el.dataset.btype === 'mdsrc' && !mdCommitting.has(el.dataset.bid)) {
          const rt = e.relatedTarget;
          const inPanel = rt && rt.closest && rt.closest('#slash-panel');
          const rtBidEl = rt && rt.closest ? rt.closest('[data-bid]') : null;
          const rtHit = rt && rt.closest ? rt.closest('.md-hit') : null;
          const rtHitBids = rtHit ? (rtHit.dataset.bids || '').split(',') : [];
          const panelOpenForEl = !!document.getElementById('slash-panel')
            && slashFollowBid === el.dataset.bid;
          let verdict = null;
          if (inPanel) verdict = 'keep-panel';
          else if (rtBidEl && rtBidEl.dataset.bid === el.dataset.bid) verdict = 'keep-same-block';
          else if (rtHitBids.includes(el.dataset.bid)) verdict = 'keep-same-block';
          // 落他块 md-hit：不先行提交——点击进入单点
          // （enter_md_source）以 MdEdit 单槽移交完成原
          // 块转渲染；先行 mdDone 会重渲摘掉 click 目
          // 标节点、进入动作丢失（单槽移交探针实证）。
          else if (rtHit) verdict = 'keep-slot-transfer';
          else if (rtBidEl) verdict = 'commit-other-block';
          else if (!rt && panelOpenForEl) verdict = 'keep-panel-transient';
          else if (!rt) verdict = 'commit-leave';
          else if (rt.closest && rt.closest('[contenteditable]')) verdict = 'defer-host';
          else verdict = 'commit-leave';
          const verdictWhy = {
            'keep-panel': '焦点进斜杠面板、不提交',
            'keep-same-block': '同块内移动、不提交',
            'keep-panel-transient': '面板开着的瞬时失焦、不提交',
            'keep-slot-transfer': '焦点落他块渲染热区、单槽移交由点击进入完成、不先行提交',
            'commit-other-block': '焦点落他块、提交原块',
            'commit-leave': '焦点离开编辑面、提交原块',
            'defer-host': '落游程宿主、桥判不出目标段、交 Rust focusBlock 兜底判定',
          }[verdict] || verdict;
          mdNote('md链 focusout → 判定 ' + verdict + '（' + verdictWhy + '）'
            + ' bid=' + el.dataset.bid + ' rtBid=' + (rtBidEl ? rtBidEl.dataset.bid : '-'));
          if (verdict === 'commit-leave') {
            // relatedTarget 为空含瞬时重挂载失焦（单槽
            // 移交后新 mdsrc 挂载即 blur 的实证）：延后
            // 复核，焦点回到本块则取消提交，真离开才提
            // 交。明确落他块（commit-other-block）不延后。
            const leaveBid = el.dataset.bid;
            setTimeout(() => {
              const cur = root.querySelector('[data-bid="' + leaveBid + '"]');
              if (!cur || cur.dataset.btype !== 'mdsrc' || mdCommitting.has(leaveBid)) return;
              const ae = document.activeElement;
              const sel = window.getSelection();
              const anchorIn = sel && sel.anchorNode && cur.contains(sel.anchorNode);
              if (ae === cur || anchorIn) {
                mdNote('md链 focusout 延后复核 → 焦点已回本块、取消提交 bid=' + leaveBid);
                return;
              }
              mdNote('md链 focusout 延后复核 → 焦点确已离开、提交原块 bid=' + leaveBid);
              mdCommit(cur, 'focus-transfer-leave');
            }, 150);
          } else if (verdict.startsWith('commit')) mdCommit(el, 'focus-transfer');
        }
      }
      // 失焦回顶（滚动审计 S8，原版 use-editor-dom.js:425-450）：
      // 焦点真正离开编辑区（不在正文、不在标题坞、也不是刚
      // 点了编辑区内的原子块）时 scrollTo(0,0) 回顶，并以
      // 80ms × 6 次重发 forceTop 压住 iOS 的异步滚动恢复
      // （原版同机制：scrollTo 一次 + setEditorScrolled(false)
      // 重试六次；标题重新获焦即停）。
      requestAnimationFrame(() => {
        // 结构性卸载（块被重渲染替换，如音乐胶囊解析后换成
        // 骨架）不是用户失焦：节点已脱离文档时不回顶，否则
        // 骨架期会被 forceTop 拽着滚。
        if (!document.contains(el)) return;
        const active = document.activeElement;
        if (active && active.closest && (active.closest('.editor-body') || active.closest('.editor-title-dock'))) return;
        if (Date.now() - lastPointerInEditor < 500) return;
        // 回顶是应用编排滚动、不是用户滚动：先给滚动订阅打
        // 标（__mnProgScroll 窗口内的上报带 prog 标记），免
        // Rust 侧「滚动即关菜单」把刚打开的菜单（fab 点按正
        // 是失焦来源）或在飞的菜单→底表链误关——BgSheet 挂
        // 载丢失的确诊与口径见 diagnose_bgsheet_after_att.md。
        // 窗口 600ms 覆盖滚动事件派发与平滑滚动尾流；窗口级
        // 编排滚动今后新增时同打此标。
        window.__mnProgScroll = { y: 0, until: Date.now() + 600 };
        // 原生滚动口径（fix_web_native_scroll）：resize 永不
        // 滚页，回顶后无 reveal 拽回，无需会话结束标记。
        if (window.visualViewport) window.scrollTo(0, 0);
        dioxus.send(JSON.stringify({ op: 'forceTop' }));
        let retries = 0;
        const force = () => {
          const cur = document.activeElement;
          if (cur && cur.closest && (cur.closest('.editor-body') || cur.closest('.editor-title-dock'))) return;
          dioxus.send(JSON.stringify({ op: 'forceTop' }));
          retries++;
          if (retries < 6) setTimeout(force, 80);
        };
        setTimeout(force, 80);
      });
    }
  });

