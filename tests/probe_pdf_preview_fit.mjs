// 探针：Web PDF 导出同页 iframe 打印承载（2026-12-31
// 根治整替 window.open 打印窗：内置浏览器拦弹窗无路）。
// 从 export.rs 抽 print_onepage_js 原文与导出壳 CSS
// 实跑：移动 393 / 桌面 1280 两视口断言零弹窗、帧文档
// shell 钉 816px 布局、胶囊完整、@page 612pt 长页、
// 父页无横向溢出；帧文档 page.pdf 仍 612pt 宽单页。
// 用法：node probe_pdf_preview_fit.mjs
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { makeChecker } from './lib/harness.mjs';
import { launchBrowser } from './lib/launch.mjs';

const chk = makeChecker();
const ok = (cond, name) => chk.ok(name, cond);
const root = path.dirname(path.dirname(fileURLToPath(import.meta.url)));
const exp = fs.readFileSync(path.join(root, 'rust/apps/web/src/editor/export.rs'), 'utf8');

const cssOf = (name) => {
  const m = exp.match(new RegExp(`const ${name}: &str = r#"([\\s\\S]*?)"#;`));
  if (!m) throw new Error(name + ' 抽取失败');
  return m[1];
};
const css = cssOf('EXPORT_FALLBACK_CSS') + '\n' + cssOf('EXPORT_SHELL_CSS');

const paras = Array.from({ length: 30 }, (_, i) =>
  `<p>第${i + 1}段正文，导出预览缩放量测文本，含足够长度撑满内容宽。</p>`).join('');
const html = `<!doctype html><html lang="zh-CN"><head><meta charset="utf-8">` +
  `<meta name="viewport" content="width=device-width,initial-scale=1"><title>预览量测</title>` +
  `<style>${css}</style></head><body style="background-color:#dfe8f2">` +
  `<main class="moment-export-shell"><header class="moment-export-header">` +
  `<span class="moment-export-control moment-export-back">‹</span>` +
  `<span class="moment-export-control moment-export-more">…</span>` +
  `<div class="moment-export-dock"><span class="moment-export-avatar"></span>` +
  `<span class="moment-export-title-pill"><h1 class="note-title">预览量测标题</h1></span>` +
  `<span class="moment-export-meta">12/09 · 共 600 字</span></div></header>` +
  `<div class="editor-body">${paras}</div></main></body></html>`;

// 抽 print_onepage_js 的 format! 原文，还原 Rust 字符串转义
const seg = exp.split('fn print_onepage_js')[1].split('pub(crate) fn export_char_count')[0];
let js = seg.match(/format!\(\s*"([\s\S]*?)"\s*\)/)[1];
js = js.replace(/\\\n\s*/g, '')
  .replace(/\{\{/g, '{').replace(/\}\}/g, '}')
  .replace('{html_json}', () => JSON.stringify(html));

const browser = await launchBrowser();
for (const vp of [{ w: 393, h: 852, tag: 'mobile393' }, { w: 1280, h: 800, tag: 'desktop1280' }]) {
  const ctx = await browser.newContext({ viewport: { width: vp.w, height: vp.h } });
  const page = await ctx.newPage();
  await page.goto('about:blank');
  await page.evaluate(() => {
    window.dioxus = { send: () => {} };
    window.__openCalls = 0;
    window.open = () => { window.__openCalls++; return null; };
    window.__printed = 0;
    new MutationObserver((recs) => {
      for (const r of recs) for (const n of r.addedNodes) {
        if (n && n.id === 'mn-print-frame') {
          n.contentWindow.print = () => { window.__printed++; };
        }
      }
    }).observe(document, { childList: true, subtree: true });
  });
  await page.evaluate((code) => { eval(code); }, js);
  await page.waitForFunction(() => {
    const f = document.getElementById('mn-print-frame');
    return f && [...f.contentDocument.querySelectorAll('style')]
      .some((s) => s.textContent.includes('@page{size:612pt'));
  }, null, { timeout: 15000 });
  const frame = page.frames().find((f) => f !== page.mainFrame());
  const m = await frame.evaluate(() => {
    const r = (sel) => { const e = document.querySelector(sel); if (!e) return null;
      const b = e.getBoundingClientRect();
      return { x: Math.round(b.x * 10) / 10, y: Math.round(b.y * 10) / 10,
        right: Math.round(b.right * 10) / 10, w: Math.round(b.width * 10) / 10 }; };
    const pageRule = [...document.querySelectorAll('style')]
      .map((s) => s.textContent).find((t) => t.includes('@page{size:612pt')) || '';
    return { iw: window.innerWidth, sw: document.documentElement.scrollWidth,
      shell: r('.moment-export-shell'), pill: r('.moment-export-title-pill'),
      avatar: r('.moment-export-avatar'), back: r('.moment-export-back'),
      more: r('.moment-export-more'), pageRule };
  });
  const parent = await page.evaluate(() => ({
    openCalls: window.__openCalls,
    printed: window.__printed,
    sw: document.documentElement.scrollWidth,
    iw: window.innerWidth,
  }));
  console.log(vp.tag, JSON.stringify({ ...m, parent }));
  ok(parent.openCalls === 0 && parent.printed === 1,
    `${vp.tag} 零弹窗同页打印 open=${parent.openCalls} printed=${parent.printed}`);
  ok(parent.sw <= parent.iw + 1,
    `${vp.tag} 父页无横向溢出 scrollWidth=${parent.sw} innerWidth=${parent.iw}`);
  ok(m.iw === 816 && m.shell && Math.abs(m.shell.w - 816) <= 1,
    `${vp.tag} 帧宽钉 816 布局 iw=${m.iw} shell.w=${m.shell?.w}`);
  ok(m.shell && m.shell.x >= -1 && m.shell.right <= m.iw + 1,
    `${vp.tag} shell 完整在帧内 x=${m.shell?.x} right=${m.shell?.right}`);
  ok(m.pill && m.pill.x >= 0 && m.pill.right <= m.iw,
    `${vp.tag} 标题胶囊完整 x=${m.pill?.x} right=${m.pill?.right}`);
  ok(m.avatar && m.avatar.x >= 0 && m.avatar.right <= m.iw && m.back.x >= 0 && m.more.right <= m.iw,
    `${vp.tag} 头像/返回/更多完整在帧内`);
  ok(m.shell.y >= 0 && m.shell.y < 80, `${vp.tag} 顶距正常 shell.y=${m.shell.y}`);
  ok(/@page\{size:612pt \d+pt;margin:0\}/.test(m.pageRule),
    `${vp.tag} @page 612pt 长页口径 ${m.pageRule.slice(0, 40)}`);
  if (vp.tag === 'mobile393') {
    const frameHtml = await frame.evaluate(
      () => document.documentElement.outerHTML);
    const printPage = await ctx.newPage();
    await printPage.setContent(frameHtml, { waitUntil: 'load' });
    const pdf = await printPage.pdf({ printBackground: true, preferCSSPageSize: true });
    const latin = pdf.toString('latin1');
    const pages = (latin.match(/\/Type\s*\/Page[^s]/g) || []).length;
    const box = latin.match(/\/MediaBox\s*\[([\d.\s]+)\]/);
    console.log('pdf pages', pages, 'mediabox', box && box[1]);
    ok(pages === 1, `打印输出单页 pages=${pages}`);
    ok(box && Math.abs(parseFloat(box[1].trim().split(/\s+/)[2]) - 612) < 1,
      `打印页宽 612pt mediabox=${box && box[1]}`);
  }
  await ctx.close();
}
await browser.close();
chk.finish();
