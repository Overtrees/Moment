// 决定性小实验：无类型 Blob URL vs image/svg+xml 类型
// Blob URL 对 SVG 在 <img> 中的解码差异（Chromium）。
import { chromium } from 'playwright-core';
const exe = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const page = await (await browser.newContext()).newPage();
await page.goto('about:blank');
const out = await page.evaluate(async () => {
  const svg = '<svg xmlns="http://www.w3.org/2000/svg" width="800" height="600"><rect width="800" height="600" fill="#8844cc"/></svg>';
  const bytes = new TextEncoder().encode(svg);
  async function tryBlob(blob) {
    const url = URL.createObjectURL(blob);
    const img = new Image();
    const r = await new Promise((res) => {
      img.onload = () => res({ ok: true, nat: img.naturalWidth + 'x' + img.naturalHeight });
      img.onerror = () => res({ ok: false, nat: '0x0' });
      img.src = url;
      setTimeout(() => res({ ok: false, nat: img.naturalWidth + 'x' + img.naturalHeight, timeout: true }), 3000);
    });
    return r;
  }
  const untyped = await tryBlob(new Blob([bytes]));
  const typed = await tryBlob(new Blob([bytes], { type: 'image/svg+xml' }));
  return { untyped, typed };
});
console.log('SVG blob 实验:', JSON.stringify(out));
const untypedFail = out?.untyped?.ok === false; // 既定口径：无类型不解码
const typedOk = out?.typed?.ok === true && out?.typed?.nat === '800x600';
if (untypedFail && typedOk) console.log('ALL PASS');
await browser.close();
process.exit(untypedFail && typedOk ? 0 : 1);
