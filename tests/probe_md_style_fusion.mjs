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
    // 令牌派生期望（线 BU 锁行为改判）：断言期望全出
    // tokens.css 令牌现值解析，不再复制 px 字面——令牌
    // 改值时期望随令牌走，CSS 消费漂移才红。
    const rootFont = parseFloat(rootCs.fontSize) || 16;
    const rawToken = (name, seen = new Set()) => {
      const v = rootCs.getPropertyValue(name).trim();
      const m = /^var\((--[\w-]+)(?:,[^)]*)?\)$/.exec(v);
      if (m && !seen.has(m[1])) { seen.add(m[1]); return rawToken(m[1], seen); }
      return v;
    };
    const tokenPx = (name, emBase = rootFont) => {
      const v = rawToken(name);
      const n = parseFloat(v);
      if (!Number.isFinite(n)) return NaN;
      if (v.endsWith('rem')) return n * rootFont;
      if (v.endsWith('em')) return n * emBase;
      return n;
    };
    const tableFontPx = tokenPx('--md-table-font-size');
    const tokens = {
      h1: tokenPx('--md-heading-h1'), h2: tokenPx('--md-heading-h2'),
      h3: tokenPx('--md-heading-h3'), faceRadius: tokenPx('--md-face-radius'),
      quoteFont: tokenPx('--font-15'), quoteTextX: tokenPx('--md-face-quote-text-x'),
      chip: tokenPx('--md-face-callout-chip'), chipRadius: tokenPx('--md-face-chip-radius'),
      tableFont: tableFontPx, tableHead: tokenPx('--md-table-head-size'),
      tableLineRatio: parseFloat(rawToken('--md-table-line-height')),
      tablePadV: tokenPx('--md-table-cell-pad-v'), tablePadH: tokenPx('--md-table-cell-pad-h'),
      tableSep: tokenPx('--md-table-separator-w'), tableCellMax: tokenPx('--md-table-cell-max-w'),
      tableMin: tokenPx('--md-table-min-w'), tableMargin: tokenPx('--md-table-margin-v', tableFontPx),
      bold: rawToken('--font-weight-bold'), inlineRadius: tokenPx('--md-face-inline-radius'),
      highlightRadius: tokenPx('--radius-6'), mathPadV: tokenPx('--md-face-pad-v'),
      mathPadH: tokenPx('--md-face-pad-h'),
    };
    const bodyEl = document.querySelector('.editor-body');
    const bodyCs = getComputedStyle(bodyEl);
    const bodyContentW = bodyEl.clientWidth - parseFloat(bodyCs.paddingLeft) - parseFloat(bodyCs.paddingRight);
    const mathBgEl = document.createElement('div');
    mathBgEl.style.background = 'var(--md-face-math-bg)';
    document.body.appendChild(mathBgEl);
    const mathBgToken = getComputedStyle(mathBgEl).backgroundColor;
    mathBgEl.remove();
    return { tokens, bodyContentW, mathBgToken, h1: pick('h1'), h2: pick('h2'), h3: pick('h3'), quote: pick('quote'),
      nested: pick('quote-nested'), code: pick('code'), callout: pick('callout'),
      icon: pick('callout-icon'), table: pick('table'), th: pick('th'),
      thC: pick('th-c'), thR: pick('th-r'), td: pick('td'), tdLast: pick('td-last'),
      nestedTable: pick('nested-table'), nestedTh: pick('nested-th'), nestedTd: pick('nested-td'),
      wideTable: pick('wide-table'), tableWrap: pick('table-wrap'), wideWrap: pick('wide-wrap'),
      icode: pick('icode'), hl: pick('hl'), tag: pick('tag'), link: pick('link'),
      math: pick('math'), editQuote: pick('edit-quote'), editCode: pick('edit-code'),
      editCallout: pick('edit-callout'), editH1: pick('edit-h1'),
      editH2: pick('edit-h2'), editH3: pick('edit-h3'), editMath: pick('edit-math'),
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
  const t = m.tokens;
  const px = (v) => parseFloat(v);
  const near = (a, b) => Math.abs(a - b) <= 1;
  const line = (font) => font * t.tableLineRatio;
  const thH = line(t.tableHead) + 2 * t.tablePadV + t.tableSep;
  const tdH = line(t.tableFont) + 2 * t.tablePadV + t.tableSep;
  ok(p + '标题字阶随令牌递减', near(px(m.h1.fontSize), t.h1) && near(px(m.h2.fontSize), t.h2) && near(px(m.h3.fontSize), t.h3) && t.h1 > t.h2 && t.h2 > t.h3, JSON.stringify([m.h1.fontSize, m.h2.fontSize, m.h3.fontSize, t]));
  ok(p + 'H1 无下划线', px(m.h1.borderTopWidth) === 0 && near(px(m.editH1.fontSize), t.h1), m.h1.borderTopWidth);
  ok(p + '引用玻璃面+正文字号+无左条随令牌', near(px(m.quote.radius), t.faceRadius) && near(px(m.quote.fontSize), t.quoteFont) && m.quote.borderLeftWidth === m.quote.borderTopWidth && near(px(m.quote.paddingLeft), t.quoteTextX), JSON.stringify(m.quote));
  ok(p + '引用引号标', m.quote.before.includes('“') && m.editQuote.before.includes('“'), m.quote.before);
  ok(p + '引用引号标与首字间隙>=6', m.quoteGap >= 6, String(m.quoteGap));
  ok(p + '嵌套引用面递进', m.nested.bgImage !== 'none' || m.nested.bg !== m.quote.bg, m.nested.bgImage);
  ok(p + '代码玻璃面随令牌+语言chip', near(px(m.code.radius), t.faceRadius) && m.code.after.includes('rust'), JSON.stringify([m.code.radius, m.code.after]));
  ok(p + 'callout 去描边+图标chip随令牌', near(px(m.callout.radius), t.faceRadius) && px(m.callout.borderTopWidth) === 0 && near(m.icon.w, t.chip) && near(m.icon.h, t.chip) && near(px(m.icon.radius), t.chipRadius), JSON.stringify([m.callout, m.icon]));
  ok(p + '表格玻璃面+表头随令牌', near(px(m.tableWrap.radius), t.faceRadius) && near(px(m.th.fontSize), t.tableHead), JSON.stringify([m.tableWrap.radius, m.th.fontSize]));
  // 表格逐值对账（fix/table-style-parity，iOS
  // T.mdTable* 同值）：期望全由 --md-table-* 令牌
  // 派生（行高=字号×行高比、行盒=行高+双 pad+
  // 分隔线），令牌改值不红、消费漂移才红。
  ok(p + '表格行高随令牌比恒定', near(px(m.table.lineHeight), line(t.tableFont)) && near(px(m.th.lineHeight), line(t.tableHead)) && near(px(m.nestedTd.lineHeight), line(t.tableFont)) && near(px(m.nestedTh.lineHeight), line(t.tableHead)), JSON.stringify([m.table.lineHeight, m.th.lineHeight, m.nestedTd.lineHeight]));
  ok(p + '表格行高几何随令牌派生', near(m.th.h, thH) && near(m.td.h, tdH) && near(m.tdLast.h, tdH - t.tableSep), JSON.stringify([m.th.h, m.td.h, m.tdLast.h, thH, tdH]));
  ok(p + 'cell pad随令牌+表头粗+纵中', near(px(m.th.paddingTop), t.tablePadV) && near(px(m.th.paddingLeft), t.tablePadH) && near(px(m.td.paddingTop), t.tablePadV) && near(px(m.td.paddingLeft), t.tablePadH) && m.th.fontWeight === t.bold && m.td.verticalAlign === 'middle', JSON.stringify([m.th, m.td]));
  ok(p + '分隔线随令牌+末行无线', near(px(m.th.borderBottomWidth), t.tableSep) && near(px(m.td.borderBottomWidth), t.tableSep) && px(m.tdLast.borderBottomWidth) === 0, JSON.stringify([m.th.borderBottomWidth, m.td.borderBottomWidth, m.tdLast.borderBottomWidth]));
  ok(p + 'cell max+表min+外距随令牌', near(px(m.th.maxWidth), t.tableCellMax) && near(px(m.td.maxWidth), t.tableCellMax) && near(px(m.table.minWidth), t.tableMin) && near(px(m.tableWrap.marginTop), t.tableMargin), JSON.stringify([m.th.maxWidth, m.table.minWidth, m.tableWrap.marginTop]));
  ok(p + '列对齐左/中/右', m.th.textAlign === 'left' && m.thC.textAlign === 'center' && m.thR.textAlign === 'right', JSON.stringify([m.th.textAlign, m.thC.textAlign, m.thR.textAlign]));
  ok(p + '宽表盒内横滚', m.wideWrap.overflowX === 'auto' && m.wideWrap.scrollW > m.wideWrap.clientW && m.wideWrap.clientW <= m.bodyContentW + 1 && near(m.wideWrap.h, thH + tdH + 2 * px(m.wideWrap.borderTopWidth)), JSON.stringify([m.wideWrap, m.wideTable]));
  ok(p + '行内代码去描边圆角随令牌', near(px(m.icode.radius), t.inlineRadius) && px(m.icode.borderTopWidth) === 0, JSON.stringify(m.icode));
  ok(p + '高亮圆角随令牌', near(px(m.hl.radius), t.highlightRadius), m.hl.radius);
  ok(p + '标签 chip 圆角随令牌', near(px(m.tag.radius), t.chipRadius) && m.tag.bg !== 'rgba(0, 0, 0, 0)', JSON.stringify(m.tag));
  ok(p + '公式面圆角随令牌', near(px(m.math.radius), t.faceRadius) && m.math.bg !== 'rgba(0, 0, 0, 0)', JSON.stringify(m.math));
  // 块公式面双端同值（裁定落地 2026-12-09）：内距
  // 出 --md-face-pad-* 令牌 + 发丝边，编辑面同令牌
  // 零跳变。
  ok(p + '公式面内距随令牌+发丝边', near(px(m.math.paddingTop), t.mathPadV) && near(px(m.math.paddingLeft), t.mathPadH) && px(m.math.borderTopWidth) > 0 && px(m.math.borderTopWidth) <= 1, JSON.stringify(m.math));
  // 改判（fix_editor_scroll_perf 2026-12-11）：公式面等价实色化——
  // 期望取同页 var(--md-face-math-bg) 令牌实算色（相对色
  // 公式随根色走），不复制复合色字面；像素等价由
  // probe_editor_scroll_perf 并排采样锁。
  ok(p + '公式面消费 math-bg 令牌', m.math.bg === m.mathBgToken, JSON.stringify([m.math.bg, m.mathBgToken]));
  ok(p + '编辑/预览公式面零跳变', m.editMath.radius === m.math.radius && m.editMath.paddingTop === m.math.paddingTop && m.editMath.paddingLeft === m.math.paddingLeft && m.editMath.borderTopWidth === m.math.borderTopWidth && m.editMath.bg === m.math.bg && m.editMath.textAlign === 'center', JSON.stringify([m.editMath, m.math]));
  ok(p + '编辑态标题字阶随令牌', near(px(m.editH1.fontSize), t.h1) && near(px(m.editH2.fontSize), t.h2) && near(px(m.editH3.fontSize), t.h3), JSON.stringify([m.editH1.fontSize, m.editH2.fontSize, m.editH3.fontSize]));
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
    const rootCs = getComputedStyle(document.documentElement);
    const rootFont = parseFloat(rootCs.fontSize) || 16;
    const rawToken = (name, seen = new Set()) => {
      const v = rootCs.getPropertyValue(name).trim();
      const mm = /^var\((--[\w-]+)(?:,[^)]*)?\)$/.exec(v);
      if (mm && !seen.has(mm[1])) { seen.add(mm[1]); return rawToken(mm[1], seen); }
      return v;
    };
    const tokenPx = (name) => {
      const v = rawToken(name); const n = parseFloat(v);
      return v.endsWith('rem') ? n * rootFont : n;
    };
    const tokens = {
      padV: tokenPx('--md-table-cell-pad-v'), padH: tokenPx('--md-table-cell-pad-h'),
      padVWide: tokenPx('--md-table-cell-pad-v-wide'), padHWide: tokenPx('--md-table-cell-pad-h-wide'),
      cellMinWide: tokenPx('--md-table-cell-min-w-wide'),
      quoteTextXWide: tokenPx('--md-face-quote-text-x-wide'), facePadV: tokenPx('--md-face-pad-v'),
    };
    return { tokens, sTh: pick('s-th'), sTd: pick('s-td'), pTh: pick('p-th'),
      nTh: pick('n-th'), nTd: pick('n-td'), sTable: pick('s-table'),
      wQuote: gap('w-quote'), wBlk: gap('w-blk') };
  });
  const wt = m.tokens;
  const wpx = (v) => parseFloat(v);
  const wnear = (a, b) => Math.abs(a - b) <= 1;
  ok('宽屏顶层cell 随宽屏令牌', wnear(wpx(m.sTh.pt), wt.padVWide) && wnear(wpx(m.sTh.pl), wt.padHWide) && wnear(wpx(m.sTh.minW), wt.cellMinWide) && wnear(wpx(m.sTd.pt), wt.padVWide) && wnear(wpx(m.pTh.pt), wt.padVWide) && wnear(wpx(m.pTh.minW), wt.cellMinWide), JSON.stringify(m));
  ok('宽屏嵌套表保持常态令牌', wnear(wpx(m.nTh.pt), wt.padV) && wnear(wpx(m.nTh.pl), wt.padH) && wnear(wpx(m.nTd.pt), wt.padV), JSON.stringify(m));
  ok('宽屏顶层表min宽归零', wpx(m.sTable.minW) === 0, JSON.stringify(m.sTable));
  ok('宽屏引用预留带随令牌+纵向收紧+间隙>=6', wnear(wpx(m.wQuote.padL), wt.quoteTextXWide) && wpx(m.wQuote.padT) < wt.facePadV && m.wQuote.gap >= 6 && wnear(wpx(m.wBlk.padL), wt.quoteTextXWide) && m.wBlk.gap >= 6, JSON.stringify([m.wQuote, m.wBlk]));
  await page.screenshot({ path: path.join(SHOT, 'md-style-fusion-wide.png'), fullPage: true });
  await ctx.close();
}
await browser.close();
console.log('shots:', SHOT);
chk.finish();
