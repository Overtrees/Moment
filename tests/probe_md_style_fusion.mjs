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
    <table id="table"><thead><tr><th id="th">列头</th><th>列二</th></tr></thead>
    <tbody><tr><td>甲</td><td>乙</td></tr></tbody></table>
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
        before: getComputedStyle(e, '::before').content,
        after: getComputedStyle(e, '::after').content,
        decoColor: cs.textDecorationColor };
    };
    const rootCs = getComputedStyle(document.documentElement);
    return { h1: pick('h1'), h2: pick('h2'), h3: pick('h3'), quote: pick('quote'),
      nested: pick('quote-nested'), code: pick('code'), callout: pick('callout'),
      icon: pick('callout-icon'), table: pick('table'), th: pick('th'),
      icode: pick('icode'), hl: pick('hl'), tag: pick('tag'), link: pick('link'),
      math: pick('math'), editQuote: pick('edit-quote'), editCode: pick('edit-code'),
      editCallout: pick('edit-callout'), editH1: pick('edit-h1'),
      editH2: pick('edit-h2'), editH3: pick('edit-h3'), editMath: pick('edit-math'),
      faceRadius: rootCs.getPropertyValue('--md-face-radius').trim() };
  });
  const p = scheme + ' ';
  ok(p + '标题字阶 26/21/18', m.h1.fontSize === '26px' && m.h2.fontSize === '21px' && m.h3.fontSize === '18px', JSON.stringify([m.h1.fontSize, m.h2.fontSize, m.h3.fontSize]));
  ok(p + 'H1 无下划线', m.h1.borderTopWidth === '0px' && m.editH1.fontSize === '26px', m.h1.borderTopWidth);
  ok(p + '引用玻璃面18+正文色15+无左条', m.quote.radius === '18px' && m.quote.fontSize === '15px' && m.quote.borderLeftWidth === m.quote.borderTopWidth && m.quote.paddingLeft === '34px', JSON.stringify(m.quote));
  ok(p + '引用引号标', m.quote.before.includes('“') && m.editQuote.before.includes('“'), m.quote.before);
  ok(p + '嵌套引用面递进', m.nested.bgImage !== 'none' || m.nested.bg !== m.quote.bg, m.nested.bgImage);
  ok(p + '代码玻璃面18+语言chip', m.code.radius === '18px' && m.code.after.includes('rust'), JSON.stringify([m.code.radius, m.code.after]));
  ok(p + 'callout 去描边18+图标chip24', m.callout.radius === '18px' && m.callout.borderTopWidth === '0px' && m.icon.w === 24 && m.icon.h === 24 && m.icon.radius === '999px', JSON.stringify([m.callout, m.icon]));
  ok(p + '表格玻璃面18+表头13', m.table.radius === '18px' && m.th.fontSize === '13px', JSON.stringify([m.table.radius, m.th.fontSize]));
  ok(p + '行内代码去描边圆角8', m.icode.radius === '8px' && m.icode.borderTopWidth === '0px', JSON.stringify(m.icode));
  ok(p + '高亮圆角6', m.hl.radius === '6px', m.hl.radius);
  ok(p + '标签 chip 999', m.tag.radius === '999px' && m.tag.bg !== 'rgba(0, 0, 0, 0)', JSON.stringify(m.tag));
  ok(p + '公式极淡面18', m.math.radius === '18px' && m.math.bg !== 'rgba(0, 0, 0, 0)', JSON.stringify(m.math));
  // 块公式面双端同值（裁定落地 2026-12-09）：内距
  // 12/14 + 0.5 边 + 极淡面 alpha .45（iOS
  // mdFaceMathBg 同值），编辑面同令牌零跳变。
  ok(p + '公式面内距12/14+0.5边', m.math.paddingTop === '12px' && m.math.paddingLeft === '14px' && ['0.5px', '1px'].includes(m.math.borderTopWidth), JSON.stringify(m.math));
  ok(p + '公式面 alpha .45', /0\.45\)$/.test(m.math.bg), m.math.bg);
  ok(p + '编辑/预览公式面零跳变', m.editMath.radius === m.math.radius && m.editMath.paddingTop === m.math.paddingTop && m.editMath.paddingLeft === m.math.paddingLeft && m.editMath.borderTopWidth === m.math.borderTopWidth && m.editMath.bg === m.math.bg && m.editMath.textAlign === 'center', JSON.stringify([m.editMath, m.math]));
  ok(p + '编辑态标题字阶 26/21/18', m.editH1.fontSize === '26px' && m.editH2.fontSize === '21px' && m.editH3.fontSize === '18px', JSON.stringify([m.editH1.fontSize, m.editH2.fontSize, m.editH3.fontSize]));
  ok(p + '编辑/预览引用零跳变', m.editQuote.fontSize === m.quote.fontSize && m.editQuote.paddingLeft === m.quote.paddingLeft && m.editQuote.radius === m.quote.radius, JSON.stringify([m.editQuote, m.quote]));
  ok(p + '编辑/预览代码零跳变', m.editCode.fontSize === m.code.fontSize && m.editCode.paddingTop === m.code.paddingTop && m.editCode.radius === m.code.radius, JSON.stringify([m.editCode, m.code]));
  ok(p + '编辑/预览 callout 面同值', m.editCallout.radius === m.callout.radius && m.editCallout.paddingTop === m.callout.paddingTop, JSON.stringify([m.editCallout, m.callout]));
  await page.screenshot({ path: path.join(SHOT, `md-style-fusion-${scheme}.png`), fullPage: true });
  await ctx.close();
}
await browser.close();
console.log('shots:', SHOT);
chk.finish();
