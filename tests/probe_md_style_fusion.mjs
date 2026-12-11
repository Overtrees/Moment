// MD 样式融合探针（任务39 Web）：以现行 styles 三表
// （tokens→base→editor，与应用同序）渲染预览/编辑双态
// 夹具，断言 --md-face-* 新样式计算值 + 编辑/预览几何
// 零跳变（引用/代码/callout/标题）+ 浅/深截图对照。
// 自服务（不依赖 dist）：node probe_md_style_fusion.mjs
// 截图落 $SHOT_DIR（缺省 /tmp/mdstyle-shots）。
import { readFileSync, mkdirSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { makeChecker } from './lib/harness.mjs';
import { launchBrowser } from './lib/launch.mjs';

const root = path.join(path.dirname(fileURLToPath(import.meta.url)), '..');
const css = ['tokens.css', 'base.css', 'editor.css']
  .map((f) => readFileSync(path.join(root, 'rust/apps/web/styles', f), 'utf8')).join('\n');
const SHOT = process.env.SHOT_DIR || '/tmp/mdstyle-shots';
mkdirSync(SHOT, { recursive: true });
const chk = makeChecker();
const ok = chk.ok;

const body = `
<div class="editor-body" style="width:393px;padding:16px;background:var(--primary-bg)">
  <div class="markdown-render">
    <h1 id="h1">一级标题</h1><h2 id="h2">二级标题</h2><h3 id="h3">三级标题</h3>
    <blockquote id="quote"><p>引用正文十五号<blockquote id="quote-nested"><p>嵌套引用</p></blockquote></p></blockquote>
    <pre id="code" data-lang="rust"><code class="language-rust">fn main() {}</code></pre>
    <aside class="callout callout-note" id="callout">
      <div class="callout-header"><span class="callout-icon" id="callout-icon"><svg viewBox="0 0 24 24"></svg></span><span class="callout-title">提示</span></div>
      <div class="callout-body">callout 正文</div>
    </aside>
    <div class="md-table-wrap" id="table-wrap"><table id="table"><thead><tr><th id="th" style="text-align:left">列头</th><th id="th-c" style="text-align:center">居中列</th><th id="th-r" style="text-align:right">右列</th></tr></thead>
    <tbody><tr><td id="td">甲</td><td style="text-align:center">乙</td><td style="text-align:right">丙</td></tr>
    <tr><td id="td-last">末行</td><td></td><td>丁</td></tr></tbody></table></div>
    <blockquote><div class="md-table-wrap"><table id="nested-table"><thead><tr><th id="nested-th">嵌套表头</th></tr></thead>
    <tbody><tr><td id="nested-td">嵌套单元格</td></tr></tbody></table></div></blockquote>
    <div class="md-table-wrap" id="wide-wrap"><table id="wide-table"><thead><tr><th>宽列一二三四五六</th><th>宽列一二三四五六</th><th>宽列一二三四五六</th><th>宽列一二三四五六</th></tr></thead>
    <tbody><tr><td>宽单元格内容一二三四</td><td>宽单元格内容一二三四</td><td>宽单元格内容一二三四</td><td>宽单元格内容一二三四</td></tr></tbody></table></div>
    <p>行内 <code id="icode">code</code> <mark class="moment-highlight" id="hl">高亮</mark>
    <span class="mn-tag-text" id="tag">#标签</span> <a href="#" id="link">链接</a></p>
    <div class="math-block" id="math"><math><mi>E</mi><mo>=</mo><mi>m</mi></math></div>
  </div>
  <div class="md-src md-edit-quote" id="edit-quote"><span class="md-skel">&gt; </span>引用正文十五号</div>
  <div class="md-src md-edit-code" id="edit-code">fn main() {}</div>
  <div class="md-src md-edit-callout" id="edit-callout">callout 正文</div>
  <div class="md-src md-edit-heading md-edit-h1" id="edit-h1"><span class="md-skel"># </span>一级标题</div>
  <div class="md-src md-edit-heading md-edit-h2" id="edit-h2"><span class="md-skel">## </span>二级标题</div>
  <div class="md-src md-edit-heading md-edit-h3" id="edit-h3"><span class="md-skel">### </span>三级标题</div>
  <div class="md-src md-edit-math" id="edit-math">$$E = mc^2$$</div>
</div>`;

const browser = await launchBrowser();
for (const scheme of ['light', 'dark']) {
  const ctx = await browser.newContext({ viewport: { width: 425, height: 1000 }, colorScheme: scheme });
  const page = await ctx.newPage();
  await page.setContent(`<!doctype html><html><head><meta charset="utf-8"><style>${css}</style></head><body>${body}</body></html>`);
  const m = await page.evaluate(() => {
    const pick = (id) => {
      const e = document.getElementById(id);
      const cs = getComputedStyle(e);
      const r = e.getBoundingClientRect();
      return { fontSize: cs.fontSize, color: cs.color, radius: cs.borderRadius,
        borderTopWidth: cs.borderTopWidth, borderLeftWidth: cs.borderLeftWidth,
        paddingTop: cs.paddingTop, paddingLeft: cs.paddingLeft, textAlign: cs.textAlign,
        bg: cs.backgroundColor, bgImage: cs.backgroundImage,
        h: Math.round(r.height * 10) / 10, w: Math.round(r.width * 10) / 10,
        lineHeight: cs.lineHeight, fontWeight: cs.fontWeight,
        borderBottomWidth: cs.borderBottomWidth, borderBottomColor: cs.borderBottomColor,
        maxWidth: cs.maxWidth, minWidth: cs.minWidth, marginTop: cs.marginTop,
        overflowX: cs.overflowX, verticalAlign: cs.verticalAlign,
        scrollW: e.scrollWidth, clientW: e.clientWidth,
        before: getComputedStyle(e, '::before').content,
        after: getComputedStyle(e, '::after').content,
        decoColor: cs.textDecorationColor };
    };
    const rootCs = getComputedStyle(document.documentElement);
    return { h1: pick('h1'), h2: pick('h2'), h3: pick('h3'), quote: pick('quote'),
      nested: pick('quote-nested'), code: pick('code'), callout: pick('callout'),
      icon: pick('callout-icon'), table: pick('table'), th: pick('th'),
      thC: pick('th-c'), thR: pick('th-r'), td: pick('td'), tdLast: pick('td-last'),
      nestedTable: pick('nested-table'), nestedTh: pick('nested-th'), nestedTd: pick('nested-td'),
      wideTable: pick('wide-table'), tableWrap: pick('table-wrap'), wideWrap: pick('wide-wrap'),
      icode: pick('icode'), hl: pick('hl'), tag: pick('tag'), link: pick('link'),
      math: pick('math'), editQuote: pick('edit-quote'), editCode: pick('edit-code'),
      editCallout: pick('edit-callout'), editH1: pick('edit-h1'),
      editH2: pick('edit-h2'), editH3: pick('edit-h3'), editMath: pick('edit-math'),
      faceRadius: rootCs.getPropertyValue('--md-face-radius').trim(),
      // 引号标预留带行为量测（fix/quote-mark-
      // overlap）：标墨迹右缘（canvas 同字体
      // measure）与首字左缘间隙，锁行为不锁
      // 字面——宽屏旧覆写吃预留带时间隙 -9。
      quoteGap: (() => { const e = document.getElementById('quote');
        const b = getComputedStyle(e, '::before');
        const cv = document.createElement('canvas').getContext('2d');
        cv.font = b.font;
        const inkR = parseFloat(b.left)
          + cv.measureText('\u201C').actualBoundingBoxRight;
        const r = document.createRange();
        const n = e.querySelector('p').firstChild;
        r.setStart(n, 0); r.setEnd(n, 1);
        return Math.round((r.getBoundingClientRect().x
          - e.getBoundingClientRect().x - inkR) * 10) / 10; })() };
  });
  const p = scheme + ' ';
  ok(p + '标题字阶 26/21/18', m.h1.fontSize === '26px' && m.h2.fontSize === '21px' && m.h3.fontSize === '18px', JSON.stringify([m.h1.fontSize, m.h2.fontSize, m.h3.fontSize]));
  ok(p + 'H1 无下划线', m.h1.borderTopWidth === '0px' && m.editH1.fontSize === '26px', m.h1.borderTopWidth);
  ok(p + '引用玻璃面18+正文色15+无左条', m.quote.radius === '18px' && m.quote.fontSize === '15px' && m.quote.borderLeftWidth === m.quote.borderTopWidth && m.quote.paddingLeft === '34px', JSON.stringify(m.quote));
  ok(p + '引用引号标', m.quote.before.includes('“') && m.editQuote.before.includes('“'), m.quote.before);
  ok(p + '引用引号标与首字间隙>=6', m.quoteGap >= 6, String(m.quoteGap));
  ok(p + '嵌套引用面递进', m.nested.bgImage !== 'none' || m.nested.bg !== m.quote.bg, m.nested.bgImage);
  ok(p + '代码玻璃面18+语言chip', m.code.radius === '18px' && m.code.after.includes('rust'), JSON.stringify([m.code.radius, m.code.after]));
  ok(p + 'callout 去描边18+图标chip24', m.callout.radius === '18px' && m.callout.borderTopWidth === '0px' && m.icon.w === 24 && m.icon.h === 24 && m.icon.radius === '999px', JSON.stringify([m.callout, m.icon]));
  ok(p + '表格玻璃面18+表头13', m.tableWrap.radius === '18px' && m.th.fontSize === '13px', JSON.stringify([m.table.radius, m.th.fontSize]));
  // 表格逐值对账（fix/table-style-parity，iOS
  // T.mdTable* 同值）：行高恒 1.75×字号不继承
  // 容器（嵌套引用内同值）、pad 9×12、分隔线
  // 1px、末行无线、cell max 288、表 min 160、
  // 外距 0.8em=11.2、列对齐 inline 兑现、宽表
  // 盒内横滚（面框不随内容撑出容器）。
  const near = (a, b) => Math.abs(a - b) <= 1;
  ok(p + '表格行高1.75恒定', m.table.lineHeight === '24.5px' && m.th.lineHeight === '22.75px' && m.nestedTd.lineHeight === '24.5px' && m.nestedTh.lineHeight === '22.75px', JSON.stringify([m.table.lineHeight, m.th.lineHeight, m.nestedTd.lineHeight]));
  ok(p + '表格行高几何 th41.75/td43.5/末42.5', near(m.th.h, 41.75) && near(m.td.h, 43.5) && near(m.tdLast.h, 42.5), JSON.stringify([m.th.h, m.td.h, m.tdLast.h]));
  ok(p + 'cell pad9x12+表头粗+纵中', m.th.paddingTop === '9px' && m.th.paddingLeft === '12px' && m.td.paddingTop === '9px' && m.td.paddingLeft === '12px' && m.th.fontWeight === '700' && m.td.verticalAlign === 'middle', JSON.stringify([m.th, m.td]));
  ok(p + '分隔线1px+末行无线', m.th.borderBottomWidth === '1px' && m.td.borderBottomWidth === '1px' && m.tdLast.borderBottomWidth === '0px', JSON.stringify([m.th.borderBottomWidth, m.td.borderBottomWidth, m.tdLast.borderBottomWidth]));
  ok(p + 'cell max288+表min160+外距11.2', m.th.maxWidth === '288px' && m.td.maxWidth === '288px' && m.table.minWidth === '160px' && m.tableWrap.marginTop === '11.2px', JSON.stringify([m.th.maxWidth, m.table.minWidth, m.tableWrap.marginTop]));
  ok(p + '列对齐左/中/右', m.th.textAlign === 'left' && m.thC.textAlign === 'center' && m.thR.textAlign === 'right', JSON.stringify([m.th.textAlign, m.thC.textAlign, m.thR.textAlign]));
  ok(p + '宽表盒内横滚', m.wideWrap.overflowX === 'auto' && m.wideWrap.scrollW > m.wideWrap.clientW && m.wideWrap.clientW <= 361 && near(m.wideWrap.h, 86.25), JSON.stringify([m.wideWrap, m.wideTable]));
  ok(p + '行内代码去描边圆角8', m.icode.radius === '8px' && m.icode.borderTopWidth === '0px', JSON.stringify(m.icode));
  ok(p + '高亮圆角6', m.hl.radius === '6px', m.hl.radius);
  ok(p + '标签 chip 999', m.tag.radius === '999px' && m.tag.bg !== 'rgba(0, 0, 0, 0)', JSON.stringify(m.tag));
  ok(p + '公式极淡面18', m.math.radius === '18px' && m.math.bg !== 'rgba(0, 0, 0, 0)', JSON.stringify(m.math));
  // 块公式面双端同值（裁定落地 2026-12-09）：内距
  // 12/14 + 0.5 边 + 极淡面 alpha .45（iOS
  // mdFaceMathBg 同值），编辑面同令牌零跳变。
  ok(p + '公式面内距12/14+0.5边', m.math.paddingTop === '12px' && m.math.paddingLeft === '14px' && ['0.5px', '1px'].includes(m.math.borderTopWidth), JSON.stringify(m.math));
  // 改判（fix_editor_scroll_perf 2026-12-11）：公式面等价实色化——
  // alpha .45 玻璃面 over 均匀根色的复合色逐值锁（浅根 #DAE3F0
  // →232/240/252、深根 #000→14/14/16），像素等价由
  // probe_editor_scroll_perf 并排采样锁；旧浏览器回落 alpha .45。
  ok(p + '公式面等价实色', p.startsWith('light')
    ? m.math.bg === 'color(srgb 0.908089 0.941089 0.988756)'
    : m.math.bg === 'color(srgb 0.0564706 0.0564706 0.0635294)', m.math.bg);
  ok(p + '编辑/预览公式面零跳变', m.editMath.radius === m.math.radius && m.editMath.paddingTop === m.math.paddingTop && m.editMath.paddingLeft === m.math.paddingLeft && m.editMath.borderTopWidth === m.math.borderTopWidth && m.editMath.bg === m.math.bg && m.editMath.textAlign === 'center', JSON.stringify([m.editMath, m.math]));
  ok(p + '编辑态标题字阶 26/21/18', m.editH1.fontSize === '26px' && m.editH2.fontSize === '21px' && m.editH3.fontSize === '18px', JSON.stringify([m.editH1.fontSize, m.editH2.fontSize, m.editH3.fontSize]));
  ok(p + '编辑/预览引用零跳变', m.editQuote.fontSize === m.quote.fontSize && m.editQuote.paddingLeft === m.quote.paddingLeft && m.editQuote.radius === m.quote.radius, JSON.stringify([m.editQuote, m.quote]));
  ok(p + '编辑/预览代码零跳变', m.editCode.fontSize === m.code.fontSize && m.editCode.paddingTop === m.code.paddingTop && m.editCode.radius === m.code.radius, JSON.stringify([m.editCode, m.code]));
  ok(p + '编辑/预览 callout 面同值', m.editCallout.radius === m.callout.radius && m.editCallout.paddingTop === m.callout.paddingTop, JSON.stringify([m.editCallout, m.callout]));
  await page.screenshot({ path: path.join(SHOT, `md-style-fusion-${scheme}.png`), fullPage: true });
  await ctx.close();
}
// 宽屏顶层作用域（parity）：spread 段 cell
// 7×9/min80 只命中顶层表，引用内嵌表保持
// 9×12（iOS wideTop=topLevel 同判据）；顶层
// 表 min 宽归零。
{
  const ctx = await browser.newContext({ viewport: { width: 1200, height: 800 } });
  const page = await ctx.newPage();
  const spreadBody = `<div class="editor-spread"><div class="editor-body">
    <div class="md-table-wrap"><table id="s-table"><thead><tr><th id="s-th">顶层表头</th></tr></thead><tbody><tr><td id="s-td">顶层格</td></tr></tbody></table></div>
    <div class="md-preview block"><div class="md-table-wrap"><table><thead><tr><th id="p-th">预览表头</th></tr></thead><tbody><tr><td>预览格</td></tr></tbody></table></div></div>
    <blockquote><div class="md-table-wrap"><table><thead><tr><th id="n-th">嵌套表头</th></tr></thead><tbody><tr><td id="n-td">嵌套格</td></tr></tbody></table></div></blockquote>
    <div class="md-preview block"><blockquote id="w-quote"><p>宽屏引用首字</p></blockquote></div>
    <blockquote class="blk-quote" id="w-blk"><div>宽屏块引用首字</div></blockquote>
  </div></div>`;
  await page.setContent(`<!doctype html><html><head><meta charset="utf-8"><style>${css}</style></head><body>${spreadBody}</body></html>`);
  const m = await page.evaluate(() => {
    const pick = (id) => { const cs = getComputedStyle(document.getElementById(id));
      return { pt: cs.paddingTop, pl: cs.paddingLeft, minW: cs.minWidth }; };
    // 宽屏引用预留带（fix/quote-mark-overlap
    // 回归面）：spread 紧凑覆写只收纵/右，
    // 左内距 32 保留、标墨迹与首字间隙>=6
    // （旧 padding:9px 12px 间隙 -9 压首字）。
    const gap = (id) => { const e = document.getElementById(id);
      const cs = getComputedStyle(e);
      const b = getComputedStyle(e, '::before');
      const cv = document.createElement('canvas').getContext('2d');
      cv.font = b.font;
      const inkR = parseFloat(b.left)
        + cv.measureText('\u201C').actualBoundingBoxRight;
      const r = document.createRange();
      const n = e.querySelector('p, div').firstChild;
      r.setStart(n, 0); r.setEnd(n, 1);
      return { padL: cs.paddingLeft, padT: cs.paddingTop,
        gap: Math.round((r.getBoundingClientRect().x
          - e.getBoundingClientRect().x - inkR) * 10) / 10 }; };
    return { sTh: pick('s-th'), sTd: pick('s-td'), pTh: pick('p-th'),
      nTh: pick('n-th'), nTd: pick('n-td'), sTable: pick('s-table'),
      wQuote: gap('w-quote'), wBlk: gap('w-blk') };
  });
  ok('宽屏顶层cell 7x9/min80', m.sTh.pt === '7px' && m.sTh.pl === '9px' && m.sTh.minW === '80px' && m.sTd.pt === '7px' && m.pTh.pt === '7px' && m.pTh.minW === '80px', JSON.stringify(m));
  ok('宽屏嵌套表保持9x12', m.nTh.pt === '9px' && m.nTh.pl === '12px' && m.nTd.pt === '9px', JSON.stringify(m));
  ok('宽屏顶层表min宽归零', m.sTable.minW === '0px', JSON.stringify(m.sTable));
  ok('宽屏引用预留带32+纵9+间隙>=6', m.wQuote.padL === '32px' && m.wQuote.padT === '9px' && m.wQuote.gap >= 6 && m.wBlk.padL === '32px' && m.wBlk.gap >= 6, JSON.stringify([m.wQuote, m.wBlk]));
  await page.screenshot({ path: path.join(SHOT, 'md-style-fusion-wide.png'), fullPage: true });
  await ctx.close();
}
await browser.close();
console.log('shots:', SHOT);
chk.finish();
